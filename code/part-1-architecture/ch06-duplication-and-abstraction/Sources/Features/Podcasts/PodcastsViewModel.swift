import Foundation
import Observation

/// The podcasts screen's state and behaviour, with no SwiftUI in it.
///
/// It owns the query and exactly one `ViewState`, fetches through the `SearchClient`
/// it's handed, and turns podcasts into rows ready to draw. `PodcastsView` renders
/// `state` and forwards what the user does; it decides nothing.
///
/// Its shape matches `MusicSearchViewModel` on purpose, and it shares no code with it
/// on purpose too: two screens that look alike today are free to change apart tomorrow.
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

    /// - Parameter state: where the screen starts. Previews pass one; the app uses `.idle`.
    init(client: any SearchClient, state: ViewState = .idle) {
        self.client = client
        self.state = state
    }

    func search() async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return }

        print("searching podcasts for \(term)")
        state = .loading

        do {
            let podcasts = try await client.searchPodcasts(matching: term)
            print("got \(podcasts.count) podcasts")
            state = podcasts.isEmpty ? .empty(term: term) : .loaded(podcasts.map(PodcastRowModel.init(podcast:)))
        } catch {
            print("podcast search error: \(error)")
            state = .failed(message: error.localizedDescription)
        }
    }
}
