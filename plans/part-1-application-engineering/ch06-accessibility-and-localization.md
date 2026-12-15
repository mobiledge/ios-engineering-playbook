# Chapter 6 Plan — Accessibility & Localization

*Your UI isn't finished until it survives VoiceOver, AX5, and RTL.*

Read the series and Part I conventions first. Prerequisite: `ch05-design-tokens-and-intentional-reuse.md`.

## Goal

Retire ledger row 6 (speaking to only one kind of user). Give every screen a semantic VoiceOver
hierarchy, layouts that survive the largest accessibility text size (AX5) and Reduce Motion, copy
in a String Catalog (`en`, `es`, `ar`), locale-aware formatting, and verified right-to-left
mirroring. Mint `make-accessible` and `localize-copy`.

## Start state

`ch05` end state: three tabs, tokens, and catalog. Hard-coded English strings, rows that VoiceOver
reads as fragments, rows that truncate to "Let D…" at AX5, and formatters fixed to the device
locale.

## Prose tasks — `part-1-application-engineering/06-accessibility-and-localization.md`

- **The pain**: a blind beta tester's screen recording. VoiceOver reads each row as five separate
  stops ("Let Down", "Radiohead", "OK Computer", "1997", "4 colon 59"), the Save button is "button",
  and the artwork is "image". At AX5 every title truncates after two letters. Then the first reviews
  arrive in Spanish and Arabic. Every string is English, and in Arabic the layout mirrors except for
  a hand-placed chevron and the duration, which reads left to right. Quantify it: about one in four
  users runs a larger text size, and the two new storefronts are real revenue.
- **The extraction**: (1) VoiceOver: each row becomes one element with a composed, preformatted
  label from its row model (`accessibilityLabel` is a display value, so it lives in the row model
  and gets tested); buttons get labels and hints; decorative images are hidden; the headings have
  the header trait. (2) Dynamic Type: rows read `dynamicTypeSize.isAccessibilitySize` and stack
  vertically; nothing has a fixed height. (3) Reduce Motion: the one save animation honours it.
  (4) Localization: `Localizable.xcstrings` with `en`/`es`/`ar`; `String(localized:)` and
  `LocalizedStringResource` throughout; plurals ("1 episode" / "384 episodes") through the catalog's
  plural variations, not `if count == 1`; row-model formatters take a `Locale` through `init`. (5) RTL:
  leading/trailing everywhere; the one hand-flipped image removed; verified with a right-to-left
  pseudo-language and Arabic previews. The known regions are added to the project by a hand edit of
  `project.pbxproj`. Name it as the second hand edit (after Ch 4's) and the setup for Ch 7.
- **Prove it** honestly. Unit tests: row-model accessibility labels and locale-specific formatting
  (`es`, `ar`) as plain strings; a catalog test that every key has `es` and `ar` translations and
  no key is stale. Not unit-testable: what VoiceOver actually speaks and how a layout reflows. The
  feedback tools are previews at AX5 and in Arabic, and a recorded Accessibility Inspector pass.
  Automated accessibility audits belong to Part III; say so.
- **Codify it**: Law 9; `make-accessible` and `localize-copy`. The assistant adds a new Library
  empty-state string via `localize-copy` (catalog entry in three languages plus a test) without
  being reminded.
- **The ledger**: row 6 struck.
- **Is this worth it yet?** Yes, and say what it costs every future screen: three languages, an
  AX5 preview, and labels.
- **The trap**: a second developer, Priya, joins. Her first pull request conflicts with the
  founder's in `project.pbxproj`. Both added a setting by hand, and the merge silently drops the
  Arabic region.

## Code tasks — `code/part-1-application-engineering/ch06-accessibility-and-localization`

```manifest
+ Sources/Resources/Localizable.xcstrings
+ Tests/MedleyTests/LocalizationCatalogTests.swift
+ Tests/MedleyTests/AccessibilityLabelTests.swift
+ .claude/skills/make-accessible/SKILL.md
+ .claude/skills/localize-copy/SKILL.md
```

```check
python3 -c "import json,sys; d=json.load(open('Sources/Resources/Localizable.xcstrings')); bad=[k for k,v in d['strings'].items() if not {'es','ar'} <= set(v.get('localizations',{}))]; sys.exit(1 if bad else 0)"
grep -q '"Search for a Song"' Sources/Resources/Localizable.xcstrings
! grep -rn 'count == 1' Sources
grep -q '"ar"' Medley.xcodeproj/project.pbxproj
! grep -rnE '\.(left|right)\b' Sources/Features
```

Every view and row model is modified. Add `~` lines once the list is final.

## Acceptance criteria

**cloud**: headings and ledger (rows 1–6 struck); manifest and checks; both skills listed.
**mac**: builds; tests pass; every screen's AX5 and Arabic previews render; a VoiceOver pass on a
row reads one sentence.

## Out of scope

Snapshot tests and automated accessibility audits (Part III). No new features.
