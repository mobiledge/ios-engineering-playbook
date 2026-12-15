# Chapter 5 Plan — Concurrency & Energy Budgets

*Structured concurrency prevents data races, not contention or hot batteries.*

Read the series and Part V conventions first. Prerequisite: `ch04-memory-and-oom-prevention.md`.

## Goal

Ship search-as-you-type correctly. Adopt the Swift 6 language mode, cancel stale searches on
every keystroke, keep blocking work off the cooperative pool, and remove idle CPU and energy drain.
Close Part V. Mint `adopt-strict-concurrency`.

## Prose tasks — `part-5-performance-engineering/05-concurrency-and-energy-budgets.md`

- **The pain**: search-as-you-type ships naively (a `Task` per keystroke). Typing "radiohead"
  fires nine requests. Results for "rad" arrive after "radiohead" and overwrite them. The phone
  warms up during a long session, and Energy logs show CPU while the app sits on Library.
- **The fix**: Swift 6 language mode in `project.yml`, with the diagnostics it raises fixed
  properly (no `@unchecked Sendable` to silence them; each exception justified). `.task(id: query)`
  plus a debounce, so a new keystroke cancels the old search, and the view model ignores late
  results by construction. Explain cooperative-pool starvation: no semaphores and no synchronous I/O
  in `async` code; blocking work goes to a dedicated executor where it's truly needed. Energy: no
  polling, a timer audit, respect for Low Power Mode, and no work while backgrounded.
- **Prove it**: a test with a fake client whose responses resolve out of order. Only the
  latest query's results ever land; cancelled requests are counted. The idle CPU metric before and after.
  Zero concurrency warnings in Swift 6 mode.
- **Codify it**: Law 15; `adopt-strict-concurrency`.
- **The scoreboard**: every budget, and its final status. This is the Part V closer.
- **The trap** (Part V's limits): budgets drift unless something fails when they're exceeded.
  Point to Part III (gates) and Part VII (measuring the pipeline itself).

## Code tasks — `code/part-5-performance-engineering/ch05-concurrency-and-energy-budgets`

```manifest
+ Tests/MedleyTests/SearchAsYouTypeTests.swift
+ Tests/MedleyPerformanceTests/IdleEnergyTests.swift
+ .claude/skills/adopt-strict-concurrency/SKILL.md
```

```check
grep -q "SWIFT_VERSION: \"\?6" project.yml || grep -rq "SWIFT_VERSION = 6" Config
! grep -rn "DispatchSemaphore\|Thread.sleep" Sources
test "$(grep -rn "@unchecked Sendable" Sources | wc -l)" -le 1
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: builds in Swift 6 mode with zero
warnings; tests pass; the idle CPU metric is ≈ 0.

## Out of scope

Offline persistence and retries (Part VI).
