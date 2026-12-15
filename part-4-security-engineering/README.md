# Part IV · Security Engineering

**Format:** Five standalone, self-contained iOS security labs (`starter/` → `final/` per chapter) · **End state:** Hardened auth, Keychain, attestation & privacy

Shifts iOS engineering from happy-path code to adversarial defense. Each chapter is an independent mini-app that starts with a quick-and-dirty vulnerable implementation (`starter/`), reproduces the flaw, builds the defense (`final/`), and proves it with automated tests. Every reusable service seam is shaped to integrate cleanly into Medley (`code/part-1-end`) later.

This is **Part IV** of an eight-part book. For the whole arc, see the [Series Roadmap](../SERIES-ROADMAP.md).

## Chapters in this part

1. **Threat Modeling the Client** — *You cannot defend against an attacker you haven't named.* *(planned)*
2. **[Keychain & Secure Enclave](02-keychain-and-secure-enclave.md)** — *Secrets belong to hardware, not property lists.* ([code](../code/part-4-security-engineering/ch02-keychain-and-secure-enclave/))
3. **Authentication & Token Lifecycles** — *A token refresh race is an outage in disguise.* *(planned)*
4. **Network Trust & App Attest** — *HTTPS proves transport, not client integrity — and the client is never the authority.* *(planned)*
5. **Privacy by Design** — *The safest user data is the data you never collect.* *(planned)*
