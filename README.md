# The iOS Engineering Playbook

Most iOS tutorials stop the moment your app builds.

That is where real iOS engineering starts.

Once an app ships to real users, new problems show up fast. Features tangle together. Tokens race and log people out. Memory creeps up. Builds crawl. Crash reports tell you nothing.

This playbook is how you handle all of it.

Eight independent parts. Forty-four chapters. Every single one comes with runnable SwiftUI code and automated tests.

No theory without proof. No toy snippets that fall apart in production.

## Pick where it hurts

Every part stands on its own. You do not have to read this from page one.

Start with the discipline you need right now:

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

Each chapter title pairs a **concept** with an **engineering law**.

The concept tells you what you are building. The law tells you why it matters, in one line you can drop into a pull request.

## How the chapters work

Every chapter lives in one folder. Open it on GitHub and you see the code at the top and the write-up right underneath.

Two formats, depending on the part:

1. **Parts I & II grow one app across chapters.** You cannot learn architecture or modularization on a five-file demo. Each `app/` folder builds directly on the last.
2. **Parts III–VIII are standalone labs.** Each folder has a `starter/` app and a `final/` app. The starter breaks on purpose. The final fixes it and proves the fix with tests. Run `diff -r starter final` to see every line that changed.

## Run any chapter in three commands

Projects use [XcodeGen](https://github.com/yonaskolb/XcodeGen). No checked-in `.xcodeproj` merge conflicts.

```bash
brew install xcodegen   # once
make bootstrap          # generate the project
make test               # build and run tests on an iOS Simulator
```

Want the house rules behind the codebase? Read [`AGENTS.md`](AGENTS.md).
