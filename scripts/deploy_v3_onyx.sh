#!/usr/bin/env bash
# Copy of deploy_v2_onyx.sh for the design-notes realm tabwarden_v3.
# Deploy the polished-UI realm tabwarden_v3 to Onyx. Reuses the tabpolicy already deployed on Onyx.
# Usage: KEYHOME=... PASSFILE=... ./scripts/deploy_v2_onyx.sh   (never prints key material)
set -euo pipefail
cd "$(dirname "$0")/.."
: "${REMOTE:=https://rpc.onyx.testnets.gno.land:443}" "${CHAINID:=onyx-1}" "${KEY:=tabwarden-deploy}"
: "${KEYHOME:?set KEYHOME}" "${PASSFILE:?set PASSFILE}"
ADDR=g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd
gnokey maketx addpkg -pkgdir r/tabwarden_v3 -pkgpath "gno.land/r/$ADDR/tabwarden_v3" -max-deposit 60000000ugnot \
  -gas-fee 1000000ugnot -gas-wanted 100000000 -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" \
  -insecure-password-stdin "$KEY" < <(cat "$PASSFILE"; echo)
