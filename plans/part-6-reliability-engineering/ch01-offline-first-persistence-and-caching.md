# Chapter 1 Plan — Offline-First Persistence & Caching

*Render from disk first; treat the network as a sync channel.*

Read the series and Part VI conventions first. Start state: `code/part-1-end`.

## Goal

Make Medley useful with no network. A durable Library behind Part I's `LibraryStore` contract,
a bounded on-disk cache of recent searches and their artwork, and search history, all rendered from
disk first and refreshed from the network second. Bring in the fault server. Mint `add-offline-store`.

## Prose tasks — `part-6-reliability-engineering/01-offline-first-persistence-and-caching.md`

- **Where we are**: `part-1-end`. `InMemoryLibraryStore` loses the Library on relaunch, by design.
- **The pain**: a commuter's day, told in fault-server terms. Open the app underground and get a
  spinner, then an error. The Library is empty because the app was relaunched. Measure it with the
  fault server: time to anything useful, offline, is infinity.
- **The fix**: `SwiftDataLibraryStore` (same protocol, so no view model changes; that's the Part
  I seam paying off); `SearchCache` keyed by normalized query, bounded by entries and bytes, with
  eviction; `URLCache` sized for artwork; recent-search history. The view model shows cached results
  immediately (with a quiet "updated just now / offline" indicator) and replaces them when the
  network answers. Add `ITunesAPIClient(baseURL:)` and `SEARCH_BASE_URL`, and say why Part I hard-coded
  it.
- **Prove it**: store contract tests run against both implementations; a cache bound/eviction
  test; a view-model test of cached-then-fresh; a scripted run with `{"status": 503, "rate": 1}`
  showing cached results.
- **Codify it**: Law 11; `add-offline-store`.
- **The scoreboard**: "cold start offline" survived.
- **The trap**: version 1.3 adds `savedAt` to saved tracks.

## Code tasks — `code/part-6-reliability-engineering/ch01-offline-first-persistence-and-caching`

```manifest
+ Tools/FaultServer/server.py
+ Tools/FaultServer/README.md
+ Sources/Persistence/SavedTrackRecord.swift
+ Sources/Persistence/SwiftDataLibraryStore.swift
+ Sources/Persistence/SearchCache.swift
+ Tests/MedleyTests/LibraryStoreContractTests.swift
+ Tests/MedleyTests/SearchCacheTests.swift
+ .claude/skills/add-offline-store/SKILL.md
```

```check
python3 -c "import ast; ast.parse(open('Tools/FaultServer/server.py').read())"
grep -q "LibraryStore" Sources/Persistence/SwiftDataLibraryStore.swift
grep -q "SEARCH_BASE_URL" project.yml
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the Library survives
relaunch; offline launch shows cached results.

## Out of scope

Migrations (Ch 2), retries and sync (Ch 3).
