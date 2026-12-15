import Foundation
import Testing
@testable import Medley

/// `LibraryViewModel`: the Library tab always shows exactly what the store holds.
@MainActor
struct LibraryViewModelTests {
    @Test func anEmptyLibraryIsEmpty() {
        #expect(makeViewModel(store: InMemoryLibraryStore()).state == .empty)
    }

    @Test func savedSongsBecomeRows() {
        let viewModel = makeViewModel(store: InMemoryLibraryStore(savedTracks: [.letDown]))

        #expect(viewModel.state == .loaded([TrackRowModel(track: .letDown, locale: .test)]))
        #expect(viewModel.track(forRowID: Track.letDown.trackId) == .letDown)
    }

    @Test func clearingEmptiesTheLibraryAndTracksHowManyWereCleared() {
        let store = InMemoryLibraryStore(savedTracks: [.letDown])
        let analytics = SpyAnalyticsTracker()
        let viewModel = makeViewModel(store: store, analytics: analytics)

        viewModel.clearLibrary()

        #expect(viewModel.state == .empty)
        #expect(analytics.events == [.init(name: "library_cleared", properties: ["count": "1"])])
    }

    private func makeViewModel(store: InMemoryLibraryStore,
                               analytics: SpyAnalyticsTracker = SpyAnalyticsTracker()) -> LibraryViewModel {
        LibraryViewModel(store: store, analytics: analytics, locale: .test)
    }
}
