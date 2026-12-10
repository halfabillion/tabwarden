#!/usr/bin/env bash
# Deploy tabpolicy + tabwarden under the deploy key's namespace.
# Usage: REMOTE=https://rpc.onyx.testnets.gno.land:443 CHAINID=onyx-1 ./scripts/deploy.sh
# Needs: KEYHOME (gnokey home holding key KEY), PASSFILE (passphrase file).
# Never prints key material.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${REMOTE:=127.0.0.1:26657}" "${CHAINID:=dev}" "${KEY:=tabwarden-deploy}"
: "${KEYHOME:?set KEYHOME}" "${PASSFILE:?set PASSFILE}"
ADDR=g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd
tx() { gnokey maketx "$@" -gas-fee 1000000ugnot -gas-wanted "${GAS:-100000000}" \
  -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" \
  -insecure-password-stdin "$KEY" < <(cat "$PASSFILE"; echo); }
[ "${SKIP_P:-0}" = 1 ] || tx addpkg -pkgdir p/tabpolicy -pkgpath "gno.land/p/$ADDR/tabpolicy" -max-deposit 30000000ugnot
sleep 8
tx addpkg -pkgdir r/tabwarden -pkgpath "gno.land/r/$ADDR/tabwarden" -max-deposit 60000000ugnot
