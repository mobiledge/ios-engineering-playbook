# Chapter 5 Plan — Quality Gates & Flake Control

*A noisy test suite is worse than no test suite.*

Read the series and Part III conventions first. Prerequisite: `ch04-ui-automation.md`.

## Goal

Turn the suites into a merge signal. Split PR-blocking checks from nightly ones with test plans,
detect and quarantine flaky tests with an owner and an expiry instead of retrying them, and run the
whole thing from one script that CI calls. Close Part III. Mint `quarantine-flaky-test`.

## Prose tasks — `part-3-quality-engineering/05-quality-gates-and-flake-control.md`

- **The pain**: the PR gate takes 38 minutes. Retries are enabled, so a test that fails one time
  in five "passes". That test was reporting a real race in `PodcastsViewModel`'s retry path, which
  ships. Engineers merge on red "because it's always red".
- **The fix**: `TestPlans/PR.xctestplan` (unit + contract + snapshot + audit, parallel) and
  `Nightly.xctestplan` (UI journeys, re-recorded contracts, repeated runs). `scripts/pr-gate.sh`
  is the single entry point. `scripts/detect-flakes.sh` runs a suite N times
  (`-test-iterations`, `-run-tests-until-failure`) and reports instability. Quarantine means the
  `.quarantined` tag, a row in `QUARANTINE.md` with owner, issue, and expiry, exclusion from the
  PR plan, and continued runs at night. A test past its expiry fails the gate. Then fix the race
  the retry was hiding.
- **Prove it**: before and after: PR gate time, flake rate over 50 runs, and the race caught
  deterministically by a new promise test.
- **Codify it**: Law 15; `quarantine-flaky-test`; a CI workflow file calling `pr-gate.sh` (the vendor
  goes in a sidebar).
- **The scoreboard**: every row filled in. This is the Part III closer.
- **The trap** (Part III's limits): gates measure what you decided to check. Point to Part VI
  (production failures no suite predicts) and Part VIII (whether the feature should exist at all).

## Code tasks — `code/part-3-quality-engineering/ch05-quality-gates-and-flake-control`

```manifest
+ TestPlans/PR.xctestplan
+ TestPlans/Nightly.xctestplan
+ scripts/pr-gate.sh
+ scripts/detect-flakes.sh
+ QUARANTINE.md
+ .github/workflows/pr-gate.yml
+ .claude/skills/quarantine-flaky-test/SKILL.md
```

```check
! grep -rn "retry-tests-on-failure\|-retry-tests" scripts .github
grep -q "expires\|Expiry" QUARANTINE.md
bash -n scripts/pr-gate.sh && bash -n scripts/detect-flakes.sh
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: `scripts/pr-gate.sh` passes and
reports its time; the scoreboard numbers in the prose match a real run.

## Out of scope

Build caching and test impact analysis (Part VII, which works on the modular graph).
