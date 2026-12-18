# Code — Runnable Projects Per Chapter

Every chapter has its own folder under `code/<part>/chNN-<slug>/`. Chapter numbering restarts per
part, and **parts have no cross-part code dependencies**.

```text
code/
  part-1-application-engineering/ch01-… ch07-…             # progressive: chNN builds on ch(N-1)
  part-2-software-architecture/ch01-… ch08-…               # progressive: chNN builds on ch(N-1)
  part-3-quality-engineering/chNN-…/{starter,final}/       # standalone lab per chapter
  part-4-security-engineering/chNN-…/{starter,final}/      # standalone lab per chapter
  part-5-performance-engineering/chNN-…/{starter,final}/   # standalone lab per chapter
  part-6-reliability-engineering/chNN-…/{starter,final}/   # standalone lab per chapter
  part-7-developer-platform-engineering/chNN-…/{starter,final}/
  part-8-product-engineering/chNN-…/{starter,final}/
```

## Two formats

1. **Progressive parts (Parts I & II):** `chNN` picks up where `ch(N−1)` ended, so `diff -r`
   between neighboring folders shows one chapter's exact refactor.
2. **Standalone lab parts (Parts III–VIII):** Each chapter is an isolated mini-app with
   `starter/` (quick-and-dirty vulnerable/broken baseline) and `final/` (hardened solution +
   tests). Run `diff -r starter final` to inspect the exact fix for that chapter:

```bash
diff -r code/part-4-security-engineering/ch02-keychain-and-secure-enclave/starter/Sources \
        code/part-4-security-engineering/ch02-keychain-and-secure-enclave/final/Sources
```

## Building a chapter

Projects use [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`), and generated
`.xcodeproj` bundles are gitignored (except Part I Ch 1–6, which intentionally commit their project
until Ch 7 introduces XcodeGen).

```bash
brew install xcodegen   # one time
make bootstrap          # xcodegen generate
make test               # build and run the test suite on an iOS Simulator
```

Where a chapter needs a backend (e.g., auth or fault injection), it ships a zero-dependency local
server in Python 3's standard library inside its own `Tools/` directory (`python3 Tools/<Name>/server.py`).
