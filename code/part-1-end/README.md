# Medley — Part I, Chapter 7: Project Generation

*If it isn't in a text file, it isn't under control.*

The end of Part I: an accessible, tested MVVM-C monolith. This folder is promoted verbatim to
[`code/part-1-end`](../../part-1-end/), the shared baseline that Parts II, III, IV, V, VI, and VIII
start from.

> **Provisional.** This end state was built ahead of Chapters 2–6 so that the other parts can
> start. The code meets the part-1-end contract in
> [`plans/part-1-application-engineering/00-conventions.md`](../../../plans/part-1-application-engineering/00-conventions.md),
> and its build and tests are green. Still to come: the chapter prose, and the skills `add-route`,
> `add-service`, `add-design-token`, `make-accessible`, `localize-copy`, and `update-project`.

## What's here

```text
ch07-project-generation/
├── project.yml  Config/{Base,Debug,Release}.xcconfig  Supporting/Info.plist  Makefile  .xcode-version
├── CLAUDE.md                     # ten laws
├── Sources/
│   ├── App/                      # MedleyApp (composition), RootView (tabs), AppCoordinator, Destination, DeepLink
│   ├── Features/
│   │   ├── Music/                # search, row, row model, track detail
│   │   ├── Podcasts/             # same shape as Music, duplicated on purpose
│   │   ├── Library/              # saved songs
│   │   └── Settings/             # version, Clear Library
│   ├── Services/                 # Logger, AnalyticsTracker, FeatureFlagProvider, LibraryStore
│   ├── DesignSystem/             # AppColors, AppSpacing, AppRadius, AppTypography, ArtworkView, Catalog
│   ├── Models/                   # Track, Podcast
│   ├── Networking/               # SearchClient, ITunesAPIClient, SearchError, SearchResponse<Item>
│   └── Resources/                # Localizable.xcstrings (en, es, ar), Assets.xcassets (BrandAccent)
└── Tests/MedleyTests/            # 64 Swift Testing tests, no network
```

## Run it

```bash
brew install xcodegen                       # one time
cd code/part-1-application-engineering/ch07-project-generation
make bootstrap && open Medley.xcodeproj     # ⌘R
make test                                   # 64 tests in 12 suites
xcrun simctl openurl booted medley://track/1097861834   # deep link → "Let Down"
```
