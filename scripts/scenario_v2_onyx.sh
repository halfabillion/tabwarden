#!/usr/bin/env bash
# Demo scenario on tabwarden_v2 (Onyx): fund delegate, open "Demo household", deposit 5 GNOT,
# tab 2 GNOT/day for the delegate, allow PAYEE, then delegate: ok spend 1.5, over-cap 4, off-list 0.1.
# Each tx is separated by a pause; output is the raw gnokey results (tx hashes, heights).
set -euo pipefail
: "${REMOTE:=https://rpc.onyx.testnets.gno.land:443}" "${CHAINID:=onyx-1}" "${KEY:=tabwarden-deploy}" "${DELKEY:=rehearsal-delegate}"
: "${KEYHOME:?}" "${PASSFILE:?}" "${PAYEE:?}"
RP=gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v2
DEL=g1tggdpgmv7m2lwv07vxkr2x8nnrvadp2q4zx8ku
tx() { local who=$1; shift
  gnokey maketx "$@" -gas-fee 1000000ugnot -gas-wanted "${GW:-20000000}"     -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME"     -insecure-password-stdin "$who" < <(cat "$PASSFILE"; echo) 2>&1 | grep -v 'Enter password'; sleep 6; }
call() { local who=$1; shift; tx "$who" call -pkgpath "$RP" "$@"; }
echo "### fund delegate 5 GNOT"; tx "$KEY" send -to "$DEL" -send 5000000ugnot
echo "### OpenVault"; call "$KEY" -func OpenVault -args "Demo household"
ID=${VAULT_ID:-1}
echo "### Deposit 5 GNOT"; call "$KEY" -func Deposit -args "$ID" -send 5000000ugnot
echo "### SetTab 2 GNOT/day"; call "$KEY" -func SetTab -args "$ID" -args "$DEL" -args 2000000 -args 86400 -args 0
echo "### AllowPayee"; call "$KEY" -func AllowPayee -args "$ID" -args "$DEL" -args "$PAYEE"
echo "### Spend 1.5 (expect ok)"; call "$DELKEY" -func Spend -args "$ID" -args "$PAYEE" -args 1500000
echo "### Spend 4 (expect over_period_cap)"; call "$DELKEY" -func Spend -args "$ID" -args "$PAYEE" -args 4000000
echo "### Spend 0.1 to self (expect payee_not_allowed)"; call "$DELKEY" -func Spend -args "$ID" -args "$DEL" -args 100000
echo "### render home"; gnokey query vm/qrender -data "$RP:" -remote "$REMOTE"
echo "### render vault"; gnokey query vm/qrender -data "$RP:vault/$ID" -remote "$REMOTE"
