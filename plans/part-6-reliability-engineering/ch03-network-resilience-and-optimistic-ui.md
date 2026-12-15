# Chapter 3 Plan — Network Resilience & Optimistic UI

*User intent must survive a subway tunnel.*

Read the series and Part VI conventions first. Prerequisite: `ch02-schema-migrations-and-data-recovery.md`.

## Goal

Library edits sync to the fault server's `/library`. Make that sync survive bad networks:
bounded retries with jitter (and only for what's safe to retry), a persisted, idempotent mutation
queue, optimistic UI with honest rollback, and graceful degradation when upstream fails. Mint
`add-resilient-call`.

## Prose tasks — `part-6-reliability-engineering/03-network-resilience-and-optimistic-ui.md`

- **The pain**: Library sync arrives (a server-side copy of saves). Offline saves vanish; a flaky
  connection saves the same track three times; during a 10-minute upstream 503, every client
  retries every second in lockstep, and the outage lasts longer because of it.
- **The fix**: `RetryPolicy` (exponential backoff, full jitter, a cap, retry only on transient
  errors and idempotent requests, honouring `Retry-After`); `MutationQueue` persisted in the store,
  each mutation carrying an idempotency key the server de-duplicates on; optimistic UI (the
  save shows immediately; rollback only on a permanent rejection, with a message); degradation (search
  falls back to the cache with a banner; no retry storm).
- **Prove it**: retry tests with a controllable clock (delays bounded and jittered; no retry on
  4xx); a queue test that survives a restart and drains exactly once; fault-server scripts:
  drop mid-mutation → one record; 503 storm → request rate stays under the cap.
- **Codify it**: Law 13; `add-resilient-call`.
- **The scoreboard**: "subway save" and "upstream 503" survived.
- **The trap**: the API adds a new `kind`, and every 1.x build in the field fails to decode search.

## Code tasks — `code/part-6-reliability-engineering/ch03-network-resilience-and-optimistic-ui`

```manifest
+ Sources/Networking/RetryPolicy.swift
+ Sources/Networking/LibrarySyncClient.swift
+ Sources/Persistence/MutationQueue.swift
+ Tests/MedleyTests/RetryPolicyTests.swift
+ Tests/MedleyTests/MutationQueueTests.swift
+ .claude/skills/add-resilient-call/SKILL.md
```

```check
grep -qi "jitter" Sources/Networking/RetryPolicy.swift
grep -qi "idempotency" Sources/Persistence/MutationQueue.swift
grep -q "/library" Tools/FaultServer/server.py
! grep -rn "Task.sleep(for: .seconds(1))" Sources
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the fault-server
scenarios behave as the prose claims.

## Out of scope

Version skew (Ch 4), MetricKit (Ch 5).
