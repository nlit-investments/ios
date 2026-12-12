import Foundation

struct UpdatePlanPositionClosedRequest: Codable {
    let positionClosed: Bool

    enum CodingKeys: String, CodingKey {
        case positionClosed = "positionClosed"
    }
}
