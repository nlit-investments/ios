import Foundation
import Combine
import SwiftUI
import LocalAuthentication
import AuthenticationServices

@MainActor
final class LoginViewModel: ObservableObject {

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = true

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    @Published var emailError: String?
    @Published var passwordError: String?

    @Published var showPassword: Bool = false

    @Published var isBiometricAvailable: Bool = false
    @Published var isBiometricAuthenticating: Bool = false
    @Published var hasStoredCredentials: Bool = false
    @Published var didAuthenticate: Bool = false

    private let authService: AuthService
    private let appState: AppState

    @MainActor
    convenience init() {
        self.init(authService: .shared, appState: .shared)
    }

    init(authService: AuthService, appState: AppState) {
        self.authService = authService
        self.appState = appState

        let credentials = CredentialStore.shared.load()
        hasStoredCredentials = credentials != nil
        // Prefill the email so the user doesn't have to retype it
        email = credentials?.email ?? ""
        isBiometricAvailable = BiometricAuth.shared.canUseBiometrics()
    }

    var canSubmit: Bool {
        return !isLoading
            && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && emailError == nil
            && passwordError == nil
    }

    func validateEmailOnChange() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.isEmpty {
            emailError = nil
        } else if !EmailValidator.isValid(trimmedEmail) {
            emailError = "Please enter a valid email address"
        } else {
            emailError = nil
        }
    }

    func validatePasswordOnChange() {
        if password.isEmpty {
            passwordError = nil
        } else if password.count < 1 {
            passwordError = "Password is required"
        } else {
            passwordError = nil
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
        } else {
            passwordError = nil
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
            let response = try await authService.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )

            // Store the auth token and user in app state
            appState.setAuthToken(
                response.accessToken,
                expiresIn: response.expiresIn,
                refreshToken: response.refreshToken
            )
            appState.setUser(response.user)

            // Persist credentials so the user can sign in with Face ID / Touch ID
            // next time (only when "Remember me" is enabled)
            let emailValue = email.trimmingCharacters(in: .whitespacesAndNewlines)
            if rememberMe {
                CredentialStore.shared.save(Credentials(email: emailValue, password: password))
                hasStoredCredentials = true
            } else {
                CredentialStore.shared.delete()
                hasStoredCredentials = false
            }

            successMessage = "Login successful!"
            
            // Re-register device token with the new user account
            await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
            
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
        }
    }

    // MARK: - Biometric sign-in

    /// Called when the login screen appears. If credentials are stored and
    /// biometrics are available, prompt for Face ID / Touch ID and, on success,
    /// sign in automatically. On any failure we silently fall back to the
    /// normal login form (with the email prefilled).
    func onAppear() {
        isBiometricAvailable = BiometricAuth.shared.canUseBiometrics()
        hasStoredCredentials = CredentialStore.shared.load() != nil

        guard isBiometricAvailable, let credentials = CredentialStore.shared.load() else {
            return
        }

        Task {
            await authenticateWithBiometrics(credentials: credentials)
        }
    }

    /// Manually triggered biometric sign-in (e.g. from a "Sign in with Face ID" button).
    func useBiometricLogin() async {
        guard let credentials = CredentialStore.shared.load() else {
            errorMessage = "No saved credentials found. Please sign in manually."
            return
        }
        await authenticateWithBiometrics(credentials: credentials)
    }

    private func authenticateWithBiometrics(credentials: Credentials) async {
        isBiometricAuthenticating = true
        defer { isBiometricAuthenticating = false }

        let granted = await BiometricAuth.shared.authenticate(
            reason: "Log in to your nlit account"
        )

        // Fallback to normal login if Face ID / Touch ID fails or is cancelled
        guard granted else {
            email = credentials.email
            return
        }

        email = credentials.email
        password = credentials.password
        let success = await submit()
        if success {
            didAuthenticate = true
        }
    }

    func clearAll() {
        email = ""
        password = ""
        emailError = nil
        passwordError = nil
        errorMessage = nil
        successMessage = nil
        showPassword = false
    }

    // MARK: - Google Sign In

    func signInWithGoogle() async {
        errorMessage = nil
        successMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await GoogleOAuthService.shared.signInWithGoogle()
            appState.loginWithGoogle(user: result.user, tokens: result)
            successMessage = "Google sign-in successful!"
            
            // Re-register device token with the new user account
            await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
        } catch let error as GoogleOAuthError {
            handleGoogleOAuthError(error)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handleGoogleOAuthError(_ error: GoogleOAuthError) {
        switch error {
        case .cancelled:
            // User cancelled, don't show error
            break
        default:
            errorMessage = error.localizedDescription
        }
    }

    func signInWithApple() async {
        errorMessage = nil
        successMessage = nil
        didAuthenticate = false
        isLoading = true
        defer { isLoading = false }

        do {
            let credential = try await AppleSignInService.shared.signInWithApple()
            guard let identityTokenData = credential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8),
                  !identityToken.isEmpty else {
                errorMessage = "Apple identity token is required"
                return
            }

            let response = try await authService.loginWithApple(identityToken: identityToken)
            appState.loginWithApple(response: response)
            successMessage = "Apple sign-in successful!"
            didAuthenticate = true
            
            // Re-register device token with the new user account
            await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
        } catch let error as ASAuthorizationError {
            if error.code != .canceled {
                errorMessage = error.localizedDescription
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
