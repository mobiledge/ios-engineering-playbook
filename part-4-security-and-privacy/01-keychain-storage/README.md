# Keychain Storage

*Secrets belong in the Keychain, never in a property list.*

If your app saves its login token in `UserDefaults`, that token is sitting in an unencrypted file.

Apple says so in its own docs: "The defaults system stores information on disk in an unencrypted format." [[1]](#sources)

A login token works like a password. Whoever copies it can act as your user until it expires or you cancel it.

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

On a real phone, backups include this file. If the user didn't encrypt the backup, the file isn't encrypted either. [[2]](#sources)

*"I save mine as JSON data, so I'm fine."*

You're not. `plutil` prints data as shortened hex, but the token is still in the file. Run `strings` on it and you'll see it.

---

## 2. Move it to the Keychain

The Keychain is an encrypted database that iOS runs for you. It lives outside your app's folder, and iOS decides which apps can read each item. [[3]](#sources)

Even in an unencrypted backup, Keychain items stay locked with a key tied to that one phone. [[2]](#sources)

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

```swift
var status = SecItemUpdate(item as CFDictionary, value as CFDictionary)
if status == errSecItemNotFound {
    status = SecItemAdd(item.merging(value) { $1 } as CFDictionary, nil)
}
guard status == errSecSuccess else { throw KeychainError(status: status) }
```

Don't delete the old token and add the new one. If the app quits between those two calls, your user is signed out.

**Load: "not found" is normal. Everything else is an error.**

```swift
if status == errSecItemNotFound { return nil }
guard status == errSecSuccess, let data = result as? Data else {
    throw KeychainError(status: status)
}
```

If you return `nil` for every failure, a Keychain problem looks exactly like a signed-out user. Good luck finding that bug.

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

You can check by hand too. Run `final/`, tap **Sign In**, and use the command from step 1 with `final` at the end of the ID.

There's no token to find. On a fresh install, `plutil` says there's no such file, because the app saved nothing in `UserDefaults`.

**What this doesn't prove:** how well an iPhone encrypts the Keychain. The Simulator has no iPhone hardware, so these tests only show that the token left `UserDefaults`.

---

## 4. Know the cost

- **More code.** The store goes from 17 lines to 50.
- **More errors.** Every Keychain call can fail, and your app has to handle it.
- **Tokens outlive the app.** Delete `final/`, reinstall it, and you're still signed in (tested on an iOS 26.5 Simulator).

If you don't want that last one, save a "has launched" flag in `UserDefaults`. It disappears with the app, so when it's missing, delete the token.

This chapter also leaves three things open:

- **Old tokens.** Users who update your app still have the old copy in `UserDefaults` until you delete it.
- **The default lock setting.** The token is readable whenever the phone is unlocked, and it moves to a new phone through an encrypted backup. [[4]](#sources) Decide if that's what you want.
- **Code inside your app.** The Keychain gives your app the token, so anything running inside your app can read it too.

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

Run the search in step 1 today. You might not like what it finds.

---

## Sources

1. Apple, [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults)
2. Apple Platform Security, [Keybags for Data Protection](https://support.apple.com/guide/security/keybags-for-data-protection-sec6483d5760/web)
3. Apple Platform Security, [Keychain data protection](https://support.apple.com/guide/security/keychain-data-protection-secb0694df1a/web)
4. Apple, [kSecAttrAccessibleWhenUnlocked](https://developer.apple.com/documentation/security/ksecattraccessiblewhenunlocked)

Part of [Part IV · Security & Privacy](../README.md).
