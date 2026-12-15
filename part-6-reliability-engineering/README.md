# Part VI · Reliability Engineering

**Starts from** `code/part-1-end` + a local fault-injection server · **End state:** Offline-first, skew-safe, observable client

Keeps Medley usable across offline gaps, schema upgrades, old binaries, and production failures. Every chapter survives a failure scenario that a local fault-injection server makes reproducible.

This is **Part VI** of an eight-part book that follows one company, Medley. For the whole arc, see
the [Series Roadmap](../SERIES-ROADMAP.md).

> **Not written yet.** Chapter titles link here as each chapter lands. The execution plans are in
> [`plans/part-6-reliability-engineering/`](../plans/part-6-reliability-engineering/).

## Chapters in this part

1. **Offline-First Persistence & Caching** — *Render from disk first; treat the network as a sync channel.*
2. **Schema Migrations & Data Recovery** — *You never get to reset a user's database.*
3. **Network Resilience & Optimistic UI** — *User intent must survive a subway tunnel.*
4. **Client Version Skew & Compatibility** — *Today's backend serves last year's binary.*
5. **Observability & Crash Diagnostics** — *Production must be able to explain itself before the 1-star review arrives.*
