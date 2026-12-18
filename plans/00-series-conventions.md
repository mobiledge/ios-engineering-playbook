# Series Conventions: Shared Reference for Every Part

Read this first, then your part's `plans/<part>/00-conventions.md`, then the chapter plan. On any
conflict the more specific file wins: **chapter plan < part conventions < this file** only for
the rules marked *(series law)* below. Everything else, the part conventions may override.

## The series in one paragraph

*The iOS Engineering Playbook* is organized as **eight flat, independent engineering disciplines**.
There are **no cross-part code baselines** and no multi-level part hierarchy:

- **Parts I & II** are **progressive tracks** (`ch01` → `ch02` → …) within their own part, because
  building an app from scratch and modularizing a monolith are inherently cumulative refactors.
- **Parts III–VIII** are **standalone `starter/` → `final/` lab apps** per chapter. Every chapter
  starts with a quick-and-dirty implementation focused strictly on that chapter's topic, reproduces
  the problem, builds the fix, and proves it with automated tests.

## Parts and folders

| Part | Discipline | Folder slug (`<part>`) | Format | Chapters |
|---|---|---|---|---|
| I | Application Engineering | `part-1-application-engineering` | Progressive (`ch01` → `ch07`) | 7 |
| II | Software Architecture | `part-2-software-architecture` | Progressive (`ch01` → `ch08`) | 8 |
| III | Quality Engineering | `part-3-quality-engineering` | Standalone (`starter/` → `final/`) | 5 |
| IV | Security Engineering | `part-4-security-engineering` | Standalone (`starter/` → `final/`) | 5 |
| V | Performance Engineering | `part-5-performance-engineering` | Standalone (`starter/` → `final/`) | 5 |
| VI | Reliability Engineering | `part-6-reliability-engineering` | Standalone (`starter/` → `final/`) | 5 |
| VII | Developer Platform Engineering | `part-7-developer-platform-engineering` | Standalone (`starter/` → `final/`) | 5 |
| VIII | Product Engineering | `part-8-product-engineering` | Standalone (`starter/` → `final/`) | 4 |

Every part has the same three homes:

- prose: `<part>/NN-<slug>.md`, plus `<part>/README.md` (the part's table of contents)
- code: `code/<part>/chNN-<slug>/` (progressive snapshot in Parts I–II; `starter/` + `final/` in Parts III–VIII)
- plans: `plans/<part>/00-conventions.md` and `plans/<part>/chNN-<slug>.md`

`<slug>` is identical in all three places, and the plan file name is the source of truth for it.

### Independence *(series law)*

- No part depends on another part's code folder or build output.
- In progressive parts (I and II), `chNN` builds on `ch(N−1)` and `diff -r` between adjacent
  chapters shows exactly that chapter's delta.
- In standalone lab parts (III–VIII), each chapter is completely self-contained and readable in any
  order: `diff -r starter final` shows the exact fix for that chapter.

## The chapter template *(series law)*

Every chapter in Parts I and III–VIII uses these nine headings, in this order, spelled exactly. Part
II keeps its own template (see its conventions).

1. `## Where we are` restates the starting state (previous chapter in progressive parts, or the
   chapter's `starter/` → `final/` lab setup in standalone parts). Part I chapter 1 omits it.
2. `## The pain` is a concrete, quantified incident or failure mode, never a tool.
3. `## The fix` is the concept and the change, in the order actually performed. Part I calls this
   heading `## The extraction`.
4. `## Prove it` gives evidence the fix works: tests, reproductions, traces, or measurements. When
   the honest answer is "this can't be unit-tested" or "this requires a real device", say so and
   show the real procedure. **A faked test or invented measurement is the worst failure available.**
5. `## Codify it` distills the standard into a **skill** (`.claude/skills/<name>/SKILL.md`) and a
   law in `CLAUDE.md`, and where appropriate an automated gate.
6. `## The ledger` (Part I) or `## The scoreboard` (Parts III–VIII) is the part's running table,
   updated by this chapter.
7. `## Is this worth it yet?` gives an honest cost and trade-off check.
8. `## The trap this leaves open` names the next problem or the limit of this technique.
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

The project-specific half lives in `CLAUDE.md`: the laws and each skill's one-line purpose plus the
file in *that* codebase to copy.

## Code rules every part inherits *(series law)*

- **SwiftUI only.** `NavigationStack`, `TabView`, `@Observable`. No UIKit teaching
  (`UIViewController`, `pushViewController`); a UIKit API may appear only where SwiftUI has no
  equivalent, and the plan must say so.
- **Swift Testing** (`import Testing`, `@Test`, `#expect`) for unit tests, never `XCTestCase`.
  XCUITest (Part III) and `XCTMetric` performance tests (Part V) are the only exceptions, because
  Swift Testing has no equivalent.
- **No network in tests.** Unit tests stub at `URLProtocol` or a protocol fake. Local servers serve
  the running app and Mac-tier integration checks, never unit tests.
- **Dependencies are handed in, never grabbed.** No `.shared` singletons of the app's own types.
- **Tools live in sidebars.** A vendor product (Firebase, Sentry, Fastlane, Tuist…) may be named
  only in a blockquote sidebar headed `> **Tool sidebar:**`, and the chapter's code must work
  without it. Apple's own frameworks and Xcode instruments are not vendors.
- **Deployment target iOS 17**, Swift 6 toolchain, Swift 5 language mode until Part V Ch 5 adopts
  Swift 6 strict concurrency.

### Local servers

Where a chapter needs a backend, it ships one inside its code folder under `Tools/`, written in
**Python 3 with the standard library only**: no packages, no install step. It starts with
`python3 Tools/<Name>/server.py` and listens on `127.0.0.1`. The app reads the URL from a
build-configuration value (`Config/Debug.xcconfig`), never hard-coded in feature code.

## Verification *(series law)*

```bash
./scripts/verify.sh --part <part> --tier cloud <NN>   # runs anywhere: structure, manifest, names, links, skills, Swift syntax
./scripts/verify.sh --part <part> --tier mac   <NN>   # adds XcodeGen + xcodebuild build + test on iOS Simulator
```

The verifier reads each part's machine-readable settings from the fenced `verify` block in
`plans/<part>/00-conventions.md`: whether the part is `standalone=true`, the required headings,
the ledger rule, and the part's banned names.
