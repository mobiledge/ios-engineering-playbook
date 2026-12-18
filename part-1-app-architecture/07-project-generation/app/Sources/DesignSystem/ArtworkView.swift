import SwiftUI

/// A square artwork thumbnail. Knows nothing about tracks or podcasts: give it a URL, or
/// `nil`, and the size to draw it at.
///
/// A placeholder square while the image loads; a music note when there is no artwork at all.
/// Decorative: the row it sits in carries the accessibility label.
struct ArtworkView: View {
    let url: URL?
    let size: CGFloat

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { image in
                    image.resizable()
                } placeholder: {
                    AppColors.artworkPlaceholder
                }
            } else {
                Image(systemName: "music.note")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.artworkPlaceholder)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: AppRadius.artwork))
        .accessibilityHidden(true)
    }
}

#Preview("Artwork, missing, still loading") {
    HStack(spacing: AppSpacing.row) {
        ArtworkView(url: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/07/60/ba/0760ba0f-148c-b18f-d0ff-169ee96f3af5/634904078164.png/100x100bb.jpg"), size: AppSpacing.rowArtwork)
        ArtworkView(url: nil, size: AppSpacing.rowArtwork)
        // A URL that never answers: this is what "still loading" looks like.
        ArtworkView(url: URL(string: "https://example.invalid/artwork.jpg"), size: AppSpacing.rowArtwork)
    }
    .padding()
}
