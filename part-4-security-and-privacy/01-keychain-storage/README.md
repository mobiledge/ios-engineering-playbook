# Keychain Storage

*Secrets belong in the Keychain, never in a property list.*

> **New to Keychain Services?** Read the 5-minute [Keychain Services mental model](../keychain-services.md) first—this chapter uses its four core operations (`SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate`, `SecItemDelete`) and `OSStatus`.

When someone signs in to your app, your server sends back a **refresh token**. It's a long string of text. Your app sends it back to the server later. That way, the user doesn't have to type their password again.

Most servers only check that the token is valid. They don't check who sent it.

So if someone copies the token, the copy works too. It's like a coat check ticket: whoever hands it over gets the coat.

That's why it matters where your app saves the token. This chapter is about that one choice.

## The quick way leaves the token in plain text

iOS gives every app a simple place to save settings, called `UserDefaults`. It's meant for small things, like a theme or a sort order.

It's tempting to save the token there too, because it takes one line:

```swift
// starter/Sources/UserDefaultsTokenStore.swift
func save(_ token: String) {
    UserDefaults.standard.set(token, forKey: key)
}
```

And it works. Close the app, open it again, and you're still signed in. Nothing looks wrong.

Now let's look at the file it created.

1. Run `make -C starter open`, then run the app on a Simulator.
2. Tap **Sign In**.
3. Paste this into Terminal:

```bash
ID=com.iosplaybook.keychain-storage.starter
plutil -p "$(xcrun simctl get_app_container booted $ID data)/Library/Preferences/$ID.plist"
```

You'll see this:

```text
{
  "refreshToken" => "rt_demo_9f8a7b6c5d4e3f2a"
}
```

That's the whole token. Anyone who can read this file can copy it.

## How someone else could read that file

You may be wondering: doesn't iOS encrypt my app's files?

It does. Encrypting a file means scrambling it. You need the right key to read it. [[1]](#sources)

But iOS also unscrambles the file for anything that's allowed to read it. Your app is allowed. So is a backup.

Let's look at an example. A user backs up their iPhone to a computer. They don't set a backup password. The backup now has its own copy of your file.

`UserDefaults` doesn't add any encryption of its own. [[2]](#sources) So in that copy, the token is plain text. [[3]](#sources) Anyone who gets the backup can read it.

## What the Keychain does differently

iOS has another place to save things, and this one is made for secrets. It's called the **Keychain**.

With `UserDefaults`, the token sits in a file in your app's folder. With the Keychain, your app never touches the file. It has to ask iOS for the token.

Each time your app asks, three things happen: [[4]](#sources)

1. **iOS checks which app is asking.** Every app carries a signed identity. If the request comes from another developer's app, iOS refuses.
2. **iOS unscrambles that one token.** To do this, it needs the Secure Enclave. That's a separate processor inside the iPhone that protects the keys.
3. **iOS hands the token to your app.**

Now think about that backup again. It still copies the token, but this time the copy stays scrambled. The key never leaves the phone. So nobody can read the token from the backup. [[3]](#sources)

## Switching takes one line

In our app, only one line decides where the token is saved. So that's the only line we change:

```diff
 static func makeTokenStore() -> any TokenStore {
-    UserDefaultsTokenStore()
+    KeychainTokenStore()
 }
```

The rest of the app doesn't notice. It only knows that it can save, load and delete a token. It doesn't know where the token goes.

The new code is in [`KeychainTokenStore.swift`](final/Sources/KeychainTokenStore.swift). It has three jobs, so let's take them one at a time.

### Saving: update the token, or add it if it's new

The Keychain works like a table. Each secret is one row.

To find your row, iOS needs three things: the kind of item, a service name and an account name. Together, they work like a label:

```swift
private var item: [CFString: Any] {
    [
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: "com.iosplaybook.keychain-storage",
        kSecAttrAccount: "refreshToken"
    ]
}
```

Now we can save. First, we try to update the row. If there's no row yet, we add one:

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

You could delete the old row and add a new one instead. But then there's a moment with no token at all. If the app closes in that moment, the user is signed out.

### Loading: "no token" is not the same as "can't read it now"

Sometimes there's no token. That's normal. It means the user hasn't signed in.

Other times there is a token, but iOS can't give it to you yet. For example, your app might run in the background while the phone is locked. The token is still there. But iOS won't unscramble it until the phone is unlocked.

These two cases need different answers. So we return `nil` only when there's no token. For anything else, we report an error:

```swift
if status == errSecItemNotFound { return nil }
guard status == errSecSuccess, let data = result as? Data else {
    throw KeychainError(status: status)
}
```

Here's why this matters. Imagine we returned `nil` for both. The user locks their phone, and the app thinks they signed out.

### Deleting: say "signed out" only when it's true

When the user signs out, we delete the token first. Only then do we show them as signed out (in [`SessionModel.swift`](final/Sources/SessionModel.swift)):

```swift
try store.delete()
isSignedIn = false
```

The order matters. If the delete fails, the token is still on the phone. The user should see an error, not a sign-in screen.

## How we know it worked

Both versions of the app run the same five tests. One of them matters most.

It signs in, then searches everything the app saved in `UserDefaults`. If it finds the token, it fails.

```bash
make -C starter test   # fails: this is the leak
make -C final test     # passes
```

```text
starter  ✘ Test "Signing in keeps the token out of UserDefaults" failed
final    ✔ Test "Signing in keeps the token out of UserDefaults" passed
```

`starter/` is supposed to fail. That failure is the leak, caught by a test.

But what if the search itself is broken? Then it would find nothing, and the test would pass for the wrong reason. So another test saves a fake secret on purpose. It checks that the search finds it.

You can also look for yourself. Run `make -C final open`, run the app, tap **Sign In**, then paste this:

```bash
ID=com.iosplaybook.keychain-storage.final
plutil -p "$(xcrun simctl get_app_container booted $ID data)/Library/Preferences/$ID.plist"
```

On a fresh install, you'll see "no such file". The app saved nothing in `UserDefaults`, so the file was never created.

These tests have one limit. The Simulator isn't a real iPhone. So they prove that the token left `UserDefaults`. They don't prove how well an iPhone protects the Keychain. For that, we're relying on Apple's documentation.

## What the Keychain costs you

**You write more code.** Our storage file grows from 17 lines to 53.

**You handle more errors.** Any Keychain call can fail, so your app needs to be ready for that.

**The token stays after the app is deleted.** Deleting an app deletes its folder, but the token isn't in that folder. It's in the Keychain, which belongs to iOS. So if the user installs the app again, they're still signed in. We saw this happen on an iOS 26.5 Simulator.

If you don't want that, save a small "has launched" note in `UserDefaults`. The note is deleted with the app. So if the note is missing, this is a new install, and you can delete the old token.

Add that note in the same release that moves the token to the Keychain. If you add it later, people who update won't have the note either. You'd sign them out by mistake.

## What this doesn't fix

**Old copies of the token.** If your app already saves tokens in `UserDefaults`, they stay there after an update. You have to delete them yourself.

**When the token can be read, and where it can go.** By default, your app can read the token only while the phone is unlocked. The token can also move to the user's next phone, through a backup that has a password. [[5]](#sources) Check that this is what you want.

**Other code inside your app.** iOS checks which app is asking, not which part of the app. Say you add someone else's code, like an analytics library. That code can read the token too.

## How to fix your own app

1. **Find what you save.** This lists every place your code uses `UserDefaults`:

   ```bash
   grep -rnE 'UserDefaults|@AppStorage' --include='*.swift' .
   ```

2. **Pick out the secrets.** A theme can stay. A token, password or recovery code has to move. Saving it as JSON doesn't hide it, so check for that too.
3. **Copy two files:** [`TokenStore.swift`](final/Sources/TokenStore.swift) and [`KeychainTokenStore.swift`](final/Sources/KeychainTokenStore.swift). Change the service name to your own.
4. **Switch the one line** that decides where the token is saved.
5. **Delete the old copy** from `UserDefaults`, but only after the Keychain save has worked.
6. **Add the test.** Copy `preferencesContain` from [`TokenStorageTests.swift`](final/Tests/TokenStorageTests.swift), and run it after your own sign-in.

Start with the first step. It shows you whether you have this problem.

## Sources

1. Apple Platform Security, [Data Protection overview](https://support.apple.com/guide/security/data-protection-overview-secf6276da8a/web)
2. Apple, [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults)
3. Apple Platform Security, [Keybags for Data Protection](https://support.apple.com/guide/security/keybags-for-data-protection-sec6483d5760/web)
4. Apple Platform Security, [Keychain data protection](https://support.apple.com/guide/security/keychain-data-protection-secb0694df1a/web)
5. Apple, [kSecAttrAccessibleWhenUnlocked](https://developer.apple.com/documentation/security/ksecattraccessiblewhenunlocked)

Part of [Part IV · Security & Privacy](../README.md).
