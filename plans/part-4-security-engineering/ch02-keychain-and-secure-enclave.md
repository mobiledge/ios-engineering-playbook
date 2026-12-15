# Chapter 2 Plan — Keychain & Secure Enclave

*Secrets belong to hardware, not property lists.*

Read the series and Part IV conventions first. Prerequisite: `ch01-threat-modeling-the-client.md`.

## Goal

Close T1. Credentials move to the Keychain with the strictest accessibility class that still
works, biometric gating for revealing account details, and clean multi-account isolation. Mint
`store-secret`.

## Prose tasks — `part-4-security-engineering/02-keychain-and-secure-enclave.md`

- **The pain**: an unencrypted device backup contains the refresh token in plain text. On a
  family iPad, signing out of one account and into another shows the first user's Library for a
  moment, because cached state is keyed by nothing.
- **The fix**: `KeychainTokenStore` behind `TokenStore`, using `kSecClassGenericPassword` keyed
  by service + account ID, and `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (justify it against
  `AfterFirstUnlock` for background refresh, and pick one). Add `SecAccessControl` with
  `.biometryCurrentSet` for the "show account email" action, via `LAContext`, with a fallback when
  biometry is unavailable. Explain the Secure Enclave honestly: it holds keys, not arbitrary
  secrets, and Ch 4 uses it through App Attest. Per-account namespacing removes the shared-iPad
  bug. Migrate the existing `UserDefaults` token once, then delete it.
- **Prove it**: the `TokenStore` contract is tested against an in-memory fake *and*, on the Mac
  tier, against the real Keychain in the test host. The backup reproduction from Ch 1 now finds
  nothing. The shared-iPad bug has a promise test.
- **Codify it**: Law 12; `store-secret`.
- **The scoreboard**: T1 mitigated.
- **The trap**: T5. Open the app after a night offline: six requests, six refreshes, logged out.

## Code tasks — `code/part-4-security-engineering/ch02-keychain-and-secure-enclave`

```manifest
+ Sources/Services/KeychainTokenStore.swift
+ Sources/Services/BiometricGate.swift
- Sources/Services/UserDefaultsTokenStore.swift
+ Tests/MedleyTests/TokenStoreContractTests.swift
+ Tests/MedleyTests/AccountIsolationTests.swift
+ .claude/skills/store-secret/SKILL.md
```

```check
! grep -rn "UserDefaults.standard.set" Sources/Services
grep -q "ThisDeviceOnly" Sources/Services/KeychainTokenStore.swift
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: contract tests pass against the
real Keychain; sign-out/sign-in between two accounts shows no cross-account data.

## Out of scope

Refresh logic (Ch 3), transport (Ch 4).
