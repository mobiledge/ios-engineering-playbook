# Chapter 4 Plan — UI Automation

*Automate the five journeys that pay the bills, not every button.*

Read the series and Part III conventions first. Prerequisite: `ch03-snapshot-and-accessibility-audits.md`.

## Goal

Five flake-resistant XCUITest journeys over Medley's critical paths, running against a stubbed
launch environment with stable accessibility identifiers. Mint `add-ui-journey`.

## Prose tasks — `part-3-quality-engineering/04-ui-automation.md`

- **The pain**: save-from-deep-link breaks in a release (the coordinator resolves the link before
  the Library tab exists). An agency once delivered 200 UI tests: they used live network, label
  text, and `sleep`. They were red so often that the team stopped reading them, so the break
  shipped.
- **The fix**: pick the five journeys from real usage: search → detail; save → appears in Library;
  deep link → detail → save; podcasts search; offline failure → Try Again. Add
  `-MedleyUITestStubs`, a launch argument that makes `MedleyApp` build a fixture-backed
  `SearchClient` (Debug only, in `Sources/App/UITestSupport/`). Add an `AccessibilityID` enum used
  by views and tests alike, screen objects that keep queries out of the test bodies, and waits on
  conditions (`waitForExistence`, expectations on predicates), never time.
- **Prove it**: each journey run 20× in a row with zero failures (record the command and the
  result); reintroduce the deep-link bug and journey 3 fails with a clear message.
- **Codify it**: Law 14; `add-ui-journey`, with the explicit rule that a new UI test must justify
  why a unit or snapshot test can't cover it.
- **The scoreboard**: UI row, with durations. The suite costs minutes; say so.
- **The trap**: CI now runs everything on every PR and takes 38 minutes. A flaky test is
  "fixed" by turning on retries.

## Code tasks — `code/part-3-quality-engineering/ch04-ui-automation`

```manifest
+ Sources/App/AccessibilityID.swift
+ Sources/App/UITestSupport/UITestSearchClient.swift
+ Tests/MedleyUITests/Screens/SearchScreen.swift
+ Tests/MedleyUITests/Screens/DetailScreen.swift
+ Tests/MedleyUITests/Screens/LibraryScreen.swift
+ Tests/MedleyUITests/CriticalJourneyTests.swift
+ .claude/skills/add-ui-journey/SKILL.md
```

```check
! grep -rn "sleep(\|usleep(" Tests/MedleyUITests
grep -rq "#if DEBUG" Sources/App/UITestSupport
test "$(grep -c '@MainActor\|func test' Tests/MedleyUITests/CriticalJourneyTests.swift)" -ge 5
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: five journeys pass 20 consecutive runs.

## Out of scope

CI wiring and quarantine (Ch 5).
