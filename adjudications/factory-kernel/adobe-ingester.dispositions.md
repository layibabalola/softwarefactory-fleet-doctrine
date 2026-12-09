filing_blob: a12bde6ce28857c602b5eebe4bd02b403f962f4b
filing_ref:  origin/review/adobe-ingester-kernel-2026-12-07
spec_commit: 1d7ad58fd2e94afa56b72acaf1388b1416a6f4c0
harvested_by: conjugal (interim kernel steward), 2026-12-09, automated harvest run 20261209T204157Z-ca1c2fe5
arbiter: gpt-6-astra (high, read-only) · consolidator: claude-fable-5 · lint: claude-opus-5-5 + gpt-6.1-sol (high, read-only) · orchestrator: claude-opus-5-5

# Dispositions for adobe-ingester's filing of 2026-12-07 (window 2026-11-26T09:33Z .. 2026-12-07T07:15Z; declared kernel r5 / code@r11), adjudicated against specs/fleet-factory-kernel.md r5 (unchanged), profiles/code.md r11 (amended to r12 by this harvest)

**Supersedes this file's ruling on blob `b186075d6514493309548f0448bc43f5463dccd7`** (run 20261126T034953Z-a940765d,
spec commit `792b9ed0`; dispositions commit `196b495f`, 2026-11-26), which stands in bus history at that dispositions
commit. None of its 24 `§` dispositions or its 6 `HEADER:` lines is withdrawn, and every route it left open stays
open: this ruling supersedes that ruling's blob coverage, not its unresolved conditions or routes. There is no
intermediate unharvested copy. The filing declares kernel r5 / code@r11, the texts current when it was filed and the
texts it is assessed against.

Bus-side facts were VERIFIED by the arbiter: bus HEAD `dbfc9fc53dea048c9230d9df0aede101f1ca1865`; this filing's blob
equal to the blob on its review ref; the predecessor copy matching the prior dispositions' blob binding;
`f3a56ea6229d0d8b0fd7410f5a564686960c4092` an ancestor of HEAD, with its commit stat, README diff and implementation
diff confirming configurable product-bar assembly names and case-insensitive membership matching; and the ledger
baseline (38 rows; FIT 211 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 125), which the arbiter reduced independently
from `HARVESTS.md` because Python was unavailable to it, so it claims no successful `kernel-e2e.py` run. Adobe
repository measurements, receipts, execution and delivery claims are ATTRIBUTED, not independently reproduced, and are
adjudicated as attributed evidence. Installation, configuration and successful use of the `f3a56ea6` tooling in the
filer's repository are unverified.

26 `§` lines: 12 clause findings (11 ADOPTED · 0 ADOPTED-CONDITIONAL · 1 REJECTED · 0 ROUTED), 11 profile findings (8
ADOPTED · 3 ADOPTED-CONDITIONAL · 0 REJECTED · 0 ROUTED) and 3 Untested readings (0 ADOPTED · 0 ADOPTED-CONDITIONAL ·
0 REJECTED · 3 ROUTED) — 19 ADOPTED · 3 ADOPTED-CONDITIONAL · 1 REJECTED · 3 ROUTED in all — plus 3 `HEADER:` lines (2
ADOPTED · 0 ADOPTED-CONDITIONAL · 1 REJECTED · 0 ROUTED). Verdict census as filed (INSTANCE-FAILURE excluded per
kernel §5): **FIT 12 · FRICTION 7 · BREAK 0 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 4.** As ruled: **FIT
12 · FRICTION 6 · BREAK 0 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 5.** Clauses as ruled: 7 FIT (K2, K3,
K4, K6, K7, K8, K11) · 1 FRICTION (K12) · 0 BREAK · 0 N/A · 0 UNEXERCISED · 4 INSTANCE-FAILURE (K1, K5, K9, K10).
Profile as ruled: 5 FIT (subject-identity, artifact-store, determinism-class, human-gates, claims) · 5 FRICTION
(acceptance-evidence, independent-key, resource-terminals, delivery-target, budgets) · 0 BREAK · 0 N/A · 0 UNEXERCISED
· 1 INSTANCE-FAILURE (dispatch-preflight). One reclassification by this ruling: K5 FRICTION → INSTANCE-FAILURE
(missing pre-work declarations are noncompliance, not costly compliance; a tracked pinned default can stand as the
declaration only if retained evidence shows it applied to the subject before work began, and selecting it at landing
is impermissible). The cadence failure embedded in the K12 line stays health evidence and is not a second K12 census
row. "ADOPTED" on a FIT, UNEXERCISED or INSTANCE-FAILURE line records the stated evidence scope; it does not certify
complete conformance. Repeated instance-map and subject-table observations are answered with their corresponding
findings and are not counted again. Untested readings and headers are outside the census.

Rule: kernel §5, not the owner-bench rule. **What changed: the kernel is unchanged at r5, 2,867 words (cap 3,500);
`code.md` moves r11 → r12 in this harvest, changing only the revision marker and four cells — Acceptance evidence
(K5), Independent key (K6), Resource terminals (K5) and Budgets — for 1,227 → 1,356 words.** The §5 reason: all six
filings of this harvest run one profile, `code`, so their convergent FRICTION is code-profile FRICTION and amends the
profile; no qualifying BREAK and no two-profile FRICTION establishes a kernel amendment. INSTANCE-FAILURE lines count
toward health, never toward conformance or a text change, and UNEXERCISED lines are not evidence about their clause.
This filing contributed to three of the four cells. Its `P:code independent-key` FRICTION (open-ended review rounds)
joins agent-bridge, airmypc, cloudvore and mlv-app in the finite-contract and finite-budget wording of Acceptance
evidence, and its runner-debugging and mutation-grading evidence corroborates the airmypc and agent-bridge finding on
synthetic findings and test apparatus (Acceptance evidence and Resource terminals). Its K12 and `P:code budgets`
FRICTION are part of the convergent delivery-share finding (Budgets, and Budgets only: kernel K12 is unchanged); its
wired-behaviour distinction wins over counting any source-path change as delivered capability. No fixed two- or
three-round cap is adopted, and the 80% / seven-day threshold, flag age and churn ratios stay Adobe-conditional. Its
acceptance-evidence, resource-terminals and delivery-target FRICTION lines are singular and adopted conditionally for
their benches, with no text. The K5 line, now INSTANCE-FAILURE, cannot supply a text-change basis.

Criterion 1: closed end-to-end subjects credited from this filing: 0. Why: pre-work declarations are absent, and the
disclosed production/adjudication overlap and pre-dispatch evidence gaps remain. The 17 reported product PRs remain
real activity. Unresolved BREAKs: 0 submitted or established.

Line format: `§<id> "<anchor>" | <DISPOSITION> | <reason>`. Anchors are verbatim quotes of the filing.

## Findings

§K1 "producer-orchestration and acceptance were not separated" | ADOPTED | Retain disclosed INSTANCE-FAILURE for production/adjudication overlap. Mechanical merging or spawning builders alone would not establish that overlap; no universal non-orchestrating-adjudicator requirement is added.
§K2 "Each project keeps one register" | ADOPTED | FIT limited to attributed authority boundaries and decisions. Multiple owner notes must resolve to one authoritative, reachable register.
§K3 "verified post-merge tree OID equality" | ADOPTED | FIT for the attributed identity-equality observation; complete aggregate identity and observer-release evidence remain separate requirements.
§K4 "Work is complete only on positive evidence" | ADOPTED | FIT for refused missing/invalid test evidence and the reported dirty-lock refusals.
§K5 "manual per-subject pre-work profile headers were omitted" | REJECTED(FRICTION classification; reclassify INSTANCE-FAILURE) | Missing declarations are noncompliance, not costly compliance. Prospective standing defaults may satisfy existing K5; landing-time selection cannot. Bus assembly parameterization is now verified fixed.
§K6 "Every acceptance includes a key" | ADOPTED | FIT for attributed Claude-production/OpenAI-key separation; no complete acceptance claim follows.
§K7 "Acceptance and delivery are separate states." | ADOPTED | FIT for the reported gated squash path and acceptance-to-delivery delay.
§K8 "detached `#97` `p4` proof legs continued" | ADOPTED | FIT for continued non-inference work and subsequent account resumption.
§K9 "git-excluded and machine-local" | ADOPTED | INSTANCE-FAILURE. Same-host continuity does not demonstrate recovery from the project tree and bus alone.
§K10 "no probe-derived machine inventory file" | ADOPTED | INSTANCE-FAILURE. Merge-time account alignment does not replace pre-provider inventory and parity evidence.
§K11 "this filing computes R9 posture" | ADOPTED | FIT within attributed disclosure practices. Header provenance defects below remain outside that limited positive observation.
§K12 "Without a required wired-delivery-share observable" | ADOPTED | Retain FRICTION and adopt delivery-share reporting in code Budgets only. The embedded cadence failure remains health evidence, not a second census row.

§P:code subject-identity "candidate head tree OID == post-squash" | ADOPTED | FIT for the attributed equality link, without pre-work acceptance or closure credit.
§P:code artifact-store "0 build artifacts were committed." | ADOPTED | FIT for the reported source/build-output separation.
§P:code determinism-class "explicitly recorded, kept in named failure folders" | ADOPTED | FIT for disclosed retained failures and bounded reruns; ensure every flaky test is declared individually.
§P:code acceptance-evidence "Deferring live measurement spikes" | ADOPTED-CONDITIONAL(adobe live-surface and runner bench) | Retain FRICTION. Adopt live-risk-first sequencing and one versioned parameterized runner locally; derived bases and skip sets must remain pinned contract inputs, not silently change between rounds.
§P:code independent-key "Open-ended Codex rounds consumed" | ADOPTED | Retain FRICTION. Adopt finite budgets and production-relevant mutation grading through the merged cells. No fixed two-/three-round cap or waiver of required evidence is adopted.
§P:code resource-terminals "Two severe host-resource failures" | ADOPTED-CONDITIONAL(adobe detached-launcher and host-lock bench) | Retain FRICTION. Adopt session-independent supervision and safe bounded lock holds locally; preserve claims, stopped bytes and receipts before release.
§P:code delivery-target "prose regex heuristics repeatedly caused false rejections" | ADOPTED-CONDITIONAL(adobe structured-gate bench) | Retain FRICTION. Adopt structured gate validation locally while preserving all downstream checks. The separate assembly-name defect is bus-remedied, not a profile-text defect.
§P:code human-gates "strictly held as human gates" | ADOPTED | FIT for the reported authentication, elevation and policy boundaries.
§P:code budgets "zero user-facing bulk capability shipped" | ADOPTED | Retain FRICTION. Adopt user-facing delivery-share reporting. Flag age and churn ratios remain Adobe-conditional; the 80%/seven-day threshold is not generalized.
§P:code claims "tickets naming PID and label" | ADOPTED | FIT scoped to reported worktree/ticket ownership; those observations do not alone certify complete lease or observer-release semantics.
§P:code dispatch-preflight "before each builder/Codex dispatch" | ADOPTED | INSTANCE-FAILURE for missing dispatch-bound register, inventory and account evidence.

## Untested

§Untested-1 "end-to-end credit after wiring" | ROUTED(adobe prospective kernel-receipt bench) | Bus parameterization exists. Demonstrate local configuration, pre-work declaration, role separation and a qualifying delivered receipt.
§Untested-2 "Live end-to-end `acquire-next` bulk delivery" | ROUTED(adobe live acquire-next bench) | Exercise the authorized wired path and remaining gates; offline slices establish no live bulk-delivery credit.
§Untested-3 "Governed hub lanes" | ROUTED(adobe governed-hub bench) | Remain untested while owner-parked. This ruling grants no restart authority.

## Header

HEADER: providers | REJECTED(subject provenance substituted for filing lanes) | The named subject reviewers do not establish sentinel-complete filing lanes. Record none evidenced unless filing-specific receipts are supplied.
HEADER: posture | ADOPTED | Retain attributed zero-role PARTIAL/NO-CROSS-FAMILY-VALIDATION; it supplies no filing cross-family assurance.
HEADER: K12 mixed verdict | ADOPTED | Preserve cadence INSTANCE-FAILURE for health without adding another K12 ledger entry. The stated November 10–December 7 dates span 27 calendar days, not 28.
