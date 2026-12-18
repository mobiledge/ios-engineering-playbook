import Foundation

/// Everything that can go wrong with a search, in terms the app can act on.
enum SearchError: Error, Equatable {
    /// The device has no connection. Worth "check your connection" and a retry.
    case offline
    /// The request never got an HTTP answer: a timeout, DNS, TLS, or similar.
    case unreachable
    /// The API answered with a non-2xx status. 4xx means our request is wrong; 5xx means theirs is down.
    case badStatus(Int)
    /// The API answered, but has nothing with the ID asked for.
    case notFound
    /// The API answered 2xx, but the body didn't decode into our models.
    case unreadableResponse(reason: String)

    /// Classifies a failure from the transport layer (anything `URLSession` throws).
    init(transportError error: any Error) {
        switch (error as? URLError)?.code {
        case .notConnectedToInternet?, .networkConnectionLost?, .dataNotAllowed?:
            self = .offline
        default:
            self = .unreachable
        }
    }
}

extension SearchError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .offline:
            String(localized: "You're offline. Check your connection and try again.")
        case .unreachable:
            String(localized: "The music catalog couldn't be reached. Try again in a moment.")
        case .badStatus(let status) where (400..<500).contains(status):
            String(localized: "Medley sent a search the catalog couldn't handle (HTTP \(status)).")
        case .badStatus(let status):
            String(localized: "The music catalog is unavailable right now (HTTP \(status)).")
        case .notFound:
            String(localized: "That song isn't in the catalog anymore.")
        case .unreadableResponse:
            String(localized: "The music catalog sent results Medley couldn't read.")
        }
    }
}
