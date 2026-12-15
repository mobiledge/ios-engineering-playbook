# Chapter 2 Plan — Keychain & Secure Enclave

*Secrets belong to hardware, not property lists.*

Read the series and Part IV conventions first. Standalone lab app (`KeychainLab`) with `starter/`
(vulnerable) and `final/` (hardened).

## Goal

Close T1 in isolation. Start from a quick-and-dirty account-vault app (`starter/`) that stores
tokens in `UserDefaults` and keeps an un-namespaced cache across account switches, reproduce both
failures, then harden it (`final/`) with Keychain storage (`WhenUnlockedThisDeviceOnly`), per-account
isolation, one-time migration from `UserDefaults`, biometric gating (`LAContext` +
`SecAccessControl`), and a Secure Enclave P-256 signing-key wrapper. Mint `store-secret`.

## Prose tasks — `part-4-security-engineering/02-keychain-and-secure-enclave.md`

- **Where we are**: standalone `KeychainLab` app (`starter/` → `final/`), isolated from Medley so
  every line of code focuses on secret storage, account isolation, biometrics, and hardware keys.
- **The pain**: an unencrypted device backup contains the refresh token in plain text (`UserDefaults`
  plist). On a shared family iPad, signing out of Alice and signing into Bob flashes Alice's cached
  saved items, because cached state is keyed by nothing.
- **The fix**: `KeychainTokenStore` behind `TokenStore`, using `kSecClassGenericPassword` keyed
  by service + account ID, and `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (justify it against
  `AfterFirstUnlock` for background refresh, and pick one). Add `BiometricGate` using `LAContext`
  and `SecAccessControl` (`.biometryCurrentSet`) for revealing the recovery secret, with a clean
  fallback when biometry is unavailable. Explain the Secure Enclave honestly via
  `SecureEnclaveKeyManager`: it holds P-256 keys, not arbitrary secrets, and requires a physical
  device (Simulator returns an explicit unsupported error). Per-account namespacing removes the
  shared-iPad bug. `TokenMigrator` migrates any existing `UserDefaults` token once, then deletes it.
- **Prove it**: `TokenStoreContractTests` runs the same contract against an in-memory fake *and*
  against the real Keychain in the test host. `AccountIsolationTests` proves Alice's cache never
  bleeds into Bob's session and that migration wipes `UserDefaults`. `BiometricGateTests` verifies
  allow/deny/fallback paths. The `plutil` plist dump from `starter/` now finds nothing in `final/`.
- **Codify it**: `CLAUDE.md` law for secret storage; `.claude/skills/store-secret/SKILL.md`.
- **The scoreboard**: T1 mitigated (with proof).
- **Is this worth it yet?**: Honest cost of raw Security framework boilerplate, Keychain persistence
  across app reinstalls, and Simulator vs. device test boundaries.
- **The trap this leaves open**: Keychain protects tokens at rest, not tokens in flight or rotating
  refresh races (Ch 3).
- **Hands-on**: `diff -r starter final`, `plutil` plist inspection commands, Simulator Face ID
  walkthrough, and 3 exercises.

## Code tasks — `code/part-4-security-engineering/ch02-keychain-and-secure-enclave/{starter,final}`

Both `starter/` and `final/` are self-contained XcodeGen SwiftUI projects (`KeychainLab`) with
`project.yml`, `Config/{Base,Debug,Release}.xcconfig`, and `Makefile` (`make bootstrap`, `make build`,
`make test`).

```check
! grep -rn "UserDefaults.standard.set" final/Sources/Services
grep -q "ThisDeviceOnly" final/Sources/Services/KeychainTokenStore.swift
```

## Acceptance criteria

**mac**: both `starter/` and `final/` generate via `xcodegen` and build; `final/` tests pass against
the real Keychain on iOS Simulator; Alice → Bob account switching shows zero cross-account data.

## Out of scope

Refresh-token rotation races (Ch 3), transport/ATS/pinning/App Attest (Ch 4), privacy redaction
and manifests (Ch 5), Medley monolith integration (later).
