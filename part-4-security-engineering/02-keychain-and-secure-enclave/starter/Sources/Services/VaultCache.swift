import Foundation

protocol VaultCache: Sendable {
    func loadItems(forAccountID accountID: String) -> [VaultItem]
    func saveItems(_ items: [VaultItem], forAccountID accountID: String)
    func clear(forAccountID accountID: String)
}

/// Quick-and-dirty starter implementation.
/// THREAT T1: Ignores `accountID` and writes every user's items to the same
/// global `UserDefaults` key. On a shared device, signing out of Alice and into
/// Bob exposes Alice's cached items to Bob.
final class SharedVaultCache: VaultCache, @unchecked Sendable {
    static let itemsKey = "com.iosplaybook.keychainlab.cached_items"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadItems(forAccountID accountID: String) -> [VaultItem] {
        // THREAT T1: No account namespacing — returns whoever wrote here last.
        guard let data = defaults.data(forKey: Self.itemsKey) else { return [] }
        return (try? JSONDecoder().decode([VaultItem].self, from: data)) ?? []
    }

    func saveItems(_ items: [VaultItem], forAccountID accountID: String) {
        guard let data = try? JSONEncoder().encode(items) else { return }
        defaults.set(data, forKey: Self.itemsKey)
    }

    func clear(forAccountID accountID: String) {
        // THREAT T1: Forgot to clear cache on sign-out in the quick-and-dirty prototype.
    }
}
