# Chapter 2 Plan — Schema Migrations & Data Recovery

*You never get to reset a user's database.*

Read the series and Part VI conventions first. Prerequisite: `ch01-offline-first-persistence-and-caching.md`.

## Goal

Evolve the store across simulated app versions without losing data. Use `VersionedSchema` and
`SchemaMigrationPlan` with lightweight and custom stages, test against exported v1/v2 store
fixtures, and recover from a corrupted store gracefully. Mint `migrate-schema`.

## Prose tasks — `part-6-reliability-engineering/02-schema-migrations-and-data-recovery.md`

- **The pain**: 1.3 adds `savedAt` and splits `artistName` into a relationship. The quick fix
  ("delete the store if it won't open") ships to beta and wipes testers' libraries. One tester had
  1,200 saved tracks.
- **The fix**: `MedleySchemaV1/V2/V3` and a migration plan (V1→V2 lightweight, adding `savedAt`
  with a default; V2→V3 custom, de-duplicating artists). Export real v1 and v2 store files as test
  fixtures. On corruption: move the file aside (never delete it), open a fresh store, re-import
  what can be read, and tell the user honestly.
- **Prove it**: migration tests open each fixture with the current schema and assert the exact
  records; a corrupted-file test asserts recovery and the quarantine file; the upgrade path replayed
  on the simulator.
- **Codify it**: Law 12; `migrate-schema` (every schema change ships with a fixture from the previous
  version).
- **The scoreboard**: "upgrade" and "corrupted store" survived.
- **The trap**: saves made offline disappear when the network returns, and a 503 storm makes it worse.

## Code tasks — `code/part-6-reliability-engineering/ch02-schema-migrations-and-data-recovery`

```manifest
+ Sources/Persistence/MedleySchemaV1.swift
+ Sources/Persistence/MedleySchemaV2.swift
+ Sources/Persistence/MedleySchemaV3.swift
+ Sources/Persistence/MedleyMigrationPlan.swift
+ Sources/Persistence/StoreRecovery.swift
+ Tests/MedleyTests/MigrationTests.swift
+ Tests/MedleyTests/StoreRecoveryTests.swift
+ .claude/skills/migrate-schema/SKILL.md
```

Store fixtures are added under `Tests/MedleyTests/Fixtures/stores/` (list them once exported).

```check
grep -q "SchemaMigrationPlan" Sources/Persistence/MedleyMigrationPlan.swift
! grep -rn "removeItem" Sources/Persistence | grep -v "quarantine\|moveItem"
test -d Tests/MedleyTests/Fixtures/stores
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: migration tests pass on real store
fixtures.

## Out of scope

Sync (Ch 3).
