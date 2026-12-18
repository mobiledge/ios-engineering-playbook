import Foundation
import Testing
@testable import Medley

/// `Podcast` decoding, run against a fixture saved from a real iTunes Search API response.
///
/// No network, no simulator UI.
struct PodcastDecodingTests {
    @Test func decodesARealSearchResponse() throws {
        let podcasts = try decode(fixture: "podcast_search_response")

        #expect(podcasts.count == 2)
        let songExploder = try #require(podcasts.first)
        #expect(songExploder.trackId == 788_236_947)
        #expect(songExploder.artistName == "Hrishikesh Hirway")
        #expect(songExploder.primaryGenreName == "Music")
        #expect(songExploder.trackCount == 384)
        #expect(songExploder.artworkUrl600?.lastPathComponent == "600x600bb.jpg")
        #expect(songExploder.trackViewUrl?.host() == "podcasts.apple.com")
    }

    /// Only the three keys a show can't be listed without. Everything else is optional,
    /// so this payload is `Podcast`'s contract in one place.
    @Test func minimalResultDecodesWithEveryOptionalNil() throws {
        let json = #"{ "resultCount": 1, "results": [ { "trackId": 1, "trackName": "Show", "artistName": "Host" } ] }"#
        let podcast = try #require(try decode(Data(json.utf8)).first)

        #expect(podcast.trackName == "Show")
        #expect(podcast.primaryGenreName == nil)
        #expect(podcast.trackCount == nil)
        #expect(podcast.artworkUrl600 == nil)
        #expect(podcast.trackViewUrl == nil)
    }

    /// A podcast result reuses song keys with different meanings. The real fixture carries a
    /// `trackTimeMillis` of 1,475 — not a duration of anything. A model shared with `Track`
    /// would decode it and show "0:01"; `Podcast` doesn't decode it at all.
    @Test func songOnlyKeysInAPodcastResultAreIgnored() throws {
        let data = try fixtureData("podcast_search_response")
        let raw = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let first = (raw?["results"] as? [[String: Any]])?.first
        #expect(first?["trackTimeMillis"] as? Int == 1475)

        #expect(try decode(data).count == 2)
    }
}

private func decode(fixture name: String) throws -> [Podcast] {
    try decode(fixtureData(name))
}

/// Decodes exactly as the app does.
private func decode(_ data: Data) throws -> [Podcast] {
    try SearchResponse<Podcast>.decoder.decode(SearchResponse<Podcast>.self, from: data).results
}

private func fixtureData(_ name: String) throws -> Data {
    let url = try #require(Bundle(for: FixtureToken.self).url(forResource: name, withExtension: "json"))
    return try Data(contentsOf: url)
}

/// Exists only so `Bundle(for:)` can find the test bundle, where the fixtures are copied.
private final class FixtureToken {}
