import os

/// Where the app writes what it's doing, in the app's own terms.
///
/// Callers depend on this, never on `os.Logger` or a vendor SDK, so tests can hand in a spy and
/// the implementation can change without touching a screen.
protocol Logger: Sendable {
    func debug(_ message: String)
    func info(_ message: String)
    func error(_ message: String)
}

/// `Logger` backed by Apple's unified logging (`os.Logger`), visible in Console.app.
///
/// Messages are logged in full, search terms included. That was a deliberate choice for a beta with
/// no logs at all, and it is the first thing a privacy review will change.
struct OSLogLogger: Logger {
    private let log: os.Logger

    init(category: String) {
        log = os.Logger(subsystem: "com.medley.app", category: category)
    }

    func debug(_ message: String) { log.debug("\(message, privacy: .public)") }
    func info(_ message: String) { log.info("\(message, privacy: .public)") }
    func error(_ message: String) { log.error("\(message, privacy: .public)") }
}
