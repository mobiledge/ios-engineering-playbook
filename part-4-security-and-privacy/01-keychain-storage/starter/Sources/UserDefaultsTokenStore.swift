import Foundation

struct UserDefaultsTokenStore: TokenStore {
    private let key = "refreshToken"

    func save(_ token: String) {
        UserDefaults.standard.set(token, forKey: key)
    }

    func load() -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    func delete() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
