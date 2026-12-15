import Foundation

/// One podcast result, ready to draw: every value is already formatted for display.
///
/// `PodcastRow` renders these and formats nothing, so everything a user reads in a row
/// is decided here, where a test can check it.
struct PodcastRowModel: Identifiable, Equatable {
    let id: Int
    let title: String
    let publisher: String
    /// "Music · 384 episodes". Either half may be missing; `nil` when both are.
    let details: String?
    let artworkURL: URL?
    /// Where a tap goes. Not drawn; the list uses it.
    let link: URL?
}

extension PodcastRowModel {
    init(podcast: Podcast) {
        id = podcast.trackId
        title = podcast.trackName
        publisher = podcast.artistName
        let parts = [podcast.primaryGenreName, Self.episodes(podcast.trackCount)]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        details = parts.isEmpty ? nil : parts.joined(separator: " · ")
        artworkURL = podcast.artworkUrl600
        link = podcast.trackViewUrl
    }

    /// "1 episode", "384 episodes". A show with no episodes yet has nothing worth counting.
    private static func episodes(_ count: Int?) -> String? {
        guard let count, count > 0 else { return nil }
        return count == 1 ? "1 episode" : "\(count.formatted()) episodes"
    }
}

/// Contrived rows for previews: the ones a live search rarely shows.
extension PodcastRowModel {
    static let songExploder = PodcastRowModel(
        id: 788_236_947, title: "Song Exploder", publisher: "Hrishikesh Hirway",
        details: "Music · 384 episodes",
        artworkURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Podcasts221/v4/05/7b/35/057b3588-c74c-0334-d8ef-c6b8166d4afc/mza_12324100546486323942.jpg/600x600bb.jpg"),
        link: nil)

    static let keywordStuffed = PodcastRowModel(
        id: 2,
        title: "Make Music: Song Production, Marketing, Indie Artist Tips, Advice, Music Industry, Song Exploder",
        publisher: "Indie Roots", details: "Music Commentary · 84 episodes",
        artworkURL: nil, link: nil)

    static let bare = PodcastRowModel(
        id: 3, title: "Untitled Show", publisher: "Unknown Publisher", details: nil,
        artworkURL: nil, link: nil)

    static let empty = PodcastRowModel(
        id: 4, title: "", publisher: "", details: "", artworkURL: nil, link: nil)
}
