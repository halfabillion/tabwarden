#!/usr/bin/env bash
# Continuation of scenario.sh: the two denied delegate spends (over cap, off-list payee).
# Split out because the delegate key paid storage fees on each tx and ran out after the allowed spend.
set -euo pipefail
: "${REMOTE:=https://rpc.onyx.testnets.gno.land:443}" "${CHAINID:=onyx-1}" "${DELKEY:=rehearsal-delegate}"
: "${KEYHOME:?}" "${PASSFILE:?}" "${PAYEE:?}" "${ID:=1}"
RP=gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden
call() { gnokey maketx call -pkgpath "$RP" "$@" -gas-fee 1000000ugnot -gas-wanted 20000000 \
    -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" \
    -insecure-password-stdin "$DELKEY" < <(cat "$PASSFILE"; echo); sleep 6; }
DEL=$(gnokey list -home "$KEYHOME" | grep -o "$DELKEY (local) - addr: g1[a-z0-9]*" | awk '{print $NF}')
call -func Spend -args "$ID" -args "$PAYEE" -args 4000000
call -func Spend -args "$ID" -args "$DEL" -args 100000
gnokey query vm/qrender -data "$RP:vault/$ID" -remote "$REMOTE"
