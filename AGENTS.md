# Authoring conventions

Each chapter is one folder, `part-N-<discipline>/NN-<slug>/`, holding its prose (`README.md`) and
its runnable code. Parts never share code.

- **Parts I–II** each grow one app: `NN/app/` starts from `(N−1)/app/`, so `diff -r` shows the
  refactor.
- **Parts III–VIII** are standalone labs: `starter/` has the mistake, `final/` has the fix and its
  tests, so `diff -r starter final` shows the fix.
- **Part IV** teaches one concept per chapter. `starter/` is correct except for that one mistake; if
  the diff shows a second concept, split the chapter. Chapters share no code and never refer to each
  other, though a group of labs may link to a shared API primer in `part-4-security-and-privacy/`
  (such as `keychain-services.md`) for the underlying mental model.

## Every chapter

- Puts its law in italics under the title, worded so it works as a code-review comment.
- Reproduces the failure before naming any tool or pattern.
- Never fakes a test or invents a measurement, and says what the Simulator can't prove.
- Says what the fix costs and what it leaves open.

## Code

- iOS 17+, SwiftUI, XcodeGen. New unit tests use Swift Testing, even though Part II uses XCTest.

Add a rule here only after something goes wrong without it.
