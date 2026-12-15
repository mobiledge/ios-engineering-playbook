import Foundation
import Testing
@testable import KeychainLab

@Suite("Multi-Account Isolation & Legacy Migration")
struct AccountIsolationTests {
    @Test("Signing out of Alice and into Bob never leaks Alice's cached items")
    @MainActor
    func aliceItemsNeverLeakToBob() {
        let suiteName = "IsolationTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let tokenStore = InMemoryTokenStore()
        let cache = NamespacedVaultCache(defaults: defaults)
        let viewModel = VaultViewModel(
            tokenStore: tokenStore,
            vaultCache: cache,
            biometricGate: FakeBiometricGate(),
            defaults: defaults
        )

        viewModel.signIn(as: .alice)
        viewModel.newItemTitle = "Alice's Passport Scan"
        viewModel.addItem()
        #expect(viewModel.items.map(\.title) == ["Alice's Passport Scan"])

        viewModel.signOut()
        viewModel.signIn(as: .bob)

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.activeSession?.accountID == AccountProfile.bob.id)
    }

    @Test("Sign-in never writes tokens or secrets into UserDefaults")
    @MainActor
    func signInKeepsSecretsOutOfUserDefaults() {
        let suiteName = "NoPlistSecretsTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let viewModel = VaultViewModel(
            tokenStore: InMemoryTokenStore(),
            vaultCache: NamespacedVaultCache(defaults: defaults),
            biometricGate: FakeBiometricGate(),
            defaults: defaults
        )

        viewModel.signIn(as: .alice)

        #expect(viewModel.hasPlaintextTokenInDefaults == false)
        let domain = defaults.persistentDomain(forName: suiteName) ?? [:]
        let serialized = "\(domain)"
        #expect(!serialized.contains(AccountProfile.alice.demoRefreshToken))
        #expect(!serialized.contains(AccountProfile.alice.demoRecoverySecret))
    }

    @Test("One-time migration moves legacy UserDefaults session to Keychain and deletes legacy keys")
    @MainActor
    func migratesLegacyDefaultsSessionAndWipesPlist() throws {
        let suiteName = "MigrationTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let legacySession = Session(
            accountID: AccountProfile.alice.id,
            email: AccountProfile.alice.email,
            accessToken: "at_legacy",
            refreshToken: AccountProfile.alice.demoRefreshToken,
            recoverySecret: AccountProfile.alice.demoRecoverySecret,
            issuedAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
        defaults.set(try JSONEncoder().encode(legacySession), forKey: TokenMigrator.legacySessionKey)
        defaults.set(try JSONEncoder().encode([VaultItem(title: "Stale Leak")]), forKey: TokenMigrator.legacyItemsKey)

        let keychainStore = KeychainTokenStore(service: "com.iosplaybook.keychainlab.migration.\(UUID().uuidString)")
        defer { try? keychainStore.deleteAll() }

        let viewModel = VaultViewModel(
            tokenStore: keychainStore,
            vaultCache: NamespacedVaultCache(defaults: defaults),
            biometricGate: FakeBiometricGate(),
            defaults: defaults
        )

        // Session is restored from Keychain and legacy plaintext keys are gone.
        #expect(viewModel.activeSession == legacySession)
        #expect(try keychainStore.load(forAccountID: legacySession.accountID) == legacySession)
        #expect(defaults.data(forKey: TokenMigrator.legacySessionKey) == nil)
        #expect(defaults.data(forKey: TokenMigrator.legacyItemsKey) == nil)
        #expect(viewModel.items.isEmpty)
    }
}
