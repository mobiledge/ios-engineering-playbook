# The iOS Engineering Playbook

A practical guide to the craft of building, securing, and shipping iOS software.

Most iOS resources stop once an app compiles and looks right on a simulator. Production engineering
starts there. Across eight independent parts and forty-four chapters, this playbook works through
the real problems iOS teams hit over the life of an app — architecture, modularization, testing,
security, performance, reliability, release engineering, and product measurement — with runnable
SwiftUI code and automated tests at every step.

Each part stands on its own, so you can start with whatever discipline matters to you today.
Parts I and II follow a continuous app from chapter to chapter, since structure and modularity only
make sense as a codebase grows. Parts III through VIII are standalone labs: each chapter opens with
a small, flawed starter app, reproduces a real failure, fixes it, and proves the fix with tests.

## The parts

<pre>
<b>The iOS Engineering Playbook</b>
├── <b>Part I</b>    · <a href="part-1-app-architecture/README.md">App Architecture</a>             — <em>Structure must earn its place.</em>
├── <b>Part II</b>   · <a href="part-2-modularization/README.md">Modularization</a>               — <em>Expose promises, never plumbing.</em>
├── <b>Part III</b>  · <a href="part-3-testing-and-quality/README.md">Testing &amp; Quality</a>            — <em>Test outcomes, never choreography.</em>
├── <b>Part IV</b>   · <a href="part-4-security-and-privacy/README.md">Security &amp; Privacy</a>           — <em>Deny by default; allow by proof.</em>
├── <b>Part V</b>    · <a href="part-5-performance/README.md">Performance</a>                  — <em>Intuition lies; the profiler keeps receipts.</em>
├── <b>Part VI</b>   · <a href="part-6-reliability-and-observability/README.md">Reliability &amp; Observability</a>  — <em>What production won't explain, one-star reviews will.</em>
├── <b>Part VII</b>  · <a href="part-7-mobile-devops/README.md">Mobile DevOps</a>                — <em>Great engineering deserves great infrastructure.</em>
└── <b>Part VIII</b> · <a href="part-8-product-and-growth/README.md">Product &amp; Growth</a>             — <em>Software has no inherent value. Only the problems it solves do.</em>
</pre>

Every chapter is titled as **[Technical Concept] — [Engineering Law]**: the concept names what you
are building, and the law states the principle behind it in a line you could leave in a code review.

## Reading and running a chapter

Every chapter lives in its own folder with its prose (`README.md`) right alongside its code:

- **Parts I & II** contain an `app/` project that builds on the previous chapter.
- **Parts III–VIII** contain `starter/` and `final/` projects, so you can run
  `diff -r starter final` inside any chapter folder to see the exact fix.

Projects are generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml`,
and every project folder includes a `Makefile`:

```bash
brew install xcodegen   # once
make bootstrap          # generate the .xcodeproj
make test               # build and run tests on an iOS Simulator
```

Authoring conventions and stack guidelines are documented in [`AGENTS.md`](AGENTS.md).
