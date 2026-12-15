# Part VI Conventions — Reliability Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

The morning after Part I, Medley works perfectly on the founder's Wi-Fi. Real users ride subways,
keep last year's build, upgrade across schema changes, and hit the day the upstream API returns
503s for an hour. Part VI keeps Medley usable through all of it: render from disk first, migrate
data without ever resetting it, retry with discipline, stay compatible across versions, and make
production explain itself. Code starts from `code/part-1-end`. The fault-injection server arrives in
Ch 1.

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|UseCase
```

## The local server

`Tools/FaultServer/server.py` uses Python 3's standard library only and runs on
`http://127.0.0.1:8788`. It serves an **iTunes-compatible** `/search` and `/lookup` from recorded
fixtures, plus `GET/PUT/POST /library` for sync (arriving in Ch 3) and `GET /config` (Ch 4). Faults
are switched on at runtime by `POST /_faults` with JSON such as
`{"latency_ms": 3000, "status": 503, "rate": 0.5, "truncate": true, "schema": "v2", "min_version": "2.0"}`
and cleared by `DELETE /_faults`. Ch 1 adds a `baseURL` parameter to `ITunesAPIClient`. That's
a deliberate change to Part I's client, and the chapter explains it: the app reads the URL from the
`SEARCH_BASE_URL` build setting, which Debug points at the fault server. Unit tests never start the
server.

## The scoreboard: failure scenarios survived

Each chapter's `## The scoreboard` updates one table. A scenario is **survived** only when a test,
or a scripted fault-server run, demonstrates it.

| Scenario | Fault | User-visible expectation | Status |
|---|---|---|---|
| Cold start offline | no network | last results + Library render from disk | — |
| Upgrade from v1 / v2 store | old schema on disk | data intact, no reset | — |
| Corrupted store | unreadable file | app opens, data recovered or user told | — |
| Subway save | network drops mid-mutation | save sticks locally, syncs once, no duplicates | — |
| Upstream 503 for 10 min | 5xx storm | bounded retries, cached results, no hammering | — |
| New server field / enum case | additive schema change | old app keeps working | — |
| Forced upgrade | server min-version | clear prompt, no crash loop | — |
| Crash / hang / OOM in the field | real failure | diagnosable within a day | — |

Ch 5 adds the **client reliability objectives** (for example: crash-free sessions ≥ 99.8%, hang
rate ≤ 1 per 10 h, offline launch success 100%) that the table maps to.

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `offline-first-persistence-and-caching` | Offline-First Persistence & Caching | *Render from disk first; treat the network as a sync channel.* | On the subway, the app is a spinner, and the Library is empty after every relaunch |
| 2 | `schema-migrations-and-data-recovery` | Schema Migrations & Data Recovery | *You never get to reset a user's database.* | Version 1.3 adds `savedAt` and wipes everyone's Library on upgrade |
| 3 | `network-resilience-and-optimistic-ui` | Network Resilience & Optimistic UI | *User intent must survive a subway tunnel.* | Saves made offline vanish; a 503 storm meets 2,000 clients retrying in lockstep |
| 4 | `client-version-skew-and-compatibility` | Client Version Skew & Compatibility | *Today's backend serves last year's binary.* | The API adds `kind: "audiobook"`, and every installed 1.x build fails to decode search |
| 5 | `observability-and-crash-diagnostics` | Observability & Crash Diagnostics | *Production must be able to explain itself before the 1-star review arrives.* | "It froze and closed": no crash log, no way to know |

## Naming additions

| Concept | Canonical |
|---|---|
| Durable library | `SwiftDataLibraryStore` conforming to Part I's `LibraryStore`, the "repository contract" in the blueprint. Don't rename the protocol. |
| Persistence | SwiftData `@Model` types in `Sources/Persistence/`; `VersionedSchema` + `SchemaMigrationPlan` (Ch 2) |
| Search cache | `SearchCache` (bounded, on disk) |
| Retries | `RetryPolicy` (bounded exponential backoff with full jitter) |
| Offline mutations | `MutationQueue` (persisted, idempotency keys) |
| Compatibility | `MediaKind` with an `.unknown(String)` case; `Sources/Compatibility/` for `#available` shims |
| Diagnostics | `DiagnosticsReporter` (MetricKit subscriber), `Breadcrumbs` (ring buffer) |

## Laws and skills

`CLAUDE.md` continues from Part I: Laws 11–15. Skills: `add-offline-store`, `migrate-schema`,
`add-resilient-call`, `evolve-api-contract`, `instrument-reliability`.
