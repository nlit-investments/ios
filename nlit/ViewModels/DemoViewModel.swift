import Foundation
import Combine
import SwiftUI

@MainActor
final class DemoViewModel: ObservableObject {
    @Published var plans: [Plan] = DemoData.plans
    @Published var orders: [Order] = DemoData.orders
    @Published var planOrderStats: [UUID: PlanOrderStats] = [:]
    @Published var maxSpendingUSD: Decimal = 0

    init() {
        calculateStats()
        recomputeMaxSpendingUSD()
    }

    var filteredPlans: [Plan] {
        plans
    }

    func getPlan(for order: Order) -> Plan? {
        plans.first(where: { $0.id == order.planId })
    }

    private func calculateStats() {
        var stats: [UUID: PlanOrderStats] = [:]
        for plan in plans {
            let planOrders = orders.filter { $0.planId == plan.id }
            let totalOrders = planOrders.count
            let totalCost = planOrders.reduce(Decimal(0)) { $0 + $1.cost }
            let totalUnits = planOrders.reduce(Decimal(0)) { $0 + $1.amount }
            let averageCostPerUnit = totalUnits > 0 ? totalCost / totalUnits : Decimal(0)
            let cycleCountPassed = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit)
            let toBeSpent = Decimal(cycleCountPassed + 1) * Decimal(plan.cycleAmount) - totalCost
            stats[plan.id] = PlanOrderStats(
                totalOrders: totalOrders,
                totalCost: totalCost,
                totalUnits: totalUnits,
                averageCostPerUnit: averageCostPerUnit,
                toBeSpent: toBeSpent
            )
        }
        planOrderStats = stats
    }

    func recomputeMaxSpendingUSD() {
        let openPlans = plans.filter { !$0.positionClosed }
        maxSpendingUSD = openPlans.reduce(Decimal(0)) { sum, plan in
            let cycleCountPassed = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit)
            let fallbackToBeSpent = Decimal(cycleCountPassed + 1) * Decimal(plan.cycleAmount)
            let toBeSpent = planOrderStats[plan.id]?.toBeSpent ?? fallbackToBeSpent
            let unitsPerUSD = getUnitsPerUSD(for: plan.cycleCurrency)
            return sum + toBeSpent / unitsPerUSD
        }
    }

    private func getUnitsPerUSD(for currency: String) -> Decimal {
        let code = currency.uppercased()
        switch code {
        case "USD": return 1
        case "VND": return 26055
        case "GBP": return 0.73786
        case "EUR": return 0.86071
        case "JPY": return 150
        case "CNY": return 7.2
        case "SGD": return 1.35
        case "AUD": return 1.52
        case "CAD": return 1.36
        case "INR": return 83
        case "KRW": return 1350
        default: return 1
        }
    }

}
