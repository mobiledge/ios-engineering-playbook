# Chapter 3 Plan — Views & View Models

*A view renders what it is given, and nothing else.*

Read the series and Part I conventions first. Prerequisite: `ch02-networking-and-contracts.md`.

## Goal

Retire ledger row 3 (rendering every pixel, shaping data, and holding screen state). Split
`ContentView` into small views that draw values handed to them, plus an `@Observable` view model
that owns one `ViewState` and preformats every string. The duration test from Chapter 1 finally
passes. Mint `extract-subview` and `add-view-model`.

## Start state

`ch02` end state: `ContentView` holds seven `@State`s, formats year and duration inline, and draws
a 70-line `body`.

## Prose tasks — `part-1-application-engineering/03-views-and-view-models.md`

- **The pain**: two bugs in one week, from the same root. (1) A one-character `lineLimit` tweak
  meant for the title silently clips every subtitle, and nobody can see it without a live search.
  (2) Retry after an offline error draws a spinner *on top of* the error; a failed second search
  leaves the old results under the error. Three booleans make eight states for five real ones.
  And the Ch 1 duration test still has nowhere to live.
- **The extraction**, in the order performed: first the views (`TrackRow`, `ArtworkView` in
  `Sources/DesignSystem/`, `MusicSearchView` in `Sources/Features/Music/`), each receiving values,
  with contrived-state `#Preview`s (longest title, missing artwork, AX text); then the view model
  (`MusicSearchViewModel`, `@Observable @MainActor`, one `ViewState`:
  `idle/loading/loaded/empty/failed`, dependencies through `init`, an initial-state parameter for
  previews); then `TrackRowModel` with every value preformatted (`Duration` formatting truncated
  toward zero; the year read in UTC).
- **Prove it**: the Ch 1 test, verbatim in intent, passes. There are `TrackRowModelTests` for every
  formatted field and `MusicSearchViewModelTests` through `FakeSearchClient` (which runs a closure
  *while a search is in flight*) covering every state and transition: retry after failure, failure
  after success, clearing the query. Rendering itself is **not** unit-tested: say so, and show the
  previews as the feedback tool.
- **Codify it**: Law 4 (the chapter's law), which also folds in "raw data never reaches a view";
  `extract-subview` and `add-view-model`; the assistant adds clear-to-idle test-first.
- **The ledger**: row 3 struck.
- **Is this worth it yet?** Count the new types and lines against two bugs made impossible.
- **The trap**: tapping a song still `openURL`s out of the app. The founder wants a detail screen,
  a saved-songs Library, and a deep link for a marketing email. Every option puts a
  `NavigationLink` inside a row.

## Code tasks — `code/part-1-application-engineering/ch03-views-and-view-models`

```manifest
+ Sources/Features/Music/MusicSearchView.swift
+ Sources/Features/Music/MusicSearchViewModel.swift
+ Sources/Features/Music/TrackRow.swift
+ Sources/Features/Music/TrackRowModel.swift
+ Sources/DesignSystem/ArtworkView.swift
- Sources/ContentView.swift
~ Sources/App/MedleyApp.swift
~ CLAUDE.md
~ README.md
+ Tests/MedleyTests/MusicSearchViewModelTests.swift
+ Tests/MedleyTests/TrackRowModelTests.swift
+ Tests/MedleyTests/Support/FakeSearchClient.swift
+ .claude/skills/extract-subview/SKILL.md
+ .claude/skills/add-view-model/SKILL.md
```

```check
! grep -rn "@State" Sources/Features
! grep -rn "isLoading\|showError" Sources
grep -q "enum ViewState" Sources/Features/Music/MusicSearchViewModel.swift
! grep -rn "formatted\|String(format" Sources/Features/Music/TrackRow.swift Sources/Features/Music/MusicSearchView.swift
```

`ArtworkView(url:)` sizes itself at 56 points here. Ch 5 gives it a `size`.

## Acceptance criteria

**cloud**: headings and ledger (rows 1–3 struck); manifest and checks; both skills listed.
**mac**: builds; tests ≥ Ch 2's count plus the new suites; every preview renders; Try Again shows
only a spinner.

## Out of scope

Navigation, services, and a second screen (Ch 4). No tokens (Ch 5).
