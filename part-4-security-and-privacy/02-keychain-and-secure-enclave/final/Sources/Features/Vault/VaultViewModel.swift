import Foundation
import Observation

@MainActor
@Observable
final class VaultViewModel {
    static let activeAccountIDKey = "com.iosplaybook.keychainlab.active_account_id"

    private(set) var activeSession: Session?
    private(set) var items: [VaultItem] = []
    private(set) var isRecoverySecretRevealed = false
    private(set) var statusMessage: String?
    private(set) var enclaveStatusMessage: String?
    var newItemTitle = ""

    private let tokenStore: TokenStore
    private let vaultCache: VaultCache
    private let biometricGate: BiometricGating
    private let enclaveKeyManager: SecureEnclaveKeyManager
    private let defaults: UserDefaults

    init(
        tokenStore: TokenStore,
        vaultCache: VaultCache,
        biometricGate: BiometricGating,
        enclaveKeyManager: SecureEnclaveKeyManager = SecureEnclaveKeyManager(),
        defaults: UserDefaults = .standard
    ) {
        self.tokenStore = tokenStore
        self.vaultCache = vaultCache
        self.biometricGate = biometricGate
        self.enclaveKeyManager = enclaveKeyManager
        self.defaults = defaults

        migrateAndRestoreSession()
    }

    var hasPlaintextTokenInDefaults: Bool {
        defaults.data(forKey: TokenMigrator.legacySessionKey) != nil
    }

    var plaintextDefaultsExposure: String {
        guard let data = defaults.data(forKey: TokenMigrator.legacySessionKey),
              let raw = String(data: data, encoding: .utf8) else {
            return "Clean — no session tokens or secrets in UserDefaults."
        }
        return raw
    }

    func signIn(as profile: AccountProfile) {
        if activeSession != nil {
            signOut()
        }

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
            defaults.set(profile.id, forKey: Self.activeAccountIDKey)
            activeSession = session
            isRecoverySecretRevealed = false
            items = vaultCache.loadItems(forAccountID: profile.id)
            statusMessage = "Signed in as \(profile.displayName) (stored in Keychain: WhenUnlockedThisDeviceOnly)."
        } catch {
            statusMessage = "Sign-in failed: \(error.localizedDescription)"
        }
    }

    func signOut() {
        guard let session = activeSession else { return }
        try? tokenStore.delete(forAccountID: session.accountID)
        vaultCache.clear(forAccountID: session.accountID)
        defaults.removeObject(forKey: Self.activeAccountIDKey)
        activeSession = nil
        items = []
        isRecoverySecretRevealed = false
        statusMessage = "Signed out of \(session.email) and wiped session + account cache."
    }

    func addItem() {
        guard let session = activeSession else { return }
        let trimmed = newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        items.insert(VaultItem(title: trimmed), at: 0)
        vaultCache.saveItems(items, forAccountID: session.accountID)
        newItemTitle = ""
    }

    func toggleRecoverySecret() async {
        if isRecoverySecretRevealed {
            isRecoverySecretRevealed = false
            return
        }

        let result = await biometricGate.authenticate(
            reason: "Authenticate to reveal your account recovery secret."
        )

        switch result {
        case .authenticated(let usedBiometry):
            isRecoverySecretRevealed = true
            statusMessage = usedBiometry
                ? "Recovery secret unlocked via Face ID / Touch ID."
                : "Recovery secret unlocked via device passcode fallback."
        case .denied(let reason):
            isRecoverySecretRevealed = false
            statusMessage = "Reveal denied: \(reason)"
        }
    }

    func runSecureEnclaveCheck() {
        let challenge = Data("keychainlab-attestation-challenge".utf8)
        do {
            let result = try enclaveKeyManager.signAndVerify(payload: challenge)
            enclaveStatusMessage = "Signed \(challenge.count)-byte challenge inside Secure Enclave (\(result.signature.count)-byte DER signature, verified: \(result.verified))."
        } catch {
            enclaveStatusMessage = error.localizedDescription
        }
    }

    private func migrateAndRestoreSession() {
        let migrator = TokenMigrator(tokenStore: tokenStore, defaults: defaults)
        if let migratedAccountID = try? migrator.migrateIfNeeded() {
            defaults.set(migratedAccountID, forKey: Self.activeAccountIDKey)
            statusMessage = "Migrated legacy session from UserDefaults into Keychain and wiped plist."
        }

        guard let accountID = defaults.string(forKey: Self.activeAccountIDKey),
              let restored = try? tokenStore.load(forAccountID: accountID) else {
            return
        }

        activeSession = restored
        items = vaultCache.loadItems(forAccountID: restored.accountID)
    }
}
