import Foundation
import UserNotifications
import UIKit

actor PushNotificationService {

    static let shared = PushNotificationService()

    private let promptStorageKey = "com.nlit.hasPromptedForNotifications"
    private let registeredDeviceTokenStorageKey = "com.nlit.registeredApnsDeviceToken"

    private var isRegisteringDevice = false
    private var isDrainingPendingDevice = false
    private var isUnregisteringDevice = false
    private var registrationGeneration = 0
    private var pendingDeviceToken: Data?
    private var _registeredDeviceToken: Data?

    private init() {
        let data = UserDefaults.standard.data(forKey: registeredDeviceTokenStorageKey)
        _registeredDeviceToken = data
    }

    private var registeredDeviceToken: Data? {
        get { _registeredDeviceToken }
        set {
            _registeredDeviceToken = newValue
            if let token = newValue {
                UserDefaults.standard.set(token, forKey: registeredDeviceTokenStorageKey)
            } else {
                UserDefaults.standard.removeObject(forKey: registeredDeviceTokenStorageKey)
            }
        }
    }

    func registerAuthorizedDeviceIfNeeded() async {
        guard UserDefaults.standard.bool(forKey: promptStorageKey), hasAuthenticatedSession else {
            return
        }

        if let token = registeredDeviceToken {
            _ = await registerDevice(token: token)
            return
        }

        await registerAuthorizedDevice()
    }

    func promptForFirstPlanNotifications() async {
        if UserDefaults.standard.bool(forKey: promptStorageKey) {
            await registerAuthorizedDeviceIfNeeded()
            return
        }

        let settings = await UNUserNotificationCenter.current().notificationSettings()
        if shouldRegisterForRemoteNotifications(settings) {
            UserDefaults.standard.set(true, forKey: promptStorageKey)
            await registerAuthorizedDevice()
            return
        }

        guard settings.authorizationStatus == .notDetermined else {
            UserDefaults.standard.set(true, forKey: promptStorageKey)
            clearPendingDeviceToken()
            return
        }

        let granted = await requestNotificationPermission()
        UserDefaults.standard.set(true, forKey: promptStorageKey)
        if granted {
            await registerAuthorizedDevice()
        } else {
            clearPendingDeviceToken()
        }
    }

    private func registerAuthorizedDevice() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard shouldRegisterForRemoteNotifications(settings) else {
            clearPendingDeviceToken()
            return
        }

        registerForRemoteNotifications()
        await drainPendingDeviceToken()
    }

    @discardableResult
    func registerDevice(token deviceToken: Data) async -> Bool {
        guard !deviceToken.isEmpty else {
            return false
        }

        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard shouldRegisterForRemoteNotifications(settings) else {
            clearPendingDeviceToken()
            return false
        }

        guard UserDefaults.standard.bool(forKey: promptStorageKey) else {
            pendingDeviceToken = deviceToken
            return false
        }

        guard !isRegisteringDevice else {
            pendingDeviceToken = deviceToken
            return false
        }

        guard hasAuthenticatedSession else {
            pendingDeviceToken = deviceToken
            return false
        }

        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        guard !token.isEmpty else {
            return false
        }

        isRegisteringDevice = true
        var registered = false
        do {
            _ = try await AuthService.shared.registerApnsDevice(
                token: token,
                environment: Self.apnsEnvironment
            )
            registeredDeviceToken = deviceToken
            registered = true
        } catch {
            print("APNs device registration failed:", error.localizedDescription)
        }
        isRegisteringDevice = false

        if registered {
            if pendingDeviceToken == deviceToken {
                pendingDeviceToken = nil
            }
            await drainPendingDeviceToken()
            return true
        }

        pendingDeviceToken = deviceToken
        if let pendingToken = pendingDeviceToken, pendingToken != deviceToken {
            await drainPendingDeviceToken()
        }
        return false
    }

    func clearPendingDeviceToken() {
        pendingDeviceToken = nil
    }

    func unregisterDevice(keepLocalToken: Bool = false) async {
        let token = registeredDeviceToken
        let pendingToken = pendingDeviceToken

        guard let token, let tokenString = Self.hexToken(token) else {
            return
        }

        do {
            try await AuthService.shared.unregisterApnsDevice(token: tokenString)
            if !keepLocalToken {
                registeredDeviceToken = nil
                if pendingToken == token {
                    clearPendingDeviceToken()
                }
            }
        } catch {
            print("APNs device unregister failed:", error.localizedDescription)
        }
    }

    private func drainPendingDeviceToken() async {
        guard let token = pendingDeviceToken else {
            return
        }

        if registeredDeviceToken == token {
            pendingDeviceToken = nil
            return
        }

        if await registerDevice(token: token), pendingDeviceToken == token {
            pendingDeviceToken = nil
        }
    }

    private var hasAuthenticatedSession: Bool {
        APIService.shared.currentAccessToken != nil || APIService.shared.currentRefreshToken != nil
    }

    private static func hexToken(_ token: Data) -> String? {
        guard !token.isEmpty else {
            return nil
        }
        return token.map { String(format: "%02x", $0) }.joined()
    }

    private func requestNotificationPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            ) { granted, error in
                if let error {
                    print("Notification permission error:", error.localizedDescription)
                }
                continuation.resume(returning: granted)
            }
        }
    }

    private func registerForRemoteNotifications() {
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    private func shouldRegisterForRemoteNotifications(
        _ settings: UNNotificationSettings
    ) -> Bool {
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied, .notDetermined:
            return false
        @unknown default:
            return false
        }
    }

    private static var apnsEnvironment: String {
#if DEBUG
        "sandbox"
#else
        "production"
#endif
    }
}
