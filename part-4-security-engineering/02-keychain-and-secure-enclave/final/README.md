# KeychainLab — Final (Hardened)

This is the **hardened end state** for Part IV, Chapter 2 (*Keychain & Secure Enclave*).
Run `diff -r ../starter .` from this folder to inspect the exact changes that close T1:

- **`KeychainTokenStore`** (`Sources/Services/KeychainTokenStore.swift`) — stores `Session` in Keychain (`kSecClassGenericPassword`, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`), keyed by `(service, accountID)`.
- **`TokenMigrator`** (`Sources/Services/TokenMigrator.swift`) — migrates any legacy `UserDefaults` session once on launch and wipes the plaintext keys immediately.
- **`NamespacedVaultCache`** (`Sources/Services/VaultCache.swift`) — isolates cached items per `accountID` and clears them on sign-out, eliminating the Alice → Bob shared-device leak.
- **`LocalAuthenticationBiometricGate`** (`Sources/Services/BiometricGate.swift`) — gates revealing the recovery secret via `LAContext` (with passcode fallback) and exposes a `.biometryCurrentSet` `SecAccessControl` factory.
- **`SecureEnclaveKeyManager`** (`Sources/Services/SecureEnclaveKeyManager.swift`) — generates/loads a hardware-bound P-256 signing key inside the Secure Enclave (`kSecAttrTokenIDSecureEnclave`) on physical devices, and reports unavailability honestly on Simulator.

## Build and test

```bash
make bootstrap   # generates KeychainLab.xcodeproj with XcodeGen
make test        # runs unit + real-Keychain contract tests on iOS Simulator
```

## Verify the plist leak is gone

1. Run the app on an iOS Simulator, sign in as **Alice**, and optionally enroll Face ID (**Features → Face ID → Enrolled**) to test tapping **Reveal**.
2. Dump the app's preferences plist:

```bash
CONTAINER=$(xcrun simctl get_app_container booted com.iosplaybook.keychainlab data)
plutil -p "$CONTAINER/Library/Preferences/com.iosplaybook.keychainlab.plist"
```

No refresh token or recovery secret appears anywhere in the plist.
