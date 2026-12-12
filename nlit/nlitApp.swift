import SwiftUI

@main
struct nlitApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self)
    private var appDelegate

    @StateObject private var appState = AppState.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environment(\.locale, appState.appLocale.locale)
                .tint(AppTheme.primary)
                .preferredColorScheme(appState.colorScheme.swiftUIColorScheme)
        }
    }
}
