import Foundation
import Testing
@testable import Medley

/// `PodcastsViewModel`, driven through every `ViewState` by the shared `FakeSearchClient`.
///
/// The same walk as `MusicSearchViewModelTests`, written out again rather than shared:
/// the screens may diverge, and each suite should say what its own screen does.
@MainActor
struct PodcastsViewModelTests {
    @Test func startsIdle() {
        let viewModel = PodcastsViewModel.make(client: FakeSearchClient())

        #expect(viewModel.state == .idle)
    }

    @Test func aBlankQueryDoesNotSearch() async {
        let client = FakeSearchClient()
        let viewModel = PodcastsViewModel.make(client: client)
        viewModel.query = "   "

        await viewModel.search()

        #expect(client.searchedTerms.isEmpty)
        #expect(viewModel.state == .idle)
    }

    @Test func showsOnlyLoadingWhileASearchIsInFlight() async {
        let client = FakeSearchClient(podcastResult: .success([.songExploder]))
        let viewModel = PodcastsViewModel.make(client: client)
        var stateMidSearch: PodcastsViewModel.ViewState?
        client.whileSearching = { stateMidSearch = viewModel.state }
        viewModel.query = "song exploder"

        await viewModel.search()

        #expect(stateMidSearch == .loading)
    }

    /// It searches podcasts, not songs: a song result set here would be a wiring bug.
    @Test func resultsBecomeLoadedRows() async {
        let client = FakeSearchClient(result: .failure(.unreachable), podcastResult: .success([.songExploder]))
        let viewModel = PodcastsViewModel.make(client: client)
        viewModel.query = "  song exploder "

        await viewModel.search()

        #expect(client.searchedTerms == ["song exploder"])
        #expect(viewModel.state == .loaded([PodcastRowModel(podcast: .songExploder, locale: .test)]))
    }

    @Test func noResultsIsEmptyForTheTermSearched() async {
        let viewModel = PodcastsViewModel.make(client: FakeSearchClient(podcastResult: .success([])))
        viewModel.query = "zzzzqqq"

        await viewModel.search()

        #expect(viewModel.state == .empty(term: "zzzzqqq"))
    }

    @Test func aFailureShowsTheErrorsMessage() async {
        let viewModel = PodcastsViewModel.make(client: FakeSearchClient(podcastResult: .failure(.offline)))
        viewModel.query = "song exploder"

        await viewModel.search()

        #expect(viewModel.state == .failed(message: SearchError.offline.localizedDescription))
    }

    @Test func retryingAfterAFailureShowsOnlyLoading() async {
        let client = FakeSearchClient(podcastResult: .failure(.offline))
        let viewModel = PodcastsViewModel.make(client: client)
        viewModel.query = "song exploder"
        await viewModel.search()

        client.podcastResult = .success([.songExploder])
        var stateMidRetry: PodcastsViewModel.ViewState?
        client.whileSearching = { stateMidRetry = viewModel.state }
        await viewModel.search()

        #expect(stateMidRetry == .loading)
        #expect(viewModel.state == .loaded([PodcastRowModel(podcast: .songExploder, locale: .test)]))
    }

    @Test func aFailureReplacesEarlierResults() async {
        let client = FakeSearchClient(podcastResult: .success([.songExploder]))
        let viewModel = PodcastsViewModel.make(client: client)
        viewModel.query = "song exploder"
        await viewModel.search()

        client.podcastResult = .failure(.badStatus(503))
        viewModel.query = "song exploder live"
        await viewModel.search()

        #expect(viewModel.state == .failed(message: SearchError.badStatus(503).localizedDescription))
    }

    @Test func clearingTheQueryReturnsToIdle() async {
        let viewModel = PodcastsViewModel.make(client: FakeSearchClient(podcastResult: .success([.songExploder])))
        viewModel.query = "song exploder"
        await viewModel.search()

        viewModel.query = ""

        #expect(viewModel.state == .idle)
    }
}

/// `PodcastRowModel(podcast:)`: everything a user reads in a podcast row, as plain strings.
struct PodcastRowModelTests {
    @Test func detailsJoinGenreAndEpisodeCount() {
        #expect(PodcastRowModel(podcast: .songExploder, locale: .test).details == "Music · 384 episodes")
    }

    @Test func oneEpisodeIsSingular() {
        #expect(PodcastRowModel(podcast: .with(genre: nil, episodes: 1), locale: .test).details == "1 episode")
    }

    /// A brand-new show reports zero episodes. "0 episodes" reads like an error; say nothing.
    @Test func zeroEpisodesShowsOnlyTheGenre() {
        #expect(PodcastRowModel(podcast: .with(genre: "Comedy", episodes: 0), locale: .test).details == "Comedy")
    }

    @Test func noGenreAndNoCountShowsNoDetails() {
        #expect(PodcastRowModel(podcast: .with(genre: nil, episodes: nil), locale: .test).details == nil)
    }

    @Test func everythingElsePassesThroughUnchanged() {
        let row = PodcastRowModel(podcast: .songExploder, locale: .test)

        #expect(row.id == 788_236_947)
        #expect(row.title == "Song Exploder")
        #expect(row.publisher == "Hrishikesh Hirway")
        #expect(row.artworkURL == Podcast.songExploder.artworkUrl600)
        #expect(row.link == Podcast.songExploder.trackViewUrl)
    }
}

extension Podcast {
    /// A real result, as decoded from this chapter's fixture.
    static let songExploder = Podcast(
        trackId: 788_236_947, trackName: "Song Exploder", artistName: "Hrishikesh Hirway",
        primaryGenreName: "Music", trackCount: 384,
        artworkUrl600: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Podcasts221/v4/05/7b/35/057b3588-c74c-0334-d8ef-c6b8166d4afc/mza_12324100546486323942.jpg/600x600bb.jpg"),
        trackViewUrl: URL(string: "https://podcasts.apple.com/us/podcast/song-exploder/id788236947?uo=4"))

    static func with(genre: String?, episodes: Int?) -> Podcast {
        Podcast(trackId: 1, trackName: "Show", artistName: "Host", primaryGenreName: genre,
                trackCount: episodes, artworkUrl600: nil, trackViewUrl: nil)
    }
}
