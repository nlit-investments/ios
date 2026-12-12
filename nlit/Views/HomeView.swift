import SwiftUI

private func localeIdentifier(forCurrency currency: String) -> String {
    return "en_US"
}

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = PlansViewModel()
    @State private var showCreatePlanModal: Bool = false
    @State private var showSpendingProjectionModal: Bool = false
    @State private var selectedPlanForProjection: Plan? = nil
    @Binding var navigatedPlanId: UUID?
    @State private var selectedPlanForNavigation: Plan? = nil

    private let notificationPlanIdStorageKey = "com.nlit.notificationPlanId"

    init(navigatedPlanId: Binding<UUID?> = .constant(nil)) {
        self._navigatedPlanId = navigatedPlanId
    }

    var body: some View {
        NavigationStack {
            HomeContentView(
                viewModel: viewModel,
                showSpendingProjectionModal: $showSpendingProjectionModal,
                selectedPlanForProjection: $selectedPlanForProjection
            )
                .background(AppTheme.background.ignoresSafeArea())
                .navigationTitle("Plans")
                .searchable(text: $viewModel.searchText, prompt: "Search plans")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: {
                            showCreatePlanModal = true
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                    .font(.caption.weight(.bold))
                            }
                            .foregroundColor(AppTheme.primary)
                        }
                    }
                }
                .sheet(isPresented: $showCreatePlanModal) {
                    CreatePlanModalView(isPresented: $showCreatePlanModal) {
                        Task {
                            await viewModel.forceRefreshPlans()
                        }
                    }
                }
                .sheet(isPresented: $showSpendingProjectionModal) {
                    if let selectedPlan = selectedPlanForProjection {
                        NavigationStack {
                            PlanDetailView(plan: selectedPlan)
                        }
                    } else {
                        SpendingProjectionModal(
                            plans: viewModel.plans,
                            orders: AppState.shared.cachedOrders,
                            planOrderStats: viewModel.planOrderStats,
                            onSelectPlan: { plan in
                                selectedPlanForProjection = plan
                                showSpendingProjectionModal = false
                            }
                        )
                    }
                }
                .navigationDestination(item: $selectedPlanForNavigation) { plan in
                    PlanDetailView(plan: plan)
                }
            .task {
                await viewModel.fetchPlans()
                print("Plans loaded, checking for pending navigation: \(navigatedPlanId?.uuidString ?? "none")")
                // After plans are loaded, check if there's a pending navigation
                if let planId = navigatedPlanId {
                    await handlePendingNavigation(planId: planId)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .createOrderSuccess)) { _ in
                Task {
                    await viewModel.forceRefreshPlans()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .planUpdateSuccess)) { _ in
                Task {
                    await viewModel.forceRefreshPlans()
                }
            }
            .onChange(of: viewModel.hasLoadedPlans) { oldValue, newValue in
                // When plans are loaded, check for pending navigation
                if newValue && navigatedPlanId != nil {
                    Task {
                        if let planId = navigatedPlanId {
                            await handlePendingNavigation(planId: planId)
                        }
                    }
                }
            }
            .onChange(of: navigatedPlanId) { oldValue, newValue in
                if let planId = newValue {
                    Task {
                        await handlePendingNavigation(planId: planId)
                    }
                }
            }
        }
        .id(appState.currentUser?.currency)
    }

    private func handlePendingNavigation(planId: UUID) async {
        // First try to find in cached plans
        if let plan = appState.getPlan(byId: planId) {
            print("Found plan in cache, navigating to: \(plan.assetName)")
            selectedPlanForNavigation = plan
            navigatedPlanId = nil // Reset to avoid re-navigation
            clearNotificationPlanId() // Clear the stored plan_id
        } else {
            // If not in cache, refresh plans and then navigate
            print("Plan not in cache, refreshing plans...")
            await viewModel.forceRefreshPlans()

            // Wait for plans to be loaded (with timeout)
            let maxAttempts = 10
            for attempt in 0..<maxAttempts {
                if let plan = appState.getPlan(byId: planId) {
                    print("Found plan after refresh (attempt \(attempt + 1)): \(plan.assetName)")
                    selectedPlanForNavigation = plan
                    navigatedPlanId = nil
                    clearNotificationPlanId() // Clear the stored plan_id
                    return
                }

                // Wait before next attempt
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            }

            print("Plan not found after \(maxAttempts) attempts: \(planId)")
            navigatedPlanId = nil
            clearNotificationPlanId() // Clear the stored plan_id even if navigation failed
        }
    }

    private func clearNotificationPlanId() {
        UserDefaults.standard.removeObject(forKey: notificationPlanIdStorageKey)
        print("Cleared notification plan_id from UserDefaults")
    }
}

private struct HomeContentView: View {
    @ObservedObject var viewModel: PlansViewModel
    @Binding var showSpendingProjectionModal: Bool
    @Binding var selectedPlanForProjection: Plan?
    @Environment(\.isSearching) private var isSearching

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: AppTheme.spacingLarge) {
                        if !isSearching {
                            headerCard
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        searchAndFilterSection
                        plansList
                    }
                    .padding(AppTheme.padding)
                    .animation(.easeInOut(duration: 0.2), value: isSearching)
                }
                .refreshable {
                    await viewModel.forceRefreshPlans()
                }
            }
        }
    }

    private var headerCard: some View {
        let userCurrency = (AppState.shared.currentUser?.currency ?? "USD")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 0) {
                metricItem(label: "Active", value: "\(viewModel.stats.openPlans)")
                Spacer()
                metricItem(label: "Closed", value: "\(viewModel.stats.closedPlans)")
                Spacer()
                metricItem(
                    label: "Max spending on a plan",
                    value: formatCurrency(viewModel.maxSpendingUSD, currency: "USD"),
                    amount: viewModel.maxSpendingUSD,
                    showConvertedValue: userCurrency != "USD",
                    showProjectionButton: true,
                    showSpendingProjectionModal: $showSpendingProjectionModal
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusLarge)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .shadow(color: AppTheme.primary.opacity(0.3), radius: 24, x: 0, y: 12)
    }

    private func metricItem(label: LocalizedStringKey, value: String, amount: Decimal? = nil, showConvertedValue: Bool = true, showProjectionButton: Bool = false, showSpendingProjectionModal: Binding<Bool>? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if label == "Max spending on a plan", let amount, showConvertedValue {
                Text(
                    formatCurrency(
                        ExchangeRate.shared.convert(
                            amount,
                            from: "USD",
                            to: AppState.shared.currentUser?.currency ?? "USD"
                        ),
                        currency: AppState.shared.currentUser?.currency ?? "USD"
                    )
                )
                .font(.title3.weight(.bold))
                .foregroundColor(AppTheme.getMoneyNumberTextColor(amount: amount))
            }
            HStack(spacing: 4) {
                Text(value)
                    .font(label == "Max spending on a plan" ? .title3.weight(.bold) : .title3.weight(.bold))
                    .foregroundColor(label == "Max spending on a plan" && amount != nil
                                     ? AppTheme.getMoneyNumberTextColor(amount: amount!) : .white)
                if showProjectionButton, let showSpendingProjectionModal {
                    Button {
                        showSpendingProjectionModal.wrappedValue = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
    }

    private var searchAndFilterSection: some View {
        Picker("Filter", selection: $viewModel.filter) {
            ForEach(PlansViewModel.PlanFilter.allCases, id: \.self) { filter in
                Text(filter.localizedKey).tag(filter)
            }
        }
        .pickerStyle(.segmented)
    }

    private var plansList: some View {
        VStack(spacing: AppTheme.spacing) {
            ForEach(viewModel.filteredPlans) { plan in
                NavigationLink(destination: PlanDetailView(plan: plan)) {
                    PlanCard(plan: plan, orderStats: viewModel.planOrderStats[plan.id])
                }
            }
        }
    }

    private func formatCurrency(_ amount: Int, currency: String = "VND") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier(forCurrency: currency))
        if let formatted = formatter.string(from: NSNumber(value: amount)) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }

    private func formatCurrency(_ amount: Decimal, currency: String = "VND") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier(forCurrency: currency))
        if let formatted = formatter.string(from: amount as NSDecimalNumber) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }
}

struct PlanCard: View {
    @EnvironmentObject private var appState: AppState
    let plan: Plan
    let orderStats: PlanOrderStats?

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(AssetLabels.translateAssetType(plan.assetType, locale: appState.appLocale.rawValue).uppercased())
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppTheme.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.primaryLight)
                        .cornerRadius(4)

                    Text(plan.positionClosed ? "Closed" : "Active")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(plan.positionClosed ? AppTheme.error : AppTheme.success)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background((plan.positionClosed ? AppTheme.error : AppTheme.success).opacity(0.12))
                        .cornerRadius(10)

                    if !plan.positionClosed {
                        HStack(spacing: 4) {
                            Text("TO BE SPENT:")
                                .font(.system(size: 10, weight: .semibold))
                            Text(formatCurrency(orderStats?.toBeSpent ?? Decimal(calculateToBeSpent()), currency: plan.cycleCurrency))
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundColor(getToBeSpentColor())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(getToBeSpentColor().opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(getToBeSpentColor().opacity(0.3), lineWidth: 1)
                        )
                        .cornerRadius(10)
                    }

                    Spacer()
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(AssetLabels.translateAssetName(assetType: plan.assetType, assetName: plan.assetName, locale: appState.appLocale.rawValue))
                        .font(.headline.weight(.semibold))
                        .foregroundColor(AppTheme.textPrimary)

                    HStack(spacing: 0) {
                        Text(formatCurrency(plan.cycleAmount, currency: plan.cycleCurrency))
                        Text(" / ")
                        Text(LocalizedStringKey(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle)))
                        if !plan.positionClosed {
                            Text(" · ")
                            Text("\(cycleCount) / \(plan.cycle) ")
                            Text(LocalizedStringKey(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle).capitalized))
                                .foregroundColor(cycleCount > plan.cycle ? AppTheme.error : AppTheme.textSecondary)
                        }
                    }
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                }
            }

            if !plan.positionClosed {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppTheme.textTertiary.opacity(0.18))
                        Capsule()
                            .fill(cycleCount > plan.cycle ? AppTheme.error : AppTheme.primary)
                            .frame(width: geometry.size.width * CGFloat(cycleProgress))
                    }
                }
                .frame(height: 6)
            }

            if plan.positionClosed {
                Divider()
            }

            HStack {
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOTAL \(QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue))")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        if let totalUnits = orderStats?.totalUnits {
                            Text(AppTheme.formatUnits(totalUnits))
                                .font(.caption.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                        } else {
                            Text("0")
                                .font(.caption.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOTAL COST")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(orderStats?.totalCost ?? Decimal(0), currency: plan.cycleCurrency))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(appState.localized("Avg per")) \(QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue))".uppercased())
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(orderStats?.averageCostPerUnit ?? Decimal(0), currency: plan.cycleCurrency))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(16)
        .background(AppTheme.surface)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(color: AppTheme.shadowColor, radius: AppTheme.shadowRadius, x: 0, y: AppTheme.shadowY)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .contentShape(Rectangle())
    }

    private var cycleCount: Int {
        ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit) + 1
    }

    private var cycleProgress: Double {
        guard plan.cycle > 0 else { return 0 }
        return min(1, max(0, Double(cycleCount) / Double(plan.cycle)))
    }

    private func calculateToBeSpent() -> Int {
        let cycleCountPassed = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit)
        return (cycleCountPassed + 1) * plan.cycleAmount
    }

    private func formatCurrency(_ amount: Int, currency: String = "VND") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier(forCurrency: currency))
        if let formatted = formatter.string(from: NSNumber(value: amount)) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }

    private func formatCurrency(_ amount: Decimal, currency: String = "VND") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: localeIdentifier(forCurrency: currency))
        if let formatted = formatter.string(from: amount as NSDecimalNumber) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }

    private func getToBeSpentColor() -> Color {
        let toBeSpent = orderStats?.toBeSpent ?? Decimal(calculateToBeSpent())
        return AppTheme.getToBeSpentBadgeColor(amount: toBeSpent)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(AppState.shared)
    }
}
