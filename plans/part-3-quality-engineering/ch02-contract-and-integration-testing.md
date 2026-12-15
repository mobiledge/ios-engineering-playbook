# Chapter 2 Plan — Contract & Integration Testing

*Mocks lie the moment the backend drifts.*

Read the series and Part III conventions first. Prerequisite: `ch01-behavior-driven-unit-testing.md`.

## Goal

Catch API drift before users do. Record real payloads with a script, validate the models against
them in a **contract suite**, and run multi-component flows in memory (real client over a stubbed
`URLProtocol`, real view models, real coordinator, in-memory store) with no live network. Mint
`add-contract-test`.

## Prose tasks — `part-3-quality-engineering/02-contract-and-integration-testing.md`

- **The pain**: the API starts returning `kind: "music-video"` items and occasional results
  without `trackName` for some storefronts. Hand-written fixtures never had either. Decoding throws
  for the *whole* response, and search shows "Something Went Wrong" for every query that hits one,
  in production, for two days. Every unit test was green.
- **The fix**: `scripts/record-fixtures.sh` records a fixed query set across storefronts (`US`,
  `GB`, `ES`, `SA`) into `Fixtures/recorded/`, stamped with the date. `ContractTests` decode every
  recorded payload and assert the promises the app depends on (required fields present, unknown
  kinds survivable). The decoding policy decision ("skip an undecodable item and log it, don't fail
  the response") is made here, test-first, in `SearchResponse`. Integration tests drive search →
  detail → save → Library through real types, with only the network stubbed.
- **Prove it**: re-run against the drifted payload: contract suite red before, green after;
  integration flow catches a coordinator wiring bug the unit tests missed (show it).
- **Codify it**: Law 12; `add-contract-test`. Re-recording is a nightly job (Ch 5 schedules it).
- **The scoreboard**: contract row.
- **The trap**: a token tweak clips Arabic titles and nobody notices, because no test looks at pixels.

## Code tasks — `code/part-3-quality-engineering/ch02-contract-and-integration-testing`

```manifest
+ scripts/record-fixtures.sh
+ Tests/MedleyTests/Fixtures/recorded/README.md
+ Tests/MedleyTests/Contracts/ITunesSearchContractTests.swift
+ Tests/MedleyTests/Integration/SearchToLibraryFlowTests.swift
+ .claude/skills/add-contract-test/SKILL.md
```

Recorded payload files are added under `Fixtures/recorded/` (list them in the manifest once
recorded). `SearchResponse` and `CLAUDE.md` are modified.

```check
test "$(ls Tests/MedleyTests/Fixtures/recorded/*.json | wc -l)" -ge 4
grep -q "music-video\|unknown" Tests/MedleyTests/Contracts/ITunesSearchContractTests.swift
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: all suites pass with no network;
`scripts/record-fixtures.sh` re-records on a networked Mac.

## Out of scope

Snapshot/UI tests; CI scheduling (Ch 5).
