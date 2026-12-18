import SwiftUI

/// One song: artwork, title, artist, album, year, and duration.
///
/// Draws the `TrackRowModel` it's given, exactly as given. VoiceOver reads it as one element.
/// At accessibility text sizes it stacks vertically instead of truncating the title.
struct TrackRow: View {
    let row: TrackRowModel

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.row))
            : AnyLayout(HStackLayout(spacing: AppSpacing.row))

        layout {
            ArtworkView(url: row.artworkURL, size: AppSpacing.rowArtwork)

            VStack(alignment: .leading) {
                Text(row.title)
                    .font(AppTypography.rowTitle)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                Group {
                    Text(row.artist)
                    if let album = row.album { Text(album) }
                    if let year = row.year { Text(year) }
                }
                .font(AppTypography.rowSubtitle)
                .foregroundStyle(.secondary)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
            }

            if !typeSize.isAccessibilitySize { Spacer() }

            if let duration = row.duration {
                Text(duration)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel)
    }
}

// MARK: - Previews: the rows a live search rarely shows you

#Preview("Everything present") { List { TrackRow(row: .letDown) } }
#Preview("Longest plausible title") { List { TrackRow(row: .nightZombies) } }
#Preview("Only the required fields") { List { TrackRow(row: .bare) } }
#Preview("AX5") {
    List { TrackRow(row: .letDown); TrackRow(row: .nightZombies) }
        .environment(\.dynamicTypeSize, .accessibility5)
}
#Preview("Arabic, right to left") {
    List { TrackRow(row: .letDown) }
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
