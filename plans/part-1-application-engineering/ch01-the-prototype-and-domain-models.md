# Chapter 1 Plan — The Prototype & Domain Models

*Structure must earn its place; data becomes a type the moment it enters the app.*

Read `plans/00-series-conventions.md` and `plans/part-1-application-engineering/00-conventions.md` first.

## Goal

Open the book and the ledger. Build the one-file Medley prototype that really shipped, let it
crash, and retire ledger row 1 (parsing API responses) by decoding into a strict `Track` model at
the boundary. Seed `CLAUDE.md` with Laws 1 and 2, and mint `add-model`.

## Start state

Nothing. This chapter creates the project.

## Prose tasks — `part-1-application-engineering/01-the-prototype-and-domain-models.md`

Template headings as in the series conventions, **without** `## Where we are`.

- **Cold open**: Friday-evening idea, Sunday TestFlight. Show the prototype as it shipped: one
  `ContentView` that builds a URL by string interpolation, calls `URLSession`, parses with
  `JSONSerialization` into `[[String: Any]]`, force-casts six keys (`item["artworkUrl100"] as! String`
  among them), holds `@State` for results, loading, and errors, and formats `trackTimeMillis` inline.
  It works. Law 1, **structure must earn its place**, is the founder's deliberate choice to ship
  this, and the prose defends it.
- **The pain**: Tuesday, a crash report from a friend searching an obscure artist. A result without
  `artworkUrl100` takes down the app at the `as!`. Quantify the cost: every user, every search that
  hits such a result, and no way to reproduce it without the network.
- **The extraction**: open the ledger here (all seven rows, as in the conventions) and explain
  that each chapter retires one. Then: `Track: Decodable` with optionality matching what the API
  really promises (ID, title, artist required; everything else optional), the `SearchResponse`
  envelope, and one shared decoder with `.iso8601` dates. The view stops touching dictionaries. Be
  explicit about the boundary: raw wire JSON is decoded **once**, where it enters, into a strict
  domain model; nothing past that line sees JSON.
- **Prove it**: decoding tests over fixtures saved from real responses: a real two-result
  response, a minimal result with every optional missing, the crash fixture (missing artwork) as a
  named regression test, and a malformed date that must fail with an error naming the result. Then
  the test the founder **can't** write yet, "a 247-second song shows as 4:07", because the
  formatting lives inside a view's `body`. Show the attempt and where it stops. That's Chapter 3's
  promise.
- **Codify it**: seed `CLAUDE.md` (Law 1, Law 2), introduce skills as portable best practice,
  show `add-model`, and show the assistant applying it to add the album name (`collectionName`)
  under the artist: property, happy-path and minimal assertions, then the view.
- **The ledger**: row 1 struck through and marked retired in this chapter.
- **Is this worth it yet?** One model file, one envelope, and four fixtures against a crash that
  hit real users. Yes, and say plainly what is *still* not worth extracting (everything else).
- **The trap**: the storefront. A friend in London sees US prices and US-only results; the fix is a
  query parameter, and the only place to put it is inside the view.
- **Hands-on**: open the committed project, run, test, and the exercises.

## Code tasks — `code/part-1-application-engineering/ch01-the-prototype-and-domain-models`

```manifest
+ .gitignore
+ CLAUDE.md
+ README.md
+ Sources/App/MedleyApp.swift
+ Sources/ContentView.swift
+ Sources/Models/Track.swift
+ Sources/Models/SearchResponse.swift
+ Tests/MedleyTests/TrackDecodingTests.swift
+ Tests/MedleyTests/Fixtures/track_search_response.json
+ Tests/MedleyTests/Fixtures/track_minimal.json
+ Tests/MedleyTests/Fixtures/track_missing_artwork.json
+ Tests/MedleyTests/Fixtures/track_malformed_date.json
+ .claude/skills/add-model/SKILL.md
```

```check
test -f Medley.xcodeproj/project.pbxproj
grep -q PBXFileSystemSynchronizedRootGroup Medley.xcodeproj/project.pbxproj
! grep -rn "JSONSerialization\|as! String" Sources
grep -q "struct Track: Decodable" Sources/Models/Track.swift
grep -rq "import Testing" Tests/MedleyTests
```

- `Medley.xcodeproj` is **committed** (see the conventions): app target `Medley` (iOS 17, bundle
  ID `com.medley.app`, generated Info.plist), unit-test target `MedleyTests`, and both source
  folders as synchronized groups, so fixtures under `Tests/MedleyTests/Fixtures/` are bundle
  resources automatically. One shared scheme `Medley` that runs the tests.
- `ContentView` is still the whole app apart from parsing: it builds the URL (`media=music`,
  `entity=song`, `limit=50`; no `country` and no `explicit`, both of which arrive in Ch 2), calls `URLSession.shared`, decodes through
  `SearchResponse.decoder`, holds its `@State`s, and formats the duration and year inline. Tapping a
  row opens `trackViewUrl`. A few `print`s stand in for logging. All of that is deliberately left
  for later chapters.
- `Track` has `trackId`, `trackName`, `artistName` (required) and `collectionName`,
  `artworkUrl100`, `releaseDate`, `trackTimeMillis`, `trackViewUrl` (optional). Property names match
  the JSON keys; there are no `CodingKeys`.
- Fixtures are saved from real iTunes Search API responses, trimmed only by dropping results.

## Skill — `add-model`

Portable: decoding at the boundary, optionality matching the source's real promises, one shared
decoder, fixture-based tests (real, minimal, regression, malformed), no `CodingKeys` unless names
genuinely differ.

## Acceptance criteria

**cloud**
- [ ] Template headings in order (no "Where we are"); ledger present with row 1 struck through.
- [ ] Manifest and `check` block pass; banned-names grep is clean.
- [ ] `add-model` is in the skill format and listed in `CLAUDE.md` with `Track.swift` as its example.

**mac**
- [ ] Builds; at least 4 decoding tests pass; the app searches live and opens a tapped song.

## Out of scope

No `SearchClient` (Ch 2), no view models or extracted views (Ch 3), no navigation or services
(Ch 4), no tokens (Ch 5), no localization (Ch 6), no `project.yml` (Ch 7).
