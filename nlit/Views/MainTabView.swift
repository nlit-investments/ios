import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var navigatedPlanId: UUID?
    @State private var dismissedVerificationBanner = false
    @State private var isResendingVerification = false
    @State private var verificationEmailSent = false
    @State private var verificationResendError: String?
    @EnvironmentObject private var appState: AppState

    private let notificationPlanIdStorageKey = "com.nlit.notificationPlanId"

    private var shouldShowVerificationBanner: Bool {
        appState.currentUser?.emailVerified == false && !dismissedVerificationBanner
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(navigatedPlanId: $navigatedPlanId)
                    .tabItem {
                        Label("Plans", systemImage: "list.bullet.rectangle")
                    }
                    .tag(0)

                OrdersView()
                    .tabItem {
                        Label("Orders", systemImage: "bag")
                    }
                    .tag(1)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    .tag(2)
            }
            .tint(AppTheme.primary)

            if shouldShowVerificationBanner {
                verificationBanner
                    .padding(.horizontal, 16)
                    .padding(.bottom, 88)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: shouldShowVerificationBanner)
        .onAppear {
            // Check if app was launched from a notification by reading from UserDefaults
            if let planIdString = UserDefaults.standard.string(forKey: notificationPlanIdStorageKey),
               let planId = UUID(uuidString: planIdString) {
                print("🚀 Handling pending plan navigation from UserDefaults: \(planId)")
                navigatedPlanId = planId
                selectedTab = 0 // Switch to Plans tab
            }
        }
        .onChange(of: appState.currentUser?.id) { _, _ in
            dismissedVerificationBanner = false
            isResendingVerification = false
            verificationEmailSent = false
            verificationResendError = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToPlan)) { notification in
            if let userInfo = notification.userInfo,
               let planId = userInfo["planId"] as? UUID {
                // Find the plan in cached plans
                if let plan = appState.getPlan(byId: planId) {
                    print("Found plan in cache: \(plan.assetName)")
                    navigatedPlanId = planId
                    selectedTab = 0 // Switch to Plans tab
                } else {
                    print("Plan not found in cache, will try to navigate anyway")
                    navigatedPlanId = planId
                    selectedTab = 0 // Switch to Plans tab
                }
            }
        }
    }

    private var verificationBanner: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.system(size: 16, weight: .semibold))
                    .padding(.top, 1)

                Text("Please verify your account using the link sent to your email to dismiss this warning.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                Button {
                    dismissedVerificationBanner = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss verification warning")
            }

            if let verificationResendError {
                Text(verificationResendError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            HStack(spacing: 12) {
                Button {
                    resendVerificationEmail()
                } label: {
                    HStack(spacing: 6) {
                        if isResendingVerification {
                            ProgressView()
                                .controlSize(.small)
                        }
                        Text(verificationEmailSent ? "Sent" : (isResendingVerification ? "Sending..." : "Resend link"))
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(isResendingVerification || verificationEmailSent)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .background(Color.orange.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.orange.opacity(0.35), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 8)
        .accessibilityElement(children: .contain)
    }

    private func resendVerificationEmail() {
        guard let email = appState.currentUser?.email,
              !isResendingVerification,
              !verificationEmailSent else {
            return
        }

        isResendingVerification = true
        verificationResendError = nil

        Task {
            do {
                _ = try await AuthService.shared.resendVerification(email: email)
                await MainActor.run {
                    verificationEmailSent = true
                    isResendingVerification = false
                }
            } catch {
                await MainActor.run {
                    verificationResendError = error.localizedDescription
                    isResendingVerification = false
                }
            }
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(AppState.shared)
    }
}
