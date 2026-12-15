# Chapter 1 Plan — Profiling & Performance Budgets

*Never optimize a bottleneck you haven't captured in a trace.*

Read the series and Part V conventions first. Start state: `code/part-1-end`.

## Goal

Define Medley's budgets, instrument the key flows with `OSSignposter`, and add a performance test
target that measures them, so every later chapter starts from a trace. Mint `profile-before-optimizing`.

## Prose tasks — `part-5-performance-engineering/01-profiling-and-performance-budgets.md`

- **The pain**: reviews say "slow". An engineer spends a week replacing `JSONDecoder` with
  hand-written parsing and gets a 6 ms win on a 1,100 ms problem. Nobody had looked at a trace.
- **The fix**: budgets first (the conventions table: why each number, and where it comes from).
  `Signposts` intervals around launch, search, decode, and artwork. An Instruments walkthrough
  (Time Profiler, SwiftUI, Hangs), with screenshots described in text. `MedleyPerformanceTests`
  with `XCTOSSignpostMetric`, `XCTClockMetric`, and baselines.
- **Prove it**: the baseline scoreboard, measured. Show the trace that says where the 1,100 ms
  actually goes, without fixing it yet.
- **Codify it**: Law 11; `profile-before-optimizing`; `PERFORMANCE-BUDGETS.md`.
- **The scoreboard**: every row measured, most over budget.
- **The trap**: the launch trace. 700 ms happens before `RootView` appears.

## Code tasks — `code/part-5-performance-engineering/ch01-profiling-and-performance-budgets`

```manifest
+ Sources/Services/Signposts.swift
+ Tests/MedleyPerformanceTests/LaunchPerformanceTests.swift
+ Tests/MedleyPerformanceTests/SearchPerformanceTests.swift
+ PERFORMANCE-BUDGETS.md
+ .claude/skills/profile-before-optimizing/SKILL.md
```

```check
grep -q "OSSignposter" Sources/Services/Signposts.swift
grep -q "MedleyPerformanceTests" project.yml
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: performance tests run in Release
and report numbers matching the prose.

## Out of scope

Any optimization (Ch 2–5).
