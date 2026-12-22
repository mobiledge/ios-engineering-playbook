# Keychain Services · Mental Model

*The operating system owns the vault; your app submits queries.*

Before diving into the five Keychain labs (`01`–`05`), it helps to see the whole API on one page. Each chapter after this turns **one** knob on the model below.

---

## 1. What Keychain Services actually is

Keychain isn't a Swift storage library and it isn't a file in your app's folder. It is a **system security service exposed through a C API** (`Security.framework`).

```text
Your App (Swift)
  │  builds a CFDictionary query and calls a SecItem* C function
  ▼
Keychain Services (system daemon)
  │  checks app signing identity, access group, lock state, and biometrics
  ▼
iOS Data Protection / Secure Enclave
  │  holds the hardware-backed keys that wrap each item
```

Your app never opens a Keychain file or decrypts bytes itself. It submits a request; iOS checks the policy and decides whether to return the secret.

---

## 2. Two building blocks: items and query dictionaries

Everything in Keychain Services comes down to **items** described by **query dictionaries**.

### Item classes (`kSecClass`)

Every Keychain item has a class that tells iOS what kind of secret it is:

| Item class | Stores |
|---|---|
| `kSecClassGenericPassword` | Tokens, passwords, API secrets, symmetric keys (most common) |
| `kSecClassInternetPassword` | Credentials tied to a server/protocol |
| `kSecClassKey` | Cryptographic keys (including Secure Enclave keys) |
| `kSecClassCertificate` | Digital certificates |
| `kSecClassIdentity` | Certificate + private key pair |

### Anatomy of a query dictionary

A Keychain query isn't SQL—it's a `[CFString: Any]` dictionary bridged to `CFDictionary`. Every key falls into one of five buckets:

| Bucket | Common keys | Question it answers |
|---|---|---|
| **Class & identity** | `kSecClass`, `kSecAttrService`, `kSecAttrAccount` | *Which item am I talking about?* |
| **Value** | `kSecValueData` | *What are the secret bytes?* |
| **Availability & auth** | `kSecAttrAccessible`, `kSecAttrAccessControl` | *When can it be read, and must the user authenticate?* |
| **Scope & sync** | `kSecAttrAccessGroup`, `kSecAttrSynchronizable` | *Can my extensions or other Apple devices see it?* |
| **Search & return** | `kSecReturnData`, `kSecMatchLimit` | *What should the query hand back?* |

Separating those five buckets is the whole trick to reading Keychain code. For a generic password, **class + service + account** form the item's primary key:

```swift
let item: [CFString: Any] = [
    kSecClass: kSecClassGenericPassword,
    kSecAttrService: "com.iosplaybook.keychain-storage",
    kSecAttrAccount: "refreshToken"
]
```

---

## 3. Four operations, one return type

The entire CRUD surface is four C functions:

| Operation | Purpose | What trips people up |
|---|---|---|
| `SecItemAdd` | Create a new item | **Never overwrites.** Returns `errSecDuplicateItem` if the identity already exists. |
| `SecItemCopyMatching` | Find and read an item | Returns nothing unless you ask for it (`kSecReturnData: true`), via an `inout CFTypeRef?`. |
| `SecItemUpdate` | Modify an existing item | Takes **two** dictionaries: the first finds the item, the second lists only the attributes/value to change. |
| `SecItemDelete` | Remove matching items | Returns `errSecItemNotFound` if nothing matched—usually safe to treat as success. |

Because `SecItemAdd` doesn't overwrite, saving a token is an **update-first upsert**: try `SecItemUpdate`, and if it returns `errSecItemNotFound`, call `SecItemAdd`. (Deleting first and re-adding leaves a window where a crash drops the user's token.)

### `OSStatus`, not Swift `throws`

None of the four functions throw. Every call returns an `OSStatus` integer (`Int32`):

| Status | Meaning |
|---|---|
| `errSecSuccess` | Worked |
| `errSecItemNotFound` | No item matched the query |
| `errSecDuplicateItem` | An item with that identity already exists |
| `errSecInteractionNotAllowed` | Item exists, but the device state blocks access (e.g., locked phone) |
| `errSecAuthFailed` | Biometric or passcode check failed |
| `errSecParam` | Invalid or contradictory query dictionary |
| `errSecMissingEntitlement` | App lacks the entitlement for the requested access group or Secure Enclave |

Translate `OSStatus` into a Swift `Error` right at the wrapper boundary so the rest of your app never imports `Security`:

```swift
struct KeychainError: LocalizedError {
    let status: OSStatus

    var errorDescription: String? {
        SecCopyErrorMessageString(status, nil) as String? ?? "Keychain error \(status)"
    }
}
```

---

## 4. The four policy knobs

Storing bytes in the Keychain is only half the story. The other half is telling iOS **under what conditions** it may hand them back:

1. **Availability (`kSecAttrAccessible`)** — *When* can the item be read, and can it move to a new phone via backup?
   - `WhenUnlocked` (default) vs. `AfterFirstUnlock` (needed for background reads while locked)
   - Adding `ThisDeviceOnly` blocks backup migration to another device.
   - `WhenPasscodeSetThisDeviceOnly` requires a device passcode; removing the passcode wipes the item.
2. **Authentication (`SecAccessControl` via `kSecAttrAccessControl`)** — *What must the user prove* before iOS releases the item?
   - Flags like `.biometryCurrentSet`, `.userPresence`, or `.devicePasscode` make the OS itself prompt for Face ID / Touch ID / passcode before returning the bytes.
3. **Sharing (`kSecAttrAccessGroup`)** — *Which of your team's binaries* share the item?
   - Lets your main app, widget, and app extensions share credentials when authorized by matching Xcode Keychain Sharing entitlements.
4. **Sync (`kSecAttrSynchronizable`)** — *Should iCloud Keychain copy it* to the user's other Apple devices?
   - Opt-in (`true`). Incompatible with `ThisDeviceOnly` accessibility classes and never appropriate for device-bound keys.

*(Don't confuse **Keychain** with the **Secure Enclave**: Keychain manages items and policies; the Secure Enclave is a separate hardware processor that can generate and use private keys without ever exposing the raw key bytes to your app or iOS.)*

---

## 5. Three rules of thumb before writing code

- **Small secrets only.** Keychain is built for tokens, passwords, and small keys—not user profiles, large JSON payloads, or cached API responses.
- **Calls are synchronous.** `SecItem*` functions block the calling thread (especially when triggering Face ID). Keep them off the main thread for slow or user-prompting flows.
- **Hide `Security` behind a tiny protocol.** Let your ViewModels and session logic depend on a 3-method protocol (`save`, `load`, `delete`), not query dictionaries or `OSStatus`.

---

## 6. How the next five chapters use this model

Each lab starts with a working app that gets one piece wrong, then turns **one** knob from this page:

| Chapter | Focus in this model | Problem it solves |
|---|---|---|
| [01 · Keychain Storage](01-keychain-storage/) | Class, identity, 4 `SecItem` ops, `OSStatus` | Move tokens out of plaintext `UserDefaults` |
| 02 · Keychain Accessibility *(planned)* | `kSecAttrAccessible` + `ThisDeviceOnly` | Declare when locked/background reads and backup migration are allowed |
| 03 · Biometric Binding *(planned)* | `SecAccessControl` (`.biometryCurrentSet`) | Enforce Face ID in the OS instead of flipping a boolean |
| 04 · Secure Enclave Keys *(planned)* | `kSecClassKey` + `kSecAttrTokenIDSecureEnclave` | Keep private keys non-exportable in hardware |
| 05 · Secret Migration *(planned)* | Safe update/verify/delete lifecycle | Move secrets off `UserDefaults` without dropping active sessions |

---

## Sources

1. Apple, [Keychain Services](https://developer.apple.com/documentation/security/keychain-services)
2. Apple, [Keychain items](https://developer.apple.com/documentation/security/keychain-items)
3. Apple, [Restricting Keychain item accessibility](https://developer.apple.com/documentation/security/restricting-keychain-item-accessibility)
4. Apple, [SecAccessControlCreateFlags](https://developer.apple.com/documentation/security/secaccesscontrolcreateflags)
5. Apple Platform Security, [Keychain data protection](https://support.apple.com/guide/security/keychain-data-protection-secb0694df1a/web)

Part of [Part IV · Security & Privacy](README.md).
