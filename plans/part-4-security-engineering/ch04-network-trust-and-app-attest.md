# Chapter 4 Plan — Network Trust & App Attest

*HTTPS proves transport, not client integrity — and the client is never the authority.*

Read the series and Part IV conventions first. Prerequisite: `ch03-authentication-and-token-lifecycles.md`.

## Goal

Close T2 and T3. Strict App Transport Security; certificate pinning presented with its
trade-offs and a remote kill switch; Apple's App Attest for the sensitive endpoint; and the free-tier
rule enforced **on the server**. Mint `harden-network-trust`.

## Prose tasks — `part-4-security-engineering/04-network-trust-and-app-attest.md`

- **The pain**: a user publishes a script that saves 10,000 tracks through `/library`, bypassing
  the app's free-tier limit of 500. TLS was fine. The client was the only thing enforcing the rule.
- **The fix**: (1) ATS: remove `NSAllowsArbitraryLoads`; allow a localhost exception in Debug only,
  via xcconfig. (2) Pinning: SPKI-hash pinning in a `URLSessionDelegate` for the API host, with a
  backup pin, plus a `FeatureFlag.certificatePinning` kill switch. Tell the rotation-outage story
  that makes the kill switch mandatory. (3) App Attest behind `AttestationProvider`: key
  generation, attestation, and assertions on `/library` writes, verified by the mock server
  (simplified verification, labelled as such). (4) The server enforces the limit regardless of
  attestation. Attestation raises the cost of abuse; it doesn't replace server authority.
  Jailbreak detection is discussed and rejected as an authority.
- **Prove it**: pinning tests with a stubbed challenge (match, mismatch, kill switch on); an
  attestation flow test with the fake provider; the server rejects the script (show the request).
  App Attest doesn't run in the simulator. Say so, and give the device procedure.
- **Codify it**: Law 14; `harden-network-trust`.
- **The scoreboard**: T2 and T3 mitigated, with the residual risk stated.
- **The trap**: T4/T6. A support engineer pastes a log export into a ticket, and it contains search
  terms, emails, and a library.

## Code tasks — `code/part-4-security-engineering/ch04-network-trust-and-app-attest`

```manifest
+ Sources/Services/PinnedSessionDelegate.swift
+ Sources/Services/AttestationProvider.swift
+ Sources/Services/AppAttestProvider.swift
+ Tests/MedleyTests/PinningTests.swift
+ Tests/MedleyTests/AttestationFlowTests.swift
+ .claude/skills/harden-network-trust/SKILL.md
```

```check
! grep -rn "NSAllowsArbitraryLoads" project.yml Config Supporting 2>/dev/null | grep -v Debug
grep -q "certificatePinning" Sources/Services/FeatureFlagProvider.swift
grep -q "/attest/verify" Tools/MockAuthServer/server.py
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the scripted abuse is
rejected by the server.

## Out of scope

Logs, analytics, and the privacy manifest (Ch 5).
