# Part I Conventions — Application Engineering

Read `plans/00-series-conventions.md` first, then this file, then the chapter plan. On a conflict,
this file beats the chapter plan.

## The design in one paragraph

A solo founder builds **Medley** from a one-file SwiftUI prototype into an accessible, tested
MVVM-C monolith in seven chapters. Each chapter retires **exactly one row** of the responsibility
ledger and mints the skills that codify its standard. Each `code/part-1-application-engineering/chNN-*`
folder is the runnable end state of chapter N. The last one is promoted, verbatim, to
`code/part-1-end/`: the shared baseline that Parts II, III, IV, V, VI, and VIII all start from.
That makes Part I's end state a **contract**; see "The part-1-end contract" below.

There are **no SwiftPM packages, repositories, use cases, or modules** in Part I: one app
target and one test target. Anything that smells like Part II belongs in Part II.

## Machine-readable settings

```verify
baseline=
headings=Where we are|The pain|The extraction|Prove it|Codify it|The ledger|Is this worth it yet?|The trap this leaves open|Hands-on
first_chapter_skips=Where we are
struck_min=chapter
banned=Package\.swift|Packages/|Repository|UseCase|CompositionRoot|AppFactory|AppInterfaces|XCTestCase
```

## Chapter list

| # | Slug | Title | Law(s) | Inciting beat |
|---|---|---|---|---|
| 1 | `the-prototype-and-domain-models` | The Prototype & Domain Models | *Structure must earn its place; data becomes a type the moment it enters the app.* | Friday idea, Sunday TestFlight; Tuesday's crash on a missing artwork key |
| 2 | `networking-and-contracts` | Networking & Contracts | *The network hides behind a contract.* | A one-line storefront fix inside the view fails every search with HTTP 400 |
| 3 | `views-and-view-models` | Views & View Models | *A view renders what it is given, and nothing else.* | A spinner drawn over an error; `247.0` durations nobody can test |
| 4 | `coordinators-and-services` | Coordinators & Cross-Cutting Services | *A screen never decides where to go next; depend on what you need, not who provides it.* | Track detail, a Library tab, a marketing deep link, and a beta bug with no logs |
| 5 | `design-tokens-and-intentional-reuse` | Design Tokens & Intentional Reuse | *A value used twice is a token; duplication is cheaper than the wrong abstraction.* | Podcasts requested; a generic "media row" spike; the rows drift |
| 6 | `accessibility-and-localization` | Accessibility & Localization | *Your UI isn't finished until it survives VoiceOver, AX5, and RTL.* | A blind beta tester's recording; the first Arabic and Spanish users |
| 7 | `project-generation` | Project Generation | *If it isn't in a text file, it isn't under control.* | A second developer joins; a `project.pbxproj` merge conflict eats an afternoon |

## The responsibility ledger

Chapter 1 opens the ledger and retires its first row; every chapter retires exactly one; the Part I
closer shows it empty. Each chapter's prose renders the table with every retired row struck through
(`~~…~~`), its own row marked **Retired in this chapter**, and a "where it lives today" column.

| # | Job the one view is doing | Retired in |
|---|---|---|
| 1 | Parse API responses | Ch 1 |
| 2 | Talk to the network | Ch 2 |
| 3 | Render every pixel, shape data for display, and hold screen state | Ch 3 |
| 4 | Decide where to go next; log, track, store, and flag | Ch 4 |
| 5 | Define the app's look | Ch 5 |
| 6 | Speak to only one kind of user | Ch 6 |
| 7 | Describe the project itself | Ch 7 |

## The skill library

| Chapter | Skills gained (`.claude/skills/<name>/SKILL.md`) |
|---|---|
| 1 | `CLAUDE.md` seeded with Laws 1–2; `add-model` |
| 2 | `add-endpoint` |
| 3 | `extract-subview`, `add-view-model` |
| 4 | `add-route`, `add-service` |
| 5 | `add-feature` (composes `add-model`, `add-endpoint`, `add-view-model`, `extract-subview`), `add-design-token` |
| 6 | `make-accessible`, `localize-copy` |
| 7 | `update-project` |

`CLAUDE.md` gains one numbered law per law in the chapter title (Ch 1, 4, and 5 add two each), plus
each new skill under **Skills** with the file in this codebase to copy.

## The feature schedule

| Feature | Arrives | Shape at part-1-end |
|---|---|---|
| Music search | Ch 1 (one view) | `Sources/Features/Music/`: search screen, view model, row, row model, track detail |
| Library (saved tracks) | Ch 4 | `Sources/Features/Library/`: screen, view model; Settings sheet in `Sources/Features/Settings/` |
| Podcasts search | Ch 5 | `Sources/Features/Podcasts/`: same shape as Music, duplicated on purpose |

## Canonical naming glossary (Part I additions)

| Concept | Canonical | Banned |
|---|---|---|
| Root view | `RootView`, a `TabView` (from Ch 4): Music, Podcasts (Ch 5), Library | — |
| Models | `Track` (Ch 1), `Podcast` (Ch 5): `Decodable`, strict, in `Sources/Models/` | `TrackModel`, `TrackDTO`, `TrackEntity` |
| Wire envelope | `SearchResponse` (Ch 1, `Sources/Models/`), moves to `Sources/Networking/` in Ch 2, generic `SearchResponse<Item>` from Ch 5 | `TrackResponse`, `APIResponse` |
| Test helpers | `Tests/MedleyTests/Support/`: `StubURLProtocol` (Ch 2), `FakeSearchClient` (Ch 3), `FakeServices.swift` (Ch 4) | — |
| Row display models | `TrackRowModel`, `PodcastRowModel` | `MediaRowModel` and any row shared across features |
| Navigation | `AppCoordinator`, `Destination`, `DeepLink` (all in `Sources/App/`) | `Router` |
| Service seams | `Logger`, `AnalyticsTracker`, `FeatureFlagProvider` + `FeatureFlag`, `LibraryStore`: one file each in `Sources/Services/`, protocol plus one simple implementation | `Analytics.shared`, a `Services` container type |
| Tokens | `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography` (semantic roles mapped onto system text styles, so Dynamic Type still works) | raw `Color(red:…)` or bare layout numbers in `Sources/Features/` after Ch 5 |
| Strings | `Sources/Resources/Localizable.xcstrings` (Ch 6); languages `en` (source), `es`, `ar` | `NSLocalizedString` with hand-written keys |
| Folders | `Sources/{App,Models,Networking,Features,DesignSystem,Services,Resources}` | `Helpers/`, `Managers/`, `Utilities/` with one caller |

## The Xcode project, Ch 1–6 versus Ch 7

Chapters 1–6 ship a **committed** `Medley.xcodeproj` that uses Xcode's folder-synchronized groups
for `Sources/` and `Tests/MedleyTests/`. Adding or removing a Swift file needs no project edit, so
chapter work stays plain-text. Changing a *setting* does mean editing `project.pbxproj` by hand: the
Ch 4 URL scheme (`Supporting/Info.plist` plus `INFOPLIST_FILE`) and the Ch 6 known regions are
those edits, and each is mentioned in its chapter as a small, ugly cost. Chapter 7 deletes the
committed project and replaces it with `project.yml` (XcodeGen) plus `Config/*.xcconfig`, and the
project is gitignored from then on. The verifier's file-level continuity ignores `*.xcodeproj`, so
each plan that touches it carries a `check` block instead.

## The part-1-end contract

Six parts start from `code/part-1-end`. Their plans may rely on exactly what is listed here; Part I
plans must deliver all of it by Ch 7, and nothing in this list may be renamed without updating
every dependent part's plans in the same commit.

- **Tabs and screens.** `RootView` tabs: Music (`MusicSearchView` → push `TrackDetailView`, with
  Save / Remove), Podcasts (`PodcastsView`), Library (`LibraryView` → push `TrackDetailView`; a
  toolbar button presents `SettingsView` as a sheet). Each screen has an `@Observable`
  `<Screen>ViewModel` with one `ViewState`.
- **`SearchClient`** with `searchSongs(matching:)`, `searchPodcasts(matching:)`, and
  `lookupTrack(id:)`, all `async throws` and documented to throw only `SearchError`.
  `ITunesAPIClient(session:locale:allowsExplicitResults:)` conforms. Search runs **on submit**, not
  per keystroke. Part V introduces search-as-you-type and its cancellation.
- **`LibraryStore`**, a `@MainActor` protocol: `var savedTracks: [Track] { get }`,
  `func save(_ track: Track)`, `func remove(trackID: Int)`, `func contains(trackID: Int) -> Bool`,
  `func removeAll()`. `InMemoryLibraryStore` conforms, and the library is **lost on relaunch**. That's
  deliberate: Part VI makes it durable behind this protocol, and Part II moves it behind Domain.
- **`Logger`**: `debug(_:)`, `info(_:)`, `error(_:)` taking `String`. `OSLogLogger` conforms (Apple's
  `os.Logger`, subsystem `com.medley.app`). It logs **search terms verbatim**, which Part IV Ch 5 scrubs.
- **`AnalyticsTracker`**: `track(_ name: String, properties: [String: String])`. It's stringly typed
  on purpose: Part I needs a seam, not a schema, and Part VIII Ch 1 makes it typed.
  `ConsoleAnalyticsTracker` conforms, and events go to the `Logger`.
- **`FeatureFlagProvider`**: `isEnabled(_ flag: FeatureFlag) -> Bool`, with `enum FeatureFlag` (at
  least `.explicitResults`) and `LocalFeatureFlags(overrides:)` holding compile-time defaults. Part VIII
  Ch 2 adds scope, remote values, and expiry.
- **`AppCoordinator`**: the selected tab (`AppTab`), a typed path (`[Destination]`) for each tab
  that pushes (`musicPath`, `libraryPath`), the presented `Sheet`, and
  `handle(_ url: URL)` for `medley://track/<id>` deep links (`DeepLink` parses them; the `medley`
  scheme is registered). Views report intent through closures; they never construct a
  `NavigationLink` to another screen.
- **Composition.** `MedleyApp` builds every real dependency in one place, in its `init`, and hands
  them down; `RootView` receives the view models and a `makeTrackDetail` closure. There's no container type and no singleton of an app type.
- **Design system.** `Sources/DesignSystem/`: tokens, `ArtworkView(url:size:)`, and `Catalog.swift`
  (a `#Preview` showing every token and component). There is one brand color, `AppColors.accent`,
  from `Sources/Resources/Assets.xcassets`.
- **Accessibility and localization.** Every row is one VoiceOver element with a composed label;
  rows switch to a vertical layout at accessibility text sizes; motion respects Reduce Motion;
  every user-facing string lives in `Localizable.xcstrings` with `en`, `es`, and `ar`; row-model
  formatters take a `Locale` through `init`.
- **Tests.** Swift Testing only, no network, all under `Tests/MedleyTests/`. A dependent part may
  add test targets.
- **Project.** `project.yml` (XcodeGen) plus `Config/{Base,Debug,Release}.xcconfig`, and
  `make test` runs the whole suite. The generated `.xcodeproj` is gitignored.

## Prose voice

Read `part-2-software-architecture/01-the-monolith.md` before writing your first chapter. Write
pain-first, with concrete numbers and real code from the chapter folder, never invented. Keep the
cost/benefit honest. Show the founder and the AI assistant working together, including the
assistant's mistakes. Each chapter shows one short exchange in which the assistant applies the new
skill. Chapters land around 600–900 lines.
