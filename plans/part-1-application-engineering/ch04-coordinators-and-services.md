# Chapter 4 Plan — Coordinators & Cross-Cutting Services

*A screen never decides where to go next; depend on what you need, not who provides it.*

Read the series and Part I conventions first. Prerequisite: `ch03-views-and-view-models.md`.

## Goal

Retire ledger row 4 (deciding where to go next; logging, tracking, storing, and flagging). Add a
track detail screen, a Library tab of saved songs, a Settings sheet, and a `medley://` deep link,
all steered by an `AppCoordinator`. Plant four small protocol seams (`Logger`,
`AnalyticsTracker`, `FeatureFlagProvider`, `LibraryStore`) that the later parts will replace or
harden. Mint `add-route` and `add-service`. **This chapter delivers most of the part-1-end contract;
match its signatures exactly.**

## Start state

`ch03` end state: one screen, `MusicSearchView`; a tap calls `openURL`; four `print`s; the
explicit-content setting is a literal `false` in `MedleyApp`.

## Prose tasks — `part-1-application-engineering/04-coordinators-and-services.md`

- **The pain**, in two halves. (1) Navigation: the founder's first try puts `NavigationLink`s
  in `TrackRow` and a `.sheet` in `MusicSearchView`. Then marketing wants `medley://track/1097861834`
  to open a song from an email, and there's no single place that knows how to get there. Each
  screen now knows its neighbours. (2) Services: a beta tester's library is "sometimes empty". No
  logs, no events, and the `print`s go nowhere on a device. Adding Firebase calls inside view
  models is the tempting fix; show why it welds every screen to a vendor and makes tests send events.
- **The extraction**: `AppCoordinator` (`@Observable`) owns the selected tab, one
  `NavigationPath` per tab, and the presented sheet. `Destination` (`.trackDetail(Track)`) and
  `Sheet` (`.settings`) are enums. Views report intent through closures (`onSelect`, `onSave`) and
  `RootView` wires those to the coordinator. `DeepLink` parses `medley://track/<id>`, and the
  coordinator resolves it through `SearchClient.lookupTrack(id:)` (a new endpoint via
  `add-endpoint`). Then the services: one protocol plus one simple implementation each, built in
  `MedleyApp.init` and handed down. `LibraryStore` is in-memory on purpose. Say that the library
  is lost on relaunch and that this is a known, accepted limit. `AnalyticsTracker` is stringly
  typed on purpose. Say why a schema isn't earned yet.
- **Prove it**: `AppCoordinatorTests` (select → path; deep link → right tab and path; an unknown
  link is ignored and logged), `DeepLinkTests`, `TrackDetailViewModelTests` (save/remove toggles the
  store; tracks an event; logs), `LibraryViewModelTests`, all through spies in
  `Support/FakeServices.swift`. Tests assert that the right *events were sent*, which is something
  you can't do with a vendor SDK called inline.
- **Codify it**: Laws 5 and 6; `add-route` (new destination, intent closures, coordinator test,
  deep-link test) and `add-service` (protocol in the caller's terms, one simple implementation,
  built once at the top, spy for tests, no singletons). The assistant adds a "Share" destination
  stub via `add-route`.
- **The ledger**: row 4 struck.
- **Is this worth it yet?** Count the four seams against what they replace (four `print`s and a
  literal). Admit that `FeatureFlagProvider` with one flag is the weakest of the four, and defend
  it anyway because the explicit flag already existed as a literal.
- **The trap**: Podcasts is requested, and the fastest path is copying the Music folder.

## Code tasks — `code/part-1-application-engineering/ch04-coordinators-and-services`

```manifest
+ Sources/App/RootView.swift
+ Sources/App/AppCoordinator.swift
+ Sources/App/Destination.swift
+ Sources/App/DeepLink.swift
+ Sources/Features/Music/TrackDetailView.swift
+ Sources/Features/Music/TrackDetailViewModel.swift
+ Sources/Features/Library/LibraryView.swift
+ Sources/Features/Library/LibraryViewModel.swift
+ Sources/Features/Settings/SettingsView.swift
+ Sources/Services/Logger.swift
+ Sources/Services/AnalyticsTracker.swift
+ Sources/Services/FeatureFlagProvider.swift
+ Sources/Services/LibraryStore.swift
+ Supporting/Info.plist
~ Sources/App/MedleyApp.swift
~ Sources/Features/Music/MusicSearchView.swift
~ Sources/Features/Music/MusicSearchViewModel.swift
~ Sources/Networking/SearchClient.swift
~ Sources/Networking/ITunesAPIClient.swift
~ CLAUDE.md
~ README.md
+ Tests/MedleyTests/AppCoordinatorTests.swift
+ Tests/MedleyTests/DeepLinkTests.swift
+ Tests/MedleyTests/TrackDetailViewModelTests.swift
+ Tests/MedleyTests/LibraryViewModelTests.swift
+ Tests/MedleyTests/Support/FakeServices.swift
~ Tests/MedleyTests/Support/FakeSearchClient.swift
~ Tests/MedleyTests/ITunesAPIClientTests.swift
~ Tests/MedleyTests/MusicSearchViewModelTests.swift
+ Tests/MedleyTests/Fixtures/track_lookup_response.json
+ .claude/skills/add-route/SKILL.md
+ .claude/skills/add-service/SKILL.md
```

```check
! grep -rn "NavigationLink\|openURL" Sources/Features
! grep -rn "print(" Sources
! grep -rn "\.shared" Sources
grep -q "CFBundleURLSchemes" Supporting/Info.plist
grep -q "INFOPLIST_FILE" Medley.xcodeproj/project.pbxproj
```

Signatures are fixed by the part-1-end contract in the conventions: copy them exactly. Opening the
song in Apple Music moves to a button on `TrackDetailView`, which calls back to the coordinator.

## Acceptance criteria

**cloud**: headings and ledger (rows 1–4 struck); manifest and checks; both skills listed.
**mac**: builds; tests pass; the deep link `xcrun simctl openurl booted medley://track/1097861834`
opens the detail screen; Save shows up in Library; Settings → Clear Library empties it.

## Out of scope

Podcasts, tokens, brand color (Ch 5); localization and VoiceOver work (Ch 6); persistence that
survives relaunch (Part VI); typed analytics events (Part VIII).
