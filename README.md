# Tabwarden

**Money you can hand over without handing over the keys.**

Tabwarden is a delegated-spending vault on Gno.land. An owner funds a vault and gives each delegate (a person, an app or a bot) a *tab*: a spend cap per period, an expiry and an allow-list of payees. The realm enforces those limits on-chain, logs every spend attempt, **including every denial and its reason**, and lets the owner freeze the vault in one call. Everything is readable in gnoweb.

> Status (11 Dec 2026, UK): **live on the Onyx testnet (`onyx-1`)**, with the demo scenario run on-chain. Core realm and policy package built and tested.

## Live on Onyx (`onyx-1`)

| What | Link |
|---|---|
| Realm (gnoweb) | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden |
| Vault #1, the demo | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden:vault/1 |
| Vault #1 log | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden:vault/1/log |

Transactions (all `success=true`, checked against the Onyx RPC):

| Step | Tx hash | Block |
|---|---|---|
| Deploy `tabpolicy` | `CZKwWwhmHpzOHZHB1Z3LlKC1piENdg96dKgezxurxfw=` | 1762531 |
| Deploy `tabwarden` | `Yvjcdu1zCWmdPmS4dx9C5n2kw+sR/bzHtdbMrpaCEIE=` | 1762535 |
| Fund delegate (2 GNOT) | `zPGqdoJv0d7YIY/JEyDoJvp9L8mR/48mgWh1VBwLkjc=` | 1762538 |
| `OpenVault("Demo household")` | `ljWSvfZc9592EZOneAcNLAq5atsMl2XoSgw5G8cf65Q=` | 1762552 |
| `Deposit` 5 GNOT | `c5pMsRwp0U2m/c4n/vbdYtPWFD+KRMLwf8JN6NceRvA=` | 1762555 |
| `SetTab` 2 GNOT per day | `LGs/x4rrtjDyMGeDifOueEbT81IfK0QXFGPsEQfWXUM=` | 1762558 |
| `AllowPayee` grocer | `9p4g4sKh/AzQ8grq8C3TNyqdCgPA7uA7VJtadLOVypA=` | 1762561 |
| Delegate `Spend` 1.5 GNOT → **ok** | `nkRcwebXA/pAjiybdnvxWwgeqF5xijRLpCrLO2ARJ28=` | 1762564 |
| Top up delegate (3 GNOT) | `gzkz0j9HmhKB7HHSZ/hrfz2abwND4W8gE809g4kSPb8=` | 1762572 |
| Delegate `Spend` 4 GNOT → **over_period_cap** | `0cS4WDMvq5wyA9dzFxA8ipK3TbCJBWpT++XQXfpNRok=` | 1762575 |
| Delegate `Spend` 0.1 GNOT to self → **payee_not_allowed** | `Qd2s5IAdVqI6Cpt+efLrFftMP4+2Y1dQ6Q4uC6p2GxE=` | 1762578 |

On-chain result: the allowed payee received exactly 1.5 GNOT; vault #1 kept 3.5 of the 5 GNOT deposited; the vault page lists 1 allowed and 2 denied attempts, each denial with its reason, and the cap meter reads 75% used (1.5 of 2 GNOT).

## Layout

| Path | What |
|---|---|
| `p/tabpolicy` | Pure decision engine: `Policy`, fixed `Window`, `Check` (ordered reasons), `Apply`, `Roll`. No state, no coins. |
| `r/tabwarden` | The realm: vaults, tabs, allow-lists, freeze, spend log, `Render`. |
| `r/tabwarden/filetests` | End-to-end stories (demo scenario, owner-only, drain attempt) with golden output. |
| `scripts/deploy.sh` | `addpkg` both packages under the deploy key's namespace. |
| `scripts/scenario.sh` | Live demo: open, fund, grant, one allowed and two denied spends, render. |

Deployed paths (namespace = deploy address):

- `gno.land/p/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabpolicy`
- `gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden`

## How it works

```
owner ──OpenVault──▶ vault #N ◀──Deposit (-send ugnot)── anyone
  │                    │
  ├─SetTab(delegate, capPerPeriod, periodSeconds, expiresAt)
  ├─AllowPayee / RemovePayee / RevokeTab
  ├─Freeze / Unfreeze
  └─Withdraw (also while frozen)

delegate ──Spend(vault, to, amount)──▶ tabpolicy.Check ──▶ "ok"  → coins sent, logged
                                                      └─▶ reason → nothing sent, logged
```

`Spend` checks, in this order, and the first failing rule is the recorded reason:

1. `frozen`: the owner froze the vault
2. `expired`: the tab's expiry has passed (inclusive)
3. `payee_not_allowed`: `to` is not on this delegate's allow-list (an empty list pays no one)
4. `over_period_cap`: the spend would exceed what is left of this period's cap
5. `insufficient_vault_funds`: the vault cannot cover it

### Design decisions

- **Denials are data, not panics.** A panic reverts the whole transaction, which would also erase the log entry. So `Spend` *returns* `"ok"` or the reason, and the attempt is stored and emitted as a `Spend` event either way. Only malformed calls (unknown vault, caller without a tab, amount ≤ 0, paying the realm itself) panic.
- **Fixed windows.** A period starts when the tab is granted and repeats every `periodSeconds`. State is two integers per tab. The known trade-off: a delegate can spend a full cap at the end of one window and another at the start of the next.
- **Editing a cap does not reset usage.** Lowering the cap keeps what was spent this period; only changing the period length starts a fresh window.
- **Per-vault accounting.** All vaults share the realm's bank balance, so each vault keeps its own `balance`. Tests check that accounted balances always move exactly with the realm's bank balance.
- **Deposits only from direct user calls** (`IsUserCall`), because only then does `OriginSend` describe coins that really arrived (the same guard the Gno team uses in `r/demo/defi/atomicswap`).
- **Bounded storage and render cost:** at most 20 tabs per vault, 20 payees per tab, the last 50 attempts kept per vault (counters keep the full totals); names are restricted to letters, digits, spaces, `-` and `_`, so nothing user-supplied can inject Markdown.

## Use it

From gnoweb, open the realm page and use the forms (with a wallet such as Adena), or from the CLI:

```bash
RP=gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden
# owner
gnokey maketx call -pkgpath $RP -func OpenVault -args "Household" ... OWNER
gnokey maketx call -pkgpath $RP -func Deposit -args 1 -send 5000000ugnot ... OWNER
gnokey maketx call -pkgpath $RP -func SetTab -args 1 -args <delegate> -args 2000000 -args 86400 -args 0 ... OWNER
gnokey maketx call -pkgpath $RP -func AllowPayee -args 1 -args <delegate> -args <payee> ... OWNER
# delegate
gnokey maketx call -pkgpath $RP -func Spend -args 1 -args <payee> -args 1500000 ... DELEGATE
# read
gnokey query vm/qrender -data "$RP:vault/1"
```

Pages: `:` (home), `:vault/<id>` (status, cap meter per tab, recent attempts, spend form), `:vault/<id>/log` (last 50 attempts).

## Tests

One command runs the format check, lint and all tests (gno v1.8.1):

```bash
export GNOROOT=<gno v1.8.1 checkout>   # and put the v1.8.1 gno binary on PATH
./scripts/check.sh                     # gno fmt -diff, gno lint, gno test for both packages
```

Or per package:

```bash
cd p/tabpolicy && gno test -v .   # 7 tests, incl. a 2,000-step seeded invariant run
cd r/tabwarden && gno test -v .   # 19 unit tests + 3 filetests
```

Covered: owner-only access on every admin call; input validation; allowed, capped, off-list, frozen, expired and underfunded spends; period rollover; cap edits; revoke; vault isolation; storage limits; log roll-off; phantom-deposit rejection from a code realm; render output; and the accounting invariant.

Earlier local rehearsal (gnodev, v1.8.1): both packages deployed with `scripts/deploy.sh` (realm addpkg ≈ 63M gas, 34 KB storage), then `scripts/scenario.sh` produced one `ok`, one `over_period_cap` and one `payee_not_allowed`; the payee received exactly 1.5 GNOT and the vault kept 3.5 GNOT.

## Costs and limitations (measured on Onyx)

- **The delegate pays for every attempt, including denied ones.** A denied spend is recorded (that is the point of the audit log), and on Onyx the caller pays the storage deposit for the new log entry. Measured per `Spend` tx on 10 Dec 2026:

  | Spend | Storage delta | Storage fee | Total tx cost (with 1 GNOT gas fee) |
  |---|---|---|---|
  | 1.5 GNOT → ok | 1,197 bytes | 119,700 ugnot (0.1197 GNOT) | 1,119,700 ugnot |
  | 4 GNOT → over_period_cap | 901 bytes | 90,100 ugnot (0.0901 GNOT) | 1,090,100 ugnot |
  | 0.1 GNOT → payee_not_allowed | 903 bytes | 90,300 ugnot (0.0903 GNOT) | 1,090,300 ugnot |

  So a delegate should hold about **1.1–1.2 GNOT per spend attempt** with our scripts' flat `-gas-fee 1000000ugnot`; the storage part alone is about 0.09–0.12 GNOT. The gas fee is set generously in the scripts and could be lowered (a spend uses about 7–8M gas). Our first live scenario run ran out of delegate funds before the denied spends for exactly this reason and was topped up (tx `gzkz0j9HmhKB7HHSZ/hrfz2abwND4W8gE809g4kSPb8=`).
- **Log growth is capped** (last 50 attempts per vault), but each new entry still costs a deposit until roll-off; a spammy delegate burns its own GNOT, not the vault's.
- **Testnet only.** Deployed on Onyx (`onyx-1`); nothing on mainnet. Native GNOT (`ugnot`) only; no GRC20 tabs yet.
- **No session-key awareness yet:** v1.8.1 has first-party session keys with their own spend limits; Tabwarden adds per-payee allow-lists, rolling caps, freeze and a public log on top, but does not read `GetSessionInfo()` yet.
- Not audited. Unit, filetest and invariant tests only.

## Not in this version

Guardian M-of-N approvals, escalation of over-limit requests, per-payee caps, cooldowns, session-key awareness and a richer form UI are planned but not built. Tabwarden today is the core: caps, allow-lists, expiry, freeze and an honest log.

## Credits

Uses the Gno standard examples `p/nt/avl`, `p/nt/ufmt`, `p/nt/svg`, `p/nt/uassert`, `p/nt/urequire` and `p/nt/testutils`.

## Licence

MIT. See `LICENSE`.
