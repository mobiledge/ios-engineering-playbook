# Part III Conventions — Quality Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

Medley is live, and three engineers ship weekly. The morning after Part I, a release that passed
every test breaks search for half the users: the API added a field the fixtures had never seen,
and the tests that existed were checking the wrong things. Over five chapters the team turns
"we have tests" into **a merge signal people trust**: behavior-level unit tests, contract tests
against recorded payloads, snapshot and accessibility audits, five automated UI journeys, and a CI
gate that quarantines flakes instead of retrying them. Code starts from `code/part-1-end`.

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|Repository|UseCase|sleep\(
```

`sleep(` is banned in code and prose examples alike. A test that waits on the clock is the flake
this part exists to remove.

## The scoreboard

Every chapter's `## The scoreboard` updates one table. Ch 1 measures the baseline on `part-1-end`,
and every later chapter adds or improves rows. Numbers are **measured on the author's Mac** and stated
with the hardware. Never invent one.

| Gate | What it catches | Runs on | Time | Flake rate |
|---|---|---|---|---|
| Unit (behavior) | broken promises in view models and models | every PR | — | — |
| Contract | API drift vs recorded payloads | every PR + nightly re-record | — | — |
| Snapshot + a11y audit | visual and inclusion regressions | every PR | — | — |
| UI journeys (5) | broken critical paths | nightly + release | — | — |
| PR gate total | — | every PR | — | — |

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `behavior-driven-unit-testing` | Behavior-Driven Unit Testing | *Test promises, not private methods.* | A harmless refactor breaks 14 tests and ships a real bug none of them caught |
| 2 | `contract-and-integration-testing` | Contract & Integration Testing | *Mocks lie the moment the backend drifts.* | The API adds `kind: "music-video"` results; fixtures never had one; release breaks search |
| 3 | `snapshot-and-accessibility-audits` | Snapshot & Accessibility Audits | *Visual and inclusion regressions ship silently unless CI captures them.* | A token tweak clips Arabic titles and drops a VoiceOver label; nobody looked |
| 4 | `ui-automation` | UI Automation | *Automate the five journeys that pay the bills, not every button.* | Save-from-deep-link breaks; 200 brittle UI tests from an agency are all red, all ignored |
| 5 | `quality-gates-and-flake-control` | Quality Gates & Flake Control | *A noisy test suite is worse than no test suite.* | Retry-until-green hides a real race; merges wait 38 minutes |

## Naming additions

| Concept | Canonical |
|---|---|
| Test targets | `MedleyTests` (unit, from Part I), `MedleySnapshotTests` (Ch 3), `MedleyUITests` (Ch 3 audit, Ch 4 journeys) |
| Test data | builders in `Tests/MedleyTests/Builders/` (`Track.make(…)`), never shared mutable fixtures |
| Recorded payloads | `Tests/MedleyTests/Fixtures/recorded/` + `scripts/record-fixtures.sh` |
| UI-test launch | launch argument `-MedleyUITestStubs` read once in `MedleyApp` under `#if DEBUG`; stub client in `Sources/App/UITestSupport/` |
| Identifiers | `AccessibilityID` enum in `Sources/App/`, the only source of identifier strings |
| Test plans | `TestPlans/PR.xctestplan`, `TestPlans/Nightly.xctestplan` |
| Quarantine | Swift Testing tag `.quarantined` + `QUARANTINE.md` (owner, issue, expiry) |

`XCTestCase` is allowed **only** in `Tests/MedleyUITests/`, for XCUITest.

## Laws and skills

`CLAUDE.md` continues from Part I's ten laws: Ch 1 adds Law 11, through Ch 5's Law 15. Skills:
`write-behavior-test`, `add-contract-test`, `add-snapshot-test`, `add-ui-journey`,
`quarantine-flaky-test`.
