import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: UUID
    let email: String
    let isAdmin: Bool?
    let currency: String
    let language: String
    let emailVerified: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case isAdmin = "is_admin"
        case currency
        case language
        case emailVerified
    }

    init(
        id: UUID,
        email: String,
        isAdmin: Bool?,
        currency: String,
        language: String = "en",
        emailVerified: Bool = false
    ) {
        self.id = id
        self.email = email
        self.isAdmin = isAdmin
        self.currency = currency
        self.language = language
        self.emailVerified = emailVerified
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        isAdmin = try container.decodeIfPresent(Bool.self, forKey: .isAdmin)
        currency = try container.decodeIfPresent(String.self, forKey: .currency) ?? "USD"
        language = try container.decodeIfPresent(String.self, forKey: .language) ?? "en"
        emailVerified = try container.decodeIfPresent(Bool.self, forKey: .emailVerified) ?? false
    }
}
