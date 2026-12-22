# Part IV · Security & Privacy

*Deny by default; allow by proof.*

Your app runs on a device you don't control, over a network you don't own, in a binary anyone can inspect.

The sandbox won't save you from careless storage. A Face ID prompt won't help if all it does is flip a boolean. And one token refresh race can turn a busy morning into a mass logout.

Security isn't a feature you add. It's a boundary you defend.

Eighteen chapters. One concept each. The naive way first, then the right way.

> **Not written yet.** Chapter titles link here as each chapter lands. An earlier lab,
> [Keychain & Secure Enclave](02-keychain-and-secure-enclave/), mixes five of these concepts. Its code
> will be split into chapters 01, 04, 05, 07 and 08.

## Eighteen chapters. Pick any one.

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security &amp; Privacy</b>
├── 01 · Keychain Storage         — <em>Secrets belong in the Keychain, never in a property list.</em> (planned)
├── 02 · Keychain Accessibility   — <em>Every secret declares when it can be read.</em> (planned)
├── 03 · File Protection          — <em>A locked phone should mean locked files.</em> (planned)
├── 04 · Account Isolation        — <em>Sign-out ends the data, not just the session.</em> (planned)
├── 05 · Secret Migration         — <em>Never delete the old copy until the new one reads back.</em> (planned)
├── 06 · Authenticated Encryption — <em>Encryption hides data; only authentication proves nobody changed it.</em> (planned)
├── 07 · Secure Enclave Keys      — <em>A key that can be copied will be.</em> (planned)
├── 08 · Biometric Binding        — <em>A boolean is not a lock.</em> (planned)
├── 09 · PKCE                     — <em>A stolen login code must be worthless.</em> (planned)
├── 10 · Token Refresh            — <em>A token refresh race is an outage in disguise.</em> (planned)
├── 11 · Response Caching         — <em>The cache is storage you forgot you had.</em> (planned)
├── 12 · Public-Key Pinning       — <em>Pin the key, and always pack a spare.</em> (planned)
├── 13 · Log Redaction            — <em>Log the event, never the secret.</em> (planned)
├── 14 · App Switcher Snapshots   — <em>Cover the screen before the system photographs it.</em> (planned)
├── 15 · Deep Link Validation     — <em>A URL is a request, not a command.</em> (planned)
├── 16 · JavaScript Bridges       — <em>Know which page is calling before native code answers.</em> (planned)
├── 17 · Embedded Secrets         — <em>If it ships in the app, it isn't a secret.</em> (planned)
└── 18 · Permission Minimization  — <em>Ask for the photo, not the library.</em> (planned)
</pre>

No chapter depends on another. The numbers are shelf order, not a reading order.

## What each lab breaks, then fixes

| # | Naive way (`starter/`) | Right way (`final/`) | Proof needs |
|---|---|---|---|
| 01 | Save the token in `UserDefaults` | Save it in the Keychain | Simulator |
| 02 | Keep the default class, so background reads fail while locked | Choose the class each item needs | iPhone |
| 03 | Keep the default class, so files stay readable while locked | Use `.complete` protection | iPhone |
| 04 | Share one cache between all users | Give each account its own cache and wipe it on sign-out | Simulator |
| 05 | Delete the old copy even if the save fails | Save, verify, then delete | Simulator |
| 06 | Encrypt without tamper detection | Use `AES.GCM` and reject altered bytes | Simulator |
| 07 | Create an exportable private key | Create a key that can't leave the hardware | iPhone |
| 08 | Let Face ID set `isUnlocked = true` | Make the Keychain item itself require Face ID | iPhone |
| 09 | Accept a login code from whoever holds it | Require the verifier only the real app has | Simulator |
| 10 | Let six 401s trigger six refreshes | Share one refresh between all callers | Simulator |
| 11 | Let private responses land on disk | Keep sensitive calls out of the disk cache | Simulator |
| 12 | Trust any CA the phone trusts | Pin the server's key plus a backup | Simulator |
| 13 | Log the token as `.public` | Keep values private by default | Simulator |
| 14 | Leave a sensitive screen visible in the app switcher | Cover it when the app goes inactive | Simulator |
| 15 | Act on any URL the app receives | Parse it into an allowed route or reject it | Simulator |
| 16 | Let any loaded page call native code | Check the sender's origin first | Simulator |
| 17 | Ship an API key in the app | Keep the key on the server | Mac |
| 18 | Request full photo access to pick one avatar | Use `PhotosPicker`, which needs no permission | Simulator |

`starter/` is correct everywhere except for the one mistake the chapter is about, so the diff is the lesson:

```bash
diff -r starter final
```

Where the proof needs an iPhone, automated tests cover what the Simulator can show and the chapter gives the device steps for the rest.

## Name the attacker first

You cannot defend against an attacker you haven't named. For most apps there are four:

- **Someone holding the phone:** a thief, or the next person to sign in on a shared device.
- **Someone on the network:** a hostile Wi-Fi network or a proxy with a trusted certificate.
- **Another app or web page:** anything that can open your URLs or load inside your web view.
- **Someone with your binary:** anyone who downloads the app and looks inside it.

The first three are after your user's data. The fourth is usually after your backend. Most chapters stop one of them. The rest fix damage no attacker caused, like a lost session or a mass logout.

Before you call any fix done, answer five questions:

1. Where is the trust boundary?
2. Who holds the secret, and where does it live?
3. What happens when the state changes: phone locked, phone rebooted, account switched, certificate rotated?
4. When it fails, does it fail closed or open?
5. What does this *not* protect against?

**Trust is not an assumption. It's something your system must earn.**

---

Part IV of [The iOS Engineering Playbook](../README.md).
