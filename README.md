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
- [`AGENTS.md`](AGENTS.md): concise house style and authoring conventions for all eight parts.

### Building a chapter

Projects use [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`), and generated
`*.xcodeproj` bundles are gitignored:

```bash
brew install xcodegen   # one time
make bootstrap          # xcodegen generate
make test               # build and run the test suite on an iOS Simulator
```
