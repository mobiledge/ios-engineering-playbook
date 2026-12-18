# Part VI · Reliability & Observability

*What production won't explain, one-star reviews will.*

**Format:** Standalone labs (`starter/` → `final/`) · **End state:** Offline-first, skew-safe, observable client

Keeps iOS apps usable across offline gaps, schema upgrades, old binaries, and production failures. Each chapter is an isolated lab app (plus a zero-dependency local Python fault server where needed) that reproduces a failure mode (`starter/`) and survives it (`final/`).

This is **Part VI** of an eight-part book. For all eight disciplines, see
the [series overview](../README.md).

> **Not written yet.** Chapter titles link here as each chapter lands.

## Chapters in this part

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part VI · Reliability &amp; Observability</b>
├── 01 · Offline-First Persistence &amp; Caching     — <em>Render from disk first; treat the network as a sync channel.</em> (planned)
├── 02 · Schema Migrations &amp; Data Recovery       — <em>You never get to reset a user's database.</em> (planned)
├── 03 · Network Resilience &amp; Optimistic UI      — <em>User intent must survive a subway tunnel.</em> (planned)
├── 04 · Client Version Skew &amp; Compatibility     — <em>Today's backend serves last year's binary.</em> (planned)
└── 05 · Observability &amp; Crash Diagnostics       — <em>Production must be able to explain itself before the 1-star review arrives.</em> (planned)
</pre>
