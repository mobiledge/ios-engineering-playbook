# Chapter 5 Plan — Platform Engineering & Incremental Migrations

*Your engineers are users too — and big rewrites fail on the calendar.*

Read the series and Part VII conventions first. Prerequisite: `ch04-continuous-delivery-and-phased-rollouts.md`.

## Goal

Package everything into a paved road: templates for new feature packages, lint gates that encode
the architecture rules, the skill library as an internal product, and strangler-fig tooling for
incremental migrations. Close Part VII. Mint `plan-strangler-migration`.

## Prose tasks — `part-7-developer-platform-engineering/05-platform-engineering-and-incremental-migrations.md`

- **The pain**: a new squad takes three weeks to add `FeaturePlaylists`, copying an old package and
  its mistakes. Meanwhile "rewrite networking to v2" has spent four months on a branch that can't
  merge.
- **The fix**: `scripts/new-feature.sh` generates a feature package (Interface/Logic/UI, demo app,
  tests, `CLAUDE.md` entry) from `Platform/Templates/`; a dependency-rule lint
  (`Platform/Lint/dependency_rules.py`) reads every `Package.swift` and fails on forbidden edges,
  turning Part II's laws into a CI gate; the skill library from Part I onward is curated into
  `Platform/skills/` with owners and a changelog; strangler-fig migration: a facade with the old
  and new implementations behind it, a flag per call site, and `Platform/Migrations/progress.py`
  reporting call sites migrated, so networking v2 lands one screen at a time.
- **Prove it**: the template generates a package that builds and passes its tests (Mac tier);
  lint tests on fixture manifests (an allowed edge, a forbidden edge); the migration progress report
  over two real call sites migrated in the chapter; time-to-first-PR for a new package, before and
  after.
- **Codify it**: `plan-strangler-migration`; the platform's own `CLAUDE.md` section.
- **The scoreboard**: every row. This is the Part VII closer.
- **The trap** (Part VII's limits): **velocity is wasted on the wrong destination.** A fast
  pipeline ships the wrong feature faster. Point to Part VIII.

## Code tasks — `code/part-7-developer-platform-engineering/ch05-platform-engineering-and-incremental-migrations`

```manifest
+ Platform/Templates/FeaturePackage/README.md
+ Platform/Lint/dependency_rules.py
+ Platform/Lint/test_dependency_rules.py
+ Platform/Migrations/progress.py
+ Platform/Migrations/test_progress.py
+ Platform/skills/README.md
+ scripts/new-feature.sh
+ .claude/skills/plan-strangler-migration/SKILL.md
```

Template files under `Platform/Templates/FeaturePackage/` are added (list them once final).

```check
python3 -m unittest discover -s Platform/Lint -p 'test_*.py'
python3 -m unittest discover -s Platform/Migrations -p 'test_*.py'
bash -n scripts/new-feature.sh
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: a generated package builds and
tests green; the lint gate fails on a planted forbidden edge.

## Out of scope

Product analytics, flags, and experiments (Part VIII).
