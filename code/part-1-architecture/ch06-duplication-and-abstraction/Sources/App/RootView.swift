import SwiftUI

/// The app's top level: one tab per feature.
///
/// It places features side by side and nothing more. Each tab is a whole feature from
/// `Sources/Features/` — its own view model, its own navigation, its own rows. The view
/// models arrive from `MedleyApp`, which owns them, so switching tabs keeps each search.
struct RootView: View {
    let music: MusicSearchViewModel
    let podcasts: PodcastsViewModel

    var body: some View {
        TabView {
            MusicSearchView(viewModel: music)
                .tabItem { Label("Music", systemImage: "music.note") }
            PodcastsView(viewModel: podcasts)
                .tabItem { Label("Podcasts", systemImage: "mic") }
        }
    }
}

#Preview("Both tabs, idle") {
    let client = MedleyApp.makeSearchClient()
    return RootView(music: MusicSearchViewModel(client: client),
                    podcasts: PodcastsViewModel(client: client))
}
