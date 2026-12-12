import Foundation
import AuthenticationServices

// MARK: - Public Types

struct GoogleAuthResult {
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int
    let user: GoogleUserInfo
}

struct GoogleTokenResponse: Codable {
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int
    let tokenType: String
    let scope: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case tokenType = "token_type"
        case scope
    }
}

struct GoogleUserInfo: Codable {
    let sub: String
    let name: String?
    let givenName: String?
    let familyName: String?
    let picture: String?
    let email: String
    let emailVerified: Bool
    let currency: String?
    let language: String?

    enum CodingKeys: String, CodingKey {
        case sub
        case name
        case givenName = "given_name"
        case familyName = "family_name"
        case picture
        case email
        case emailVerified = "email_verified"
        case currency
        case language
    }
}

struct BackendAuthResponse: Codable {
    let success: Bool
    let message: String?
    let data: BackendAuthData?
}

struct BackendAuthData: Codable {
    let user: BackendUser
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int

    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "accessToken"
        case refreshToken = "refreshToken"
        case expiresIn = "expiresIn"
    }
}

struct BackendUser: Codable {
    let id: String
    let email: String
    let name: String?
    let avatarUrl: String?
    let createdAt: String
    let updatedAt: String
    let currency: String?
    let language: String?
}

enum GoogleOAuthError: LocalizedError {
    case invalidURL
    case cancelled
    case noCallbackURL
    case invalidCallback
    case serverError(String)
    case noToken
    case invalidResponse
    case backendAuthFailed(Int, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid authorization URL"
        case .cancelled: return "Sign in was cancelled"
        case .noCallbackURL: return "No callback URL received"
        case .invalidCallback: return "Invalid callback URL"
        case .serverError(let error): return "Google returned error: \(error)"
        case .noToken: return "No access token received"
        case .invalidResponse: return "Invalid token response"
        case .backendAuthFailed(let status, let body): return "Backend auth failed with status: \(status): \(body)"
        }
    }
}

// MARK: - GoogleOAuthService

final class GoogleOAuthService: NSObject {
    static let shared = GoogleOAuthService()

    private let clientId = "000000000000-placeholder.apps.googleusercontent.com"
    private let redirectUri = "\(APIConfiguration.baseURL)/auth/google/callback/"
    private let scope = "openid profile email"
    private let authorizationEndpoint = "https://accounts.google.com/o/oauth2/v2/auth"

    private var continuation: CheckedContinuation<GoogleAuthResult, Error>?
    private var session: ASWebAuthenticationSession?

    private override init() {}

    func signInWithGoogle() async throws -> GoogleAuthResult {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            startAuthorization()
        }
    }

    private func startAuthorization() {
        var components = URLComponents(string: authorizationEndpoint)!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "redirect_uri", value: redirectUri),
            URLQueryItem(name: "response_type", value: "token"),
            URLQueryItem(name: "scope", value: scope),
            URLQueryItem(name: "prompt", value: "select_account"),
            URLQueryItem(name: "state", value: "nlit-mobile"),
        ]

        guard let authURL = components.url else {
            continuation?.resume(throwing: GoogleOAuthError.invalidURL)
            continuation = nil
            return
        }

        session = ASWebAuthenticationSession(url: authURL, callbackURLScheme: "nlit") { [weak self] callbackURL, error in
            guard let self = self else { return }

            if let error = error {
                if let authError = error as? ASWebAuthenticationSessionError,
                   authError.code == .canceledLogin {
                    self.continuation?.resume(throwing: GoogleOAuthError.cancelled)
                } else {
                    self.continuation?.resume(throwing: error)
                }
                self.continuation = nil
                self.session = nil
                return
            }

            guard let callbackURL = callbackURL else {
                self.continuation?.resume(throwing: GoogleOAuthError.noCallbackURL)
                self.continuation = nil
                self.session = nil
                return
            }

            self.handleCallback(callbackURL)
        }

        session?.presentationContextProvider = self
        session?.prefersEphemeralWebBrowserSession = false
        session?.start()
    }

private func handleCallback(_ url: URL) {
        // Access token comes in the URL host component for nlit:// scheme
        // URL format: nlit://access_token=xxx&expires_in=3600
        let scheme = url.scheme ?? ""
        let host = url.host ?? ""
        let fragment = url.fragment ?? ""
        let query = url.query ?? ""
        let path = url.path
        
        // Parse token from host (format: access_token=xxx&expires_in=3600)
        var accessToken: String?
        var expiresIn: Int = 3600
        
        // First try to parse from host
        let hostComponents = host.split(separator: "&").compactMap { pair -> (String, String)? in
            let parts = pair.split(separator: "=", maxSplits: 1)
            guard parts.count == 2 else { return nil }
            return (String(parts[0]), String(parts[1]))
        }
        
        for (key, value) in hostComponents {
            if key == "access_token" {
                accessToken = value
            } else if key == "expires_in", let intValue = Int(value) {
                expiresIn = intValue
            }
        }
        
        // If not in host, try fragment
        if accessToken == nil && !fragment.isEmpty {
            let fragmentComponents = fragment.split(separator: "&").compactMap { pair -> (String, String)? in
                let parts = pair.split(separator: "=", maxSplits: 1)
                guard parts.count == 2 else { return nil }
                return (String(parts[0]), String(parts[1]))
            }
            
            for (key, value) in fragmentComponents {
                if key == "access_token" {
                    accessToken = value
                } else if key == "expires_in", let intValue = Int(value) {
                    expiresIn = intValue
                }
            }
        }
        
        // If not in fragment, try query
        if accessToken == nil && !query.isEmpty {
            let queryComponents = query.split(separator: "&").compactMap { pair -> (String, String)? in
                let parts = pair.split(separator: "=", maxSplits: 1)
                guard parts.count == 2 else { return nil }
                return (String(parts[0]), String(parts[1]))
            }
            
            for (key, value) in queryComponents {
                if key == "access_token" {
                    accessToken = value
                } else if key == "expires_in", let intValue = Int(value) {
                    expiresIn = intValue
                }
            }
        }
        
        // Also check if error in host
        for (key, value) in hostComponents {
            if key == "error" {
                continuation?.resume(throwing: GoogleOAuthError.serverError(value))
                continuation = nil
                session = nil
                return
            }
        }
        
        guard let token = accessToken else {
            continuation?.resume(throwing: GoogleOAuthError.noToken)
            continuation = nil
            session = nil
            return
        }

        Task {
            do {
                let result = try await callBackendAuth(accessToken: token, expiresIn: expiresIn)
                continuation?.resume(returning: result)
            } catch {
                continuation?.resume(throwing: error)
            }
            continuation = nil
            session = nil
        }
    }

    private func callBackendAuth(accessToken: String, expiresIn: Int) async throws -> GoogleAuthResult {
        var request = URLRequest(url: Endpoint.googleAuth.url)
        request.httpMethod = Endpoint.googleAuth.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GoogleOAuthError.invalidResponse
        }

        let responseBody = String(data: data, encoding: .utf8) ?? "Unable to decode response"

        guard httpResponse.statusCode == 200 else {
            throw GoogleOAuthError.backendAuthFailed(httpResponse.statusCode, responseBody)
        }

        let backendResponse = try JSONDecoder().decode(BackendAuthResponse.self, from: data)

        guard let authData = backendResponse.data else {
            throw GoogleOAuthError.invalidResponse
        }

        // Convert BackendUser to GoogleUserInfo
        let googleUserInfo = GoogleUserInfo(
            sub: authData.user.id,
            name: authData.user.name,
            givenName: nil,
            familyName: nil,
            picture: authData.user.avatarUrl,
            email: authData.user.email,
            emailVerified: true,
            currency: authData.user.currency,
            language: authData.user.language
        )

        return GoogleAuthResult(
            accessToken: authData.accessToken,
            refreshToken: authData.refreshToken,
            expiresIn: authData.expiresIn,
            user: googleUserInfo
        )
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding

extension GoogleOAuthService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return ASPresentationAnchor()
    }
}
