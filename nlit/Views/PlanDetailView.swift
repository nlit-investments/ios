import SwiftUI

struct PlanDetailView: View {
    @State private var plan: Plan
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var showEditPlanModal: Bool = false
    @State private var showingDeleteAlert = false
    @State private var showCreateOrderModal: Bool = false
    @State private var showSpendingProjectionModal: Bool = false
    @State private var editingOrder: Order? = nil
    @State private var orders: [Order] = []
    @State private var isLoadingOrders: Bool = false
    @StateObject private var viewModel = PlansViewModel()

    init(plan: Plan) {
        self._plan = State(initialValue: plan)
    }
    
    private var orderStats: PlanOrderStats {
        let totalOrders = orders.count
        let totalCost = orders.reduce(Decimal(0)) { $0 + $1.cost }
        let totalUnits = orders.reduce(Decimal(0)) { $0 + $1.amount }
        let averageCostPerUnit = totalUnits > 0 ? totalCost / totalUnits : Decimal(0)
        let cycleCountPassed = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit)
        let toBeSpent = Decimal(cycleCountPassed + 1) * Decimal(plan.cycleAmount) - totalCost
        
        return PlanOrderStats(
            totalOrders: totalOrders,
            totalCost: totalCost,
            totalUnits: totalUnits,
            averageCostPerUnit: averageCostPerUnit,
            toBeSpent: toBeSpent
        )
    }
    
    private var toBeSpent: Decimal {
        orderStats.toBeSpent
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    headerCard
                }
                
                 // Plan details card
                 Section("Plan details") {
                     LabeledContent("Asset type", value: AssetLabels.translateAssetType(plan.assetType, locale: appState.appLocale.rawValue).uppercased())
                      LabeledContent("Cycle") {
                          HStack {
                              if !plan.positionClosed {
                                  let cycleCount = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit) + 1
                                  HStack(spacing: 4) {
                                      Text("\(cycleCount) / \(plan.cycle)")
                                      if cycleCount > plan.cycle {
                                          Image(systemName: "exclamationmark.triangle.fill")
                                              .foregroundColor(AppTheme.error)
                                      }
                                  }
                              }
                              Text(LocalizedStringKey(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle)))
                          }
                      }
                     LabeledContent("Cycle amount", value: formatCurrency(plan.cycleAmount, currency: plan.cycleCurrency))
                      LabeledContent(
                          "Quantity unit",
                          value: QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue)
                      )
                      LabeledContent("Status") {
                          Text(plan.positionClosed ? "Closed" : "Active")
                              .foregroundColor(plan.positionClosed ? AppTheme.error : AppTheme.success)
                      }
                 }
                
                // Orders section
                Section("Orders for this plan") {
                    if !orders.isEmpty {
                        HStack {
                            Text("")
                            Spacer()
                            
                            HStack(spacing: 20) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(orderStats.totalOrders)")
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text("ORDERS")
                                        .font(.caption2)
                                        .foregroundColor(AppTheme.textTertiary)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(AppTheme.formatUnits(orderStats.totalUnits))
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                Text("TOTAL \(QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue))")
                                    .font(.caption2)
                                    .foregroundColor(AppTheme.textTertiary)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(formatCurrency(orderStats.totalCost, currency: plan.cycleCurrency))
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text("TOTAL COST")
                                        .font(.caption2)
                                        .foregroundColor(AppTheme.textTertiary)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(formatCurrency(orderStats.averageCostPerUnit, currency: plan.cycleCurrency))
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text("\(appState.localized("Avg per")) \(QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue))".uppercased())
                                        .font(.caption2)
                                        .foregroundColor(AppTheme.textTertiary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    if orders.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "bag")
                                .font(.system(size: 32))
                                .foregroundColor(AppTheme.textTertiary)
                            Text("No orders yet for this plan")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                    } else {
                        ForEach(orders) { order in
                            OrderRow(order: order, plan: plan, onTap: {
                                editingOrder = order
                                showCreateOrderModal = true
                            }, showCardStyle: false, onEdit: {
                                editingOrder = order
                                showCreateOrderModal = true
                            })
                        }
                    }
                }
            }
            .navigationTitle("\(plan.assetName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction){
                    Menu {
                        Button("Add An Order") {
                            editingOrder = nil
                            showCreateOrderModal = true
                        }
                        Divider()
                        Button("Edit Plan") {
                            showEditPlanModal = true
                        }
                        Divider()
                        Button("Close Plan", role: .destructive) {
                            showingDeleteAlert = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showCreateOrderModal) {
                CreateOrderView(planId: plan.id, editingOrder: editingOrder)
            }
            .onChange(of: showCreateOrderModal) { newValue in
                if !newValue {
                    editingOrder = nil
                }
            }
            .sheet(isPresented: $showEditPlanModal) {
                CreatePlanModalView(isPresented: $showEditPlanModal, editingPlan: plan) {
                    if let updatedPlan = AppState.shared.cachedPlans.first(where: { $0.id == plan.id }) {
                        plan = updatedPlan
                    }
                    Task {
                        await viewModel.forceRefreshPlans()
                    }
                }
            }
            .alert("Close Show?", isPresented: $showingDeleteAlert) {
                Button("Close", role: .destructive){
                    Task {
                        await closePlan()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently close \(plan.assetName) from your plans.")
            }
            .sheet(isPresented: $showSpendingProjectionModal) {
                SpendingProjectionModal(
                    plans: viewModel.plans,
                    orders: AppState.shared.cachedOrders,
                    planOrderStats: viewModel.planOrderStats,
                    onSelectPlan: { selectedPlan in
                        showSpendingProjectionModal = false
                        Task {
                            await fetchOrders(for: selectedPlan)
                        }
                    }
                )
            }
            .task {
                if AppState.shared.cachedOrders.isEmpty {
                    await fetchOrders()
                } else {
                    orders = AppState.shared.cachedOrders.filter { $0.planId == plan.id }
                }

                if !AppState.shared.cachedPlans.isEmpty {
                    viewModel.plans = AppState.shared.cachedPlans
                    // Ensure planOrderStats is populated before computing max spending
                    await viewModel.calculateStats()
                    viewModel.recomputeMaxSpendingUSD()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .createOrderSuccess)) { _ in
                orders = AppState.shared.cachedOrders.filter { $0.planId == plan.id }
            }
        }
    }
    
    private func fetchOrders(for selectedPlan: Plan? = nil) async {
        guard !isLoadingOrders else { return }
        isLoadingOrders = true

        let targetPlan = selectedPlan ?? plan

        do {
            let response: [Order] = try await APIService.shared.request(endpoint: .orders)
            orders = response.filter { $0.planId == targetPlan.id }
            AppState.shared.updateCachedOrders(response)
            if let selectedPlan {
                plan = selectedPlan
            }
        } catch {
            orders = []
        }

        isLoadingOrders = false
    }

    private func closePlan() async {
        do {
            let closedPlan: Plan = try await APIService.shared.request(
                endpoint: .closePlan(id: plan.id),
                body: UpdatePlanPositionClosedRequest(positionClosed: true)
            )
            AppState.shared.updateCachedPlan(closedPlan)
            NotificationCenter.default.post(name: .planUpdateSuccess, object: closedPlan)
            dismiss()
        } catch {
            // Handle error - could show an alert
            print("Failed to close plan: \(error)")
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
    
    private func localeIdentifier(forCurrency currency: String) -> String {
        return "en_US"
    }

    private var headerCard: some View {
        let userCurrency = (AppState.shared.currentUser?.currency ?? "USD")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let planCurrency = plan.cycleCurrency
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let convertedValue = userCurrency == planCurrency
            ? nil
            : formatCurrency(
                ExchangeRate.shared.convert(
                    viewModel.maxSpendingUSD,
                    from: "USD",
                    to: userCurrency
                ),
                currency: userCurrency
            )

        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                metricItem(label: "TO BE SPENT:", value: "\(formatCurrency(toBeSpent, currency: plan.cycleCurrency))", isToBeSpent: true)
                Spacer()
                metricItem(
                    label: "Max spending on this plan",
                    value: formatCurrency(viewModel.maxSpendingUSD, currency: "USD"),
                    convertedValue: convertedValue,
                    isToBeSpent: false,
                    showProjectionButton: true
                )
            }
            .padding()
        }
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
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
    }

    private func metricItem(label: LocalizedStringKey, value: String = "", convertedValue: String? = nil, currency: String? = nil, isToBeSpent: Bool = false, showProjectionButton: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            let textColor = isToBeSpent ? AppTheme.getMoneyNumberTextColor(amount: toBeSpent) : AppTheme.getMoneyNumberTextColor(amount: viewModel.maxSpendingUSD)

            if !value.isEmpty {
                if let converted = convertedValue {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(converted)
                            .font(.title3.weight(.bold))
                            .foregroundColor(textColor)
                        Text(value)
                            .font(.title3.weight(.bold))
                            .foregroundColor(textColor)
                    }
                } else {
                    Text(value)
                        .font(.title3.weight(.bold))
                        .foregroundColor(textColor)
                }
            }

            HStack(spacing: 4) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                if showProjectionButton, viewModel.maxSpendingUSD != 0 {
                    Button {
                        showSpendingProjectionModal = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
        }
    }
}

struct PlanDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PlanDetailView(plan: Plan(
            id: UUID(),
            userId: UUID(),
            assetType: "crypto",
            assetName: "Bitcoin",
            cycle: 1,
            cycleUnit: "month",
            cycleAmount: 100,
            cycleCurrency: "USD",
            positionClosed: false,
            createdAt: Date().addingTimeInterval(-30*24*3600),
            updatedAt: Date()
        ))
        .environmentObject(AppState.shared)
    }
}
