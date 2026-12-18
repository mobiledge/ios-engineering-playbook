import Foundation
import Security

enum SecureEnclaveError: Error, LocalizedError, Equatable, Sendable {
    case unavailableOnSimulator
    case keyGenerationFailed(String)
    case publicKeyExtractionFailed
    case signingFailed(String)

    var errorDescription: String? {
        switch self {
        case .unavailableOnSimulator:
            return "The Secure Enclave requires a physical iOS device with a Secure Enclave coprocessor; iOS Simulator cannot generate hardware-backed keys."
        case .keyGenerationFailed(let detail):
            return "Secure Enclave key generation failed: \(detail)"
        case .publicKeyExtractionFailed:
            return "Could not derive public key from Secure Enclave private key."
        case .signingFailed(let detail):
            return "Secure Enclave signing failed: \(detail)"
        }
    }
}

/// Demonstrates what the Secure Enclave actually does:
/// It does NOT store arbitrary strings (like refresh tokens — those belong in Keychain).
/// Instead, it generates and protects hardware-bound P-256 elliptic-curve keys whose private
/// key material never leaves the Secure Enclave coprocessor.
struct SecureEnclaveKeyManager: Sendable {
    let keyTag: String

    init(keyTag: String = "com.iosplaybook.keychainlab.enclave.signingkey") {
        self.keyTag = keyTag
    }

    /// Generates (or loads) a Secure Enclave P-256 signing key and signs `payload`,
    /// returning the signature along with a local public-key verification check.
    func signAndVerify(payload: Data) throws -> (signature: Data, verified: Bool) {
        #if targetEnvironment(simulator)
        throw SecureEnclaveError.unavailableOnSimulator
        #else
        let privateKey = try loadOrCreatePrivateKey()
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
            throw SecureEnclaveError.publicKeyExtractionFailed
        }

        let algorithm: SecKeyAlgorithm = .ecdsaSignatureMessageX962SHA256
        var signError: Unmanaged<CFError>?
        guard let signature = SecKeyCreateSignature(privateKey, algorithm, payload as CFData, &signError) as Data? else {
            let detail = signError?.takeRetainedValue().localizedDescription ?? "unknown error"
            throw SecureEnclaveError.signingFailed(detail)
        }

        var verifyError: Unmanaged<CFError>?
        let verified = SecKeyVerifySignature(publicKey, algorithm, payload as CFData, signature as CFData, &verifyError)
        return (signature, verified)
        #endif
    }

    func deleteKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(keyTag.utf8),
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom
        ]
        SecItemDelete(query as CFDictionary)
    }

    private func loadOrCreatePrivateKey() throws -> SecKey {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(keyTag.utf8),
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecReturnRef as String: true
        ]

        var existing: CFTypeRef?
        if SecItemCopyMatching(query as CFDictionary, &existing) == errSecSuccess,
           let key = existing {
            return (key as! SecKey)
        }

        var accessError: Unmanaged<CFError>?
        guard let accessControl = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            .privateKeyUsage,
            &accessError
        ) else {
            let detail = accessError?.takeRetainedValue().localizedDescription ?? "invalid access control"
            throw SecureEnclaveError.keyGenerationFailed(detail)
        }

        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: Data(keyTag.utf8),
                kSecAttrAccessControl as String: accessControl
            ]
        ]

        var createError: Unmanaged<CFError>?
        guard let key = SecKeyCreateRandomKey(attributes as CFDictionary, &createError) else {
            let detail = createError?.takeRetainedValue().localizedDescription ?? "unknown error"
            throw SecureEnclaveError.keyGenerationFailed(detail)
        }
        return key
    }
}
