import SwiftUI

/// The music search screen. Renders its view model's one `state` and reports what the user
/// does: searching, retrying, choosing a song. Where a chosen song goes is not its business.
struct MusicSearchView: View {
    @Bindable var viewModel: MusicSearchViewModel
    /// The user chose a song.
    var onSelect: (Track) -> Void = { _ in }

    var body: some View {
        content
            .navigationTitle("Music")
            .searchable(text: $viewModel.query, prompt: "Songs, artists, albums")
            .onSubmit(of: .search) {
                Task { await viewModel.search() }
            }
    }

    @ViewBuilder private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView("Search for a Song", systemImage: "music.note",
                                   description: Text("Try an artist, an album, or a song title."))
        case .loading:
            ProgressView()
        case .loaded(let rows):
            List(rows) { row in
                Button {
                    if let track = viewModel.track(forRowID: row.id) { onSelect(track) }
                } label: {
                    TrackRow(row: row)
                }
                .tint(.primary)
            }
        case .empty(let term):
            ContentUnavailableView.search(text: term)
        case .failed(let message):
            ContentUnavailableView {
                Label("Something Went Wrong", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.search() }
                }
            }
        }
    }
}

// MARK: - Previews: every state, no network

#Preview("Idle") { NavigationStack { MusicSearchView(viewModel: .preview(.idle)) } }
#Preview("Loading") { NavigationStack { MusicSearchView(viewModel: .preview(.loading)) } }
#Preview("Loaded") { NavigationStack { MusicSearchView(viewModel: .preview(.loaded([.letDown, .nightZombies, .bare]))) } }
#Preview("Empty") { NavigationStack { MusicSearchView(viewModel: .preview(.empty(term: "zzzzqqq"))) } }
#Preview("Failed") {
    NavigationStack { MusicSearchView(viewModel: .preview(.failed(message: SearchError.offline.localizedDescription))) }
}

private extension MusicSearchViewModel {
    /// A view model parked in `state`. Its client is real but never called unless you search.
    static func preview(_ state: ViewState) -> MusicSearchViewModel {
        let logger = OSLogLogger(category: "preview")
        return MusicSearchViewModel(client: MedleyApp.makeSearchClient(flags: LocalFeatureFlags()), logger: logger,
                                    analytics: ConsoleAnalyticsTracker(logger: logger), locale: .current, state: state)
    }
}
