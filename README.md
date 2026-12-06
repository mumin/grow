# Grow

A gamified task manager: grow something as you complete your own personal
goals. Built with Flutter for Android, iOS and web.

## Setup

1. Install **Flutter 3.50.2** (the version pinned in `pubspec.yaml`) and add
   its `bin` folder to your PATH. Check with `flutter --version`.
2. From the repo root:

   ```sh
   flutter pub get
   git config core.hooksPath .githooks   # enables the quality-check git hooks
   ```

3. Optional, per platform (`flutter doctor` shows what's missing):
   - **Web:** Edge or Chrome. Works out of the box on Windows.
   - **Android:** install [Android Studio](https://developer.android.com/studio),
     then create an emulator in its Device Manager.
   - **iOS:** needs a Mac with Xcode.

## Run

```sh
flutter run -d edge      # in the browser (Windows)
flutter run              # on a connected phone or emulator
```

In VS Code: open the Run and Debug panel and pick a configuration, e.g.
**grow (Edge)**. Saving a file hot-reloads the running app.

## Quality checks

```sh
tool/check.sh            # macOS / Linux / Git Bash
tool/check.ps1           # Windows PowerShell (also the default VS Code build task)
```

These run code generation, formatting, the strict analyzer and all tests.
The same checks run automatically:

| When | What runs |
| --- | --- |
| `git commit` | format + analyze |
| `git push` | format + analyze + tests |
| Push / PR on GitHub | everything above + a web build (`.github/workflows/ci.yml`) |

## Project layout

```
lib/app/         app-wide setup: theme, routes
lib/features/    one folder per feature (domain / data / presentation)
lib/l10n/        all user-visible text (app_en.arb)
test/            mirrors lib/
```

Coding rules and architecture are in [CLAUDE.md](CLAUDE.md).
