# Series Conventions: Shared Reference for Every Part

Read this first, then your part's `plans/<part>/00-conventions.md`, then the chapter plan. On any
conflict the more specific file wins: **chapter plan < part conventions < this file** only for
the rules marked *(series law)* below. Everything else, the part conventions may override.

## The series in one paragraph

*The iOS Engineering Playbook* follows one company, **Medley**, a media-discovery startup, and one
iOS app built on Apple's keyless iTunes Search API. **Part I** builds the app from a one-file
prototype into an accessible, tested MVVM-C monolith. That end state is frozen as the **shared
baseline** `code/part-1-end/`. Six of the remaining seven parts each start from that same baseline
and teach one engineering discipline. **Part VII** starts from Part II's modular end state,
`code/part-2-end/`, because it needs a SwiftPM target graph.

```text
Part I · Application Engineering  [Shared Monolith Baseline: code/part-1-end]
├── Part II  · Software Architecture  [Modular Baseline: code/part-2-end]
│   └── Part VII · Developer Platform Engineering  (needs SwiftPM target graph)
├── Part III · Quality Engineering
├── Part IV  · Security Engineering                (+ local mock auth server)
├── Part V   · Performance Engineering
├── Part VI  · Reliability Engineering             (+ local fault-injection server)
└── Part VIII · Product Engineering
```

## Parts, folders, and baselines

| Part | Discipline | Folder slug (`<part>`) | Starts from | Chapters | End state |
|---|---|---|---|---|---|
| I | Application Engineering | `part-1-application-engineering` | scratch | 7 | Accessible, tested MVVM-C monolith → promoted to `code/part-1-end` |
| II | Software Architecture | `part-2-software-architecture` | `part-1-end` | 8 | Compiler-enforced SwiftPM modules → promoted to `code/part-2-end` |
| III | Quality Engineering | `part-3-quality-engineering` | `part-1-end` | 5 | Automated unit, contract, snapshot & UI gates |
| IV | Security Engineering | `part-4-security-engineering` | `part-1-end` | 5 | Hardened auth, Keychain, attestation & privacy |
| V | Performance Engineering | `part-5-performance-engineering` | `part-1-end` | 5 | Profiled launch, frame, memory & energy budgets |
| VI | Reliability Engineering | `part-6-reliability-engineering` | `part-1-end` | 5 | Offline-first, skew-safe, observable client |
| VII | Developer Platform Engineering | `part-7-developer-platform-engineering` | `part-2-end` | 5 | Fast, cached, automated build & release pipeline |
| VIII | Product Engineering | `part-8-product-engineering` | `part-1-end` | 4 | Typed analytics, flags, experiments & records |

Every part has the same three homes:

- prose: `<part>/NN-<slug>.md`, plus `<part>/README.md` (the part's table of contents)
- code: `code/<part>/chNN-<slug>/`, the runnable end state of chapter NN
- plans: `plans/<part>/00-conventions.md` and `plans/<part>/chNN-<slug>.md`

`<slug>` is identical in all three places, and the plan file name is the source of truth for it.

### Baselines *(series law)*

- `code/part-1-end/` is a **verbatim copy** of Part I's final chapter folder, made by
  `./scripts/promote-baseline.sh part-1-application-engineering` once that chapter is cloud-green.
  `code/part-2-end/` is made the same way from Part II's final chapter.
- A baseline is **read-only**. No part edits it. If a dependent part needs a change in the baseline,
  that change belongs in Part I (or Part II), followed by a re-promotion. Write it up as a
  `BLOCKED:` note in your report; don't patch around it.
- The first chapter of every dependent part is seeded by copying its baseline, and its continuity is
  checked against that baseline exactly as chapter N is checked against chapter N−1.

### The parts are parallel timelines, not sequels *(series law)*

Parts III, IV, V, VI, and VIII each open the morning after Part I ends: Medley is live on the App
Store, the team is a handful of engineers, and one discipline is about to hurt. They never depend
on each other's code. Prose may point across ("Part V measures this properly") but a chapter must
make complete sense to a reader who skipped every other dependent part. Part II follows the team
growing to twenty; Part VII follows that larger team's build and release machinery.

## The continuity contract *(series law)*

For every chapter N ≥ 2 within a part, and for chapter 1 of every part that has a baseline:

- `chNN`'s contents = the previous state (chapter N−1, or the baseline) + **exactly** the delta in
  the chapter plan's fenced `manifest` block. `diff -r` must show that delta and nothing else.
- The prose opens by restating the previous state before introducing new pain.
- No type, folder, skill, or convention appears without being introduced, or disappears without
  being retired on camera.

Manifest format: one path per line, relative to the code folder, prefixed `+` (added), `~`
(modified), or `-` (removed). No comments inside the block. Once a plan declares any `~` line, the
verifier enforces modifications exactly; until then it only lists them. A plan may also carry a
fenced `check` block: one shell command per line, run from the chapter's code folder, each of which
must exit 0.

## The chapter template *(series law)*

Every chapter in Parts I and III–VIII uses these nine headings, in this order, spelled exactly. Part
II keeps its own template (see its conventions).

1. `## Where we are` restates the previous state (the file tree, plus the part's ledger or
   scoreboard). Part I chapter 1 omits it, because nothing precedes it.
2. `## The pain` is a concrete, quantified incident from Medley's story, never a tool.
3. `## The fix` is the concept and the change, in the order actually performed. Part I calls this
   heading `## The extraction`.
4. `## Prove it` gives evidence the fix works: tests, traces, measurements. When the honest answer
   is "this can't be unit-tested", say so and show the real feedback tool instead. **A faked
   test is the worst failure available.**
5. `## Codify it` distills the standard into a **skill** (`.claude/skills/<name>/SKILL.md`) and a
   law in the chapter's `CLAUDE.md`, and, where the part calls for it, an automated gate (a script
   or a test that fails the build).
6. `## The ledger` (Part I) or `## The scoreboard` (Parts III–VIII) is the part's running table,
   updated by this chapter.
7. `## Is this worth it yet?` gives an honest cost and benefit at Medley's current size, including what
   the change cost.
8. `## The trap this leaves open` names the pain that opens the next chapter. The final chapter of
   a part points at the part's own limits instead.
9. `## Hands-on` links to the code folder, gives build, test, and diff commands, and two or three
   exercises.

Chapter titles follow the house style **[Technical Concept] — [Engineering Law]**. The law is
italic under the H1 and must read as a standalone code-review guideline.

## Skills *(series law)*

A skill is portable: best practices that hold in any Swift codebase, with no project names, files,
or history. The verifier rejects a skill that mentions `Medley` or a `` `Sources/`` / `` `Tests/``
path. The fixed shape:

```markdown
---
name: <kebab-case, matching the folder>
description: <when an assistant should reach for this skill: one or two lines>
---

# <name>

## Best practices
A numbered list, grouped under bold subheads where it helps. Each item is a rule plus its reason.

## Acceptance checks
Checks a person or a script can run to tell the job is finished.
```

The project-specific half lives in the chapter's `CLAUDE.md`: the laws, and under **Skills**, each
skill's one-line purpose plus the file in *this* codebase to copy. `CLAUDE.md` grows; it is never
rewritten wholesale. A dependent part's `CLAUDE.md` starts as the baseline's and adds its own laws
after Part I's.

## Code rules every part inherits *(series law)*

- **SwiftUI only.** `NavigationStack`, `TabView`, `@Observable`. No UIKit teaching
  (`UIViewController`, `pushViewController`); a UIKit API may appear only where SwiftUI has no
  equivalent, and the plan must say so.
- **Swift Testing** (`import Testing`, `@Test`, `#expect`) for unit tests, never `XCTestCase`.
  XCUITest (Part III) and `XCTMetric` performance tests (Part V) are the only exceptions, because
  Swift Testing has no equivalent.
- **No network in tests.** Unit tests stub at `URLProtocol` or a protocol fake. The local servers
  (below) serve the running app and integration suites run on the Mac tier, never unit tests.
- **Dependencies are handed in, never grabbed.** No `.shared` singletons of the app's own types.
- **Tools live in sidebars.** A vendor product (Firebase, Sentry, Fastlane, Tuist…) may be named
  only in a blockquote sidebar headed `> **Tool sidebar:**`, and the chapter's code must work without
  it. Apple's own frameworks and Xcode instruments are not vendors.
- **Deployment target iOS 17**, Swift 6 toolchain, Swift 5 language mode until Part V Ch 5 adopts
  Swift 6 mode. Don't adopt it earlier.

### Local servers (Parts IV and VI)

Where a part needs a backend, it ships one inside the chapter's code folder under `Tools/`, written
in **Python 3 with the standard library only**: no packages, no install step. It starts with
`python3 Tools/<Name>/server.py` and listens on `127.0.0.1`. The app reaches it only through a
build-configuration value, never a hard-coded URL in feature code. Unit tests never start it.

## Canonical names (all parts)

| Concept | Canonical | Banned everywhere |
|---|---|---|
| App target and module | `Medley` | `iTunesSearchApp`, `MedleyApp` as a target |
| Entry point | `MedleyApp` (`@main struct`) | — |
| Search contract | `SearchClient` protocol; `ITunesAPIClient` conforms | `NetworkManager`, `APIService` |
| Typed search error | `SearchError` | — |
| View models | `<Screen>ViewModel`, `@Observable` | `ObservableObject`, `…VM` |
| Screen state | one `ViewState` enum per view model | parallel `isLoading` / `hasError` booleans |
| Navigation | `AppCoordinator` (`@Observable`), `Destination` enum | `MainCoordinator`, `NavigationManager` |
| Services (Part I seams) | `Logger`, `AnalyticsTracker`, `FeatureFlagProvider` + `FeatureFlag`, `LibraryStore` | `.shared` singletons |
| Design system | `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `ArtworkView`, `Catalog` | — |

Each part's conventions extend this table, and may add its own banned names.

## Verification *(series law)*

```bash
./scripts/verify.sh --part <part> --tier cloud <NN>   # runs anywhere: structure, manifest, names, links, skills, Swift syntax
./scripts/verify.sh --part <part> --tier mac   <NN>   # adds build + test on a Mac with Xcode
```

The verifier reads each part's machine-readable settings from the fenced `verify` block in
`plans/<part>/00-conventions.md`: the baseline, the required headings, the ledger rule, and the
part's banned names. A chapter is **done** only when both tiers are green: `cloud` green →
`awaiting-mac`, `mac` green → `done`. Pipeline state lives in `.bookbot/<part>.json`, one file per
part, so parallel agents never edit the same file. See `BOOKBOT.md`.
