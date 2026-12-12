import Foundation
import Combine
import SwiftUI

@MainActor
final class PlansViewModel: ObservableObject {
    
    @Published var plans: [Plan] = []
    @Published var planOrderStats: [UUID: PlanOrderStats] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var maxSpendingUSD: Decimal = 0
    
    @Published var searchText: String = ""
    @Published var filter: PlanFilter = .open
    @Published var hasLoadedPlans: Bool = false
    
    private let apiService: APIService
    
    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }
    
    enum PlanFilter: String, CaseIterable {
        case all = "All"
        case open = "Active"
        case closed = "Closed"

        var localizedKey: LocalizedStringKey {
            switch self {
            case .all: return "All"
            case .open: return "Active"
            case .closed: return "Closed"
            }
        }
    }
    
    var filteredPlans: [Plan] {
        switch filter {
        case .all:
            return plans.filter { plan in
                searchText.isEmpty || 
                plan.assetName.localizedCaseInsensitiveContains(searchText) ||
                plan.assetType.localizedCaseInsensitiveContains(searchText)
            }
        case .open:
            return plans.filter { plan in
                !plan.positionClosed &&
                (searchText.isEmpty || 
                 plan.assetName.localizedCaseInsensitiveContains(searchText) ||
                 plan.assetType.localizedCaseInsensitiveContains(searchText))
            }
        case .closed:
            return plans.filter { plan in
                plan.positionClosed &&
                (searchText.isEmpty || 
                 plan.assetName.localizedCaseInsensitiveContains(searchText) ||
                 plan.assetType.localizedCaseInsensitiveContains(searchText))
            }
        }
    }
    
    var stats: PlanStats {
        let openPlans = plans.filter { !$0.positionClosed }
        let closedPlans = plans.filter { $0.positionClosed }

        return PlanStats(
            openPlans: openPlans.count,
            closedPlans: closedPlans.count,
            total: plans.count
        )
    }
    
    func fetchPlans() async {
        if hasLoadedPlans { return }
        isLoading = true
        errorMessage = nil
        
        do {
            let response: [Plan] = try await apiService.request(endpoint: .plans)
            plans = response
            AppState.shared.updateCachedPlans(response)
            await calculateStats()
        } catch let error as AppError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }

        await ExchangeRate.shared.fetchRates()
        recomputeMaxSpendingUSD()
        hasLoadedPlans = true
        isLoading = false
    }
    
    func forceRefreshPlans() async {
        hasLoadedPlans = false
        await fetchPlans()
    }

    /// Converts the sum of open plans' toBeSpent into USD using each plan's
    /// cycleCurrency and the current exchange rates, storing it in `maxSpendingUSD`.
    func recomputeMaxSpendingUSD() {
        let exchangeRate = ExchangeRate.shared
        let openPlans = plans.filter { !$0.positionClosed }
        maxSpendingUSD = openPlans.reduce(Decimal(0)) { sum, plan in
            let cycleCountPassed = ProjectionCalculator.cycleCountPassed(createdAt: plan.createdAt, cycleUnit: plan.cycleUnit)
            let fallbackToBeSpent = Decimal(cycleCountPassed + 1) * Decimal(plan.cycleAmount)
            let toBeSpent = planOrderStats[plan.id]?.toBeSpent ?? fallbackToBeSpent
            return sum + exchangeRate.toUSD(toBeSpent, from: plan.cycleCurrency)
        }
    }
    
    func calculateStats() async {
        guard let orders: [Order] = try? await apiService.request(endpoint: .orders) else {
            planOrderStats = [:]
            return
        }
        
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
    
    func createPlan(
        assetType: String,
        assetName: String,
        cycle: Int,
        cycleUnit: String,
        cycleAmount: Int,
        quantityUnit: String = "unit",
        cycleCurrency: String,
        userId: UUID
    ) async throws {
        let request = CreatePlanRequest(
            userId: userId,
            assetType: assetType,
            assetName: assetName,
            cycle: cycle,
            cycleUnit: cycleUnit.lowercased(),
            cycleAmount: cycleAmount,
            quantityUnit: quantityUnit,
            cycleCurrency: cycleCurrency.uppercased()
        )
        let _: Plan = try await apiService.request(endpoint: .createPlan, body: request)
        await forceRefreshPlans()
        await PushNotificationService.shared.promptForFirstPlanNotifications()
    }
    
    func refreshPlans() {
        Task {
            await fetchPlans()
        }
    }
}

struct PlanStats {
    let openPlans: Int
    let closedPlans: Int
    let total: Int
}

struct PlanOrderStats {
    let totalOrders: Int
    let totalCost: Decimal
    let totalUnits: Decimal
    let averageCostPerUnit: Decimal
    let toBeSpent: Decimal
}
