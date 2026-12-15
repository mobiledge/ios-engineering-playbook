# Part V Conventions — Performance Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

The morning after Part I, Medley's App Store reviews start saying "slow". It takes a second to
open on an older iPhone, scrolling a 50-result list stutters, it gets killed in the background
after browsing artwork, and it warms the phone during a long search session. Part V sets **hard
budgets** and changes nothing that a trace hasn't proven to be the bottleneck. Code starts from
`code/part-1-end`.

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|Repository|UseCase
```

## The scoreboard: performance budgets

Ch 1 defines the budgets and measures the baseline. Each later chapter moves one row from over
budget to within budget, with the trace or `XCTMetric` result that proves it.

| Budget | Target | Measured by | Baseline | Now |
|---|---|---|---|---|
| Cold launch to first useful frame | ≤ 400 ms (reference device) | `XCTApplicationLaunchMetric` + signpost | — | — |
| Scroll hitch ratio, 50-row list | ≤ 5 ms/s | `XCTOSSignpostMetric.scrollDecelerationMetric` | — | — |
| Search → results on screen | ≤ 300 ms after the response | signpost interval | — | — |
| Peak memory, artwork browsing | ≤ 150 MB | `XCTMemoryMetric` | — | — |
| CPU time, 10 min idle on Library | ≈ 0 | `XCTCPUMetric` / Energy log | — | — |

### Measurement honesty

Every number names its device, OS, and build configuration (Release, never Debug). Simulator
numbers are labelled as such and never compared with device numbers. If the author has no
reference device, the chapter says which numbers are simulator-only. **Never invent a
measurement**, and never claim a speed-up you didn't measure before *and* after.

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `profiling-and-performance-budgets` | Profiling & Performance Budgets | *Never optimize a bottleneck you haven't captured in a trace.* | A week "optimizing" JSON decoding moved nothing; the slowness was elsewhere |
| 2 | `cold-launch-time` | Cold Launch Time | *Users judge your app before your first view appears.* | 1.1 s to first frame on an iPhone 12; reviews say "slow to open" |
| 3 | `swiftui-rendering-and-frame-budgets` | SwiftUI Rendering & Frame Budgets | *Every frame has a hard budget, and unnecessary invalidations steal it.* | Scrolling 50 results hitches; one keystroke re-renders every row |
| 4 | `memory-and-oom-prevention` | Memory & OOM Prevention | *iOS kills memory-hungry apps without leaving a crash log.* | "The app restarts when I come back to it": jetsam, no crash report |
| 5 | `concurrency-and-energy-budgets` | Concurrency & Energy Budgets | *Structured concurrency prevents data races, not contention or hot batteries.* | Search-as-you-type ships; stale results flash; the phone gets warm |

## Naming additions

| Concept | Canonical |
|---|---|
| Signposts | `Signposts` (one file in `Sources/Services/`, wrapping `OSSignposter`; intervals named `launch`, `search`, `decode`, `artwork`) |
| Performance tests | target `MedleyPerformanceTests` (`XCTestCase` + `XCTMetric` allowed here only) |
| Budgets doc | `PERFORMANCE-BUDGETS.md` at the code-folder root |
| Images | `ArtworkLoader` (downsampling + bounded cache), used by `ArtworkView` |

## Laws and skills

`CLAUDE.md` continues from Part I: Laws 11–15. Skills: `profile-before-optimizing`,
`defer-startup-work`, `fix-render-hitch`, `load-images-safely`, `adopt-strict-concurrency`.
