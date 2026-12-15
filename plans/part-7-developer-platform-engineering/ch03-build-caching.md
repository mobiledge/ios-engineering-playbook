# Chapter 3 Plan — Build Caching

*Repeated work should happen once.*

Read the series and Part VII conventions first. Prerequisite: `ch02-test-impact-analysis.md`.

## Goal

Stop recompiling unchanged targets across CI runners and laptops. Make the build cacheable
(deterministic inputs, stable paths, pinned toolchain), then share compiled artifacts: resolved
packages and derived data keyed by inputs, and prebuilt binaries for the stable leaf packages.
Mint `make-build-cacheable`.

## Prose tasks — `part-7-developer-platform-engineering/03-build-caching.md`

- **The pain**: every runner and every laptop compiles `Domain`, `DesignSystem`, and
  `Infrastructure` from scratch many times a day. Show the compile-hours per day from Ch 1's data.
- **The fix**, cheapest first: (1) cacheability: the pinned Xcode (`.xcode-version`, from Part I), committed
  `Package.resolved`, no absolute paths or timestamps baked into outputs, `-debug-prefix-map`;
  (2) CI caches for SwiftPM checkouts and derived data, keyed by a hash of the toolchain,
  resolved packages, and the project spec; (3) prebuilt XCFrameworks for leaf packages that change
  rarely, produced by a script, with a source fallback; (4) Xcode's own compilation-caching
  features. **Verify what the current Xcode actually supports before writing about it**, and put
  any remote-cache vendor in a sidebar. Be explicit about cache poisoning and invalidation.
- **Prove it**: cold versus warm CI timings across 10 runs; hit rate; a deliberate toolchain bump
  invalidates correctly (no stale binary used).
- **Codify it**: `make-build-cacheable`.
- **The scoreboard**: clean and incremental builds, cache hit rate.
- **The trap**: the build is fast, and the release is still one person's four-hour afternoon.

## Code tasks — `code/part-7-developer-platform-engineering/ch03-build-caching`

```manifest
+ Platform/Cache/cache_key.py
+ Platform/Cache/test_cache_key.py
+ scripts/build-xcframeworks.sh
+ .claude/skills/make-build-cacheable/SKILL.md
```

CI workflow files are modified to use the keys, and `.xcode-version` (inherited from Part I Ch 7)
becomes part of every key. List the `~` lines once final.

```check
python3 -m unittest discover -s Platform/Cache -p 'test_*.py'
bash -n scripts/build-xcframeworks.sh
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: warm builds measurably faster
than cold, with the numbers in the prose.

## Out of scope

Releases (Ch 4).
