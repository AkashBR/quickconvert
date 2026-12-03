#!/bin/bash
# QuickConvert installer.
#   ./install.sh              install every format in formats.conf
#   ./install.sh jpeg png     install only those
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES="$HOME/Library/Services"
BINDIR="$HOME/.local/bin"

if [ "$(uname)" != "Darwin" ]; then
  echo "QuickConvert is macOS-only (it uses Finder Quick Actions and sips)." >&2
  exit 1
fi

"$ROOT/src/build.sh"

mkdir -p "$SERVICES"
installed=0

for wf in "$ROOT"/build/*.workflow; do
  name="$(basename "$wf")"
  label="${name#Convert to }"
  label="${label%.workflow}"

  if [ "$#" -gt 0 ]; then
    wanted=0
    for arg in "$@"; do
      key="$(grep -i "^${arg}|" "$ROOT/formats.conf" | cut -d'|' -f4 || true)"
      if [ "$key" = "$label" ]; then
        wanted=1
      fi
    done
    if [ "$wanted" -eq 0 ]; then
      continue
    fi
  fi

  rm -rf "${SERVICES:?}/${name:?}"
  cp -R "$wf" "$SERVICES/$name"
  echo "  installed  $label"
  installed=$((installed+1))
done

# Command-line tool (optional but harmless).
mkdir -p "$BINDIR"
cp "$ROOT/build/quickconvert" "$BINDIR/quickconvert"
chmod +x "$BINDIR/quickconvert"

# Make the new services show up without a logout.
/System/Library/CoreServices/pbs -flush 2>/dev/null || true
killall -u "$USER" Finder 2>/dev/null || true

cat <<DONE

Installed $installed Quick Action(s) to ~/Library/Services
CLI installed to $BINDIR/quickconvert

Right-click any image in Finder  ->  Quick Actions  ->  Convert to ...

If the menu does not appear, open
  System Settings > Keyboard > Keyboard Shortcuts > Services > Files and Folders
and tick the "Convert to ..." entries.
DONE
