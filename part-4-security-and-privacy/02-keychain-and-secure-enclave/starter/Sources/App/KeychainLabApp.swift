import SwiftUI

@main
struct KeychainLabApp: App {
    @State private var viewModel: VaultViewModel

    init() {
        let tokenStore = UserDefaultsTokenStore()
        let vaultCache = SharedVaultCache()
        _viewModel = State(initialValue: VaultViewModel(
            tokenStore: tokenStore,
            vaultCache: vaultCache
        ))
    }

    var body: some Scene {
        WindowGroup {
            VaultView(viewModel: viewModel)
        }
    }
}
