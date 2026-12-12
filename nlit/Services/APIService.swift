import Foundation

protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

enum TokenRefreshError: Error {
    case missingRefreshToken
    case invalidRefreshToken(String)
    case transient(AppError)

    var requiresLogout: Bool {
        switch self {
        case .missingRefreshToken, .invalidRefreshToken:
            return true
        case .transient:
            return false
        }
    }

    var appError: AppError {
        switch self {
        case .missingRefreshToken:
            return .unauthorized("Refresh token is required")
        case .invalidRefreshToken(let message):
            return .unauthorized(message)
        case .transient(let error):
            return error
        }
    }
}

extension AppError {
    var isUnauthorized: Bool {
        if case .unauthorized = self {
            return true
        }
        return false
    }
}

final class APIService {

    static let shared = APIService()

    private let session: URLSessionProtocol
    private let tokenStore: AuthSessionStoreProtocol
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder
    private let refreshLeadTime: TimeInterval = 30

    private let refreshCoordinator = RefreshCoordinator()

    init(
        session: URLSessionProtocol = URLSession.shared,
        tokenStore: AuthSessionStoreProtocol = AuthSessionStore.shared
    ) {
        self.session = session
        self.tokenStore = tokenStore

        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.dateEncodingStrategy = .iso8601

        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: dateString) {
                return date
            }

            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: dateString) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Expected an ISO-8601 date with or without fractional seconds."
            )
        }
    }

    var currentAccessToken: String? {
        tokenStore.accessToken
    }

    var currentRefreshToken: String? {
        tokenStore.refreshToken
    }

    func setAuthToken(_ token: String?) {
        if let token {
            tokenStore.setAccessToken(token)
        } else {
            tokenStore.clearSession()
        }
    }

    func request<T: Decodable>(
        endpoint: Endpoint,
        body: Encodable? = nil,
        suppress401Notification: Bool = false,
        headers: [String: String] = [:],
        skipTokenRefresh: Bool = false
    ) async throws -> T {
        if !skipTokenRefresh {
            do {
                try await refreshSessionIfNeeded()
            } catch let error as TokenRefreshError {
                if error.requiresLogout {
                    clearSession(notify: !suppress401Notification)
                }
                throw error.appError
            }
        }

        var request: URLRequest
        do {
            request = try buildRequest(
                endpoint: endpoint,
                body: body,
                headers: headers
            )
        } catch {
            throw AppError.unknown("Failed to encode request body: \(error.localizedDescription)")
        }

        do {
            return try await perform(
                request,
                notifyUnauthorized: !suppress401Notification && !isAuthEndpoint(endpoint)
            )
        } catch let error as AppError where error.isUnauthorized {
            guard !skipTokenRefresh, !isAuthEndpoint(endpoint) else {
                throw error
            }

            do {
                _ = try await refreshTokens()
                request = try buildRequest(
                    endpoint: endpoint,
                    body: body,
                    headers: headers
                )
                return try await perform(
                    request,
                    notifyUnauthorized: !suppress401Notification
                )
            } catch let refreshError as TokenRefreshError {
                if refreshError.requiresLogout {
                    clearSession(notify: !suppress401Notification)
                }
                throw refreshError.appError
            } catch {
                throw AppError.unknown(error.localizedDescription)
            }
        }
    }

    func refreshSessionIfNeeded() async throws {
        guard tokenStore.refreshToken != nil else {
            return
        }

        let shouldRefresh: Bool
        if tokenStore.accessToken == nil {
            shouldRefresh = true
        } else if let expirationDate = tokenStore.accessTokenExpirationDate {
            shouldRefresh = Date() >= expirationDate.addingTimeInterval(-refreshLeadTime)
        } else {
            shouldRefresh = false
        }

        guard shouldRefresh else {
            return
        }

        _ = try await refreshTokens()
    }

    func refreshCurrentSession() async throws -> RefreshResponse {
        return try await refreshTokens()
    }

    private func refreshTokens() async throws -> RefreshResponse {
        return try await refreshCoordinator.run { [weak self] in
            guard let self else {
                throw TokenRefreshError.missingRefreshToken
            }
            return try await self.performTokenRefresh()
        }
    }

    private func performTokenRefresh() async throws -> RefreshResponse {
        guard let refreshToken = tokenStore.refreshToken, !refreshToken.isEmpty else {
            throw TokenRefreshError.missingRefreshToken
        }

        var request = URLRequest(url: Endpoint.refresh.url)
        request.httpMethod = Endpoint.refresh.method.rawValue
        request.timeoutInterval = APIConfiguration.timeoutInterval
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(refreshToken)", forHTTPHeaderField: "Authorization")
        request.httpBody = Data("{}".utf8)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            throw TokenRefreshError.transient(networkError(from: urlError))
        } catch {
            throw TokenRefreshError.transient(.unknown(error.localizedDescription))
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw TokenRefreshError.transient(.unknown("Invalid response from server"))
        }

        if httpResponse.statusCode == 401 {
            let message = try parseErrorMessage(from: data) ?? "Refresh token is invalid"
            throw TokenRefreshError.invalidRefreshToken(message)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = try parseErrorMessage(from: data)
                ?? "Token refresh failed"
            throw TokenRefreshError.transient(
                .serverError(message, httpResponse.statusCode)
            )
        }

        do {
            let apiResponse = try jsonDecoder.decode(
                ApiResponse<RefreshResponse>.self,
                from: data
            )
            guard let refreshed = apiResponse.data, !refreshed.accessToken.isEmpty else {
                let message = apiResponse.message.isEmpty ? "Token refresh response was incomplete" : apiResponse.message
                throw TokenRefreshError.transient(.serverError(message, httpResponse.statusCode))
            }

            tokenStore.setSession(
                accessToken: refreshed.accessToken,
                refreshToken: refreshed.refreshToken ?? refreshToken,
                expiresIn: refreshed.expiresIn
            )

            return RefreshResponse(
                accessToken: refreshed.accessToken,
                refreshToken: refreshed.refreshToken ?? refreshToken,
                tokenType: refreshed.tokenType ?? "Bearer",
                expiresIn: refreshed.expiresIn
            )
        } catch let error as TokenRefreshError {
            throw error
        } catch {
            throw TokenRefreshError.transient(
                .unknown("Failed to parse token refresh response: \(error.localizedDescription)")
            )
        }
    }

    private func buildRequest(
        endpoint: Endpoint,
        body: Encodable?,
        headers: [String: String]
    ) throws -> URLRequest {
        var request = URLRequest(url: endpoint.url)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = APIConfiguration.timeoutInterval

        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token = tokenStore.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        for (field, value) in headers {
            request.setValue(value, forHTTPHeaderField: field)
        }

        if let body {
            request.httpBody = try jsonEncoder.encode(AnyEncodable(body))
        }

        return request
    }

    private func perform<T: Decodable>(
        _ request: URLRequest,
        notifyUnauthorized: Bool
    ) async throws -> T {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            throw networkError(from: urlError)
        } catch {
            throw AppError.unknown(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.unknown("Invalid response from server")
        }

        switch httpResponse.statusCode {
        case 200...299:
            if T.self == EmptyResponse.self {
                return EmptyResponse() as! T
            }

            do {
                let apiResponse = try jsonDecoder.decode(ApiResponse<T>.self, from: data)
                if let data = apiResponse.data {
                    return data
                } else {
                    let directData = try jsonDecoder.decode(T.self, from: data)
                    return directData
                }
            } catch {
                do {
                    let directData = try jsonDecoder.decode(T.self, from: data)
                    return directData
                } catch {
                    throw AppError.unknown("Failed to parse server response: \(error.localizedDescription)")
                }
            }

        case 401:
            let message = try parseErrorMessage(from: data) ?? "Unauthorized. Please sign in again."
            if notifyUnauthorized {
                NotificationCenter.default.post(name: .unauthorizedError, object: nil)
            }
            throw AppError.unauthorized(message)

        case 422:
            let errors = try parseValidationErrors(from: data)
            let message = try parseErrorMessage(from: data) ?? "Validation failed."
            if !errors.isEmpty {
                throw AppError.validationError(errors)
            } else {
                throw AppError.serverError(message, httpResponse.statusCode)
            }

        case 400...499:
            let message = try parseErrorMessage(from: data) ?? "Bad request. Please check your input."
            throw AppError.serverError(message, httpResponse.statusCode)

        case 500...599:
            let message = try parseErrorMessage(from: data) ?? "Server error. Please try again later."
            throw AppError.serverError(message, httpResponse.statusCode)

        default:
            throw AppError.serverError("Unexpected error occurred", httpResponse.statusCode)
        }
    }

    private func parseErrorMessage(from data: Data) throws -> String? {
        if let errorResponse = try? jsonDecoder.decode(APIErrorResponse.self, from: data) {
            return errorResponse.message
        }
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let message = json["message"] as? String {
            return message
        }
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let error = json["error"] as? String {
            return error
        }
        return nil
    }

    private func parseValidationErrors(from data: Data) throws -> [String: String] {
        var fieldErrors: [String: String] = [:]

        if let errorResponse = try? jsonDecoder.decode(APIErrorResponse.self, from: data),
           let errors = errorResponse.errors {
            for (field, messages) in errors {
                fieldErrors[field] = messages.first
            }
        }

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let errors = json["errors"] as? [String: Any] {
            for (field, value) in errors {
                if let messages = value as? [String] {
                    fieldErrors[field] = fieldErrors[field] ?? messages.first
                } else if let message = value as? String {
                    fieldErrors[field] = fieldErrors[field] ?? message
                }
            }
        }

        return fieldErrors
    }

    private func networkError(from urlError: URLError) -> AppError {
        switch urlError.code {
        case .notConnectedToInternet:
            return .networkError("No internet connection. Please check your network and try again.")
        case .timedOut:
            return .networkError("Request timed out. Please try again.")
        case .cannotConnectToHost, .cannotFindHost:
            return .networkError("Unable to reach the server. Please try again later.")
        default:
            return .networkError(urlError.localizedDescription)
        }
    }

    private func clearSession(notify: Bool) {
        tokenStore.clearSession()
        if notify {
            NotificationCenter.default.post(name: .unauthorizedError, object: nil)
        }
    }

    private func isAuthEndpoint(_ endpoint: Endpoint) -> Bool {
        switch endpoint {
        case .login, .users, .googleAuth, .appleAuth, .refresh, .logout, .forgotPassword, .resetPassword, .changePassword, .resendVerification, .verifyEmail:
            return true
        default:
            return false
        }
    }
}

private struct RefreshOperation {
    let id: UUID
    let task: Task<RefreshResponse, Error>
}

private actor RefreshCoordinator {
    private var operation: RefreshOperation?

    func run(_ body: @escaping () async throws -> RefreshResponse) async throws -> RefreshResponse {
        if let activeOperation = operation {
            do {
                let result = try await activeOperation.task.value
                return result
            } catch {
                if operation?.id == activeOperation.id {
                    operation = nil
                }
                throw error
            }
        }

        let id = UUID()
        let task = Task {
            try await body()
        }
        let newOperation = RefreshOperation(id: id, task: task)
        operation = newOperation

        do {
            let result = try await task.value
            if operation?.id == id {
                operation = nil
            }
            return result
        } catch {
            if operation?.id == id {
                operation = nil
            }
            throw error
        }
    }
}

private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ value: Encodable) {
        self._encode = value.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

struct EmptyResponse: Decodable, Equatable {}
