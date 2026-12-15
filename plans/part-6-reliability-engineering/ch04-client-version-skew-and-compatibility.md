# Chapter 4 Plan — Client Version Skew & Compatibility

*Today's backend serves last year's binary.*

Read the series and Part VI conventions first. Prerequisite: `ch03-network-resilience-and-optimistic-ui.md`.

## Goal

Keep old binaries working against a changing backend, and new binaries working on old OS
versions. Forward-compatible decoding, additive-contract tests against "future" fixtures, a
server-driven minimum version, and `#available` shims isolated in one folder. Mint
`evolve-api-contract`.

## Prose tasks — `part-6-reliability-engineering/04-client-version-skew-and-compatibility.md`

- **The pain**: the API starts returning `kind: "audiobook"` items. Every installed 1.x build
  throws on the whole response, and you can't hotfix a binary already on a phone. 18% of users are
  still on 1.1 three months later.
- **The fix**: `MediaKind` with `.unknown(String)`; per-item failure isolation (skip and log, never
  fail the page); additive-only contract rules for the client (never require a new field; default
  new optionals); "future" fixtures (`schema: v2` from the fault server) the current client must
  survive; `GET /config` returning `minimumSupportedVersion`, and a blocking upgrade prompt that
  can't crash-loop; `Sources/Compatibility/` as the only place `#available` appears.
- **Prove it**: decoding tests against future fixtures; a min-version test (above, equal, below,
  malformed config → don't block); a grep that `#available` appears only in `Compatibility/`.
- **Codify it**: Law 14; `evolve-api-contract`.
- **The scoreboard**: "new field / enum case" and "forced upgrade" survived.
- **The trap**: "it froze and then closed", and the team has no idea where.

## Code tasks — `code/part-6-reliability-engineering/ch04-client-version-skew-and-compatibility`

```manifest
+ Sources/Models/MediaKind.swift
+ Sources/Compatibility/README.md
+ Sources/App/MinimumVersionGate.swift
+ Tests/MedleyTests/ForwardCompatibilityTests.swift
+ Tests/MedleyTests/MinimumVersionGateTests.swift
+ Tests/MedleyTests/Fixtures/search_response_future_v2.json
+ .claude/skills/evolve-api-contract/SKILL.md
```

```check
grep -q "unknown(String)" Sources/Models/MediaKind.swift
test -z "$(grep -rln '#available' Sources | grep -v '^Sources/Compatibility/')"
grep -q "/config" Tools/FaultServer/server.py
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; the fault server's
`min_version` fault shows the prompt.

## Out of scope

MetricKit and crash reporting (Ch 5).
