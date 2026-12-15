import Foundation
import Testing
@testable import Medley

/// `TrackDetailViewModel`: saving and removing a song, and what that tells the rest of the app.
@MainActor
struct TrackDetailViewModelTests {
    @Test func savingPutsTheSongInTheLibraryAndTracksIt() {
        let store = InMemoryLibraryStore()
        let analytics = SpyAnalyticsTracker()
        let viewModel = makeViewModel(store: store, analytics: analytics)
        #expect(viewModel.state == .notSaved)

        viewModel.toggleSave()

        #expect(viewModel.state == .saved)
        #expect(store.savedTracks.map(\.trackId) == [Track.letDown.trackId])
        #expect(analytics.events == [.init(name: "track_saved", properties: ["track_id": "1097861834"])])
    }

    @Test func removingTakesItBackOut() {
        let store = InMemoryLibraryStore(savedTracks: [.letDown])
        let analytics = SpyAnalyticsTracker()
        let viewModel = makeViewModel(store: store, analytics: analytics)
        #expect(viewModel.state == .saved)

        viewModel.toggleSave()

        #expect(viewModel.state == .notSaved)
        #expect(store.savedTracks.isEmpty)
        #expect(analytics.events.map(\.name) == ["track_removed"])
    }

    @Test func theRowIsFormattedForDisplay() {
        #expect(makeViewModel().row.duration == "4:59")
    }

    private func makeViewModel(store: InMemoryLibraryStore? = nil,
                               analytics: SpyAnalyticsTracker = SpyAnalyticsTracker()) -> TrackDetailViewModel {
        TrackDetailViewModel(track: .letDown, store: store ?? InMemoryLibraryStore(), analytics: analytics,
                             logger: SpyLogger(), locale: .test)
    }
}
