# The iOS Engineering Playbook

Anyone can make an app work.

The hard part is making it work five years later.

When twenty teams are contributing to the same application. When a change in authentication breaks three unrelated features. When modules become tangled in circular dependencies. When a shared framework takes weeks to update. When a release pipeline becomes a bottleneck for hundreds of engineers. When a production incident spans five teams and nobody has the full picture.

That's when the shortcuts come home.

The architecture that couldn't scale. The abstractions that became dependencies. The tests that missed the failure. The security assumptions that aged badly. The build system that couldn't keep up.

Software has a way of turning yesterday's decisions into tomorrow's constraints.

This playbook is about those decisions.

Not how to put a button on a screen. Not another tutorial that ends with a successful build.

It's about the engineering required to keep large iOS applications maintainable, secure, fast, reliable, and evolvable as teams, systems, and products grow.

**Eight disciplines. Fifty-seven chapters. Runnable SwiftUI code. Automated tests.**

## Eight disciplines. Eight ways to get it wrong.

An iOS application is more than its screens.

It's a system of boundaries, dependencies, contracts, failure modes, trade-offs, and decisions. Ignore any one of them long enough, and it eventually becomes everybody's problem.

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

Explore the discipline you're struggling with. Or follow the entire sequence.

## How the code works

Parts I and II follow one application through its architectural evolution. Each chapter builds on the previous one, making the consequences of engineering decisions visible as the system grows.

Parts III–VIII use standalone projects, each with runnable SwiftUI code and automated tests.

Every chapter pairs a **concept** with an **engineering law**.

The concept tells you what you're learning. The law tells you what to remember when you're back in a pull request.

## The philosophy

This is not a collection of best practices to memorize.

Best practices without context become cargo cults. Patterns without trade-offs become dogma. Abstractions without a reason become maintenance.

The goal is to understand why a decision is good, when it stops being good, and what it costs to get it wrong.

**Good engineering isn't about knowing what to build. It's about knowing what happens after you build it.**

---

Want to understand the rules and conventions behind this codebase?

Start with [`AGENTS.md`](AGENTS.md).
