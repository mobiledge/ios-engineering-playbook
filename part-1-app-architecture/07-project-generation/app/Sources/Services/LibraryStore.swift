import Observation

/// The songs a user has saved, in the order they saved them.
///
/// Screens depend on this, never on how or where the library is kept.
@MainActor
protocol LibraryStore: AnyObject {
    var savedTracks: [Track] { get }
    func save(_ track: Track)
    func remove(trackID: Int)
    func contains(trackID: Int) -> Bool
    func removeAll()
}

/// `LibraryStore` that keeps the library in memory.
///
/// The library is lost when the app quits. That is a known, accepted limit for now: nothing yet
/// needs it to survive a relaunch badly enough to pay for a database.
@Observable
@MainActor
final class InMemoryLibraryStore: LibraryStore {
    private(set) var savedTracks: [Track]

    init(savedTracks: [Track] = []) {
        self.savedTracks = savedTracks
    }

    func save(_ track: Track) {
        savedTracks.append(track)
    }

    func remove(trackID: Int) {
        savedTracks.removeAll { $0.trackId == trackID }
    }

    func contains(trackID: Int) -> Bool {
        savedTracks.contains { $0.trackId == trackID }
    }

    func removeAll() {
        savedTracks.removeAll()
    }
}
