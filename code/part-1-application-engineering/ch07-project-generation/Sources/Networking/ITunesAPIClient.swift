import Foundation

/// `SearchClient` backed by Apple's iTunes Search API.
///
/// Everything it depends on arrives through `init` — the session to send requests on,
/// the locale that picks the storefront, and whether explicit results are allowed.
/// It reaches for no globals, so a test can hand it a stubbed session and a fixed locale.
struct ITunesAPIClient: SearchClient {
    private let session: URLSession
    private let country: String
    private let allowsExplicitResults: Bool

    init(session: URLSession, locale: Locale, allowsExplicitResults: Bool) {
        self.session = session
        // The storefront is the locale's *region* ("GB"). The full identifier ("en_GB")
        // is rejected by the API with HTTP 400.
        self.country = locale.region?.identifier ?? "US"
        self.allowsExplicitResults = allowsExplicitResults
    }

    func searchSongs(matching term: String) async throws -> [Track] {
        try await results(from: songSearchURL(for: term))
    }

    func searchPodcasts(matching term: String) async throws -> [Podcast] {
        try await results(from: podcastSearchURL(for: term))
    }

    func lookupTrack(id: Int) async throws -> Track {
        let tracks: [Track] = try await results(from: trackLookupURL(for: id))
        guard let track = tracks.first(where: { $0.trackId == id }) else { throw SearchError.notFound }
        return track
    }

    /// The request URL for looking up one song by ID. Pure, like the search URLs.
    func trackLookupURL(for id: Int) -> URL {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: String(id)),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "country", value: country),
        ]
        return components.url!
    }

    /// The request URL for a song search. Pure, so tests can check it without sending anything.
    func songSearchURL(for term: String) -> URL {
        searchURL(for: term, media: "music", entity: "song")
    }

    /// The request URL for a podcast search. Pure, like `songSearchURL(for:)`.
    func podcastSearchURL(for term: String) -> URL {
        searchURL(for: term, media: "podcast", entity: "podcast")
    }

    // MARK: - One endpoint, one way to call it

    /// Both searches hit the same endpoint with the same storefront, page size, and
    /// explicit-content rule. Only `media` and `entity` differ.
    private func searchURL(for term: String, media: String, entity: String) -> URL {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "media", value: media),
            URLQueryItem(name: "entity", value: entity),
            URLQueryItem(name: "country", value: country),
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "explicit", value: allowsExplicitResults ? "Yes" : "No"),
        ]
        return components.url!
    }

    /// Sends the request, checks the status, and decodes the envelope, mapping every
    /// failure to `SearchError` exactly once.
    private func results<Item: Decodable>(from url: URL) async throws -> [Item] {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw SearchError(transportError: error)
        }

        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw SearchError.badStatus(http.statusCode)
        }

        do {
            return try SearchResponse<Item>.decoder.decode(SearchResponse<Item>.self, from: data).results
        } catch {
            throw SearchError.unreadableResponse(reason: String(describing: error))
        }
    }
}
