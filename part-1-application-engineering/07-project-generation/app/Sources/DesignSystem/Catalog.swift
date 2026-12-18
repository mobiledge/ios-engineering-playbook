import SwiftUI

/// Every token and component on one screen. Tokens are looked at, not asserted on:
/// open this preview after changing anything in `DesignSystem/`.
private struct Catalog: View {
    var body: some View {
        List {
            Section("AppColors") {
                Label("accent", systemImage: "circle.fill").foregroundStyle(AppColors.accent)
                Label("artworkPlaceholder", systemImage: "square.fill").foregroundStyle(AppColors.artworkPlaceholder)
            }
            Section("AppTypography") {
                Text("rowTitle").font(AppTypography.rowTitle)
                Text("rowSubtitle").font(AppTypography.rowSubtitle)
                Text("rowDetail").font(AppTypography.rowDetail)
            }
            Section("AppSpacing · AppRadius · ArtworkView") {
                HStack(spacing: AppSpacing.row) {
                    ArtworkView(url: nil, size: AppSpacing.rowArtwork)
                    Text("row \(Int(AppSpacing.row)) · rowArtwork \(Int(AppSpacing.rowArtwork)) · artwork radius \(Int(AppRadius.artwork))")
                        .font(AppTypography.rowDetail)
                }
            }
        }
    }
}

#Preview("Catalog") { Catalog() }
#Preview("Catalog, dark") { Catalog().preferredColorScheme(.dark) }
