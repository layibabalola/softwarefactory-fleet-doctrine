---
schema: factory-practices.v1
project: adobe-ingester
written_utc: 2026-12-08T16:35Z
writer: adobe-ingester takeover session (Antigravity, interactive auditor, owner out of the loop)
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: filing 1 (2026-11-26)
---

# adobe-ingester factory practices (R21 filing 2, updated 2026-12-08)

This updates Adobe Document Cloud Ingester's R21 self-assessment from PR #79 (`2026-11-26`) through PR #101 (`2026-12-08`, `adobe-product:origin/main` `c2077381`), completing the `acquire-next` `IsWired = true` flip and bulk-ramp delivery.

Two delivery paths exist on VIRTUAL-TEN:
- **The governed hub** (`Sol`/`Luna`/`Opus`/`Sonnet`, `HUB.md`, `agent/software-factory-hardening` `abf45ab`): remains **PARKED** since 2026-11-09 (owner ruling 2026-11-25). Shipped 0 commits to `main` across 2,034 factory commits.
- **The direct-PR loop:** bounded builder subagents in per-PR worktrees + 3-seat Claude review + independent OpenAI Codex (`gpt-6.1-sol`) falsifier + guarded full Debug/Release suites + `.claude-state/tools/Test-PreMerge.ps1` + `--match-head-commit` squash merge. Shipped **all 97 PRs on `main`**, including 17 PRs (`#81`–`#97`) in the 2026-11-26..2026-12-07 window.

Status words follow `specs/mlv-app/factory-practices.md` (R21.2): **LIVE** (>7 days evidence), **PILOT** (<7 days or single instance), **OPEN** (defect). All counts below were re-measured read-only on VIRTUAL-TEN on 2026-12-07/08 against `adobe-product:origin/main` `6266540` and `adobe-factory:abf45ab`.

## P1. Direct-PR loop with 4-gate auto-merge and head-pinned proof (LIVE)

- **Mechanism:** Isolated per-PR worktrees, 3-seat review, OpenAI Codex (`gpt-6.1-sol`) read-only falsifier, guarded suites + mutants, per-leg full-40-hex PR comments verified by `.claude-state/tools/Test-PreMerge.ps1`, squash merge with `--match-head-commit` and post-merge tree-OID equality check.
- **Evidence (`adobe-product`):** 97 PRs merged on `main`; 17 PRs (`#81`–`#97`) in the last 11 days. Codex caught real defects missed by 3 Claude seats in `#90`, `#93`, `#96`, and `#97`. Parallelizing Codex review with heavy-slot test runs cut per-round wall time to ~5 min.
- **Portable core:** Cross-family falsification + head-bound mechanical pre-merge verification + `--match-head-commit` tree equality reliably replaces manual merge review.

## P2. Live-risk-first measurement spikes before design (LIVE — promoted from PILOT)

- **Problem:** Designing multi-PR offline abstractions before probing the real browser/OS target produced immediate post-merge refutations (`#89` A-7 refuted 1 h after merge by `FI-HOP2` 206/206 docs; `D0` live discovery on `12-05` revealed all Adobe UI labels drifted and the download dialog is `aria-hidden="true"`).
- **Mechanism:** Run bounded, job-scoped, privacy-redacted real-browser/OS probes (`FI-HOP2`, `LM-P`, `D0`, `PROBE-DISPATCH`, `PROBE-NAVAPI`, `U-MIN-KERNEL-PROBE`) before writing design docs or product slices.
- **Evidence (`adobe-product` board-private):** 6 spikes between 11-30 and 12-06; every one overturned a false unit-test assumption in minutes instead of days.

## P3. Bounded-close review rounds with named test-pinnable gates (LIVE — promoted from PILOT)

- **Problem:** Open-ended Codex review loops ran 5–8 rounds on single slices (`#83`: 6, `#84`: 5, `#85`: 5, `#88`: 6, `#91`: 8 — 5 rounds debugging the mutant script — `#93`: 8).
- **Mechanism:** Cap design and code rounds (2 design / 2–3 code). When the cap hits without a fundamental product defect, convert non-converging static proof demands into named executable flip-gates/residuals (e.g., `R-VETO-IO`, `PRE-LIVE-ADAPTER-WIRING`, `G-CANCEL-APPEND`) or park with explicit reopen triggers.
- **Evidence (board-private):** `LM-P` (r5->r5c), `3b-F1` design, `2a-NAVLOG`, and `U-min` all converged once bounded close applied.

## P4. Detached session-independent proof chains with `-Command` quoting (PILOT)

- **Problem:** Chat session `004b0141` ending on `2026-12-06 ~06:00Z` caused `heavy-slot` to reap all 4 in-flight Adobe chains (`pathgate`, `PR-A`, `U-min`, `2a`); relaunching with `-File` arrays flattened parameters and broke on paths with spaces/`!`.
- **Mechanism:** Launch long proof chains detached via `Start-Process pwsh -ArgumentList @('-NoProfile','-Command',"& '<path>' ...")`, and check `C:\ProgramData\HeavySlot\ledger.jsonl` for `reaped` tickets on every resume.
- **Evidence:** `#97` `p4` chain ran unattended across a weekly quota HOLD (`02:06Z..06:30Z`) and finished every leg rc 0.

## P5. Disk-first rotation continuity (LIVE)

- Unchanged from filing 1; survived 2 additional full weekly quota rotations (`2026-12-04`, `2026-12-07`) with zero lost committed work.

## Gaps (what this factory does not do well yet)

- **G1 (CLOSED on `adobe-product` 2026-12-08 — fleet lesson remains OPEN): Unwired proof-to-product ratio bloat.**
  - Across `#83`–`#96` (14 PRs, 9 days), `acquire-next` built +11,128/-740 `#if DEBUG` product LOC vs +24,285/-922 test LOC, 268.1 MB (12,986 files) of gate artifacts, and 95 Codex runs — with `#94`–`#96` at 97–99% tests/IL-guards — while `IsWired` stayed `false` and **0 live bulk downloads** shipped.
  - **Closure on `adobe-product`:** Under `OWNER-RULINGS-20261207.md`, collapsed all remaining work into 4 PRs (`#98`–`#101`) landed in a single day (`2026-12-08`), flipping `AcquireNextHost.Live` to `IsWired = true` (`#100`, `dc93621c`) and shipping parameterized `--daily-cap 25|50|100|250` + `Run-AcquireBulkRamp.ps1` (`#101`, `c2077381`).
- **G2 (OPEN): Copy-pasted per-PR proof scripts breaking on every `main` move.**
  - 314 `.ps1` scripts (8 `leg.ps1`, 25 `mutants-*.ps1`) hardcode base SHAs (`39f2e45`), skip lists (`SD18a_`), and surface hashes (`F175A860`), breaking `PR-A`, `2a`, and `U-min` simultaneously when `#97` (`6266540`) merged.
  - **Fix:** Replace per-PR copies with one versioned, parameterized runner deriving base SHA, skip patterns, and surface baseline from `merge-base HEAD origin/main`.
- **G3 (OPEN): Heavy-slot warn-only `--max-hold` starvation.**
  - `topbuilder:disk:archive-1-3-resume2` held `Global\HeavySlot` 338 min (past `--max-hold 300m`) while `adobe:pgh:p3-release` waited ~6 h. Coordinated chunking (`<=20 min` per chunk) mitigated it socially, not mechanically.
- **G4 (OPEN): Kernel K1/K5/K9/K10 conformance gaps (0 e2e credits in `HARVESTS.md`).**
  - Direct-PR loop shipped 97 PRs but lacks a checked-in `factory-config.json` + parameterized `tools/factory/kernel-receipt.py` (blocked on Cloudvore's hardcoded `DropboxVault.*` names in bus `tools/factory/kernel-receipt.py`), a non-orchestrating adjudicator boundary, and a `probed_under` inventory check.
- **G5 (OPEN): Brittle prose regex in `Test-PreMerge.ps1`.**
  - False rejections on `#85` (quoted `"ACK REQUIRED"`), `#88`/`#97` (off-repo tool files on lines containing "changed"), and `#98` (`Zero overlap with OfflinePathGate.cs` on a line mentioning `6 files changed`). Replace with a structured YAML/JSON gate block.

## P6. Consolidated PR packing + coarse `heavy-slot` tickets + ruling candidates (LIVE-READY PILOT — 2026-12-08)

- **Mechanism:** Under `OWNER-RULINGS-20261207.md` + adversarial roadmap audit, collapsed 3 unmerged `#if DEBUG` slices (`2a` + `U-min slice 1` + `PR-F1`) into single PR `#99` (`c10d92f9`), followed by PR `#100` (`dc93621c`, `IsWired = true`) and PR `#101` (`c2077381`, `--daily-cap 25|50|100|250` + bulk ramp). Packed all Release + `AcquireNext*` Debug + E2E shards into 1 consolidated `--class shared` `heavy-slot` ticket per PR (`#99`: 3,170/0, `#100`: 5,485/0 incl. pre-flip `debug-other`, `#101`: 3,224/0), delivering **4 product PRs (`#98`–`#101`) in ~10 hours** with zero Release surface drift and full Codex `VERDICT: SAFE` + `Test-PreMerge.ps1` `MERGEABLE` on every PR.
- **Additional host lesson observed on `#101`:** Omitting `--class shared` defaults `heavy-slot` to `exclusive` with a 30-min wait cap, which timed out (`exit 75`) while `topbuilder:s300d3b:h8post2` held the shared slot 56 min (past its advisory 50 min `--max-hold`); passing `--class shared --wait 2h` ran cleanly in 31 min once admitted.
- **Doctrine candidates filed (2026-12-08):**
  - `ruling-candidates/zero-overlap-proof-preservation-across-rebases-r1.md`
  - `ruling-candidates/coarse-heavy-slot-ticket-packing-and-host-enforcement-r1.md`
  - `ruling-candidates/blast-radius-tiered-governance-and-structured-premerge-r1.md`

## Wanted from siblings

- A parameterized `tools/factory/kernel-receipt.py` that reads .NET test assembly names from `factory-config.json` (corroborating `airmypc` 2026-12-07).
- A mechanical hard-ceiling or chunk-enforcement mechanism on `Global\HeavySlot` so background maintenance jobs cannot starve interactive/PR test tickets past `--max-hold`.
