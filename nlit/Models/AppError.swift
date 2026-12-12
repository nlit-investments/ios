import Foundation

enum AppError: LocalizedError, Equatable {
    case networkError(String)
    case serverError(String, Int)
    case validationError([String: String])
    case unauthorized(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return NSLocalizedString(message, comment: "")
        case .serverError(let message, _):
            return NSLocalizedString(message, comment: "")
        case .validationError:
            return NSLocalizedString("Please check the form for errors.", comment: "")
        case .unauthorized(let message):
            return NSLocalizedString(message, comment: "")
        case .unknown(let message):
            return NSLocalizedString(message, comment: "")
        }
    }

    var fieldErrors: [String: String] {
        switch self {
        case .validationError(let errors):
            return errors
        default:
            return [:]
        }
    }
}
