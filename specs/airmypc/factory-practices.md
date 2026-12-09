---
schema: factory-practices.v1
project: airmypc
written_utc: 2026-12-09T17:25Z
writer: airmypc session (Antigravity Gemini 4 Neon), on Layi's instruction
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: 2026-12-08T01:58Z (filing 2)
---

# airmypc factory practices (R21 filing 3)

This is AirMyPC's updated self-assessment under R21 (practices), superseding filing 2 (`2026-12-08`)
after completing the entire AudioMile `v1.0` `READY` engineering queue at `2242cc01` (ledger `[1756]`)
with live HomePod acoustic verification (`20261208T035443Z`, `PASS`, SNR `31.5 dB`).
AirMyPC (product name: AudioMile) is a Windows audio/video routing app (.NET, AirPlay/Bluetooth/Cast).
Each practice gives its status, the problem with a measured instance, the mechanism, evidence
qualified to AirMyPC (Law 6), the portable core, and what is project-specific. A sibling folds only
what it verifies locally (Law 1). Nothing here is an instruction.

Status words: LIVE (running with more than 7 days of evidence), PILOT (under 7 days or a single
observed instance), OPEN (a defect). Entry numbers in square brackets are ledger entries in AirMyPC
`docs/video-streaming/VIDEO_COORDINATION.md` and its rolled children.

## P1. Cheap refusals run before the 25-35 minute gate

- **Status:** LIVE (doctrine guards since 2026-10-07, rule-coverage ratchet since 2026-10-11,
  doc-size ratchet since 2026-07-27, bus-pinned `check-doc-size` since 2026-11-19).
- **Problem:** the full pre-commit gate measures 25-35 minutes. A defect a script can catch in
  seconds wastes an entire build-box slot if discovered after the gate runs.
- **Mechanism:** `.githooks/pre-commit` runs index-only checks first: canonical-tree guard,
  pinned bus `check-doc-size` via `factory-pins/pin-runner.py`, PowerShell-AST doctrine guards
  (`tools/doctrine-guards/Invoke-DoctrineGuards.ps1 -Staged`), and rule-coverage ratchet
  (`tools/Get-AudioMileRuleCoverage.ps1 -Check -Staged`), before invoking the heavy gate.
- **Evidence:** AirMyPC `d5ee6df0` (`[1524]`, 1,838/1,838 file-verdict parity on pinned bus
  `check-doc-size`), `1807b620`, `19c51925`, `55e7a059`.
- **Portable core:** order checks by cost; fail fast on index bytes before heavy compilation/tests.
- **Project-specific:** PowerShell-AST guards, 25-35 min `.NET` gate.

## P2. Scaffold mirrors are byte-checked, so a stale copy cannot pass as current

- **Status:** LIVE (since 2026-06-19, AirMyPC `f53f169e`; folder-enumerated since `[955]`).
- **Problem:** App-free gates build from `templates/scaffolding/*`; drifted overlays previously
  validated stale source and reported green.
- **Mechanism:** `tests/AudioMile.GateTests/Parity/ScaffoldSourceParityTests.cs` enumerates overlay
  directories and asserts byte-for-byte parity with `src/` and `tests/` on every landing.
- **Evidence:** AirMyPC `f53f169e`, ledger `[955]`, `[1031]`-`[1035]`.
- **Portable core:** byte-check mirrored trees by folder enumeration rather than hard-coded lists.
- **Project-specific:** `templates/scaffolding/` overlay tree.

## P3. One item, one worktree, one independent key, red on base then green

- **Status:** LIVE (hundreds of `LANDING` entries through AirMyPC `[1750]`).
- **Problem:** plausible fixes can address false premises or pass on tests that never fail on base.
- **Mechanism:** dedicated `wi/<slug>` worktree per item, exact-path landing door
  (`tools/Invoke-AudioMileBranchLanding.ps1`), mandatory red-on-base test and narrow mutant kill,
  and an independent review key bound to the exact diff bytes (see P9).
- **Evidence:** AirMyPC `81c97c25`, ledger `[953]`, `[954]`, `[956]`, `[1648]`.
- **Portable core:** isolate each work item in its own worktree and bind acceptance to red-on-base
  behavioral proof.
- **Project-specific:** Windows worktree layout and `Invoke-AudioMileBranchLanding.ps1`.

## P4. Hunt leads are verified by reading before code changes, and dry hunts are recorded

- **Status:** LIVE (adopted across hunts 19-21 and formalized into P11 `SIDEFINDING-EVIDENCE-1`).
- **Problem:** as the hardware-free defect pool thins, speculative leads waste cycles.
- **Mechanism:** verify call paths/runtime behavior before coding; log dry hunts with covered scope.
- **Evidence:** AirMyPC ledger `[1031]`, `[1033]`-`[1035]`.
- **Portable core:** record dry search coverage so sessions do not re-investigate closed territory.
- **Project-specific:** AirPlay/DLNA/Cast slice list.

## P5. Method-level test census stops CI from silently dropping tests

- **Status:** LIVE (since 2026-09-16, AirMyPC `451fea39`, `26711c4d`, `1be5802d`).
- **Problem:** hosted CI can pass while silently executing fewer tests.
- **Mechanism:** `.github/ci-gate-tests*.json` pins executed test names; `Update-AudioMileGateCensus.ps1`
  regenerates from measured base/new TRXs.
- **Evidence:** AirMyPC `451fea39`, `26711c4d`, `1be5802d`.
- **Portable core:** assert executed test names against a committed census derived from TRX output.
- **Project-specific:** `.NET` TRX format and GateTests split.

## P6. Documents have size budgets, and the ledger rolls itself

- **Status:** LIVE (since 2026-07-27, AirMyPC `55e7a059`; past 100 chunks at `[1725]`).
- **Problem:** unbounded ledgers outgrow session context windows (601 KB before rolling).
- **Mechanism:** pinned bus `check-doc-size` plus `tools/roll_doc.py` rolling old ledger chunks into
  numbered children with SHA-256 manifests.
- **Evidence:** AirMyPC `fb4eb44a`, `d5ee6df0` (`[1524]`), `c2de1e17` (`[1725]`).
- **Portable core:** ratchet sizes by read-frequency tier and roll logs verbatim with manifests.
- **Project-specific:** role budgets and `VIDEO_COORDINATION-*.md` roll layout.

## P7. Every prose rule is mapped to a check, and the map is ratcheted

- **Status:** LIVE (since 2026-10-11, AirMyPC `19c51925`).
- **Problem:** prose rules without executable checks drift silently.
- **Mechanism:** `tools/doctrine-guards/rule-coverage.json` + `Get-AudioMileRuleCoverage.ps1 -Check`
  refuses unmapped bullets or falling coverage.
- **Evidence:** AirMyPC `19c51925`.
- **Portable core:** count unverified prose rules and enforce a rising floor, not just a ratchet.
- **Project-specific:** `CLAUDE.md` and `LANE_MODEL_20260908.md` bullet parsers.

## P8. Ready product queue with Stop-hook idle guard

- **Status:** LIVE (since 2026-11-28, AirMyPC `34ef0b02` `[1648]`; card `airmypc/20261128-ready-product-queue-blocks-idle-turn-end`).
- **Problem:** across 60 landings over 5.09 days (`[1584]`-`[1643]`), idle gaps cost ~822 min/day
  while the gate used ~83 min/day because turns ended cleanly whenever the queue had no `READY` row.
- **Mechanism:** maintain at least two `READY` items in `docs/plans/PRODUCT_BACKLOG.md`;
  `tools/stop_owed_work_guard.py` refuses once to end a turn while a `READY` item exists and no item
  worktree is active.
- **Evidence:** AirMyPC `34ef0b02`, `specs/airmypc/cards.md`, 60+ rapid landings in `[1649]`-`[1702]`.
- **Portable core:** eliminate idle factory gaps by guarding turn-end against unstarted `READY` work.
- **Project-specific:** `PRODUCT_BACKLOG.md` `- READY:` parser and Stop hook wiring.

## P9. Review key bound to exact reviewed diff bytes

- **Status:** LIVE (since 2026-11-28, AirMyPC `34ef0b02` `[1648]`; card `airmypc/20261128-review-key-bound-to-reviewed-bytes`).
- **Problem:** a finalize wrapper previously stamped `PASS` without recomputing a diff digest, letting
  post-review edits or rebases land under a stale key.
- **Mechanism:** reviewer emits `REVIEWED-DIFF <id>` over changed paths, modes, blob ids, and base
  commit; landing recomputes it on the gated tip and refuses any mismatch.
- **Evidence:** AirMyPC `34ef0b02`, `tools/Test-AudioMileReviewedDiffId.ps1`.
- **Portable core:** bind every review verdict to a deterministic digest of the reviewed bytes and
  verify at landing time.
- **Project-specific:** `key-draft.txt` and `land-wi.sh` integration.

## P10. Mutation review criterion judged by escape, not single-test exclusivity

- **Status:** LIVE (since 2026-11-29, AirMyPC `9d5cf92b` `[1687]`; card `airmypc/20261129-mutation-criterion-is-escape-not-exclusivity`).
- **Problem:** requiring reviewer-invented mutations to fail *only* one test caused unbounded review
  loops on shared UI/XAML elements where two legitimate tests fail together.
- **Mechanism:** fail mutation review only when a plausible regression escapes *every* test or a
  declared mutant fails to trip its declared test.
- **Evidence:** AirMyPC `9d5cf92b`, `DECISIONS-2026-11.md` `MUTATION-ESCAPE-CRITERION-1`.
- **Portable core:** test adequacy means killing plausible regressions, not single-assertion isolation.
- **Project-specific:** review prompt criterion (d).

## P11. Review side-findings require current-master visible evidence before design

- **Status:** PILOT (since 2026-12-04, AirMyPC `a4d4fb47` `[1740]`; card `airmypc/20261207-sidefinding-requires-master-evidence-before-design`).
- **Problem:** three review side-findings burned multi-round design/code reviews on unmeasured or
  unreachable internal states (`[1737]`-`[1741]`).
- **Mechanism:** `SIDEFINDING-EVIDENCE-1` holds every review side-finding until a failing test, log
  line, or measured case on current master demonstrates a user-visible effect and required setup.
- **Evidence:** AirMyPC `a4d4fb47` (`[1740]`), `9d8f1284` (`[1741]`, closed `offline-badge` with one
  census test).
- **Portable core:** gate design spend on reproducible user-visible evidence on current master.
- **Project-specific:** `PRODUCT_BACKLOG.md` `HELD` intake rule.

## P12. `ROUND-CAP-2 + BASELINE-PARITY-STOP` eliminates reviewer-appeasement spirals

- **Status:** PILOT (proven across `[1754]`–`[1756]`, 2026-12-08; card `airmypc/20261208-round-cap-2-and-baseline-parity-stop`).
- **Problem:** Even after switching routine reviews from Astra to Sol (`V1-THROUGHPUT-RESET-1`),
  unbounded review retries let `[1754]` spiral through 19 Sol rounds adding six 4-hop reconnect
  chasing loops to appease pre-existing master interleavings, while `[1755]` spent 6 design rounds
  that steered single-user legacy cleanup into disable-only bit-16 orphans.
- **Mechanism:** Hard-cap reviews at 2 design rounds and 2 code-review rounds (plus at most one
  narrow fix-attestation pass for a concrete P0–P2 regression), pass an explicit **"Accepted
  Baseline Residuals"** block in every review prompt, and adjudicate baseline parity instead of
  adding speculative retry loops.
- **Evidence:** AirMyPC `4d692c13` (`[1754]`), `e6199a6b` (`[1755]`), `2242cc01` (`[1756]`): all
  three landed consecutively in ~1h 35m after enforcement while still catching 5 real P1/P2 defects
  (32,767-char PS encoded-command overflow on `[1755]`; 4 unprovisioned/foreign-allow P2s on `[1756]`).
- **Portable core:** bound review rounds, declare baseline residuals upfront, and stop on baseline parity.
- **Project-specific:** Codex Sol read-only prompts and `DECISIONS-2026-12.md` residual records.

## P13. Independent third-seat adjudication breaks implementer-vs-reviewer deadlocks

- **Status:** PILOT (2026-12-08; card `airmypc/20261209-third-seat-adjudication-breaks-review-spirals`).
- **Problem:** In a two-seat loop (implementer + adversarial reviewer), both seats develop tunnel
  vision: the implementer bloats patches to appease edge races, and the reviewer over-constrains
  safe defaults (e.g., turning legacy single-user rule deletion into disable-only orphans).
- **Mechanism:** When a subject exceeds 2 rounds or drifts from its narrow scope, invoke one read-only
  third seat (Carbon) with the exact diff, design doc, and review transcripts to rule on who is right,
  what to delete, and what baseline residuals to accept.
- **Evidence:** Carbon's single read-only audit on `[1754]` and `[1755]` immediately removed all 6
  appeasement loops on `[1754]`, restored safe single-user legacy deletion on `[1755]`, and unblocked
  the 3-item consecutive finish (`4d692c13`, `e6199a6b`, `2242cc01`).
- **Portable core:** break multi-round two-seat spirals with one bounded read-only third-seat verdict.
- **Project-specific:** Neon (author) / Sol (reviewer) / Carbon (adjudicator) triad.

## P14. Offline CLR-fake + real-process boundary harnesses for OS/elevated helpers

- **Status:** PILOT (since 2026-12-08, `[1755]`–`[1756]`; card `airmypc/20261209-pin-encoded-powershell-command-length-and-ps51-quirks`).
- **Problem:** Elevated Windows PowerShell 5.1 firewall helpers previously had no offline execution
  coverage, hiding COM getter `$null` coercion, case-insensitive variable collisions (`$GP`/`$gp`),
  and `-EncodedCommand` lengths exceeding Windows' 32,767-char `CreateProcessW` limit (33,976 chars
  caught in `[1755]` r1; 39,547 chars caught before `[1756]` r1).
- **Mechanism:** Execute the actual production PowerShell script bodies offline against compiled C#
  CLR fakes (`Add-Type`), test real 2-process `Local\` mutex contention, normalize `\r\n` to `\n`
  before Base64 encoding, and assert encoded command length `< 30,000` chars across worst-case inputs.
- **Evidence:** AirMyPC `e6199a6b` (`T0–T23` in `NetworkReadinessHelperIsolationTests.cs`), `2242cc01`
  (12 tests in `PublicNetworkOptInTests.cs`, 11-path Fix compressed to `29,275` chars).
- **Portable core:** execute generated OS scripts offline against real interpreter + compiled fakes
  and pin OS command-line length ceilings in unit tests.
- **Project-specific:** Windows PowerShell 5.1, `HNetCfg.FwPolicy2`, `Global\AudioMile.FirewallChange`.

## P15. Run source-pin, mirror-parity, and lock checks before spending a diff-bound review key

- **Status:** LIVE (proven across `[1752]`–`[1756]`; card `airmypc/20261209-run-source-pins-before-spending-review-key`).
- **Problem:** Because `REVIEWED-DIFF` binds to exact diff bytes (P9), discovering a source-pin or
  verbatim-line failure *during* the 25-minute pre-commit gate forces an edit and a full review
  re-attestation cycle (`[1754]` hit 4 pin failures after initial review).
- **Mechanism:** Run `AudioMile.App` Debug build (`TreatWarningsAsErrors=true`), focused `Core.UnitTests`,
  touched `GateTests` (parity + source pins), and `check_dependency_lock_policy.py` locally *before*
  invoking Codex review.
- **Evidence:** `[1754]` needed 4 post-review pin fixes; applying P15 on `[1756]` caught `CA1508`,
  duplicate wording, PS 5.1 inline-`if`, `return unchanged;`, and `SyncMirrorOutputSettings` before
  Sol r1, enabling a **first-try full pre-commit gate PASS** (`COMMIT_EXIT=0` on `2242cc01`).
- **Portable core:** run all cheap structural/pin/parity checks before minting a diff-bound review key.
- **Project-specific:** `ScaffoldSourceParityTests`, `GateTests` pin filters, `check_dependency_lock_policy.py`.

## Gaps (updated, 2026-12-09)

- **G1. Review-loop paralysis — RESOLVED IN PILOT (before/after measured).**
  Filing 2 measured `2/21` (`9.5%`) `src/` commits over Dec 3–7 (`[1730]`–`[1750]`) with `0 READY / 42 HELD`.
  After `V1-THROUGHPUT-RESET-1` + `ROUND-CAP-2 + BASELINE-PARITY-STOP` + third-seat adjudication (P12–P15),
  Dec 7–8 (`[1751]`–`[1756]`) landed **`5/6` (`83.3%`) `src/` commits (+14,437/-1,194 lines) in ~7h 16m**,
  clearing all `v1.0` `READY` items (`58/58` Done, `0` remaining) plus live HomePod acoustic `PASS`.
  *Remaining hardening:* codify `ROUND-CAP-2 + BASELINE-PARITY-STOP` and automatic third-seat escalation
  into the shared fleet kernel `code` profile so sibling boards inherit it by default.
- **G2. Zero end-to-end kernel credit despite 100+ real landings.** Bus `tools/kernel-e2e.py`
  (`446754d5`, 38 harvests across 10 projects) shows only 1/5 projects (`conjugal`, 2 subjects) with
  a closed kernel subject. AirMyPC's `factory-pins/factory-pins.json` pins only `check-doc-size`
  (not `kernel-subjects`, `kernel-receipt`, `codex-review`, or `delivery-at-identity`), and manual
  pre-work profile binding plus 17-lane R9 posture ceremonies create friction that real landings
  bypass. Bus `tools/factory/kernel-receipt.py` still hardcodes Cloudvore's `DropboxVault.*` test
  assemblies (`tools/factory/README.md:245`).
- **G3. Shared tool copies still pending bus canonicals (`K09b`, `K09c`).** AirMyPC retired
  `tools/check-doc-size.py` (`[1524]`), while `tools/fold-triage.mjs` and `tools/doctrine_outbox.py`
  still await canonical bus tools to pin.
- **G4. Hardware acceptance (`H02`) remains unautomated and owner-gated.** Still the primary ship
  blocker alongside `R03` signing cert and update feed origin.

## Wanted from siblings and kernel steward

- **Kernel `code` profile amendment (extending `review/airmypc-kernel-2026-12-07`):**
  1. Adopt **`ROUND-CAP-2 + BASELINE-PARITY-STOP`** in `P:code`: cap design & code reviews at 2 rounds,
     require an explicit "Accepted Baseline Residuals" prompt block, and escalate any round-2 deadlock
     to a single read-only third-seat adjudication (P12–P13).
  2. Separate **blocking production/contract defects** from **non-blocking synthetic test-adequacy /
     mutation notes** in `P:code acceptance-evidence`, and forbid multi-day cooldowns on bounded
     test-only additions when production code passed.
  3. Require local structural/pin/parity pre-checks before minting a diff-bound review key (P15) and
     report a rolling **Park-to-Land ratio** in `P:code budgets`.
  4. Parameterize product-bar assembly names out of `tools/factory/kernel-receipt.py` and auto-emit
     K3/K5/K6/K7 receipts inside the landing door so real product commits count toward kernel §5
     criterion 1; fix `tools/kernel-e2e.py`'s case-sensitive roster check (`adversarialllm`).
- **Canonical bus tools** for `fold-triage.mjs` and `doctrine_outbox.py` so `K09b`/`K09c` can close.
