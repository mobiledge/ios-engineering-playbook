# Keychain Storage

*Secrets belong in the Keychain, never in a property list.*

If your app saves its refresh token in `UserDefaults`, anyone who gets a readable copy of that file gets the token.

Most servers don't check who sends a refresh token, only that it's valid. A copy works as well as the original until it expires or you revoke it.

You're going to see the leak, fix it, and add a test that stops it from coming back.

---

## 1. See the leak

The app in `starter/` has one screen, where you sign in and sign out.

It saves the token the quick way:

```swift
// starter/Sources/UserDefaultsTokenStore.swift
func save(_ token: String) {
    UserDefaults.standard.set(token, forKey: key)
}
```

It works. The user stays signed in after a relaunch, nobody complains, and it ships.

Now look at what it left behind:

1. Run `make -C starter open`, then run the app on a Simulator.
2. Tap **Sign In**.
3. Paste this into Terminal:

```bash
ID=com.iosplaybook.keychain-storage.starter
plutil -p "$(xcrun simctl get_app_container booted $ID data)/Library/Preferences/$ID.plist"
```

```text
{
  "refreshToken" => "rt_demo_9f8a7b6c5d4e3f2a"
}
```

**That's the full token, in plain text.**

iOS encrypts your app's files on the phone, but decrypts them for anything allowed to read them. [[1]](#sources) That includes backups.

`UserDefaults` adds no encryption of its own. [[2]](#sources) In a backup without a password, the token is plain text. [[3]](#sources)

*"I save mine as JSON data, so I'm fine."*

You're not. `plutil` prints data as shortened hex, but the token is still in the file. Run `strings` on it and you'll see it.

---

## 2. Move it to the Keychain

With `UserDefaults`, the token sits in a file in your app's folder. With the Keychain, your app never touches the file.

It asks a system process called `securityd`, which does three things: [[4]](#sources)

1. **Checks which app is asking**, using the identity signed into the app.
2. **Decrypts that one item.** This needs the Secure Enclave, a separate processor in the iPhone, so having the file isn't enough.
3. **Returns the value** to your app.

That's why a backup without a password doesn't leak it. The item is copied still encrypted, and the key never leaves the phone. [[3]](#sources)

The app changes by **one line**:

```diff
 static func makeTokenStore() -> any TokenStore {
-    UserDefaultsTokenStore()
+    KeychainTokenStore()
 }
```

That's possible because the rest of the app only knows three functions: `save`, `load` and `delete`. They're in the `TokenStore` protocol.

The new code is in [`KeychainTokenStore.swift`](final/Sources/KeychainTokenStore.swift). Three rules matter.

**Save: update first, add if it's missing.**

A Keychain item is a row in a database. Three values identify the row: its type, a service name and an account name.

```swift
private var item: [CFString: Any] {
    [
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: "com.iosplaybook.keychain-storage",
        kSecAttrAccount: "refreshToken"
    ]
}
```

To save, update that row. If it doesn't exist yet, add it.

```swift
let secret = Data(token.utf8)

var status = SecItemUpdate(item as CFDictionary, [kSecValueData: secret] as CFDictionary)
if status == errSecItemNotFound {
    var newItem = item
    newItem[kSecValueData] = secret
    status = SecItemAdd(newItem as CFDictionary, nil)
}
guard status == errSecSuccess else { throw KeychainError(status: status) }
```

Deleting first leaves a moment with no token. If the app quits right then, the user is signed out.

**Load: "not found" is normal. Everything else is an error.**

```swift
if status == errSecItemNotFound { return nil }
guard status == errSecSuccess, let data = result as? Data else {
    throw KeychainError(status: status)
}
```

Say your app runs in the background while the phone is locked. The token is still there, but iOS won't decrypt it, so the read fails with `errSecInteractionNotAllowed`.

Turn that into `nil`, and your app thinks the user signed out.

**Delete: only say "signed out" after it worked.**

```swift
try store.delete()
isSignedIn = false
```

If the delete fails, the token is still there. The user should see an error, not a sign-in screen.

---

## 3. Prove it

`starter/` and `final/` run the same five tests. The test file is identical.

```bash
make -C starter test   # fails: this is the leak
make -C final test     # passes
```

The line that matters, from each run:

```text
starter  ✘ Test "Signing in keeps the token out of UserDefaults" failed
final    ✔ Test "Signing in keeps the token out of UserDefaults" passed
```

The other four pass in both. **The bad version works perfectly, which is why nobody notices it.**

The test signs in, then searches the raw bytes of the app's preferences for the token. A second test plants a secret as text and as data, to prove the search can find both.

You can check by hand too. Run `make -C final open`, run the app, tap **Sign In**, then paste this:

```bash
ID=com.iosplaybook.keychain-storage.final
plutil -p "$(xcrun simctl get_app_container booted $ID data)/Library/Preferences/$ID.plist"
```

On a fresh install you'll see "no such file". The app saved nothing in `UserDefaults`, so the file was never created.

**What this doesn't prove:** how well an iPhone encrypts the Keychain. The Simulator has no iPhone hardware, so these tests only show that the token left `UserDefaults`.

---

## 4. Know the cost

- **More code.** The store goes from 17 lines to 53.
- **More errors.** Every Keychain call can fail, and your app has to handle it.
- **Tokens outlive the app.** Deleting an app deletes its folder. The token is in the system's database, so it stays. Reinstall `final/` and you're still signed in (tested on an iOS 26.5 Simulator).

If you don't want that last one, save a "has launched" flag in `UserDefaults`. It disappears with the app, so when it's missing, delete the token.

This chapter also leaves three things open:

- **Old tokens.** Users who update your app still have the old copy in `UserDefaults` until you delete it.
- **When it can be read.** By default, iOS only decrypts the item while the phone is unlocked. The item can also move to a new phone through an encrypted backup. [[5]](#sources) Decide if that's what you want.
- **Code inside your app.** `securityd` checks which app is asking, not which code. A third-party SDK in your app can read the token too.

---

## 5. Fix your own app

1. **Search.** Find everything you save in `UserDefaults`:

   ```bash
   grep -rnE 'UserDefaults|@AppStorage' --include='*.swift' .
   ```

2. **Sort.** Theme, sort order, last tab → leave it. Token, password, recovery code → move it.
3. **Copy** `TokenStore.swift` and `KeychainTokenStore.swift`. Change the service name to your own.
4. **Switch** the one line that creates the store.
5. **Delete** the old value from `UserDefaults`, but only after the Keychain save worked.
6. **Add the test.** Copy `preferencesContain` and run it after your real sign-in.

Then use this in code review:

> **[Value]** is a secret, and this saves it in **[place]**. Please move it to the Keychain.

For example:

> **The refresh token** is a secret, and this saves it in **`@AppStorage`**. Please move it to the Keychain.

Start with the search in step 1.

---

## Sources

1. Apple Platform Security, [Data Protection overview](https://support.apple.com/guide/security/data-protection-overview-secf6276da8a/web)
2. Apple, [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults)
3. Apple Platform Security, [Keybags for Data Protection](https://support.apple.com/guide/security/keybags-for-data-protection-sec6483d5760/web)
4. Apple Platform Security, [Keychain data protection](https://support.apple.com/guide/security/keychain-data-protection-secb0694df1a/web)
5. Apple, [kSecAttrAccessibleWhenUnlocked](https://developer.apple.com/documentation/security/ksecattraccessiblewhenunlocked)

Part of [Part IV · Security & Privacy](../README.md).
