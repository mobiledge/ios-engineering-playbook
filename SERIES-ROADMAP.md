# Series Roadmap

One company, **Medley**, a media-discovery startup, and one iOS app built on Apple's keyless iTunes
Search API. **Part I** builds the app from a one-file prototype into an accessible, tested MVVM-C
monolith. That end state is frozen as a **shared baseline**, and each of the other parts starts from
it to teach one engineering discipline. Part VII instead builds on Part II's modular end state.

> **The product vs. the plumbing:** Medley is the product and the company. Apple's free, keyless
> iTunes Search API is just the data source: readers can build and run every chapter with no
> signup. Where a part needs a backend (auth in IV, fault injection in VI), it ships a tiny local
> server written in Python's standard library.

## Dependency tree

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

Parts III, IV, V, VI, and VIII are **parallel timelines**: each opens the morning after Part I
ends, and none depends on another's code. Read Part I, then any of them in any order. Part VII
comes after Part II.

## The roadmap (44 chapters)

| Part | Discipline | Starts from | Chapters | End state |
|---|---|---|---|---|
| I | Application Engineering | Scratch | 7 | Accessible, tested MVVM-C monolith |
| II | Software Architecture | `part-1-end` | 8 | Compiler-enforced SwiftPM modules (written; being rebased) |
| III | Quality Engineering | `part-1-end` | 5 | Automated unit, contract, snapshot & UI gates |
| IV | Security Engineering | `part-1-end` | 5 | Hardened auth, Keychain, attestation & privacy |
| V | Performance Engineering | `part-1-end` | 5 | Profiled launch, frame, memory & energy budgets |
| VI | Reliability Engineering | `part-1-end` | 5 | Offline-first, skew-safe, observable client |
| VII | Developer Platform Engineering | `part-2-end` | 5 | Fast, cached, automated build & release pipeline |
| VIII | Product Engineering | `part-1-end` | 4 | Typed analytics, flags, experiments & records |
| | **Total** | | **44** | 24 chapters cut; 0 padding |

## House style (all parts)

- **Chapter naming:** `[Technical Concept] — [Engineering Law]`. The title is searchable,
  industry-standard terminology and says *what you're learning*. The law is durable and
  story-independent, usable as a code-review guideline, and says *why it matters*.
- **Pain first.** Every chapter opens with a concrete, quantified incident from Medley's story,
  never with a tool. Tools appear only as the resolution, in swappable sidebars, so the book
  outlives vendor churn.
- **One template.** Where we are → The pain → The fix → Prove it → Codify it → the part's running
  table → Is this worth it yet? → The trap this leaves open → Hands-on.
- **Every chapter codifies its standard** as a portable AI skill and a project law in `CLAUDE.md`.
- **Runnable code per chapter**, built on the previous state, with `diff -r` showing exactly the
  chapter's delta.
- **Every part argues against itself once**, in its closer.

### Signature payoff per part

| Part | Each chapter ends with… | The running table |
|---|---|---|
| I | one ledger row retired and an AI skill | the responsibility ledger |
| II | a runnable architecture and a scorecard | the build/test scoreboard |
| III | a new automated gate | the quality-gate scoreboard |
| IV | a named threat mitigated, with proof | the threat register |
| V | a budget met, proven by a trace | the performance budgets |
| VI | a failure scenario survived | the failure-scenario table + reliability objectives |
| VII | an inner-loop number moving | the inner-loop scoreboard |
| VIII | a product decision made from data | the decisions table |

## Chapter blueprint

### Part I · Application Engineering (7 chapters)

*The shared foundation: turns a single-file Medley prototype into an accessible, tested MVVM-C
monolith with clean protocol seams for Parts II–VIII.*

1. **The Prototype & Domain Models** — *Structure must earn its place; data becomes a type the
   moment it enters the app.* Builds the working one-file Medley prototype against the iTunes
   Search API, then separates raw wire JSON from strict domain models.
2. **Networking & Contracts** — *The network hides behind a contract.* Isolates HTTP requests
   behind a testable protocol boundary with deterministic mock responses.
3. **Views & View Models** — *A view renders what it is given, and nothing else.* Splits screens
   into pure SwiftUI views driven by testable state objects so raw data never reaches a view.
4. **Coordinators & Cross-Cutting Services** — *A screen never decides where to go next; depend on
   what you need, not who provides it.* Extracts navigation flows into coordinators and plants
   lightweight protocol seams for storage, telemetry, and flags.
5. **Design Tokens & Intentional Reuse** — *A value used twice is a token; duplication is cheaper
   than the wrong abstraction.* Centralizes colors, spacing, and typography into semantic tokens
   while defining when to keep code duplicated rather than over-abstracted.
6. **Accessibility & Localization** — *Your UI isn't finished until it survives VoiceOver, AX5,
   and RTL.* Wires a semantic VoiceOver hierarchy, scales layouts cleanly for Dynamic Type and
   Reduce Motion, migrates copy to String Catalogs, and verifies RTL mirroring.
7. **Project Generation** — *If it isn't in a text file, it isn't under control.* Moves Xcode
   project configuration into text-based generation so the baseline compiles identically on every
   machine and CI runner.

### Part II · Software Architecture (8 chapters — existing work preserved)

*Starts from `part-1-end`: splits the monolith into compiler-enforced SwiftPM modules as the team
scales to 20 engineers.*

1. **The Monolith** — *A boundary the compiler can't enforce is a suggestion.*
2. **The Design System** — *Extract the leaves of the graph first.*
3. **Domain and Infrastructure** — *Business rules depend on nothing.*
4. **Vertical Slicing** — *A team owns a target, not a folder.*
5. **Dependency Inversion** — *Dependencies point toward stability.*
6. **The Composition Root** — *The object graph is built in exactly one place.*
7. **Feature Lifecycle** — *The test of a boundary is deletion.*
8. **Module Granularity** — *Split modules when people collide, not when diagrams do.*

### Part III · Quality Engineering (5 chapters)

*Starts from `part-1-end`: builds fast, trustworthy automated verification into Medley's
development loop.*

1. **Behavior-Driven Unit Testing** — *Test promises, not private methods.* Sets up Swift Testing
   suites for view models and domain logic, refactoring hard-to-test seams through dependency
   injection.
2. **Contract & Integration Testing** — *Mocks lie the moment the backend drifts.* Validates real
   JSON payloads against recorded API fixtures and verifies multi-component flows in memory
   without hitting live networks.
3. **Snapshot & Accessibility Audits** — *Visual and inclusion regressions ship silently unless CI
   captures them.* Adds deterministic snapshot tests across Dark Mode, AX3 Dynamic Type, and Arabic
   RTL alongside Xcode's automated accessibility audit APIs.
4. **UI Automation** — *Automate the five journeys that pay the bills, not every button.* Builds
   flake-resistant XCUITests for Medley's critical user paths using stubbed launch environments
   and stable accessibility identifiers.
5. **Quality Gates & Flake Control** — *A noisy test suite is worse than no test suite.*
   Quarantines flaky tests, separates PR-blocking checks from nightly suites, and turns CI into a
   trustworthy merge signal.

### Part IV · Security Engineering (5 chapters)

*Starts from `part-1-end` (+ local mock auth server): shifts Medley from happy-path code to
adversarial defense.*

1. **Threat Modeling the Client** — *You cannot defend against an attacker you haven't named.*
   Maps Medley's concrete attack surface (lost device, rogue Wi-Fi, binary inspection, compromised
   SDK) and assigns every threat a concrete mitigation.
2. **Keychain & Secure Enclave** — *Secrets belong to hardware, not property lists.* Stores
   credentials in Keychain with strict accessibility classes, biometric gating, and clean
   multi-account session isolation.
3. **Authentication & Token Lifecycles** — *A token refresh race is an outage in disguise.* Builds
   a single-flight OAuth refresh interceptor that serializes concurrent 401 responses without
   forced logouts, plus complete state teardown on sign-out.
4. **Network Trust & App Attest** — *HTTPS proves transport, not client integrity — and the client
   is never the authority.* Configures App Transport Security, covers certificate pinning
   trade-offs (with remote kill switches), and integrates Apple's App Attest for sensitive
   endpoints.
5. **Privacy by Design** — *The safest user data is the data you never collect.* Scrubs PII from
   logs and crash reports, masks sensitive screens in the app switcher snapshot, audits
   dependencies, and ships a verified Privacy Manifest.

### Part V · Performance Engineering (5 chapters)

*Starts from `part-1-end`: establishes hard runtime budgets and eliminates bottlenecks proven by
traces.*

1. **Profiling & Performance Budgets** — *Never optimize a bottleneck you haven't captured in a
   trace.* Defines Medley's launch, frame, and memory budgets and instruments key user flows with
   `OSSignposter` and Instruments.
2. **Cold Launch Time** — *Users judge your app before your first view appears.* Measures pre-main
   and post-main startup phases, defers non-critical initialization, and trims
   time-to-first-useful-frame below 400 ms.
3. **SwiftUI Rendering & Frame Budgets** — *Every frame has a hard budget, and unnecessary
   invalidations steal it.* Diagnoses SwiftUI view-body storms, synchronous decoding, and scroll
   hitches using Animation Hitches and SwiftUI Instruments templates.
4. **Memory & OOM Prevention** — *iOS kills memory-hungry apps without leaving a crash log.*
   Downsamples remote media artwork to display pixel dimensions, hunts retain cycles with the Memory
   Graph Debugger, and bounds caches against jetsam limits.
5. **Concurrency & Energy Budgets** — *Structured concurrency prevents data races, not contention
   or hot batteries.* Audits Medley under strict Swift 6 concurrency: cancelling stale search tasks
   on keystrokes, avoiding cooperative pool starvation, and curbing polling and background energy
   drain.

### Part VI · Reliability Engineering (5 chapters)

*Starts from `part-1-end` (+ local fault-injection server): keeps Medley usable across offline
gaps, schema upgrades, old binaries, and production failures.*

1. **Offline-First Persistence & Caching** — *Render from disk first; treat the network as a sync
   channel.* Adds a local store and bounded search/artwork cache behind Medley's repository contract
   (Part I's `LibraryStore`) so saved items and history work offline.
2. **Schema Migrations & Data Recovery** — *You never get to reset a user's database.* Evolves
   Medley's local schema across simulated app versions, tests staged migrations against exported
   v1/v2 database fixtures, and handles corrupted stores gracefully.
3. **Network Resilience & Optimistic UI** — *User intent must survive a subway tunnel.* Implements
   bounded retries with jitter, idempotent offline mutation queues for library edits, and graceful
   degradation when upstream APIs fail.
4. **Client Version Skew & Compatibility** — *Today's backend serves last year's binary.* Builds
   forward-compatible `Codable` models (unknown enum cases, additive contracts), server-driven
   minimum-version prompts, and isolated `#available` shims across OS versions.
5. **Observability & Crash Diagnostics** — *Production must be able to explain itself before the
   1-star review arrives.* Wires MetricKit (hangs, exits, OOMs), symbolicated crash reporting, and
   structured breadcrumbs tied to explicit client reliability objectives.

### Part VII · Developer Platform Engineering (5 chapters)

*Starts from `part-2-end`: uses the modular SwiftPM graph to make building, testing, releasing, and
migrating fast and self-service.*

1. **Engineering Metrics & Build Anatomy** — *What isn't measured won't get faster.* Instruments
   local build timings, CI queue times, and SwiftPM target bottlenecks to establish baselines
   before optimizing.
2. **Test Impact Analysis** — *A change pays only for what it touches.* Uses Part II's SwiftPM
   dependency graph to calculate impacted modules per pull request and run only affected test
   targets.
3. **Build Caching** — *Repeated work should happen once.* Shares compiled module artifacts across
   CI runners and local developer machines so unchanged targets skip recompilation.
4. **Continuous Delivery & Phased Rollouts** — *Anything shipped more than once must ship itself —
   and halt itself.* Automates code signing, TestFlight distribution, phased App Store rollouts,
   and objective MetricKit/crash halt criteria.
5. **Platform Engineering & Incremental Migrations** — *Your engineers are users too — and big
   rewrites fail on the calendar.* Packages templates, lint gates, AI refactoring skills, and
   strangler-fig migration tooling into a paved-road internal developer platform.

### Part VIII · Product Engineering (4 chapters)

*Starts from `part-1-end`: closes the feedback loop so engineering work produces measured product
learning.*

1. **Product Analytics & Typed Events** — *Every important question needs an answer before it is
   asked.* Starts from concrete product questions and builds a compile-time-safe event pipeline
   instead of untyped click tracking.
2. **Feature Flags & Safe Launches** — *Every launch needs an undo.* Decouples code deployment from
   feature exposure using scoped flags, remote kill switches, and mandatory expiration dates.
3. **Experimentation & A/B Testing** — *Opinions are hypotheses until tested.* Implements
   deterministic user bucketing, guardrail metrics (crash rate, latency), sample-size discipline,
   and clean rollback paths.
4. **Decision Records & Pruning** — *A decision without a record repeats itself, and dead flags
   rot faster than new features.* Captures product and architectural bets in lightweight decision
   records and runs a recurring pruning sweep for expired flags, experiments, and dead code.

## Deliberate cross-part rhymes

- Part I opens with *structure must earn its place*. Part VIII closes with *features must earn
  their place with data*: the same law, applied first to code and finally to product.
- Part I's seams are planted on purpose for the parts that harden them: `LibraryStore` (Part VI
  makes it durable, Part II moves it behind Domain), `Logger` (Part IV scrubs it, Part VI feeds it
  to diagnostics), `AnalyticsTracker` (Part VIII types it), `FeatureFlagProvider` (Part VIII scopes
  and expires it).
- Part II's "delete a feature safely" proof returns in Part VIII as a data-driven pruning decision.
- The skill library escalates across the series: *a skill suggests (I), a compiler rejects (II), a
  gate blocks (III), a platform migrates you automatically (VII).*

## Where the plans live

Execution plans, one per chapter, live under [`plans/`](plans/). Start with
[`plans/00-series-conventions.md`](plans/00-series-conventions.md). The chapter agent protocol is
[`BOOKBOT.md`](BOOKBOT.md).
