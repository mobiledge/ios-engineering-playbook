# Keychain & Secure Enclave

*Secrets belong to hardware, not property lists.*

## Where we are

`UserDefaults` is the fastest place to drop a session token during a prototype. It is also the easiest mistake to ship into production and forget for years.

This chapter isolates that single problem inside **KeychainLab**, a focused SwiftUI app with no networking layer, no catalog, and no unrelated state. Every file exists to teach how secrets should live on iOS.

Two runnable XcodeGen projects sit side by side:

<pre>
02-keychain-and-secure-enclave/
├── README.md   this chapter
├── <a href="starter/">starter/</a>    quick-and-dirty storage (2 tests reproducing the leaks)
└── <a href="final/">final/</a>      Keychain, isolation, biometrics &amp; Secure Enclave (11 tests)
</pre>

Every security seam in `final/` (`TokenStore`, `KeychainTokenStore`, `BiometricGating`, `SecureEnclaveKeyManager`) has zero dependency on KeychainLab's UI. When you finish the lab, you can lift them straight into a real app.

## The pain

When a team stores authentication state the fast way, three failures show up immediately. None of them crash the app.

### 1. Plaintext secrets in backups

In `starter/`, saving a session encodes the access token, refresh token, and recovery secret as JSON and drops them into `UserDefaults.standard`:

```swift
// starter/Sources/Services/TokenStore.swift
func save(_ session: Session) throws {
    let data = try JSONEncoder().encode(session)
    // THREAT T1: Plaintext secret written to a property list backed up off-device.
    defaults.set(data, forKey: Self.sessionKey)
}
```

`UserDefaults` is a plain property list at `Library/Preferences/<bundle-id>.plist`. Plug the phone into a Mac, take an unencrypted backup, or inspect the app container, and the refresh token sits in readable text.

Reproduce it in ten seconds. Run `starter/` on a Simulator, sign in as **Alice**, and dump the plist:

```bash
CONTAINER=$(xcrun simctl get_app_container booted com.iosplaybook.keychainlab data)
plutil -p "$CONTAINER/Library/Preferences/com.iosplaybook.keychainlab.plist"
```

Every byte of Alice's `refreshToken` (`rt_live_alice_9f8a7b6c5d4e3f2a`) and `recoverySecret` (`ALICE-VAULT-4921-ALPHA`) prints straight to your terminal.

### 2. Shared-device data bleed

Alice signs in on a shared iPad, saves `"Alice's Passport Scan"`, and signs out. Bob signs in next.

He immediately sees Alice's item.

`SharedVaultCache` ignores `accountID`, writes every user's items to one global key (`com.iosplaybook.keychainlab.cached_items`), and does nothing inside `clear(forAccountID:)`. Logout cleared the screen, never the storage.

### 3. Zero-friction secret reveals

Tap **Reveal** next to the recovery secret and a boolean flips immediately. Anyone holding an unlocked phone reads the recovery code with one tap and zero re-authentication.

Before we fix a single line, `StarterBaselineTests` in `starter/` locks in the first two leaks as passing reproduction tests.

## The fix

Closing threat **T1** (unlocked device access, unencrypted backups, and shared-device leakage) takes five focused boundaries.

### 1. Move credentials to Keychain behind `TokenStore`

Feature code should never touch Apple's C-style Security framework directly. Callers depend on `TokenStore` (`Sources/Services/TokenStore.swift`). `KeychainTokenStore` (`Sources/Services/KeychainTokenStore.swift`) wraps `SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate`, and `SecItemDelete` using `kSecClassGenericPassword`.

Two attributes carry the security guarantee:

- **Per-account keying:** every query specifies both `kSecAttrService` (`"com.iosplaybook.keychainlab.tokens"`) and `kSecAttrAccount` (`session.accountID`). Alice and Bob live in separate Keychain rows and cannot overwrite each other.
- **Device-bound accessibility:** `kSecAttrAccessible` is pinned to `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

Picking an accessibility class is a real trade-off. Choose the strictest one your product actually allows:

| Accessibility class | Readable while locked? | Included in backups / sync? | When to use |
|---|---|---|---|
| `WhenUnlockedThisDeviceOnly` | No | **No** | **Default for interactive foreground apps.** Blocks backup extraction and locked-device reads. |
| `AfterFirstUnlockThisDeviceOnly` | Yes (after first unlock since boot) | **No** | Only when background fetch or silent push genuinely needs tokens while locked. |
| `WhenPasscodeSetThisDeviceOnly` | No (deleted if passcode removed) | **No** | High-value secrets that must vanish if the user removes their device passcode. |
| `WhenUnlocked` / `AfterFirstUnlock` *(without `ThisDeviceOnly`)* | Depends | **Yes** (migrates in encrypted backups / iCloud Keychain) | Avoid for device-bound refresh tokens unless cross-device session transfer is explicitly intended. |

Updating an existing item also matters. A common shortcut is `SecItemDelete` followed by `SecItemAdd`. If the process dies between those two calls, the credential is gone.

`KeychainTokenStore.save(_:)` attempts `SecItemAdd` first and falls back to `SecItemUpdate` on `errSecDuplicateItem`:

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

Switching to `KeychainTokenStore` protects new sign-ins. Users upgrading from `starter/` still have plaintext secrets sitting in `UserDefaults`.

`TokenMigrator` (`Sources/Services/TokenMigrator.swift`) runs once on launch:

- Removes the un-namespaced legacy cache (`com.iosplaybook.keychainlab.cached_items`) unconditionally so stale data from another account never survives an upgrade.
- Reads any legacy session from `UserDefaults`, writes it to `KeychainTokenStore`, and deletes the `UserDefaults` key inside a `defer` block. Even a corrupted plaintext blob is wiped from disk.

Only non-secret routing metadata (`activeAccountID`) remains in `UserDefaults` so `VaultViewModel` knows which account to load from Keychain on relaunch.

### 3. Namespace and wipe per-account caches

`NamespacedVaultCache` (`Sources/Services/VaultCache.swift`) eliminates the shared-iPad leak with two rules:

1. Namespace every key by `accountID` (`com.iosplaybook.keychainlab.cached_items.<accountID>`).
2. Wipe the departing account's cache in `clear(forAccountID:)` during `signOut()`, and force `signIn(as:)` to sign out any active account first.

### 4. Gate sensitive reveals with `LAContext` and `.biometryCurrentSet`

`LocalAuthenticationBiometricGate` (`Sources/Services/BiometricGate.swift`) sits behind `BiometricGating` so `VaultViewModel` stays unit-testable. When a user taps **Reveal**, the gate:

1. Checks `canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics)` and prompts Face ID or Touch ID.
2. Falls back to `.deviceOwnerAuthentication` (device passcode) if biometry is unavailable or unenrolled, and returns `.denied(reason:)` if the user cancels or has no passcode set.
3. Declares `INFOPLIST_KEY_NSFaceIDUsageDescription` in `Config/Base.xcconfig`. Without it, iOS aborts the app the moment it requests Face ID.

When a secret must be guarded by the Keychain itself rather than an in-app check, `LocalAuthenticationBiometricGate.makeBiometricAccessControl()` builds a `SecAccessControl` pinned to `.biometryCurrentSet`:

```swift
// final/Sources/Services/BiometricGate.swift
SecAccessControlCreateWithFlags(
    kCFAllocatorDefault,
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    .biometryCurrentSet,
    &error
)
```

Prefer `.biometryCurrentSet` over `.biometryAny`. If someone learns a device passcode and enrolls a second Face ID appearance, `.biometryCurrentSet` invalidates access automatically instead of trusting the new face.

### 5. Know what the Secure Enclave actually holds

Teams often say "put the token in the Secure Enclave." You can't.

- **Keychain** stores encrypted blobs (tokens, passwords, recovery secrets) managed by `securityd`.
- **The Secure Enclave** is an isolated hardware coprocessor that generates and stores **P-256 elliptic-curve cryptographic keys** (`kSecAttrKeyTypeECSECPrimeRandom`, 256-bit, `kSecAttrTokenIDSecureEnclave`). The private key never leaves the silicon. Your app asks the Enclave to sign or decrypt and receives only the signature or public key.

`SecureEnclaveKeyManager` (`Sources/Services/SecureEnclaveKeyManager.swift`) implements the real `SecKeyCreateRandomKey`, `SecKeyCreateSignature`, and `SecKeyVerifySignature` flow with `.privateKeyUsage` access control. Because the iOS Simulator has no Secure Enclave hardware, `#if targetEnvironment(simulator)` returns `SecureEnclaveError.unavailableOnSimulator` honestly instead of faking a hardware signature.

> **Tool sidebar:** Wrapper libraries like KeychainAccess or Valet cut down `SecItem*` dictionary boilerplate. Keep them behind your own `TokenStore` protocol so you can swap or drop them without touching feature code, and verify they expose `*ThisDeviceOnly` accessibility instead of defaulting to backup-eligible classes.

## Prove it

Unverified security controls are wishes. Every defense in `final/` is backed by an automated test or a repeatable reproduction.

### Starter leaks reproduced

Running `make test` in `starter/` passes 2 tests in `0.007 s` (`arm64-apple-ios17.0-simulator`), confirming both the plaintext `UserDefaults` leak and the Alice-to-Bob cross-account leak exist before any fix.

### Real-Keychain contract tests

In [`TokenStoreContractTests.swift`](final/Tests/KeychainLabTests/TokenStoreContractTests.swift), Swift Testing's parameterized `@Test(..., arguments: TokenStoreBackend.allCases)` runs the same four contract tests — round-trip save/load, duplicate overwrite (`errSecDuplicateItem`), idempotent delete, and Alice/Bob isolation — against **both** `InMemoryTokenStore` and the **real** `KeychainTokenStore` inside the Simulator test host. Each test uses a unique UUID `service` name and deletes it in `defer` so tests never pollute each other.

### Account isolation & legacy migration

[`AccountIsolationTests.swift`](final/Tests/KeychainLabTests/AccountIsolationTests.swift) verifies three invariants:

- Signing in as Alice, saving an item, signing out, and signing in as Bob leaves `viewModel.items` empty.
- Signing in writes zero tokens or recovery secrets into `UserDefaults`.
- Seeding a legacy `UserDefaults` session and initializing `VaultViewModel` migrates the session into real Keychain and deletes both legacy `UserDefaults` keys.

### Biometric gate & Secure Enclave boundary

[`BiometricGateTests.swift`](final/Tests/KeychainLabTests/BiometricGateTests.swift) verifies denial keeps the secret hidden, approval reveals it, sign-out hides it again, `makeBiometricAccessControl()` builds a valid `SecAccessControl`, and `SecureEnclaveKeyManager` returns `.unavailableOnSimulator` on Simulator.

Running `make test` in `final/` on `arm64-apple-ios17.0-simulator`:

```text
✔ Suite "Multi-Account Isolation & Legacy Migration" passed after 0.012 seconds.
✔ Suite "Biometric Gate & Secure Enclave" passed after 0.005 seconds.
✔ Suite "TokenStore Contract (Fake + Real Keychain)" passed after 0.012 seconds.
✔ Test run with 11 tests in 3 suites passed after 0.032 seconds.
```

### What the Simulator cannot prove

- **Face ID prompts:** Enable **Features → Face ID → Enrolled** in Simulator, tap **Reveal**, and trigger **Matching Face** vs. **Non-matching Face** to observe both branches.
- **Secure Enclave signing:** Connect a physical iPhone (iOS 17+), select your signing team in Xcode, run `final/`, and tap **Sign Challenge with Secure Enclave**. You will get a verified DER-encoded ECDSA signature produced by a hardware-bound P-256 key.

## Codify it

A security fix only holds if the next engineer (or agent) cannot quietly reintroduce the shortcut. Two files in [`final/`](final/) lock the standard in:

- **Project law** in [`final/AGENTS.md`](final/AGENTS.md): *Secrets belong to hardware, not property lists* — no credentials in `UserDefaults`, mandatory `*ThisDeviceOnly` Keychain accessibility keyed by `(service, accountID)`, per-account cache isolation, and biometric gating on sensitive reveals.
- **Portable skill** in [`final/.agents/skills/store-secret/SKILL.md`](final/.agents/skills/store-secret/SKILL.md): project-agnostic rules and acceptance checks for storing any iOS credential in Keychain safely.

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

The moment an app holds a single user credential, moving off `UserDefaults` is non-negotiable. Still, expect three real costs:

- **Verbose C-bridged APIs.** `KeychainTokenStore` is ~90 lines of `CFDictionary` casting where `UserDefaultsTokenStore` was 20. Containing that ugliness behind `TokenStore` is what keeps the rest of the codebase clean.
- **Keychain survives app reinstall.** Unlike `UserDefaults`, Keychain items are not wiped when a user deletes your app. On reinstall, stale credentials can quietly log someone back in unless you detect a fresh install (for example, checking a first-launch flag in `UserDefaults` and calling `tokenStore.deleteAll()`).
- **Hardware verification friction.** Simulator exercises `SecItem*` queries and `LAContext` prompts, but real Secure Enclave key generation (`kSecAttrTokenIDSecureEnclave`) only proves itself on a physical device.

## The trap this leaves open

Keychain protects your refresh token at rest. It says nothing about what happens in flight.

When that token expires and six screens fire requests at the same millisecond, six `401` responses trigger six concurrent refreshes. On a backend that rotates single-use refresh tokens, five fail, reuse detection trips, and your user gets kicked back to login.

That is Chapter 3 (*Authentication & Token Lifecycles*).

## Hands-on

Compare the vulnerable and hardened implementations directly:

```bash
cd part-4-security-and-privacy/02-keychain-and-secure-enclave
diff -r starter/Sources final/Sources
```

Run both test suites:

```bash
cd part-4-security-and-privacy/02-keychain-and-secure-enclave/starter && make test
cd ../final && make test
```

### Exercises

1. **Clear orphaned Keychain items on reinstall.** Add a first-launch check (`hasLaunchedBefore` in `UserDefaults`) to `KeychainLabApp` so a freshly reinstalled app calls `tokenStore.deleteAll()` before restoring any session, and prove it with a Swift Testing check.
2. **Enforce biometrics inside Keychain itself.** Right now `BiometricGate` prompts `LAContext` before showing `session.recoverySecret`. Store `recoverySecret` in a separate Keychain item guarded by `LocalAuthenticationBiometricGate.makeBiometricAccessControl()` so iOS refuses to return the bytes without a biometric match.
3. **Make accessibility a deliberate per-item decision.** Suppose KeychainLab adds a background sync task that must read the access token while locked. Parameterize `KeychainTokenStore` to accept an explicit accessibility policy (`WhenUnlockedThisDeviceOnly` vs. `AfterFirstUnlockThisDeviceOnly`) and document why the weaker class is justified only for that item.
