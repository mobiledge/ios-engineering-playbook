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
├── <b>Part I</b>    · <a href="part-1-application-engineering/README.md">Application Engineering</a>          (7 ch · progressive)
├── <b>Part II</b>   · <a href="part-2-software-architecture/README.md">Software Architecture</a>            (8 ch · progressive)
├── <b>Part III</b>  · <a href="part-3-quality-engineering/README.md">Quality Engineering</a>              (5 ch · standalone labs)
├── <b>Part IV</b>   · <a href="part-4-security-engineering/README.md">Security Engineering</a>             (5 ch · standalone labs)
├── <b>Part V</b>    · <a href="part-5-performance-engineering/README.md">Performance Engineering</a>          (5 ch · standalone labs)
├── <b>Part VI</b>   · <a href="part-6-reliability-engineering/README.md">Reliability Engineering</a>          (5 ch · standalone labs)
├── <b>Part VII</b>  · <a href="part-7-developer-platform-engineering/README.md">Developer Platform Engineering</a>   (5 ch · standalone labs)
└── <b>Part VIII</b> · <a href="part-8-product-engineering/README.md">Product Engineering</a>              (4 ch · standalone labs)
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
- [`CLAUDE.md`](CLAUDE.md): concise house style and authoring conventions for all eight parts.

### Building a chapter

Projects use [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`), and generated
`*.xcodeproj` bundles are gitignored:

```bash
brew install xcodegen   # one time
make bootstrap          # xcodegen generate
make test               # build and run the test suite on an iOS Simulator
```
