import Foundation
import Security

/// Stores session credentials in the iOS Keychain using `kSecClassGenericPassword`,
/// keyed by `(service, accountID)` for strict multi-account isolation.
///
/// Accessibility is pinned to `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`:
/// - Readable only while the device is unlocked (appropriate for foreground interactive apps).
/// - `ThisDeviceOnly` excludes the item from unencrypted iTunes/Finder backups and iCloud Keychain
///   sync so a backup file never exposes refresh tokens.
final class KeychainTokenStore: TokenStore, Sendable {
    let service: String

    init(service: String = "com.iosplaybook.keychainlab.tokens") {
        self.service = service
    }

    func save(_ session: Session) throws {
        let data: Data
        do {
            data = try JSONEncoder().encode(session)
        } catch {
            throw TokenStoreError.encodingFailed
        }

        let baseQuery = itemQuery(forAccountID: session.accountID)
        var addQuery = baseQuery
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        if addStatus == errSecSuccess {
            return
        }

        if addStatus == errSecDuplicateItem {
            let attributesToUpdate: [String: Any] = [
                kSecValueData as String: data,
                kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            ]
            let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributesToUpdate as CFDictionary)
            guard updateStatus == errSecSuccess else {
                throw TokenStoreError.unexpectedKeychainStatus(updateStatus)
            }
            return
        }

        throw TokenStoreError.unexpectedKeychainStatus(addStatus)
    }

    func load(forAccountID accountID: String) throws -> Session? {
        var query = itemQuery(forAccountID: accountID)
        query[kSecReturnData as String] = kCFBooleanTrue
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess, let data = result as? Data else {
            throw TokenStoreError.unexpectedKeychainStatus(status)
        }

        do {
            return try JSONDecoder().decode(Session.self, from: data)
        } catch {
            throw TokenStoreError.decodingFailed
        }
    }

    func delete(forAccountID accountID: String) throws {
        let query = itemQuery(forAccountID: accountID)
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw TokenStoreError.unexpectedKeychainStatus(status)
        }
    }

    func deleteAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw TokenStoreError.unexpectedKeychainStatus(status)
        }
    }

    private func itemQuery(forAccountID accountID: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: accountID
        ]
    }
}
