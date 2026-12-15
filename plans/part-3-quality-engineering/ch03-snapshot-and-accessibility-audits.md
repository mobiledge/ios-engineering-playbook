# Chapter 3 Plan — Snapshot & Accessibility Audits

*Visual and inclusion regressions ship silently unless CI captures them.*

Read the series and Part III conventions first. Prerequisite: `ch02-contract-and-integration-testing.md`.

## Goal

Make pixels and accessibility checkable. Add deterministic snapshot tests of rows and screens in
Light/Dark, AX3 Dynamic Type, and Arabic RTL, plus Xcode's automated accessibility audit
(`XCUIApplication.performAccessibilityAudit()`) in a new UI-test target. Mint `add-snapshot-test`.

## Prose tasks — `part-3-quality-engineering/03-snapshot-and-accessibility-audits.md`

- **The pain**: a one-line spacing-token change clips two-line Arabic titles to one line, and the
  same pull request drops a VoiceOver label from the Save button. Code review saw a number change.
  Part I's previews would have shown both problems, but previews only work if someone looks at them.
- **The fix**: a small, dependency-free snapshot helper built on `ImageRenderer` (fixed size,
  scale, locale, color scheme, dynamic type size; reference images committed under
  `__Snapshots__/`; a pixel-tolerance diff, with failure artifacts written next to the test). A
  matrix of `TrackRow`, `PodcastRow`, and the three empty/failed states × {light, dark} × {large,
  AX3} × {en, ar}. Determinism rules: no network images (inject placeholder artwork), fixed dates,
  fixed locale. Then `MedleyUITests` with one audit test per screen, the audit types it enforces,
  and documented exceptions.
- **Prove it**: re-apply the clipping change, and exactly the Arabic AX3 snapshots fail with a
  visible diff image. Remove the label, and the audit fails naming the element.
- **Codify it**: Law 13; `add-snapshot-test`. Name the cost honestly: reference images must be
  re-recorded on purpose, and an OS update can shift pixels.
- **Tool sidebar**: established open-source snapshot libraries, and why the chapter builds 80
  lines instead.
- **The scoreboard**: snapshot + audit row.
- **The trap**: the deep link → save journey breaks and no test spans more than one screen.

## Code tasks — `code/part-3-quality-engineering/ch03-snapshot-and-accessibility-audits`

```manifest
+ Tests/MedleySnapshotTests/Support/SnapshotAssertion.swift
+ Tests/MedleySnapshotTests/RowSnapshotTests.swift
+ Tests/MedleySnapshotTests/StateSnapshotTests.swift
+ Tests/MedleyUITests/AccessibilityAuditTests.swift
+ .claude/skills/add-snapshot-test/SKILL.md
```

Reference images are added under `Tests/MedleySnapshotTests/__Snapshots__/` (list them once
recorded). `project.yml` gains the two targets.

```check
grep -q "MedleySnapshotTests" project.yml && grep -q "MedleyUITests" project.yml
grep -q "performAccessibilityAudit" Tests/MedleyUITests/AccessibilityAuditTests.swift
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: snapshot and audit suites pass on
the pinned simulator; a deliberate regression fails them.

## Out of scope

Journeys (Ch 4), CI gates (Ch 5).
