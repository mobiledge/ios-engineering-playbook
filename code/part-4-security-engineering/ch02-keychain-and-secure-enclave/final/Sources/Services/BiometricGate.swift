import Foundation
import LocalAuthentication
import Security

enum BiometricGateResult: Equatable, Sendable {
    case authenticated(usedBiometry: Bool)
    case denied(reason: String)
}

protocol BiometricGating: Sendable {
    func authenticate(reason: String) async -> BiometricGateResult
}

/// Gates sensitive in-app actions (such as revealing a recovery secret) using `LAContext`
/// and provides a `SecAccessControl` factory pinned to `.biometryCurrentSet`.
final class LocalAuthenticationBiometricGate: BiometricGating, Sendable {
    /// Builds a Keychain `SecAccessControl` requiring the current enrolled biometric set.
    /// If a new fingerprint or Face ID profile is enrolled on the device, items protected by
    /// this control become inaccessible automatically.
    static func makeBiometricAccessControl() throws -> SecAccessControl {
        var error: Unmanaged<CFError>?
        guard let control = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            .biometryCurrentSet,
            &error
        ) else {
            throw error?.takeRetainedValue() as Error? ?? TokenStoreError.unexpectedKeychainStatus(errSecParam)
        }
        return control
    }

    func authenticate(reason: String) async -> BiometricGateResult {
        let context = LAContext()
        context.localizedFallbackTitle = "Use Passcode"

        var biometryError: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &biometryError) {
            return await evaluate(context: context, policy: .deviceOwnerAuthenticationWithBiometrics, reason: reason, usedBiometry: true)
        }

        // Fallback to device passcode when biometry is unavailable or unenrolled.
        var passcodeError: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &passcodeError) {
            return await evaluate(context: context, policy: .deviceOwnerAuthentication, reason: reason, usedBiometry: false)
        }

        let message = passcodeError?.localizedDescription
            ?? biometryError?.localizedDescription
            ?? "Device authentication is not configured."
        return .denied(reason: message)
    }

    private func evaluate(
        context: LAContext,
        policy: LAPolicy,
        reason: String,
        usedBiometry: Bool
    ) async -> BiometricGateResult {
        do {
            let success = try await context.evaluatePolicy(policy, localizedReason: reason)
            return success
                ? .authenticated(usedBiometry: usedBiometry)
                : .denied(reason: "Authentication did not succeed.")
        } catch {
            return .denied(reason: error.localizedDescription)
        }
    }
}
