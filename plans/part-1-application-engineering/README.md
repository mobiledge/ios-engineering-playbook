# Part I Plans — How to Execute

One plan per chapter, executed strictly in order, each in its own session (or by the daily agent;
see `BOOKBOT.md`). Read `../00-series-conventions.md`, then `00-conventions.md`, then the chapter.

| # | Plan | Prose | Code |
|---|---|---|---|
| 1 | `ch01-the-prototype-and-domain-models.md` | `part-1-application-engineering/01-the-prototype-and-domain-models.md` | `code/part-1-application-engineering/ch01-the-prototype-and-domain-models` |
| 2 | `ch02-networking-and-contracts.md` | `…/02-networking-and-contracts.md` | `…/ch02-networking-and-contracts` |
| 3 | `ch03-views-and-view-models.md` | `…/03-views-and-view-models.md` | `…/ch03-views-and-view-models` |
| 4 | `ch04-coordinators-and-services.md` | `…/04-coordinators-and-services.md` | `…/ch04-coordinators-and-services` |
| 5 | `ch05-design-tokens-and-intentional-reuse.md` | `…/05-design-tokens-and-intentional-reuse.md` | `…/ch05-design-tokens-and-intentional-reuse` |
| 6 | `ch06-accessibility-and-localization.md` | `…/06-accessibility-and-localization.md` | `…/ch06-accessibility-and-localization` |
| 7 | `ch07-project-generation.md` | `…/07-project-generation.md` | `…/ch07-project-generation` → promoted to `code/part-1-end` |

Rules:

1. Seed chapter N's code folder by copying chapter N−1's (`rsync -a --exclude '*.xcodeproj/xcuserdata'`
   in Ch 2–6, so the committed project comes along), then apply only the plan's delta.
2. Iterate on `./scripts/verify.sh --part part-1-application-engineering --tier cloud <NN>` until it
   is green. Never edit the verifier or the plan to make a check pass.
3. Commit as `p1/chNN: <summary>`.
4. After Ch 7 is green, promote the baseline: `./scripts/promote-baseline.sh part-1-application-engineering`.
   Six other parts are waiting on it.
