import Foundation

protocol VaultCache: Sendable {
    func loadItems(forAccountID accountID: String) -> [VaultItem]
    func saveItems(_ items: [VaultItem], forAccountID accountID: String)
    func clear(forAccountID accountID: String)
}

/// Namespaces non-secret UI cache entries by `accountID` and removes an account's cached
/// data cleanly on sign-out so a second user on a shared device never sees the previous
/// user's items.
final class NamespacedVaultCache: VaultCache, @unchecked Sendable {
    private let defaults: UserDefaults
    private let keyPrefix: String

    init(
        defaults: UserDefaults = .standard,
        keyPrefix: String = "com.iosplaybook.keychainlab.cached_items"
    ) {
        self.defaults = defaults
        self.keyPrefix = keyPrefix
    }

    func loadItems(forAccountID accountID: String) -> [VaultItem] {
        guard !accountID.isEmpty,
              let data = defaults.data(forKey: storageKey(for: accountID)) else {
            return []
        }
        return (try? JSONDecoder().decode([VaultItem].self, from: data)) ?? []
    }

    func saveItems(_ items: [VaultItem], forAccountID accountID: String) {
        guard !accountID.isEmpty,
              let data = try? JSONEncoder().encode(items) else {
            return
        }
        defaults.set(data, forKey: storageKey(for: accountID))
    }

    func clear(forAccountID accountID: String) {
        guard !accountID.isEmpty else { return }
        defaults.removeObject(forKey: storageKey(for: accountID))
    }

    private func storageKey(for accountID: String) -> String {
        "\(keyPrefix).\(accountID)"
    }
}
