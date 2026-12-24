#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
SCRIPTS_DIR="$ROOT_DIR/scripts"

if [[ $# -eq 0 ]]; then
  set -- run
fi

uname_s="$(uname -s 2>/dev/null || echo unknown)"
case "$uname_s" in
  Linux*|Darwin*|*BSD*)
    script="$SCRIPTS_DIR/run-unix.sh"
    if [[ ! -f "$script" ]]; then
      echo "Missing Unix runner script: $script" >&2
      exit 1
    fi
    exec bash "$script" "$@"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    ps_script="$SCRIPTS_DIR/run-windows.ps1"
    if [[ ! -f "$ps_script" ]]; then
      echo "Missing Windows runner script: $ps_script" >&2
      exit 1
    fi
    if [[ "$1" == -* ]]; then
      exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$ps_script" "$@"
    else
      exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$ps_script" -CargoArgs "$*"
    fi
    ;;
  *)
    echo "Unsupported OS '$uname_s'. Use ./scripts/run-unix.sh (Unix) or .\\scripts\\run-windows.cmd (Windows)." >&2
    exit 1
    ;;
esac
