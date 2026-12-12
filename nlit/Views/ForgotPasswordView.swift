import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @State private var email = ""
    @State private var isLoading = false
    @State private var message: String?
    @State private var errorMessage: String?

    private var isValid: Bool {
        EmailValidator.isValid(email.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(appState.localized("Enter your email address and we will send you a password reset link."))
                        .foregroundStyle(.secondary)
                    TextField(appState.localized("Email address"), text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(AppTheme.success)
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(AppTheme.error)
                    }
                }
            }
            .navigationTitle(appState.localized("Forgot password"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.localized("Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Button(appState.localized("Send link")) {
                            Task { await submit() }
                        }
                        .disabled(!isValid)
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
    }

    private func submit() async {
        guard isValid else { return }
        isLoading = true
        message = nil
        errorMessage = nil

        do {
            let response = try await AuthService.shared.forgotPassword(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            message = response
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordView()
            .environmentObject(AppState.shared)
    }
}
