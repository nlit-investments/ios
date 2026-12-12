import Foundation
import Security

struct StoredAuthSession: Codable {
    let accessToken: String
    let refreshToken: String?
    let accessTokenExpirationDate: Date
}

protocol AuthSessionStoreProtocol: AnyObject {
    var accessToken: String? { get }
    var refreshToken: String? { get }
    var accessTokenExpirationDate: Date? { get }

    func setSession(accessToken: String, refreshToken: String?, expiresIn: Int64)
    func setAccessToken(_ token: String)
    func clearSession()
}

extension Notification.Name {
    static let authSessionChanged = Notification.Name("authSessionChanged")
}

final class AuthSessionStore: AuthSessionStoreProtocol {

    static let shared = AuthSessionStore()

    private let service = "com.nlit.authSession"
    private let account = "default"
    private let lock = NSLock()

    private var storedAccessToken: String?
    private var storedRefreshToken: String?
    private var storedAccessTokenExpirationDate: Date?

    var accessToken: String? {
        lock.lock()
        defer { lock.unlock() }
        return storedAccessToken
    }

    var refreshToken: String? {
        lock.lock()
        defer { lock.unlock() }
        return storedRefreshToken
    }

    var accessTokenExpirationDate: Date? {
        lock.lock()
        defer { lock.unlock() }
        return storedAccessTokenExpirationDate
    }

    private init() {
        let storedSession = loadSession()
        storedAccessToken = storedSession?.accessToken
        storedRefreshToken = storedSession?.refreshToken
        storedAccessTokenExpirationDate = storedSession?.accessTokenExpirationDate
    }

    func setSession(accessToken: String, refreshToken: String?, expiresIn: Int64) {
        guard !accessToken.isEmpty else {
            clearSession()
            return
        }

        let session = StoredAuthSession(
            accessToken: accessToken,
            refreshToken: refreshToken?.isEmpty == true ? nil : refreshToken,
            accessTokenExpirationDate: Date().addingTimeInterval(TimeInterval(expiresIn))
        )

        lock.lock()
        storedAccessToken = session.accessToken
        storedRefreshToken = session.refreshToken
        storedAccessTokenExpirationDate = session.accessTokenExpirationDate
        persist(session)
        lock.unlock()

        NotificationCenter.default.post(name: .authSessionChanged, object: nil)
    }

    func setAccessToken(_ token: String) {
        guard !token.isEmpty else {
            clearSession()
            return
        }

        lock.lock()
        let session = StoredAuthSession(
            accessToken: token,
            refreshToken: storedRefreshToken,
            accessTokenExpirationDate: storedAccessTokenExpirationDate ?? .distantFuture
        )
        storedAccessToken = token
        persist(session)
        lock.unlock()

        NotificationCenter.default.post(name: .authSessionChanged, object: nil)
    }

    func clearSession() {
        lock.lock()
        let hadSession = storedAccessToken != nil || storedRefreshToken != nil
        storedAccessToken = nil
        storedRefreshToken = nil
        storedAccessTokenExpirationDate = nil
        deleteSession()
        lock.unlock()

        if hadSession {
            NotificationCenter.default.post(name: .authSessionChanged, object: nil)
        }
    }

    private func loadSession() -> StoredAuthSession? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return try? JSONDecoder().decode(StoredAuthSession.self, from: data)
    }

    private func persist(_ session: StoredAuthSession) {
        guard let data = try? JSONEncoder().encode(session) else {
            return
        }

        deleteSession()

        var attributes = baseQuery()
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(attributes as CFDictionary, nil)
        if status != errSecSuccess && status != errSecDuplicateItem {
            return
        }
    }

    private func deleteSession() {
        SecItemDelete(baseQuery() as CFDictionary)
    }

    private func baseQuery() -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
