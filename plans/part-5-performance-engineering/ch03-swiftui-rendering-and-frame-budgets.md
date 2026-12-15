# Chapter 3 Plan — SwiftUI Rendering & Frame Budgets

*Every frame has a hard budget, and unnecessary invalidations steal it.*

Read the series and Part V conventions first. Prerequisite: `ch02-cold-launch-time.md`.

## Goal

Bring the 50-row scroll within the hitch budget. Diagnose view-body storms, synchronous decoding
and image work on the main thread, and unstable identity, using the SwiftUI and Animation Hitches
instruments. Mint `fix-render-hitch`.

## Prose tasks — `part-5-performance-engineering/03-swiftui-rendering-and-frame-budgets.md`

- **The pain**: scrolling 50 results hitches visibly; typing in the search field re-evaluates
  every row's `body` (show the count from the SwiftUI instrument or `Self._printChanges()`).
- **The fix**: what `@Observable` tracks (property-level reads) and where Medley reads too broadly
  (a view reading the whole view model, or a row reading the store); `Equatable` row models and
  stable identity in `List`; decoding moved off the main actor (`nonisolated` decode on a
  background executor); no formatter construction in `body`. Each change is justified by the
  instrument, and each non-change is noted.
- **Prove it**: a UI performance test with `XCTOSSignpostMetric.scrollDecelerationMetric`, before
  and after; body-evaluation counts before and after; a trace of the decode moving off the main thread.
- **Codify it**: Law 13; `fix-render-hitch`.
- **The scoreboard**: scroll and search-to-screen rows.
- **The trap**: memory. Browsing artwork climbs to 600 MB, and the app is gone when the user returns.

## Code tasks — `code/part-5-performance-engineering/ch03-swiftui-rendering-and-frame-budgets`

```manifest
+ Tests/MedleyPerformanceTests/ScrollPerformanceTests.swift
+ .claude/skills/fix-render-hitch/SKILL.md
```

Views, view models, and the client's decode path are modified. Each modification must trace back
to an instrument finding quoted in the prose.

```check
grep -q "scrollDecelerationMetric" Tests/MedleyPerformanceTests/ScrollPerformanceTests.swift
! grep -rn "DateFormatter()\|NumberFormatter()" Sources/Features
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: the scroll metric is within budget
on the stated device.

## Out of scope

Image memory (Ch 4), cancellation (Ch 5).
