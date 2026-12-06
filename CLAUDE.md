# Grow — rules for working in this repo

Grow is a gamified task manager: you grow something as you complete your own
personal goals. Flutter app for Android, iOS and web.

**Status:** scaffold only. The game loop, UI and core features are not
designed yet. Do not invent game mechanics, progression rules or visual style.
Ask the owner, then record the decision under "Product decisions" below.

**The owner does not write Flutter.** They direct features, and Claude
implements them. So:
- Make technical choices yourself and state what you chose, in one line, in
  plain language. Ask only about product, UX, cost or platform decisions.
- When a request is ambiguous about behavior, ask before building.
- Report results honestly: what was tested, what wasn't, what's left.

## Product decisions

- Platforms: Android + iOS; web is used for previewing (owner's PC runs it in
  Edge) and may ship later. No desktop targets.
- Data lives on the device (offline-first, no accounts). Cloud sync may come
  later, so all storage goes through repository interfaces.
- App ID: `com.studionigiri.grow`.
- Animated graphics use **Rive** (designed in the Rive editor, driven by app
  state). Art style and who makes the art are still undecided.

## Commands

Flutter 3.50.2 (pinned in `pubspec.yaml` → `environment.flutter`). On the
owner's PC the SDK is at `C:\Users\mumin\flutter-sdk\flutter\bin` (on the user
PATH). Shells started before PATH was set may not see it; the check scripts
find the SDK either way.

| Task | Command |
| --- | --- |
| All checks (run before saying "done") | `tool/check.sh` (Windows: `tool/check.ps1`) |
| Run in browser | `flutter run -d edge` |
| Tests | `flutter test` |
| Regenerate translations | `flutter gen-l10n` |
| Add a package | `flutter pub add <name>` |

## Architecture

Feature-first. Each feature owns its layers; shared code goes in `lib/core/`
only once two features need it.

```
lib/
  main.dart                 # runApp + ProviderScope, nothing else
  app/                      # app-wide wiring: app.dart, router.dart, theme.dart
  core/                     # shared across features (create when needed)
  l10n/                     # app_en.arb + generated AppLocalizations
  features/<feature>/
    domain/                 # pure Dart: models, business rules, repository interfaces
    data/                   # repository implementations, database tables, mappers
    presentation/           # screens, widgets, Riverpod controllers
test/                       # mirrors lib/ path for path
  helpers/pump_app.dart     # tester.pumpApp(widget, overrides: [...])
```

Dependency direction: `presentation → domain ← data`.
- `domain/` imports no Flutter, no Riverpod, no database package. Game rules
  (points, growth, streaks...) live here as plain, unit-tested Dart.
- `presentation/` never touches `data/` directly; it reads repositories
  through providers.
- Features don't import each other's `data/` or `presentation/` internals.

### State: Riverpod 3 (`flutter_riverpod`)
- Expose repositories with `Provider`; expose screen state with `Notifier` /
  `AsyncNotifier` classes. No code generation for providers.
- Widgets that read state are `ConsumerWidget` (or `ConsumerStatefulWidget`
  only when they own controllers like `TextEditingController`).
- Async data is `AsyncValue`; render loading, error and data states.
- Don't use `setState` for app or business state; it's fine for
  purely visual local state (e.g. an expanded/collapsed toggle).

### Navigation: go_router
- All routes are declared in `lib/app/router.dart` with an `AppRoute` enum
  entry. Navigate with `context.go(AppRoute.x.path)` / `context.push(...)`.
  No hard-coded path strings outside that enum.

### Storage
- Planned: **drift** (SQLite, works on mobile and web). Add it with the first
  feature that persists data, not before. Tables and DAOs live in the
  feature's `data/`; the shared database class goes in `lib/core/database/`.
- Every repository has an interface in `domain/` and an in-memory fake in
  `test/` so widget and logic tests never hit a real database.
- Schema changes need a migration and a migration test. Never break existing
  users' data.

### Animation and graphics
- **Rive** (`package:rive`) for designed, stateful graphics: the growing
  thing, characters, rewards. `RiveNative.init()` runs once in `main.dart`.
- Built-in Flutter animation (`AnimatedContainer`, `AnimatedSwitcher`, page
  transitions, `AnimationController`) for ordinary UI motion. Don't use Rive
  for a fade or a slide.
- `.riv` files go in `assets/rive/` (declare the folder in `pubspec.yaml`
  with the first file). Load each file once and share it through a provider;
  dispose it when no longer used.
- Rive only *shows* state. Growth, rewards and progress are computed in
  `domain/`, and the presentation layer passes the result to the Rive state
  machine (inputs or data binding). Never read game state back out of Rive.
- Wrap each Rive scene in our own widget (e.g. `PlantView`) so screens don't
  depend on Rive directly, and widget tests can override it.
- Respect reduced motion: when `MediaQuery.disableAnimationsOf(context)` is
  true, jump to the end state instead of animating.

## Code rules

The analyzer is strict (`analysis_options.yaml`, run with `--fatal-infos`).
Zero warnings and zero infos is the bar. Don't silence a lint with `// ignore:`
unless there's no reasonable fix; then add a comment saying why.

- **Material import:** `package:material_ui/material_ui.dart`.
  `package:flutter/material.dart` is deprecated; never use it.
- **Imports:** `package:grow/...` in `lib/`; never relative.
- **Text:** every user-visible string goes in `lib/l10n/app_en.arb` (with an
  `@key` description) and is read via `AppLocalizations.of(context)`. Commit
  the regenerated `lib/l10n/app_localizations*.dart` files.
- **Styling:** colors and text styles come from `Theme.of(context)`
  (`colorScheme`, `textTheme`). No hard-coded colors or font sizes in widgets;
  design tokens go in `lib/app/theme.dart`.
- **Widgets:** small and composable. Extract a sub-tree into its own widget
  class, not a `Widget _buildX()` helper method. Use `const` constructors
  wherever possible. No business logic in `build()`.
- **Models:** immutable (`final` fields, `const` constructors), with
  `==`/`hashCode` when compared. Use `sealed` classes for closed sets of states.
- **Types:** no `dynamic`, no `!` null assertions unless the value is
  provably non-null (add a comment). Don't catch errors you can't handle.
- **Async:** await every `Future` or wrap it in `unawaited()` deliberately;
  check `context.mounted` after an `await` before using `context`.
- **Logging:** no `print`. Use `dart:developer` `log()` for debug output.
- **Comments:** `///` doc comments on public classes and non-obvious members,
  explaining *why*, not restating the code. No commented-out code, no stale
  TODOs without an owner and reason.
- **Accessibility:** tappable things are at least 48×48 and have a semantic
  label or tooltip if they're icon-only.

## Testing

Every change that adds or changes behavior ships with tests.

- `domain/` logic: unit tests covering normal, edge and failure cases. Game
  rules need thorough tests; they're the heart of the app.
- Screens/widgets: widget tests via `tester.pumpApp(...)`, with providers
  overridden by fakes. Find widgets by type, key or visible text.
- Test files mirror `lib/` paths and end in `_test.dart`. Test names read as
  behavior: `'completing a goal grows the plant by one stage'`.
- Prefer hand-written fakes over mocking libraries.
- Tests that actually render Rive need its native library on the test
  machine: `dart run rive_native:setup --verbose --clean --platform windows`
  (CI: `--platform linux`, add that step to `ci.yml` with the first such
  test). Most screen tests should override the Rive wrapper widget instead.
- Tests must be deterministic: inject clocks and random sources; no real
  network, disk or timers.

## Dependencies

- Add only when it clearly beats writing the code ourselves. Prefer
  well-maintained packages (pub.dev "Flutter Favorite" or verified publisher,
  recent releases) that support Android, iOS **and web**.
- Add with `flutter pub add`; commit `pubspec.lock`. Mention the new package
  and why in the summary to the owner.
- Don't add a package "for later". Remove ones that become unused.

## Workflow

- **Definition of done:** `tool/check.sh` (or `tool/check.ps1`) passes, tests
  cover the change, and docs are updated if a rule or command changed.
  Run it before reporting a task as finished. Run the app (`flutter run -d edge`)
  when the change is visual.
- Git hooks (`.githooks/`): pre-commit runs format + analyze, pre-push runs
  everything. Never bypass them (`--no-verify`). CI
  (`.github/workflows/ci.yml`) runs the same checks plus a web build.
- Work on a branch (`feat/...`, `fix/...`, `chore/...`) and open a PR into
  `main`, unless the owner says otherwise. Commit only when asked.
- Commit messages: Conventional Commits (`feat: add goal list screen`).
  One logical change per commit.
- Keep this file current. When the owner makes a product decision, or a new
  pattern is established, add it here in the same change.
