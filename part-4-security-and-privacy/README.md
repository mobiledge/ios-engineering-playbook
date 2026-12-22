# Part IV · Security & Privacy

*Deny by default; allow by proof.*

Your app runs on a device you don't control, over a network you don't own, in a binary anyone can inspect.

The sandbox won't save you from careless storage. A Face ID prompt won't help if all it does is flip a boolean. And one token refresh race can turn a busy morning into a mass logout.

Security isn't a feature you add. It's a boundary you defend.

Eighteen chapters. One concept each. The naive way first, then the right way.

> **Not written yet.** Chapter titles link here as each chapter lands.

## Eighteen chapters. Pick any one.

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security &amp; Privacy</b>
│
├── <b>Data at rest</b>
│   ├── 01 · Keychain Storage         — <em>Secrets belong in the Keychain, never in a property list.</em> (planned)
│   ├── 02 · Keychain Accessibility   — <em>Every secret declares when it can be read.</em> (planned)
│   ├── 03 · File Protection          — <em>A locked phone should mean locked files.</em> (planned)
│   ├── 04 · Account Isolation        — <em>Sign-out ends the data, not just the session.</em> (planned)
│   ├── 05 · Secret Migration         — <em>Never delete the old copy until the new one reads back.</em> (planned)
│   └── 06 · Authenticated Encryption — <em>Encryption hides data; only authentication proves nobody changed it.</em> (planned)
│
├── <b>Hardware &amp; biometrics</b>
│   ├── 07 · Secure Enclave Keys      — <em>A key that can be copied will be.</em> (planned)
│   └── 08 · Biometric Binding        — <em>A boolean is not a lock.</em> (planned)
│
├── <b>Auth &amp; network</b>
│   ├── 09 · PKCE                     — <em>A stolen login code must be worthless.</em> (planned)
│   ├── 10 · Token Refresh            — <em>A token refresh race is an outage in disguise.</em> (planned)
│   ├── 11 · Response Caching         — <em>The cache is storage you forgot you had.</em> (planned)
│   └── 12 · Public-Key Pinning       — <em>Pin the key, and always pack a spare.</em> (planned)
│
└── <b>App surface &amp; privacy</b>
    ├── 13 · Log Redaction            — <em>Log the event, never the secret.</em> (planned)
    ├── 14 · App Switcher Snapshots   — <em>Cover the screen before the system photographs it.</em> (planned)
    ├── 15 · Deep Link Validation     — <em>A URL is a request, not a command.</em> (planned)
    ├── 16 · JavaScript Bridges       — <em>Know which page is calling before native code answers.</em> (planned)
    ├── 17 · Embedded Secrets         — <em>If it ships in the app, it isn't a secret.</em> (planned)
    └── 18 · Permission Minimization  — <em>Ask for the photo, not the library.</em> (planned)
</pre>

No chapter depends on another. The numbers are shelf order, not a reading order.

## What each lab breaks, then fixes

| # | Naive way (`starter/`) | Right way (`final/`) | Threat | Proof |
|---|---|---|---|---|
| 01 | Save token in `UserDefaults` | Save it in the Keychain | Phone | Simulator |
| 02 | Use default class; background reads fail while locked | Declare the class each item needs | Self-inflicted | iPhone |
| 03 | Use default class; locked files stay readable after first unlock | Use `.complete` protection | Phone | iPhone |
| 04 | Share one cache across all users | Isolate cache per account and wipe on sign-out | Phone | Simulator |
| 05 | Delete old copy even if the save fails | Save, read back, then delete | Self-inflicted | Simulator |
| 06 | Encrypt without tamper detection | Use `AES.GCM` and reject altered bytes | Phone | Simulator |
| 07 | Generate an exportable private key | Keep the key inside the Secure Enclave | Phone | iPhone |
| 08 | Let Face ID flip `isUnlocked = true` | Gate the Keychain item itself with Face ID | Phone | iPhone |
| 09 | Accept a login code from any caller | Require the PKCE verifier only the app holds | App or web | Simulator |
| 10 | Let six 401s trigger six refreshes | Coalesce into one refresh shared by all callers | Self-inflicted | Simulator |
| 11 | Let private responses hit the disk cache | Keep sensitive responses out of disk cache | Phone | Simulator |
| 12 | Trust any system-installed CA | Pin the server's public key plus a backup | Network | Simulator |
| 13 | Log the token as `.public` | Keep logged values private by default | Phone | Simulator |
| 14 | Leave sensitive screens in the app switcher | Cover the screen when the app goes inactive | Phone | Simulator |
| 15 | Act on any incoming URL | Parse into an allow-listed route or reject | App or web | Simulator |
| 16 | Let any loaded page call native code | Verify the sender's origin before answering | App or web | Simulator |
| 17 | Ship an API key in the app | Keep the key on the server | Binary | Mac |
| 18 | Request full photo library access for one avatar | Use `PhotosPicker` with no permission prompt | Privacy | Simulator |

`starter/` is correct everywhere except for the one mistake the chapter is about, so the diff is the lesson:

```bash
diff -r starter final
```

Where a proof needs an **iPhone**, automated tests cover what the Simulator can show and the chapter gives the device steps for the rest. Where it needs a **Mac**, the proof inspects the built binary directly (`strings`, `otool`).

## Name the attacker first

You cannot defend against an attacker you haven't named. For most apps there are four:

- **Someone holding the phone:** a thief, or the next person to sign in on a shared device.
- **Someone on the network:** a hostile Wi-Fi network or a proxy with a trusted certificate.
- **Another app or web page:** anything that can open your URLs or load inside your web view.
- **Someone with your binary:** anyone who downloads the app and looks inside it.

The first three are after your user's data. The fourth is usually after your backend. Most chapters stop one of them; the rest prevent over-collection or damage no attacker caused, like a lost session or a mass logout.

Before you call any fix done, answer five questions:

1. Where is the trust boundary?
2. Who holds the secret, and where does it live?
3. What happens when the state changes: phone locked, phone rebooted, account switched, certificate rotated?
4. When it fails, does it fail closed or open?
5. What does this *not* protect against?

**Trust is not an assumption. It's something your system must earn.**

---

Part IV of [The iOS Engineering Playbook](../README.md).
