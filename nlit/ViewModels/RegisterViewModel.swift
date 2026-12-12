import Foundation
import Combine
import SwiftUI

@MainActor
final class RegisterViewModel: ObservableObject {

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?

    @Published var showPassword: Bool = false
    @Published var showConfirmPassword: Bool = false
    @Published var agreedToTerms: Bool = false

    private let authService: AuthService
    private let appState: AppState

    @MainActor
    convenience init() {
        self.init(authService: .shared, appState: .shared)
    }

    init(authService: AuthService, appState: AppState) {
        self.authService = authService
        self.appState = appState
    }

    var canSubmit: Bool {
        return !isLoading
            && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && !confirmPassword.isEmpty
            && agreedToTerms
            && emailError == nil
            && passwordError == nil
            && confirmPasswordError == nil
    }

    var passwordStrength: (score: Int, label: String, color: ColorName) {
        return PasswordValidator.strength(password)
    }

    func validateEmailOnChange() {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            emailError = nil
        } else if !EmailValidator.isValid(trimmed) {
            emailError = "Please enter a valid email address"
        } else {
            emailError = nil
        }
    }

    func validatePasswordOnChange() {
        if password.isEmpty {
            passwordError = nil
        } else if !PasswordValidator.isValidLength(password) {
            passwordError = "Password must be \(PasswordValidator.minLength)-\(PasswordValidator.maxLength) characters"
        } else {
            passwordError = nil
        }

        if !confirmPassword.isEmpty {
            validateConfirmPasswordOnChange()
        }
    }

    func validateConfirmPasswordOnChange() {
        if confirmPassword.isEmpty {
            confirmPasswordError = nil
        } else if confirmPassword != password {
            confirmPasswordError = "Passwords do not match"
        } else {
            confirmPasswordError = nil
        }
    }

    func validateAll() -> Bool {
        var isValid = true

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.isEmpty {
            emailError = "Email is required"
            isValid = false
        } else if !EmailValidator.isValid(trimmedEmail) {
            emailError = "Please enter a valid email address"
            isValid = false
        } else {
            emailError = nil
        }

        if password.isEmpty {
            passwordError = "Password is required"
            isValid = false
        } else if !PasswordValidator.isValidLength(password) {
            passwordError = "Password must be \(PasswordValidator.minLength)-\(PasswordValidator.maxLength) characters"
            isValid = false
        } else {
            passwordError = nil
        }

        if confirmPassword.isEmpty {
            confirmPasswordError = "Please confirm your password"
            isValid = false
        } else if confirmPassword != password {
            confirmPasswordError = "Passwords do not match"
            isValid = false
        } else {
            confirmPasswordError = nil
        }

        if !agreedToTerms {
            isValid = false
        }

        return isValid
    }

    func submit() async -> Bool {
        errorMessage = nil
        successMessage = nil

        guard validateAll() else {
            return false
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

            let response = try await authService.register(
                email: trimmedEmail,
                password: password,
                language: appState.appLocale.rawValue
            )

            // Store the auth token and user in app state
            appState.setAuthToken(
                response.accessToken,
                expiresIn: response.expiresIn,
                refreshToken: response.refreshToken
            )
            appState.setUser(response.user)

            successMessage = "Account created successfully! You are now signed in."
            return true

        } catch let error as AppError {
            handleAppError(error)
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func handleAppError(_ error: AppError) {
        errorMessage = error.localizedDescription

        let fieldErrors = error.fieldErrors
        if !fieldErrors.isEmpty {
            emailError = fieldErrors["email"] ?? fieldErrors["Email"]
            passwordError = fieldErrors["password"] ?? fieldErrors["Password"]
            confirmPasswordError = fieldErrors["confirmPassword"]
                ?? fieldErrors["confirm_password"]
                ?? fieldErrors["password_confirmation"]
                ?? fieldErrors["Confirm Password"]
        }
    }

    func clearAll() {
        email = ""
        password = ""
        confirmPassword = ""
        emailError = nil
        passwordError = nil
        confirmPasswordError = nil
        errorMessage = nil
        successMessage = nil
        showPassword = false
        showConfirmPassword = false
        agreedToTerms = false
    }
}
