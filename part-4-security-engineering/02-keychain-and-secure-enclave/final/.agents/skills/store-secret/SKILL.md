---
name: store-secret
description: Store credentials, tokens, or sensitive user secrets on iOS using Keychain, multi-account isolation, biometric gating, and Secure Enclave keys.
---

# store-secret

## Best practices

**Storage & accessibility**
1. Never store tokens, passwords, recovery codes, or keys in `UserDefaults`, property lists, or unencrypted files — those are copied into device backups and readable from the app container.
2. Wrap the Security framework behind a protocol so callers stay testable with an in-memory fake while a contract test verifies the real Keychain implementation in the test host.
3. Default to `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. Use `AfterFirstUnlockThisDeviceOnly` only when background execution genuinely requires credential access before unlock, and document the reason. Avoid non-`ThisDeviceOnly` classes for session tokens so unencrypted backups cannot extract them.
4. Always key Keychain entries by both `kSecAttrService` and `kSecAttrAccount` (the user's account ID) so multi-account sessions cannot overwrite or bleed into each other.
5. Handle `errSecDuplicateItem` explicitly via `SecItemUpdate` instead of assuming delete-then-add is atomic.

**Migration & account isolation**
6. When replacing an insecure store, run a one-time migrator on launch that writes the credential into Keychain and deletes the legacy plaintext key immediately (even if decoding fails).
7. Namespace every per-user local cache by account ID and wipe the active account's cache on sign-out so a second user on a shared device never sees stale data.

**Biometrics & Secure Enclave**
8. Gate sensitive reveal or signing actions with `LAContext` (with a passcode fallback when biometry is unavailable) and use `SecAccessControlCreateWithFlags` with `.biometryCurrentSet` for biometric-bound Keychain items so newly enrolled biometrics invalidate access.
9. Declare `NSFaceIDUsageDescription` in `Info.plist` whenever calling `LAContext` with biometry.
10. Use the Secure Enclave (`kSecAttrTokenIDSecureEnclave`) for hardware-bound P-256 signing/key-agreement keys, not for storing arbitrary strings, and handle simulator unavailability honestly.

## Acceptance checks

- Zero calls storing credentials or tokens in `UserDefaults` or plaintext files.
- Keychain queries specify a `*ThisDeviceOnly` accessibility class and include both `kSecAttrService` and `kSecAttrAccount`.
- A shared contract test suite passes against both the in-memory fake and the real Keychain implementation (cleaning up its unique test service on teardown).
- An isolation test verifies signing out of Account A and signing into Account B exposes zero items from Account A.
- A migration test verifies legacy plaintext entries are deleted after moving to Keychain.
