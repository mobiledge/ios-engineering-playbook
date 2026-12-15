# Chapter 6: Duplication and Abstraction

*Duplication is cheaper than the wrong abstraction.*

Three people have asked the same question now, and one of them is paying for a beta: *"Could it do
podcasts too?"*

The founder opens the project in Finder, clicks `Sources/Features/Music/`, and rests a finger on
⌘C. Four files, a find-and-replace from "Track" to "Podcast", and a second tab by lunchtime.

They don't press it. Every fix the music screen has had, from the line limit to the spinner over the
error, would have to be found and made twice, and a copy would carry every music decision along
with it, wanted or not. So the cursor moves to `.claude/skills/` instead. There are four skills and
five laws in there, and an assistant that follows them. *Add podcasts, and don't duplicate
anything.*

That turns out to be the more expensive mistake.

## Where we are

Chapter 5 gave the screen a view model and made two bugs impossible to write:

```text
ch05-view-models/
├── CLAUDE.md                            # five laws; lists add-model, add-endpoint, extract-subview, add-view-model
├── .claude/skills/
├── project.yml
├── Sources/
│   ├── App/MedleyApp.swift              # builds the client and the view model, shows the screen
│   ├── Features/Music/
│   │   ├── MusicSearchViewModel.swift   # query + one ViewState; search; errors → messages
│   │   ├── TrackRowModel.swift          # one row, every value preformatted
│   │   ├── MusicSearchView.swift        # switch over state; five previews, one per state
│   │   └── TrackRow.swift               # draws a TrackRowModel; formats nothing
│   ├── DesignSystem/ArtworkView.swift
│   ├── Models/Track.swift
│   └── Networking/
└── Tests/MedleyTests/                   # 28 tests in 4 suites, no network
```

| # | Job the view is doing | Where it lives in Chapter 5 | Retired in |
|---|---|---|---|
| 1 | ~~Parse API responses~~ | ~~six `item["…"]` casts~~ → `Track` + `SearchResponse` | Ch 2 — Models |
| 2 | ~~Talk to the network~~ | ~~`search()`: URL, `URLSession`, status check~~ → `SearchClient` + `ITunesAPIClient` | Ch 3 — Networking |
| 3 | ~~Render every pixel of the screen~~ | ~~one 70-line `body`~~ → `MusicSearchView` + `TrackRow` + `ArtworkView` | Ch 4 — View Composition |
| 4 | ~~Shape data for display + hold screen state~~ | ~~seven `@State`s, inline formatting~~ → `MusicSearchViewModel` + `TrackRowModel` | Ch 5 — View Models |
| 5 | Be the whole app | `MedleyApp` builds the client and view model, shows `MusicSearchView` | Ch 6 — Duplication and Abstraction |
| 6 | Define the app's look | a thumbnail size and corner radius in `ArtworkView`, a few modifiers | Ch 7 — Design Tokens |
| 7 | Decide where to go next | `openURL` in `MusicSearchView`'s row button | Ch 8 — Coordinators |
| 8 | Log, track, report, and flag | three `print`s in the view model, one in the view; the explicit flag at startup | Ch 9 — Cross-Cutting Services |
| 9 | Describe the project itself | the file tree is starting to be the map | Ch 10 — Project Generation |

Chapter 5 ended with the choice this chapter has to make: copy the Music folder, or generalize it.

## The pain

The founder asks the assistant for podcasts, "without duplicating anything", and the assistant
delivers. It's a confident, tidy-looking spike across nine files. The podcast search results come
back from the same iTunes endpoint with the same keys (`trackId`, `trackName`, `artistName`,
`trackTimeMillis`), so the spike decodes podcasts *as tracks*: `searchSongs` grows a `media`
parameter, and both screens get the same `[Track]`. Then it generalizes everything above the model:

```swift
// The spike. Not in the repository: it was thrown away.
@Observable @MainActor
final class SearchViewModel<Item: Identifiable & Equatable> {
    enum ViewState: Equatable { case idle, loading, loaded([MediaRowModel]), empty(term: String), failed(message: String) }
    init(client: any SearchClient, media: SearchMedia, emptyTitle: String, emptySymbol: String) { … }
    …
}

struct MediaRow: View {
    let row: MediaRowModel
    var thumbnailSize: CGFloat = 56
    var spacing: CGFloat = 12
    var showsDuration = true
    var showsYear = true
    var subtitleLineLimit = 1
    var placeholderSymbol = "music.note"
    …
}
```

It builds, the tab appears, and a search for "song exploder" fills the list. Every row looks like
this:

```text
[art]  Song Exploder                                    0:01
       Hrishikesh Hirway
       Song Exploder
       2026
```

None of those last three lines are true. The API puts a `trackTimeMillis` of 1,475 on a podcast,
and it isn't the length of anything, so the shared row model formats it, faithfully, as one second.
`collectionName` repeats the show's title where a song's album would go. And `releaseDate` on a
podcast is the date of its *latest episode*, so "2026" is the week the show last published, not the
year it began.

Each one is fixable with another parameter. `showsDuration: false` already exists, so the podcast
tab passes it. Then the album line needs a `showsAlbum`, and the year needs either a
`showsYear: false` or a `yearMeans:` enum. The episode count, the one thing a podcast row should
show, needs a field `Track` doesn't have, so `MediaRowModel` grows an `episodes: String?` that is
always `nil` for music. Count the knobs: six on the row, four on the view model, and two more coming.
And every one of them is a decision about *one* feature, stored in a type that serves *both*.

The bill arrives in the tests. All sixteen of Chapter 5's view-model and row-model tests now say
`SearchViewModel<Track>` and `MediaRowModel`. A change to how *music* formats a duration is a change
to a type the podcast tab renders through, and the music tests can't tell you whether podcasts
still look right, because they don't run podcasts. Two features have been welded together by the
fact that their JSON happens to share key names.

The founder runs `git restore .` and the spike is gone. The lesson isn't that ⌘C was right after all.
A blind copy carries "Search for a Song", `music.note`, and `media=music` into a feature that is
none of those things. But the generic version was worse. It *looked* like less code, and it
was more coupling. What's needed is a judgment for each piece: is this one thing used twice, or two
things that look alike today?

## The extraction

**Duplication is cheaper than the wrong abstraction.** Two copies of a view model cost a fix made
twice. One wrong abstraction costs every future change to either feature, plus the day someone has
to pull it apart again. So the founder makes the call piece by piece, starting with the folders.

**First, a feature is a folder.** Music already lives in `Sources/Features/Music/`: its screen, its
view model, its row, and its row model, side by side. Podcasts gets the same shape, file for file:

```text
Sources/Features/
├── Music/
│   ├── MusicSearchView.swift  MusicSearchViewModel.swift
│   └── TrackRow.swift         TrackRowModel.swift
└── Podcasts/
    ├── PodcastsView.swift     PodcastsViewModel.swift
    └── PodcastRow.swift       PodcastRowModel.swift
```

That's the most important line in this chapter, and it's a folder listing. Someone who knows one
feature can find anything in the other without searching. It's also the seam Part II will one day
cut along: each of these folders becomes a module of its own. Nothing in Part I needs that yet, so
for now a folder is only a folder, but it's the right folder.

**Second, the data gets its own model.** Same API, same keys, but a different thing. A podcast
decodes into a `Podcast`, following `add-model`:

```swift
// Sources/Models/Podcast.swift
/// A podcast show from the iTunes Search API (`media=podcast`, `entity=podcast`).
///
/// Property names match the API's JSON keys, as `Track`'s do. Several keys are even the
/// same keys, but they don't mean the same thing: `trackName` here is a *show*, `trackCount`
/// is its episodes, and the API's `trackTimeMillis` for a podcast is noise, so it isn't
/// decoded. Same wire names, different model.
struct Podcast: Decodable, Identifiable {
    let trackId: Int
    /// The show's title.
    let trackName: String
    /// The publisher.
    let artistName: String
    let primaryGenreName: String?
    /// How many episodes the show has.
    let trackCount: Int?
    /// The largest cover the API offers; the row decides how big to draw it.
    let artworkUrl600: URL?
    /// The show's page on Apple Podcasts.
    let trackViewUrl: URL?

    var id: Int { trackId }
}
```

Seven fields, decoded from a payload that sends over thirty. There's no `trackTimeMillis`, no
`collectionName`, and no `releaseDate`. The three lies in the spike's row can't happen here, because
the data they came from never gets past the boundary.

**Third, the network is shared.** This is the piece that really *is* one thing. Songs and podcasts
come from the same endpoint, with the same storefront, page size, and explicit-content rule, in the
same envelope, failing in the same ways. Following `add-endpoint`, `SearchClient` gains a method,
because there's finally a caller that needs it:

```swift
// Sources/Networking/SearchClient.swift
protocol SearchClient {
    func searchSongs(matching term: String) async throws -> [Track]

    /// Podcast shows matching `term`, in the order the catalog ranks them.
    /// - Throws: `SearchError`, and nothing else.
    func searchPodcasts(matching term: String) async throws -> [Podcast]
}
```

Inside `ITunesAPIClient`, the song search's body becomes the shared path, and both searches call it:

```swift
// Sources/Networking/ITunesAPIClient.swift
func searchSongs(matching term: String) async throws -> [Track] {
    try await results(from: songSearchURL(for: term))
}

func searchPodcasts(matching term: String) async throws -> [Podcast] {
    try await results(from: podcastSearchURL(for: term))
}

func podcastSearchURL(for term: String) -> URL {
    searchURL(for: term, media: "podcast", entity: "podcast")
}
```

The private `searchURL(for:media:entity:)` holds the six query items that used to be in
`songSearchURL`, and `results(from:)` holds the send, status check, decode, and error mapping, now
generic over what it decodes. `SearchResponse` becomes `SearchResponse<Item: Decodable>` for the same
reason. The envelope `{ "resultCount": …, "results": […] }` is one wire format, so it gets one type.
Swift doesn't allow a stored `static let` on a generic type, so the one decoder moves to a file-private
constant that `SearchResponse.decoder` returns. Both features still decode through exactly one
`JSONDecoder`.

Notice what made this sharing safe. It's not that the code looked similar. It's that the two
searches change *for the same reasons*. If Apple moves the endpoint, adds a required parameter, or
changes how a 503 looks, both features need the change, together. That's the test for sharing.

**Fourth, the view model is duplicated.** `PodcastsViewModel` is `MusicSearchViewModel`'s shape,
written out again:

```swift
// Sources/Features/Podcasts/PodcastsViewModel.swift
@Observable
@MainActor
final class PodcastsViewModel {
    enum ViewState: Equatable {
        case idle
        case loading
        case loaded([PodcastRowModel])
        case empty(term: String)
        case failed(message: String)
    }
    …
    func search() async {
        …
        state = .loading
        do {
            let podcasts = try await client.searchPodcasts(matching: term)
            state = podcasts.isEmpty ? .empty(term: term) : .loaded(podcasts.map(PodcastRowModel.init(podcast:)))
        } catch {
            state = .failed(message: error.localizedDescription)
        }
    }
}
```

Diff it against the music view model and 24 lines change, 11 out and 13 in: names, the row type,
the client method, the log messages, and a doc comment saying the copy is on purpose. The rest is
identical, and that's deliberate.
The identical parts are *Chapter 5's standard*, the one-enum state machine, and a standard is meant to
be repeated. It's no more a candidate for extraction than "every file starts with `import`".

Could the two collapse into a `SearchViewModel<Row>`? Here's what would have to be true first, and
none of it is yet:

- **A third screen** with the same five states and the same search-on-submit behaviour. Two
  examples can't show which parts vary. With two, you're guessing the axis; with three, you can see
  it.
- **Differences that are data, not flags.** If the only differences are a client method and a row
  mapping, both closures, a generic can hold them. The first time it needs a `Bool` to behave
  differently for one feature (`clearsResultsOnEmptyQuery`, `debounces`), it's two types pretending
  to be one.
- **A reason to change them together.** If the product wants music and podcasts to behave
  identically *forever*, sharing protects that. Nobody has said so, and the next chapters (a detail
  screen for tracks, analytics events per feature) say the opposite.

**Fifth, the rows are duplicated too.** `PodcastRow` follows `extract-subview`, and it draws a
different thing: no duration, no year, and a details line where a track has its album.

```swift
// Sources/Features/Podcasts/PodcastRow.swift
struct PodcastRow: View {
    let row: PodcastRowModel

    var body: some View {
        HStack(spacing: 16) {
            ArtworkView(url: row.artworkURL, size: 64)

            VStack(alignment: .leading) {
                Text(row.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(row.publisher)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let details = row.details {
                    Text(details)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }
}
```

`TrackRow` and `PodcastRow` look alike today: artwork on the left, a headline, secondary text
below. The spike's `MediaRow` showed what merging them costs: six configuration parameters, and a
row model with fields that are always `nil` for one of its callers. They will drift further apart,
too. A track row will get a play button for previews; a podcast row will get a "new episode" badge.
Each of those is a one-file change to a row that knows its feature, or another flag on a row that
knows both.

`ArtworkView` is the exception, and the rule explains it. It's already shared, and it stays shared,
because it's a *component*. It takes a URL and draws a square, and it knows nothing about tracks or
podcasts. It gains one parameter, `size`, which is a value rather than a mode. `TrackRow` passes 56,
as before.

The episode count is formatted where every formatted value lives, in the row model, under Law 5:

```swift
// Sources/Features/Podcasts/PodcastRowModel.swift
extension PodcastRowModel {
    init(podcast: Podcast) {
        id = podcast.trackId
        title = podcast.trackName
        publisher = podcast.artistName
        let parts = [podcast.primaryGenreName, Self.episodes(podcast.trackCount)]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        details = parts.isEmpty ? nil : parts.joined(separator: " · ")
        artworkURL = podcast.artworkUrl600
        link = podcast.trackViewUrl
    }

    /// "1 episode", "384 episodes". A show with no episodes yet has nothing worth counting.
    private static func episodes(_ count: Int?) -> String? {
        guard let count, count > 0 else { return nil }
        return count == 1 ? "1 episode" : "\(count.formatted()) episodes"
    }
}
```

**Last, the app stops being one screen.** `RootView` puts the features in tabs, and does nothing
else:

```swift
// Sources/App/RootView.swift
struct RootView: View {
    let music: MusicSearchViewModel
    let podcasts: PodcastsViewModel

    var body: some View {
        TabView {
            MusicSearchView(viewModel: music)
                .tabItem { Label("Music", systemImage: "music.note") }
            PodcastsView(viewModel: podcasts)
                .tabItem { Label("Podcasts", systemImage: "mic") }
        }
    }
}
```

`MedleyApp` builds one client and hands it to both view models. One client, because there's one
API; two view models, because there are two screens:

```swift
// Sources/App/MedleyApp.swift
@main
struct MedleyApp: App {
    @State private var musicSearch: MusicSearchViewModel
    @State private var podcasts: PodcastsViewModel

    init() {
        let client = MedleyApp.makeSearchClient()
        _musicSearch = State(initialValue: MusicSearchViewModel(client: client))
        _podcasts = State(initialValue: PodcastsViewModel(client: client))
    }

    var body: some Scene {
        WindowGroup {
            RootView(music: musicSearch, podcasts: podcasts)
        }
    }
    …
}
```

The app owns both view models, so switching tabs keeps each tab's search. The music screen's title
changes from "Medley" to "Music", since the tab bar is now what says which app you're in. Apart from
that title and the `size: 56` passed to `ArtworkView`, nothing in `Features/Music/` changed. That's
the result to compare with the spike, which rewrote every file in the folder.

Here is the whole judgment in one table:

| Shared, because it's one thing | Duplicated, because it only looks alike |
|---|---|
| `SearchClient` + `ITunesAPIClient`: one API | `MusicSearchViewModel` / `PodcastsViewModel` |
| `SearchResponse<Item>` + its decoder: one envelope | each view model's nested `ViewState` |
| `SearchError`: one way to fail | `TrackRowModel` / `PodcastRowModel` |
| `ArtworkView`: a component that takes values | `TrackRow` / `PodcastRow` |
| `FakeSearchClient`: the fake for the shared client | `Track` / `Podcast`, despite the matching keys |

## Prove it

The spike was "done" when the tab appeared and the list filled. It was also wrong on every row, and
no test noticed, because no test ran a podcast through it. **A feature is not done when it renders;
it's done when its tests pass.**

Podcasts arrives with a suite for each layer, each written by the skill that owns that layer.
Decoding runs a response saved from a real search, including the key that fooled the spike:

```swift
/// A podcast result reuses song keys with different meanings. The real fixture carries a
/// `trackTimeMillis` of 1,475 — not a duration of anything. A model shared with `Track`
/// would decode it and show "0:01"; `Podcast` doesn't decode it at all.
@Test func songOnlyKeysInAPodcastResultAreIgnored() throws {
    let data = try fixtureData("podcast_search_response")
    let raw = try JSONSerialization.jsonObject(with: data) as? [String: Any]
    let first = (raw?["results"] as? [[String: Any]])?.first
    #expect(first?["trackTimeMillis"] as? Int == 1475)

    #expect(try decode(data).count == 2)
}
```

The client tests gain the podcast request, checking that it uses the same storefront and rules
with different `media` and `entity`, plus a round trip through `StubURLProtocol` and a 503 that maps
exactly as a song search's does. The row model gets its formatting decisions pinned down:

```swift
@Test func detailsJoinGenreAndEpisodeCount() {
    #expect(PodcastRowModel(podcast: .songExploder).details == "Music · 384 episodes")
}

@Test func oneEpisodeIsSingular() {
    #expect(PodcastRowModel(podcast: .with(genre: nil, episodes: 1)).details == "1 episode")
}

/// A brand-new show reports zero episodes. "0 episodes" reads like an error; say nothing.
@Test func zeroEpisodesShowsOnlyTheGenre() {
    #expect(PodcastRowModel(podcast: .with(genre: "Comedy", episodes: 0)).details == "Comedy")
}
```

And `PodcastsViewModelTests` walks the same nine states and transitions as the music suite: idle,
blank query, only loading in flight, results, empty, failure, retry after failure, failure after
success, and clearing the query. It's a copy, and it's meant to be one. Each suite says what *its*
screen does, so the day the two screens diverge, the suites diverge with them and neither one lies.
One test has no music counterpart, because it guards the one wiring mistake a copy invites:

```swift
/// It searches podcasts, not songs: a song result set here would be a wiring bug.
@Test func resultsBecomeLoadedRows() async {
    let client = FakeSearchClient(result: .failure(.unreachable), podcastResult: .success([.songExploder]))
    let viewModel = PodcastsViewModel(client: client)
    viewModel.query = "  song exploder "

    await viewModel.search()

    #expect(client.searchedTerms == ["song exploder"])
    #expect(viewModel.state == .loaded([PodcastRowModel(podcast: .songExploder)]))
}
```

The fake is shared, like the client it stands in for. `FakeSearchClient` gains a `podcastResult`
next to its `result`, and both searches record into the same `searchedTerms` and pause on the same
`whileSearching`. Every existing music test runs unchanged; the only edit to an old test file is
the decoding helper's one line, which now says `SearchResponse<Track>`.

```text
✔ Test run with 48 tests in 7 suites passed after 0.037 seconds.
```

Twenty new tests: three for decoding, three for the client, nine for the view model, and five for
the row model. Music's twenty-eight still pass, with that one-line helper change the only edit,
which is the strongest sign that the second feature didn't touch the first.

## Codify it

Law 6:

```diff
+6. **Duplication is cheaper than the wrong abstraction.** Every feature gets its own folder under
+   `Sources/Features/`, in the same shape as the others. Share what is the same thing (the
+   `SearchClient`, the response envelope, components that take values); duplicate what only looks
+   alike (view models, state enums, rows, display models). Don't extract a shared type until three
+   real uses vary in the same named ways, and never add a flag so one type can serve two features.
+   We learned this from a generic media row that needed six configuration parameters and showed
+   every podcast as one second long.
```

The skill is the book's first *composite*. Every earlier skill describes how to make one kind of
thing. `add-feature` describes the order to make them in, which existing skill makes each one, and
the share-or-duplicate calls none of them can make. It doesn't restate the other four. It names them
and defers to them:

```markdown
---
name: add-feature
description: Use when adding a new feature to a SwiftUI app (a new tab, a new kind of content, a
  new top-level screen), or when a feature is being copied from an existing one. Composes
  add-model, add-endpoint, add-view-model, and extract-subview, and covers the feature folder,
  what to share, what to duplicate, and the tests that say the feature is done.
---

# add-feature

A composite skill. It decides the shape and the order of the work and makes the share-or-duplicate
calls; the four skills it names do the work itself. Don't restate them; follow them.

## Best practices

**The shape**

1. **One folder per feature, the same shape in every feature** …
2. **The top level only places features.** …
3. **The app entry point builds shared dependencies once** …

**The work, in order, by delegation**

4. **The data:** follow `add-model` …
5. **The call:** follow `add-endpoint`. If the feature uses an API the app already talks to, add a
   method to the existing client contract; don't create a second client for the same API.
6. **The screen's state:** follow `add-view-model` …
7. **The rows and pieces:** follow `extract-subview` …

**Share or duplicate — the judgment calls**

8. **Share what is the same thing:** the API client, the response envelope, the decoder …
9. **Duplicate what only looks alike:** view models, state enums, rows, and display models. Copy the
   *structure*, then edit the copy for the new feature. Never add a parameter to the old one so it
   can serve both.
10. **Rule of three.** …
11. **Matching field names don't mean matching meaning.** …
12. **Leave nothing borrowed in the copy:** strings, icons, placeholder text, preview data, and
    query parameters from the old feature are all wrong in the new one until checked.
13. **Say which calls were made.** … Ask the person when a call is close; the skills produce
    scaffolding, not taste.

**Done means tested**

14. **A feature is done when its tests pass, not when it renders** …

## Acceptance checks
…
- [ ] No type takes a flag or configuration parameter to serve two features; no generic view model
      or generic row was introduced.
…
```

The Podcasts code in this chapter is the skill's first run. After the spike, the founder asks
again, with the skill this time:

> **Founder:** Add podcasts as a second tab.
>
> **Assistant:** That's a new feature, so I'm following `add-feature`, with `Sources/Features/Music/`
> as the shape to copy.
>
> 1. **`add-model`** — `Podcast`, from a response I saved from a live search into
>    `Fixtures/podcast_search_response.json`. The payload reuses song keys:
>    `trackTimeMillis` is 1,475 on a show, and `collectionName` repeats its title. I'm not decoding
>    either; the decoding tests say why.
> 2. **`add-endpoint`** — same API, so `searchPodcasts(matching:)` goes on the existing
>    `SearchClient`, not a new client. Both searches now share one request builder and one decode
>    path; `SearchResponse` becomes generic over its results. The song tests pass unchanged.
> 3. **`add-view-model`** — `PodcastsViewModel` and `PodcastRowModel`, with the same five states
>    as music and their own suite. I didn't make a shared generic view model (rule 10: there are
>    two screens, not three).
> 4. **`extract-subview`** — `PodcastRow`, separate from `TrackRow`, with contrived-state previews.
>    It reuses `ArtworkView`, which needs a `size` parameter; that's the only change to a shared
>    component.
>
> **Calls I made:** shared the client, the envelope, the error type, the fake, and `ArtworkView`;
> duplicated the view model, the state enum, the row, and the row model. **One for you:**
> `ArtworkView` shows a music note when a show has no cover. Keep it, or give podcasts their own
> symbol?
>
> **Founder:** Keep the note for now.
>
> 48 of 48 pass.

Look at who did what. The skills produced the scaffolding: four files in the right folder in the
right shape, a fixture, twenty tests, previews for every state, and a client change that didn't
disturb the music feature. That's the bulk of the typing, and the part a person gets wrong when
they're tired. The founder made the calls: one client, not a generic view model, separate rows, and
the music-note placeholder. The skill could *ask* about each of those, because rule 13 tells it to
say what it decided. It couldn't decide them on the evidence alone, because the evidence (two
features that look alike) points both ways.

**Skills encode standards; they don't replace taste.** The spike is what happens when an assistant
has the standards and no one exercises the taste.

## The ledger

| # | Job the view is doing | Where it lives today | Retired in |
|---|---|---|---|
| 1 | ~~Parse API responses~~ | ~~six `item["…"]` casts~~ → `Track` + `Podcast` + `SearchResponse<Item>` | Ch 2 — Models |
| 2 | ~~Talk to the network~~ | ~~`search()`: URL, `URLSession`, status check~~ → `SearchClient` + `ITunesAPIClient` | Ch 3 — Networking |
| 3 | ~~Render every pixel of the screen~~ | ~~one 70-line `body`~~ → screens, rows, and `ArtworkView` | Ch 4 — View Composition |
| 4 | ~~Shape data for display + hold screen state~~ | ~~seven `@State`s, inline formatting~~ → a view model and row model per feature | Ch 5 — View Models |
| 5 | ~~Be the whole app~~ | ~~`MedleyApp` shows `MusicSearchView`~~ → `RootView` tabs + `Sources/Features/{Music,Podcasts}/` | **Retired in this chapter** |
| 6 | Define the app's look | bare sizes and spacing in `TrackRow`, `PodcastRow`, and `ArtworkView` | Ch 7 — Design Tokens |
| 7 | Decide where to go next | `openURL` in both screens' row buttons | Ch 8 — Coordinators |
| 8 | Log, track, report, and flag | six `print`s across two view models, two in views; the explicit flag at startup | Ch 9 — Cross-Cutting Services |
| 9 | Describe the project itself | the file tree is the map, and it has two features now | Ch 10 — Project Generation |

## Is this worth it yet?

Yes for the folder and the shared client; *yes, for now* for the duplication. Be honest about both.

What it bought: a second feature that changed the first one by a title and an argument. Music's 28
tests ran without a change to a single assertion. There's a podcast row that shows what a podcast is (publisher, genre, episodes)
and nothing a song left behind. The folder shape means the next feature has a template, and Part II
has a seam. The spike, for comparison, touched every Music file, needed twelve knobs, and was wrong
on every row it drew.

What it cost: about 300 new lines of production code, and two-thirds of them mirror a Music file.
That's real, and it has a real price. A fix to search *behaviour* now has to be made twice. Chapter
5's third exercise, clearing the field while a search is in flight, is now a bug in two view models,
and the fix will be two edits and two tests. The test suites are duplicated too. The bet is that
the two screens will change *apart* more often than *together*. If that bet turns out wrong, the
evidence will be in the git log: the same commit touching both folders, over and over. That's
the signal to extract, and by then there will be a third example to extract from.

The cost of being wrong in the other direction is higher. Duplication is easy to see and cheap to
remove later: you diff two files and pull out what's identical. A wrong abstraction is hard to see,
because it looks like good engineering, and expensive to remove. You have to find every flag, split
every caller, and re-test both features, usually under deadline, because it's blocking a change to
one of them.

## The trap this leaves open

Put the two rows side by side in the canvas.

```swift
// TrackRow                                  // PodcastRow
HStack(spacing: 12) {                        HStack(spacing: 16) {
    ArtworkView(url: …, size: 56)                ArtworkView(url: …, size: 64)
```

Music's thumbnail is 56 points with 12 points of spacing. Podcasts' is 64 with 16. Switch tabs in
the running app and the list visibly shifts, the text jumping right by twelve points.

Nobody decided that. The 56 and the 12 came from Chapter 1, typed once into a prototype. The 64 and
the 16 came from a copied row and a reasonable local tweak: cover art looked a little small, so it
grew, and the spacing grew to match. Nothing in the code says which pair is right, or whether
they're *supposed* to differ. A reader can't tell a decision from an accident, and neither can the
founder.

Duplicating the row's *structure* was correct, and this chapter would make the same call again. But
the rows also duplicated their *numbers*, and numbers can't drift apart and still mean anything.
Two features choosing different layouts is fine; two features disagreeing about what "a thumbnail"
is, by accident, is not. Row 6, **defining the app's look**, is next, along with the first designer
to see the app.

## Hands-on

The code for this chapter is in
[`code/part-1-architecture/ch06-duplication-and-abstraction`](../code/part-1-architecture/ch06-duplication-and-abstraction/).
You need a Mac with Xcode 16.3 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
cd code/part-1-architecture/ch06-duplication-and-abstraction
xcodegen generate
open Medley.xcodeproj
```

Run the app (⌘R). Search for a song in **Music**, switch to **Podcasts**, search for a show, then
switch back: each tab keeps its own search. Open `TrackRow.swift` and `PodcastRow.swift` and compare
their previews. The tests:

```bash
xcodebuild test -project Medley.xcodeproj -scheme Medley \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Forty-eight tests in seven suites, in well under a tenth of a second. To see exactly what this
chapter changed:

```bash
diff -r code/part-1-architecture/ch05-view-models code/part-1-architecture/ch06-duplication-and-abstraction
```

### Exercises

1. **Read the duplicate.** Diff `MusicSearchViewModel.swift` against `PodcastsViewModel.swift`.
   List every line that differs. If you had to write `SearchViewModel<Row>`, which of those lines
   would become parameters, and which would become flags? Any flag is the abstraction telling you
   it's wrong.
2. **Build the wrong abstraction on purpose.** On a branch, write one `MediaRow` that draws both a
   `TrackRowModel` and a `PodcastRowModel`. Count its parameters. Then add a "new episode" badge to
   podcast rows only, and count again.
3. **Fix a bug twice.** Chapter 5's third exercise left a gap: clear the search field while a search
   is in flight, and the response lands on an idle screen. Fix it in both view models with a test in
   each. How much of the second fix did you copy from the first, and would you extract it now? (Two
   features, one shared fix: rule 10 says not yet. Do you agree?)

---

> **Next:** Chapter 7 — Design Tokens. *A value used twice is a token.*
