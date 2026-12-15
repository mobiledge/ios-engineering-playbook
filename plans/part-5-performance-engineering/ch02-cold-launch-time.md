# Chapter 2 Plan — Cold Launch Time

*Users judge your app before your first view appears.*

Read the series and Part V conventions first. Prerequisite: `ch01-profiling-and-performance-budgets.md`.

## Goal

Bring cold launch to first useful frame within the 400 ms budget. Measure the pre-main and
post-main phases separately, defer everything that isn't needed for the first frame, and lock the
result in with a launch performance test. Mint `defer-startup-work`.

## Prose tasks — `part-5-performance-engineering/02-cold-launch-time.md`

- **The pain**: 1.1 s to first frame on the reference device. The trace from Ch 1 shows
  `MedleyApp.init` building every dependency, every view model, and the catalog of tokens
  synchronously, plus a synchronous read of the library and a flags file.
- **The fix**: pre-main (dyld, static initializers; Medley has no third-party frameworks, so say
  how small this is and why that's an advantage) versus post-main. Build the first tab's
  dependencies eagerly and the other tabs' lazily, on first selection. Move analytics and flag
  warm-up to a low-priority `Task` after the first frame. Define "first useful frame" with a
  signpost when the Music tab's idle state is drawn. Remove the synchronous I/O from launch.
- **Prove it**: before/after `XCTApplicationLaunchMetric` (Release, device), the signpost
  interval, and a trace screenshot description. Prove that deferring didn't break anything: the
  full test suite.
- **Codify it**: Law 12; `defer-startup-work` (a startup work register: what runs, when, and why).
- **The scoreboard**: launch row within budget.
- **The trap**: launch is fast, and the first scroll stutters.

## Code tasks — `code/part-5-performance-engineering/ch02-cold-launch-time`

```manifest
+ Sources/App/StartupTasks.swift
+ STARTUP-REGISTER.md
+ .claude/skills/defer-startup-work/SKILL.md
```

`MedleyApp`, `RootView`, the launch performance test (a stricter baseline), and `CLAUDE.md` are
modified.

```check
grep -q "first useful frame\|firstUsefulFrame" Sources/Services/Signposts.swift
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: launch metric within budget on
the stated device, or the shortfall stated honestly.

## Out of scope

Rendering (Ch 3), images (Ch 4).
