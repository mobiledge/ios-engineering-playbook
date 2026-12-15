# TODO

## The eight-part restructure (2026-12-15)

The four-part, ten-chapter-Part-I plan was replaced by the eight-part blueprint in
`SERIES-ROADMAP.md`. The old state is tagged `archive/four-part-v1` (old Part I Ch 1–6 prose and
code, the four-part roadmap). Part I is being **rewritten from scratch** under the new plan.

- [x] Archive tag, folder restructure (8 parts), Part II renamed to `part-2-software-architecture`.
- [x] Series conventions, Part I conventions with the **part-1-end contract**, and plans for all 44
      chapters (Part II as a revision contract).
- [x] Multi-part tooling: `verify.sh --part`, per-part `.bookbot/<part>.json`, claims in
      `BOOKBOT.md`, `promote-baseline.sh`, `bookbot-status.sh`.
- [ ] **Part I, Ch 1–7** (everything else waits on `code/part-1-end`).
- [ ] Promote `code/part-1-end`, which unblocks Parts II, III, IV, V, VI, VIII in parallel.
- [ ] Part II revision onto `part-1-end`, then promote `code/part-2-end`, which unblocks Part VII.

## Decisions taken

- **No Hugo, no site.** Plain markdown read on GitHub, with one file per chapter and one runnable
  project per chapter.
- **Prose and code separate**, so `diff -r` between neighbouring code folders shows exactly one
  chapter's delta.
- **All agents commit to `main`**, one claimed part per agent, one state file per part.
- **Dependent parts are parallel timelines** from the same baseline. They never depend on each
  other's code.
- **Local servers are Python 3 standard library only** (Parts IV and VI).
- **Part I Ch 1–6 commit the `.xcodeproj`** (folder-synchronized groups, so adding a file needs no
  project edit), and Ch 7 replaces it with XcodeGen.
