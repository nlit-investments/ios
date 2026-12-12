import Foundation
import Combine
import SwiftUI
import LocalAuthentication
import AuthenticationServices

final class ReauthenticationViewModel: ObservableObject {

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var showPassword: Bool = false

    @Published var emailError: String?
    @Published var passwordError: String?

    @Published var showLoginForm: Bool = false

    var onSuccess: (() -> Void)?

    private let authService = AuthService.shared
    private let credentialStore = CredentialStore.shared
    private let biometricAuth = BiometricAuth.shared

    func start() {
        guard let credentials = credentialStore.load() else {
            showLoginForm = true
            return
        }

        Task {
            let granted = await biometricAuth.authenticate(
                reason: "Log in to continue creating your plan"
            )
            guard granted else {
                await MainActor.run {
                    showLoginForm = true
                    email = credentials.email
                }
                return
            }

            await performLogin(email: credentials.email, password: credentials.password)
        }
    }

    func login() async {
        errorMessage = nil
        emailError = nil
        passwordError = nil

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.isEmpty {
            emailError = "Email is required"
            return
        } else if !EmailValidator.isValid(trimmedEmail) {
            emailError = "Please enter a valid email address"
            return
        }

        if password.isEmpty {
            passwordError = "Password is required"
            return
        }

        await performLogin(email: trimmedEmail, password: password)
    }

    func signInWithGoogle() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await GoogleOAuthService.shared.signInWithGoogle()
            AppState.shared.loginWithGoogle(user: result.user, tokens: result)
            await MainActor.run {
                onSuccess?()
            }
        } catch let error as GoogleOAuthError {
            await handleGoogleOAuthError(error)
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func handleGoogleOAuthError(_ error: GoogleOAuthError) async {
        await MainActor.run {
            switch error {
            case .cancelled:
                // User cancelled, don't show error
                break
            default:
                errorMessage = error.localizedDescription
            }
        }
    }

    private func performLogin(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await authService.login(email: email, password: password)
            AppState.shared.setAuthToken(
                response.accessToken,
                expiresIn: response.expiresIn,
                refreshToken: response.refreshToken
            )
            AppState.shared.setUser(response.user)
            await MainActor.run {
                onSuccess?()
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
}
