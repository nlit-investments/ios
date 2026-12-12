import Foundation

struct UpdateOrderRequest: Codable {
    let planId: UUID
    let price: Decimal
    let datetime: Date
    let amount: Decimal
    let cost: Decimal
}
