import Foundation
import Testing
@testable import KeychainLab

@Suite("Starter Vulnerability Reproductions")
struct StarterBaselineTests {
    @Test("Starter leaks refresh token into UserDefaults in plaintext")
    @MainActor
    func starterWritesRefreshTokenToUserDefaults() {
        let suiteName = "StarterTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let viewModel = VaultViewModel(
            tokenStore: UserDefaultsTokenStore(defaults: defaults),
            vaultCache: SharedVaultCache(defaults: defaults),
            defaults: defaults
        )

        viewModel.signIn(as: .alice)

        let rawData = defaults.data(forKey: UserDefaultsTokenStore.sessionKey)
        let rawText = rawData.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        #expect(rawText.contains(AccountProfile.alice.demoRefreshToken))
    }

    @Test("Starter leaks Alice's cached items to Bob on account switch")
    @MainActor
    func starterLeaksItemsAcrossAccounts() {
        let suiteName = "StarterTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let viewModel = VaultViewModel(
            tokenStore: UserDefaultsTokenStore(defaults: defaults),
            vaultCache: SharedVaultCache(defaults: defaults),
            defaults: defaults
        )

        viewModel.signIn(as: .alice)
        viewModel.newItemTitle = "Alice's Passport Scan"
        viewModel.addItem()
        viewModel.signOut()

        viewModel.signIn(as: .bob)

        // Demonstrates the shared-iPad bug in starter/: Bob sees Alice's item.
        #expect(viewModel.items.map(\.title) == ["Alice's Passport Scan"])
    }
}
