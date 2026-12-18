# Part II · Modularization

*Expose promises, never plumbing.*

**Format:** Progressive (`01` → `08`) · **End state:** Compiler-enforced SwiftPM modules

A growing team splits a SwiftUI monolith into SwiftPM modules — boundaries stop being
conventions and become compiler-enforced rules. Each chapter has a runnable end state and a
scorecard.

This is **Part II** of an eight-part book. For all eight disciplines, see
the [series overview](../README.md).

## Who this part is for

This playbook is for **growing teams feeling merge-conflict and build-time pain** — the moment
a second or third developer joins a single-target app and every change starts stepping on
someone else's work, or a clean build starts costing minutes instead of seconds. If that's not
you yet, it probably shouldn't be: a solo developer maintaining a five-screen app should **not**
apply all of this. Every technique in this book has a cost, and the book says so at every step —
the honest answer to "is this worth it yet?" is often "no" until the team or the app grows into
the pain that motivates it.

### Prerequisites

- Comfort with **Swift** and **SwiftUI** basics (views, state, navigation). This book teaches
  module boundaries and dependency direction, not the language or the UI framework.
- No prior experience with Swift Package Manager or XcodeGen is assumed — both are introduced
  as they're used, starting in Chapter 2.

## Chapters in this part

Each chapter title follows the series house style — **[Technical Concept] — [Engineering Law]** —
and ends with a runnable end state and a scorecard.

<pre>
<b><a href="../README.md">The iOS Engineering Playbook</a> / Part II · Modularization</b>
├── 01 · <a href="01-the-monolith/">The Monolith</a>                — <em>A boundary the compiler can't enforce is a suggestion.</em>
├── 02 · <a href="02-extracting-design-system/">The Design System</a>           — <em>Extract the leaves of the graph first.</em>
├── 03 · <a href="03-domain-and-infrastructure/">Domain and Infrastructure</a>   — <em>Business rules depend on nothing.</em>
├── 04 · <a href="04-vertical-slicing/">Vertical Slicing</a>            — <em>A team owns a target, not a folder.</em>
├── 05 · <a href="05-dependency-inversion/">Dependency Inversion</a>        — <em>Dependencies point toward stability.</em>
├── 06 · <a href="06-composition-root/">The Composition Root</a>        — <em>The object graph is built in exactly one place.</em>
├── 07 · <a href="07-the-proof/">Feature Lifecycle</a>           — <em>The test of a boundary is deletion.</em>
└── 08 · <a href="08-advanced-granularity/">Module Granularity</a>          — <em>Split modules when people collide, not when diagrams do.</em>
</pre>

## Code

Each chapter folder contains its prose (`README.md`) alongside its runnable XcodeGen project (`app/`).
Run `xcodegen generate` inside any chapter's `app/` folder to open it in Xcode.
