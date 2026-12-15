# Part V · Performance Engineering

**Starts from** `code/part-1-end` · **End state:** Profiled launch, frame, memory & energy budgets

Establishes hard runtime budgets and eliminates only the bottlenecks a trace has proven. Every chapter moves one budget from over to within, with the measurement to show it.

This is **Part V** of an eight-part book that follows one company, Medley. For the whole arc, see
the [Series Roadmap](../SERIES-ROADMAP.md).

> **Not written yet.** Chapter titles link here as each chapter lands. The execution plans are in
> [`plans/part-5-performance-engineering/`](../plans/part-5-performance-engineering/).

## Chapters in this part

1. **Profiling & Performance Budgets** — *Never optimize a bottleneck you haven't captured in a trace.*
2. **Cold Launch Time** — *Users judge your app before your first view appears.*
3. **SwiftUI Rendering & Frame Budgets** — *Every frame has a hard budget, and unnecessary invalidations steal it.*
4. **Memory & OOM Prevention** — *iOS kills memory-hungry apps without leaving a crash log.*
5. **Concurrency & Energy Budgets** — *Structured concurrency prevents data races, not contention or hot batteries.*
