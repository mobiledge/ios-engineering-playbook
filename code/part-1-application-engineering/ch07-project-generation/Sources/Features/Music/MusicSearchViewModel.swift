import Foundation
import Observation

/// The music search screen's state and behaviour, with no SwiftUI in it.
///
/// It owns the query and exactly one `ViewState`, fetches through the `SearchClient` it's handed,
/// and turns tracks into rows ready to draw. `MusicSearchView` renders `state` and forwards what
/// the user does; it decides nothing.
@Observable
@MainActor
final class MusicSearchViewModel {
    /// Everything the screen can show. One value at a time, so "loading *and* failed"
    /// or "failed over old results" can't be represented.
    enum ViewState: Equatable {
        case idle
        case loading
        case loaded([TrackRowModel])
        case empty(term: String)
        case failed(message: String)
    }

    var query = "" {
        didSet {
            if query.isEmpty { state = .idle }
        }
    }

    private(set) var state: ViewState

    private let client: any SearchClient
    private let logger: any Logger
    private let analytics: any AnalyticsTracker
    private let locale: Locale
    /// The tracks behind the loaded rows, so a tap can hand on the whole song.
    private var tracks: [Track] = []

    /// - Parameter state: where the screen starts. Previews pass one; the app uses `.idle`.
    init(client: any SearchClient, logger: any Logger, analytics: any AnalyticsTracker,
         locale: Locale, state: ViewState = .idle) {
        self.client = client
        self.logger = logger
        self.analytics = analytics
        self.locale = locale
        self.state = state
    }

    func search() async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return }

        logger.info("searching songs for \(term)")
        state = .loading

        do {
            let found = try await client.searchSongs(matching: term)
            tracks = found
            logger.info("got \(found.count) songs for \(term)")
            analytics.track("search", properties: ["kind": "music", "term": term, "results": String(found.count)])
            state = found.isEmpty ? .empty(term: term) : .loaded(found.map { TrackRowModel(track: $0, locale: locale) })
        } catch {
            logger.error("song search for \(term) failed: \(error)")
            state = .failed(message: error.localizedDescription)
        }
    }

    /// The song behind a row the user tapped.
    func track(forRowID id: Int) -> Track? {
        tracks.first { $0.trackId == id }
    }
}
