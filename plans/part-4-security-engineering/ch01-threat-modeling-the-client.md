# Chapter 1 Plan — Threat Modeling the Client

*You cannot defend against an attacker you haven't named.*

Read the series and Part IV conventions first. Start state: `code/part-1-end`.

## Goal

Ship the naive accounts feature exactly as a hurried contractor would, plus the local mock auth
server, then **name** its attackers in a threat model before fixing anything. Every later chapter
closes rows of that model. Mint `threat-model-feature`.

## Prose tasks — `part-4-security-engineering/01-threat-modeling-the-client.md`

- **Where we are**: `part-1-end`; the Library is in memory and lost on relaunch.
- **The pain**: "sync my library" ships in a week. Walk through the contractor's code on camera:
  the refresh token in `UserDefaults`, the sign-in response `Logger.info`'d in full,
  `NSAllowsArbitraryLoads` left on from local testing, the email address sent as an analytics
  property. Nothing has been exploited *yet*, and that's the point.
- **The fix**: a lightweight client threat model: assets, entry points, trust boundaries, and
  attackers named concretely (lost device, rogue Wi-Fi, binary inspection, compromised SDK, a
  user scripting the API). Each threat gets an owner chapter and a mitigation. Rank them by
  likelihood × impact, and show the ranking.
- **Prove it**: a threat model isn't testable, and the chapter says so. The evidence is
  reproduction: dump `UserDefaults` from the simulator container and show the token; show the log
  line in Console; show the plaintext request in a proxy. Each reproduction becomes a check that
  later chapters turn green.
- **Codify it**: Law 11; `threat-model-feature` (run it on any feature that touches credentials,
  money, or personal data); `Security/THREAT-MODEL.md` as a living document.
- **The scoreboard**: the register, all open.
- **The trap**: T1 and the shared-iPad bug. The token sits in a plist that backs up to iCloud.

## Code tasks — `code/part-4-security-engineering/ch01-threat-modeling-the-client`

```manifest
+ Tools/MockAuthServer/server.py
+ Tools/MockAuthServer/README.md
+ Sources/Features/Account/SignInView.swift
+ Sources/Features/Account/AccountViewModel.swift
+ Sources/Services/AuthClient.swift
+ Sources/Services/TokenStore.swift
+ Sources/Services/UserDefaultsTokenStore.swift
+ Security/THREAT-MODEL.md
+ Tests/MedleyTests/AccountViewModelTests.swift
+ .claude/skills/threat-model-feature/SKILL.md
```

`RootView` (account entry in Settings), `MedleyApp`, `project.yml` (`AUTH_BASE_URL`, the naive ATS
setting), and `CLAUDE.md` are modified. The naive code is **deliberate**, and each weakness is
commented `// THREAT T<n>` so later chapters can find it.

```check
python3 -c "import ast,sys; ast.parse(open('Tools/MockAuthServer/server.py').read())"
! grep -nE "^(import|from) (requests|flask|fastapi|aiohttp)" Tools/MockAuthServer/server.py
test "$(grep -rho 'THREAT T[0-9]' Sources | wc -l)" -ge 4
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: the server runs; sign-in works
against it; the reproductions in the prose are real.

## Out of scope

Fixing anything (Ch 2–5).
