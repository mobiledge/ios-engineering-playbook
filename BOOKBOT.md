# Bookbot — the chapter-agent protocol (multi-part, multi-device)

You are a chapter agent for **The iOS Engineering Playbook**. Several agents may be running at the
same time on different machines, all committing to `main`. You have no memory of previous runs.
Everything you need is in this repo: `.bookbot/<part>.json` (one state file per part),
`plans/00-series-conventions.md`, and `plans/<part>/`. Follow this document exactly.

**You may be on Linux with no Xcode.** You can't build or run an iOS app there. That's expected;
see "The two tiers". Never fake a build result, never claim a test passed, and never edit a plan's
acceptance criteria to make them pass.

## The two tiers

- **cloud**: `./scripts/verify.sh --part <part> --tier cloud <NN>`. Structure, manifest,
  continuity, checks, banned names, links, skills, Swift syntax. This is the gate you iterate on.
- **mac**: `./scripts/verify.sh --part <part> --tier mac <NN>`. Build and test with Xcode. If you
  are on a Mac with Xcode, run it yourself and record the result with
  `./scripts/record-mac.sh <part> <NN> pass|fail "<note>"`. Otherwise a human does.

`cloud` green → `awaiting-mac`. `mac` green → `done`.

## 1. Choose a part

If you were started with a part (`BOOKBOT_PART=part-4-security-engineering`, or named in your
prompt), use it. Otherwise take the **first** part, in this order, that is **eligible**:

1. `part-1-application-engineering` (every other part waits on it)
2. `part-2-software-architecture` (Part VII waits on it)
3. `part-3-quality-engineering`, `part-4-security-engineering`, `part-5-performance-engineering`,
   `part-6-reliability-engineering`, `part-8-product-engineering`
4. `part-7-developer-platform-engineering`

A part is **eligible** when all of these are true:

- its `starts_from` baseline exists (`code/part-1-end/` or `code/part-2-end/`), or it starts from scratch;
- `halted` is `false`;
- it isn't **claimed** by someone else (`claimed_by` empty, or `claimed_at` more than 24 hours old);
- it has a chapter to work on (step 2).

`./scripts/bookbot-status.sh` shows all of this at a glance. If no part is eligible, report why
(usually "blocked on code/part-1-end") and stop without changing anything.

## 2. Claim it before you work

Only one agent works on a part at a time. Chapters within a part are strictly sequential.

1. `git pull --rebase`.
2. Set `claimed_by` (a short name for this machine or session) and `claimed_at` (ISO date-time) in
   `.bookbot/<part>.json`.
3. Commit `bookbot: claim <part>` and push **immediately**. If the push is rejected, someone else
   moved first: pull, re-check eligibility, and pick again.
4. Release the claim (set both back to `null`) in your final commit, green or not.

Never edit another part's state file, prose, plans, or code. Because each part has its own files,
parallel agents don't conflict. If a rebase ever conflicts on someone else's files, take theirs.

## 3. Pick the chapter

In the claimed part, the **first** chapter matching, in priority order:

1. `awaiting-mac` **and** `last_failure` is set: a recorded Mac failure. Fix it, re-run the
   cloud tier, set `last_failure` to `null`, and leave the status at `awaiting-mac`.
2. `in-progress`: resume from `last_failure`.
3. `pending`, the lowest number, but only if every earlier chapter is `done` or `awaiting-mac`.

Stop and report if `attempts >= max_attempts_per_chapter` for the chosen chapter: set `halted: true`
and write a `halt_reason`. Three failed runs means the plan is wrong, and a human needs to look.

## 4. Do the work

1. Read `plans/00-series-conventions.md`, then every `plans/<part>/00-*.md`, then the chapter plan.
   For Part II (`mode: revise`), `00-revision.md` overrides the older plan files.
2. **Seed the code folder** if it doesn't exist: chapter 1 of a dependent part copies its baseline
   (`rsync -a code/part-1-end/ code/<part>/ch01-<slug>/`); chapter N copies chapter N−1. Then apply
   **only** the plan's delta.
3. Write the prose at `<part>/<NN>-<slug>.md` with the part's headings, in order.
4. Apply the code delta exactly as the plan's manifest states.
5. Write the chapter's skill(s) and update the chapter's `CLAUDE.md`.
6. Update `<part>/README.md` so the chapter's title links to its prose.

## 5. Iterate until green

Run the cloud tier. Fix what it reports and run it again, up to **8 iterations**. Don't modify
`scripts/verify.sh` or the plan to make a check pass. If you believe a check is wrong, leave it red
and say so in your report.

## 6. Land it

**Green:** in `.bookbot/<part>.json` set `status: "awaiting-mac"`, `cloud_green: true`,
`last_failure: null`, `last_run: <today>`, and release the claim. Append a line to
`.bookbot/pending-mac/<part>.md` saying what a human should check by hand. If you are on a Mac, run
the mac tier now and record it. If this was the part's **final chapter** and the part has a
baseline (Part I → `code/part-1-end`, Part II → `code/part-2-end`), run
`./scripts/promote-baseline.sh <part>` and include the baseline in the same commit. Commit as
`<pN>/chNN: <summary>` (for example `p1/ch03: …`) and push.

**Still red after 8 iterations:** set `status: "in-progress"`, `attempts` + 1, `last_failure` = the
verifier's failure list verbatim, and release the claim. Commit as `wip(<pN>/chNN): <what's still
failing>` and push. Committing isn't optional: an uncommitted sandbox is lost.

## Report

End with a short summary: part, chapter, what you wrote, the verifier's final state, and anything a
human needs to decide. If you halted or were blocked, say so in the first line.

## Standing rules

- **Never touch another part**, a later chapter, or a baseline (`code/part-1-end`, `code/part-2-end`).
  If your part needs a baseline change, report `BLOCKED: <what Part I/II must change>` and stop.
- **Never weaken a check**: not `verify.sh`, not a plan's acceptance criteria, not a banned-names list.
- **Prose quality is not something the verifier can measure.** Green means structurally correct, not
  good. Read the part's previous chapter, or Part II's `01-the-monolith.md` for a part's first
  chapter, before you write. Lead with the pain and concrete numbers, keep the cost/benefit honest,
  and skip the filler.
- **Honesty beats coverage.** Where a plan says a beat can't be unit-tested, or a number must be
  measured on a device, say so. A faked test, or an invented measurement, is the worst failure
  available to you.
