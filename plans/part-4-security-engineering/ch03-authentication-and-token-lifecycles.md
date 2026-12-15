# Chapter 3 Plan — Authentication & Token Lifecycles

*A token refresh race is an outage in disguise.*

Read the series and Part IV conventions first. Prerequisite: `ch02-keychain-and-secure-enclave.md`.

## Goal

Close T5. A single-flight refresh: concurrent 401s wait on **one** refresh, then retry once. A
failed refresh is the only path to sign-out. Sign-out tears down every piece of session state in
one place. Mint `add-authenticated-endpoint`.

## Prose tasks — `part-4-security-engineering/03-authentication-and-token-lifecycles.md`

- **The pain**: after a night offline, Library, sync, and the account screen fire six requests;
  all get 401; each refreshes; the server rotates refresh tokens, so five of the six refreshes
  fail, and the app signs the user out. Support calls it "random logouts". Reproduce it with
  `POST /debug/expire`.
- **The fix**: `AuthenticatedHTTPClient` as an `actor` holding at most one in-flight refresh
  `Task`. A request that gets 401 awaits that task (or starts it), then retries once with the new
  token. Refresh failure (invalid_grant) leads to `SessionTeardown`. The teardown clears the
  Keychain account, the in-memory library, URL caches and cookies, the analytics identity, and the
  view models, verified as one list. The server gains refresh-token rotation and reuse detection.
- **Prove it**: a test fires 20 concurrent requests at a stubbed 401 and asserts exactly one
  refresh and 20 successes; one where refresh fails asserts a single teardown and no retry loop. A
  Mac-tier integration test runs against the real server.
- **Codify it**: Law 13; `add-authenticated-endpoint`.
- **The scoreboard**: T5 mitigated.
- **The trap**: T2/T3. A user scripts the `/library` API to bypass the free-tier limit, and the
  app was the only thing enforcing it.

## Code tasks — `code/part-4-security-engineering/ch03-authentication-and-token-lifecycles`

```manifest
+ Sources/Services/AuthenticatedHTTPClient.swift
+ Sources/Services/SessionTeardown.swift
+ Tests/MedleyTests/SingleFlightRefreshTests.swift
+ Tests/MedleyTests/SessionTeardownTests.swift
+ .claude/skills/add-authenticated-endpoint/SKILL.md
```

```check
grep -q "^actor AuthenticatedHTTPClient\|actor AuthenticatedHTTPClient" Sources/Services/AuthenticatedHTTPClient.swift
grep -q "rotate\|reuse" Tools/MockAuthServer/server.py
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: concurrency tests pass 50
iterations; the `/debug/expire` reproduction no longer logs the user out.

## Out of scope

ATS, pinning, attestation (Ch 4).
