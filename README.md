![Tabwarden: money you can hand over without handing over the keys.](docs/tabwarden-readme-hero-1600x800.png)

# Tabwarden

**Money you can hand over without handing over the keys.**

A delegated-spending vault for Gno.land: give a person, an app or a bot a spending *tab* with a cap per period, an expiry and a payee allow-list, and get a public on-chain log of every attempt, **including every denial with its reason code**.

**Why Tabwarden**

- **Caps enforced on-chain.** Each delegate gets a spend cap per fixed period, an optional expiry and an allow-list of payees; an empty allow-list pays no one.
- **Denials are recorded, not reverted.** `Spend` returns `ok` or a reason code (`over_period_cap`, `payee_not_allowed`, `frozen`, `expired`, `insufficient_vault_funds`) and logs the attempt either way.
- **Owner stays in control.** Only the owner withdraws; one `Freeze` call stops every delegate.
- **Readable in gnoweb.** Vault directory, status tables, per-delegate SVG cap meters and spend-log tables.
- **Tested.** `scripts/check.sh` runs fmt, lint and tests for the policy package, the realm and the polished-UI realms.

| | |
|---|---|
| Live Onyx demo (polished UI, design notes applied) | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v3 · [vault #1 "Demo household"](https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v3:vault/1) with `ok`, `over_period_cap` and `payee_not_allowed` in the log |
| Earlier Onyx realms | polished UI v2: https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v2 · original: https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden (10 Dec 2026, unchanged) |
| Mainnet (`gnoland-1`) | `gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden`: deployed 16 Dec, awaiting package-approver enablement |
| Demo video | https://youtu.be/ehES-KXtiP0 |
| DoraHacks BUIDL | https://dorahacks.io/build/54221 |

> Status (16 Dec 2026, UK): the original realm and the polished-UI `tabwarden_v2` and `tabwarden_v3` realms are **live on the Onyx testnet (`onyx-1`)**, each with the demo scenario run on-chain. The mainnet deployment is submitted on-chain but **inert until a package approver enables it**.

## Gno.land mainnet (`gnoland-1`)

| What | Value |
|---|---|
| Realm path | `gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden` |
| Package path | `gno.land/p/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabpolicy` |
| Realm page | https://gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden (returns 404 until the realm is enabled) |
| Deploy `tabpolicy` | [`DHtW40vRBJFe2phMeND1Z+GxueG7BRp8OAhyfbfP7/o=`](https://gnoscan.io/transactions/details?chainId=gnoland-1&txhash=DHtW40vRBJFe2phMeND1Z%2BGxueG7BRp8OAhyfbfP7%2Fo%3D), block 2324278 |
| Deploy `tabwarden` | [`sJrn2Oc35EM/d+h+lo7jKgTiwWc3LIrWFvb3ZtuVfl4=`](https://gnoscan.io/transactions/details?chainId=gnoland-1&txhash=sJrn2Oc35EM%2Fd%2Bh%2Blo7jKgTiwWc3LIrWFvb3ZtuVfl4%3D), block 2324281 |

Both `addpkg` transactions succeeded on `gnoland-1` on 16 Dec 2026 (checked against the mainnet RPC and the GnoScan indexer). Mainnet runs `code_submission_policy = inert`: a newly submitted package is stored but not executed until an address in `pkg_approvers` enables it. As of 16 Dec 2026 both packages report `status: inert`, `reason: waiting for a package approver to enable it`, so the realm is **not callable or viewable yet**. Mainnet runs this 16 Dec version of the realm (`r/tabwarden`).

## Polished UI realm `tabwarden_v2` (source: `r/tabwarden_v2`)

`r/tabwarden_v2` is the same vault logic as `r/tabwarden` with a redesigned `Render()`: a title and tagline, a "How it works" section, a status table on the home page (vault, owner, balance, delegates, period cap, spent this period, status), per-vault status and allowance tables, cap meters, and a spend log table with allowed/denied results and reason codes, plus breadcrumb links between pages. Its render output is covered by updated tests and the golden filetest.

It was deployed to Onyx on 16 Dec 2026 as a new realm, reusing the `tabpolicy` already live on Onyx. Onyx uses the `inert` submission policy, so the realm waited briefly for a package approver and was then enabled. The demo scenario was run on it at about 11:04 UK:

| What | Link |
|---|---|
| Realm (gnoweb) | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v2 |
| Vault #1 "Demo household" | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v2:vault/1 |
| Vault #1 log | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v2:vault/1/log |

| Step | Tx hash | Block |
|---|---|---|
| Deploy `tabwarden_v2` | [`rTEbCFs5+TY6pcHh2Q2gWn2IXzYGpKecN3An6XIRnug=`](https://gnoscan.io/transactions/details?chainId=onyx-1&txhash=rTEbCFs5%2BTY6pcHh2Q2gWn2IXzYGpKecN3An6XIRnug%3D) | 1899504 |
| Fund delegate (5 GNOT) | `L2d8QywJrkva801+5SwlKtMY8UooqvcTfzHoofDFwww=` | 1899548 |
| `OpenVault("Demo household")` | `sjwdIQ/XPFsubz7OEynagZMRbhm3E15NUxR+AzGpZoA=` | 1899551 |
| `Deposit` 5 GNOT | `IkltYtuJjX2PfHZjFHA3vL27PRq3/CqlmsjBtNYgdIM=` | 1899554 |
| `SetTab` 2 GNOT per day | `mTZJxca5xcB2q3kURDKpCY9vi/7j/fRrvFqOxwcIVUw=` | 1899557 |
| `AllowPayee` grocer | `Qi7OMg5QFOwVkDwheQ6RxyuvUYuGVOBw4rDXAk0a+xs=` | 1899560 |
| Delegate `Spend` 1.5 GNOT → **ok** | `bK7Kj5EcRE63vXU2UZJXn4A1UFqki/8yaMO0A29BNxg=` | 1899563 |
| Delegate `Spend` 4 GNOT → **over_period_cap** | `kZmQvuAPYYj74MLRR/xSi9AJW5S6QhIrjvlYkk8AWHY=` | 1899566 |
| Delegate `Spend` 0.1 GNOT to self → **payee_not_allowed** | `khtqsxbXyEUdOGJ6LoXRpANLx06qvAzLwGTO60l9IUI=` | 1899569 |

On-chain result: vault #1 holds 3.5 of the 5 GNOT deposited; the spend log shows 1 allowed and 2 denied attempts with their reason codes, and the cap meter reads 75% used (1.5 of 2 GNOT).

![tabwarden_v2 home page on Onyx](docs/onyx-v2-home.png)

![tabwarden_v2 vault #1 on Onyx](docs/onyx-v2-vault1.png)

`r/tabwarden_v3` refines that UI to the design notes: a bold tagline and a small summary table on the home page, a compact status table with the full owner address, one block per delegate with its SVG meter above a compact allowance table, `allowed · ok` / **DENIED · reason** results in the spend log, breadcrumb footers, ugnot hints, and owner action forms (Deposit, SetTab, AllowPayee, Freeze/Unfreeze, Withdraw). It was deployed to Onyx on 16 Dec 2026, enabled by a package approver, and the demo scenario was run on it at about 11:09 UK:

| What | Link |
|---|---|
| Realm (gnoweb) | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v3 |
| Vault #1 "Demo household" | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v3:vault/1 |
| Vault #1 log | https://onyx.testnets.gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden_v3:vault/1/log |

| Step | Tx hash | Block |
|---|---|---|
| Deploy `tabwarden_v3` | [`6IX3QzDA9PTfmjd9DXYu36xjE+6eh26yZYBZ00zN1VE=`](https://gnoscan.io/transactions/details?chainId=onyx-1&txhash=6IX3QzDA9PTfmjd9DXYu36xjE%2B6eh26yZYBZ00zN1VE%3D) | 1899611 |
| Fund delegate (5 GNOT) | `oNsLF/+ktzo0nbrLhcgIALSZldHc3uYaGgdBnJxQMpg=` | 1899631 |
| `OpenVault("Demo household")` | `TV679JEgJSrp3STajUsTlv+MhOOiMxVeh43Eqs6hW98=` | 1899634 |
| `Deposit` 5 GNOT | `K61jTm40NOCKQyF81lB1rCbB10th7I8OAmMmk1qLDp4=` | 1899637 |
| `SetTab` 2 GNOT per day | `1VNfoZhgpByuVCiBvCZ8X19aeRHKDbEKXs8sBY6T+00=` | 1899640 |
| `AllowPayee` grocer | `fiAZzvdXWcx3yJVWGpJ6ppORoyzE1Yc1w2vLGZc7Pj8=` | 1899643 |
| Delegate `Spend` 1.5 GNOT → **ok** | `6mF0hvYXp2h9qaIs3PoXlwrmZHNqgXrZdXHOPnv1T5s=` | 1899645 |
| Delegate `Spend` 4 GNOT → **over_period_cap** | `8E5lYch/TcvVNz4A3sEprFXa5NrBJaMVXB81JFUAWGg=` | 1899648 |
| Delegate `Spend` 0.1 GNOT to self → **payee_not_allowed** | `F3hjH/wNzymGLRR4103IFOceSmJLJfqax685G2j7Gtk=` | 1899651 |

On-chain result: vault #1 holds 3.5 of the 5 GNOT deposited; the spend log shows `allowed · ok`, **DENIED · over_period_cap** and **DENIED · payee_not_allowed**, and the cap meter reads 75% used (1.5 of 2 GNOT).

![tabwarden_v3 home page on Onyx](docs/onyx-v3-home.png)

![tabwarden_v3 vault #1 on Onyx](docs/onyx-v3-vault1.png)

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
| `r/tabwarden_v2` | Same logic with the polished `Render()` (live on Onyx as `tabwarden_v2`). Mainnet runs the 16 Dec version, `r/tabwarden`. |
| `r/tabwarden_v3` | `tabwarden_v2` UI refined to the design notes (live on Onyx as `tabwarden_v3`). |
| `docs/` | README hero image, architecture diagram and Onyx screenshots. |
| `r/tabwarden/filetests` | End-to-end stories (demo scenario, owner-only, drain attempt) with golden output. |
| `scripts/deploy.sh` | `addpkg` both packages under the deploy key's namespace. |
| `scripts/deploy_v2_onyx.sh`, `scripts/scenario_v2_onyx.sh` | Deploy `tabwarden_v2` to Onyx and run the demo scenario on it. |
| `scripts/deploy_v3_onyx.sh`, `scripts/scenario_v3_onyx.sh` | Same for `tabwarden_v3`. |
| `scripts/scenario.sh` | Live demo: open, fund, grant, one allowed and two denied spends, render. |

Deployed paths (namespace = deploy address):

- `gno.land/p/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabpolicy`
- `gno.land/r/g1ve42ahwh36n0qstazyu6sjqrmalvgm0rla6nsd/tabwarden`

## How it works

![Tabwarden architecture](docs/tabwarden-architecture.svg)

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
./scripts/check.sh                     # gno fmt -diff, gno lint, gno test for all three packages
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
- **Mainnet pending enablement.** Submitted to Gno.land mainnet (`gnoland-1`) on 16 Dec 2026, awaiting package-approver enablement (see above). Native GNOT (`ugnot`) only; no GRC20 tabs yet.
- **No session-key awareness yet:** v1.8.1 has first-party session keys with their own spend limits; Tabwarden adds per-payee allow-lists, rolling caps, freeze and a public log on top, but does not read `GetSessionInfo()` yet.
- Not audited. Unit, filetest and invariant tests only.

## Not in this version

Guardian M-of-N approvals, escalation of over-limit requests, per-payee caps, cooldowns, session-key awareness and a richer form UI are planned but not built. Tabwarden today is the core: caps, allow-lists, expiry, freeze and an honest log.

## Credits

Uses the Gno standard examples `p/nt/avl`, `p/nt/ufmt`, `p/nt/svg`, `p/nt/uassert`, `p/nt/urequire` and `p/nt/testutils`.

## Licence

MIT. See `LICENSE`.
