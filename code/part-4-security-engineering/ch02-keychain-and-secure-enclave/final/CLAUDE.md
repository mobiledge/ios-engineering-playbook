# KeychainLab — project rules

KeychainLab is a standalone iOS lab app demonstrating Keychain secret storage, multi-account
isolation, biometric gating, and Secure Enclave hardware keys.

## Laws

1. **Secrets belong to hardware, not property lists.** Never write tokens, passwords, recovery
   secrets, or cryptographic keys into `UserDefaults`, plists, or plain files. Store credentials in
   Keychain behind a protocol (`TokenStore`) with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
   (or the narrowest `ThisDeviceOnly` class the feature genuinely needs), keyed by `(service,
   accountID)`. Namespace per-account caches by `accountID`, clear them on sign-out, and gate
   sensitive reveals with `LAContext` / `SecAccessControl` (`.biometryCurrentSet`).

## Skills

- `store-secret` — move a credential or sensitive value into Keychain with strict accessibility,
  multi-account isolation, biometric gating, and contract tests.
  Example: `Sources/Services/KeychainTokenStore.swift`, `Sources/Services/BiometricGate.swift`,
  and `Tests/KeychainLabTests/TokenStoreContractTests.swift`.
