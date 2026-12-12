import Foundation
import Combine
import SwiftUI

@MainActor
final class CreateOrderViewModel: ObservableObject {
    @Published var selectedPlan: Plan? {
        didSet {
            if editingOrder == nil, let selectedPlan {
                costText = String(selectedPlan.cycleAmount)
            }
        }
    }
    @Published var priceText: String = ""
    @Published var amountText: String = ""
    @Published var costText: String = ""
    @Published var datetime: Date = Date()
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showPlanPicker: Bool = false
    @Published var showReauthentication: Bool = false

    let planId: UUID?
    private let apiService = APIService.shared
    private let editingOrder: Order?

    init(planId: UUID? = nil, editingOrder: Order? = nil) {
        self.planId = planId
        self.editingOrder = editingOrder

        if let id = planId, let cachedPlan = AppState.shared.cachedPlans.first(where: { $0.id == id }) {
            selectedPlan = cachedPlan
        }

        if let order = editingOrder {
            selectedPlan = AppState.shared.cachedPlans.first(where: { $0.id == order.planId })
            priceText = Self.stringFromDecimal(order.price, scale: Self.priceScale)
            amountText = Self.stringFromDecimal(order.amount, scale: Self.amountScale)
            costText = Self.stringFromDecimal(order.cost, scale: Self.priceScale)
            datetime = order.datetime
        }
    }

    private static let priceScale = 2
    private static let amountScale = 8

    private static func rounded(_ decimal: Decimal, scale: Int) -> Decimal {
        var input = decimal
        var result = Decimal()
        NSDecimalRound(&result, &input, scale, .plain)
        return result
    }

    private static func stringFromDecimal(_ decimal: Decimal, scale: Int) -> String {
        let number = NSDecimalNumber(decimal: rounded(decimal, scale: scale))
        return number.stringValue
    }

    private static func decimal(from string: String) -> Decimal? {
        return Decimal(string: string)
    }

    var isEditing: Bool {
        editingOrder != nil
    }

    var canSubmit: Bool {
        guard selectedPlan != nil else { return false }

        if isEditing {
            let currentValuesChanged = Self.decimal(from: priceText) != editingOrder?.price ||
                                       Self.decimal(from: amountText) != editingOrder?.amount ||
                                       Self.decimal(from: costText) != editingOrder?.cost ||
                                       datetime != editingOrder?.datetime
            guard currentValuesChanged else { return false }
        }

        let filledFields = [priceText, amountText, costText].filter { field in
            !field.isEmpty && Self.decimal(from: field) != nil
        }.count

        return filledFields >= 2
    }

    private func calculateMissingFields() {
        let price = Self.decimal(from: priceText)
        let amount = Self.decimal(from: amountText)
        let cost = Self.decimal(from: costText)

        let hasPrice = price != nil
        let hasAmount = amount != nil
        let hasCost = cost != nil

        if hasPrice && hasAmount && hasCost {
            if price! > 0 {
                let newAmount = cost! / price!
                amountText = Self.stringFromDecimal(newAmount, scale: Self.amountScale)
            } else {
                amountText = "0"
                costText = "0"
            }
        } else if hasPrice && hasAmount {
            let newCost = (price == 0 || amount == 0) ? 0 : price! * amount!
            costText = Self.stringFromDecimal(newCost, scale: Self.priceScale)
        } else if hasPrice && hasCost, price! > 0 {
            let newAmount = cost! / price!
            amountText = Self.stringFromDecimal(newAmount, scale: Self.amountScale)
        } else if hasAmount && hasCost, amount! > 0 {
            let newPrice = cost! / amount!
            priceText = Self.stringFromDecimal(newPrice, scale: Self.priceScale)
        }
    }

    private func validateAndPrepare(price: inout Decimal, amount: inout Decimal, cost: inout Decimal, planId: inout UUID) -> Bool {
        guard let plan = selectedPlan,
              let p = Self.decimal(from: priceText),
              let a = Self.decimal(from: amountText),
              let c = Self.decimal(from: costText) else {
            errorMessage = "Please enter valid numeric values for at least 2 fields"
            return false
        }

        price = Self.rounded(p, scale: Self.priceScale)
        amount = Self.rounded(a, scale: Self.amountScale)
        cost = Self.rounded(c, scale: Self.priceScale)
        planId = plan.id
        return true
    }

    func createOrder() async {
        errorMessage = nil
        guard canSubmit else { return }

        calculateMissingFields()

        var price: Decimal = 0
        var amount: Decimal = 0
        var cost: Decimal = 0
        var planId: UUID = UUID()

        guard validateAndPrepare(price: &price, amount: &amount, cost: &cost, planId: &planId) else {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let request = CreateOrderRequest(
                planId: planId,
                price: price,
                datetime: datetime,
                amount: amount,
                cost: cost
            )
            let _: Order = try await apiService.request(endpoint: .createOrder, body: request, suppress401Notification: true)
            async let plansTask: [Plan] = apiService.request(endpoint: .plans)
            async let ordersTask: [Order] = apiService.request(endpoint: .orders)
            let plansResponse: [Plan] = try await plansTask
            let ordersResponse: [Order] = try await ordersTask
            AppState.shared.updateCachedPlans(plansResponse)
            AppState.shared.updateCachedOrders(ordersResponse)
            NotificationCenter.default.post(name: .createOrderSuccess, object: nil)
            await PushNotificationService.shared.promptForFirstPlanNotifications()
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                if case AppError.unauthorized = error {
                    showReauthentication = true
                }
            }
        }
    }

    func updateOrder() async {
        errorMessage = nil
        guard canSubmit, let order = editingOrder else { return }

        calculateMissingFields()

        var price: Decimal = 0
        var amount: Decimal = 0
        var cost: Decimal = 0
        var planId: UUID = UUID()

        guard validateAndPrepare(price: &price, amount: &amount, cost: &cost, planId: &planId) else {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let request = UpdateOrderRequest(
                planId: planId,
                price: price,
                datetime: datetime,
                amount: amount,
                cost: cost
            )
            let _: Order = try await apiService.request(endpoint: .updateOrder(id: order.id), body: request, suppress401Notification: true)
            async let plansTask: [Plan] = apiService.request(endpoint: .plans)
            async let ordersTask: [Order] = apiService.request(endpoint: .orders)
            let plansResponse: [Plan] = try await plansTask
            let ordersResponse: [Order] = try await ordersTask
            AppState.shared.updateCachedPlans(plansResponse)
            AppState.shared.updateCachedOrders(ordersResponse)
            NotificationCenter.default.post(name: .createOrderSuccess, object: nil)
            await PushNotificationService.shared.promptForFirstPlanNotifications()
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                if case AppError.unauthorized = error {
                    showReauthentication = true
                }
            }
        }
    }
}
