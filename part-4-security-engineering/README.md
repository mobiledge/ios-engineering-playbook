# Part IV · Security Engineering

**Format:** Five standalone, self-contained iOS security labs (`starter/` → `final/` per chapter) · **End state:** Hardened auth, Keychain, attestation & privacy

Shifts iOS engineering from happy-path code to adversarial defense. Each chapter is an independent mini-app that starts with a quick-and-dirty vulnerable implementation (`starter/`), reproduces the flaw, builds the defense (`final/`), and proves it with automated tests.

This is **Part IV** of an eight-part book. For all eight disciplines, see the [series overview](../README.md).

## Chapters in this part

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security Engineering</b>
├── 01 · Threat Modeling the Client          — <em>You cannot defend against an attacker you haven't named.</em> (planned)
├── 02 · <a href="02-keychain-and-secure-enclave/">Keychain &amp; Secure Enclave</a>           — <em>Secrets belong to hardware, not property lists.</em>
├── 03 · Authentication &amp; Token Lifecycles   — <em>A token refresh race is an outage in disguise.</em> (planned)
├── 04 · Network Trust &amp; App Attest          — <em>HTTPS proves transport, not client integrity — and the client is never the authority.</em> (planned)
└── 05 · Privacy by Design                   — <em>The safest user data is the data you never collect.</em> (planned)
</pre>
