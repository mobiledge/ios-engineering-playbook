# KeychainLab — Starter (Vulnerable)

This is the quick-and-dirty **starting point** for Part IV, Chapter 2 (*Keychain & Secure Enclave*).
It intentionally contains three T1 weaknesses so you can reproduce them before applying the fix in `../final/`:

1. **Plaintext credentials in `UserDefaults`** (`UserDefaultsTokenStore`) — backed up off-device and readable from the app container's `.plist`.
2. **Cross-account cache leak** (`SharedVaultCache`) — Alice's saved items remain visible after she signs out and Bob signs in.
3. **Unguarded recovery secret** — tapping **Reveal** displays the secret without biometric or passcode authentication.

## Build and test

```bash
make bootstrap   # generates KeychainLab.xcodeproj with XcodeGen
make test        # runs tests proving both starter vulnerabilities exist
```

## Reproduce the plist leak on Simulator

1. Open `KeychainLab.xcodeproj` in Xcode, run the app on an iOS Simulator, and tap **Sign In** for **Alice**.
2. In Terminal, locate the app container and dump its preferences plist:

```bash
CONTAINER=$(xcrun simctl get_app_container booted com.iosplaybook.keychainlab data)
plutil -p "$CONTAINER/Library/Preferences/com.iosplaybook.keychainlab.plist"
```

You will see Alice's refresh token and recovery secret stored inside `com.iosplaybook.keychainlab.session`.
