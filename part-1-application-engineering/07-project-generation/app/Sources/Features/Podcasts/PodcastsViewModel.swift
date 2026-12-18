import Foundation
import Observation

/// The podcasts screen's state and behaviour, with no SwiftUI in it.
///
/// Its shape matches `MusicSearchViewModel` on purpose, and it shares no code with it on purpose
/// too: two screens that look alike today are free to change apart tomorrow.
@Observable
@MainActor
final class PodcastsViewModel {
    /// Everything the screen can show. One value at a time.
    enum ViewState: Equatable {
        case idle
        case loading
        case loaded([PodcastRowModel])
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

        logger.info("searching podcasts for \(term)")
        state = .loading

        do {
            let podcasts = try await client.searchPodcasts(matching: term)
            logger.info("got \(podcasts.count) podcasts for \(term)")
            analytics.track("search", properties: ["kind": "podcast", "term": term, "results": String(podcasts.count)])
            state = podcasts.isEmpty
                ? .empty(term: term)
                : .loaded(podcasts.map { PodcastRowModel(podcast: $0, locale: locale) })
        } catch {
            logger.error("podcast search for \(term) failed: \(error)")
            state = .failed(message: error.localizedDescription)
        }
    }
}
