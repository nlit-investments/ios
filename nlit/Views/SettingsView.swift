import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showChangePassword = false
    @State private var showOnboarding = false
    @State private var showCurrencyPicker = false
    @State private var selectedCurrency = ""
    @State private var showReauthentication = false
    @State private var pendingCurrency: String?
    @State private var isUpdatingCurrency = false
    @State private var currencyErrorMessage: String?
    @State private var showDeleteAccountConfirmation = false
    @State private var isDeletingAccount = false
    @State private var deleteAccountConfirmationEmail = ""
    @State private var showDeleteAccountError = false
    @State private var deleteAccountErrorMessage = ""
    @State private var showContact = false
    @State private var contactMessage = ""
    @State private var showContactConfirm = false
    @State private var isUpdatingLanguage = false
    @State private var languageErrorMessage = ""
    @State private var showLanguageError = false
    
    var body: some View {
        NavigationStack {
            Form {
                if let user = appState.currentUser {
                    Section("Account") {
                        LabeledContent {
                            Text(user.email)
                        } label: {
                            Label("Email", systemImage: "envelope")
                        }

                        if user.isAdmin == true {
                            LabeledContent("Role", value: "Admin")
                        }

                        Button {
                            selectedCurrency = user.currency
                            showCurrencyPicker = true
                        } label: {
                            HStack {
                                Label("Favorite currency", systemImage: "dollarsign")
                                Spacer()
                                Text(selectedCurrency.isEmpty ? user.currency : selectedCurrency)
                                    .foregroundStyle(AppTheme.primary)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.primary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(isUpdatingCurrency)

                        if isUpdatingCurrency {
                            HStack {
                                ProgressView()
                                Text("Updating currency...")
                            }
                            .font(.footnote)
                            .foregroundStyle(AppTheme.textSecondary)
                        }

                        if let currencyErrorMessage {
                            Text(currencyErrorMessage)
                                .font(.footnote)
                                .foregroundStyle(AppTheme.error)
                        }

                        Button {
                            showChangePassword = true
                        } label: {
                            Label("Change Password", systemImage: "lock.rotation")
                        }
                    }
                }

                Section("Appearance") {
                    Picker(
                        "Theme",
                        selection: Binding(
                            get: { appState.colorScheme },
                            set: { appState.setColorScheme($0) }
                        )
                    ) {
                        Text("Automatic").tag(AppColorScheme.automatic)
                        Text("Light").tag(AppColorScheme.light)
                        Text("Dark").tag(AppColorScheme.dark)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Language") {
                    Picker(
                        selection: Binding(
                            get: { appState.appLocale },
                            set: { newLocale in
                                let previousLocale = appState.appLocale
                                guard newLocale != previousLocale else { return }
                                appState.setLocale(newLocale)
                                Task {
                                    await updateLanguage(newLocale, previousLocale: previousLocale)
                                }
                            }
                        )
                    ) {
                        ForEach(AppLocale.allCases) { locale in
                            Text(locale.displayName)
                                .tag(locale)
                        }
                    } label: {
                        Label("Language", systemImage: "globe")
                    }
                    .disabled(isUpdatingLanguage)

                    if isUpdatingLanguage {
                        HStack {
                            ProgressView()
                            Text("Updating language...")
                        }
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                    }
                }

                Section("About") {
                    Button {
                        showOnboarding = true
                    } label: {
                        Label("Welcome Tour", systemImage: "sparkles")
                    }
                    
                    Button {
                        showContact = true
                    } label: {
                        Label("Contact", systemImage: "envelope")
                    }
                }

                if appState.currentUser != nil {
                    Section {
                        Button("Delete Account", role: .destructive) {
                            deleteAccountConfirmationEmail = ""
                            showDeleteAccountConfirmation = true
                        }
                        .disabled(isDeletingAccount)

                        Button("Sign Out", role: .destructive) {
                            Task {
                                await appState.logoutAndRevoke()
                            }
                        }
                        .disabled(isDeletingAccount)
                    }
                    .alert(
                        "Delete your account?",
                        isPresented: $showDeleteAccountConfirmation,
                    ) {
                        TextField("Email address", text: $deleteAccountConfirmationEmail)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Button("Delete Account", role: .destructive) {
                            Task {
                                await deleteAccount()
                            }
                        }
                        .disabled(!canConfirmAccountDeletion)
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("This permanently deletes your account and its data. Type your account email address to confirm. This action cannot be undone.")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedCurrency) { _, newValue in
                Task {
                    await updateCurrency(newValue)
                }
            }
            .sheet(isPresented: $showCurrencyPicker) {
                CurrencyPickerView(selectedCurrency: $selectedCurrency)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
            }
            .sheet(isPresented: $showReauthentication) {
                ReauthenticationView {
                    guard let currencyToRetry = pendingCurrency else { return }
                    showReauthentication = false
                    Task {
                        await updateCurrency(currencyToRetry)
                    }
                }
                .onDisappear {
                    pendingCurrency = nil
                    selectedCurrency = appState.currentUser?.currency ?? selectedCurrency
                }
            }
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordView()
            }
            .sheet(isPresented: $showOnboarding) {
                OnboardingView(
                    onGetStarted: { showOnboarding = false },
                    onSignIn: { showOnboarding = false },
                    onExploreDemo: { showOnboarding = false }
                )
            }
            .sheet(isPresented: $showContact) {
                NavigationStack {
                    Form {
                        Section {
                            Text("Send us a message and we'll get back to you as soon as possible.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        
                        Section {
                            TextEditor(text: $contactMessage)
                                .frame(minHeight: 150)
                        } header: {
                            Text("Message")
                        }
                    }
                    .navigationTitle("Contact")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button {
                                if !contactMessage.isEmpty {
                                    showContactConfirm = true
                                } else {
                                    showContact = false
                                    contactMessage = ""
                                }
                            } label: {
                                Text("Cancel")
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button {
                                let subject = "Support Request"
                                let body = contactMessage
                                let mailto = "mailto:support@example.com?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
                                if let url = URL(string: mailto) {
                                    UIApplication.shared.open(url)
                                }
                                showContact = false
                                contactMessage = ""
                            } label: {
                                Text("Send")
                            }
                            .disabled(contactMessage.isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .interactiveDismissDisabled(contactMessage.isEmpty)
            }
            .alert("Discard message?", isPresented: $showContactConfirm) {
                Button("Discard", role: .destructive) {
                    showContact = false
                    contactMessage = ""
                    showContactConfirm = false
                }
                Button("Keep Editing", role: .cancel) {
                    showContactConfirm = false
                }
            } message: {
                Text("You have unsaved changes. Do you want to discard your message and close the modal?")
            }
            .alert("Account Deletion Failed", isPresented: $showDeleteAccountError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(deleteAccountErrorMessage)
            }
            .alert("Language Update Failed", isPresented: $showLanguageError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(languageErrorMessage)
            }
        }
    }

    private var canConfirmAccountDeletion: Bool {
        guard let email = appState.currentUser?.email else { return false }
        return deleteAccountConfirmationEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            .caseInsensitiveCompare(email) == .orderedSame
    }

    private func deleteAccount() async {
        guard !isDeletingAccount, canConfirmAccountDeletion,
              appState.currentUser != nil else { return }
        isDeletingAccount = true
        defer { isDeletingAccount = false }

        do {
            try await AuthService.shared.deleteAccount(email: deleteAccountConfirmationEmail.trimmingCharacters(in: .whitespacesAndNewlines))
            CredentialStore.shared.delete()
            appState.logout()
        } catch {
            deleteAccountErrorMessage = error.localizedDescription
            showDeleteAccountError = true
        }
    }

    private func updateLanguage(_ locale: AppLocale, previousLocale: AppLocale) async {
        guard !isUpdatingLanguage,
              appState.isAuthenticated,
              appState.currentUser != nil else {
            return
        }

        isUpdatingLanguage = true
        languageErrorMessage = ""
        defer { isUpdatingLanguage = false }

        do {
            let updatedUser = try await AuthService.shared.updateLanguage(language: locale.rawValue)
            appState.setUser(updatedUser)
        } catch {
            appState.setLocale(previousLocale)
            languageErrorMessage = error.localizedDescription
            showLanguageError = true
        }
    }

    private func updateCurrency(_ currency: String) async {
        guard !isUpdatingCurrency,
              currency != appState.currentUser?.currency,
              CurrencyList.allCodes().contains(currency) else {
            return
        }

        isUpdatingCurrency = true
        currencyErrorMessage = nil
        defer { isUpdatingCurrency = false }

        do {
            let updatedUser = try await AuthService.shared.updateCurrency(currency: currency)
            selectedCurrency = updatedUser.currency
            appState.setUser(updatedUser)
        } catch {
            if let appError = error as? AppError,
               case .unauthorized(let message) = appError,
               message == "Full authentication is required to access this resource" {
                pendingCurrency = currency
                currencyErrorMessage = nil
                showReauthentication = true
                return
            }

            selectedCurrency = appState.currentUser?.currency ?? currency
            currencyErrorMessage = error.localizedDescription
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(AppState.shared)
    }
}
