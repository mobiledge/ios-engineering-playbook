# Part IV Conventions — Security Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

The morning after Part I, Medley adds **accounts**, so that a user's Library follows them across
devices. A contractor builds it in a week, and it works. Part IV treats that as the moment to stop
writing happy-path code: name the attackers, then defend against each one. Secrets move into
hardware-backed storage, token refresh becomes race-free, transport and client integrity are
handled honestly (the client is never the authority), and data the app doesn't need is never
collected. Code starts from `code/part-1-end`, and the accounts feature arrives in Ch 1 together
with a local mock auth server.

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|Repository|UseCase
```

## The local server

`Tools/MockAuthServer/server.py` uses Python 3's standard library only and runs on
`http://127.0.0.1:8787`. It arrives in Ch 1 and is extended in later chapters. Endpoints:
`POST /token` (password grant → short-lived access token + refresh token), `POST /refresh`,
`GET/PUT /library` (bearer-authenticated, per user), `POST /debug/expire` (expires the current
access token on demand), and from Ch 4, `POST /attest/challenge` and `POST /attest/verify`. Tokens are
opaque random strings; the server stores state in memory. The app reads the base URL from the
`AUTH_BASE_URL` build setting (Debug only points at localhost). Unit tests never start the server:
they stub `URLProtocol`. The server is for running the app and for one Mac-tier integration test
per chapter where the plan asks for it.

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
