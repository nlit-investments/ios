import Foundation

struct ApnsDeviceResponse: Codable, Equatable {
    let id: UUID
    let environment: String
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case environment
        case updatedAt
    }
}
