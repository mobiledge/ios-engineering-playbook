# Chapter 2 Plan — Test Impact Analysis

*A change pays only for what it touches.*

Read the series and Part VII conventions first. Prerequisite: `ch01-engineering-metrics-and-build-anatomy.md`.

## Goal

Use Part II's dependency graph to compute, for each pull request, the packages it changed, every
package that depends on them, and therefore the test targets that must run. Run only those on PRs,
and keep a full nightly run as the safety net. Mint `run-affected-tests`.

## Prose tasks — `part-7-developer-platform-engineering/02-test-impact-analysis.md`

- **The pain**: a one-line DesignSystem color tweak and a typo fix in `FeatureLibrary` both run
  every test target, 1,400 tests and 19 minutes. Engineers batch changes to avoid the wait, which
  makes reviews worse.
- **The fix**: `Platform/Affected/affected.py` maps changed paths → owning package → reverse
  dependency closure → test targets, with app-level files (project spec, `Package.resolved`,
  CI config) forcing a full run. Explain why the compiler-enforced graph from Part II is what makes
  this sound, when a folder-based monolith would make it a guess. The nightly run includes
  everything.
- **Prove it**: unit tests for the closure on a fixture graph (a leaf change, a root change, a
  project-file change → all); a week of PRs replayed through the tool, average targets and minutes
  before and after; one deliberate cross-package break caught by the closure.
- **Codify it**: `run-affected-tests`; the law that a full run is mandatory nightly and on any
  graph change.
- **The scoreboard**: tests per PR and PR signal time.
- **The trap**: affected targets still *compile* from scratch on every runner.

## Code tasks — `code/part-7-developer-platform-engineering/ch02-test-impact-analysis`

```manifest
+ Platform/Affected/affected.py
+ Platform/Affected/test_affected.py
+ Platform/Affected/fixtures/graph.json
+ scripts/affected-tests.sh
+ .claude/skills/run-affected-tests/SKILL.md
```

```check
python3 -m unittest discover -s Platform/Affected -p 'test_*.py'
bash -n scripts/affected-tests.sh
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: the script selects and runs the
right targets for three sample diffs described in the prose.

## Out of scope

Caching (Ch 3).
