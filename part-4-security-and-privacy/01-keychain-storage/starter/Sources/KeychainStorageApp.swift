import SwiftUI

@main
struct KeychainStorageApp: App {
    @State private var session = SessionModel(store: makeTokenStore())

    var body: some Scene {
        WindowGroup {
            SessionView(session: session)
        }
    }

    static func makeTokenStore() -> any TokenStore {
        UserDefaultsTokenStore()
    }
}
