import Foundation

struct APIConfiguration {
    #if DEBUG
    static let baseURL = URL(string: "https://example.com")!
    #else
    static let baseURL = URL(string: "https://example.com")!
    #endif
    static let timeoutInterval: TimeInterval = 30.0
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

enum Endpoint {
    case login
    case forgotPassword
    case resetPassword
    case changePassword
    case resendVerification
    case verifyEmail
    case users
    case deleteAccount
    case updateCurrency
    case updateLanguage
    case plans
    case createPlan
    case plan(id: UUID)
    case updatePlan(id: UUID)
    case orders
    case rates
    case closePlan(id: UUID)
    case createOrder
    case updateOrder(id: UUID)
    case googleAuth
    case appleAuth
    case refresh
    case logout
    case registerApnsDevice
    case unregisterApnsDevice(token: String)

    var path: String {
        switch self {
        case .login:
            return "/api/auth/login"
        case .forgotPassword:
            return "/api/auth/forgot-password"
        case .resetPassword:
            return "/api/auth/reset-password"
        case .changePassword:
            return "/api/auth/change-password"
        case .resendVerification:
            return "/api/auth/resend-verification"
        case .verifyEmail:
            return "/api/auth/verify-email"
        case .users:
            return "/api/users"
        case .deleteAccount:
            return "/api/users/me"
        case .updateCurrency:
            return "/api/users/currency"
        case .updateLanguage:
            return "/api/users/language"
        case .plans, .createPlan:
            return "/api/plans"
        case .plan(let id), .updatePlan(let id):
            return "/api/plans/\(id.uuidString)"
        case .orders:
            return "/api/orders"
        case .rates:
            return "/api/rates"
        case .closePlan(let id):
            return "/api/plans/\(id.uuidString)/position-closed"
        case .createOrder:
            return "/api/orders"
        case .updateOrder(let id):
            return "/api/orders/\(id.uuidString)"
        case .googleAuth:
            return "/api/auth/google"
        case .appleAuth:
            return "/api/auth/apple"
        case .refresh:
            return "/api/auth/refresh"
        case .logout:
            return "/api/auth/logout"
        case .registerApnsDevice:
            return "/api/devices/apns"
        case .unregisterApnsDevice(let token):
            let encodedToken = token.addingPercentEncoding(
                withAllowedCharacters: .urlPathAllowed
            ) ?? token
            return "/api/devices/apns/\(encodedToken)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .login, .forgotPassword, .resetPassword, .changePassword, .resendVerification, .verifyEmail, .users, .createPlan, .createOrder, .googleAuth, .appleAuth, .refresh, .logout, .registerApnsDevice:
            return .post
        case .unregisterApnsDevice, .deleteAccount:
            return .delete
        case .updateCurrency, .updateLanguage:
            return .patch
        case .plans, .plan, .orders, .rates:
            return .get
        case .updatePlan:
            return .patch
        case .closePlan:
            return .patch
        case .updateOrder:
            return .put
        }
    }

    var url: URL {
        return APIConfiguration.baseURL.appendingPathComponent(path)
    }
}
