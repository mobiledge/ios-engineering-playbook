import Foundation

struct AccountProfile: Identifiable, Hashable, Sendable {
    let id: String
    let displayName: String
    let email: String
    let demoRefreshToken: String
    let demoRecoverySecret: String

    static let alice = AccountProfile(
        id: "user-alice-001",
        displayName: "Alice",
        email: "alice@example.com",
        demoRefreshToken: "rt_live_alice_9f8a7b6c5d4e3f2a",
        demoRecoverySecret: "ALICE-VAULT-4921-ALPHA"
    )

    static let bob = AccountProfile(
        id: "user-bob-002",
        displayName: "Bob",
        email: "bob@example.com",
        demoRefreshToken: "rt_live_bob_1a2b3c4d5e6f7a8b",
        demoRecoverySecret: "BOB-VAULT-8834-BRAVO"
    )

    static let demoAccounts: [AccountProfile] = [.alice, .bob]
}

struct Session: Codable, Equatable, Sendable {
    let accountID: String
    let email: String
    let accessToken: String
    let refreshToken: String
    let recoverySecret: String
    let issuedAt: Date
}

struct VaultItem: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let title: String
    let createdAt: Date

    init(id: UUID = UUID(), title: String, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
    }
}
