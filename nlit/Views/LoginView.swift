import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = LoginViewModel()
    @EnvironmentObject private var appState: AppState
    @State private var showForgotPassword = false
    @State private var showDemo = false

    let onNavigateToRegister: () -> Void
    let onLoginSuccess: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                headerSection
                    .padding(.top, 60)
                    .padding(.horizontal, AppTheme.padding)

                Text(appState.localized("Welcome Back"))
                    .font(.body)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.top, AppTheme.padding)
                    .padding(.bottom, 8)

                VStack(alignment: .leading, spacing: AppTheme.spacing) {
                    if let error = viewModel.errorMessage {
                        AlertBanner(type: .error, message: error)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    if let success = viewModel.successMessage {
                        AlertBanner(type: .success, message: success)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    FormTextField(
                        title: appState.localized("Email"),
                        placeholder: "name@company.com",
                        text: $viewModel.email,
                        error: $viewModel.emailError,
                        keyboardType: .emailAddress,
                        autocapitalization: .none,
                        icon: "envelope.fill",
                        onValidate: viewModel.validateEmailOnChange
                    )
                    .submitLabel(.next)

                    FormTextField(
                        title: appState.localized("Password"),
                        placeholder: appState.localized("Enter your password"),
                        text: $viewModel.password,
                        error: $viewModel.passwordError,
                        isSecure: true,
                        showSecure: $viewModel.showPassword,
                        icon: "lock.fill",
                        onValidate: viewModel.validatePasswordOnChange
                    )
                    .submitLabel(.done)

//                    optionsRow

                    PrimaryButton(
                        title: appState.localized("Sign In"),
                        isLoading: viewModel.isLoading,
                        enabled: viewModel.canSubmit
                    ) {
                        Task {
                            let success = await viewModel.submit()
                            if success {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    onLoginSuccess()
                                }
                            }
                        }
                    }

                    if viewModel.isBiometricAvailable && viewModel.hasStoredCredentials {
                        biometricButton
                    }

                    forgotPasswordButton

                    TextDivider(text: appState.localized("or continue with"))

                    HStack(spacing: AppTheme.spacing) {
                        SocialLoginButton(provider: "Apple", iconName: "apple.logo") {
                            Task {
                                await viewModel.signInWithApple()
                            }
                        }

                        SocialLoginButton(provider: "Google", iconName: "globe") {
                            Task {
                                await viewModel.signInWithGoogle()
                            }
                        }
                    }

                    registerPrompt
                }
                .padding(AppTheme.padding)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge)
                        .fill(AppTheme.surface)
                        .shadow(
                            color: AppTheme.shadowColor,
                            radius: AppTheme.shadowRadius,
                            x: 0,
                            y: AppTheme.shadowY
                        )
                )
                .padding(.horizontal, AppTheme.padding)
                .padding(.bottom, 40)
            }
            .animation(.easeInOut(duration: 0.3), value: viewModel.errorMessage)
            .animation(.easeInOut(duration: 0.3), value: viewModel.successMessage)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            viewModel.onAppear()
        }
        .onChange(of: viewModel.didAuthenticate) { authenticated in
            if authenticated {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    onLoginSuccess()
                }
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
        }
        .sheet(isPresented: $showDemo) {
            DemoView()
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            PhilosophyQuoteCard(
                text: appState.localized("Be no-mind when the crowd is busy overthinking.")
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var optionsRow: some View {
        HStack {
            Button(action: { viewModel.rememberMe.toggle() }) {
                HStack(spacing: 10) {
                    Image(systemName: viewModel.rememberMe
                          ? "checkmark.square.fill"
                          : "square")
                        .font(.system(size: 20))
                        .foregroundColor(viewModel.rememberMe
                                         ? AppTheme.primary
                                         : AppTheme.textTertiary)
                    Text(appState.localized("Remember me"))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    private var biometricButton: some View {
        Button(action: {
            Task { await viewModel.useBiometricLogin() }
        }) {
            HStack(spacing: 10) {
                if viewModel.isBiometricAuthenticating {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: "faceid")
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(appState.localized("Sign in with Face ID"))
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundColor(AppTheme.primary)
            .background(AppTheme.primaryLight)
            .cornerRadius(AppTheme.cornerRadius)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isBiometricAuthenticating)
    }

    private var forgotPasswordButton: some View {
        HStack {
            Spacer()
            Button(action: { showForgotPassword = true }) {
                Text(appState.localized("Forgot password?"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.primary)
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showForgotPassword) {
            ForgotPasswordView()
        }
    }

    private var registerPrompt: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Spacer()
                Text(appState.localized("Don't have an account?"))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                Button(action: onNavigateToRegister) {
                    Text(appState.localized("Create one"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.primary)
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.vertical, 4)

            Button(action: { showDemo = true }) {
                Text(appState.localized("View Demo"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(AppTheme.cornerRadius)
            }
            .buttonStyle(.plain)
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(
            onNavigateToRegister: {},
            onLoginSuccess: {}
        )
        .environmentObject(AppState.shared)
    }
}
