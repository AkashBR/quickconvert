#!/bin/bash
# Validates every generated bundle: plists must parse, the embedded script
# must round-trip intact, and the shell must be syntactically valid.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
fail=0

if [ ! -d "$BUILD" ]; then
  echo "no build/ directory - run ./src/build.sh first" >&2
  exit 1
fi

for wf in "$BUILD"/*.workflow; do
  name="$(basename "$wf")"

  for p in "$wf/Contents/Info.plist" "$wf/Contents/document.wflow"; do
    if command -v plutil >/dev/null 2>&1; then
      plutil -lint "$p" >/dev/null || { echo "FAIL plist: $p"; fail=1; }
    else
      python3 -c "import plistlib,sys; plistlib.load(open(sys.argv[1],'rb'))" "$p" \
        || { echo "FAIL plist: $p"; fail=1; }
    fi
  done

  # Embedded script must survive the XML round-trip and parse as zsh.
  python3 - "$wf/Contents/document.wflow" <<'PY' > /tmp/qc_script.zsh
import plistlib, sys
d = plistlib.load(open(sys.argv[1], 'rb'))
sys.stdout.write(d['actions'][0]['action']['ActionParameters']['COMMAND_STRING'])
PY

  if command -v zsh >/dev/null 2>&1; then
    zsh -n /tmp/qc_script.zsh || { echo "FAIL zsh syntax: $name"; fail=1; }
  fi

  grep -q 'usr/bin/sips' /tmp/qc_script.zsh || { echo "FAIL missing sips call: $name"; fail=1; }
  echo "  ok  $name"
done

if command -v zsh >/dev/null 2>&1; then
  zsh -n "$BUILD/quickconvert" || { echo "FAIL zsh syntax: quickconvert CLI"; fail=1; }
  echo "  ok  quickconvert CLI"
fi

rm -f /tmp/qc_script.zsh

if [ "$fail" -ne 0 ]; then
  echo "validation FAILED" >&2
  exit 1
fi
echo "all bundles valid"
