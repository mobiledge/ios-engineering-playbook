# Chapter 5 Plan — Privacy by Design

*The safest user data is the data you never collect.*

Read the series and Part IV conventions first. Prerequisite: `ch04-network-trust-and-app-attest.md`.

## Goal

Close T4 and T6, and Part IV. Scrub personal data from logs and analytics at the seam, mask
sensitive screens in the app-switcher snapshot, audit what dependencies and the app collect, and
ship a verified Privacy Manifest. Mint `handle-personal-data`.

## Prose tasks — `part-4-security-engineering/05-privacy-by-design.md`

- **The pain**: a log export attached to a support ticket contains raw search terms (Part I logs
  them verbatim, by design), an email address, and a user ID linked to a library. The same week,
  App Store review rejects a build for a missing privacy manifest entry for `UserDefaults`.
- **The fix**: an inventory of every datum the app touches, with purpose and retention. Delete what
  has no purpose (the email analytics property). `Logger` takes redaction at the seam:
  `os.Logger` privacy (`.private`, `.private(mask: .hash)`), and search terms are logged hashed or
  not at all. Analytics properties pass through an allow-list. The account screen is masked when
  `scenePhase` becomes inactive. A dependency audit script lists every third-party binary and its
  manifest. `PrivacyInfo.xcprivacy` declares the required-reason APIs and collected data.
- **Prove it**: tests that log and analytics output contain no raw search term or email (spies at
  the seam); a test that the manifest declares each required-reason API the code uses
  (grep-backed); a screenshot of the app switcher before and after.
- **Codify it**: Law 15; `handle-personal-data`.
- **The scoreboard**: the full register, mitigated or accepted, each row with proof. This is the Part
  IV closer.
- **The trap** (Part IV's limits): security is a process, not a state. Point to Part VI
  (observability that stays privacy-safe) and Part VIII (consent for analytics).

## Code tasks — `code/part-4-security-engineering/ch05-privacy-by-design`

```manifest
+ Sources/Resources/PrivacyInfo.xcprivacy
+ Sources/Services/LogRedaction.swift
+ Security/DATA-INVENTORY.md
+ scripts/audit-dependencies.sh
+ Tests/MedleyTests/PrivacyRedactionTests.swift
+ Tests/MedleyTests/PrivacyManifestTests.swift
+ .claude/skills/handle-personal-data/SKILL.md
```

```check
plutil -lint Sources/Resources/PrivacyInfo.xcprivacy >/dev/null 2>&1 || python3 -c "import plistlib; plistlib.load(open('Sources/Resources/PrivacyInfo.xcprivacy','rb'))"
grep -q "NSPrivacyAccessedAPICategoryUserDefaults" Sources/Resources/PrivacyInfo.xcprivacy
! grep -rn "email" Sources/Services/AnalyticsTracker.swift
```

## Acceptance criteria

**cloud**: headings; manifest and checks; skill listed. **mac**: tests pass; an archive build
passes `xcrun` privacy report generation without missing-reason warnings.

## Out of scope

MetricKit and crash reporting (Part VI).
