import Foundation

protocol TokenStore: Sendable {
    func save(_ session: Session) throws
    func load(forAccountID accountID: String) throws -> Session?
    func delete(forAccountID accountID: String) throws
}

/// Quick-and-dirty starter implementation.
/// THREAT T1: Stores refresh tokens and recovery secrets in plaintext inside
/// `UserDefaults` (`Library/Preferences/<bundle-id>.plist`), which is included
/// in unencrypted device backups and readable directly from the container.
final class UserDefaultsTokenStore: TokenStore, @unchecked Sendable {
    static let sessionKey = "com.iosplaybook.keychainlab.session"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func save(_ session: Session) throws {
        let data = try JSONEncoder().encode(session)
        // THREAT T1: Plaintext secret written to a property list backed up off-device.
        defaults.set(data, forKey: Self.sessionKey)
    }

    func load(forAccountID accountID: String) throws -> Session? {
        guard let data = defaults.data(forKey: Self.sessionKey) else { return nil }
        return try JSONDecoder().decode(Session.self, from: data)
    }

    func delete(forAccountID accountID: String) throws {
        defaults.removeObject(forKey: Self.sessionKey)
    }
}
