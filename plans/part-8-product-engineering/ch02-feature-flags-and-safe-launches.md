# Chapter 2 Plan — Feature Flags & Safe Launches

*Every launch needs an undo.*

Read the series and Part VIII conventions first. Prerequisite: `ch01-product-analytics-and-typed-events.md`.

## Goal

Decouple deploying code from exposing it. Extend Part I's `FeatureFlag` with an owner, a scope
(device / user / session), a mandatory expiry, and a remote source with a kill switch, so that a
bad launch is undone in minutes without App Review. Mint `add-feature-flag`.

## Prose tasks — `part-8-product-engineering/02-feature-flags-and-safe-launches.md`

- **The pain**: track-preview autoplay ships to 100% of users. Opening a track's detail screen now
  plays its 30-second preview (the API's `previewUrl`, via `AVPlayer`), including on a silent
  train, at full volume, for some of them. The fix is a one-line change that waits two days for App Review, while 1-star
  reviews pile up.
- **The fix**: `FeatureFlag` cases carry metadata (owner, `expires`, default, scope);
  `FeatureFlagProvider` layers local defaults, a cached remote file (`RemoteFlagSource`, a bundled
  JSON in the chapter plus a fake), and debug overrides, with a documented precedence. Percentage
  rollout uses a stable hash of the user ID. The kill switch is an ordinary flag, evaluated at
  the point of use. Exposure events are tracked when the flagged UI actually renders.
- **Prove it**: precedence tests; scope tests (session flags don't leak across sessions); rollout
  stability (the same user always gets the same answer); a test that **fails after a flag's expiry
  date**. **The decision**: autoplay is killed remotely in the simulated incident, then relaunched at
  10%, with an exposure-versus-complaint comparison from the simulation.
- **Codify it**: Law 12; `add-feature-flag` (owner, expiry, and kill path, or no flag).
- **The scoreboard**: the autoplay row.
- **The trap**: two founders want two onboarding designs, and the flag can only say yes or no.

## Code tasks — `code/part-8-product-engineering/ch02-feature-flags-and-safe-launches`

```manifest
+ Sources/Features/Music/PreviewPlayer.swift
+ Sources/Services/RemoteFlagSource.swift
+ Sources/Resources/flags.json
+ Tests/MedleyTests/FeatureFlagPrecedenceTests.swift
+ Tests/MedleyTests/FeatureFlagExpiryTests.swift
+ .claude/skills/add-feature-flag/SKILL.md
```

```check
grep -q "expires" Sources/Services/FeatureFlagProvider.swift
python3 -c "import json; json.load(open('Sources/Resources/flags.json'))"
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; flipping the kill
switch in `flags.json` disables autoplay on next launch without a rebuild of feature code.

## Out of scope

Experiments and bucketing beyond percentage rollout (Ch 3).
