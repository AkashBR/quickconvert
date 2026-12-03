#!/bin/bash
# Removes every QuickConvert Quick Action and the CLI.
set -euo pipefail

SERVICES="$HOME/Library/Services"
removed=0

for wf in "$SERVICES"/Convert\ to\ *.workflow; do
  if [ -e "$wf" ]; then
    rm -rf "$wf"
    echo "  removed  $(basename "$wf")"
    removed=$((removed+1))
  fi
done

rm -f "$HOME/.local/bin/quickconvert"

/System/Library/CoreServices/pbs -flush 2>/dev/null || true
killall -u "$USER" Finder 2>/dev/null || true

echo "Removed $removed Quick Action(s). Your config at ~/.config/quickconvert.conf was left alone."
