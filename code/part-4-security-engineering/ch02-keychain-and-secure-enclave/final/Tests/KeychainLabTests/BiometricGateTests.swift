import Foundation
import Testing
@testable import KeychainLab

@Suite("Biometric Gate & Secure Enclave")
struct BiometricGateTests {
    @Test("Recovery secret stays hidden when biometric gate denies")
    @MainActor
    func staysHiddenWhenDenied() async {
        let suiteName = "BiometricDenyTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let gate = FakeBiometricGate(nextResult: .denied(reason: "User canceled Face ID."))
        let viewModel = VaultViewModel(
            tokenStore: InMemoryTokenStore(),
            vaultCache: NamespacedVaultCache(defaults: defaults),
            biometricGate: gate,
            defaults: defaults
        )

        viewModel.signIn(as: .alice)
        await viewModel.toggleRecoverySecret()

        #expect(viewModel.isRecoverySecretRevealed == false)
        #expect(gate.requestedReasons.count == 1)
    }

    @Test("Recovery secret reveals on authentication and hides again on sign-out")
    @MainActor
    func revealsOnSuccessAndHidesOnSignOut() async {
        let suiteName = "BiometricAllowTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let gate = FakeBiometricGate(nextResult: .authenticated(usedBiometry: true))
        let viewModel = VaultViewModel(
            tokenStore: InMemoryTokenStore(),
            vaultCache: NamespacedVaultCache(defaults: defaults),
            biometricGate: gate,
            defaults: defaults
        )

        viewModel.signIn(as: .alice)
        await viewModel.toggleRecoverySecret()
        #expect(viewModel.isRecoverySecretRevealed == true)

        viewModel.signOut()
        #expect(viewModel.isRecoverySecretRevealed == false)
    }

    @Test("Biometric SecAccessControl builds with biometryCurrentSet without error")
    func buildsBiometricAccessControl() throws {
        let control = try LocalAuthenticationBiometricGate.makeBiometricAccessControl()
        #expect(CFGetTypeID(control) == SecAccessControlGetTypeID())
    }

    @Test("Secure Enclave reports unavailableOnSimulator honestly on iOS Simulator")
    func secureEnclaveSimulatorBoundary() {
        #if targetEnvironment(simulator)
        let manager = SecureEnclaveKeyManager(keyTag: "com.iosplaybook.keychainlab.test.\(UUID().uuidString)")
        #expect(throws: SecureEnclaveError.unavailableOnSimulator) {
            try manager.signAndVerify(payload: Data("challenge".utf8))
        }
        #endif
    }
}
