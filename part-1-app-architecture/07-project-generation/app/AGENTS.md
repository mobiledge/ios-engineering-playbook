# Medley — project rules

Medley is a media-discovery app for iOS, built in SwiftUI on Apple's keyless iTunes Search API.
Features live in `Sources/Features/` (`Music/`, `Podcasts/`, `Library/`, `Settings/`), each a view
model plus the views that render it. `Sources/App/` holds `MedleyApp` (the one place real
dependencies are built), `RootView` (tabs), and `AppCoordinator` (navigation and deep links).
Service seams live in `Sources/Services/`, the design system in `Sources/DesignSystem/`, models in
`Sources/Models/`, and the network in `Sources/Networking/` behind `SearchClient`. The project
is generated from `project.yml`; build settings live in `Config/*.xcconfig`.

These are the project's laws. Follow every one of them. A law is added only when the project
has paid for it — each one records a lesson, not a preference.

## Laws

1. **We ship; structure must earn its place.** Do not introduce a type, file, folder, layer, or
   abstraction until a concrete pain in this project demands it. When a task seems to call for
   new structure, say which pain it solves; if there isn't one yet, don't add it.
2. **Data becomes a type the moment it enters the app.** Decode every API response into a
   `Decodable` model once, where it arrives; nothing past that point reads JSON or a dictionary.
   Model optionality on what the API really sends, and ship every model with fixture-based
   decoding tests. We learned this from a crash: an `as!` on a missing artwork key.
3. **The network hides behind a contract; dependencies are handed in, never grabbed.** Callers talk
   to `SearchClient`, never to `URLSession`, URLs, or JSON. Every type receives what it depends on
   through its initializer — no `.shared`, no singletons, no reading `Locale.current` or other
   globals inside a type; only `MedleyApp` (and previews) construct the real ones. We learned this
   from a one-line query change inside a view whose first attempt failed every search with an HTTP
   400 that the app blamed on Apple.
4. **A view renders what it is given, and nothing else; raw data never reaches a view.** Screens
   are small views drawing values handed to them, with contrived-state `#Preview`s. Every screen
   has an `@Observable` view model that owns its state as one `ViewState` enum, receives its
   dependencies through `init`, and turns models into display models of preformatted strings.
   Every state and formatted value is tested through a fake. We learned this from a spinner drawn
   over an error, and a duration format nobody could test.
5. **A screen never decides where to go next.** Views report intent through closures; `RootView`
   wires them to `AppCoordinator`, which owns tabs, navigation paths, sheets, and deep links. No
   `NavigationLink` to another screen, and no `openURL`, inside `Sources/Features/`. We learned this
   from a marketing deep link that no single place knew how to follow.
6. **Depend on what you need, not on who provides it.** Logging, analytics, flags, and storage are
   protocols in `Sources/Services/` (`Logger`, `AnalyticsTracker`, `FeatureFlagProvider`,
   `LibraryStore`) with one simple implementation each, built in `MedleyApp` and handed down. Tests
   use spies. No `print`, no vendor SDK called from a screen. We learned this from a beta bug that
   left no logs.
7. **Duplication is cheaper than the wrong abstraction.** Every feature gets its own folder in the
   same shape. Share what is the same thing (`SearchClient`, the response envelope, components that
   take values); duplicate what only looks alike (view models, state enums, rows, display models).
   Never add a flag so one type can serve two features. We learned this from a generic media row
   that showed every podcast as one second long.
8. **A value used twice is a token.** Colors, spacing, radii, and text roles come from
   `Sources/DesignSystem/` (`AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`) or are system
   styles; no custom colors or bare layout numbers in `Sources/Features/`. Tokens are checked in
   `Catalog.swift`'s previews. We learned this from two rows that disagreed and an assistant that
   invented a third size.
9. **The UI isn't finished until it survives VoiceOver, AX5, and RTL.** Every row is one VoiceOver
   element with a label from its display model; layouts reflow at accessibility sizes; motion
   respects Reduce Motion; every user-facing string is in `Sources/Resources/Localizable.xcstrings`
   in `en`, `es`, and `ar`, with plurals as catalog variations; formatters take a `Locale` through
   `init`; layout uses leading/trailing. We learned this from a blind beta tester's recording and
   our first Arabic reviews.
10. **If it isn't in a text file, it isn't under control.** Never edit the generated
    `Medley.xcodeproj`. Targets, schemes, and regions go in `project.yml`; build settings go in
    `Config/*.xcconfig`; `make bootstrap` regenerates and `make test` runs everything. We learned
    this from a `project.pbxproj` merge that silently dropped Arabic.

## Skills

Project skills live in `.agents/skills/`. Use the matching skill whenever a task falls under it.
Skills are general practice; the example to copy in this codebase is listed with each one.

- `add-model` — add or change a type decoded from an API response, with its fixtures and tests.
  Example: `Sources/Models/Track.swift`, tested by `Tests/MedleyTests/TrackDecodingTests.swift`;
  decode through `SearchResponse<Track>.decoder`.
- `add-endpoint` — add or change a call to the API, with its typed errors and tests.
  Example: `Sources/Networking/ITunesAPIClient.swift` behind `SearchClient`, tested by
  `Tests/MedleyTests/ITunesAPIClientTests.swift` through `Tests/MedleyTests/Support/StubURLProtocol.swift`.
- `extract-subview` — split a view, or add UI to a screen, with values in and previews alongside.
  Example: `Sources/Features/Music/TrackRow.swift` and `Sources/DesignSystem/ArtworkView.swift`.
- `add-view-model` — give a screen its state, formatting, and tests; or add a new screen.
  Example: `Sources/Features/Music/MusicSearchViewModel.swift` and `TrackRowModel.swift`, tested by
  `Tests/MedleyTests/MusicSearchViewModelTests.swift` with `Tests/MedleyTests/Support/FakeSearchClient.swift`.
- `add-feature` — add a feature (a tab, a kind of content) by composing the four skills above, and
  decide what to share and what to duplicate.
  Example: `Sources/Features/Podcasts/`, placed by `Sources/App/RootView.swift`.

For navigation, services, tokens, accessibility, localization, and the project spec, follow the
laws above and copy the closest example: `Sources/App/AppCoordinator.swift` (tested by
`AppCoordinatorTests`), `Sources/Services/*.swift` (spies in `Tests/MedleyTests/Support/FakeServices.swift`),
`Sources/DesignSystem/`, `Sources/Resources/Localizable.xcstrings`, and `project.yml`.
