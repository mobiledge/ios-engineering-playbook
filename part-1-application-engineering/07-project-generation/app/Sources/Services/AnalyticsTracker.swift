/// Records what users do, so the product can learn from it.
///
/// Stringly typed on purpose: Medley needs a seam today, not a schema. Nobody has written down
/// the questions the events should answer yet, and a typed catalog of events nobody queries
/// would be structure that hasn't earned its place.
protocol AnalyticsTracker: Sendable {
    func track(_ name: String, properties: [String: String])
}

/// `AnalyticsTracker` that writes each event to the log. Enough to see events in Console while
/// there is no analytics backend.
struct ConsoleAnalyticsTracker: AnalyticsTracker {
    let logger: any Logger

    func track(_ name: String, properties: [String: String]) {
        let details = properties.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
        logger.info("event \(name) \(details.joined(separator: " "))")
    }
}
