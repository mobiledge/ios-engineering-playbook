import SwiftUI

/// The Library tab: saved songs, and the way into Settings.
struct LibraryView: View {
    let viewModel: LibraryViewModel
    /// The user chose a saved song.
    var onSelect: (Track) -> Void = { _ in }
    /// The user asked for Settings.
    var onShowSettings: () -> Void = {}

    var body: some View {
        content
            .navigationTitle("Library")
            .toolbar {
                Button("Settings", systemImage: "gearshape") { onShowSettings() }
            }
    }

    @ViewBuilder private var content: some View {
        switch viewModel.state {
        case .empty:
            ContentUnavailableView("No Saved Songs", systemImage: "music.note.list",
                                   description: Text("Songs you save appear here."))
        case .loaded(let rows):
            List(rows) { row in
                Button {
                    if let track = viewModel.track(forRowID: row.id) { onSelect(track) }
                } label: {
                    TrackRow(row: row)
                }
                .tint(.primary)
            }
        }
    }
}

#Preview("Empty") {
    NavigationStack {
        LibraryView(viewModel: LibraryViewModel(store: InMemoryLibraryStore(),
                                                analytics: ConsoleAnalyticsTracker(logger: OSLogLogger(category: "preview")),
                                                locale: .current))
    }
}
