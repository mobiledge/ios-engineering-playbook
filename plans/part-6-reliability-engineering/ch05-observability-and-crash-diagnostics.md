# Chapter 5 Plan — Observability & Crash Diagnostics

*Production must be able to explain itself before the 1-star review arrives.*

Read the series and Part VI conventions first. Prerequisite: `ch04-client-version-skew-and-compatibility.md`.

## Goal

Make field failures diagnosable. A MetricKit subscriber for hangs, crashes, and exit reasons
(including OOM and watchdog terminations); symbolicated crash reports; structured breadcrumbs
attached to every report; and explicit client reliability objectives. Close Part VI. Mint
`instrument-reliability`.

## Prose tasks — `part-6-reliability-engineering/05-observability-and-crash-diagnostics.md`

- **The pain**: a 1-star review, "It froze and closed". No crash log, because it was a watchdog
  termination on launch after a large migration. The team learns about it from the review, a week
  later.
- **The fix**: `DiagnosticsReporter` subscribes to `MXMetricManager` and turns
  `MXDiagnosticPayload` (crash, hang, CPU/disk exceptions) and `MXMetricPayload` exit reasons into
  structured reports. `Breadcrumbs` is a bounded ring of recent, privacy-safe events (screen, action,
  network outcome) attached to every report. Symbolication: dSYMs archived per build, and a script
  that symbolicates a MetricKit call-stack tree with `atos`. `RELIABILITY-OBJECTIVES.md` defines
  crash-free sessions, hang rate, and offline launch success, and maps each to the scoreboard.
- **Prove it**: tests feed captured MetricKit JSON payloads (fixtures) through the reporter and
  assert the structured output; the breadcrumb ring is bounded and contains no PII; the
  symbolication script runs on a fixture report. Real MetricKit delivery takes about a day on a
  device. Say so, and show the Xcode "Simulate MetricKit Payloads" path.
- **Codify it**: Law 15; `instrument-reliability`.
- **The scoreboard**: every scenario, and the objectives. This is the Part VI closer.
- **The trap** (Part VI's limits): you can only fix what you can see, and only what you decided
  matters. Point to Part VIII (deciding what matters) and Part IV (keeping diagnostics private).

## Code tasks — `code/part-6-reliability-engineering/ch05-observability-and-crash-diagnostics`

```manifest
+ Sources/Services/DiagnosticsReporter.swift
+ Sources/Services/Breadcrumbs.swift
+ scripts/symbolicate.sh
+ RELIABILITY-OBJECTIVES.md
+ Tests/MedleyTests/DiagnosticsReporterTests.swift
+ Tests/MedleyTests/BreadcrumbsTests.swift
+ Tests/MedleyTests/Fixtures/metrickit_diagnostic_payload.json
+ .claude/skills/instrument-reliability/SKILL.md
```

```check
grep -q "MXMetricManager" Sources/Services/DiagnosticsReporter.swift
bash -n scripts/symbolicate.sh
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; a simulated MetricKit
payload produces a report with breadcrumbs.

## Out of scope

Vendor crash services (sidebar only). Release halting on crash rate (Part VII).
