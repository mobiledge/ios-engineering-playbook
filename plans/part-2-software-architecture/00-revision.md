# Part II Revision — Rebasing Software Architecture onto `part-1-end`

Part II is written: eight chapters of prose and eight runnable code folders, built on a standalone
`iTunesSearchApp` monolith. Under the eight-part series it must instead **start from
`code/part-1-end`**, the Medley MVVM-C monolith that Part I produces. This file is the revision
contract. It overrides `00-conventions.md` and every `chNN-*.md` in this folder wherever they
conflict. Preserve everything else: the chapter list, the laws, the arc, the scoreboard, the
cliffhangers, and the strongest teaching beats the editorial memo calls out.

**Blocked until** `code/part-1-end` exists (Part I Ch 7 cloud-green and promoted).

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where We Are|Pain|Diagnosis|Refactor|Verify|Try It Yourself|Is This Worth It Yet?|Hands-On
first_chapter_skips=
struck_min=none
banned=iTunesSearchApp|CoreUtilities|CoreDataLayer|FeatureInterfaces|iTunesSearchInterfaces|LibraryDataService|MusicSearchRouter|MainCoordinator
banned_exempt=UIViewController
```

The verifier reads every `00-*.md` in this folder in name order, and later keys override earlier
ones, so this block is the one that applies. `banned_exempt` exists for the single permitted UIKit
mention, the Ch 6 sidebar. Every other chapter must still come out clean.

## What changes, chapter by chapter

| # | Chapter | Revision |
|---|---|---|
| 1 | The Monolith | Code = `part-1-end` + `Packages/` (empty) + scoreboard scripts; **no feature changes**. Prose rewritten: Medley at Part I's end is a *good* monolith (laws, skills, tests), and still the build is 3+ minutes, a color change rebuilds everything, and two squads collide in `Sources/Features/`. The Part I closer, "a rule the compiler can't see", is the opening line. Re-measure the four baseline numbers on `part-1-end`. |
| 2 | The Design System | Extract `Sources/DesignSystem/` (tokens, `ArtworkView`, `Catalog`) into `Packages/DesignSystem` plus a `Catalog` app. Part I already has the tokens, so the pain becomes *the rule exists and is still broken*: a feature reaches past the tokens and review missed it. |
| 3 | Domain and Infrastructure | `Track`, `Podcast`, and the repository protocols move to `Packages/Domain`; `ITunesAPIClient` and the stores move to `Packages/Infrastructure`. **Library already exists** (Part I Ch 4), so the inciting event changes from "Save to Library needs persistence" to "the first business rule": a free-tier library limit plus de-duplication, which has nowhere to live except a view model. `SearchClient` → `MediaSearchRepository`, `LibraryStore` → `LibraryRepository`. Say on camera that these are the same seams, renamed for their new home. |
| 4 | Vertical Slicing | `Sources/Features/{Music,Podcasts,Library}` → `FeatureMusicSearch`, `FeaturePodcasts`, `FeatureLibrary`. Settings folds into `FeatureLibrary`. |
| 5 | Dependency Inversion | Unchanged in substance (Movies arrives; `AppInterfaces`; `<Feature>Router` protocols). The routers are implemented by Part I's `AppCoordinator`, which stays in the app target. |
| 6 | The Composition Root | Part I's `MedleyApp.init` *is* an implicit composition root. The pain becomes that it has grown to 60 lines across three packages, plus the mock/real incident. Extract `AppFactory` into `Sources/App/CompositionRoot/`; `AppCoordinator` keeps its name (no `AppRouter`). The Part I service seams (`Logger`, `AnalyticsTracker`, `FeatureFlagProvider`) are wired here. |
| 7 | Feature Lifecycle | Unchanged: Audiobooks arrives, Podcasts is retired on camera. |
| 8 | Module Granularity | Unchanged in substance: `FeatureMusicSearch` splits into Interface / Logic / UI. Its end state is promoted to `code/part-2-end`, which **Part VII starts from**. |

## Glossary changes (supersede `00-conventions.md`)

| Old (Part II as written) | New |
|---|---|
| `iTunesSearchApp` target, project, scheme | `Medley` |
| `Services` enum + `MOCK_SERVICES` facade (Ch 1) | doesn't exist; `part-1-end` hands dependencies in from `MedleyApp` |
| `AppRouter` | `AppCoordinator` (from Part I), in `Sources/App/` |
| Library arrives in Ch 3 | Library exists from the start |
| UIKit prose (`UIViewController`, `pushViewController`) | SwiftUI only, except the one Ch 6 sidebar |

Package names (`DesignSystem`, `Domain`, `Infrastructure`, `Feature*`, `AppInterfaces`, `Catalog`,
`<Feature>Demo`) are unchanged.

## How to execute

1. One chapter per session, strictly in order. Read the series conventions, this file, the old
   `00-conventions.md`, then the chapter's old plan. Keep its beats and apply the table above.
2. Rebuild the code folder: Ch 1 = copy of `part-1-end` plus the Ch 1 delta; chapter N = chapter
   N−1 plus the delta. The old code folders are reference only. Replace each one in place.
3. Rewrite the prose against the new code. Keep the scoreboard, the cliffhangers, "Try It
   Yourself", and the Ch 2 *many incoming, few outgoing* principle.
4. Unify slugs as you go. The verifier derives the prose and code paths from the plan's file name,
   and today the three disagree (`ch02-extracting-the-design-system.md` /
   `02-extracting-design-system.md` / `ch02-design-system`). Use the **code folder's slug** for
   all three (`git mv`), and fix the part README's links in the same commit.
5. Add a `manifest` block to each old plan as you go (they have none), and record it in the commit.
6. After Ch 8 is green: `./scripts/promote-baseline.sh part-2-software-architecture` → `code/part-2-end`.
