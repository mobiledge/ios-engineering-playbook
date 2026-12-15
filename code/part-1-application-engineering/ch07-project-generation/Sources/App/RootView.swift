import SwiftUI

/// The app's top level: one tab per feature, each with its own navigation stack, all steered by
/// the `AppCoordinator`. This is where the screens' intents are wired to destinations.
struct RootView: View {
    @Bindable var coordinator: AppCoordinator
    let music: MusicSearchViewModel
    let podcasts: PodcastsViewModel
    let library: LibraryViewModel
    /// Builds the view model for a song's detail screen.
    let makeTrackDetail: (Track) -> TrackDetailViewModel
    let version: String

    @Environment(\.openURL) private var openURL

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            NavigationStack(path: $coordinator.musicPath) {
                MusicSearchView(viewModel: music) { coordinator.showDetail(for: $0, in: .music) }
                    .navigationDestination(for: Destination.self, destination: destination)
            }
            .tabItem { Label("Music", systemImage: "music.note") }
            .tag(AppTab.music)

            NavigationStack {
                PodcastsView(viewModel: podcasts) { openURL($0) }
            }
            .tabItem { Label("Podcasts", systemImage: "mic") }
            .tag(AppTab.podcasts)

            NavigationStack(path: $coordinator.libraryPath) {
                LibraryView(viewModel: library,
                            onSelect: { coordinator.showDetail(for: $0, in: .library) },
                            onShowSettings: { coordinator.presentSettings() })
                    .navigationDestination(for: Destination.self, destination: destination)
            }
            .tabItem { Label("Library", systemImage: "music.note.list") }
            .tag(AppTab.library)
        }
        .tint(AppColors.accent)
        .sheet(item: $coordinator.sheet) { sheet in
            switch sheet {
            case .settings:
                SettingsView(version: version,
                             onClearLibrary: { library.clearLibrary() },
                             onDone: { coordinator.dismissSheet() })
            }
        }
        .onOpenURL { url in
            Task { await coordinator.handle(url) }
        }
    }

    @ViewBuilder private func destination(_ destination: Destination) -> some View {
        switch destination {
        case .trackDetail(let track):
            TrackDetailView(viewModel: makeTrackDetail(track)) { openURL($0) }
        }
    }
}
