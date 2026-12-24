#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."

# Usage:
#   ./scripts/run-unix.sh
#   QMAKE=/usr/lib/qt6/bin/qmake ./scripts/run-unix.sh
#   ./scripts/run-unix.sh --release
#   ./scripts/run-unix.sh --no-default-features --features fallback

if [[ -n "${QMAKE:-}" ]]; then
  if [[ ! -x "${QMAKE}" ]]; then
    echo "QMAKE is set but not executable: ${QMAKE}" >&2
    exit 1
  fi
else
  QMAKE=""
  # Prefer a Qt kit installed inside this project (ignored by git via /.qt).
  for candidate in "$PWD"/.qt/*/gcc_64/bin/qmake "$PWD"/.qt/*/bin/qmake "$PWD"/target/qt/*/gcc_64/bin/qmake; do
    if [[ -x "$candidate" ]]; then
      QMAKE="$candidate"
      break
    fi
  done

  if [[ -z "$QMAKE" ]] && command -v qmake >/dev/null 2>&1; then
    QMAKE="$(command -v qmake)"
  elif [[ -z "$QMAKE" ]] && command -v qmake6 >/dev/null 2>&1; then
    QMAKE="$(command -v qmake6)"
  fi

  if [[ -z "$QMAKE" ]]; then
    cat >&2 <<'EOF'
Qt/qmake was not found.

Install Qt (with Qt Quick/QML dev packages) and make qmake available, place a
Qt kit under ./.qt in this project, or set QMAKE to the full qmake path.
Examples:
  Ubuntu/Debian: apt install qt6-base-dev qt6-declarative-dev qml6-module-qtquick-controls
  export QMAKE=/usr/lib/qt6/bin/qmake
  ./scripts/run-unix.sh

Or run the Qt-free fallback GUI:
  cargo run --no-default-features --features fallback
EOF
    exit 1
  fi
fi

export QMAKE
QT_BIN_DIR="$("$QMAKE" -query QT_INSTALL_BINS)"
QT_LIB_DIR="$("$QMAKE" -query QT_INSTALL_LIBS)"
QT_PLUGIN_DIR="$("$QMAKE" -query QT_INSTALL_PLUGINS)"
QT_QML_DIR="$("$QMAKE" -query QT_INSTALL_QML)"

export PATH="$QT_BIN_DIR:$PATH"
if [[ "$(uname -s)" == "Darwin" ]]; then
  export DYLD_LIBRARY_PATH="$QT_LIB_DIR${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
else
  export LD_LIBRARY_PATH="$QT_LIB_DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
export QT_PLUGIN_PATH="$QT_PLUGIN_DIR${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
export QML_IMPORT_PATH="$QT_QML_DIR${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"

if [[ -z "${QT_VERSION_MAJOR:-}" ]]; then
  QT_VERSION="$("$QMAKE" -query QT_VERSION 2>/dev/null || true)"
  if [[ "$QT_VERSION" =~ ^([0-9]+)\. ]]; then
    export QT_VERSION_MAJOR="${BASH_REMATCH[1]}"
  fi
fi

# Use an available QPA platform plugin if the session's preferred one is absent
# from the selected Qt kit (e.g. a Wayland session with an xcb-only Qt build).
if [[ -z "${QT_QPA_PLATFORM:-}" && -d "$QT_PLUGIN_DIR/platforms" ]]; then
  preferred=()
  case "$(uname -s)" in
    Linux)
      if [[ "${XDG_SESSION_TYPE:-}" == "wayland" || -n "${WAYLAND_DISPLAY:-}" ]]; then
        preferred=(wayland xcb)
      elif [[ -n "${DISPLAY:-}" ]]; then
        preferred=(xcb wayland)
      else
        preferred=(offscreen)
      fi
      ;;
    Darwin)
      preferred=(cocoa)
      ;;
  esac
  for platform in "${preferred[@]}"; do
    if compgen -G "$QT_PLUGIN_DIR/platforms/*${platform}*" >/dev/null; then
      export QT_QPA_PLATFORM="$platform"
      break
    fi
  done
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
