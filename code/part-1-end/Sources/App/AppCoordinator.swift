import Foundation
import Observation

/// Decides where the app goes next. Screens report what the user did; this turns it into a tab,
/// a pushed screen, or a sheet. No screen knows about any other.
@Observable
@MainActor
final class AppCoordinator {
    var selectedTab: AppTab = .music
    var musicPath: [Destination] = []
    var libraryPath: [Destination] = []
    var sheet: Sheet?

    private let client: any SearchClient
    private let logger: any Logger

    init(client: any SearchClient, logger: any Logger) {
        self.client = client
        self.logger = logger
    }

    /// Show a song's detail on top of the tab the user is in.
    func showDetail(for track: Track, in tab: AppTab) {
        switch tab {
        case .library: libraryPath.append(.trackDetail(track))
        case .music, .podcasts: musicPath.append(.trackDetail(track))
        }
    }

    func presentSettings() { sheet = .settings }
    func dismissSheet() { sheet = nil }

    /// Open a deep link: switch to the right tab and show the right screen, on top of a clean stack.
    /// Unknown links and songs the catalog doesn't have are logged and ignored.
    func handle(_ url: URL) async {
        guard let link = DeepLink(url: url) else {
            logger.error("ignored unknown deep link \(url.absoluteString)")
            return
        }
        switch link {
        case .track(let id):
            do {
                let track = try await client.lookupTrack(id: id)
                sheet = nil
                selectedTab = .music
                musicPath = [.trackDetail(track)]
            } catch {
                logger.error("deep link to track \(id) failed: \(error)")
            }
        }
    }
}
