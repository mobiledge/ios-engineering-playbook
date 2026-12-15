# Chapter 7 Plan — Project Generation

*If it isn't in a text file, it isn't under control.*

Read the series and Part I conventions first. Prerequisite: `ch06-accessibility-and-localization.md`.

## Goal

Retire ledger row 7, the last (describing the project itself). Replace the committed
`Medley.xcodeproj` with `project.yml` (XcodeGen) plus `.xcconfig` files, so the baseline builds
identically on every machine and CI runner from one command. Mint `update-project`. Close Part I
and hand off `part-1-end`.

## Start state

`ch06` end state: the full part-1-end feature set, with the project settings living inside a
committed `project.pbxproj` that has been hand-edited twice.

## Prose tasks — `part-1-application-engineering/07-project-generation.md`

- **The pain**: Priya's first week. Her pull request and the founder's both touched `project.pbxproj`
  (a new setting each). The merge "succeeds", and Arabic vanishes from the build, because a
  `knownRegions` line lost the conflict. It takes an afternoon to find, because the diff is 400
  lines of UUIDs. Then CI (a teammate's spare Mac) builds with a different Xcode and signing setup
  and fails.
- **The extraction**: `project.yml` describes both targets, the scheme, the URL-scheme Info.plist,
  the known regions, and the resources. `Config/Base.xcconfig`, `Debug.xcconfig`, and
  `Release.xcconfig` hold build settings as reviewable text. The generated project is gitignored.
  A `Makefile` gives the single entry point (`make bootstrap`, `make test`) that a laptop and a CI
  runner both run, and `.xcode-version` pins the toolchain. Show the same two changes from the pain
  as one-line diffs in text files.
- **Prove it**: regenerate from scratch twice and diff the build settings
  (`xcodebuild -showBuildSettings`): identical. `make test` passes from a fresh clone. There is no
  unit test of project generation. Say so: the proof is reproducibility.
- **Codify it**: Law 10; `update-project` (edit the spec, never the generated project; settings
  in xcconfig; regenerate; review the text diff). The assistant adds the `es` region the right way
  and refuses to edit `project.pbxproj`.
- **The ledger**: row 7 struck, and the ledger is empty. Show it.
- **Is this worth it yet?** With two people, yes. Name the costs: one tool to install, and
  regenerating after pulls.
- **The trap this leaves open** (the Part I closer): **the limits of convention**. Every law in
  `CLAUDE.md` is enforced by review and by skills, not by the compiler. Nothing stops a view from
  importing `ITunesAPIClient`. Point forward without spoilers: Part II makes boundaries
  compiler-enforced; the other parts each pick up one discipline from this exact baseline.
- **Hands-on**: `make bootstrap && make test`; the exercises include a deliberate `pbxproj`-style
  conflict resolved in `project.yml`.

## Code tasks — `code/part-1-application-engineering/ch07-project-generation`

```manifest
+ project.yml
+ Config/Base.xcconfig
+ Config/Debug.xcconfig
+ Config/Release.xcconfig
+ Makefile
+ .xcode-version
~ .gitignore
~ CLAUDE.md
~ README.md
+ .claude/skills/update-project/SKILL.md
```

```check
! git ls-files --error-unmatch Medley.xcodeproj/project.pbxproj
grep -q "xcodeproj" .gitignore
grep -q "^test:" Makefile
grep -q "knownRegions\|- ar" project.yml
```

Delete the committed `Medley.xcodeproj` (`git rm -r`). After promotion, this folder becomes
`code/part-1-end`, so double-check every item of the part-1-end contract before declaring green.

## Acceptance criteria

**cloud**: headings and ledger (all seven rows struck); manifest and checks; skill listed.
**mac**: `make bootstrap && make test` passes from a clean checkout; the app behaves exactly as in
Ch 6, in all three languages.

**Then**: run `./scripts/promote-baseline.sh part-1-application-engineering` and commit
`code/part-1-end` in the same commit as the state update.

## Out of scope

CI services, signing automation, and build caching (Part VII). SwiftPM modules (Part II).
