# Chapter 5 Plan — Design Tokens & Intentional Reuse

*A value used twice is a token; duplication is cheaper than the wrong abstraction.*

Read the series and Part I conventions first. Prerequisite: `ch04-coordinators-and-services.md`.

## Goal

Retire ledger row 5 (defining the app's look). Add Podcasts as a second search feature, and make
the chapter about **judgment** twice over: what to share and what to duplicate in code, and which
values become tokens. Mint `add-feature` (the first composite skill) and `add-design-token`.

## Start state

`ch04` end state: Music and Library tabs, detail, settings, coordinator, four service seams, and no
brand color. Bare numbers in `TrackRow` and `ArtworkView`.

## Prose tasks — `part-1-application-engineering/05-design-tokens-and-intentional-reuse.md`

- **The pain**, in two acts. (1) *Could it do podcasts too?* The founder asks the assistant to add
  podcasts "without duplicating anything". It produces a `SearchViewModel<Item>` and a `MediaRow`
  with six configuration parameters, and decodes podcasts *as tracks* because the keys match. Every
  podcast shows "0:01": the API's `trackTimeMillis` on a podcast is noise. The spike is thrown away.
  (2) Podcasts ships with duplicated rows, and a designer friend's first brand pass finds them
  disagreeing: Music's thumbnail is 56 points with 12 of spacing, Podcasts' is 64 with 16. Nobody
  decided that. Then the assistant, asked for a "Recently Saved" row, invents a *third* size (60),
  because bare numbers are all it has ever seen here.
- **The extraction**, in two halves. *Reuse:* a feature is a folder (`Sources/Features/Podcasts/`
  in Music's shape); `Podcast` is its own model; **share** the `SearchClient` (new
  `searchPodcasts`), the generic `SearchResponse<Item>` envelope, `SearchError`, and `ArtworkView`
  (now `ArtworkView(url:size:)`); **duplicate** the view model, `ViewState`, row, and row model.
  State what would have to be true before merging them (rule of three, differences as data rather
  than flags, a reason to change together). *Tokens:* `AppColors` (`accent` from the asset catalog,
  `artworkPlaceholder`), `AppSpacing`, `AppRadius`, and `AppTypography` (semantic roles such as
  `rowTitle`/`rowSubtitle`, mapped onto system text styles so Dynamic Type is preserved). Settle
  the drift with the designer (one thumbnail size, one row spacing), route both rows through the
  tokens, and keep them separate views: **share values, not views**. The restraint: a value used
  once stays put, and system semantic colors are already tokens.
- **Prove it**: the Podcasts suites (decoding with the noisy-key fixture, client, every view-model
  state, every formatted value); Music's tests run unchanged. Tokens are looked at, not asserted:
  `Catalog.swift` previews every token and component. Do **not** write assertions about color or
  size values.
- **Codify it**: Laws 7 and 8; `add-feature` delegates by name to `add-model`, `add-endpoint`,
  `add-view-model`, and `extract-subview` and owns the share-or-duplicate calls; `add-design-token`
  (role names, used twice or carries a brand decision, catalog entry). The assistant asked for the
  "Recently Saved" row again now uses the tokens, and asks before minting a new size.
- **The ledger**: row 5 struck.
- **Is this worth it yet?** Be honest that about two-thirds of Podcasts mirrors Music, and that a
  behaviour fix now lands twice.
- **The trap**: a blind beta tester's screen recording. VoiceOver reads "button, button, image,
  4 colon 59" for every row; and the first App Store reviews arrive in Spanish and Arabic.

## Code tasks — `code/part-1-application-engineering/ch05-design-tokens-and-intentional-reuse`

```manifest
+ Sources/Models/Podcast.swift
+ Sources/Features/Podcasts/PodcastsView.swift
+ Sources/Features/Podcasts/PodcastsViewModel.swift
+ Sources/Features/Podcasts/PodcastRow.swift
+ Sources/Features/Podcasts/PodcastRowModel.swift
+ Sources/DesignSystem/AppColors.swift
+ Sources/DesignSystem/AppSpacing.swift
+ Sources/DesignSystem/AppRadius.swift
+ Sources/DesignSystem/AppTypography.swift
+ Sources/DesignSystem/Catalog.swift
+ Sources/Resources/Assets.xcassets/Contents.json
+ Sources/Resources/Assets.xcassets/BrandAccent.colorset/Contents.json
+ Tests/MedleyTests/PodcastDecodingTests.swift
+ Tests/MedleyTests/PodcastsViewModelTests.swift
+ Tests/MedleyTests/PodcastRowModelTests.swift
+ Tests/MedleyTests/Fixtures/podcast_search_response.json
+ .claude/skills/add-feature/SKILL.md
+ .claude/skills/add-design-token/SKILL.md
```

```check
! grep -rnE 'Color\(red:|\.frame\((width|height): [0-9]|(size|spacing|cornerRadius): [0-9]|\.padding\([^)]*[0-9]' Sources/Features
! grep -rn "MediaRow\|GenericRow\|SearchViewModel<" Sources
test "$(ls Sources/Features/Music | grep -c 'Row')" -ge 2 && test "$(ls Sources/Features/Podcasts | grep -c 'Row')" -ge 2
grep -q "add-model" .claude/skills/add-feature/SKILL.md && grep -q "add-endpoint" .claude/skills/add-feature/SKILL.md && grep -q "add-view-model" .claude/skills/add-feature/SKILL.md && grep -q "extract-subview" .claude/skills/add-feature/SKILL.md
```

Modifications (`RootView` gains the Podcasts tab and the accent tint, `MedleyApp`, `TrackRow`,
`ArtworkView`, `SearchClient`, `ITunesAPIClient`, `SearchResponse`, `FakeSearchClient`, the
decoding helper, `CLAUDE.md`, `README.md`) are expected. Add `~` lines once the list is final. Use
a real podcast search response for the fixture.

## Acceptance criteria

**cloud**: headings and ledger (rows 1–5 struck); manifest and checks; both skills listed.
**mac**: builds; three tabs; tests ≥ Ch 4's count + the Podcasts suites; `Catalog` preview renders.

## Out of scope

VoiceOver, Dynamic Type layout, and localization (Ch 6). No shared row or generic view model, ever,
in Part I.
