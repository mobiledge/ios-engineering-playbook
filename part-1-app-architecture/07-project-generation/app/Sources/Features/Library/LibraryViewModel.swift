import Foundation
import Observation

/// The Library tab: the songs the user has saved, formatted for display.
@Observable
@MainActor
final class LibraryViewModel {
    enum ViewState: Equatable {
        case empty
        case loaded([TrackRowModel])
    }

    private let store: any LibraryStore
    private let analytics: any AnalyticsTracker
    private let locale: Locale

    init(store: any LibraryStore, analytics: any AnalyticsTracker, locale: Locale) {
        self.store = store
        self.analytics = analytics
        self.locale = locale
    }

    /// Derived from the store every time it's read, so it can never disagree with it.
    var state: ViewState {
        let tracks = store.savedTracks
        return tracks.isEmpty ? .empty : .loaded(tracks.map { TrackRowModel(track: $0, locale: locale) })
    }

    /// The saved song behind a row the user tapped.
    func track(forRowID id: Int) -> Track? {
        store.savedTracks.first { $0.trackId == id }
    }

    func clearLibrary() {
        let count = store.savedTracks.count
        store.removeAll()
        analytics.track("library_cleared", properties: ["count": String(count)])
    }
}
