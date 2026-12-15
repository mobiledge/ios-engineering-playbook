import SwiftUI

/// Medley — a media-discovery app built on Apple's keyless iTunes Search API.
///
/// The app builds its dependencies here, at startup, and hands them to what needs them:
/// one search client, shared by both features' view models, and the view models to `RootView`.
/// Nothing below this point creates a client or reaches for a global.
@main
struct MedleyApp: App {
    @State private var musicSearch: MusicSearchViewModel
    @State private var podcasts: PodcastsViewModel

    init() {
        let client = MedleyApp.makeSearchClient()
        _musicSearch = State(initialValue: MusicSearchViewModel(client: client))
        _podcasts = State(initialValue: PodcastsViewModel(client: client))
    }

    var body: some Scene {
        WindowGroup {
            RootView(music: musicSearch, podcasts: podcasts)
        }
    }

    /// The one place the real search client is built. Previews use it too.
    static func makeSearchClient() -> any SearchClient {
        ITunesAPIClient(
            session: URLSession(configuration: .default),
            locale: .current,
            // Flip to `true` once we're happy showing explicit tracks in search.
            allowsExplicitResults: false
        )
    }
}
