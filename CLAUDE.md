# The iOS Engineering Playbook — Authoring Conventions

One folder per chapter (`part-N-<discipline>/NN-<slug>/`) co-locating the chapter prose
(`README.md`) with its runnable XcodeGen SwiftUI project(s). Eight flat, independent peer parts
with no cross-part code baselines.

## Part Formats

- **Parts I & II (Progressive):** Each chapter folder holds `README.md` + `app/`, where `NN/app/`
  builds directly on `(N−1)/app/` so `diff -r` shows that chapter's exact refactor.
- **Parts III–VIII (Standalone labs):** Each chapter folder holds `README.md` + `starter/`
  (quick-and-dirty vulnerable/broken version) + `final/` (hardened solution + automated tests), so
  `diff -r starter final` shows the exact fix.

## Chapter Structure

Every chapter title follows **`[Technical Concept] — [Engineering Law]`** (italic law under the H1,
usable as a standalone code-review guideline). Use these nine headings in order (Part II keeps its
own 8-heading refactor template):

1. `## Where we are` — starting state (`starter/` → `final/` lab setup, or previous chapter).
2. `## The pain` — concrete, reproducible failure mode or incident (never lead with a tool).
3. `## The fix` (`## The extraction` in Part I) — concept and implementation in the order built.
4. `## Prove it` — tests, reproductions, traces, or real-device procedures. **Never fake a test or
   invent a measurement**; state Simulator limits honestly.
5. `## Codify it` — project law in `CLAUDE.md` + portable skill in `.claude/skills/<name>/SKILL.md`.
6. `## The scoreboard` (`## The ledger` in Part I) — running table updated by this chapter.
7. `## Is this worth it yet?` — honest costs and trade-offs.
8. `## The trap this leaves open` — next problem or boundary of this technique.
9. `## Hands-on` — `diff -r`, `make test`, and 2–3 exercises.

## Code & Skill Rules

- **Stack:** SwiftUI (`NavigationStack`, `TabView`, `@Observable`), iOS 17+, **Swift Testing**
  (`@Test`, `#expect`) for unit tests (`XCTestCase` only for XCUITest / `XCTMetric`), XcodeGen
  (`project.yml`) + `Config/{Base,Debug,Release}.xcconfig` + `Makefile` (`make bootstrap`,
  `make test`). Generated `*.xcodeproj` bundles are gitignored.
- **Dependencies:** Handed in via initializers — no `.shared` singletons of app types, no live
  network in unit tests (use `URLProtocol` stubs or protocol fakes).
- **Vendors in sidebars:** Name third-party products only inside `> **Tool sidebar:**` blockquotes;
  chapter code must run without them.
- **Local servers:** Where a chapter needs a backend, ship a zero-dependency Python 3 stdlib server
  under `Tools/` listening on `127.0.0.1`, configured via `Config/Debug.xcconfig`.
- **Portable skills:** `.claude/skills/<name>/SKILL.md` uses YAML frontmatter (`name`, `description`)
  plus `## Best practices` and `## Acceptance checks`, with zero app-specific names or file paths.

## Commit Attribution

When an AI assistant authors or substantially co-authors a commit, include a `Co-Authored-By:`
trailer so attribution is clear in git history and GitHub:

- Gemini: `Co-Authored-By: Gemini <176961590+gemini-code-assist[bot]@users.noreply.github.com>`
- Claude: `Co-Authored-By: Claude <noreply@anthropic.com>`
