import SwiftUI

/// Medley — a media-discovery app built on Apple's keyless iTunes Search API.
///
/// The one place real dependencies are built. Everything below receives what it needs through
/// its initializer: no singletons, no globals read inside a type.
@main
struct MedleyApp: App {
    @State private var coordinator: AppCoordinator
    @State private var music: MusicSearchViewModel
    @State private var podcasts: PodcastsViewModel
    @State private var library: LibraryViewModel
    private let makeTrackDetail: (Track) -> TrackDetailViewModel

    init() {
        let locale = Locale.current
        let logger = OSLogLogger(category: "app")
        let analytics = ConsoleAnalyticsTracker(logger: OSLogLogger(category: "analytics"))
        let flags = LocalFeatureFlags()
        let client = MedleyApp.makeSearchClient(flags: flags)
        let store = InMemoryLibraryStore()

        _coordinator = State(initialValue: AppCoordinator(client: client, logger: logger))
        _music = State(initialValue: MusicSearchViewModel(client: client, logger: logger, analytics: analytics, locale: locale))
        _podcasts = State(initialValue: PodcastsViewModel(client: client, logger: logger, analytics: analytics, locale: locale))
        _library = State(initialValue: LibraryViewModel(store: store, analytics: analytics, locale: locale))
        makeTrackDetail = { track in
            TrackDetailViewModel(track: track, store: store, analytics: analytics, logger: logger, locale: locale)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator, music: music, podcasts: podcasts, library: library,
                     makeTrackDetail: makeTrackDetail, version: MedleyApp.version)
        }
    }

    /// The one place the real search client is built. Previews use it too.
    static func makeSearchClient(flags: any FeatureFlagProvider) -> any SearchClient {
        ITunesAPIClient(
            session: URLSession(configuration: .default),
            locale: .current,
            allowsExplicitResults: flags.isEnabled(.explicitResults)
        )
    }

    /// "1.0 (1)", from the build settings in `Config/`.
    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }
}
