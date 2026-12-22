/// Where the app keeps its refresh token between launches.
protocol TokenStore: Sendable {
    func save(_ token: String) throws
    func load() throws -> String?
    func delete() throws
}
