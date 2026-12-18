# The iOS Engineering Playbook

A practical, step-by-step guide to iOS engineering across **eight independent disciplines** — from
building a clean SwiftUI app from scratch to architecture, quality, security, performance,
reliability, developer platform, and product engineering.

All eight parts sit on one flat level with **no cross-part code dependencies**. Jump straight into
the discipline you need today:

- **Parts I & II** are progressive tracks (`ch01` → `ch02` → …) because building an app from
  scratch and modularizing a monolith are cumulative stories.
- **Parts III–VIII** are **standalone lab chapters** (`starter/` → `final/`): each chapter is a
  focused mini-app that starts with a quick-and-dirty problem, reproduces it, builds the fix, and
  proves it with automated tests — zero unrelated boilerplate.

## The parts

| Part | Discipline | Format | Chapters | Outcome |
|---|---|---|---|---|
| **I** | [Application Engineering](part-1-application-engineering/README.md) | Progressive (`ch01` → `ch07`) | 7 | Accessible, tested MVVM-C SwiftUI app |
| **II** | [Software Architecture](part-2-software-architecture/README.md) | Progressive (`ch01` → `ch08`) | 8 | Compiler-enforced SwiftPM modules |
| **III** | [Quality Engineering](part-3-quality-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 5 | Automated unit, contract, snapshot & UI gates |
| **IV** | [Security Engineering](part-4-security-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 5 | Hardened auth, Keychain, attestation & privacy |
| **V** | [Performance Engineering](part-5-performance-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 5 | Profiled launch, frame, memory & energy budgets |
| **VI** | [Reliability Engineering](part-6-reliability-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 5 | Offline-first, skew-safe, observable client |
| **VII** | [Developer Platform Engineering](part-7-developer-platform-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 5 | Fast, cached, automated build & release pipeline |
| **VIII** | [Product Engineering](part-8-product-engineering/README.md) | Standalone labs (`starter/` → `final/`) | 4 | Typed analytics, flags, experiments & records |

Forty-four chapters in all. Every chapter title follows one house style, **[Technical Concept] —
[Engineering Law]**: the title says *what you learn*, and the italic law says *why it matters* and
reads as a standalone code-review guideline.

## How this repo is organized

Plain markdown and runnable code, co-located in one folder per chapter — no site, no mirrored
`code/` tree. Click any chapter folder on GitHub to read the prose (`README.md`) right below its
runnable code:

- `part-N-<discipline>/NN-<slug>/README.md`: the chapter prose.
- `part-N-<discipline>/NN-<slug>/app/`: runnable Xcode/XcodeGen project (Parts I & II).
- `part-N-<discipline>/NN-<slug>/{starter,final}/`: vulnerable starter and hardened final projects
  (Parts III–VIII). Run `diff -r starter final` inside any chapter folder to see its exact fix.
- [`CLAUDE.md`](CLAUDE.md): concise house style and authoring conventions for all eight parts.

### Building a chapter

Projects use [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`), and generated
`*.xcodeproj` bundles are gitignored:

```bash
brew install xcodegen   # one time
make bootstrap          # xcodegen generate
make test               # build and run the test suite on an iOS Simulator
```
