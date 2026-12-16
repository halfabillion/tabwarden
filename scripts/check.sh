#!/usr/bin/env bash
# Tabwarden check: format, lint and test every package with the gno v1.8.1 toolchain.
# Usage: GNOROOT=<gno v1.8.1 checkout> PATH=<dir with gno v1.8.1>:$PATH ./scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PKGS=(p/tabpolicy r/tabwarden r/tabwarden_v2 r/tabwarden_v3)

command -v gno >/dev/null || { echo "gno not found on PATH (need v1.8.1)"; exit 1; }
: "${GNOROOT:?set GNOROOT to a gno v1.8.1 source checkout}"
echo "== gno: $(gno version 2>/dev/null || echo unknown)"
echo "== GNOROOT: $GNOROOT"

echo "== gno fmt (check)"
diff_out=$(gno fmt -diff "${PKGS[@]/%//...}" 2>&1 || true)
if [ -n "$diff_out" ]; then echo "$diff_out"; echo "FAIL: gno fmt found unformatted files"; exit 1; fi
echo "ok: fmt clean"

for p in "${PKGS[@]}"; do
  echo "== gno lint $p"
  (cd "$p" && gno lint .)
  echo "ok: lint $p"
done

for p in "${PKGS[@]}"; do
  echo "== gno test $p"
  (cd "$p" && gno test -v .)
done

echo "== ALL CHECKS PASSED"
