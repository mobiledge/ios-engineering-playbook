# Keychain Storage

*Secrets belong in the Keychain, never in a property list.*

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

# **Keychain Services API**

*The operating system owns the vault. Your app gets a key.*

The first thing to understand about Keychain is that it isn't a Swift storage framework.

It's a **system security service exposed through a C API**.

Apple calls this API **Keychain Services**.

Swift is simply the language you're using to communicate with it.

Once you understand that, the API becomes much easier to reason about.

## **1. The architecture**

Think of a Keychain operation as a conversation between three parties.

**Your iOS application**

Swift code · Keychain wrapper · Security framework

Security API · SecItem functions

**Keychain Services**

Item lookup · Access policies · Security checks

**iOS security infrastructure**

Protected storage · Encryption · Data protection

Your application doesn't directly manipulate the underlying Keychain database.

It submits requests. The operating system evaluates them and returns a result.

This distinction matters: **your app requests access. It doesn't grant itself access.**

## **2. The API has two building blocks**

Almost everything you'll do with Keychain revolves around two concepts:

1. Keychain items.
2. Query dictionaries.

### **Keychain items**

An item is a piece of information stored in Keychain.

Apple supports several item classes.

| Item class                  | What it stores                     |
| --------------------------- | ---------------------------------- |
| `kSecClassGenericPassword`  | Passwords, tokens, secrets         |
| `kSecClassInternetPassword` | Internet credentials               |
| `kSecClassKey`              | Cryptographic keys                 |
| `kSecClassCertificate`      | Digital certificates               |
| `kSecClassIdentity`         | Certificate + private key identity |

For everyday iOS application development, you'll encounter `kSecClassGenericPassword` most frequently.

For example:

- Access tokens
- Refresh tokens
- API credentials
- User passwords
- Encryption secrets

### **Query dictionaries**

Keychain uses dictionaries to describe what you want to do.

A query isn't SQL. It's a collection of attributes and instructions.

For example:

```
let query: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "com.example.myapp",
    kSecAttrAccount as String: "accessToken"
]
```

This describes an item using three attributes:

| Attribute         | Meaning                    |
| ----------------- | -------------------------- |
| `kSecClass`       | What kind of item?         |
| `kSecAttrService` | Which application service? |
| `kSecAttrAccount` | Which account or secret?   |

Think of these as the item's identity.

The actual secret is stored separately as `kSecValueData`.

## **3. The four operations**

There are only four fundamental operations in the `SecItem` API.

# **01**

**SecItemAdd**

Create a new item.

# **02**

**SecItemCopyMatching**

Find and retrieve an existing item.

# **03**

**SecItemUpdate**

Modify an existing item.

# **04**

**SecItemDelete**

Remove an existing item.

Let's understand what each one actually does.

### **A. SecItemAdd: Save a secret**

You provide:

- The item type.
- Its identifying attributes.
- The secret itself.
- Its accessibility requirements.

```
func save(token: String) throws {
    let query: [String: Any] = [
        kSecClass as String:
            kSecClassGenericPassword,

        kSecAttrService as String:
            "com.example.myapp",

        kSecAttrAccount as String:
            "accessToken",

        kSecAttrAccessible as String:
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,

        kSecValueData as String:
            Data(token.utf8)
    ]

    let status = SecItemAdd(
        query as CFDictionary,
        nil
    )

    guard status == errSecSuccess else {
        throw KeychainError.operationFailed(status)
    }
}
```

Notice something important.

`SecItemAdd` doesn't overwrite an existing item.

If you try to save another item with the same identity, Keychain returns:

```
errSecDuplicateItem
```

This is intentional. Adding and updating are different operations.

### **B. SecItemCopyMatching: Retrieve a secret**

This function has an interesting name.

It doesn't simply return a value. It searches Keychain using your query and places the result into an output parameter.

```
func readToken() throws -> String? {

    let query: [String: Any] = [
        kSecClass as String:
            kSecClassGenericPassword,

        kSecAttrService as String:
            "com.example.myapp",

        kSecAttrAccount as String:
            "accessToken",

        kSecReturnData as String:
            true,

        kSecMatchLimit as String:
            kSecMatchLimitOne
    ]

    var result: CFTypeRef?

    let status = SecItemCopyMatching(
        query as CFDictionary,
        &result
    )

    guard status != errSecItemNotFound else {
        return nil
    }

    guard status == errSecSuccess,
          let data = result as? Data,
          let token = String(data: data, encoding: .utf8)
    else {
        throw KeychainError.operationFailed(status)
    }

    return token
}
```

Two things deserve attention.

**1.&#x20;**`kSecReturnData`

You're explicitly asking Keychain to return the stored secret.

Without it, you might find the item but not retrieve its contents.

**2.&#x20;**`kSecMatchLimitOne`

You're asking for one matching item.

Keychain can return multiple matching items, so this controls the result.

The result itself is a `CFTypeRef?`, an opaque Core Foundation reference. You cast it into the expected Swift type.

### **C. SecItemUpdate: Change a secret**

Here's where the API's design becomes particularly interesting.

Update takes two dictionaries.

- First dictionary: Find the item.
- Second dictionary: Change its attributes or value.

```
func updateToken(_ token: String) throws {

    let query: [String: Any] = [
        kSecClass as String:
            kSecClassGenericPassword,

        kSecAttrService as String:
            "com.example.myapp",

        kSecAttrAccount as String:
            "accessToken"
    ]

    let attributes: [String: Any] = [
        kSecValueData as String:
            Data(token.utf8)
    ]

    let status = SecItemUpdate(
        query as CFDictionary,
        attributes as CFDictionary
    )

    guard status == errSecSuccess else {
        throw KeychainError.operationFailed(status)
    }
}
```

The first dictionary identifies the item.

The second describes the modification.

This separation is fundamental to understanding Keychain.

### **D. SecItemDelete: Remove a secret**

Deletion only needs an identification query.

```
func deleteToken() throws {

    let query: [String: Any] = [
        kSecClass as String:
            kSecClassGenericPassword,

        kSecAttrService as String:
            "com.example.myapp",

        kSecAttrAccount as String:
            "accessToken"
    ]

    let status = SecItemDelete(
        query as CFDictionary
    )

    guard status == errSecSuccess ||
          status == errSecItemNotFound
    else {
        throw KeychainError.operationFailed(status)
    }
}
```

Treating an already absent item as successfully deleted is a useful application-level convention.

## **4. Understand the query dictionary**

This is probably the most important part of the entire API.

Keychain dictionaries contain several different kinds of information. Don't treat them all as interchangeable.

| Category       | Examples                             | Purpose                          |
| -------------- | ------------------------------------ | -------------------------------- |
| Item class     | `kSecClass`                          | What are we storing?             |
| Identity       | `kSecAttrService`, `kSecAttrAccount` | Which item?                      |
| Value          | `kSecValueData`                      | What is the secret?              |
| Accessibility  | `kSecAttrAccessible`                 | When can it be accessed?         |
| Access control | `kSecAttrAccessControl`              | What authentication is required? |
| Return options | `kSecReturnData`                     | What should be returned?         |
| Search options | `kSecMatchLimit`                     | How should results be selected?  |

Here's a useful distinction:

**An item has an identity.**

IDENTITY

`GenericPassword + Service + Account`

STORED VALUE

`Data("eyJhbGciOi...")`

PROTECTION POLICY

`WhenUnlockedThisDeviceOnly`

The identity tells Keychain which item you're talking about.

The value is what you're storing.

The protection policy determines the conditions under which the system permits access.

Apple's documentation: [Keychain items](https://developer.apple.com/documentation/security/keychain-items?changes=__3\&utm_source=chatgpt.com).

## **5. Accessibility: When can the secret be accessed?**

Storing something securely is not enough.

You must also decide when it should be available.

This is controlled by `kSecAttrAccessible`.

The most important options:

| Attribute                        | Access condition                               |
| -------------------------------- | ---------------------------------------------- |
| `WhenUnlocked`                   | Device must be unlocked                        |
| `WhenUnlockedThisDeviceOnly`     | Unlocked, not migrated to another device       |
| `AfterFirstUnlock`               | Available after first unlock following reboot  |
| `AfterFirstUnlockThisDeviceOnly` | Same, but not migrated                         |
| `WhenPasscodeSetThisDeviceOnly`  | Requires a passcode; restricted to this device |

A practical example:

```
kSecAttrAccessible as String:
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly
```

This is a reasonable starting point for a sensitive authentication token that only needs to be accessed while the user is using the app.

But consider a background refresh operation.

The device might be locked.

You may need an `AfterFirstUnlock` policy instead.

**Security is a negotiation between protection and availability.**

Choose the most restrictive policy that still supports the application's requirements.

Apple reference: [Restricting Keychain item accessibility](https://developer.apple.com/documentation/security/restricting-keychain-item-accessibility?utm_source=chatgpt.com).

## **6. Access control: Who can retrieve the secret?**

Accessibility answers:

*When can the item be accessed?*

Access control answers:

*What must happen before the item can be accessed?*

This is where Keychain becomes particularly powerful.

You can require:

- Device passcode.
- Biometric authentication.
- User presence.
- A particular biometric enrollment state.

The API responsible is `SecAccessControl`.

### **Example: Require Face ID or Touch ID**

```
var error: Unmanaged<CFError>?

guard let accessControl = SecAccessControlCreateWithFlags(
    nil,
    kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    .biometryCurrentSet,
    &error
) else {
    throw error!.takeRetainedValue()
}

let query: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "com.example.myapp",
    kSecAttrAccount as String: "privateToken",
    kSecAttrAccessControl as String: accessControl,
    kSecValueData as String: Data(token.utf8)
]

let status = SecItemAdd(query as CFDictionary, nil)
```

Look at this flag:

```
.biometryCurrentSet
```

It means the item is tied to the currently enrolled biometric set.

If the user changes their biometric enrollment, access to that item is invalidated.

Other useful flags:

| Flag                  | Meaning                          |
| --------------------- | -------------------------------- |
| `.biometryAny`        | Any enrolled biometric           |
| `.biometryCurrentSet` | Current biometric enrollment     |
| `.userPresence`       | Biometric or device passcode     |
| `.devicePasscode`     | Device passcode                  |
| `.privateKeyUsage`    | Restricts private-key operations |

The important distinction:

`kSecAttrAccessible`**&#x20;controls availability.&#x20;**`SecAccessControl`**&#x20;imposes authentication requirements.**

When retrieving an item protected by biometric authentication, Keychain can trigger the system authentication interface as part of the operation.

You don't implement Face ID yourself. You configure the policy and let the operating system enforce it.

Apple reference: [SecAccessControlCreateFlags](https://developer.apple.com/documentation/security/secaccesscontrolcreateflags?utm_source=chatgpt.com).

## **7. Keychain sharing: Access Groups**

Your app isn't necessarily the only app that can access a Keychain item.

Apple supports sharing Keychain items between applications belonging to the same developer team, through **Keychain Access Groups**.

Imagine you have:

- Main banking app
- Banking widget
- Banking app extension

You might want all three to access the same authentication credential.

You configure a shared Keychain Access Group in Xcode's Signing & Capabilities.

Then specify it when creating an item:

```
kSecAttrAccessGroup as String:
    "TEAMID.com.example.shared"
```

The other applications must have the appropriate entitlement too.

**Shared Keychain**

Main app

Widget

Extension

**Shared Keychain Access Group**

Common credentials, governed by entitlements and item access policies

This is useful for app extensions, widgets and applications that form part of a larger product.

It is not automatic. The entitlement must authorize the group.

## **8. iCloud Keychain synchronization**

Keychain items can also be synchronized between a user's Apple devices.

This is controlled by:

```
kSecAttrSynchronizable as String: true
```

For example, an eligible credential could be available across an iPhone and iPad signed into the same Apple Account.

But synchronization introduces an important trade-off.

| Device-only                                 | Synchronizable                      |
| ------------------------------------------- | ----------------------------------- |
| Remains on the originating device           | Can sync across eligible devices    |
| Uses `ThisDeviceOnly` accessibility options | Cannot use `ThisDeviceOnly` options |
| Smaller exposure surface                    | Greater availability                |

Not every Keychain item is suitable for synchronization.

For example, a device-bound private key or a secret that must never leave a particular device should not be synchronized.

## **9. OSStatus: Understanding Keychain errors**

Keychain doesn't throw Swift errors.

Its functions return an `OSStatus` integer.

You need to interpret that result.

Some important codes:

| Status                        | Meaning                              |
| ----------------------------- | ------------------------------------ |
| `errSecSuccess`               | Operation succeeded                  |
| `errSecItemNotFound`          | No matching item                     |
| `errSecDuplicateItem`         | Item already exists                  |
| `errSecInteractionNotAllowed` | Interaction is currently unavailable |
| `errSecAuthFailed`            | Authentication failed                |
| `errSecParam`                 | Invalid parameter                    |
| `errSecMissingEntitlement`    | Required entitlement missing         |

For debugging, Apple provides:

```
let message = SecCopyErrorMessageString(
    status,
    nil
) as String?
```

This converts an `OSStatus` into a human-readable error message.

One important design decision:

Don't expose raw `OSStatus` values throughout your application.

Translate them into meaningful domain errors.

For example:

```
enum KeychainError: Error {
    case itemNotFound
    case duplicateItem
    case authenticationFailed
    case interactionNotAllowed
    case missingEntitlement
    case operationFailed(OSStatus)
}
```

Your repository should speak application language, not Security framework language.

## **10. A few implementation details that matter**

There are some aspects of the API that are easy to overlook.

### **A. Keychain operations are synchronous**

`SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate` and `SecItemDelete` are synchronous calls.

They block the calling thread.

That means you shouldn't casually perform them on the main thread, particularly when designing an authentication flow.

Apple explicitly documents this performance consideration for both adding and retrieving items.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://developer.apple.com\&sz=32)

Apple Developer Documentation+1



With Swift concurrency, you can isolate the operations:

```
actor KeychainService {
    func readToken() throws -> String? {
        // SecItemCopyMatching(...)
    }

    func saveToken(_ token: String) throws {
        // SecItemAdd(...)
    }
}
```

An actor provides isolation, but remember that actor isolation alone doesn't guarantee background execution. For expensive or potentially blocking operations, explicitly use a background execution strategy.

### **B. Adding isn't the same as upserting**

A common mistake is assuming that calling `SecItemAdd` twice replaces the existing value.

It doesn't.

A typical save-or-update strategy is:

1. Attempt `SecItemAdd`.
2. If the result is `errSecDuplicateItem`, call `SecItemUpdate`.
3. Handle all other errors.

This is commonly called an *upsert*.

### **C. Don't store everything in Keychain**

Keychain is designed for small, sensitive pieces of information.

It isn't a general-purpose database.

Good candidates:

- Authentication tokens
- Passwords
- Encryption keys
- Private cryptographic material

Poor candidates:

- User profiles
- Large JSON documents
- Cached API responses
- Application preferences

Use the right storage mechanism for the right data.

## **11. How I'd structure this in a real iOS application**

I wouldn't allow individual ViewModels to call `SecItemAdd` or `SecItemCopyMatching`.

I'd hide the Security framework behind a small abstraction.

**ViewModel**

Requests a token

**AuthenticationRepository**

Owns authentication state and token lifecycle

**KeychainService**

Provides a Swift-friendly storage interface

**Security.framework**

SecItemAdd · SecItemCopyMatching · SecItemUpdate · SecItemDelete

The abstraction might look like this:

```
protocol SecureStorage {
    func save(
        _ data: Data,
        for key: String
    ) async throws

    func read(
        for key: String
    ) async throws -> Data?

    func delete(
        for key: String
    ) async throws
}
```

The implementation knows about:

- `Security.framework`
- Query dictionaries
- Accessibility policies
- Access control
- OSStatus
- Core Foundation bridging

The rest of the application doesn't.

This is a useful application of dependency inversion: your authentication logic depends on a storage contract, not Apple's low-level API.

## **12. The complete mental model**

Here's what I'd want you to remember when working with Keychain.

| Concept                          | API                                  |
| -------------------------------- | ------------------------------------ |
| What am I storing?               | `kSecClass`                          |
| How do I identify it?            | `kSecAttrService`, `kSecAttrAccount` |
| What am I storing inside it?     | `kSecValueData`                      |
| When can I access it?            | `kSecAttrAccessible`                 |
| What authentication is required? | `SecAccessControl`                   |
| Can other apps access it?        | `kSecAttrAccessGroup`                |
| Can it sync across devices?      | `kSecAttrSynchronizable`             |
| How do I save it?                | `SecItemAdd`                         |
| How do I retrieve it?            | `SecItemCopyMatching`                |
| How do I modify it?              | `SecItemUpdate`                      |
| How do I remove it?              | `SecItemDelete`                      |

## **What to study next**

I'd divide the deeper Keychain landscape into four subjects:

1. **Keychain Services:** Item classes, attributes, queries, CRUD and OSStatus.
2. **Data Protection:** Encryption, Secure Enclave, device passcode and accessibility.
3. **Authentication:** LocalAuthentication, Face ID, Touch ID and `SecAccessControl`.
4. **Application Architecture:** Keychain wrappers, repositories, token lifecycle and shared access groups.

These are related, but they aren't the same subject.

In particular, don't confuse Keychain with Secure Enclave. Keychain is a credential and secret management service. Secure Enclave is a hardware-backed security subsystem that can protect cryptographic keys and perform certain operations without exposing private key material.

**The key idea: Keychain doesn't just store secrets. It lets you define the conditions under which those secrets can be used.**

That's the part worth understanding deeply.

Useful Apple documentation:

- [Keychain Services overview](https://developer.apple.com/documentation/security/keychain-items?changes=__3\&utm_source=chatgpt.com)
- [Restricting Keychain item accessibility](https://developer.apple.com/documentation/security/restricting-keychain-item-accessibility?utm_source=chatgpt.com)
- [SecItemAdd](https://developer.apple.com/documentation/security/secitemadd%28_%3A_%3A%29?changes=__3\&utm_source=chatgpt.com)
- [SecItemCopyMatching](https://developer.apple.com/documentation/security/secitemcopymatching%28_%3A_%3A%29?utm_source=chatgpt.com)
