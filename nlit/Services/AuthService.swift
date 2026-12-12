import Foundation

final class AuthService {

    static let shared = AuthService()

    private let apiService: APIService

    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }

    func login(email: String, password: String) async throws -> LoginResponse {
        let request = LoginRequest(email: email, password: password)
        return try await apiService.request(
            endpoint: .login,
            body: request,
            skipTokenRefresh: true
        )
    }

    func register(email: String, password: String, language: String) async throws -> LoginResponse {
        let request = RegisterRequest(email: email, password: password, language: language)
        return try await apiService.request(
            endpoint: .users,
            body: request,
            skipTokenRefresh: true
        )
    }

    func refresh() async throws -> RefreshResponse {
        return try await refreshToken()
    }

    func refreshToken() async throws -> RefreshResponse {
        return try await apiService.refreshCurrentSession()
    }

    func loginWithApple(identityToken: String) async throws -> LoginResponse {
        return try await apiService.request(
            endpoint: .appleAuth,
            suppress401Notification: true,
            headers: ["Authorization": "Bearer \(identityToken)"],
            skipTokenRefresh: true
        )
    }

    func updateCurrency(currency: String) async throws -> User {
        let request = UpdateCurrencyRequest(currency: currency)
        return try await apiService.request(
            endpoint: .updateCurrency,
            body: request,
            suppress401Notification: true
        )
    }

    func updateLanguage(language: String) async throws -> User {
        let request = UpdateLanguageRequest(language: language)
        return try await apiService.request(
            endpoint: .updateLanguage,
            body: request,
            suppress401Notification: true
        )
    }

    func deleteAccount(email: String) async throws {
        let _: EmptyResponse = try await apiService.request(
            endpoint: .deleteAccount,
            body: DeleteAccountRequest(email: email)
        )
    }

    func forgotPassword(email: String) async throws -> String {
        let response: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .forgotPassword,
            body: ForgotPasswordRequest(email: email),
            skipTokenRefresh: true
        )
        return response.message
    }

    func resetPassword(token: String, newPassword: String) async throws -> String {
        let response: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .resetPassword,
            body: ResetPasswordRequest(token: token, newPassword: newPassword),
            skipTokenRefresh: true
        )
        return response.message
    }

    func resendVerification(email: String) async throws -> String {
        let response: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .resendVerification,
            body: ResendVerificationRequest(email: email),
            skipTokenRefresh: true
        )
        return response.message
    }

    func verifyEmail(token: String) async throws -> String {
        let response: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .verifyEmail,
            body: VerifyEmailRequest(token: token),
            skipTokenRefresh: true
        )
        return response.message
    }

    func changePassword(oldPassword: String, newPassword: String) async throws -> String {
        let response: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .changePassword,
            body: ChangePasswordRequest(oldPassword: oldPassword, newPassword: newPassword),
            suppress401Notification: true
        )
        return response.message
    }

    func registerApnsDevice(token: String, environment: String) async throws -> ApnsDeviceResponse {
        let request = RegisterApnsDeviceRequest(token: token, environment: environment)
        let response: ApiResponse<ApnsDeviceResponse> = try await apiService.request(
            endpoint: .registerApnsDevice,
            body: request,
            suppress401Notification: true
        )
        guard let device = response.data else {
            throw AppError.serverError("APNs device registration response was incomplete", 200)
        }
        return device
    }

    func unregisterApnsDevice(token: String) async throws {
        let _: ApiResponse<EmptyResponse> = try await apiService.request(
            endpoint: .unregisterApnsDevice(token: token),
            suppress401Notification: true
        )
    }

    func logout() async {
        var headers: [String: String] = [:]
        if let accessToken = apiService.currentAccessToken {
            headers["Authorization"] = "Bearer \(accessToken)"
        }
        if let refreshToken = apiService.currentRefreshToken {
            headers["X-Refresh-Token"] = refreshToken
        }

        do {
            let _: ApiResponse<EmptyResponse> = try await apiService.request(
                endpoint: .logout,
                body: LogoutRequest(),
                suppress401Notification: true,
                headers: headers,
                skipTokenRefresh: true
            )
        } catch {
            return
        }
    }
}
