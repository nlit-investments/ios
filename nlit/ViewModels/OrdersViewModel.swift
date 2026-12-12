import Foundation
import Combine
import SwiftUI

@MainActor
final class OrdersViewModel: ObservableObject {
    
    @Published var orders: [Order] = []
    @Published var planTotals: [UUID: Decimal] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    
    private let apiService: APIService
    
    var filteredOrders: [Order] {
        var filtered = orders
        
        if !searchText.isEmpty {
            filtered = filtered.filter { order in
                let matchesOrderID = order.id.uuidString.localizedCaseInsensitiveContains(searchText)
                let matchesPlan: Bool = {
                    guard let plan = AppState.shared.getPlan(byId: order.planId) else {
                        return false
                    }
                    return plan.assetName.localizedCaseInsensitiveContains(searchText) ||
                        plan.assetType.localizedCaseInsensitiveContains(searchText) ||
                        plan.cycleCurrency.localizedCaseInsensitiveContains(searchText)
                }()
                return matchesOrderID || matchesPlan
            }
        }
        
        return filtered
    }
    
    var totalOrders: Int {
        orders.count
    }
    
    var trackedPlans: Int {
        Set(orders.map { $0.planId }).count
    }
    
    var openPlansAvailable: Int {
        // Calculate based on actual plan data from cache
        let openPlans = AppState.shared.cachedPlans.filter { !$0.positionClosed }
        return openPlans.count
    }
    
    init(apiService: APIService = .shared) {
        self.apiService = apiService
    }
    
    func fetchOrders() async {
        isLoading = true
        errorMessage = nil
        
        // Check cache first
        if !AppState.shared.cachedOrders.isEmpty {
            orders = AppState.shared.cachedOrders
            calculatePlanTotals()
            isLoading = false
            return
        }
        
        do {
            let response: [Order] = try await apiService.request(endpoint: .orders)
            orders = response
            AppState.shared.updateCachedOrders(response)
            calculatePlanTotals()
        } catch let error as AppError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func forceRefreshOrders() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response: [Order] = try await apiService.request(endpoint: .orders)
            orders = response
            AppState.shared.updateCachedOrders(response)
            calculatePlanTotals()
        } catch let error as AppError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    private func calculatePlanTotals() {
        var totals: [UUID: Decimal] = [:]
        for order in orders {
            totals[order.planId, default: Decimal(0)] += order.cost
        }
        planTotals = totals
    }
    
    func refreshOrders() {
        Task {
            await fetchOrders()
        }
    }
    
    func getPlan(for order: Order) -> Plan? {
        AppState.shared.getPlan(byId: order.planId)
    }
}
