import Foundation

struct ProjectionCalculator {
    static func cycleCountPassed(createdAt: Date, cycleUnit: String, now: Date = Date()) -> Int {
        let calendar = Calendar.current
        
        switch cycleUnit.lowercased() {
        case "day", "daily":
            let components = calendar.dateComponents([.day], from: createdAt, to: now)
            return components.day ?? 0
        case "week", "weekly":
            let components = calendar.dateComponents([.weekOfYear], from: createdAt, to: now)
            return components.weekOfYear ?? 0
        case "month", "monthly":
            let components = calendar.dateComponents([.month], from: createdAt, to: now)
            return components.month ?? 0
        case "year", "yearly":
            let components = calendar.dateComponents([.year], from: createdAt, to: now)
            return components.year ?? 0
        default:
            return 0
        }
    }

    static func projectedSpend(plan: Plan) -> Decimal {
        Decimal(cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit) + 1) * Decimal(plan.cycleAmount)
    }

    static func toBeSpent(plan: Plan, orders: [Order]) -> Decimal {
        let actual = orders
            .filter { $0.planId == plan.id }
            .reduce(Decimal(0)) { result, order in
                result + order.cost
            }
        return projectedSpend(plan: plan) - actual
    }
}
