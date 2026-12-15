# Medley — Part I, Chapter 1: The Prototype & Domain Models

*Structure must earn its place; data becomes a type the moment it enters the app.*

The weekend prototype after its first crash. One view still does nearly everything: it builds the
request, calls the network, holds the screen's state, formats every value, and draws every
pixel. The one job it has given up is parsing. Search results now decode into a strict `Track`
model at the moment they arrive, and the book's first tests check that decoding against fixtures
saved from Apple's live API. Read the chapter:
[The Prototype & Domain Models](../../../part-1-application-engineering/01-the-prototype-and-domain-models.md).

## What's here

```text
ch01-the-prototype-and-domain-models/
├── CLAUDE.md                       # two laws; lists the first skill
├── .claude/skills/
│   └── add-model/SKILL.md          # model + fixtures + decoding tests, shipped together
├── Medley.xcodeproj                # committed; folder-synchronized groups (Chapter 7 replaces it)
├── Sources/
│   ├── App/MedleyApp.swift         # @main: shows ContentView and nothing else
│   ├── Models/
│   │   ├── Track.swift             # a song, with honest optionality
│   │   └── SearchResponse.swift    # the { results: [...] } envelope + the one shared decoder
│   └── ContentView.swift           # every other job: six of the seven ledger rows
└── Tests/MedleyTests/
    ├── TrackDecodingTests.swift    # happy path, minimal, missing artwork, malformed date
    └── Fixtures/                   # real iTunes responses, one edited copy per bad case
```

## Run it

You need a Mac with Xcode 16.3 or later (for Swift Testing and synchronized folders).

```bash
open code/part-1-application-engineering/ch01-the-prototype-and-domain-models/Medley.xcodeproj
```

Pick an iOS Simulator and press **Run** (⌘R), then search for an artist. Each row shows artwork,
title, artist, album, year, and duration; tapping one opens it in Apple Music.

## Test it

```bash
cd code/part-1-application-engineering/ch01-the-prototype-and-domain-models
xcodebuild test -project Medley.xcodeproj -scheme Medley \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

Four decoding tests in a few milliseconds, with no network: the happy path, a minimal result that
proves every optional field really is optional, the missing-artwork crash as a regression test,
and a malformed date that must fail loudly.
