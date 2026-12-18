import Foundation

/// A link into the app from outside it, parsed from a URL.
///
/// Supported: `medley://track/<id>`. Anything else is `nil`, never a guess.
enum DeepLink: Equatable {
    case track(id: Int)

    init?(url: URL) {
        guard url.scheme == "medley" else { return nil }
        switch (url.host(), url.pathComponents.filter { $0 != "/" }) {
        case ("track", let path) where path.count == 1:
            guard let id = Int(path[0]), id > 0 else { return nil }
            self = .track(id: id)
        default:
            return nil
        }
    }
}
