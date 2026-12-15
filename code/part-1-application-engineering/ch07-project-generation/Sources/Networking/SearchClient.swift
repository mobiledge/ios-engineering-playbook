/// What the app needs from a media catalog, in the app's own terms.
///
/// Callers depend on this, never on a concrete client. It says nothing about URLs,
/// HTTP, or JSON — those are the conforming type's business. One method per thing a
/// screen actually searches for; it grows when a caller needs it, not before.
protocol SearchClient {
    /// Songs matching `term`, in the order the catalog ranks them.
    /// - Throws: `SearchError`, and nothing else.
    func searchSongs(matching term: String) async throws -> [Track]

    /// Podcast shows matching `term`, in the order the catalog ranks them.
    /// - Throws: `SearchError`, and nothing else.
    func searchPodcasts(matching term: String) async throws -> [Podcast]

    /// The song with this catalog ID, for deep links.
    /// - Throws: `SearchError.notFound` if the catalog has no such song; otherwise `SearchError`.
    func lookupTrack(id: Int) async throws -> Track
}
