import UIKit
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate {

    private let notificationPlanIdStorageKey = "com.nlit.notificationPlanId"

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self

        // Check if app was launched from a notification
        if let notification = launchOptions?[.remoteNotification] as? [String: Any] {
            print("🚀 App launched from notification")
            print("Launch notification data: \(notification)")

            // Extract plan_id from the notification and save to UserDefaults
            if let planIdString = notification["plan_id"] as? String,
               let planId = UUID(uuidString: planIdString) {
                print("Saving plan ID to UserDefaults: \(planId)")
                UserDefaults.standard.set(planId.uuidString, forKey: notificationPlanIdStorageKey)
            }
        }

        Task {
            await PushNotificationService.shared.registerAuthorizedDeviceIfNeeded()
        }
        return true
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Task {
            await PushNotificationService.shared.registerDevice(token: deviceToken)
        }
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("APNs registration failed:", error.localizedDescription)
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .badge]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let notification = response.notification
        let userInfo = notification.request.content.userInfo

        print("📱 User tapped on notification")
        print("Notification identifier: \(notification.request.identifier)")
        print("Notification title: \(notification.request.content.title)")
        print("Notification body: \(notification.request.content.body)")
        print("Full userInfo: \(userInfo)")

        if let aps = userInfo["aps"] as? [String: Any] {
            print("APS data: \(aps)")
        }

        // Extract plan_id from notification and save to UserDefaults
        if let planIdString = userInfo["plan_id"] as? String,
           let planId = UUID(uuidString: planIdString) {
            print("Saving plan ID to UserDefaults: \(planId)")
            UserDefaults.standard.set(planId.uuidString, forKey: notificationPlanIdStorageKey)

            // Post notification to trigger navigation
            NotificationCenter.default.post(
                name: .navigateToPlan,
                object: nil,
                userInfo: ["planId": planId]
            )
        }

        completionHandler()
    }
}
