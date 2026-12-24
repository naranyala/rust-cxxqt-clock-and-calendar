#!/usr/bin/env bash
set -euo pipefail

echo "== Rust/CXX-Qt environment check (Unix) =="

if command -v cargo >/dev/null 2>&1; then echo "cargo: $(command -v cargo)"; else echo "cargo: NOT FOUND"; fi
if command -v rustc >/dev/null 2>&1; then echo "rustc: $(command -v rustc)"; else echo "rustc: NOT FOUND"; fi
if command -v qmake >/dev/null 2>&1; then echo "qmake: $(command -v qmake)"; else echo "qmake: NOT FOUND"; fi
if command -v qmake6 >/dev/null 2>&1; then echo "qmake6: $(command -v qmake6)"; fi

if [[ -n "${QMAKE:-}" ]]; then
  if [[ -x "${QMAKE}" ]]; then
    echo "QMAKE env: ${QMAKE} (exists)"
  else
    echo "QMAKE env: ${QMAKE} (missing/not executable)"
  fi
else
  echo "QMAKE env: (not set)"
fi

if compgen -G ".qt/*/gcc_64/bin/qmake" > /dev/null || compgen -G ".qt/*/bin/qmake" > /dev/null; then
  echo "Local Qt kit under .qt: found"
else
  echo "Local Qt kit under .qt: not found"
fi

echo
echo "Next step (GUI):"
echo "  ./scripts/run-unix.sh"
