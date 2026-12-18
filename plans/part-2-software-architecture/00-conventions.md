# Part II Conventions — Software Architecture (Rebased onto `part-1-end`)

Read `plans/00-series-conventions.md` first, then this file, then the chapter plan. On any
conflict, this file beats the individual `chNN-*.md` plans.

## The design in one paragraph

Part II starts from `code/part-1-end` — the Medley MVVM-C monolith that Part I produces — and
splits it into compiler-enforced SwiftPM modules across eight chapters as the team scales to 20
engineers. Every chapter opens with a team/product event that *causes* that chapter's pain, and
each chapter's start state equals the previous chapter's end state, verbatim. Features arrive and
depart only as explicit plot points: Music, Podcasts, and Library already exist at `part-1-end`;
Movies is born in Ch 5 to motivate dependency inversion; Ch 7 adds Audiobooks and retires Podcasts
on camera as the proof the architecture works. Chapter 8's end state is promoted to
`code/part-2-end`, which Part VII starts from.

## Machine-readable settings

```verify
baseline=part-1-end
headings=Where We Are|Pain|Diagnosis|Refactor|Verify|Try It Yourself|Is This Worth It Yet?|Hands-On
first_chapter_skips=
struck_min=none
banned=iTunesSearchApp|CoreUtilities|CoreDataLayer|FeatureInterfaces|iTunesSearchInterfaces|LibraryDataService|MusicSearchRouter|MainCoordinator|MOCK_SERVICES|AppRouter
banned_exempt=UIViewController
```

`banned_exempt` exists solely for the single permitted UIKit mention in the Chapter 6 sidebar.

## The continuity contract

- Chapter 1 starts from `code/part-1-end` + Ch 1's delta.
- For every chapter N ≥ 2, `code/part-2-software-architecture/chNN-*`'s contents = chapter N−1 +
  **exactly** the delta stated in chapter N's plan (`diff -r` shows that delta and nothing else).
- Chapter N's prose opens by restating chapter N−1's end state (module graph + feature set) before
  introducing new pain.
- No module, feature, protocol, or name appears without being introduced, or disappears without
  being explicitly retired.

## Chapter list & rebase plan

| # | Chapter | Inciting event & rebase changes from `part-1-end` |
|---|---|---|
| 1 | **The Monolith** | Code = `part-1-end` + `Packages/` (empty) + scoreboard scripts; no feature changes. Medley is already a *good* monolith (laws, skills, tests), yet squads collide in `Sources/Features/` and a color change rebuilds everything. Measure real baseline numbers on `part-1-end`. |
| 2 | **The Design System** | Extract `Sources/DesignSystem/` (tokens, `ArtworkView`, `Catalog`) into `Packages/DesignSystem` plus a `Catalog` app target. Part I already has tokens, so the pain is *the rule exists and is still broken*: a feature reaches past tokens and review missed it. |
| 3 | **Domain and Infrastructure** | `Track`, `Podcast`, and repository protocols move to `Packages/Domain`; `ITunesAPIClient` and stores move to `Packages/Infrastructure`. Library already exists, so the inciting event is the first business rule (free-tier library limit + de-duplication) trapped in a view model. `SearchClient` → `MediaSearchRepository`, `LibraryStore` → `LibraryRepository` (explicitly renamed on camera). |
| 4 | **Vertical Slicing** | `Sources/Features/{Music,Podcasts,Library}` → `FeatureMusicSearch`, `FeaturePodcasts`, `FeatureLibrary` (+ `FeatureLibraryDemo`). Settings folds into `FeatureLibrary`. |
| 5 | **Dependency Inversion** | Movies arrives as `FeatureMovies` (owns `MoviesScreen` + `MovieDetailScreen`); `AppInterfaces` introduces `<Feature>Router` protocols (`LibraryRouter`, etc.), implemented by Part I's `AppCoordinator` in the app target. |
| 6 | **The Composition Root** | Part I's `MedleyApp.init` has grown into an implicit 60-line composition root across packages. Extract `AppFactory` into `Sources/App/CompositionRoot/`; `AppCoordinator` keeps its name and Part I's service seams (`Logger`, `AnalyticsTracker`, `FeatureFlagProvider`) are wired here. |
| 7 | **Feature Lifecycle** | Audiobooks arrives (`FeatureAudiobooks`); Podcasts (`FeaturePodcasts`) is retired on camera as proof of the boundaries. |
| 8 | **Module Granularity** | `FeatureMusicSearch` splits into `MusicSearchInterface` / `MusicSearchLogic` / `MusicSearchUI`. Promoted to `code/part-2-end` via `./scripts/promote-baseline.sh part-2-software-architecture`. |

## Feature arrival/retirement schedule

| Feature | Arrives | As | Departs |
|---|---|---|---|
| MusicSearch | `part-1-end` | monolith folder → `FeatureMusicSearch` (Ch 4) → 3 targets (Ch 8) | never |
| Podcasts | `part-1-end` | monolith folder → `FeaturePodcasts` (Ch 4) | **Ch 7 — retired** (<1% usage) |
| Library (+ Settings) | `part-1-end` | monolith folder → `FeatureLibrary` (Ch 4) | never |
| Movies | Ch 5 | born as `FeatureMovies` (owns `MoviesScreen` + `MovieDetailScreen`) | never |
| Audiobooks | Ch 7 | born as `FeatureAudiobooks` | never |

## Canonical naming glossary

| Concept | Canonical | Banned |
|---|---|---|
| App target, project, scheme | `Medley` | `iTunesSearchApp` |
| UI paradigm | SwiftUI (`NavigationStack`, `TabView`, `@Observable`) | UIKit teaching: `UIViewController`*, `pushViewController` |
| Interfaces package | `AppInterfaces` | `FeatureInterfaces`, `iTunesSearchInterfaces` |
| Navigation protocol | `LibraryRouter` (pattern: `<Feature>Router`) | `MusicSearchRouter` |
| Data protocols (Ch 3+) | `MediaSearchRepository`, `LibraryRepository` (in `Domain`) | `LibraryDataService` |
| Composition root | `AppFactory` + `AppCoordinator` in `Sources/App/CompositionRoot` | `MainCoordinator`, `AppRouter`, `MOCK_SERVICES` |
| Horizontal layers | `Domain`, `Infrastructure`, `DesignSystem` | `CoreUtilities`, `CoreDataLayer` |
| Feature packages | `FeatureMusicSearch`, `FeaturePodcasts`, `FeatureLibrary`, `FeatureMovies`, `FeatureAudiobooks` | — |
| Movies scope | `FeatureMovies` owns `MoviesScreen` + `MovieDetailScreen` | standalone "Movie Details" feature |
| Demo apps | `Catalog` (DesignSystem), `<FeatureName>Demo` (e.g. `FeatureLibraryDemo`) | — |
| Micro-targets (Ch 8) | `MusicSearchInterface` / `MusicSearchLogic` / `MusicSearchUI` | — |
| Screens | package screens `<Feature>Screen`; rows `<Thing>Row` | — |

\* Exception: Chapter 6 contains one sidebar noting that `AppCoordinator` is SwiftUI's counterpart to UIKit's `UIViewController`-driven coordinator pattern.

## Chapter prose template

Every chapter follows this beat structure in order:

1. **Where We Are** — restate previous chapter's end state (graph + features).
2. **Pain** — the team/product event and a measured cost.
3. **Diagnosis** — the concept being taught.
4. **Refactor** — the steps, in the order actually performed.
5. **Verify** — scorecard table diffing against the Ch 1 baseline.
6. **Try It Yourself** — a concrete repo exercise (scheme, edit, observable outcome).
7. **Is This Worth It Yet?** — honest cost/benefit at this app size + cliffhanger into the next chapter.
8. **Hands-On** — link to `code/part-2-software-architecture/chNN-*` with build instructions.

## Canonical dependency diagram

One diagram, drawn consistently in every chapter, growing by the modules that exist at that point.
Final form (Ch 8):

```text
                    ┌──────────────────────────────┐
                    │            Medley            │
                    │  (App target: CompositionRoot│
                    │  = AppFactory+AppCoordinator)│
                    └──┬────┬────┬────┬────┬────┬──┘
                       │    │    │    │    │    │
        ┌──────────────┘    │    │    │    │    └───────────────┐
        ▼                   ▼    ▼    ▼    ▼                    ▼
 FeatureMusicSearch  FeatureMovies FeatureLibrary FeatureAudiobooks  Infrastructure
  (Interface/Logic/UI)     │    │    │    │                     │
        │                  │    │    │    │                     │
        └───────┬──────────┴────┴──┬─┴────┘                     │
                ▼                  ▼                            │
          AppInterfaces ────▶   Domain   ◀──────────────────────┘
                │
                ▼
          DesignSystem  ◀── (all features)      Catalog ──▶ DesignSystem
```

## Executing the rebase onto `part-1-end`

1. Work strictly in order (`ch01` → `ch08`), starting `ch01` from a copy of `code/part-1-end/` and
   using the old `iTunesSearchApp` folders only as reference.
2. Unify slugs across plan, prose, and code folders as each chapter is rebased (use the code
   folder's slug and update `part-2-software-architecture/README.md`), and add a `manifest` block
   to each chapter plan.
3. Verify each chapter with `./scripts/verify.sh --part part-2-software-architecture --tier mac <NN>`
   (and `swift test --package-path Packages/Domain` from Ch 3 onward).
4. After Ch 8 is green: `./scripts/promote-baseline.sh part-2-software-architecture` → `code/part-2-end`.
