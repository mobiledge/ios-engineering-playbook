/// Every screen that can be pushed onto a tab's navigation stack.
enum Destination: Hashable {
    case trackDetail(Track)
}

/// Every sheet the app can present.
enum Sheet: String, Identifiable {
    case settings

    var id: String { rawValue }
}

/// The app's tabs.
enum AppTab: Hashable {
    case music
    case podcasts
    case library
}
