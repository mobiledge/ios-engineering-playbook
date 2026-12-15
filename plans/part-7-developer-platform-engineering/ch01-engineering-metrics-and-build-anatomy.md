# Chapter 1 Plan — Engineering Metrics & Build Anatomy

*What isn't measured won't get faster.*

Read the series and Part VII conventions first. Start state: `code/part-2-end`.

## Goal

Establish the inner-loop baseline before optimizing anything: local build timings, slow-to-compile
functions, CI queue versus run time, and the SwiftPM target graph's critical path. Mint `measure-build`.

## Prose tasks — `part-7-developer-platform-engineering/01-engineering-metrics-and-build-anatomy.md`

- **Where we are**: `part-2-end`: the package graph, twenty engineers, and Part II's scoreboard.
- **The pain**: "a PR takes 42 minutes". Theories: Xcode, the CI vendor, Swift itself. Someone
  proposes buying faster Macs. No one can say where the 42 minutes go.
- **The fix**: build timing summaries per target; `-warn-long-function-bodies` and
  `-warn-long-expression-type-checking` thresholds; a graph script that reads `swift package
  show-dependencies --format json` across packages and computes depth, fan-in, and the critical
  path; CI timestamps split into queue, checkout, resolve, build, and test; `metrics/baseline.json` as
  the shared record.
- **Prove it**: the baseline itself, measured twice to show the variance, plus the one finding that
  surprises everyone (for example, 14 of the 42 minutes are queue time).
- **Codify it**: `measure-build`; a law that no performance work starts without a baseline entry.
- **The scoreboard**: every row's baseline.
- **The trap**: the biggest slice is tests that couldn't have been affected by the change.

## Code tasks — `code/part-7-developer-platform-engineering/ch01-engineering-metrics-and-build-anatomy`

```manifest
+ Platform/Metrics/build_timing.py
+ Platform/Metrics/target_graph.py
+ Platform/Metrics/test_target_graph.py
+ scripts/measure-build.sh
+ metrics/baseline.json
+ .claude/skills/measure-build/SKILL.md
```

```check
python3 -m unittest discover -s Platform/Metrics -p 'test_*.py'
bash -n scripts/measure-build.sh
python3 -c "import json; json.load(open('metrics/baseline.json'))"
```

## Acceptance criteria

**cloud**: headings; manifest and checks (the tool's unit tests run on Linux); skill listed.
**mac**: `scripts/measure-build.sh` produces the numbers in the prose.

## Out of scope

Any optimization (Ch 2–4).
