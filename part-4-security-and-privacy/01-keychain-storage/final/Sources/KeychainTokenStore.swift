import Foundation
import Security

struct KeychainTokenStore: TokenStore {
    /// Type, service and account together identify one Keychain item.
    private var item: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "com.iosplaybook.keychain-storage",
            kSecAttrAccount: "refreshToken"
        ]
    }

    func save(_ token: String) throws {
        let secret = Data(token.utf8)

        var status = SecItemUpdate(item as CFDictionary, [kSecValueData: secret] as CFDictionary)
        if status == errSecItemNotFound {
            var newItem = item
            newItem[kSecValueData] = secret
            status = SecItemAdd(newItem as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw KeychainError(status: status) }
    }

    func load() throws -> String? {
        var request = item
        request[kSecReturnData] = true

        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data else {
            throw KeychainError(status: status)
        }
        return String(decoding: data, as: UTF8.self)
    }

    func delete() throws {
        let status = SecItemDelete(item as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError(status: status)
        }
    }
}

struct KeychainError: LocalizedError {
    let status: OSStatus

    var errorDescription: String? {
        SecCopyErrorMessageString(status, nil) as String? ?? "Keychain error \(status)"
    }
}
