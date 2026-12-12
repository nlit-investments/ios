import SwiftUI

struct SpendingProjection: Identifiable {
    let plan: Plan
    let projected: Decimal
    let actual: Decimal
    let variance: Decimal
    let varianceUSD: Decimal

    var id: UUID {
        plan.id
    }

    var isOverSpent: Bool {
        variance < 0
    }
}

struct SpendingProjectionModal: View {
    @Environment(\.dismiss) private var dismiss

    let plans: [Plan]
    let orders: [Order]
    let planOrderStats: [UUID: PlanOrderStats]
    let onSelectPlan: (Plan) -> Void

    private var projections: [SpendingProjection] {
        plans
            .filter { !$0.positionClosed }
            .compactMap { plan in
                let projected: Decimal
                let actual: Decimal
                let variance: Decimal

                if let stats = planOrderStats[plan.id] {
                    actual = stats.totalCost
                    variance = stats.toBeSpent
                    projected = actual + variance
                } else {
                    let planOrders = orders.filter { $0.planId == plan.id }
                    projected = ProjectionCalculator.projectedSpend(plan: plan)
                    actual = planOrders.reduce(Decimal(0)) { result, order in
                        result + order.cost
                    }
                    variance = projected - actual
                }

                guard absDecimal(variance) > Decimal(0.000001) else {
                    return nil
                }

                return SpendingProjection(
                    plan: plan,
                    projected: projected,
                    actual: actual,
                    variance: variance,
                    varianceUSD: ExchangeRate.shared.toUSD(
                        variance,
                        from: plan.cycleCurrency
                    )
                )
            }
    }

    private var overSpent: [SpendingProjection] {
        projections
            .filter(\.isOverSpent)
            .sorted { absDecimal($0.varianceUSD) > absDecimal($1.varianceUSD) }
    }

    private var notSpendingEnough: [SpendingProjection] {
        projections
            .filter { !$0.isOverSpent }
            .sorted { absDecimal($0.varianceUSD) > absDecimal($1.varianceUSD) }
    }

    private var totalOverSpentUSD: Decimal {
        overSpent.reduce(Decimal(0)) { result, projection in
            result + absDecimal(projection.varianceUSD)
        }
    }

    private var totalNotSpendingEnoughUSD: Decimal {
        notSpendingEnough.reduce(Decimal(0)) { result, projection in
            result + projection.varianceUSD
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        if overSpent.isEmpty {
                            Text("The market changes, and we just have love for everything.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.primary)
                        } else {
                            Text("The crowd is busy overthinking the past and worrying about the future. Don't be one of them.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.error)
                        }
                    }

                    if projections.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 12
                        ) {
                            projectionColumn(
                                title: "Everything has potential",
                                icon: "arrow.down.right.circle.fill",
                                tint: AppTheme.error,
                                total: totalOverSpentUSD,
                                projections: overSpent
                            )
                            projectionColumn(
                                title: "Blooming",
                                icon: "arrow.up.right.circle.fill",
                                tint: AppTheme.primary,
                                total: totalNotSpendingEnoughUSD,
                                projections: notSpendingEnough
                            )
                        }
                    }

                    Text("Select a plan to open its details")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding()
            }
            .navigationTitle("Now is what matters and ...")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 34))
                .foregroundStyle(AppTheme.success)
            Text("All open plans are following their projections.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private func projectionColumn(
        title: LocalizedStringKey,
        icon: String,
        tint: Color,
        total: Decimal,
        projections: [SpendingProjection]
    ) -> some View {
        let userCurrency = (AppState.shared.currentUser?.currency ?? "USD")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        
        return VStack {
            VStack(alignment: .leading, spacing: 10) {
                VStack {
                    HStack(spacing: 6) {
                        Image(systemName: icon)
                            .foregroundStyle(tint)
                        Text(title)
                            .font(.headline.weight(.semibold))
                    }
                    // Group currency texts and offset by the icon size + spacing so they align under the title text
                    VStack(alignment: .leading, spacing: 4) {
                        if userCurrency != "USD" {
                            Text(
                                formatCurrency(
                                    ExchangeRate.shared.convert(
                                        total,
                                        from: "USD",
                                        to: AppState.shared.currentUser?.currency ?? "USD"
                                    ),
                                    currency: AppState.shared.currentUser?.currency ?? "USD"
                                )
                            )
                            .font(.caption.weight(.bold))
                            .foregroundStyle(tint)
                        }
                        Text(formatCurrency(total, currency: "USD"))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(tint)
                    }
                    .padding(.leading, 24)
                }
                .padding(.bottom)

                if projections.isEmpty {
                    Text("No plans in this category")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 18)
                        .background(AppTheme.surface)
                        .cornerRadius(AppTheme.cornerRadius)
                } else {
                    ForEach(projections) { projection in
                        ProjectionRow(projection: projection, onSelectPlan: onSelectPlan)
                    }
                }
            }
            .padding(12)
            .background(AppTheme.surface)
            .cornerRadius(AppTheme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
            Spacer()
        }
    }
}

private struct ProjectionRow: View {
    let projection: SpendingProjection
    let onSelectPlan: (Plan) -> Void

    private var currency: String {
        projection.plan.cycleCurrency
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
    }

    var body: some View {
        Button {
            onSelectPlan(projection.plan)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(projection.plan.assetName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.textPrimary)
                            .lineLimit(1)
                        Text("\(projection.plan.assetType.uppercased()) · \(projection.plan.cycleAmount) \(currency) / \(AppState.pluralizedCycleUnit(projection.plan.cycleUnit, count: projection.plan.cycle))")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(varianceText)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(projection.isOverSpent ? AppTheme.error : AppTheme.primary)
                }

                HStack(spacing: 8) {
                    projectionMetric(label: "Projected", value: formatCurrency(projection.projected, currency: currency))
                    projectionMetric(label: "Actual", value: formatCurrency(projection.actual, currency: currency))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(AppTheme.surfaceSecondary)
            .cornerRadius(AppTheme.cornerRadiusSmall)
        }
        .buttonStyle(.plain)
    }

    private var varianceText: String {
        let sign = projection.variance < 0 ? "-" : "+"
        return "\(sign)\(formatCurrency(absDecimal(projection.variance), currency: currency))"
    }

    private func projectionMetric(label: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private func absDecimal(_ value: Decimal) -> Decimal {
    value < 0 ? -value : value
}

private func formatCurrency(_ amount: Int, currency: String) -> String {
    formatCurrency(Decimal(amount), currency: currency)
}

private func formatCurrency(_ amount: Decimal, currency: String) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "en_US")
    let code = currency
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .uppercased()
    if let formatted = formatter.string(from: amount as NSDecimalNumber) {
        return "\(formatted) \(code)"
    }
    return "\(amount) \(code)"
}
