import Foundation
import Observation

@MainActor
@Observable
final class VaultViewModel {
    private(set) var activeSession: Session?
    private(set) var items: [VaultItem] = []
    private(set) var isRecoverySecretRevealed = false
    private(set) var statusMessage: String?
    var newItemTitle = ""

    private let tokenStore: TokenStore
    private let vaultCache: VaultCache
    private let defaults: UserDefaults

    init(
        tokenStore: TokenStore,
        vaultCache: VaultCache,
        defaults: UserDefaults = .standard
    ) {
        self.tokenStore = tokenStore
        self.vaultCache = vaultCache
        self.defaults = defaults
        restoreSessionIfPresent()
    }

    var plaintextDefaultsExposure: String {
        guard let data = defaults.data(forKey: UserDefaultsTokenStore.sessionKey),
              let raw = String(data: data, encoding: .utf8) else {
            return "No session found in UserDefaults."
        }
        return raw
    }

    func signIn(as profile: AccountProfile) {
        let session = Session(
            accountID: profile.id,
            email: profile.email,
            accessToken: "at_\(UUID().uuidString.prefix(12))",
            refreshToken: profile.demoRefreshToken,
            recoverySecret: profile.demoRecoverySecret,
            issuedAt: Date()
        )

        do {
            try tokenStore.save(session)
            activeSession = session
            isRecoverySecretRevealed = false
            items = vaultCache.loadItems(forAccountID: profile.id)
            statusMessage = "Signed in as \(profile.displayName) (saved to UserDefaults)."
        } catch {
            statusMessage = "Sign-in failed: \(error.localizedDescription)"
        }
    }

    func signOut() {
        guard let session = activeSession else { return }
        try? tokenStore.delete(forAccountID: session.accountID)
        vaultCache.clear(forAccountID: session.accountID)
        activeSession = nil
        items = []
        isRecoverySecretRevealed = false
        statusMessage = "Signed out of \(session.email)."
    }

    func addItem() {
        guard let session = activeSession else { return }
        let trimmed = newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        items.insert(VaultItem(title: trimmed), at: 0)
        vaultCache.saveItems(items, forAccountID: session.accountID)
        newItemTitle = ""
    }

    func toggleRecoverySecret() {
        // THREAT T1: Reveals sensitive recovery secret with zero biometric or passcode gate.
        isRecoverySecretRevealed.toggle()
    }

    private func restoreSessionIfPresent() {
        if let restored = try? tokenStore.load(forAccountID: "") {
            activeSession = restored
            items = vaultCache.loadItems(forAccountID: restored.accountID)
        }
    }
}
