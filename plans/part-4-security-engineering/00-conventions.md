# Part IV Conventions — Security Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

Each chapter in Part IV is a **standalone, self-contained iOS lab app** with two runnable snapshots:
`starter/` (the quick-and-dirty vulnerable implementation) and `final/` (the hardened implementation
plus automated tests). Every chapter isolates one client-security discipline so you can reproduce
the vulnerability, build the defense from scratch without unrelated app boilerplate, and verify the
fix with `diff -r starter final` and `make test`. Every reusable service seam (`TokenStore`,
`KeychainTokenStore`, `BiometricGate`, `AuthenticatedHTTPClient`, `SessionTeardown`,
`PinnedSessionDelegate`, `AttestationProvider`, `LogRedaction`) is shaped to drop cleanly into
Medley (`code/part-1-end`) when integrating later.

## Machine-readable settings

```verify
baseline=
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|Repository|UseCase
```

## Local servers (Chapters 1, 3, and 4)

Where a chapter needs a backend (Ch 1, Ch 3, Ch 4), it ships a self-contained Python 3 standard-library
server inside that chapter's `Tools/` folder (listening on `127.0.0.1:8787`, no third-party packages).
The app reads the base URL from `AUTH_BASE_URL` in `Config/Debug.xcconfig`. Unit tests never start
the server: they stub `URLProtocol` or protocol fakes. Chapters 2 and 5 are purely local iOS apps
and require no server.

## The scoreboard: the threat register

Ch 1 creates `Security/THREAT-MODEL.md`. Each chapter's `## The scoreboard` reproduces its summary
table and moves rows from **open** to **mitigated** (with the test or check that proves it) or to
**accepted** (with the reason).

| ID | Threat | Asset | Mitigation | Status |
|---|---|---|---|---|
| T1 | Lost/stolen unlocked device | tokens, library | … | open |
| T2 | Rogue Wi-Fi / TLS interception | tokens, requests | … | open |
| T3 | Binary inspection / tampered client | API secrets, endpoints | … | open |
| T4 | Compromised third-party SDK | logs, analytics | … | open |
| T5 | Token refresh race → forced logout / token reuse | session | … | open |
| T6 | PII in logs, crash reports, app-switcher snapshot | user data | … | open |

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `threat-modeling-the-client` | Threat Modeling the Client | *You cannot defend against an attacker you haven't named.* | Accounts ship in a week: token in `UserDefaults`, logged on sign-in, ATS disabled for "testing" |
| 2 | `keychain-and-secure-enclave` | Keychain & Secure Enclave | *Secrets belong to hardware, not property lists.* | A device backup exposes a refresh token; a shared iPad mixes two users' libraries |
| 3 | `authentication-and-token-lifecycles` | Authentication & Token Lifecycles | *A token refresh race is an outage in disguise.* | Six parallel requests hit 401 together; six refreshes; the user is logged out |
| 4 | `network-trust-and-app-attest` | Network Trust & App Attest | *HTTPS proves transport, not client integrity — and the client is never the authority.* | A scripted client farms the free-tier library limit via the API |
| 5 | `privacy-by-design` | Privacy by Design | *The safest user data is the data you never collect.* | Search terms and emails found in a third-party log dashboard; App Store review flags a missing privacy manifest |

## Naming additions

| Concept | Canonical |
|---|---|
| Accounts feature | `Sources/Features/Account/` (`SignInView`, `AccountViewModel`) |
| Auth types | `AuthClient` (protocol) / `HTTPAuthClient`; `Session` (user ID + tokens); `TokenStore` (protocol) |
| Token storage | `UserDefaultsTokenStore` (Ch 1, the naive one, deleted in Ch 2) → `KeychainTokenStore` |
| Authenticated calls | `AuthenticatedHTTPClient` (an `actor`, Ch 3) |
| Teardown | `SessionTeardown` (Ch 3): the single place sign-out clears everything |
| Attestation | `AttestationProvider` (protocol), `AppAttestProvider`, `FakeAttestationProvider` |
| Privacy | `Sources/Resources/PrivacyInfo.xcprivacy`; `LogRedaction` helpers in `Sources/Services/` |

## Honesty rules for this part

- Never claim a mitigation without the test or check that proves it. Some can only be shown on a
  device (Secure Enclave, App Attest); when the simulator can't, say so and show the real-device
  procedure in Hands-on.
- No security theater. Certificate pinning gets its trade-offs (rotation outages) and a remote kill
  switch, or it doesn't ship. Jailbreak detection is discussed and rejected as an authority.

## Laws and skills

`CLAUDE.md` continues from Part I: Laws 11–15. Skills: `threat-model-feature`, `store-secret`,
`add-authenticated-endpoint`, `harden-network-trust`, `handle-personal-data`.
