# Chapter 4 Plan — Decision Records & Pruning

*A decision without a record repeats itself, and dead flags rot faster than new features.*

Read the series and Part VIII conventions first. Prerequisite: `ch03-experimentation-and-ab-testing.md`.

## Goal

Record every product and architectural bet in a lightweight decision record, and run a recurring
pruning sweep that finds expired flags, finished experiments, unused events, and the dead code
behind them, and removes them. Close Part VIII and the series. Mint `record-decision`.

## Prose tasks — `part-8-product-engineering/04-decision-records-and-pruning.md`

- **The pain**: the onboarding-tour debate restarts with a new hire, and nobody can find why it
  lost. Meanwhile 23 flags exist, 9 past their expiry, and two of those guard code paths nobody
  can reach. One of them breaks a refactor.
- **The fix**: `decisions/NNNN-<slug>.md` records (context, options, decision, evidence link, review
  date), backfilled for the three decisions in this part. `scripts/prune-sweep.sh` lists flags
  past expiry, experiments past their horizon, events with no consumer in `analytics/QUESTIONS.md`,
  and the code they guard. The sweep runs monthly, and its output becomes a pull request. Delete the
  9 dead flags on camera, with their code.
- **Prove it**: tests that fail when a flag is past expiry or an experiment past its horizon (from
  Ch 2 and 3, now enforced); the sweep run before and after; lines deleted. **The decision**:
  retire the tour permanently, recorded.
- **Codify it**: Law 14; `record-decision`.
- **The scoreboard**: every row, linked to its record. This is the Part VIII closer.
- **The trap** (the series closer, Part VIII's limits): **when not to measure**. Goodhart's law;
  decisions that are taste, not data; and the full arc, from the ledger and the modules to the
  gates, budgets, threat register, and decision records, shown as one system.

## Code tasks — `code/part-8-product-engineering/ch04-decision-records-and-pruning`

```manifest
+ decisions/README.md
+ decisions/TEMPLATE.md
+ decisions/0001-library-stays.md
+ decisions/0002-autoplay-kill-and-relaunch.md
+ decisions/0003-onboarding-straight-to-search.md
+ scripts/prune-sweep.sh
+ .claude/skills/record-decision/SKILL.md
```

```check
bash -n scripts/prune-sweep.sh
test "$(ls decisions/0*.md | wc -l)" -ge 3
```

Adjust the record slugs to the decisions the seeded simulations actually produced in Ch 1–3.

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the sweep reports
zero expired items after the deletions.

## Out of scope

Nothing beyond this part. This is the last chapter of the series.
