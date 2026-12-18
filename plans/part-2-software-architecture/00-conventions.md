# Part II Conventions — Software Architecture

Read `plans/00-series-conventions.md` first, then this file, then the chapter plan. On any
conflict, this file beats the individual `chNN-*.md` plans.

## The design in one paragraph

Part II is a **self-contained progressive track** (`ch01` → `ch08`) that starts from its own
SwiftUI monolith and splits it into compiler-enforced SwiftPM modules as a team scales to 20
engineers. Every chapter opens with a team/product event that *causes* that chapter's pain, and
each chapter's start state equals the previous chapter's end state, verbatim.

## Machine-readable settings

```verify
standalone=false
headings=Where We Are|Pain|Diagnosis|Refactor|Verify|Try It Yourself|Is This Worth It Yet?|Hands-On
first_chapter_skips=
struck_min=none
banned=CoreUtilities|CoreDataLayer|FeatureInterfaces|iTunesSearchInterfaces|LibraryDataService|MusicSearchRouter|MainCoordinator
banned_exempt=UIViewController
```

`banned_exempt` exists solely for the single permitted UIKit mention in the Chapter 6 sidebar.

## The continuity contract

- Chapter 1 starts from the Part II monolith (`code/part-2-software-architecture/ch01-the-monolith`).
- For every chapter N ≥ 2, `code/part-2-software-architecture/chNN-*`'s contents = chapter N−1 +
  **exactly** the delta stated in chapter N's plan (`diff -r` shows that delta and nothing else).
- Chapter N's prose opens by restating chapter N−1's end state (module graph + feature set) before
  introducing new pain.
- No module, feature, protocol, or name appears without being introduced, or disappears without
  being explicitly retired.

## Chapter list

| # | Chapter | Inciting event & architectural focus |
|---|---|---|
| 1 | **The Monolith** | A single-target SwiftUI monolith (`ch01-the-monolith`). Measure baseline build/edit times and show why squads collide when boundaries aren't compiler-enforced. |
| 2 | **The Design System** | Extract shared UI tokens and components into `Packages/DesignSystem` plus a `Catalog` app target. |
| 3 | **Domain and Infrastructure** | Separate pure business models and repository protocols (`Packages/Domain`) from networking and persistence (`Packages/Infrastructure`). |
| 4 | **Vertical Slicing** | Extract feature packages (`FeatureMusicSearch`, `FeaturePodcasts`, `FeatureLibrary`) plus isolated demo apps (`FeatureLibraryDemo`). |
| 5 | **Dependency Inversion** | Movies arrives (`FeatureMovies`); `AppInterfaces` introduces `<Feature>Router` protocols (`LibraryRouter`, etc.) so features never import each other. |
| 6 | **The Composition Root** | Extract `AppFactory` into `Sources/App/CompositionRoot/` so the entire object graph is wired in exactly one place. |
| 7 | **Feature Lifecycle** | Audiobooks arrives (`FeatureAudiobooks`); Podcasts (`FeaturePodcasts`) is retired on camera as proof of the boundaries. |
| 8 | **Module Granularity** | `FeatureMusicSearch` splits into `MusicSearchInterface` / `MusicSearchLogic` / `MusicSearchUI` — and closes with when *not* to split further. |

## Feature arrival/retirement schedule

| Feature | Arrives | As | Departs |
|---|---|---|---|
| MusicSearch | Ch 1 | monolith folder → `FeatureMusicSearch` (Ch 4) → 3 targets (Ch 8) | never |
| Podcasts | Ch 1 | monolith folder → `FeaturePodcasts` (Ch 4) | **Ch 7 — retired** (<1% usage) |
| Library | Ch 3 | monolith folder → `FeatureLibrary` (Ch 4) | never |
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

## Executing Part II chapters

1. Work strictly in order (`ch01` → `ch08`), preserving clean `diff -r` continuity between
   adjacent folders.
2. Verify each chapter with `./scripts/verify.sh --part part-2-software-architecture --tier mac <NN>`
   (and `swift test --package-path Packages/Domain` from Ch 3 onward).
