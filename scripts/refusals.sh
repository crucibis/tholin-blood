#!/usr/bin/env bash
# Each line of cases.txt is a mistake that must not compile. Every one is added to a copy of the
# example by itself, and must be refused in bad.blood with the named code.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r "$root/examples/cutroom" "$tmp/cutroom"
cd "$tmp/cutroom"
export BLOOD_DB="$tmp/store"
blood check >"$tmp/out" 2>&1 || { cat "$tmp/out"; echo "the example itself doesn't compile"; exit 1; }
bad=app/bad.blood failed=0
while IFS='|' read -r name code body; do
  printf 'namespace cutroom\n\n%s\n' "$body" >"$bad"
  if blood check >"$tmp/out" 2>&1; then
    echo "NOT REFUSED: $name"; failed=1
  elif [ "$(grep -c '^\[.*rejected' "$tmp/out")" = 1 ] && grep '^\[.*rejected '"$code" "$tmp/out" | grep -q "$bad"; then
    echo "refused: $name ($code)"
  else
    echo "WRONG REASON: $name, expected $code"; cat "$tmp/out"; failed=1
  fi
done <refusals/cases.txt
exit $failed
