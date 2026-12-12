import Foundation

struct Plan: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let userId: UUID
    let assetType: String
    let assetName: String
    let cycle: Int
    let cycleUnit: String
    let cycleAmount: Int
    let quantityUnit: String
    let cycleCurrency: String
    let positionClosed: Bool
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "userId"
        case assetType = "assetType"
        case assetName = "assetName"
        case cycle
        case cycleUnit = "cycleUnit"
        case cycleAmount = "cycleAmount"
        case quantityUnit = "quantityUnit"
        case cycleCurrency = "cycleCurrency"
        case positionClosed = "positionClosed"
        case createdAt = "createdAt"
        case updatedAt = "updatedAt"
    }

    init(
        id: UUID,
        userId: UUID,
        assetType: String,
        assetName: String,
        cycle: Int,
        cycleUnit: String,
        cycleAmount: Int,
        quantityUnit: String = "unit",
        cycleCurrency: String,
        positionClosed: Bool,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.userId = userId
        self.assetType = assetType
        self.assetName = assetName
        self.cycle = cycle
        self.cycleUnit = cycleUnit
        self.cycleAmount = cycleAmount
        self.quantityUnit = quantityUnit
        self.cycleCurrency = cycleCurrency
        self.positionClosed = positionClosed
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        userId = try container.decode(UUID.self, forKey: .userId)
        assetType = try container.decode(String.self, forKey: .assetType)
        assetName = try container.decode(String.self, forKey: .assetName)
        cycle = try container.decode(Int.self, forKey: .cycle)
        cycleUnit = try container.decode(String.self, forKey: .cycleUnit)
        cycleAmount = try container.decode(Int.self, forKey: .cycleAmount)
        quantityUnit = try container.decodeIfPresent(String.self, forKey: .quantityUnit) ?? "unit"
        cycleCurrency = try container.decode(String.self, forKey: .cycleCurrency)
        positionClosed = try container.decode(Bool.self, forKey: .positionClosed)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
}

struct CreatePlanRequest: Codable {
    let userId: UUID
    let assetType: String
    let assetName: String
    let cycle: Int
    let cycleUnit: String
    let cycleAmount: Int
    let quantityUnit: String
    let cycleCurrency: String

    enum CodingKeys: String, CodingKey {
        case userId = "userId"
        case assetType = "assetType"
        case assetName = "assetName"
        case cycle
        case cycleUnit = "cycleUnit"
        case cycleAmount = "cycleAmount"
        case quantityUnit = "quantityUnit"
        case cycleCurrency = "cycleCurrency"
    }
}

struct UpdatePlanRequest: Codable {
    let assetType: String?
    let assetName: String?
    let cycle: Int?
    let cycleUnit: String?
    let cycleAmount: Int?
    let quantityUnit: String?
    let cycleCurrency: String?

    enum CodingKeys: String, CodingKey {
        case assetType = "assetType"
        case assetName = "assetName"
        case cycle
        case cycleUnit = "cycleUnit"
        case cycleAmount = "cycleAmount"
        case quantityUnit = "quantityUnit"
        case cycleCurrency = "cycleCurrency"
    }
}
