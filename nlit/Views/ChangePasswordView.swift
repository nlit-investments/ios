import SwiftUI

struct ChangePasswordView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var showReauthentication: Bool = false

    private var isValid: Bool {
        oldPassword.isEmpty == false &&
        newPassword.count >= 8 &&
        newPassword.count <= 100 &&
        newPassword.range(of: "[A-Z]", options: .regularExpression) != nil &&
        newPassword.range(of: "[a-z]", options: .regularExpression) != nil &&
        newPassword.range(of: "[0-9]", options: .regularExpression) != nil &&
        newPassword.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil &&
        newPassword != oldPassword &&
        newPassword == confirmPassword
    }

    private var samePasswordError: String? {
        guard !newPassword.isEmpty, !oldPassword.isEmpty, newPassword == oldPassword else { return nil }
        return "New password must be different from current password"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Change Password") {
                    SecureField("Current password", text: $oldPassword)
                    SecureField("New password", text: $newPassword)
                    SecureField("Confirm new password", text: $confirmPassword)
                }

                Section("Password requirements") {
                    VStack(alignment: .leading, spacing: 4) {
                        requirementRow(items: [
                            ("At least 8 characters", newPassword.count >= 8),
                            ("One uppercase letter", newPassword.range(of: "[A-Z]", options: .regularExpression) != nil)
                        ])
                        requirementRow(items: [
                            ("One lowercase letter", newPassword.range(of: "[a-z]", options: .regularExpression) != nil),
                            ("One number", newPassword.range(of: "[0-9]", options: .regularExpression) != nil)
                        ])
                        requirementRow(items: [
                            ("One special character", newPassword.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil),
                            ("Passwords match", !confirmPassword.isEmpty && newPassword == confirmPassword)
                        ])
                    }
                }

                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(AppTheme.error) }
                }
                if let message = samePasswordError {
                    Section { Text(message).foregroundStyle(AppTheme.error) }
                }
                if let successMessage {
                    Section { Text(successMessage).foregroundStyle(AppTheme.success) }
                }
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Button("Save") { Task { await submit() } }
                            .disabled(!isValid)
                    }
                }
            }
            .sheet(isPresented: $showReauthentication) {
                ReauthenticationView {
                    showReauthentication = false
                    Task {
                        await submit()
                    }
                }
            }
        }
        .presentationDetents([.fraction(0.6)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
    }

    private func requirementRow(items: [(text: String, met: Bool)]) -> some View {
        HStack(spacing: 16) {
            ForEach(items, id: \.text) { item in
                HStack(spacing: 6) {
                    Image(systemName: item.met ? "checkmark.circle.fill" : "circle")
                        .font(.caption2)
                        .foregroundColor(item.met ? AppTheme.success : AppTheme.textTertiary)
                    Text(item.text)
                        .font(.caption2)
                        .foregroundColor(item.met ? AppTheme.textSecondary : AppTheme.textTertiary)
                        .lineLimit(1)
                }
                .animation(.easeInOut(duration: 0.2), value: item.met)
            }
        }
    }

    private func submit() async {
        guard isValid else { return }
        isLoading = true
        errorMessage = nil
        successMessage = nil

        do {
            successMessage = try await AuthService.shared.changePassword(
                oldPassword: oldPassword,
                newPassword: newPassword
            )
            oldPassword = ""
            newPassword = ""
            confirmPassword = ""
            
            // Logout after successful password change
            await appState.logoutAndRevoke()
            dismiss()
        } catch let error as AppError {
            errorMessage = error.localizedDescription
            if case .unauthorized(let message) = error,
               message == "Full authentication is required to access this resource" {
                showReauthentication = true
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

struct ChangePasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ChangePasswordView()
    }
}
