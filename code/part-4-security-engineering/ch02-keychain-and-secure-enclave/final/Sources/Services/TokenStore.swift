import Foundation

enum TokenStoreError: Error, Equatable, Sendable {
    case encodingFailed
    case decodingFailed
    case unexpectedKeychainStatus(OSStatus)
}

protocol TokenStore: Sendable {
    func save(_ session: Session) throws
    func load(forAccountID accountID: String) throws -> Session?
    func delete(forAccountID accountID: String) throws
    func deleteAll() throws
}
