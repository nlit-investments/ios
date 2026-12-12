import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @State private var currentTab: Int = 0
    @State private var showLanguagePicker = false
    
    let onGetStarted: () -> Void
    let onSignIn: () -> Void
    let onExploreDemo: () -> Void

    private let totalPages = 3

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top navigation bar
                topNavigationBar
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                // Paged content
                TabView(selection: $currentTab) {
                    firstScreen
                        .tag(0)

                    secondScreen
                        .tag(1)

                    thirdScreen
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.35), value: currentTab)

                // Bottom control panel
                bottomControlPanel
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            languagePickerSheet
        }
    }

    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        HStack(spacing: 8) {
            // Brand Logo
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.primary, AppTheme.primaryDark],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)
                        .shadow(color: AppTheme.primary.opacity(0.3), radius: 6, x: 0, y: 3)

                    Text("N")
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("NLIT")
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("No Mind Tracker")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppTheme.textTertiary)
                }
            }

            Spacer()

            // Language selector
            Button(action: { showLanguagePicker = true }) {
                HStack(spacing: 5) {
                    Image(systemName: "globe")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.primary)

                    Text(appState.appLocale.rawValue.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(AppTheme.surface)
                .cornerRadius(AppTheme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(appState.localized("Language")))

            // Theme toggle button
            Button(action: toggleTheme) {
                HStack(spacing: 6) {
                    Image(systemName: isDarkMode ? "sun.max.fill" : "moon.stars.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(isDarkMode ? .yellow : AppTheme.primary)

                    Text(isDarkMode ? appState.localized("Light") : appState.localized("Dark"))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(AppTheme.surface)
                .cornerRadius(AppTheme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusSmall)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            // Skip button
            if currentTab < totalPages - 1 {
                Button(action: onSignIn) {
                    Text(appState.localized("Skip"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
    }

    private var languagePickerSheet: some View {
        NavigationStack {
            List {
                ForEach(AppLocale.allCases) { locale in
                    Button {
                        appState.setLocale(locale)
                        showLanguagePicker = false
                    } label: {
                        HStack {
                            Text(locale.displayName)
                                .foregroundColor(AppTheme.textPrimary)

                            Spacer()

                            if appState.appLocale == locale {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppTheme.primary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle(appState.localized("Language"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: { showLanguagePicker = false }) {
                        Text(appState.localized("Done"))
                            .foregroundColor(AppTheme.primary)
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var isDarkMode: Bool {
        if appState.colorScheme == .dark { return true }
        if appState.colorScheme == .light { return false }
        return UITraitCollection.current.userInterfaceStyle == .dark
    }

    private func toggleTheme() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        withAnimation(.easeInOut(duration: 0.2)) {
            appState.setColorScheme(isDarkMode ? .light : .dark)
        }
    }

    // MARK: - Screen 1: Philosophy & Vision
    private var firstScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing) {
                // Eyebrow badge
                eyebrowBadge(
                    icon: "sparkles",
                    title: appState.localized("No Mind · Long-term investment tracker")
                )
                .padding(.top, 12)

                // Main headline
                PhilosophyQuoteCard(
                    text: appState.localized("Don't be greedy when others are fearful. Don't be afraid when others are greedy. Be no-mind when the crowd is busy overthinking.")
                )

                // Subtitle description
                Text(appState.localized("Track plans, orders, and capital allocation with a quiet system built for patient decisions — not short-term trading."))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                // Hero Preview Cards
                VStack(spacing: 12) {
                    heroFeatureCard(
                        icon: "chart.pie.fill",
                        iconColor: AppTheme.primary,
                        title: appState.localized("Plan first"),
                        description: appState.localized("Organize plans, allocate capital intentionally, and tie every decision to your goals.")
                    )

                    heroFeatureCard(
                        icon: "shield.checkerboard",
                        iconColor: AppTheme.success,
                        title: appState.localized("Stay on track"),
                        description: appState.localized("Monitor status, funding limits, and portfolio health without losing perspective.")
                    )
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, AppTheme.padding)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Screen 2: System & Capabilities
    private var secondScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing) {
                // Eyebrow badge
                eyebrowBadge(
                    icon: "slider.horizontal.3",
                    title: appState.localized("What you can do")
                )
                .padding(.top, 12)

                // Main headline
                Text(appState.localized("A simple system for patient investing"))
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .tracking(-0.5)
                    .fixedSize(horizontal: false, vertical: true)

                // Subtitle description
                Text(appState.localized("Create plans, record orders, and review progress over time without overthinking every move."))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                // 2x2 Bento Feature Grid
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        bentoTile(
                            icon: "chart.line.uptrend.xyaxis",
                            color: AppTheme.primary,
                            title: appState.localized("Steady growth"),
                            description: appState.localized("Review progress and adjust strategy as conditions change.")
                        )

                        bentoTile(
                            icon: "eye.fill",
                            color: Color(red: 0.55, green: 0.35, blue: 0.95),
                            title: appState.localized("Allocation visibility"),
                            description: appState.localized("See performance, remaining limits, and capital deployment.")
                        )
                    }

                    HStack(spacing: 12) {
                        bentoTile(
                            icon: "target",
                            color: AppTheme.success,
                            title: appState.localized("Goal-based tracking"),
                            description: appState.localized("Match decisions to long-term strategy and targets.")
                        )

                        bentoTile(
                            icon: "arrow.triangle.2.circlepath",
                            color: AppTheme.warning,
                            title: appState.localized("Simple workflow"),
                            description: appState.localized("From plan creation to order tracking in a repeatable flow.")
                        )
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, AppTheme.padding)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Screen 3: Execution & Getting Started
    private var thirdScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing) {
                // Eyebrow badge
                eyebrowBadge(
                    icon: "checkmark.seal.fill",
                    title: appState.localized("Built for calm execution")
                )
                .padding(.top, 12)

                // Main headline
                Text(appState.localized("Clarity over constant decisions"))
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .tracking(-0.5)
                    .fixedSize(horizontal: false, vertical: true)

                // Subtitle description
                Text(appState.localized("From planning to review, every screen is designed to make long-term investing easier to understand and maintain."))
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                // Checklist Box
                VStack(alignment: .leading, spacing: 10) {
                    Text(appState.localized("Ready to invest with a calmer mind?"))
                        .font(.headline.weight(.semibold))
                        .foregroundColor(AppTheme.textPrimary)

                    VStack(alignment: .leading, spacing: 8) {
                        checklistItem(appState.localized("Plan-based long-term investing"))
                        checklistItem(appState.localized("Clear order and cost visibility"))
                        checklistItem(appState.localized("Portfolio status tracking"))
                        checklistItem(appState.localized("Goal-oriented capital allocation"))
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.surface)
                .cornerRadius(AppTheme.cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            }
            .padding(.horizontal, AppTheme.padding)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Bottom Control Panel
    private var bottomControlPanel: some View {
        VStack(spacing: 16) {
            // Page Indicator dots
            HStack(spacing: 6) {
                ForEach(0..<totalPages, id: \.self) { index in
                    Capsule()
                        .fill(index == currentTab ? AppTheme.primary : AppTheme.border)
                        .frame(width: index == currentTab ? 24 : 8, height: 8)
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentTab)
                }
            }
            .padding(.vertical, 4)

            if currentTab < totalPages - 1 {
                // Steps 1 & 2 action buttons
                VStack(spacing: 12) {
                    PrimaryButton(
                        title: appState.localized("Next"),
                        isLoading: false,
                        enabled: true,
                        action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentTab += 1
                            }
                        },
                        icon: "arrow.right"
                    )

                    Button(action: onSignIn) {
                        Text(appState.localized("Already have an account? Sign In"))
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                // Final Step 3 action buttons
                VStack(spacing: 12) {
                    PrimaryButton(
                        title: appState.localized("Get Started"),
                        isLoading: false,
                        enabled: true,
                        action: onGetStarted,
                        icon: "arrow.right.circle.fill"
                    )

                    HStack(spacing: 12) {
                        SecondaryButton(
                            title: appState.localized("Sign In"),
                            action: onSignIn,
                            icon: "lock.fill"
                        )

                        Button(action: onExploreDemo) {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.subheadline.weight(.semibold))
                                Text(appState.localized("View Demo"))
                                    .font(.headline.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.primaryLight.opacity(0.4))
                            .foregroundColor(AppTheme.primary)
                            .cornerRadius(AppTheme.cornerRadius)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                                    .stroke(AppTheme.primary.opacity(0.3), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Reusable UI Components
    private func eyebrowBadge(icon: String, title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppTheme.primary)

            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppTheme.primary)
                .tracking(0.6)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(AppTheme.primaryLight.opacity(0.5))
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(AppTheme.primary.opacity(0.25), lineWidth: 1)
        )
    }

    private func heroFeatureCard(
        icon: String,
        iconColor: Color,
        title: String,
        description: String
    ) -> some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(iconColor.opacity(0.12))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(iconColor)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text(description)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    private func bentoTile(
        icon: String,
        color: Color,
        title: String,
        description: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 10)
                .fill(color.opacity(0.12))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(color)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)

                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    private func checklistItem(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(AppTheme.success)
                .font(.system(size: 16, weight: .semibold))

            Text(text)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(
            onGetStarted: {},
            onSignIn: {},
            onExploreDemo: {}
        )
        .environmentObject(AppState.shared)
    }
}

struct PhilosophyQuoteCard: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("“")
                .font(.system(size: 42, weight: .bold, design: .serif))
                .foregroundColor(AppTheme.primary)
                .accessibilityHidden(true)

            Text(text)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)

            Text("”")
                .font(.system(size: 42, weight: .bold, design: .serif))
                .foregroundColor(AppTheme.primary)
                .accessibilityHidden(true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [AppTheme.primaryLight.opacity(0.55), AppTheme.surface],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(AppTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(AppTheme.primary.opacity(0.24), lineWidth: 1)
        )
    }
}
