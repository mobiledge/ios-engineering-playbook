import Foundation

/// One podcast result, ready to draw: every value is already formatted, in the locale handed in.
struct PodcastRowModel: Identifiable, Equatable {
    let id: Int
    let title: String
    let publisher: String
    /// "Music · 384 episodes". Either half may be missing; `nil` when both are.
    let details: String?
    /// What VoiceOver reads for the whole row.
    let accessibilityLabel: String
    let artworkURL: URL?
    /// Where a tap goes. Not drawn; the list uses it.
    let link: URL?
}

extension PodcastRowModel {
    init(podcast: Podcast, locale: Locale) {
        id = podcast.trackId
        title = podcast.trackName
        publisher = podcast.artistName
        // Plurals come from the String Catalog ("1 episode", "384 episodes", Arabic's six forms).
        let episodes = podcast.trackCount.flatMap { count in
            count > 0 ? String(localized: "\(count) episodes", locale: locale) : nil
        }
        let parts = [podcast.primaryGenreName, episodes].compactMap { $0 }.filter { !$0.isEmpty }
        details = parts.isEmpty ? nil : parts.joined(separator: " · ")
        accessibilityLabel = ([title, publisher] + parts).filter { !$0.isEmpty }.joined(separator: ", ")
        artworkURL = podcast.artworkUrl600
        link = podcast.trackViewUrl
    }
}

/// Contrived rows for previews: the ones a live search rarely shows.
extension PodcastRowModel {
    static let songExploder = PodcastRowModel(
        id: 788_236_947, title: "Song Exploder", publisher: "Hrishikesh Hirway",
        details: "Music · 384 episodes", accessibilityLabel: "Song Exploder, Hrishikesh Hirway, Music, 384 episodes",
        artworkURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Podcasts221/v4/05/7b/35/057b3588-c74c-0334-d8ef-c6b8166d4afc/mza_12324100546486323942.jpg/600x600bb.jpg"),
        link: nil)

    static let keywordStuffed = PodcastRowModel(
        id: 2,
        title: "Make Music: Song Production, Marketing, Indie Artist Tips, Advice, Music Industry, Song Exploder",
        publisher: "Indie Roots", details: "Music Commentary · 84 episodes",
        accessibilityLabel: "Make Music, Indie Roots", artworkURL: nil, link: nil)

    static let bare = PodcastRowModel(
        id: 3, title: "Untitled Show", publisher: "Unknown Publisher", details: nil,
        accessibilityLabel: "Untitled Show, Unknown Publisher", artworkURL: nil, link: nil)
}
