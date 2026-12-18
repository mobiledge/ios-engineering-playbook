import Foundation
import Testing
@testable import Medley

/// `TrackRowModel(track:)`: everything a user reads in a row, checked as plain strings.
struct TrackRowModelTests {
    /// The test Chapter 1 couldn't write. Same song, same assertion.
    @Test func durationShowsAsMinutesAndSeconds() {
        let row = TrackRowModel(track: .lasting(milliseconds: 247_000), locale: .test)
        #expect(row.duration == "4:07")
    }

    /// Foundation's default rounds to 5:00; Apple Music shows 4:59. Truncate, like the catalog.
    @Test func durationTruncatesPartialSeconds() {
        #expect(TrackRowModel(track: .lasting(milliseconds: 299_560), locale: .test).duration == "4:59")
        #expect(TrackRowModel(track: .lasting(milliseconds: 59_999), locale: .test).duration == "0:59")
    }

    @Test func durationsOverAnHourKeepCountingMinutes() {
        #expect(TrackRowModel(track: .lasting(milliseconds: 5_400_000), locale: .test).duration == "90:00")
    }

    @Test func aMissingDurationShowsNothing() {
        #expect(TrackRowModel(track: .lasting(milliseconds: nil), locale: .test).duration == nil)
    }

    @Test func releaseYearComesFromTheDate() {
        #expect(TrackRowModel(track: .letDown, locale: .test).year == "1997")
    }

    /// Half an hour into 2007 in UTC is still 2006 anywhere in the Americas. The year is
    /// read in UTC, so it says 2007 on every device.
    @Test func releaseYearIsReadInUTC() throws {
        let newYear = try Date("2007-01-01T00:30:00Z", strategy: .iso8601)
        #expect(TrackRowModel(track: .released(newYear), locale: .test).year == "2007")
    }

    @Test func everythingElsePassesThroughUnchanged() {
        let row = TrackRowModel(track: .letDown, locale: .test)

        #expect(row.id == 1_097_861_834)
        #expect(row.title == "Let Down")
        #expect(row.artist == "Radiohead")
        #expect(row.album == "OK Computer")
        #expect(row.artworkURL == Track.letDown.artworkUrl100)
        #expect(row.link == Track.letDown.trackViewUrl)
    }
}

/// What VoiceOver reads, and how the same song reads in another language.
struct TrackRowAccessibilityAndLocaleTests {
    @Test func voiceOverReadsTheWholeRowAsOneSentence() {
        #expect(TrackRowModel(track: .letDown, locale: .test).accessibilityLabel
                == "Let Down, Radiohead, OK Computer, 1997, 4 minutes, 59 seconds")
    }

    @Test func theSpokenDurationFollowsTheLocale() {
        let row = TrackRowModel(track: .letDown, locale: Locale(identifier: "es_ES"))
        #expect(row.accessibilityLabel.hasSuffix("4 minutos y 59 segundos"))
    }

    @Test func arabicUsesArabicDigits() {
        let row = TrackRowModel(track: .letDown, locale: Locale(identifier: "ar_SA"))
        #expect(row.year == "١٩٩٧")
    }
}

private extension Track {
    static func lasting(milliseconds: Int?) -> Track {
        Track(trackId: 1, trackName: "Song", artistName: "Artist", collectionName: nil,
              artworkUrl100: nil, releaseDate: nil, trackTimeMillis: milliseconds, trackViewUrl: nil)
    }

    static func released(_ date: Date) -> Track {
        Track(trackId: 1, trackName: "Song", artistName: "Artist", collectionName: nil,
              artworkUrl100: nil, releaseDate: date, trackTimeMillis: nil, trackViewUrl: nil)
    }
}
