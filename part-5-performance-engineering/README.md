# Part V · Performance Engineering

**Format:** Standalone labs (`starter/` → `final/` per chapter) · **End state:** Profiled launch, frame, memory & energy budgets

Establishes hard runtime budgets and eliminates only the bottlenecks a trace has proven. Each chapter is a focused lab app with a reproducible bottleneck (`starter/`) and its measured fix (`final/`).

This is **Part V** of an eight-part book. For all eight disciplines, see
the [series overview](../README.md).

> **Not written yet.** Chapter titles link here as each chapter lands. The execution plans are in
> [`plans/part-5-performance-engineering/`](../plans/part-5-performance-engineering/).

## Chapters in this part

1. **Profiling & Performance Budgets** — *Never optimize a bottleneck you haven't captured in a trace.*
2. **Cold Launch Time** — *Users judge your app before your first view appears.*
3. **SwiftUI Rendering & Frame Budgets** — *Every frame has a hard budget, and unnecessary invalidations steal it.*
4. **Memory & OOM Prevention** — *iOS kills memory-hungry apps without leaving a crash log.*
5. **Concurrency & Energy Budgets** — *Structured concurrency prevents data races, not contention or hot batteries.*
