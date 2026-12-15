# Chapter 4 Plan — Memory & OOM Prevention

*iOS kills memory-hungry apps without leaving a crash log.*

Read the series and Part V conventions first. Prerequisite: `ch03-swiftui-rendering-and-frame-budgets.md`.

## Goal

Bring artwork browsing within the memory budget and remove the leaks. Downsample remote artwork to
display pixel dimensions, bound the cache, respond to memory pressure, and find retain cycles with
the Memory Graph Debugger. Mint `load-images-safely`.

## Prose tasks — `part-5-performance-engineering/04-memory-and-oom-prevention.md`

- **The pain**: "the app restarts when I come back to it". There's no crash report, because
  jetsam terminations aren't crashes. `XCTMemoryMetric` shows 600 MB after browsing Podcasts:
  `AsyncImage` decodes 600×600 covers at full size for 64-point thumbnails and keeps them, and a
  coordinator closure captures a view model strongly, so detail screens never deallocate.
- **The fix**: `ArtworkLoader`, with ImageIO downsampling (`CGImageSourceCreateThumbnailAtIndex`) to
  `size × displayScale`, an `NSCache` bounded by cost, cancellation when a row disappears, and a
  request for the smallest artwork URL that's big enough. `ArtworkView` uses it. Find the cycle in
  the Memory Graph and fix it with a weak capture, explaining why it was a cycle.
- **Prove it**: the downsampler returns the expected pixel size (unit test with a fixture
  image); the cache evicts at its limit; a deallocation test (a weak reference after popping
  detail is `nil`); `XCTMemoryMetric` before and after.
- **Codify it**: Law 14; `load-images-safely`.
- **The scoreboard**: memory row.
- **The trap**: search-as-you-type is the top feature request, and it will fire a request per keystroke.

## Code tasks — `code/part-5-performance-engineering/ch04-memory-and-oom-prevention`

```manifest
+ Sources/DesignSystem/ArtworkLoader.swift
+ Tests/MedleyTests/ArtworkLoaderTests.swift
+ Tests/MedleyTests/DeallocationTests.swift
+ Tests/MedleyTests/Fixtures/artwork_600.jpg
+ Tests/MedleyPerformanceTests/MemoryPerformanceTests.swift
+ .claude/skills/load-images-safely/SKILL.md
```

```check
grep -q "CGImageSourceCreateThumbnailAtIndex" Sources/DesignSystem/ArtworkLoader.swift
! grep -rn "AsyncImage" Sources
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: memory metric within budget;
deallocation tests pass.

## Out of scope

Disk caching for offline use (Part VI).
