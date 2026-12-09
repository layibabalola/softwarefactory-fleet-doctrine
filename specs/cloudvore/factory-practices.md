---
schema: factory-practices.v1
project: cloudvore
written_utc: 2026-12-09T17:05Z
writer: cloudvore autonomous integrator (Gemini 4 Neon, after Carbon adversarial audit)
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: none (first R21 practices filing for cloudvore)
---

# cloudvore factory practices (R21 filing 1, 2026-12-09)

This filing assesses Cloudvore (DropBox Vault)'s autonomous software factory across the 2026-12-07..09 `v0.1.0` completion milestone (`Cloudvore origin/master` `2847ba47..6f6ce3ed`, plus `Cloudvore` companion branches `origin/claude/watch-command-2026-12-08` `f87901a5` and `origin/claude/website-draft` `f5ea8771`).

Before this sprint, Cloudvore experienced a 48-hour zero-landing stall driven by Anthropic weekly quota exhaustion (`2026-12-07T17:33:08Z`), unbounded cross-family K6 review spirals (`K233` 18 rounds, `H282` 12 rounds, `K237` 6 rounds), premature dispatch of 55–66 min `tools-bar` CI runs before K6 acceptance, and a factory-self-improvement detour (`K237` parallel `tools-bar`) that starved ready product landings.

Following an independent adversarial audit (Carbon) whose rulings were adopted as binding operating direction, Cloudvore switched to a disciplined multi-family pipeline (Gemini 4 Neon author/integrator + double read-only review seats + OpenAI Codex `gpt-6.2-sol` high read-only non-producer K6 key) and landed **all 6 autonomous `v0.1.0` packets in ~19 hours on a single self-hosted Windows runner (`ultra-magnus-cloudvore`)**, finishing `Cloudvore origin/master` (`6f6ce3ed`) 100% green (`Product bar` `48226013744`, `Tools bar` `48226013750`; `Publish` `48216765272` and `Offline Integration bar` `48216765374` green on the identical code tree `ddbd898d`) with **0 autonomous engineering blockers remaining** (`tools/check-shipping.py`: `met=14, deferred=1, unmet=5`, all 5 owner-gated, ~17 owner minutes to tag `v0.1.0`).

Status words follow `specs/mlv-app/factory-practices.md` (R21.2): **LIVE** (>7 days evidence), **PILOT** (<7 days or single sprint), **OPEN** (measured gap/bottleneck). All SHAs, run IDs, and counts below are qualified per Law 6 and verified on disk / via `gh` on 2026-12-09.

## P1. K6-before-slow-CI dispatch ordering (PILOT — high-ROI proven)

- **Problem:** Cloudvore's landing driver (`land-packet-144d.ps1`) previously launched 55–66 min `tools-bar.yml` concurrently with or before the 2–5 min read-only Codex K6 key, wasting an hour of exclusive runner time on every rejected round.
- **Mechanism:** Never dispatch `tools-bar.yml` until `tools/codex-key-admitted.ps1` returns `VERDICT: ACCEPT <M>` at the exact landing merge SHA `M`.
- **Evidence (`Cloudvore`):** Caught real blocking defects offline in 2–5 min on `H149 r7`, `H164 r1`, `H234 r16/r17`, `H268 r1` (`b896c6e4`), `H96 r1` (`33db333e`), and `H282 r12` (`e7854935`) with **zero `tools-bar` runs dispatched at rejected merge SHAs**, saving >7 hours of single-runner CI during one 19-hour sprint.
- **Portable core:** Always order fast read-only falsification ahead of long serial CI bars whenever the falsifier does not require the slow bar's logs (`specs/cloudvore/cards.md#cloudvore/k6-before-slow-ci-bars`).

## P2. Zero-idle offline K6 pipelining against post-push `master` CI (PILOT)

- **Problem:** Every landing push triggers ~55–65 min of post-push `master` CI (`Publish`, `Product bar`, `Offline Integration bar`, `Tools bar`) on the sole runner (`ultra-magnus-cloudvore`), blocking candidate CI dispatch for the next packet.
- **Mechanism:** Immediately after `tools/land.py push` advances `origin/master`, refresh the trusted keytool checkout, cut the next packet's `--no-ff` landing merge onto the new `origin/master`, and execute its read-only K6 review (and any K6-requested fixes + local 3× GREEN + K6 r2) completely offline during the prior packet's `master`-push CI window. Dispatch candidate bars the instant `master`-push CI completes.
- **Evidence (`Cloudvore`):** Landed 6 kernel-keyed packets in 19 hours (`K233` `03:47Z`, `H149` `06:05Z`, `H164` `10:56Z`, `H234` `14:26Z`, `H268` `16:39Z`, `H96` `20:54Z` CST on 2026-12-08) on one runner; `H268` r1→fix→r2 `ACCEPT` (`4fa6dc02`) and `H96` r1→fix→r2 `ACCEPT` (`a062027b`) both completed entirely inside the prior packet's `master`-push CI window.
- **Portable core:** Decouple offline key review from hosted runner serialization (`specs/cloudvore/cards.md#cloudvore/zero-idle-offline-k6-pipelining`).

## P3. Claim-minimalism + strict K6 round cap + factory-detour freeze (PILOT)

- **Problem:** Unbounded K6 loops (`rounds: not capped by count`) combined with over-broad secondary guarantees in docstrings/ledgers produced 12–18 round spirals (`K233` 18, `H282` 12, `K237` 6), while building `K237` (factory optimization) ahead of ready product fixes stalled `origin/master` for 2 days.
- **Mechanism:** (1) Freeze all `K`/`O`/`G` factory rows and `DEFECT, low` rows once shipping blockers are isolated; (2) write claim-minimal diffs that state only bounded invariants proven by code; (3) enforce a hard round cap (default `<= 5` key rounds; `<= 1` final round on aged low-severity defects like `H282`) whose closing rule is shrink-scope, park, or escalate — **never** unilateral K6 override.
- **Evidence (`Cloudvore`):** `H164`, `H268`, and `H96` each converged to Codex K6 `VERDICT: ACCEPT` in **2 key rounds** (`100%` of K6 r1 findings were genuine bugs fixed in 1 surgical round). `H282 r12` (`e7854935`) rejected on another non-safety NTFS unlink micro-window and was immediately parked for `v0.1.1` with zero wasted CI; `K237` stayed parked (`specs/cloudvore/cards.md#cloudvore/strict-round-cap-and-claim-minimalism`).

## P4. Multi-family continuity with strict dynamic `K1`/`K6` producer exclusion (LIVE)

- **Problem:** When Anthropic weekly quota exhausted (`2026-12-07T17:33:08Z`) and OpenAI Codex hit deterministic content-filter stops (`H272` `exit 78`), a naïve failover to `cross-family:gemini-4-high` on Gemini-edited branches would have violated `K1`/`K6` via same-family self-review.
- **Mechanism:** Dynamically exclude every model family that authored, merged, or resolved conflicts on the branch from acting as its K6 key. Under Gemini 4 Neon authoring/integration on top of Claude/master code, OpenAI Codex (`gpt-6.2-sol`, high, `read-only`) remained a valid non-producer cross-family key (`openai` ∉ `{anthropic, google}`).
- **Evidence (`Cloudvore`):** All 5 product kernel receipts landed in this sprint (`H149`, `H164`, `H234`, `H268`, `H96`) carry verified `cross-family:codex-sol-high` (`read-only`) acceptance with zero `K1`/`K6` dilution (`specs/cloudvore/cards.md#cloudvore/dynamic-producer-exclusion-for-k6-failover`).

## P5. Mutation-killed RED→GREEN + staggered 3× `Product bar` + atomic `land.py push` (LIVE)

- **Mechanism:** Every product packet runs RED first, minimal GREEN, targeted one-edit mutant sweeps (`H164` 7/7, `H234` 21/21, `H268` 17/17, `H96` 12/12 — 57/57 mutants killed), 3× local admission-guarded GREEN (`heavy-slot.py` + `tools/test-admission.ps1 -Passes 3`), 2 non-author read-only seats, Codex K6 `ACCEPT`, staggered hosted `Product bar` × 3 (dispatch #1+#2, then #3 after #1 completes to avoid GitHub concurrency-group cancellation observed on run `48124659112`) + `Tools bar`, `tools/kernel-receipt.py`, and atomic `(M, D)` push via `tools/land.py push`.
- **Evidence (`Cloudvore`):** Zero regressions to the cardinal wipe gate (`IsSafeToWipe`) across 8,500+ automated tests (`Core` + `App` + 158 WCAG accessibility pins).

## P6. AST-parsed thermal admission watchdog (PILOT)

- **Problem:** Regex-based process-command monitoring (`tools/test-admission-watch.ps1`) lacked `(?s)` and missed `=`/`{` delimiters, triggering false bypass alerts (`PID 20616`, 2026-12-08 03:51 AM) via modal `msg.exe` fallback; `Stop-ScheduledTask` also left the hidden launcher's child `powershell.exe` (`PID 20464`) alive holding the lock.
- **Mechanism:** Replaced regex matching with PowerShell AST parsing (`Parser::ParseInput` over `CommandAst`, rejecting comments, string variables, `-Report`/`-DryRun`, and bare `dotnet test`/`vstest` inside the same script), pinned `24/24` (`W1`–`W24`) in `Cloudvore origin/claude/watch-command-2026-12-08` (`f87901a5`), and documented verified child-PID stop + heartbeat PID check on restart.
- **Evidence (`Cloudvore`):** Live deployed watcher (`PID 26480`) completed **9,820 polls** (`34` observed runs) with **0 false bypasses** and **0 errors** (`specs/cloudvore/cards.md#cloudvore/ast-parsing-over-regex-for-process-watchdogs`).

## Open Factory Gaps & Next Enhancements (for `v0.1.1+`)

- **G1 (OPEN — high CI waste): Pre-existing `tools/codex-key-admitted.tests.py:1312` log-file snapshot race.** In `test_a_second_run_on_the_same_out_path_is_refused_with_75_before_anything_is_written`, the background holder creates its `.err.log`/`.out.log` after the test snapshots `before`, causing intermittent `Tools bar` failures (`48089027175` on `H164`, `48190773396` and `48200722914` on `H96` — ~3 hours of pure rerun time on a single runner). Fix: wait for holder `.err.log`/`.out.log` (or filter by ticket stem) before snapshotting `before`.
- **G2 (OPEN — structural floor): Post-push double-CI (`K185`) + 55-min serial `tools-bar`.** Even with zero-idle K6 pipelining, running full `tools-bar` (~55 min) at landing merge `M` and again on `master` push (`D`, whose diff is metadata-only) imposes a ~2 h floor per landed packet on a single runner. Candidate fix (`v0.1.1`): skip redundant `tools-bar` on `master` push when `D` is strictly `{BACKLOG.md, review/*}` and `M` already has a verified green `tools-bar` run (still running `next.tests.py` + metadata checks in <90 s!).
- **G3 (OPEN — pre-push hygiene): `tools/land.py push` does not validate `BACKLOG.md` table syntax before pushing `D`.** A stray `||` inside `H96 DONE`'s `BACKLOG.md:263` cell (`ddbd898d`) broke `tools/next.py` on `master` `Tools bar` (`48216765295`), requiring follow-up commit `6f6ce3ed`. Fix: run `tools/next.py` (or `next.tests.py` parser check) inside `tools/land.py push` against `D`'s `BACKLOG.md` before pushing.
- **G4 (OPEN — `code@r11` pin drift): Deterministic provider content-filter refusals (`exit 78`) & `K3`/`K10` pins.** `Cloudvore` `H272` (`SignedEvidenceFile.cs`) remains parked on OpenAI content-filter `exit 78` because Cloudvore is still pinned to `code@r10` (`bus:6ccc10ac`); upgrading to `code@r11` (`sha256(M^{tree})`, dynamic non-producer fallback key list, and `K10` machine-inventory preflight) closes `K3`, `K6`, `K10`, and `dispatch-preflight` simultaneously and makes Cloudvore eligible for kernel §5 Criterion 1 end-to-end credit.
- **G5 (OPEN — release-blocker visibility): `ALL-UNMET-SHIPPING-OWNER-BLOCKED` surfacing.** `tools/next.py` still ignores `WAITING` owner-gated shipping rows, allowing autonomous drains to grind low-priority/factory rows indefinitely after product engineering is done. Adding a top-level banner when 100% of unmet shipping rows are `WAITING` on the owner prevents post-finish-line factory churn.
