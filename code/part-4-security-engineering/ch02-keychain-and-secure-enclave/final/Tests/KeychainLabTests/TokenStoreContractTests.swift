import Foundation
import Testing
@testable import KeychainLab

enum TokenStoreBackend: String, CaseIterable, CustomTestStringConvertible {
    case inMemoryFake
    case realKeychain

    var testDescription: String { rawValue }
}

@Suite("TokenStore Contract (Fake + Real Keychain)")
struct TokenStoreContractTests {
    private func makeStore(for backend: TokenStoreBackend) -> TokenStore {
        switch backend {
        case .inMemoryFake:
            return InMemoryTokenStore()
        case .realKeychain:
            return KeychainTokenStore(service: "com.iosplaybook.keychainlab.tests.\(UUID().uuidString)")
        }
    }

    private func sampleSession(
        accountID: String = AccountProfile.alice.id,
        refreshToken: String = AccountProfile.alice.demoRefreshToken
    ) -> Session {
        Session(
            accountID: accountID,
            email: "\(accountID)@example.com",
            accessToken: "at_test_123",
            refreshToken: refreshToken,
            recoverySecret: "SECRET-\(accountID)",
            issuedAt: Date(timeIntervalSince1970: 1_700_000_000)
        )
    }

    @Test("Save and load round-trips session cleanly", arguments: TokenStoreBackend.allCases)
    func saveAndLoadRoundTrip(backend: TokenStoreBackend) throws {
        let store = makeStore(for: backend)
        defer { try? store.deleteAll() }

        let session = sampleSession()
        try store.save(session)

        let loaded = try store.load(forAccountID: session.accountID)
        #expect(loaded == session)
    }

    @Test("Saving twice for the same account updates instead of failing with duplicate item", arguments: TokenStoreBackend.allCases)
    func saveOverwritesExistingAccount(backend: TokenStoreBackend) throws {
        let store = makeStore(for: backend)
        defer { try? store.deleteAll() }

        let initial = sampleSession(refreshToken: "rt_v1")
        let rotated = sampleSession(refreshToken: "rt_v2")

        try store.save(initial)
        try store.save(rotated)

        let loaded = try store.load(forAccountID: initial.accountID)
        #expect(loaded?.refreshToken == "rt_v2")
    }

    @Test("Delete removes stored session and is idempotent on missing accounts", arguments: TokenStoreBackend.allCases)
    func deleteRemovesAndIsIdempotent(backend: TokenStoreBackend) throws {
        let store = makeStore(for: backend)
        defer { try? store.deleteAll() }

        let session = sampleSession()
        try store.save(session)
        try store.delete(forAccountID: session.accountID)
        try store.delete(forAccountID: session.accountID)

        #expect(try store.load(forAccountID: session.accountID) == nil)
    }

    @Test("Multiple accounts stay isolated by accountID", arguments: TokenStoreBackend.allCases)
    func multiAccountIsolation(backend: TokenStoreBackend) throws {
        let store = makeStore(for: backend)
        defer { try? store.deleteAll() }

        let alice = sampleSession(accountID: AccountProfile.alice.id, refreshToken: "rt_alice")
        let bob = sampleSession(accountID: AccountProfile.bob.id, refreshToken: "rt_bob")

        try store.save(alice)
        try store.save(bob)

        try store.delete(forAccountID: alice.accountID)

        #expect(try store.load(forAccountID: alice.accountID) == nil)
        #expect(try store.load(forAccountID: bob.accountID) == bob)
    }
}
