import SwiftUI

@main
struct KeychainLabApp: App {
    @State private var viewModel: VaultViewModel

    init() {
        let tokenStore = KeychainTokenStore()
        let vaultCache = NamespacedVaultCache()
        let biometricGate = LocalAuthenticationBiometricGate()
        _viewModel = State(initialValue: VaultViewModel(
            tokenStore: tokenStore,
            vaultCache: vaultCache,
            biometricGate: biometricGate
        ))
    }

    var body: some Scene {
        WindowGroup {
            VaultView(viewModel: viewModel)
        }
    }
}
