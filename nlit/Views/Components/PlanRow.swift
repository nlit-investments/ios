import SwiftUI

struct PlanRow: View {
    @EnvironmentObject private var appState: AppState

    let plan: Plan
    let orderStats: PlanOrderStats?

    var body: some View {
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

                if !plan.positionClosed, let toBeSpent = orderStats?.toBeSpent {
                    HStack(spacing: 4) {
                        Text("TO BE SPENT:")
                            .font(.system(size: 10, weight: .semibold))
                        Text(formatCurrency(toBeSpent, currency: plan.cycleCurrency))
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(AppTheme.getToBeSpentBadgeColor(amount: toBeSpent))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppTheme.getToBeSpentBadgeColor(amount: toBeSpent).opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(AppTheme.getToBeSpentBadgeColor(amount: toBeSpent).opacity(0.3), lineWidth: 1)
                    )
                    .cornerRadius(10)
                }
            }

            Text(AssetLabels.translateAssetName(assetType: plan.assetType, assetName: plan.assetName, locale: appState.appLocale.rawValue))
                .font(.headline.weight(.semibold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 0) {
                Text(formatCurrency(Decimal(plan.cycleAmount), currency: plan.cycleCurrency))
                Text(" / ")
                Text(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle))
                
                if !plan.positionClosed {
                    Text(" · ")
                    Text("\(cycleCount) / \(plan.cycle) \(AppState.pluralizedCycleUnit(plan.cycleUnit, count: plan.cycle))")
                        .font(.caption2)
                        .foregroundColor(cycleCount > plan.cycle ? AppTheme.error : AppTheme.textSecondary)
                }
            }
            .font(.caption)
            .foregroundColor(AppTheme.textSecondary)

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

            if let stats = orderStats {
                if plan.positionClosed {
                    Divider()
                }

                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOTAL UNITS")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(AppTheme.formatUnits(stats.totalUnits))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOTAL COST")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(stats.totalCost, currency: plan.cycleCurrency))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(appState.localized("Avg per")) \(QuantityUnitLabels.label(for: plan.quantityUnit, locale: appState.appLocale.rawValue))")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                        Text(formatCurrency(stats.averageCostPerUnit, currency: plan.cycleCurrency))
                            .font(.caption.weight(.medium))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    Spacer()
                }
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
    }

    private var cycleCount: Int {
        ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit) + 1
    }

    private var cycleProgress: Double {
        guard plan.cycle > 0 else { return 0 }
        return min(1, max(0, Double(cycleCount) / Double(plan.cycle)))
    }

    private func formatCurrency(_ amount: Decimal, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")

        if let formatted = formatter.string(from: amount as NSDecimalNumber) {
            return "\(formatted) \(currency)"
        }
        return "\(amount) \(currency)"
    }

}

struct PlanRow_Previews: PreviewProvider {
    static var previews: some View {
        PlanRow(
            plan: Plan(
                id: UUID(),
                userId: UUID(),
                assetType: "crypto",
                assetName: "Bitcoin",
                cycle: 12,
                cycleUnit: "month",
                cycleAmount: 500,
                cycleCurrency: "USD",
                positionClosed: false,
                createdAt: Date(),
                updatedAt: Date()
            ),
            orderStats: PlanOrderStats(
                totalOrders: 3,
                totalCost: 1930,
                totalUnits: 0.04,
                averageCostPerUnit: 48250,
                toBeSpent: 570
            )
        )
        .padding()
        .environmentObject(AppState.shared)
    }
}
