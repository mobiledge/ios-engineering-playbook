import SwiftUI

/// One podcast result: cover art, title, publisher, and a line of details (genre, episodes).
///
/// Draws the `PodcastRowModel` it's given, exactly as given: every string arrives ready to show.
/// What happens on tap is the list's business.
struct PodcastRow: View {
    let row: PodcastRowModel

    var body: some View {
        HStack(spacing: 16) {
            ArtworkView(url: row.artworkURL, size: 64)

            VStack(alignment: .leading) {
                Text(row.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(row.publisher)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let details = row.details {
                    Text(details)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }
}

// MARK: - Previews: the rows a live search rarely shows you

#Preview("Everything present") {
    List { PodcastRow(row: .songExploder) }
}

#Preview("Keyword-stuffed title") {
    List { PodcastRow(row: .keywordStuffed) }
}

#Preview("Only the required fields") {
    List { PodcastRow(row: .bare) }
}

#Preview("Empty strings") {
    List { PodcastRow(row: .empty) }
}

#Preview("Largest accessibility text") {
    List {
        PodcastRow(row: .songExploder)
        PodcastRow(row: .keywordStuffed)
    }
    .environment(\.dynamicTypeSize, .accessibility3)
}
