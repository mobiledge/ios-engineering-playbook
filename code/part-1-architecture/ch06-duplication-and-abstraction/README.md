# Medley — Part I, Chapter 6: Duplication and Abstraction

*Duplication is cheaper than the wrong abstraction.*

Medley with a second feature. Podcasts sits next to Music in a `RootView` `TabView`, each feature in
its own folder of the same shape: a screen, a view model with its own `ViewState`, a row, and a row
model. The two features share what is genuinely one thing (the `SearchClient`, the
`SearchResponse` envelope, `ArtworkView`) and duplicate what only looks alike (view models, rows,
state enums). Read the chapter:
[Duplication and Abstraction](../../../part-1-architecture/06-duplication-and-abstraction.md).

## What's here

```text
ch06-duplication-and-abstraction/
├── CLAUDE.md                              # six laws; lists five skills and their examples
├── .claude/skills/
│   ├── add-model/  add-endpoint/  extract-subview/  add-view-model/
│   └── add-feature/SKILL.md               # composite: folder shape, share-or-duplicate, delegates to the four
├── project.yml
├── Sources/
│   ├── App/
│   │   ├── MedleyApp.swift                # one client, two view models
│   │   └── RootView.swift                 # a TabView: Music, Podcasts
│   ├── Features/
│   │   ├── Music/                         # MusicSearchView, MusicSearchViewModel, TrackRow, TrackRowModel
│   │   └── Podcasts/                      # PodcastsView, PodcastsViewModel, PodcastRow, PodcastRowModel
│   ├── DesignSystem/ArtworkView.swift     # now takes a size
│   ├── Models/Track.swift  Podcast.swift
│   └── Networking/                        # SearchClient gains searchPodcasts; SearchResponse is generic
└── Tests/MedleyTests/
    ├── PodcastsViewModelTests.swift       # every state, plus every formatted podcast value
    ├── PodcastDecodingTests.swift         # a real response, a minimal one, keys that mean something else
    ├── MusicSearchViewModelTests.swift  TrackRowModelTests.swift
    ├── TrackDecodingTests.swift  ITunesAPIClientTests.swift
    ├── Fixtures/podcast_search_response.json  …
    └── Support/FakeSearchClient.swift  Support/StubURLProtocol.swift
```

## Run it

You need a Mac with Xcode 16.3+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
cd code/part-1-architecture/ch06-duplication-and-abstraction
xcodegen generate
open Medley.xcodeproj
```

Run the app (⌘R). Search for a song in **Music**, switch to **Podcasts**, search for a show, and
switch back: each tab keeps its own search. Open `PodcastRow.swift` and `TrackRow.swift` side by
side in the canvas (⌥⌘↩) and look at the two rows.

## Test it

```bash
xcodebuild test -project Medley.xcodeproj -scheme Medley \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Forty-eight tests in seven suites, in well under a tenth of a second, with no network.

> The `.xcodeproj` is intentionally **not** committed — it's a generated artifact. Re-run
> `xcodegen generate` any time the source layout changes.
