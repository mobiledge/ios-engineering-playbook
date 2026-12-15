# Chapter 2 Plan — Networking & Contracts

*The network hides behind a contract.*

Read the series and Part I conventions first. Prerequisite: `ch01-the-prototype-and-domain-models.md`.

## Goal

Retire ledger row 2 (talking to the network). Move every URL, `URLSession` call, status check, and
decode behind a `SearchClient` protocol whose dependencies are handed in. Make the client testable
with deterministic stubbed responses. Mint `add-endpoint`.

## Start state

`ch01` end state: `ContentView` builds the request itself and decodes through `SearchResponse`.

## Prose tasks — `part-1-application-engineering/02-networking-and-contracts.md`

- **The pain**: the London friend's storefront bug. The founder adds `country=` inside the view,
  first as `Locale.current.identifier` (`en_GB`), and **every** search fails with HTTP 400, which
  the app reports as "The music catalog is unavailable right now", blaming Apple for its own bad
  request, because 4xx and 5xx share one message. The fix can only be
  checked by hand, on a device set to the UK.
- **The extraction**: the `SearchClient` protocol in the app's own terms
  (`searchSongs(matching:)`); `ITunesAPIClient(session:locale:allowsExplicitResults:)` with a pure
  `songSearchURL(for:)`; `SearchError` (`offline`, `unreachable`, `badStatus`,
  `unreadableResponse`) with user-facing messages; `SearchResponse` moves to `Sources/Networking/`.
  The view receives a `SearchClient`, and `MedleyApp` builds the one real client. Dependencies
  are handed in, never grabbed: no `URLSession.shared`, no `Locale.current` inside the type.
- **Prove it**: `StubURLProtocol` on an ephemeral session gives deterministic responses. Test the
  request (every query item, region vs identifier as a named regression), one round trip from a
  fixture, status mapping (4xx vs 5xx), transport mapping (offline vs unreachable), and a 2xx with
  an undecodable body. No test touches the network.
- **Codify it**: Law 3; `add-endpoint`; the assistant adds the `explicit` parameter via the skill.
- **The ledger**: row 2 struck.
- **Is this worth it yet?** A protocol with one conformer is a cost. Say what it buys *today*
  (tests for the 400) and what it will buy in Ch 3 (a fake).
- **The trap**: the view still holds seven `@State`s and formats durations; a retry draws a spinner
  over the error message.

## Code tasks — `code/part-1-application-engineering/ch02-networking-and-contracts`

```manifest
+ Sources/Networking/SearchClient.swift
+ Sources/Networking/ITunesAPIClient.swift
+ Sources/Networking/SearchError.swift
+ Sources/Networking/SearchResponse.swift
- Sources/Models/SearchResponse.swift
~ Sources/ContentView.swift
~ Sources/App/MedleyApp.swift
~ CLAUDE.md
~ README.md
+ Tests/MedleyTests/ITunesAPIClientTests.swift
+ Tests/MedleyTests/Support/StubURLProtocol.swift
~ Tests/MedleyTests/TrackDecodingTests.swift
+ Tests/MedleyTests/Fixtures/track_search_response_gb.json
+ .claude/skills/add-endpoint/SKILL.md
```

```check
! grep -rn "URLSession\|URLComponents\|JSONDecoder" Sources/ContentView.swift
! grep -rn "Locale.current\|URLSession.shared" Sources/Networking
grep -q "protocol SearchClient" Sources/Networking/SearchClient.swift
```

`TrackDecodingTests` changes only if the fixture helper needs the new folder; otherwise drop that
`~` line before running the verifier.

## Skill — `add-endpoint`

Portable: protocol in the caller's terms, one typed error, everything through `init`, pure request
builders, `URLComponents`, status before decode, map failures once, stubbed-`URLProtocol` tests.

## Acceptance criteria

**cloud**: headings and ledger (rows 1–2 struck); manifest and checks; skill listed in `CLAUDE.md`.
**mac**: builds; all tests pass with the network disabled; a UK-region simulator gets GB results.

## Out of scope

View models, extracted views, and fakes (Ch 3). The view may still format and hold state.
