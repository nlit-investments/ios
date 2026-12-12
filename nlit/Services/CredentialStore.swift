import Foundation
import Security

struct Credentials: Codable {
    let email: String
    let password: String
}

/// Stores the user's email/password in the Keychain so they can be reused for
/// Face ID / Touch ID sign-in. Credentials are only accessible while the device
/// is unlocked and are never backed up.
final class CredentialStore {

    static let shared = CredentialStore()

    private let service = "com.nlit.credentials"
    private let account = "default"

    func save(_ credentials: Credentials) {
        guard let data = try? JSONEncoder().encode(credentials) else { return }

        SecItemDelete(query() as CFDictionary)

        var attributes = query()
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        SecItemAdd(attributes as CFDictionary, nil)
    }

    func load() -> Credentials? {
        var query = query()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let credentials = try? JSONDecoder().decode(Credentials.self, from: data) else {
            return nil
        }
        return credentials
    }

    func delete() {
        SecItemDelete(query() as CFDictionary)
    }

    private func query() -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
