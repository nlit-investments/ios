import Foundation

struct CreateOrderRequest: Codable {
    let planId: UUID
    let price: Decimal
    let datetime: Date
    let amount: Decimal
    let cost: Decimal

    enum CodingKeys: String, CodingKey {
        case planId = "planId"
        case price
        case datetime
        case amount
        case cost
    }
}
