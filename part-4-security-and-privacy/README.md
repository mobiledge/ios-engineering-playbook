# Part IV · Security & Privacy

*Deny by default; allow by proof.*

Your app runs on a device you don't control, over a network you don't own, in a binary anyone can inspect.

The sandbox won't save you from careless storage. A Face ID prompt won't help if all it does is flip a boolean. And one token refresh race can turn a busy morning into a mass logout.

Security isn't a feature you add. It's a boundary you defend.

Eighteen chapters. One concept each. The naive way first, then the right way.

> **In progress.** Chapter titles link here as each chapter lands.

## Chapters

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security &amp; Privacy</b>
│
├── <b>Keychain Services</b>
│   ├── Primer · <a href="keychain-services.md">Keychain Services</a>    — <em>The operating system owns the vault; your app submits queries.</em>
│   ├── 01 · <a href="01-keychain-storage/">Keychain Storage</a>         — <em>Secrets belong in the Keychain, never in a property list.</em>
│   ├── 02 · Keychain Accessibility   — <em>Every secret declares when it can be read.</em> (planned)
│   ├── 03 · Biometric Binding        — <em>A boolean is not a lock.</em> (planned)
│   ├── 04 · Secure Enclave Keys      — <em>A key that can be copied will be.</em> (planned)
│   └── 05 · Secret Migration         — <em>Never delete the old copy until the new one reads back.</em> (planned)
│
├── <b>Storage &amp; Cryptography</b>
│   ├── 06 · File Protection          — <em>A locked phone should mean locked files.</em> (planned)
│   ├── 07 · Account Isolation        — <em>Sign-out ends the data, not just the session.</em> (planned)
│   └── 08 · Authenticated Encryption — <em>Encryption hides data; only authentication proves nobody changed it.</em> (planned)
│
├── <b>Data Leakage</b>
│   ├── 09 · Response Caching         — <em>The cache is storage you forgot you had.</em> (planned)
│   ├── 10 · Log Redaction            — <em>Log the event, never the secret.</em> (planned)
│   └── 11 · App Switcher Snapshots   — <em>Cover the screen before the system photographs it.</em> (planned)
│
├── <b>API Security</b>
│   ├── 12 · PKCE                     — <em>A stolen login code must be worthless.</em> (planned)
│   ├── 13 · Token Refresh            — <em>A token refresh race is an outage in disguise.</em> (planned)
│   ├── 14 · Public-Key Pinning       — <em>Pin the key, and always pack a spare.</em> (planned)
│   └── 15 · Embedded Secrets         — <em>If it ships in the app, it isn't a secret.</em> (planned)
│
└── <b>Platform Interaction</b>
    ├── 16 · Deep Link Validation     — <em>A URL is a request, not a command.</em> (planned)
    ├── 17 · JavaScript Bridges       — <em>Know which page is calling before native code answers.</em> (planned)
    └── 18 · Permission Minimization  — <em>Ask for the photo, not the library.</em> (planned)
</pre>

No chapter depends on another. Start with the [Keychain Services primer](keychain-services.md) if you want the mental model up front; each Keychain lab (`01`–`05`) then turns one knob at a time.

## Threat Model

You cannot defend against an attacker you haven't named. Part IV has five:

- **Physical Access:** someone using the phone, like a thief or the next person to sign in on a shared device.
- **Storage:** someone reading or changing saved data, through a backup, a forensic tool, or a compromised phone.
- **Network:** a hostile Wi-Fi network, or a proxy whose certificate the phone trusts.
- **App or Web:** another app or page that can open your URLs or load inside your web view.
- **Reverse Engineering:** anyone who downloads the app and looks inside it.

The first four are after your user's data. The fifth is usually after your backend.

Some damage needs no attacker. **Excess Permissions** means asking for more access than you need. **Implementation Error** means a bug in your own code, like one that loses a session or logs everyone out.

## Lab Overview

| Chapter | Naive way (`starter/`) | Right way (`final/`) | Threat | Proof |
|---|---|---|---|---|
| 01 · [Keychain Storage](01-keychain-storage/) | Save token in `UserDefaults` | Save it in the Keychain | Storage | Simulator |
| 02 · Keychain Accessibility | Use default class; background reads fail while locked | Declare the class each item needs | Implementation Error | iPhone |
| 03 · Biometric Binding | Let Face ID flip `isUnlocked = true` | Gate the Keychain item itself with Face ID | Physical Access | iPhone |
| 04 · Secure Enclave Keys | Generate an exportable private key | Keep the key inside the Secure Enclave | Storage | iPhone |
| 05 · Secret Migration | Delete old copy even if the save fails | Save, read back, then delete | Implementation Error | Simulator |
| 06 · File Protection | Use default class; locked files stay readable after first unlock | Use `.complete` protection | Storage | iPhone |
| 07 · Account Isolation | Share one cache across all users | Isolate cache per account and wipe on sign-out | Physical Access | Simulator |
| 08 · Authenticated Encryption | Encrypt without tamper detection | Use `AES.GCM` and reject altered bytes | Storage | Simulator |
| 09 · Response Caching | Let private responses hit the disk cache | Keep sensitive responses out of disk cache | Storage | Simulator |
| 10 · Log Redaction | Log the token as `.public` | Keep logged values private by default | Storage | Simulator |
| 11 · App Switcher Snapshots | Leave sensitive screens in the app switcher | Cover the screen when the app goes inactive | Physical Access | Simulator |
| 12 · PKCE | Accept a login code from any caller | Require the PKCE verifier only the app holds | App or Web | Simulator |
| 13 · Token Refresh | Let six 401s trigger six refreshes | Coalesce into one refresh shared by all callers | Implementation Error | Simulator |
| 14 · Public-Key Pinning | Trust any CA the phone trusts | Pin the server's public key plus a backup | Network | Simulator |
| 15 · Embedded Secrets | Ship an API key in the app | Keep the key on the server | Reverse Engineering | Mac |
| 16 · Deep Link Validation | Act on any incoming URL | Parse into an allow-listed route or reject | App or Web | Simulator |
| 17 · JavaScript Bridges | Let any loaded page call native code | Verify the sender's origin before answering | App or Web | Simulator |
| 18 · Permission Minimization | Request full photo library access for one avatar | Use `PhotosPicker` with no permission prompt | Excess Permissions | Simulator |

`starter/` is correct everywhere except for the one mistake the chapter is about, so the diff is the lesson:

```bash
diff -r starter final
```

Where a proof needs an **iPhone**, automated tests cover what the Simulator can show and the chapter gives the device steps for the rest. Where it needs a **Mac**, the proof inspects the built binary directly (`strings`, `otool`).

## Security Checklist

Before you call a fix done, answer five questions:

1. Where is the trust boundary?
2. Who holds the secret, and where does it live?
3. What happens when the state changes: phone locked, phone rebooted, account switched, certificate rotated?
4. When it fails, does it fail closed or open?
5. What does this *not* protect against?

**Trust is not an assumption. It's something your system must earn.**

---

Part IV of [The iOS Engineering Playbook](../README.md).
