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

### Part IV: one concept per chapter

Part IV chapters follow three extra rules so that any one can be picked up on its own:

1. **Only the concept differs.** `starter/` is correct everywhere except for the one mistake the
   chapter teaches. If `diff -r starter final` shows a second concept, split the chapter.
2. **Nothing is shared.** Each chapter has its own app name, bundle ID, tests, and local server (if
   it needs one). Duplicate small helpers rather than reaching into another chapter.
3. **Each README stands alone.** It explains its own threat or failure, with no references to other
   chapters and no next-chapter seam. Chapter numbers are shelf order, not prerequisites.

## Chapter Structure

Follow the **narrative arc**, not a rigid set of headings. Pick headings that fit the chapter and
read naturally.

**Required in every chapter:**

1. **Title & law** — `# <Technical Concept>` with the italic engineering law directly underneath
   (usable as a standalone code-review guideline).
2. **Concrete failure first** — reproduce the real problem or incident before introducing any fix
   (never lead with a tool or pattern).
3. **The fix** — concept and implementation in the order built.
4. **Honest proof** — automated tests, reproductions, traces, or real-device steps. **Never fake a
   test or invent a measurement**; state Simulator limits plainly.
5. **Trade-offs & limits** — what the fix costs, complicates, or still leaves open.
6. **Hands-on** — runnable commands (`diff -r`, `make test`) and 2–3 exercises.

**Optional sections (include only when they earn their place):**

- **Context / starting state** — useful in progressive Parts I–II; standalone labs can open
  straight into the failure.
- **Codify it** — project law in `AGENTS.md` and/or a portable skill in
  `.agents/skills/<name>/SKILL.md` when the chapter yields a crisp, enforceable guardrail.
- **Scoreboard / ledger** — useful for progressive tracks or threat-model overviews, not required
  as boilerplate inside standalone labs.
- **Next-chapter seam** — include when there is a real causal boundary to the next chapter, not a
  forced segue. Never in Part IV.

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
- **Portable skills:** `.agents/skills/<name>/SKILL.md` uses YAML frontmatter (`name`, `description`)
  plus `## Best practices` and `## Acceptance checks`, with zero app-specific names or file paths.

## Commit Attribution

When an AI assistant authors or substantially co-authors a commit, include a `Co-Authored-By:`
trailer so attribution is clear in git history and GitHub:

- Gemini: `Co-Authored-By: Gemini <176961590+gemini-code-assist[bot]@users.noreply.github.com>`
- Claude: `Co-Authored-By: Claude <noreply@anthropic.com>`
