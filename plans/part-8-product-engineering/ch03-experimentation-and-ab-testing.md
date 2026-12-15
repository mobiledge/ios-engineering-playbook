# Chapter 3 Plan — Experimentation & A/B Testing

*Opinions are hypotheses until tested.*

Read the series and Part VIII conventions first. Prerequisite: `ch02-feature-flags-and-safe-launches.md`.

## Goal

Turn an argument into an experiment: deterministic bucketing, exposure logged at render, a
primary metric decided in advance, guardrail metrics (crash rate, search latency), sample size
computed before launch, and a clean rollback path. Mint `run-experiment`.

## Prose tasks — `part-8-product-engineering/03-experimentation-and-ab-testing.md`

- **The pain**: two founders, two onboarding designs (a tour vs. straight to search), and a week of
  arguing. The first attempt ships both to alternating launches and "looks at the numbers daily".
  It peeks, declares a winner on day 3, and the winner was noise.
- **The fix**: build both variants (an `OnboardingTourView` on first launch vs. none), then `Experiment` (key, variants, salt, primary metric, guardrails); `Bucketing` by a
  stable hash of user ID + salt into 10,000 slots; exposure events only when the variant renders;
  `Tools/Experiments/sample_size.py` (two-proportion sample size, stdlib only) run **before**
  launch; a fixed horizon (no peeking) explained plainly; guardrails that auto-stop through the
  Ch 2 kill switch.
- **Prove it**: bucketing tests (deterministic, uniform within tolerance across 100k simulated
  IDs, independent across salts); exposure-only-on-render tests; the sample-size script tested
  against known values; the simulated experiment run to its horizon. **The decision**, with its
  confidence interval: straight-to-search wins, or neither does. Whichever the seeded simulation
  says, reported honestly.
- **Codify it**: Law 13; `run-experiment`.
- **The scoreboard**: the onboarding row.
- **The trap**: six months later the tour debate starts again, and 23 flags exist, 9 of them dead.

## Code tasks — `code/part-8-product-engineering/ch03-experimentation-and-ab-testing`

```manifest
+ Sources/Features/Onboarding/OnboardingTourView.swift
+ Sources/Services/Experiment.swift
+ Sources/Services/Bucketing.swift
+ Tools/Experiments/sample_size.py
+ Tools/Experiments/test_sample_size.py
+ Tests/MedleyTests/BucketingTests.swift
+ Tests/MedleyTests/ExposureTests.swift
+ .claude/skills/run-experiment/SKILL.md
```

```check
python3 -m unittest discover -s Tools/Experiments -p 'test_*.py'
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the simulated
experiment reproduces the prose's numbers.

## Out of scope

Decision records and pruning (Ch 4).
