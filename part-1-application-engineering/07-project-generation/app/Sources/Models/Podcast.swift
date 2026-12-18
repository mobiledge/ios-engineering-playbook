import Foundation

/// A podcast show from the iTunes Search API (`media=podcast`, `entity=podcast`).
///
/// Property names match the API's JSON keys, as `Track`'s do. Several keys are even the
/// same keys, but they don't mean the same thing: `trackName` here is a *show*, `trackCount`
/// is its episodes, and the API's `trackTimeMillis` for a podcast is noise, so it isn't
/// decoded. Same wire names, different model.
struct Podcast: Decodable, Identifiable {
    let trackId: Int
    /// The show's title.
    let trackName: String
    /// The publisher.
    let artistName: String
    let primaryGenreName: String?
    /// How many episodes the show has.
    let trackCount: Int?
    /// The largest cover the API offers; the row decides how big to draw it.
    let artworkUrl600: URL?
    /// The show's page on Apple Podcasts.
    let trackViewUrl: URL?

    var id: Int { trackId }
}
