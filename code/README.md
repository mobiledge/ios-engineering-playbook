# Code — One Runnable Project Per Chapter

Every chapter has exactly one folder here: the **runnable end state of that chapter**.

```text
code/
  part-1-application-engineering/ch01-the-prototype-and-domain-models/ … ch07-project-generation/
  part-1-end/                       ← shared baseline: a verbatim copy of Part I's last chapter
  part-2-software-architecture/ch01-… ch08-…
  part-2-end/                       ← modular baseline: a verbatim copy of Part II's last chapter
  part-3-quality-engineering/ch01-… ch05-…
  part-4-security-engineering/ …    part-5-performance-engineering/ …
  part-6-reliability-engineering/ … part-7-developer-platform-engineering/ …
  part-8-product-engineering/ …
```

Chapter numbering restarts per part, which is why folders are nested by part.

## The continuity contract

- Within a part, `chNN` = `ch(N−1)` **plus exactly the delta that chapter teaches**.
- A dependent part's `ch01` = its baseline (`part-1-end` or `part-2-end`) plus that chapter's delta.
- So `diff -r` between two neighbouring folders always shows one chapter's change, and nothing
  else:

```bash
diff -r code/part-1-end code/part-5-performance-engineering/ch01-profiling-and-performance-budgets
diff -r code/part-1-application-engineering/ch03-views-and-view-models \
        code/part-1-application-engineering/ch04-coordinators-and-services
```

## Baselines are read-only

`part-1-end/` and `part-2-end/` are produced by `./scripts/promote-baseline.sh` and are never
edited in place. A change a dependent part needs goes into Part I (or II), and then the baseline is
re-promoted.

## Building a chapter

Part I Chapters 1–6 commit their `Medley.xcodeproj`, and Chapter 7 is where that stops (that's its
lesson). From Chapter 7 on, and in every part built on a baseline, the project is **generated**:
[XcodeGen](https://github.com/yonaskolb/XcodeGen) owns `project.yml`, and the `.xcodeproj` is
gitignored.

```bash
cd code/part-1-end
make bootstrap      # xcodegen generate
make test           # build and run the test suite on a simulator
```

`brew install xcodegen` if you don't have it. Each chapter folder's `README.md` names anything
chapter-specific, such as the local servers in Parts IV and VI (`python3 Tools/<Name>/server.py`, no
dependencies).
