# Part IV · Security & Privacy

*Deny by default; allow by proof.*

Your app runs on a device you don't control, over a network you don't own, in a binary anyone can inspect.

The sandbox won't save you from careless storage. HTTPS won't prove your client is trustworthy. Logout won't help if cached data survives. And one token refresh race can turn a busy morning into a mass logout.

Security isn't a feature you add. It's a boundary you defend.

Five chapters. Five trust boundaries. Runnable SwiftUI labs. Automated tests.

## Five chapters. Five ways trust breaks.

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part IV · Security &amp; Privacy</b>
├── 01 · Threat Modeling the Client          — <em>You cannot defend against an attacker you haven't named.</em> (planned)
├── 02 · <a href="02-keychain-and-secure-enclave/">Keychain &amp; Secure Enclave</a>           — <em>Secrets belong to hardware, not property lists.</em>
├── 03 · Authentication &amp; Token Lifecycles   — <em>A token refresh race is an outage in disguise.</em> (planned)
├── 04 · Network Trust &amp; App Attest          — <em>HTTPS proves transport, not client integrity.</em> (planned)
└── 05 · Privacy by Design                   — <em>The safest user data is the data you never collect.</em> (planned)
</pre>

Each chapter is a standalone lab. The `starter/` project reproduces a real engineering mistake. The `final/` project fixes it and proves the defense with automated tests.

```bash
diff -r starter final
```

**Trust is not an assumption. It's something your system must earn.**

---

Part IV of [The iOS Engineering Playbook](../README.md).
