# Part IV · Security & Privacy

*Deny by default; allow by proof.*

iOS makes it easy to feel safe.

The sandbox is strict. TLS is on by default. App Review is at the gate.

And then the app meets the real world.

When a session token sits in `UserDefaults` and walks off the device in a backup. When a shared cache survives logout and shows the next user someone else's data. When six parallel requests hit a `401` and a token refresh race logs out half your customers at peak traffic. When a debug ATS exception quietly ships to production. When a certificate pin expires with no kill switch and bricks a live release. When a third-party SDK collects emails and queries nobody remembers approving.

Security failures rarely break a build. They wait for a hostile device, a rotated key, a rushed release, or an incident review.

Your code does not run in your data center. It runs on hardware you do not control, over networks you do not own, in a binary anyone can inspect.

Everything the client claims must be proved. Everything it stores must be bounded. Everything it collects must justify its existence.

**Five chapters. Standalone SwiftUI labs. Real reproductions. Automated tests.**

## Five chapters. Five trust boundaries.

Every chapter isolates one boundary where iOS apps quietly fail:

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security &amp; Privacy</b>
├── 01 · Threat Modeling the Client          — <em>You cannot defend against an attacker you haven't named.</em> (planned)
├── 02 · <a href="02-keychain-and-secure-enclave/">Keychain &amp; Secure Enclave</a>           — <em>Secrets belong to hardware, not property lists.</em>
├── 03 · Authentication &amp; Token Lifecycles   — <em>A token refresh race is an outage in disguise.</em> (planned)
├── 04 · Network Trust &amp; App Attest          — <em>HTTPS proves transport, not client integrity — and the client is never the authority.</em> (planned)
└── 05 · Privacy by Design                   — <em>The safest user data is the data you never collect.</em> (planned)
</pre>

## How these labs work

Each chapter is a self-contained lab with a `starter/` project and a `final/` project.

The `starter/` app makes the mistake teams actually ship. You reproduce the failure first, build the defense in `final/`, and prove it holds with automated tests.

Run `diff -r starter final` inside any chapter folder to see the exact fix without unrelated app boilerplate.

**Every security bug begins as a convenience nobody questioned.**

---

Part IV of [The iOS Engineering Playbook](../README.md).
