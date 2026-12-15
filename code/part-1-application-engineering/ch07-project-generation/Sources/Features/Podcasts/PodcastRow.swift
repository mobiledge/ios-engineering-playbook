import SwiftUI

/// One podcast result: cover art, title, publisher, and a line of details (genre, episodes).
///
/// Draws the `PodcastRowModel` it's given, exactly as given. Deliberately separate from
/// `TrackRow`: the two share tokens, not a view.
struct PodcastRow: View {
    let row: PodcastRowModel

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
                Text(row.publisher)
                    .font(AppTypography.rowSubtitle)
                    .foregroundStyle(.secondary)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                if let details = row.details {
                    Text(details)
                        .font(AppTypography.rowDetail)
                        .foregroundStyle(.secondary)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel)
    }
}

// MARK: - Previews: the rows a live search rarely shows you

#Preview("Everything present") { List { PodcastRow(row: .songExploder) } }
#Preview("Keyword-stuffed title") { List { PodcastRow(row: .keywordStuffed) } }
#Preview("Only the required fields") { List { PodcastRow(row: .bare) } }
#Preview("AX5") {
    List { PodcastRow(row: .songExploder); PodcastRow(row: .keywordStuffed) }
        .environment(\.dynamicTypeSize, .accessibility5)
}
#Preview("Arabic, right to left") {
    List { PodcastRow(row: .songExploder) }
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))
}
