import SwiftUI

struct RegisterView: View {

    @StateObject private var loginViewModel = LoginViewModel()
    @StateObject private var viewModel = RegisterViewModel()
    @EnvironmentObject private var appState: AppState
    @State private var showDemo = false
    @State private var activeLegalDocument: LegalDocumentType?

    let onNavigateToLogin: () -> Void
    let onRegisterSuccess: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                headerSection
                    .padding(.top, 52)
                    .padding(.horizontal, AppTheme.padding)

                Text(appState.localized("Set up your account in less than a minute."))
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

                    VStack(alignment: .leading, spacing: AppTheme.spacingSmall) {
                        FormTextField(
                            title: appState.localized("Password"),
                            placeholder: appState.localized("Create a strong password"),
                            text: $viewModel.password,
                            error: $viewModel.passwordError,
                            isSecure: true,
                            showSecure: $viewModel.showPassword,
                            icon: "lock.fill",
                            onValidate: viewModel.validatePasswordOnChange
                        )
                        .submitLabel(.next)

                        passwordStrengthSection
                    }

                    FormTextField(
                        title: appState.localized("Confirm Password"),
                        placeholder: appState.localized("Re-enter your password"),
                        text: $viewModel.confirmPassword,
                        error: $viewModel.confirmPasswordError,
                        isSecure: true,
                        showSecure: $viewModel.showConfirmPassword,
                        icon: "lock.shield.fill",
                        onValidate: viewModel.validateConfirmPasswordOnChange
                    )
                    .submitLabel(.done)

                    termsAndConditionsToggle

                    PrimaryButton(
                        title: appState.localized("Create Account"),
                        isLoading: viewModel.isLoading,
                        enabled: viewModel.canSubmit
                    ) {
                        Task {
                            let success = await viewModel.submit()
                            if success {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                    onRegisterSuccess()
                                }
                            }
                        }
                    }

                    TextDivider(text: appState.localized("or continue with"))

                    HStack(spacing: AppTheme.spacing) {
                        SocialLoginButton(provider: "Apple", iconName: "apple.logo") {
                            // Handle Apple sign-in
                        }

                        SocialLoginButton(provider: "Google", iconName: "globe") {
                            // Handle Google sign-in
                            Task {
                                await loginViewModel.signInWithGoogle()
                            }
                        }
                    }

                    loginPrompt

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
        .sheet(item: $activeLegalDocument) { document in
            LegalDocumentModalView(document: document)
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

    private var passwordStrengthSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !viewModel.password.isEmpty {
                HStack(spacing: 8) {
                    strengthBars
                    Text(appState.localized(viewModel.passwordStrength.label))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Color(viewModel.passwordStrength.color))
                }
                .padding(.top, 2)
            }

            requirementsList
                .padding(.top, 4)
        }
    }

    private var strengthBars: some View {
        HStack(spacing: 4) {
            ForEach(0..<5) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index < viewModel.passwordStrength.score
                          ? Color(viewModel.passwordStrength.color)
                          : AppTheme.surfaceSecondary)
                    .frame(height: 6)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.passwordStrength.score)
            }
        }
    }

    private var requirementsList: some View {
        let row1: [(text: String, met: Bool)] = [
            (appState.localized("\(PasswordValidator.minLength)+ characters"), viewModel.password.isEmpty ? false : PasswordValidator.isValidLength(viewModel.password)),
            (appState.localized("Upper & lower case"), viewModel.password.isEmpty ? false : PasswordValidator.hasUppercase(viewModel.password) && PasswordValidator.hasLowercase(viewModel.password))
        ]
        let row2: [(text: String, met: Bool)] = [
            (appState.localized("Contains a number"), viewModel.password.isEmpty ? false : PasswordValidator.hasDigit(viewModel.password)),
            (appState.localized("Contains a symbol"), viewModel.password.isEmpty ? false : PasswordValidator.hasSpecialCharacter(viewModel.password))
        ]
        return VStack(alignment: .leading, spacing: 6) {
            requirementRow(items: row1)
            requirementRow(items: row2)
        }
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

    private var termsAndConditionsToggle: some View {
        HStack(alignment: .top, spacing: 10) {
            Button(action: { viewModel.agreedToTerms.toggle() }) {
                Image(systemName: viewModel.agreedToTerms
                      ? "checkmark.square.fill"
                      : "square")
                    .font(.system(size: 20))
                    .foregroundColor(viewModel.agreedToTerms
                                     ? AppTheme.primary
                                     : AppTheme.textTertiary)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)

            Text(termsAgreementText)
                .tint(AppTheme.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.openURL, OpenURLAction { url in
                    guard url.scheme == "nlit-legal" else {
                        return .systemAction
                    }

                    switch url.host {
                    case "terms":
                        activeLegalDocument = .terms
                    case "privacy":
                        activeLegalDocument = .privacy
                    default:
                        break
                    }

                    return .handled
                })
        }
    }

    private var termsAgreementText: AttributedString {
        var text = AttributedString(appState.localized("I agree to the ") + " ")
        text.font = .subheadline
        text.foregroundColor = AppTheme.textSecondary

        var terms = AttributedString(appState.localized("Terms of Service"))
        terms.font = .subheadline.weight(.semibold)
        terms.foregroundColor = AppTheme.primary
        terms.link = URL(string: "nlit-legal://terms")

        var connector = AttributedString(" " + appState.localized(" and ") + " ")
        connector.font = .subheadline
        connector.foregroundColor = AppTheme.textSecondary

        var privacy = AttributedString(appState.localized("Privacy Policy"))
        privacy.font = .subheadline.weight(.semibold)
        privacy.foregroundColor = AppTheme.primary
        privacy.link = URL(string: "nlit-legal://privacy")

        var period = AttributedString(".")
        period.font = .subheadline
        period.foregroundColor = AppTheme.textSecondary

        text.append(terms)
        text.append(connector)
        text.append(privacy)
        text.append(period)
        return text
    }

    private var loginPrompt: some View {
        HStack(spacing: 4) {
            Spacer()
            Text(appState.localized("Already have an account?"))
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
            Button(action: onNavigateToLogin) {
                Text(appState.localized("Sign in"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.primary)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView(
            onNavigateToLogin: {},
            onRegisterSuccess: {}
        )
        .environmentObject(AppState.shared)
    }
}
