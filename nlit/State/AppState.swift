import SwiftUI
import UIKit
import Combine
import AuthenticationServices

enum AppLocale: String, CaseIterable, Identifiable {
    case en
    case es
    case fr
    case de
    case ko
    case ja
    case zh
    case vi
    case hi
    case pt
    case it
    case ru

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en: return "English"
        case .es: return "Español"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .ko: return "한국어"
        case .ja: return "日本語"
        case .zh: return "中文"
        case .vi: return "Tiếng Việt"
        case .hi: return "हिन्दी"
        case .pt: return "Português"
        case .it: return "Italiano"
        case .ru: return "Русский"
        }
    }

    var locale: Locale {
        Locale(identifier: rawValue)
    }
}

enum AppColorScheme: String, CaseIterable, Identifiable {
    case automatic
    case light
    case dark

    var id: String { rawValue }

    var swiftUIColorScheme: ColorScheme? {
        switch self {
        case .automatic: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

extension Notification.Name {
    static let unauthorizedError = Notification.Name("unauthorizedError")
    static let createOrderSuccess = Notification.Name("createOrderSuccess")
    static let planUpdateSuccess = Notification.Name("planUpdateSuccess")
    static let navigateToPlan = Notification.Name("navigateToPlan")
}

final class AppState: ObservableObject {

    static let shared = AppState()

    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var authToken: String?
    
    @Published var cachedPlans: [Plan] = []
    @Published var cachedOrders: [Order] = []
    @Published var colorScheme: AppColorScheme = .automatic
    @Published var appLocale: AppLocale = .en
    @Published var hasCompletedOnboarding: Bool = false
    
    private let tokenStore = AuthSessionStore.shared
    private var tokenExpirationDate: Date?
    
    private let tokenStorageKey = "com.nlit.authToken"
    private let userStorageKey = "com.nlit.currentUser"
    private let tokenExpirationStorageKey = "com.nlit.tokenExpiration"
    private let colorSchemeStorageKey = "com.nlit.colorScheme"
    private let localeStorageKey = "com.nlit.locale"
    private let onboardingStorageKey = "com.nlit.hasCompletedOnboarding"
    
    private var cancellables = Set<AnyCancellable>()

    private init() {
        migrateLegacyAccessToken()
        restoreSession()
        restoreColorScheme()
        restoreLocale()
        restoreOnboarding()
        setupSessionStoreObserver()
        setup401Handler()
        setupForegroundRefreshHandler()
        scheduleSessionRefresh()
    }
    
    private func setupSessionStoreObserver() {
        NotificationCenter.default.publisher(for: .authSessionChanged)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.synchronizeTokenStore()
                    await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
                }
            }
            .store(in: &cancellables)
    }

    private func setup401Handler() {
        NotificationCenter.default.publisher(for: .unauthorizedError)
            .sink { [weak self] _ in
                self?.logout()
            }
            .store(in: &cancellables)
    }

    private func setupForegroundRefreshHandler() {
        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                Task { [weak self] in
                    do {
                        try await APIService.shared.refreshSessionIfNeeded()
                        await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
                    } catch {
                        self?.handleSessionRefreshError(error)
                    }
                }
            }
            .store(in: &cancellables)
    }

    func setAuthenticated(
        token: String?,
        refreshToken: String? = nil,
        expiresIn: Int64? = nil,
        user: User?
    ) {
        if let token, let expiresIn {
            tokenStore.setSession(
                accessToken: token,
                refreshToken: refreshToken,
                expiresIn: expiresIn
            )
        } else if let token {
            tokenStore.setAccessToken(token)
        } else {
            tokenStore.clearSession()
        }

        currentUser = user
        if let user {
            applyUserLanguage(user)
        }
        synchronizeTokenStore()
        persistSession()
    }

    func setAuthToken(_ token: String, expiresIn: Int64, refreshToken: String? = nil) {
        tokenStore.setSession(
            accessToken: token,
            refreshToken: refreshToken,
            expiresIn: expiresIn
        )
        synchronizeTokenStore()
        persistSession()
    }

    func setUser(_ user: User) {
        self.currentUser = user
        applyUserLanguage(user)
        persistSession()
    }

    func loginWithGoogle(user: GoogleUserInfo, tokens: GoogleAuthResult) {
        let apiUser = User(
            id: UUID(uuidString: user.sub) ?? UUID(),
            email: user.email,
            isAdmin: false,
            currency: user.currency ?? "USD",
            language: user.language ?? appLocale.rawValue,
            emailVerified: user.emailVerified
        )

        setAuthToken(
            tokens.accessToken,
            expiresIn: Int64(tokens.expiresIn),
            refreshToken: tokens.refreshToken
        )
        setUser(apiUser)
    }

    func loginWithApple(response: LoginResponse) {
        setAuthToken(
            response.accessToken,
            expiresIn: response.expiresIn,
            refreshToken: response.refreshToken
        )
        setUser(response.user)
    }

    func logout() {
        tokenStore.clearSession()
        authToken = nil
        currentUser = nil
        isAuthenticated = false
        tokenExpirationDate = nil
        cachedPlans = []
        cachedOrders = []

        clearPersistedSession()
    }

    func logoutAndRevoke() async {
        await PushNotificationService.shared.unregisterDevice(keepLocalToken: true)
        await AuthService.shared.logout()
        logout()
    }
    
    func updateCachedPlans(_ plans: [Plan]) {
        self.cachedPlans = plans
    }

    func updateCachedPlan(_ plan: Plan) {
        guard let index = cachedPlans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }
        cachedPlans[index] = plan
    }
    
    func updateCachedOrders(_ orders: [Order]) {
        self.cachedOrders = orders
    }
    
    func getPlan(byId id: UUID) -> Plan? {
        cachedPlans.first { $0.id == id }
    }
    
    func setColorScheme(_ scheme: AppColorScheme) {
        self.colorScheme = scheme
        UserDefaults.standard.set(scheme.rawValue, forKey: colorSchemeStorageKey)
    }

    func setLocale(_ locale: AppLocale) {
        self.appLocale = locale
        UserDefaults.standard.set(locale.rawValue, forKey: localeStorageKey)
    }

    private func applyUserLanguage(_ user: User) {
        guard let locale = AppLocale(rawValue: user.language), locale != appLocale else {
            return
        }
        setLocale(locale)
    }
    
    private func restoreColorScheme() {
        if let schemeRawValue = UserDefaults.standard.string(forKey: colorSchemeStorageKey),
              let scheme = AppColorScheme(rawValue: schemeRawValue) {
            self.colorScheme = scheme
        }
    }

    private func restoreLocale() {
        if let localeRawValue = UserDefaults.standard.string(forKey: localeStorageKey),
           let locale = AppLocale(rawValue: localeRawValue) {
            self.appLocale = locale
        }
    }
    
    private func restoreOnboarding() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingStorageKey)
    }

    func completeOnboarding() {
        self.hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingStorageKey)
    }

    func resetOnboarding() {
        self.hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: onboardingStorageKey)
    }

    private func migrateLegacyAccessToken() {
        if tokenStore.accessToken == nil,
           let token = UserDefaults.standard.string(forKey: tokenStorageKey) {
            tokenStore.setAccessToken(token)
        }
        UserDefaults.standard.removeObject(forKey: tokenStorageKey)
    }
    
    private func isTokenExpired() -> Bool {
        guard let expirationDate = tokenExpirationDate else {
            return false
        }
        return Date() >= expirationDate
    }

    private func persistSession() {
        if let user = currentUser, let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: userStorageKey)
        }
    }

    private func restoreSession() {
        self.authToken = tokenStore.accessToken
        self.tokenExpirationDate = tokenStore.accessTokenExpirationDate

        if let userData = UserDefaults.standard.data(forKey: userStorageKey),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            self.currentUser = user
            applyUserLanguage(user)
        }

        let hasRefreshToken = tokenStore.refreshToken != nil
        let hasStoredToken = authToken != nil || hasRefreshToken

        if currentUser == nil && hasStoredToken {
            logout()
            return
        }

        isAuthenticated = hasStoredToken

        if isTokenExpired() && !hasRefreshToken {
            logout()
        }
    }

    private func clearPersistedSession() {
        tokenStore.clearSession()
        UserDefaults.standard.removeObject(forKey: tokenStorageKey)
        UserDefaults.standard.removeObject(forKey: userStorageKey)
        UserDefaults.standard.removeObject(forKey: tokenExpirationStorageKey)
    }

    private func synchronizeTokenStore() {
        self.authToken = tokenStore.accessToken
        self.tokenExpirationDate = tokenStore.accessTokenExpirationDate
        self.isAuthenticated = authToken != nil || tokenStore.refreshToken != nil
    }

    private func scheduleSessionRefresh() {
        guard tokenStore.refreshToken != nil else {
            return
        }

        Task { [weak self] in
            guard self != nil else {
                return
            }
            do {
                try await APIService.shared.refreshSessionIfNeeded()
            } catch {
                self?.handleSessionRefreshError(error)
            }
        }
    }

    private func handleSessionRefreshError(_ error: Error) {
        if let error = error as? TokenRefreshError, error.requiresLogout {
            NotificationCenter.default.post(name: .unauthorizedError, object: nil)
        }
    }

    static func pluralizedCycleUnit(_ unit: String, count: Int) -> String {
        let locale = AppState.shared.appLocale
        let translated = translatedCycleUnit(unit, locale: locale)
        guard locale == .en, count > 1 else { return translated }
        switch unit.lowercased() {
        case "month", "monthly": return translated + "s"
        case "week", "weekly": return translated + "s"
        case "day", "daily": return translated + "s"
        case "year", "yearly": return translated + "s"
        default: return translated
        }
    }

    static func translatedCycleUnit(_ unit: String, locale: AppLocale) -> String {
        switch unit.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "day", "days", "daily":
            return cycleUnitTranslation(for: locale, key: "day")
        case "week", "weeks", "weekly":
            return cycleUnitTranslation(for: locale, key: "week")
        case "month", "months", "monthly":
            return cycleUnitTranslation(for: locale, key: "month")
        case "year", "years", "yearly":
            return cycleUnitTranslation(for: locale, key: "year")
        default:
            return unit
        }
    }

    private static func cycleUnitTranslation(for locale: AppLocale, key: String) -> String {
        let translations: [AppLocale: [String: String]] = [
            .en: ["day": "day", "week": "week", "month": "month", "year": "year"],
            .es: ["day": "día", "week": "semana", "month": "mes", "year": "año"],
            .fr: ["day": "jour", "week": "semaine", "month": "mois", "year": "année"],
            .de: ["day": "Tag", "week": "Woche", "month": "Monat", "year": "Jahr"],
            .ko: ["day": "일", "week": "주", "month": "개월", "year": "년"],
            .ja: ["day": "日", "week": "週", "month": "ヶ月", "year": "年"],
            .zh: ["day": "天", "week": "周", "month": "个月", "year": "年"],
            .vi: ["day": "ngày", "week": "tuần", "month": "tháng", "year": "năm"],
            .hi: ["day": "दिन", "week": "सप्ताह", "month": "महीना", "year": "साल"],
            .pt: ["day": "dia", "week": "semana", "month": "mês", "year": "ano"],
            .it: ["day": "giorno", "week": "settimana", "month": "mese", "year": "anno"],
            .ru: ["day": "день", "week": "неделя", "month": "месяц", "year": "год"],
        ]
        return translations[locale]?[key] ?? key
    }
}
