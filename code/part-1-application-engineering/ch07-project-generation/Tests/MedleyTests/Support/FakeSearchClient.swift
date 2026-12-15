@testable import Medley

/// A `SearchClient` that answers with whatever the test sets, and records what it was asked.
///
/// Both features share the real client, so they share this fake too: one result per kind
/// of search, one record of every term asked.
///
/// `whileSearching` runs after the request is made but before it answers — the moment a
/// real user is staring at the screen — so a test can look at the view model mid-search.
final class FakeSearchClient: SearchClient, @unchecked Sendable {
    /// What every song search returns or throws.
    var result: Result<[Track], SearchError>
    /// What every podcast search returns or throws.
    var podcastResult: Result<[Podcast], SearchError>
    /// What every track lookup returns or throws.
    var lookupResult: Result<Track, SearchError> = .failure(.notFound)
    /// Every ID looked up, in order.
    private(set) var lookedUpIDs: [Int] = []
    /// Runs while a search is in flight, on the main actor.
    var whileSearching: (@MainActor () -> Void)?
    /// Every term searched, of either kind, in order.
    private(set) var searchedTerms: [String] = []

    init(result: Result<[Track], SearchError> = .success([]),
         podcastResult: Result<[Podcast], SearchError> = .success([])) {
        self.result = result
        self.podcastResult = podcastResult
    }

    func searchSongs(matching term: String) async throws -> [Track] {
        try await answer(term, with: result)
    }

    func searchPodcasts(matching term: String) async throws -> [Podcast] {
        try await answer(term, with: podcastResult)
    }

    func lookupTrack(id: Int) async throws -> Track {
        lookedUpIDs.append(id)
        return try lookupResult.get()
    }

    private func answer<Item>(_ term: String, with result: Result<[Item], SearchError>) async throws -> [Item] {
        searchedTerms.append(term)
        if let whileSearching {
            await whileSearching()
        }
        return try result.get()
    }
}
