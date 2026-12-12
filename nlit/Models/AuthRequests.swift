import Foundation

struct ApiResponse<T: Decodable>: Decodable {
    let success: Bool
    let message: String
    let data: T?
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct ForgotPasswordRequest: Codable {
    let email: String
}

struct ResetPasswordRequest: Codable {
    let token: String
    let newPassword: String
}

struct ChangePasswordRequest: Codable {
    let oldPassword: String
    let newPassword: String
}

struct ResendVerificationRequest: Codable {
    let email: String
}

struct VerifyEmailRequest: Codable {
    let token: String
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let language: String
}

struct UpdateCurrencyRequest: Codable {
    let currency: String
}

struct UpdateLanguageRequest: Codable {
    let language: String
}

struct DeleteAccountRequest: Codable {
    let email: String
}

struct LoginResponse: Codable, Equatable {
    let accessToken: String
    let refreshToken: String?
    let tokenType: String
    let expiresIn: Int64
    let user: User

    enum CodingKeys: String, CodingKey {
        case accessToken = "accessToken"
        case refreshToken = "refreshToken"
        case tokenType = "tokenType"
        case expiresIn = "expiresIn"
        case user
    }
}

struct RefreshResponse: Codable, Equatable {
    let accessToken: String
    let refreshToken: String?
    let tokenType: String?
    let expiresIn: Int64

    enum CodingKeys: String, CodingKey {
        case accessToken = "accessToken"
        case refreshToken = "refreshToken"
        case tokenType = "tokenType"
        case expiresIn = "expiresIn"
    }
}

struct LogoutRequest: Codable {}

struct APIErrorResponse: Codable {
    let message: String
    let errors: [String: [String]]?
}
