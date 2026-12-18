# Part VIII Conventions — Product Engineering

Read `plans/00-series-conventions.md` first. This file beats a chapter plan on any conflict.

## The design in one paragraph

Each chapter in Part VIII is a **standalone, self-contained iOS lab app** (`starter/` → `final/`)
that closes the product feedback loop: typed analytics events, scoped feature flags with expiry,
deterministic A/B bucketing with guardrails, and decision records with automated pruning sweeps.
The hero is the feedback loop, not any vendor.

## Machine-readable settings

```verify
standalone=true
headings=Where we are|The pain|The fix|Prove it|Codify it|The scoreboard|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=
struck_min=none
banned=Package\.swift|Packages/|Repository|UseCase|Analytics\.shared
```

## Where the data comes from

There's no real user base, so the part is honest about it. Events go through
`AnalyticsSink` implementations: a console sink, a JSON-lines file sink for local inspection, and
a fake for tests. Every "data" the prose decides from comes from a **simulated cohort** generated
by `Tools/Cohorts/simulate.py` (Python 3 stdlib, seeded and deterministic), with the simulation's
assumptions stated in the chapter. Never present simulated numbers as real ones. Analytics vendors
appear only in tool sidebars.

## The scoreboard: decisions made from data

| # | Question | Metric / experiment | Decision | Record |
|---|---|---|---|---|
| … | "Does Library drive retention?" | D7 retention by Library usage | … | `decisions/0001-….md` |

Each chapter adds at least one row; Ch 4 links every row to its decision record.

## Chapter list

| # | Slug | Title | Law | Inciting beat |
|---|---|---|---|---|
| 1 | `product-analytics-and-typed-events` | Product Analytics & Typed Events | *Every important question needs an answer before it is asked.* | The investor's retention question; 40 string events, three spellings of "search" |
| 2 | `feature-flags-and-safe-launches` | Feature Flags & Safe Launches | *Every launch needs an undo.* | Track-preview autoplay ships to everyone, misbehaves, and the fix needs App Review |
| 3 | `experimentation-and-ab-testing` | Experimentation & A/B Testing | *Opinions are hypotheses until tested.* | Two founders, two onboarding designs, one argument |
| 4 | `decision-records-and-pruning` | Decision Records & Pruning | *A decision without a record repeats itself, and dead flags rot faster than new features.* | The autoplay debate happens again; 23 flags, 9 of them dead |

## Naming additions

| Concept | Canonical |
|---|---|
| Events | `AnalyticsEvent` enum with associated values (Ch 1) replacing the string API; `AnalyticsSink` protocol |
| Event catalog | `analytics/events.md`, generated from `AnalyticsEvent` and checked by a test |
| Flags | Part I's `FeatureFlag` + `FeatureFlagProvider`, extended in Ch 2 with owner, scope, `expires`, and a remote source (`RemoteFlagSource`, backed by a bundled JSON file and a fake) |
| Identity | `InstallationID` (Ch 1): an anonymous, per-install UUID. Part VIII has no accounts |
| Experiments | `Experiment` (key, variants, salt, guardrails), `Bucketing` (deterministic hash) |
| Records | `decisions/NNNN-<slug>.md` (lightweight ADR), `scripts/prune-sweep.sh` |

## Laws and skills

`CLAUDE.md` continues from Part I: Laws 11–14. Skills: `add-analytics-event`, `add-feature-flag`,
`run-experiment`, `record-decision`.
