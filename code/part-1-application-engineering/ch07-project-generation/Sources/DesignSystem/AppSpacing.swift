import CoreGraphics

/// Layout values used in more than one place, named by role.
enum AppSpacing {
    /// Between a row's artwork and its text, in every list.
    static let row: CGFloat = 12
    /// The side of a list row's artwork thumbnail, in every list.
    static let rowArtwork: CGFloat = 56
    /// The side of the artwork at the top of a detail screen.
    static let detailArtwork: CGFloat = 240
    /// Between stacked sections of a detail screen.
    static let section: CGFloat = 20
}
