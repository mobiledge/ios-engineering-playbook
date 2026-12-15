import Foundation
import Observation

/// One song's detail screen: what to show, whether it's saved, and saving or removing it.
@Observable
@MainActor
final class TrackDetailViewModel {
    enum ViewState: Equatable {
        case notSaved
        case saved
    }

    /// The song, formatted for display.
    let row: TrackRowModel

    private let track: Track
    private let store: any LibraryStore
    private let analytics: any AnalyticsTracker
    private let logger: any Logger

    init(track: Track, store: any LibraryStore, analytics: any AnalyticsTracker, logger: any Logger, locale: Locale) {
        self.track = track
        self.row = TrackRowModel(track: track, locale: locale)
        self.store = store
        self.analytics = analytics
        self.logger = logger
    }

    /// Read from the store each time, so a save made elsewhere shows up here.
    var state: ViewState {
        store.contains(trackID: track.trackId) ? .saved : .notSaved
    }

    func toggleSave() {
        switch state {
        case .notSaved:
            store.save(track)
            logger.info("saved \(track.trackName) (\(track.trackId))")
            analytics.track("track_saved", properties: ["track_id": String(track.trackId)])
        case .saved:
            store.remove(trackID: track.trackId)
            logger.info("removed \(track.trackName) (\(track.trackId))")
            analytics.track("track_removed", properties: ["track_id": String(track.trackId)])
        }
    }
}
