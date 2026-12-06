#!/usr/bin/env bash
# Runs the quality gates: generated code, formatting, strict analysis, tests.
# Exits non-zero on the first failure. Used by the git hooks; CI runs the
# same steps in .github/workflows/ci.yml. Keep tool/check.ps1 in sync.
#
# Usage: tool/check.sh          # everything
#        tool/check.sh --quick  # skip tests (pre-commit hook)
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

# Find the Flutter SDK: PATH first, then FLUTTER_ROOT, then the SDK that
# `flutter pub get` recorded in .dart_tool/package_config.json.
find_flutter_bin() {
  if command -v flutter >/dev/null 2>&1; then
    dirname "$(command -v flutter)"
  elif [[ -n "${FLUTTER_ROOT:-}" ]]; then
    echo "$FLUTTER_ROOT/bin"
  elif [[ -f .dart_tool/package_config.json ]]; then
    local uri
    uri="$(sed -n 's/.*"flutterRoot": *"file:\/\/\([^"]*\)".*/\1/p' \
      .dart_tool/package_config.json)"
    # file:///C:/x -> /C:/x; strip the leading slash before a drive letter.
    [[ "$uri" =~ ^/[A-Za-z]: ]] && uri="${uri:1}"
    [[ -n "$uri" ]] && echo "$uri/bin"
  fi
}

bin="$(find_flutter_bin || true)"
if [[ -z "$bin" || ! -d "$bin" ]]; then
  echo "Flutter SDK not found. Add it to PATH or set FLUTTER_ROOT." >&2
  exit 1
fi
flutter="$bin/flutter"
dart="$bin/dart"

step() { printf '\n\033[36m==> %s\033[0m\n' "$1"; }

step 'Generate localizations'
"$flutter" gen-l10n >/dev/null

step 'Format'
"$dart" format --output=none --set-exit-if-changed lib test

step 'Analyze'
"$flutter" analyze --fatal-infos

if [[ "${1:-}" != '--quick' ]]; then
  step 'Test'
  "$flutter" test
fi

printf '\n\033[32mAll checks passed.\033[0m\n'
