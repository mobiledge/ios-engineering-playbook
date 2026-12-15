# The iOS Engineering Playbook

A practical, step-by-step guide to iOS engineering, from a solo founder's weekend prototype to a
company that ships with confidence. Eight parts, eight disciplines, one app.

Every part follows **Medley**, a media-discovery startup, and its iOS app built on Apple's keyless
iTunes Search API. **Part I** builds the app into an accessible, tested MVVM-C monolith. Its end
state becomes the **shared baseline** that the other parts start from, so you learn each discipline
on code you already know instead of re-learning a domain.

```text
Part I · Application Engineering  [Shared Monolith Baseline: code/part-1-end]
├── Part II  · Software Architecture  [Modular Baseline: code/part-2-end]
│   └── Part VII · Developer Platform Engineering  (needs SwiftPM target graph)
├── Part III · Quality Engineering
├── Part IV  · Security Engineering                (+ local mock auth server)
├── Part V   · Performance Engineering
├── Part VI  · Reliability Engineering             (+ local fault-injection server)
└── Part VIII · Product Engineering
```

Read Part I first. After that, Parts III, IV, V, VI, and VIII can be read in any order. Part VII
follows Part II.

## The parts

| Part | Discipline | Starts from | Chapters | End state |
|---|---|---|---|---|
| **I** | [Application Engineering](part-1-application-engineering/README.md) | Scratch | 7 | Accessible, tested MVVM-C monolith |
| **II** | [Software Architecture](part-2-software-architecture/README.md) | `part-1-end` | 8 | Compiler-enforced SwiftPM modules |
| **III** | [Quality Engineering](part-3-quality-engineering/README.md) | `part-1-end` | 5 | Automated unit, contract, snapshot & UI gates |
| **IV** | [Security Engineering](part-4-security-engineering/README.md) | `part-1-end` | 5 | Hardened auth, Keychain, attestation & privacy |
| **V** | [Performance Engineering](part-5-performance-engineering/README.md) | `part-1-end` | 5 | Profiled launch, frame, memory & energy budgets |
| **VI** | [Reliability Engineering](part-6-reliability-engineering/README.md) | `part-1-end` | 5 | Offline-first, skew-safe, observable client |
| **VII** | [Developer Platform Engineering](part-7-developer-platform-engineering/README.md) | `part-2-end` | 5 | Fast, cached, automated build & release pipeline |
| **VIII** | [Product Engineering](part-8-product-engineering/README.md) | `part-1-end` | 4 | Typed analytics, flags, experiments & records |

Forty-four chapters in all. Every chapter title follows one house style, **[Technical Concept] —
[Engineering Law]**: the title says *what you learn*, and the italic law says *why it matters* and
reads as a standalone code-review guideline. The full chapter blueprint lives in
[`SERIES-ROADMAP.md`](SERIES-ROADMAP.md).

> **Status:** Part I is being written from scratch under this plan. Part II is written and will be
> rebased onto Part I's end state. The other parts have complete chapter plans and start as soon
> as `code/part-1-end` exists.

## How this repo is organized

Plain markdown and runnable code: no site, no build step. Read the chapters here on GitHub.

- `part-N-<discipline>/`: one markdown file per chapter, plus a `README.md` table of contents.
- `code/part-N-<discipline>/chNN-<slug>/`: the runnable end state of each chapter, picking up
  exactly where the previous one left off. `code/part-1-end/` and `code/part-2-end/` are the shared
  baselines. See [`code/README.md`](code/README.md).
- `plans/`: the execution plan for every chapter, starting with
  [`plans/00-series-conventions.md`](plans/00-series-conventions.md).
- [`BOOKBOT.md`](BOOKBOT.md) and `.bookbot/`: the protocol and state for the chapter agents that
  write the book in parallel, one part per agent.
- `scripts/`: `verify.sh` (per-chapter checks), `bookbot-status.sh`, `record-mac.sh`,
  `promote-baseline.sh`.
