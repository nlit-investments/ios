import SwiftUI
import AuthenticationServices

struct ReauthenticationView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel: ReauthenticationViewModel

    init(onSuccess: @escaping () -> Void) {
        let viewModel = ReauthenticationViewModel()
        viewModel.onSuccess = onSuccess
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                if viewModel.showLoginForm {
                    Section {
                        FormTextField(
                            title: appState.localized("Email address"),
                            placeholder: "name@company.com",
                            text: $viewModel.email,
                            error: $viewModel.emailError,
                            keyboardType: .emailAddress,
                            autocapitalization: .none,
                            icon: "envelope.fill",
                            onValidate: {}
                        )
                        .submitLabel(.next)

                        FormTextField(
                            title: "Password",
                            placeholder: "Enter your password",
                            text: $viewModel.password,
                            error: $viewModel.passwordError,
                            isSecure: true,
                            showSecure: $viewModel.showPassword,
                            icon: "lock.fill",
                            onValidate: {}
                        )
                        .submitLabel(.done)
                    }
                } else {
                    Section {
                        VStack(spacing: 16) {
                            Image(systemName: "faceid")
                                .font(.system(size: 48))
                                .foregroundColor(AppTheme.primary)

                            Text(appState.localized("Authenticate to continue"))
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)

                            if viewModel.isLoading {
                                ProgressView()
                                    .padding(.top, 8)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    }
                }

                if let error = viewModel.errorMessage {
                    Section {
                        AlertBanner(type: .error, message: error)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }

                Section {
                    Button(appState.localized(viewModel.showLoginForm ? "Sign In" : "Use Password Instead")) {
                        Task {
                            if viewModel.showLoginForm {
                                await viewModel.login()
                            } else {
                                viewModel.showLoginForm = true
                            }
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
                
                Section {
                    VStack {
                        TextDivider(text: appState.localized("or continue with"))
                                .listRowSeparator(.hidden)

                        HStack {
                            SocialLoginButton(provider: "Apple", iconName: "apple.logo") {
                                // Handle Apple sign-in
                            }
                            
                            SocialLoginButton(provider: "Google", iconName: "globe") {
                                Task {
                                    await viewModel.signInWithGoogle()
                                }
                            }
                            .disabled(viewModel.isLoading)
                        }
                    }
                }
            }
            .navigationTitle(appState.localized("Session Expired"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(appState.localized("Cancel")) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.start()
            }
        }
        .presentationDetents([.fraction(0.75)])
    }
}

struct ReauthenticationView_Previews: PreviewProvider {
    static var previews: some View {
        ReauthenticationView(onSuccess: {})
    }
}
