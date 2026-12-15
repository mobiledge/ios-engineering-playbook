# Chapter 4 Plan — Continuous Delivery & Phased Rollouts

*Anything shipped more than once must ship itself — and halt itself.*

Read the series and Part VII conventions first. Prerequisite: `ch03-build-caching.md`.

## Goal

A release pipeline that runs from a tag: versioning, code signing with an App Store Connect API
key, archive and export, TestFlight distribution, and a phased App Store rollout that **halts
itself** on objective criteria (crash rate, hang rate from MetricKit/crash exports). Mint `ship-release`.

## Prose tasks — `part-7-developer-platform-engineering/04-continuous-delivery-and-phased-rollouts.md`

- **The pain**: release day is one engineer, one laptop holding the signing certificate, and four
  hours. Last month's build reached 100% of users with a launch crash on iOS 17, because nobody was
  watching the phased-release numbers on a Saturday.
- **The fix**: versioning from the tag; signing with an App Store Connect API key in CI secrets
  (manual signing in xcconfig for release; nothing on a laptop); `xcodebuild archive` +
  `-exportArchive` with a committed `ExportOptions.plist`; upload; TestFlight groups; phased
  release via the App Store Connect API. `Platform/Release/halt_check.py` reads crash and hang rates
  from an exported metrics JSON, compares them with thresholds in `release-criteria.json`, and pauses
  the phased release, with a dry-run mode. Fastlane and others go in a tool sidebar.
- **Prove it**: unit tests for the halt decision (healthy, crash spike, missing data → halt, not
  proceed); a dry run of the whole pipeline on a tag; lead time before and after.
- **Codify it**: `ship-release`; the law that a human may stop a release but never needs to start one.
- **The scoreboard**: release lead time.
- **The trap**: every new squad still hand-builds a feature package, and the networking migration is
  in month four.

## Code tasks — `code/part-7-developer-platform-engineering/ch04-continuous-delivery-and-phased-rollouts`

```manifest
+ Platform/Release/halt_check.py
+ Platform/Release/test_halt_check.py
+ Platform/Release/release-criteria.json
+ Platform/Release/ExportOptions.plist
+ scripts/release.sh
+ .github/workflows/release.yml
+ .claude/skills/ship-release/SKILL.md
```

```check
python3 -m unittest discover -s Platform/Release -p 'test_*.py'
bash -n scripts/release.sh
! grep -rn "BEGIN PRIVATE KEY\|\.p12" Platform scripts .github
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: `scripts/release.sh --dry-run`
archives and exports locally.

## Out of scope

Feature flags as a release tool (Part VIII).
