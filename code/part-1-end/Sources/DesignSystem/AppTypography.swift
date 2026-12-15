import SwiftUI

/// Text roles mapped onto system text styles, so Dynamic Type keeps working.
/// A role is a decision ("a row's title"); the style it maps to is where that decision lives.
enum AppTypography {
    static let rowTitle: Font = .headline
    static let rowSubtitle: Font = .subheadline
    static let rowDetail: Font = .caption
}
