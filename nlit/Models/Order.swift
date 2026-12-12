import Foundation

struct Order: Identifiable, Codable, Equatable {
    let id: UUID
    let userId: UUID
    let planId: UUID
    let price: Decimal
    let datetime: Date
    let amount: Decimal
    let cost: Decimal

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "userId"
        case planId = "planId"
        case price
        case datetime
        case amount
        case cost
    }
}
