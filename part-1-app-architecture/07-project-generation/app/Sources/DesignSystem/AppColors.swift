import SwiftUI

/// The app's few custom colors, named by role. Everything else uses system semantic colors
/// (`.primary`, `.secondary`), which already adapt to dark mode and increased contrast.
enum AppColors {
    /// Medley's one brand color: the tint for controls and the selected tab.
    static let accent = Color("BrandAccent")
    /// The square shown while artwork loads, or when there is none.
    static let artworkPlaceholder = Color.gray.opacity(0.2)
}
