import Foundation
@testable import KeychainLab

final class InMemoryTokenStore: TokenStore, @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Session] = [:]

    func save(_ session: Session) throws {
        lock.withLock {
            storage[session.accountID] = session
        }
    }

    func load(forAccountID accountID: String) throws -> Session? {
        lock.withLock {
            storage[accountID]
        }
    }

    func delete(forAccountID accountID: String) throws {
        lock.withLock {
            storage.removeValue(forKey: accountID)
        }
    }

    func deleteAll() throws {
        lock.withLock {
            storage.removeAll()
        }
    }
}
