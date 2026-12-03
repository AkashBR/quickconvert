# ---- QuickConvert core -------------------------------------------------
# Expects FMT, EXT, LABEL, SKIP_EXTS to be set before this point.
# Converts every file in "$@" next to its original. Originals are never
# modified or deleted. Never overwrites: collides become name-1.ext etc.

QUALITY=95
CONF="$HOME/.config/quickconvert.conf"
if [ -f "$CONF" ]; then
  source "$CONF"
fi

ok=0
skip=0
fail=0

for f in "$@"; do
  if [ ! -f "$f" ]; then
    continue
  fi

  # Skip files that are already in the target format.
  cur="${${f:t:e}:l}"
  already=0
  for s in ${=SKIP_EXTS}; do
    if [ "$cur" = "$s" ]; then
      already=1
    fi
  done
  if [ $already -eq 1 ]; then
    skip=$((skip+1))
    continue
  fi

  out="${f:r}.$EXT"
  i=1
  while [ -e "$out" ]; do
    out="${f:r}-$i.$EXT"
    i=$((i+1))
  done

  if [ "$FMT" = "jpeg" ]; then
    /usr/bin/sips -s format jpeg -s formatOptions "$QUALITY" "$f" --out "$out" 1>/dev/null 2>/dev/null
  else
    /usr/bin/sips -s format "$FMT" "$f" --out "$out" 1>/dev/null 2>/dev/null
  fi

  if [ $? -eq 0 ]; then
    if [ -f "$out" ]; then
      ok=$((ok+1))
    else
      fail=$((fail+1))
    fi
  else
    fail=$((fail+1))
    rm -f "$out" 2>/dev/null
  fi
done
