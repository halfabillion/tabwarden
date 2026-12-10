#!/usr/bin/env bash
# Live demo scenario against a deployed realm (gnodev or testnet).
# Owner key KEY opens + funds a vault, grants DELKEY a 2 GNOT/day tab that may
# pay only PAYEE, then DELKEY makes one allowed spend and two denied ones.
# Usage: REMOTE=... CHAINID=... KEYHOME=... PASSFILE=... DELKEY=... PAYEE=g1... ./scripts/scenario.sh
set -euo pipefail
: "${REMOTE:=127.0.0.1:26657}" "${CHAINID:=dev}" "${KEY:=tabwarden-deploy}"
: "${KEYHOME:?}" "${PASSFILE:?}" "${DELKEY:?}" "${PAYEE:?}"
RP=gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden
call() { local who=$1; shift
  gnokey maketx call -pkgpath "$RP" "$@" -gas-fee 1000000ugnot -gas-wanted 20000000 \
    -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" \
    -insecure-password-stdin "$who" < <(cat "$PASSFILE"; echo); sleep 6; }
DEL=$(gnokey list -home "$KEYHOME" | grep -o "$DELKEY (local) - addr: g1[a-z0-9]*" | awk '{print $NF}')
call "$KEY" -func OpenVault -args "Demo household"
ID=${VAULT_ID:-1}
call "$KEY" -func Deposit -args "$ID" -send 5000000ugnot
call "$KEY" -func SetTab -args "$ID" -args "$DEL" -args 2000000 -args 86400 -args 0
call "$KEY" -func AllowPayee -args "$ID" -args "$DEL" -args "$PAYEE"
call "$DELKEY" -func Spend -args "$ID" -args "$PAYEE" -args 1500000
call "$DELKEY" -func Spend -args "$ID" -args "$PAYEE" -args 4000000
call "$DELKEY" -func Spend -args "$ID" -args "$DEL" -args 100000
gnokey query vm/qrender -data "$RP:vault/$ID" -remote "$REMOTE"
