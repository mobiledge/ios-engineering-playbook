import Foundation

/// One-time migration from the starter app's insecure `UserDefaults` storage into
/// `TokenStore` (Keychain), deleting the legacy plaintext entries immediately afterward.
struct TokenMigrator: Sendable {
    static let legacySessionKey = "com.iosplaybook.keychainlab.session"
    static let legacyItemsKey = "com.iosplaybook.keychainlab.cached_items"

    private let tokenStore: TokenStore
    private let defaults: UserDefaults

    init(tokenStore: TokenStore, defaults: UserDefaults = .standard) {
        self.tokenStore = tokenStore
        self.defaults = defaults
    }

    /// Migrates any plaintext session found in `UserDefaults` into `tokenStore` and deletes
    /// both legacy `UserDefaults` keys. Returns the migrated account ID if a session was moved.
    @discardableResult
    func migrateIfNeeded() throws -> String? {
        // Always purge the un-namespaced legacy item cache so stale data from another account
        // can never leak after upgrading.
        defaults.removeObject(forKey: Self.legacyItemsKey)

        guard let data = defaults.data(forKey: Self.legacySessionKey) else {
            return nil
        }

        // Remove the plaintext entry even if decoding fails so corrupted secrets don't linger.
        defer { defaults.removeObject(forKey: Self.legacySessionKey) }

        let session = try JSONDecoder().decode(Session.self, from: data)
        try tokenStore.save(session)
        return session.accountID
    }
}
