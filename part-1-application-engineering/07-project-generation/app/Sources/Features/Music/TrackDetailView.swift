import SwiftUI

/// One song, large: artwork, the details, Save / Remove, and Open in Apple Music.
struct TrackDetailView: View {
    @Bindable var viewModel: TrackDetailViewModel
    /// The user asked to open the song in Apple Music.
    var onOpen: (URL) -> Void = { _ in }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.section) {
                ArtworkView(url: viewModel.row.artworkURL, size: AppSpacing.detailArtwork)

                VStack(spacing: AppSpacing.row) {
                    Text(viewModel.row.title)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text([viewModel.row.artist, viewModel.row.album, viewModel.row.year]
                        .compactMap { $0 }.joined(separator: " · "))
                        .font(AppTypography.rowSubtitle)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    if let duration = viewModel.row.duration {
                        Text(duration).monospacedDigit().foregroundStyle(.secondary)
                    }
                }

                saveButton

                if let link = viewModel.row.link {
                    Button("Open in Apple Music", systemImage: "arrow.up.forward.app") { onOpen(link) }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var saveButton: some View {
        let saved = viewModel.state == .saved
        return Button {
            viewModel.toggleSave()
        } label: {
            Label(saved ? "Remove from Library" : "Save to Library",
                  systemImage: saved ? "checkmark.circle.fill" : "plus.circle")
                .symbolEffect(.bounce, value: reduceMotion ? false : saved)
        }
        .buttonStyle(.borderedProminent)
    }
}

#Preview("Not saved") {
    NavigationStack { TrackDetailView(viewModel: .preview(saved: false)) }
}

#Preview("Saved, AX5") {
    NavigationStack { TrackDetailView(viewModel: .preview(saved: true)) }
        .environment(\.dynamicTypeSize, .accessibility5)
}

private extension TrackDetailViewModel {
    static func preview(saved: Bool) -> TrackDetailViewModel {
        let track = Track(trackId: 1, trackName: "Let Down", artistName: "Radiohead", collectionName: "OK Computer",
                          artworkUrl100: TrackRowModel.letDown.artworkURL, releaseDate: .now,
                          trackTimeMillis: 299_560, trackViewUrl: URL(string: "https://music.apple.com"))
        let logger = OSLogLogger(category: "preview")
        return TrackDetailViewModel(track: track, store: InMemoryLibraryStore(savedTracks: saved ? [track] : []),
                                    analytics: ConsoleAnalyticsTracker(logger: logger), logger: logger, locale: .current)
    }
}
