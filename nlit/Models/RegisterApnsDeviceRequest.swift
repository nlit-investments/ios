import Foundation

struct RegisterApnsDeviceRequest: Codable {
    let token: String
    let environment: String

    enum CodingKeys: String, CodingKey {
        case token
        case environment
    }
}
