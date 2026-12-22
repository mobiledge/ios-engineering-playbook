import Observation

@MainActor
@Observable
final class SessionModel {
    /// Stands in for the token a real server would return at sign-in.
    static let demoToken = "rt_demo_9f8a7b6c5d4e3f2a"

    private(set) var isSignedIn = false
    private(set) var errorMessage: String?

    private let store: any TokenStore

    init(store: any TokenStore) {
        self.store = store
        attempt { isSignedIn = try store.load() != nil }
    }

    func signIn() {
        attempt {
            try store.save(Self.demoToken)
            isSignedIn = true
        }
    }

    func signOut() {
        attempt {
            try store.delete()
            isSignedIn = false
        }
    }

    private func attempt(_ work: () throws -> Void) {
        do {
            try work()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
