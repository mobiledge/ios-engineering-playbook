import Foundation

/// One song, ready to draw: every value is already formatted for display, in the locale handed in.
///
/// `TrackRow` and `TrackDetailView` render these and format nothing, so everything a user reads
/// (or hears from VoiceOver) about a song is decided here, where a test can check it.
struct TrackRowModel: Identifiable, Equatable {
    let id: Int
    let title: String
    let artist: String
    let album: String?
    /// "1997".
    let year: String?
    /// "4:59".
    let duration: String?
    /// What VoiceOver reads for the whole row: "Let Down, Radiohead, OK Computer, 1997, 4 minutes, 59 seconds".
    let accessibilityLabel: String
    let artworkURL: URL?
    /// Where "Open in Apple Music" goes. Not drawn.
    let link: URL?
}

extension TrackRowModel {
    init(track: Track, locale: Locale) {
        id = track.trackId
        title = track.trackName
        artist = track.artistName
        album = track.collectionName
        // Releases are stamped at midnight Pacific. Read the year in UTC,
        // or a New Year's Day release shows last year in Hawaii.
        year = track.releaseDate?.formatted(Date.FormatStyle(locale: locale, timeZone: .gmt).year())
        let length = track.trackTimeMillis.map { Duration.milliseconds($0) }
        // Truncate, like the catalog: 299,560 ms is 4:59, not 5:00.
        duration = length?.formatted(
            .time(pattern: .minuteSecond(padMinuteToLength: 1, roundFractionalSeconds: .towardZero)).locale(locale))
        let spokenDuration = length.map {
            Duration.seconds($0.components.seconds)
                .formatted(.units(allowed: [.minutes, .seconds], width: .wide).locale(locale))
        }
        accessibilityLabel = [title, artist, album, year, spokenDuration]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ")
        artworkURL = track.artworkUrl100
        link = track.trackViewUrl
    }
}

/// Contrived rows for previews: the ones a live search rarely shows.
extension TrackRowModel {
    static let letDown = TrackRowModel(
        id: 1, title: "Let Down", artist: "Radiohead", album: "OK Computer", year: "1997",
        duration: "4:59", accessibilityLabel: "Let Down, Radiohead, OK Computer, 1997, 4 minutes, 59 seconds",
        artworkURL: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/07/60/ba/0760ba0f-148c-b18f-d0ff-169ee96f3af5/634904078164.png/100x100bb.jpg"),
        link: nil)

    static let nightZombies = TrackRowModel(
        id: 2,
        title: "They Are Night Zombies!! They Are Neighbors!! They Have Come Back from the Dead!! Ahhhh!",
        artist: "Sufjan Stevens",
        album: "Illinois (Deluxe Edition) [Remastered, with Bonus Tracks and Alternate Takes]",
        year: "2005", duration: "5:09", accessibilityLabel: "They Are Night Zombies, Sufjan Stevens",
        artworkURL: nil, link: nil)

    static let bare = TrackRowModel(
        id: 3, title: "Untitled Demo", artist: "Unknown Band", album: nil, year: nil,
        duration: nil, accessibilityLabel: "Untitled Demo, Unknown Band", artworkURL: nil, link: nil)
}
