import Foundation
@testable import Medley

/// A `Logger` that remembers every message, so a test can check what was logged.
final class SpyLogger: Logger, @unchecked Sendable {
    private(set) var messages: [String] = []
    func debug(_ message: String) { messages.append(message) }
    func info(_ message: String) { messages.append(message) }
    func error(_ message: String) { messages.append(message) }
}

/// An `AnalyticsTracker` that remembers every event instead of sending it.
final class SpyAnalyticsTracker: AnalyticsTracker, @unchecked Sendable {
    struct Event: Equatable {
        let name: String
        let properties: [String: String]
    }
    private(set) var events: [Event] = []
    func track(_ name: String, properties: [String: String]) {
        events.append(Event(name: name, properties: properties))
    }
}

extension Locale {
    /// The one locale tests format in, so results don't depend on the machine.
    static let test = Locale(identifier: "en_US")
}

@MainActor
extension MusicSearchViewModel {
    static func make(client: any SearchClient, logger: any Logger = SpyLogger(),
                     analytics: any AnalyticsTracker = SpyAnalyticsTracker()) -> MusicSearchViewModel {
        MusicSearchViewModel(client: client, logger: logger, analytics: analytics, locale: .test)
    }
}

@MainActor
extension PodcastsViewModel {
    static func make(client: any SearchClient, logger: any Logger = SpyLogger(),
                     analytics: any AnalyticsTracker = SpyAnalyticsTracker()) -> PodcastsViewModel {
        PodcastsViewModel(client: client, logger: logger, analytics: analytics, locale: .test)
    }
}
