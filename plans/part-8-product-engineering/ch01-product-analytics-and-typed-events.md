# Chapter 1 Plan — Product Analytics & Typed Events

*Every important question needs an answer before it is asked.*

Read the series and Part VIII conventions first. Start state: `code/part-1-end`.

## Goal

Start from product questions, derive the few events that answer them, and replace Part I's
stringly-typed `track(_:properties:)` with a compile-time-safe `AnalyticsEvent` pipeline: typed
events, sinks, batching, and consent. Make the first decision from (simulated) data. Mint
`add-analytics-event`.

## Prose tasks — `part-8-product-engineering/01-product-analytics-and-typed-events.md`

- **Where we are**: `part-1-end`, and every call site of `AnalyticsTracker.track`.
- **The pain**: the investor asks whether Library drives retention. The event log holds 40 event
  names, `search`, `Search`, and `search_submitted` among them, plus a `screen_view` on every body
  re-render. None of it answers the question, because nobody wrote the question down first.
- **The fix**: a question list (three questions, each with the metric that answers it and the
  events that metric needs); `AnalyticsEvent` with associated values (`.searchSubmitted(kind:
  resultCount:)`, `.trackSaved(source:)`, …); `AnalyticsTracker.track(_ event: AnalyticsEvent)`
  replacing the string API at every call site; sinks; an anonymous `InstallationID` (Medley
  has no accounts in this part, so it is the "user" for retention, flags, and bucketing); a consent gate (no events before consent);
  `analytics/events.md` generated from the enum. Show the migration, call site by call site.
- **Prove it**: tests that each user action emits exactly the expected events (spy sink); a test
  that the catalog matches the enum; the cohort simulation answering the retention question, with its
  assumptions shown. **The decision**: Library stays, and saving gets a more prominent button.
- **Codify it**: Law 11; `add-analytics-event` (question first; no event without a consumer).
- **The scoreboard**: first row.
- **The trap**: the more prominent Save button and track-preview autoplay ship to everyone at once.

## Code tasks — `code/part-8-product-engineering/ch01-product-analytics-and-typed-events`

```manifest
+ Sources/Services/AnalyticsEvent.swift
+ Sources/Services/AnalyticsSink.swift
+ Sources/Services/InstallationID.swift
+ analytics/QUESTIONS.md
+ analytics/events.md
+ Tools/Cohorts/simulate.py
+ Tests/MedleyTests/AnalyticsEventEmissionTests.swift
+ Tests/MedleyTests/EventCatalogTests.swift
+ .claude/skills/add-analytics-event/SKILL.md
```

```check
! grep -rnE 'track\("' Sources
python3 -c "import ast; ast.parse(open('Tools/Cohorts/simulate.py').read())"
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the simulation
reproduces the prose's numbers from its seed.

## Out of scope

Flags (Ch 2), experiments (Ch 3).
