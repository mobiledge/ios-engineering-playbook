# Keychain & Secure Enclave

*Secrets belong to hardware, not property lists.*

## Where we are

This chapter is a standalone iOS security lab — **KeychainLab** — built in isolation so every file in the project exists to teach one thing: storing secrets safely on iOS. There is no networking layer, no catalog, and no unrelated domain logic to wade through.

The chapter ships two runnable XcodeGen projects side by side:

- [`starter/`](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/starter/) — the quick-and-dirty prototype that puts session credentials in `UserDefaults`, caches vault items under one global key, and reveals sensitive recovery secrets on tap.
- [`final/`](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/) — the hardened version using the iOS Keychain, per-account isolation, one-time migration, biometric gating, and a Secure Enclave signing-key wrapper, backed by 11 automated Swift Testing checks.

```text
ch02-keychain-and-secure-enclave/
├── starter/   ← quick-and-dirty prototype (2 tests reproducing T1 leaks)
└── final/     ← hardened Keychain + Biometrics + Secure Enclave (11 tests)
```

Every service seam built here (`TokenStore`, `KeychainTokenStore`, `BiometricGating`, `SecureEnclaveKeyManager`) has zero dependencies on KeychainLab's UI so you can lift it cleanly into a larger app later.

## The pain

Two real-world bugs show up almost immediately whenever a team stores authentication state the fast way:

1. **The unencrypted backup leak.** During a quick prototype, a developer encodes the signed-in `Session` (access token, refresh token, and recovery secret) as JSON and drops it into `UserDefaults.standard`:

```swift
// starter/Sources/Services/TokenStore.swift
func save(_ session: Session) throws {
    let data = try JSONEncoder().encode(session)
    // THREAT T1: Plaintext secret written to a property list backed up off-device.
    defaults.set(data, forKey: Self.sessionKey)
}
```

`UserDefaults` is not a secure store. On disk it is a plain property list at `Library/Preferences/<bundle-id>.plist`. If a user plugs their iPhone into a Mac and creates an unencrypted backup — or anyone with access to the device container inspects the preferences directory — the refresh token sits in readable plaintext.

You can reproduce this in ten seconds with `starter/`: run the app on Simulator, sign in as **Alice**, and dump the container's plist:

```bash
CONTAINER=$(xcrun simctl get_app_container booted com.iosplaybook.keychainlab data)
plutil -p "$CONTAINER/Library/Preferences/com.iosplaybook.keychainlab.plist"
```

Every byte of Alice's `refreshToken` (`rt_live_alice_9f8a7b6c5d4e3f2a`) and `recoverySecret` (`ALICE-VAULT-4921-ALPHA`) prints straight to your terminal.

2. **The shared-iPad leak.** On a family iPad, Alice signs in, saves `"Alice's Passport Scan"`, and signs out. Bob signs in next — and immediately sees Alice's item. Why? `SharedVaultCache` ignored `accountID`, wrote every user's items to one shared key (`com.iosplaybook.keychainlab.cached_items`), and did nothing in `clear(forAccountID:)`.

3. **The shoulder-surfing / unlocked-device leak.** Tapping **Reveal** next to the recovery secret flips a boolean immediately. Anyone who picks up an unlocked phone can read the recovery code with zero re-authentication.

In `starter/`, `StarterBaselineTests` locks in the first two bugs as reproducible tests before we touch a single line of production code.

## The fix

Fixing threat **T1** (lost/stolen unlocked device, unencrypted backups, and shared-device leakage) takes five small, focused pieces.

### 1. Move credentials to Keychain behind `TokenStore`

Callers never talk to Apple's C-style Security framework directly. They depend on `TokenStore` (`Sources/Services/TokenStore.swift`), and `KeychainTokenStore` (`Sources/Services/KeychainTokenStore.swift`) wraps `SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate`, and `SecItemDelete` using `kSecClassGenericPassword`.

Two attributes do most of the security work:

- **Per-account keying:** every query specifies both `kSecAttrService` (`"com.iosplaybook.keychainlab.tokens"`) and `kSecAttrAccount` (`session.accountID`). Alice and Bob live in separate Keychain rows and cannot overwrite each other.
- **Strict accessibility class:** we pin `kSecAttrAccessible` to `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

Choosing the accessibility class is an engineering trade-off, not a guess:

| Accessibility class | Readable while locked? | Included in backups / sync? | When to use |
|---|---|---|---|
| `WhenUnlockedThisDeviceOnly` | No | **No** | **Default for interactive foreground apps.** Blocks backup extraction and locked-device reads. |
| `AfterFirstUnlockThisDeviceOnly` | Yes (after first unlock since boot) | **No** | Only when background fetch / silent push genuinely needs tokens while the screen is locked. |
| `WhenPasscodeSetThisDeviceOnly` | No (deleted if passcode removed) | **No** | High-value secrets that must vanish if the user removes their device passcode. |
| `WhenUnlocked` / `AfterFirstUnlock` *(without `ThisDeviceOnly`)* | Depends | **Yes** (migrates in encrypted backups / iCloud Keychain) | Avoid for device-bound refresh tokens unless cross-device session transfer is explicitly intended. |

Handling updates also deserves care. A common shortcut is `SecItemDelete` followed by `SecItemAdd`, which leaves a window where a crash loses the credential. Instead, `KeychainTokenStore.save(_:)` attempts `SecItemAdd` and falls back to `SecItemUpdate` on `errSecDuplicateItem`:

```swift
// final/Sources/Services/KeychainTokenStore.swift
let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
if addStatus == errSecSuccess {
    return
}

if addStatus == errSecDuplicateItem {
    let attributesToUpdate: [String: Any] = [
        kSecValueData as String: data,
        kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    ]
    let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributesToUpdate as CFDictionary)
    guard updateStatus == errSecSuccess else {
        throw TokenStoreError.unexpectedKeychainStatus(updateStatus)
    }
    return
}
```

### 2. Migrate existing users once, then wipe the plist

Switching to `KeychainTokenStore` protects new sign-ins, not users upgrading from `starter/`. `TokenMigrator` (`Sources/Services/TokenMigrator.swift`) runs once on launch:

- Always removes the un-namespaced legacy item cache (`com.iosplaybook.keychainlab.cached_items`) so stale data from another account cannot survive an upgrade.
- If a legacy session exists in `UserDefaults`, decodes it, saves it into `KeychainTokenStore`, and removes the `UserDefaults` key inside a `defer` block — so even a corrupted plaintext blob is never left sitting on disk.

Only non-secret routing metadata (`activeAccountID`) stays in `UserDefaults` so `VaultViewModel` knows which account to request from Keychain on relaunch.

### 3. Isolate per-account caches

`NamespacedVaultCache` (`Sources/Services/VaultCache.swift`) fixes the shared-iPad bug with two rules:

1. Namespace every key by `accountID` (`com.iosplaybook.keychainlab.cached_items.<accountID>`).
2. Wipe the departing account's cache in `clear(forAccountID:)` during `signOut()`, and ensure `signIn(as:)` signs out any previous active account first.

### 4. Gate sensitive reveals with `LAContext` and `.biometryCurrentSet`

`LocalAuthenticationBiometricGate` (`Sources/Services/BiometricGate.swift`) sits behind `BiometricGating` so `VaultViewModel` stays unit-testable. When the user taps **Reveal**, the gate:

1. Checks `canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics)` first and prompts Face ID / Touch ID.
2. Falls back cleanly to `.deviceOwnerAuthentication` (device passcode) if biometry is unavailable or unenrolled, and returns `.denied(reason:)` if the user cancels or has no passcode set.
3. Declares `INFOPLIST_KEY_NSFaceIDUsageDescription` in `Config/Base.xcconfig` — without this key, iOS aborts the app the moment it requests Face ID.

For secrets that must be enforced by the Keychain itself rather than an in-app UI check, `LocalAuthenticationBiometricGate.makeBiometricAccessControl()` builds a `SecAccessControl` pinned to `.biometryCurrentSet`:

```swift
// final/Sources/Services/BiometricGate.swift
SecAccessControlCreateWithFlags(
    kCFAllocatorDefault,
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    .biometryCurrentSet,
    &error
)
```

Prefer `.biometryCurrentSet` over `.biometryAny`. If an attacker learns your passcode and enrolls a second Face ID appearance, `.biometryCurrentSet` invalidates access automatically instead of trusting the newly enrolled face.

### 5. What the Secure Enclave actually does (and doesn't do)

Teams often say "put the token in the Secure Enclave." You can't — and knowing why prevents wasted days:

- **Keychain** stores encrypted blobs (tokens, passwords, recovery secrets) managed by the OS security daemon (`securityd`).
- **The Secure Enclave** is an isolated hardware coprocessor that generates and stores **P-256 elliptic-curve cryptographic keys** (`kSecAttrKeyTypeECSECPrimeRandom`, 256-bit, `kSecAttrTokenIDSecureEnclave`). The private key never leaves the coprocessor; your app asks the Enclave to *sign* or *decrypt* on its behalf and receives only the signature or public key.

`SecureEnclaveKeyManager` (`Sources/Services/SecureEnclaveKeyManager.swift`) implements the real `SecKeyCreateRandomKey` + `SecKeyCreateSignature` + `SecKeyVerifySignature` flow with `.privateKeyUsage` access control. Because iOS Simulator has no Secure Enclave hardware, `#if targetEnvironment(simulator)` returns `SecureEnclaveError.unavailableOnSimulator` honestly rather than faking a hardware signature.

> **Tool sidebar:** Wrapper libraries like KeychainAccess or Valet reduce `SecItem*` dictionary boilerplate. Keep them behind your own `TokenStore` protocol so you can swap or drop them without touching feature code — and verify they expose `*ThisDeviceOnly` accessibility rather than defaulting to backup-eligible classes.

## Prove it

Security claims without verification are wishes. Every fix in `final/` is backed by an automated test or a concrete reproduction:

1. **Starter vulnerabilities reproduced (`starter/`):**
   Running `make test` in `starter/` passes 2 tests in 0.007 s (`arm64-apple-ios17.0-simulator`), confirming both the plaintext `UserDefaults` leak and the Alice → Bob cross-account leak exist before our fix.

2. **Real-Keychain contract tests (`final/Tests/KeychainLabTests/TokenStoreContractTests.swift`):**
   Using Swift Testing's parameterized `@Test(..., arguments: TokenStoreBackend.allCases)`, the exact same four contract tests — round-trip save/load, overwrite on duplicate item (`errSecDuplicateItem`), idempotent delete, and Alice/Bob isolation — run against **both** `InMemoryTokenStore` and the **real** `KeychainTokenStore` inside the iOS Simulator test host. Each test uses a unique UUID `service` name and deletes it in `defer` so tests never pollute each other.

3. **Account isolation & migration tests (`final/Tests/KeychainLabTests/AccountIsolationTests.swift`):**
   - Signing in as Alice, saving an item, signing out, and signing in as Bob leaves `viewModel.items` empty.
   - Signing in writes zero tokens or recovery secrets into `UserDefaults`.
   - Seeding a legacy `UserDefaults` session and initializing `VaultViewModel` migrates the session into real Keychain and deletes both legacy `UserDefaults` keys.

4. **Biometric gate & Secure Enclave boundary tests (`final/Tests/KeychainLabTests/BiometricGateTests.swift`):**
   - Verifies denial keeps the secret hidden, approval reveals it, sign-out hides it again, `makeBiometricAccessControl()` builds a valid `SecAccessControl`, and `SecureEnclaveKeyManager` reports `.unavailableOnSimulator` honestly on Simulator.

Running `make test` in `final/` on `arm64-apple-ios17.0-simulator`:

```text
✔ Suite "Multi-Account Isolation & Legacy Migration" passed after 0.012 seconds.
✔ Suite "Biometric Gate & Secure Enclave" passed after 0.005 seconds.
✔ Suite "TokenStore Contract (Fake + Real Keychain)" passed after 0.012 seconds.
✔ Test run with 11 tests in 3 suites passed after 0.032 seconds.
```

5. **Real-device verification (what Simulator cannot prove):**
   - **Face ID on Simulator:** In Simulator, enable **Features → Face ID → Enrolled**, tap **Reveal**, then send **Matching Face** vs. **Non-matching Face** to observe both paths.
   - **Secure Enclave on device:** Connect a physical iPhone (iOS 17+), select your signing team in Xcode, run `final/`, and tap **Sign Challenge with Secure Enclave**. You will see a verified DER-encoded ECDSA signature generated by a hardware-bound P-256 key.

## Codify it

The chapter distills these rules into two artifacts inside [`final/`](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/):

- **Project law** in [`final/CLAUDE.md`](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/CLAUDE.md): *Secrets belong to hardware, not property lists* — no credentials in `UserDefaults`, mandatory `*ThisDeviceOnly` Keychain accessibility keyed by `(service, accountID)`, per-account cache isolation, and biometric gating on sensitive reveals.
- **Portable skill** in [`final/.claude/skills/store-secret/SKILL.md`](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/.claude/skills/store-secret/SKILL.md): project-agnostic rules and acceptance checks for moving any iOS credential into Keychain safely.

## The scoreboard

| ID | Threat | Asset | Mitigation | Status |
|---|---|---|---|---|
| T1 | Lost/stolen unlocked device, unencrypted backups, shared-device bleed | Tokens, recovery secret, cached items | `KeychainTokenStore` (`WhenUnlockedThisDeviceOnly`, keyed by `service + accountID`), `TokenMigrator`, `NamespacedVaultCache`, `LocalAuthenticationBiometricGate` (`.biometryCurrentSet`) | **Mitigated** (`TokenStoreContractTests`, `AccountIsolationTests`, `BiometricGateTests`, `plutil` check) |
| T2 | Rogue Wi-Fi / TLS interception | Tokens, requests | Ch 4 (`Network Trust & App Attest`) | Open |
| T3 | Binary inspection / tampered or scripted client | API secrets, limits | Ch 4 (`Network Trust & App Attest`) | Open |
| T4 | Compromised third-party SDK | Logs, analytics | Ch 5 (`Privacy by Design`) | Open |
| T5 | Token refresh race → forced logout / token reuse | Session | Ch 3 (`Authentication & Token Lifecycles`) | Open |
| T6 | PII in logs, crash reports, app-switcher snapshot | User data | Ch 5 (`Privacy by Design`) | Open |

## Is this worth it yet?

Yes — the moment an app holds *any* user credential, moving from `UserDefaults` to Keychain is table stakes. Still, be honest about the real costs:

- **Verbose C-bridged APIs.** `KeychainTokenStore` is ~90 lines of `CFDictionary` casting where `UserDefaultsTokenStore` was 20 lines. Isolating that ugliness in one file behind `TokenStore` is what makes it bearable.
- **The Keychain-survives-reinstall surprise.** Unlike `UserDefaults`, Keychain items are **not** deleted when a user uninstalls your app. If someone deletes your app and reinstalls it, old Keychain entries may still exist unless you detect a fresh install (for example, checking a first-launch flag in `UserDefaults` and calling `tokenStore.deleteAll()` on first launch).
- **Hardware testing friction.** Simulator tests your `SecItem*` Keychain queries and `LAContext` prompts, but Secure Enclave key generation (`kSecAttrTokenIDSecureEnclave`) can only be proven on a real device.

## The trap this leaves open

Keychain protects your refresh token **at rest**. It does nothing to protect what happens when that token expires and six screens try to refresh it at the exact same millisecond. If your server rotates refresh tokens on use, six concurrent `401` responses trigger six concurrent refresh requests — five fail, reuse detection trips, and your user gets silently logged out. That is Chapter 3 (*Authentication & Token Lifecycles*).

## Hands-on

Compare the vulnerable and hardened versions directly:

```bash
diff -r code/part-4-security-engineering/ch02-keychain-and-secure-enclave/starter/Sources \
        code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/Sources
```

Run both test suites:

```bash
cd code/part-4-security-engineering/ch02-keychain-and-secure-enclave/starter && make test
cd ../final && make test
```

### Exercises

1. **Handle Keychain survival across reinstall.** Add a first-launch check (`hasLaunchedBefore` in `UserDefaults`) to `KeychainLabApp` so a freshly reinstalled app calls `tokenStore.deleteAll()` before restoring any session, and write a Swift Testing check proving an orphaned Keychain item is cleared on fresh install.
2. **Enforce biometrics inside the Keychain itself.** Today `BiometricGate` prompts `LAContext` before revealing `session.recoverySecret`. Store `recoverySecret` in a *separate* Keychain item protected by `LocalAuthenticationBiometricGate.makeBiometricAccessControl()` so iOS itself refuses to return the bytes without a biometric match.
3. **Test the background-refresh trade-off.** Suppose KeychainLab adds a background sync task that must read the access token while the screen is locked. Change `KeychainTokenStore` to accept an accessibility policy parameter (`WhenUnlockedThisDeviceOnly` vs. `AfterFirstUnlockThisDeviceOnly`) and document in a comment why the weaker class is justified only for that specific item.
