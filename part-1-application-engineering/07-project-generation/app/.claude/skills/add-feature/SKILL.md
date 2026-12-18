---
name: add-feature
description: Use when adding a new feature to a SwiftUI app (a new tab, a new kind of content, a new top-level screen), or when a feature is being copied from an existing one. Composes add-model, add-endpoint, add-view-model, and extract-subview, and covers the feature folder, what to share, what to duplicate, and the tests that say the feature is done.
---

# add-feature

A composite skill. It decides the shape and the order of the work and makes the share-or-duplicate
calls; the four skills it names do the work itself. Don't restate them; follow them.

## Best practices

**The shape**

1. **One folder per feature, the same shape in every feature:** the screen, its view model, its
   rows, and their display models, side by side. A newcomer who knows one feature can find
   anything in another without searching.
2. **The top level only places features.** A tab view or root view lists them and passes each its
   view model; it holds no feature state and no feature logic.
3. **The app entry point builds shared dependencies once** and hands the same instance to every
   feature that needs it. Features never build their own.

**The work, in order, by delegation**

4. **The data:** follow `add-model` for each new type the feature decodes, with its own fixtures
   and decoding tests.
5. **The call:** follow `add-endpoint`. If the feature uses an API the app already talks to, add a
   method to the existing client contract; don't create a second client for the same API.
6. **The screen's state:** follow `add-view-model` — a view model of the feature's own, with its own
   state enum, display models, previews per state, and tests.
7. **The rows and pieces:** follow `extract-subview` for every row and subview, with contrived-state
   previews. Reuse existing components that already take plain values.

**Share or duplicate — the judgment calls**

8. **Share what is the same thing:** the API client, the response envelope, the decoder, the typed
   error, the test fakes for those, and components that already receive values. These change for
   one reason, together.
9. **Duplicate what only looks alike:** view models, state enums, rows, and display models. Copy the
   *structure*, then edit the copy for the new feature. Never add a parameter to the old one so it
   can serve both.
10. **Rule of three.** Don't extract a shared type until three real uses exist *and* they vary in the
    same few, named ways. A shared view that needs a flag or a configuration value per caller is
    the wrong abstraction; undoing one costs more than the duplication it removed.
11. **Matching field names don't mean matching meaning.** Two API payloads with the same keys get two
    models if the keys mean different things. Decode only what the feature uses.
12. **Leave nothing borrowed in the copy:** strings, icons, placeholder text, preview data, and
    query parameters from the old feature are all wrong in the new one until checked.
13. **Say which calls were made.** When finishing, list what was shared and what was duplicated, and
    why. Ask the person when a call is close; the skills produce scaffolding, not taste.

**Done means tested**

14. **A feature is done when its tests pass, not when it renders:** decoding, the endpoint, every
    view-model state, and every formatted value — each written by the skill above that owns it.
    Extend shared fakes; don't fork them.

## Acceptance checks

- [ ] The new feature's folder has the same shape as the existing features' folders.
- [ ] The root view gained one entry and nothing else; the app entry point passes the shared client
      to the new view model.
- [ ] No type takes a flag or configuration parameter to serve two features; no generic view model
      or generic row was introduced.
- [ ] The acceptance checks of `add-model`, `add-endpoint`, `add-view-model`, and `extract-subview`
      all hold for the new code.
- [ ] The full test suite passes, and the new feature's suites cover every state and formatted value.
