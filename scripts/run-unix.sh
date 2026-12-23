#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/run-unix.sh
#   QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
#   ./scripts/run-unix.sh --release

if [[ -n "${QMAKE:-}" ]]; then
  if [[ ! -x "${QMAKE}" ]]; then
    echo "QMAKE is set but not executable: ${QMAKE}" >&2
    exit 1
  fi
else
  if command -v qmake >/dev/null 2>&1; then
    QMAKE="$(command -v qmake)"
  elif command -v qmake6 >/dev/null 2>&1; then
    QMAKE="$(command -v qmake6)"
  else
    cat >&2 <<'EOF'
Qt/qmake was not found.

Install Qt (with Qt Quick/QML dev packages) and make qmake available.
Examples:
  Ubuntu/Debian: install qt6-base-dev qt6-declarative-dev qml6-module-qtquick-controls ...
  Then run:
    export QMAKE=/usr/lib/qt6/bin/qmake
    cargo run
EOF
    exit 1
  fi
fi

export QMAKE
QT_BIN_DIR="$(dirname "$QMAKE")"
export PATH="$QT_BIN_DIR:$PATH"

if [[ -z "${QT_VERSION_MAJOR:-}" ]]; then
  QT_VERSION="$("$QMAKE" -query QT_VERSION 2>/dev/null || true)"
  if [[ "$QT_VERSION" =~ ^([0-9]+)\. ]]; then
    export QT_VERSION_MAJOR="${BASH_REMATCH[1]}"
  fi
fi

echo "Using QMAKE: $QMAKE"
if [[ -n "${QT_VERSION_MAJOR:-}" ]]; then
  echo "Detected QT_VERSION_MAJOR: $QT_VERSION_MAJOR"
fi

if [[ $# -eq 0 ]]; then
  set -- run
fi

echo "Running: cargo $*"
exec cargo "$@"
