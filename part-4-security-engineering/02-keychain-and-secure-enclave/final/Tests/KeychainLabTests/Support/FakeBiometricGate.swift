import Foundation
@testable import KeychainLab

final class FakeBiometricGate: BiometricGating, @unchecked Sendable {
    var nextResult: BiometricGateResult
    private(set) var requestedReasons: [String] = []

    init(nextResult: BiometricGateResult = .authenticated(usedBiometry: true)) {
        self.nextResult = nextResult
    }

    func authenticate(reason: String) async -> BiometricGateResult {
        requestedReasons.append(reason)
        return nextResult
    }
}
