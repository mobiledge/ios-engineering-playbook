# Part VII Conventions — Developer Platform Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

Part II ended with twenty engineers working in a compiler-enforced SwiftPM graph. Part VII
starts the next morning, from `code/part-2-end`. The architecture is right, and the *loop* is
slow: a pull request takes 42 minutes to get a signal, every change rebuilds and retests
everything, releases are a half-day ritual on one person's laptop, and migrations stall because
nobody owns the paved road. Every chapter opens with developer pain and ends with **an inner-loop
number moving**. The engineers are the platform's users.

## Machine-readable settings

```verify
baseline=part-2-end
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=MOCK_SERVICES|iTunesSearchApp
```

**Blocked until** `code/part-2-end` exists (the Part II revision is complete and promoted).

## The scoreboard: the inner loop

| Metric | How measured | Baseline (Ch 1) | Now |
|---|---|---|---|
| Clean build (app) | `xcodebuild -showBuildTimingSummary`, Release | — | — |
| Incremental build, one-line change in a leaf package | timed rebuild | — | — |
| PR signal time (queue + build + tests) | CI timestamps | — | — |
| Tests run per typical PR | affected-target count | — | — |
| Cache hit rate (CI) | cache logs | — | — |
| Release lead time (merge → TestFlight) | pipeline timestamps | — | — |

Numbers are measured and attributed (machine, Xcode version, runner type). CI numbers may come
from a self-hosted runner or a hosted one, named in a tool sidebar. **Never invent a number.**

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `engineering-metrics-and-build-anatomy` | Engineering Metrics & Build Anatomy | *What isn't measured won't get faster.* | A pull request takes 42 minutes; everyone has a theory, nobody has a number |
| 2 | `test-impact-analysis` | Test Impact Analysis | *A change pays only for what it touches.* | A one-line DesignSystem color tweak runs all 1,400 tests |
| 3 | `build-caching` | Build Caching | *Repeated work should happen once.* | Twenty laptops and every CI runner compile `Domain` identically, all day |
| 4 | `continuous-delivery-and-phased-rollouts` | Continuous Delivery & Phased Rollouts | *Anything shipped more than once must ship itself — and halt itself.* | Release day: one laptop, a signing certificate, four hours; a bad build reaches 100% |
| 5 | `platform-engineering-and-incremental-migrations` | Platform Engineering & Incremental Migrations | *Your engineers are users too — and big rewrites fail on the calendar.* | A new squad takes three weeks to add a feature package; a "rewrite networking" project dies at month four |

## Naming additions

| Concept | Canonical |
|---|---|
| Platform tooling | `Platform/` at the code-folder root: `Platform/Metrics/`, `Platform/Affected/`, `Platform/Release/`, `Platform/Templates/` |
| Scripts | executable entry points in `scripts/` that call into `Platform/` |
| Tool tests | Python 3 standard-library `unittest` next to each tool (`test_*.py`), runnable on the cloud tier |
| CI | `.github/workflows/*.yml` as the reference implementation; the vendor goes in a sidebar, the logic stays in `scripts/` |

Every tool is a script anyone can run locally. CI only calls the same scripts.

## Laws and skills

`CLAUDE.md` continues from Part II's end. Skills: `measure-build`, `run-affected-tests`,
`make-build-cacheable`, `ship-release`, `plan-strangler-migration`. Ch 5 also gathers the whole
skill library (Part I onward) into the platform as an internal product.
