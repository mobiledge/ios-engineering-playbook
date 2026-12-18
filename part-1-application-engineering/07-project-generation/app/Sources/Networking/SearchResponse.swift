import Foundation

/// The envelope every iTunes Search API response arrives in: `{ "resultCount": …, "results": […] }`.
///
/// Generic over what's inside, because the envelope really is one thing: songs and podcasts
/// come back from the same endpoint, in the same wrapper, decoded the same way.
/// A wire-format detail of the iTunes API: `ITunesAPIClient` is its only caller in the app.
/// The decoding tests use `decoder` too, so they decode exactly as the client does.
struct SearchResponse<Item: Decodable>: Decodable {
    let results: [Item]

    /// The one decoder for iTunes JSON. The app and the tests both decode through it,
    /// so a passing test means the app decodes the same way.
    static var decoder: JSONDecoder { iTunesDecoder }
}

/// Generic types can't have stored static properties, so the one decoder lives here.
private let iTunesDecoder: JSONDecoder = {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return decoder
}()
