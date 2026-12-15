# Chapter 1 Plan — Behavior-Driven Unit Testing

*Test promises, not private methods.*

Read the series and Part III conventions first. Start state: `code/part-1-end`.

## Goal

Measure the baseline scoreboard. Rewrite the tests that pin implementation into tests that pin
**promises** (what a user or a caller can observe), and refactor the two or three places in
`part-1-end` that are hard to test because something is grabbed rather than handed in. Mint
`write-behavior-test`.

## Prose tasks — `part-3-quality-engineering/01-behavior-driven-unit-testing.md`

- **Where we are**: `part-1-end` in one tree and its test count. Medley is live with three engineers.
- **The pain**: a new engineer renames a private helper and reorders two calls in
  `TrackDetailViewModel`. Fourteen tests go red: spies asserting call order, a test reaching through
  `@testable` into a private formatter. The same week, a real bug ships: saving a track twice
  shows it twice in Library, and **no test asserted on what Library shows**. Quantify both.
- **The fix**: name suites and tests as promises ("saving an already-saved track keeps one copy");
  assert outcomes, not interactions; test builders (`Track.make(title:)`) instead of copied
  initializers; parameterized tests (`@Test(arguments:)`) for tables of cases; Swift Testing traits
  and tags (`.tags(.library)`). Find the hard-to-test seams in `part-1-end` (read the code: likely
  the deep-link resolution path in `AppCoordinator` and anything reading the current date or
  locale) and hand them in. Fix the de-duplication bug test-first.
- **Prove it**: the same rename and reorder from the pain now breaks zero tests; mutation-style
  check: break the de-duplication rule by hand and exactly the promise tests fail. Report timings.
- **Codify it**: Law 11; `write-behavior-test`. The assistant asked to "add tests for
  `LibraryViewModel`" writes promises, not spies.
- **The scoreboard**: baseline measured, plus the unit row.
- **The trap**: every test passes against fixtures the team wrote by hand. The API doesn't read them.

## Code tasks — `code/part-3-quality-engineering/ch01-behavior-driven-unit-testing`

```manifest
+ Tests/MedleyTests/Builders/TrackBuilder.swift
+ Tests/MedleyTests/Builders/PodcastBuilder.swift
+ Tests/MedleyTests/LibraryPromisesTests.swift
+ .claude/skills/write-behavior-test/SKILL.md
```

Expect to modify existing suites (rename to promises, remove interaction-only assertions),
`InMemoryLibraryStore` (de-duplication), the seams you inject, `CLAUDE.md`, and `README.md`. Add
`~` lines when final.

```check
! grep -rn "callCount\|calledWith\|invocations" Tests/MedleyTests
grep -rq "arguments:" Tests/MedleyTests
```

## Acceptance criteria

**cloud**: template headings; manifest and checks; skill listed. **mac**: all tests pass; the
de-duplication fix is visible in the app.

## Out of scope

Contract tests (Ch 2), snapshots (Ch 3), UI tests (Ch 4), CI configuration (Ch 5).
