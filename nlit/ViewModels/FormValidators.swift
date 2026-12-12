import Foundation
import Combine

enum FormField: String {
    case name
    case email
    case password
    case confirmPassword
}

enum EmailValidator {
    static let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$"#

    static func isValid(_ email: String) -> Bool {
        let predicate = NSPredicate(format: "SELF MATCHES %@", pattern)
        return predicate.evaluate(with: email)
    }
}

enum PasswordValidator {
    static let minLength = 8
    static let maxLength = 128

    static func isValidLength(_ password: String) -> Bool {
        return password.count >= minLength && password.count <= maxLength
    }

    static func hasUppercase(_ password: String) -> Bool {
        return password.contains { $0.isUppercase }
    }

    static func hasLowercase(_ password: String) -> Bool {
        return password.contains { $0.isLowercase }
    }

    static func hasDigit(_ password: String) -> Bool {
        return password.contains { $0.isWholeNumber }
    }

    static func hasSpecialCharacter(_ password: String) -> Bool {
        let specialChars = CharacterSet(charactersIn: "!@#$%^&*()-_=+[]{};:,.<>?/|\\~`")
        return password.rangeOfCharacter(from: specialChars) != nil
    }

    static func strength(_ password: String) -> (score: Int, label: String, color: ColorName) {
        var score = 0
        if isValidLength(password) { score += 1 }
        if hasUppercase(password) { score += 1 }
        if hasLowercase(password) { score += 1 }
        if hasDigit(password) { score += 1 }
        if hasSpecialCharacter(password) { score += 1 }

        switch score {
        case 0...1:
            return (score, "Weak", .red)
        case 2...3:
            return (score, "Fair", .orange)
        case 4:
            return (score, "Good", .yellow)
        case 5:
            return (score, "Strong", .green)
        default:
            return (score, "Weak", .red)
        }
    }
}

enum ColorName {
    case red
    case orange
    case yellow
    case green
}
