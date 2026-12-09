filing_blob: e69f82d93cb1275f89f1531b2f85bc4f38cf18bf
filing_ref:  origin/review/agent-bridge-kernel-2026-12-07
spec_commit: 1d7ad58fd2e94afa56b72acaf1388b1416a6f4c0
harvested_by: conjugal (interim kernel steward), 2026-12-09, automated harvest run 20261209T204157Z-ca1c2fe5
arbiter: gpt-6-astra (high, read-only) · consolidator: claude-fable-5 · lint: claude-opus-5-5 + gpt-6.1-sol (high, read-only) · orchestrator: claude-opus-5-5

# Dispositions for agent-bridge's filing of 2026-12-07 (window 2026-10-08T00:00Z .. 2026-12-07T23:59Z; declared kernel r5 / code@r11), adjudicated against specs/fleet-factory-kernel.md r5 (unchanged), profiles/code.md r11 (amended to r12 by this harvest)

**Supersedes this file's ruling on blob `3bc530beeccdb8385ad69ec9c3076868057a65e7`** (run 20261007T144742Z-c524590e,
spec commit `bacd58a5`; dispositions commit `4ccb6704`, 2026-10-07), which stands in bus history at that dispositions
commit. None of its 46 `§` dispositions or its 9 `HEADER:` lines is withdrawn, and every route it left open stays
open: this ruling supersedes that ruling's blob coverage, not its unresolved conditions or routes. There is no
intermediate unharvested copy. The filing declares kernel r5 / code@r11, the texts current when it was filed and the
texts it is assessed against.

Bus-side facts were VERIFIED by the arbiter: bus HEAD `dbfc9fc53dea048c9230d9df0aede101f1ca1865`; this filing's blob
equal to the blob on its review ref; the predecessor copy matching the prior dispositions' blob binding;
`f3a56ea6229d0d8b0fd7410f5a564686960c4092` an ancestor of HEAD, with its commit stat, README diff and implementation
diff confirming configurable product-bar assembly names and case-insensitive membership matching; and the ledger
baseline (38 rows; FIT 211 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 125), which the arbiter reduced independently
from `HARVESTS.md` because Python was unavailable to it, so it claims no successful `kernel-e2e.py` run. Agent Bridge
repository measurements, receipts, execution and delivery claims are ATTRIBUTED, not independently reproduced, and are
adjudicated as attributed evidence. Installation, configuration and successful use of the `f3a56ea6` tooling in the
filer's repository are unverified.

25 `§` lines: 12 clause findings (10 ADOPTED · 1 ADOPTED-CONDITIONAL · 1 REJECTED · 0 ROUTED), 11 profile findings (11
ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 0 ROUTED) and 2 Untested readings (0 ADOPTED · 0 ADOPTED-CONDITIONAL ·
0 REJECTED · 2 ROUTED) — 21 ADOPTED · 1 ADOPTED-CONDITIONAL · 1 REJECTED · 2 ROUTED in all — plus 2 `HEADER:` lines (1
ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 1 ROUTED). Verdict census as filed (INSTANCE-FAILURE excluded per
kernel §5): **FIT 4 · FRICTION 4 · BREAK 1 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 14.** As ruled: **FIT
4 · FRICTION 4 · BREAK 0 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 15.** Clauses as ruled: 2 FIT (K6, K7) ·
1 FRICTION (K8) · 0 BREAK · 0 N/A · 0 UNEXERCISED · 9 INSTANCE-FAILURE (K1, K2, K3, K4, K5, K9, K10, K11, K12).
Profile as ruled: 2 FIT (independent-key, delivery-target) · 3 FRICTION (acceptance-evidence, resource-terminals,
budgets) · 0 BREAK · 0 N/A · 0 UNEXERCISED · 6 INSTANCE-FAILURE (subject-identity, artifact-store, determinism-class,
human-gates, claims, dispatch-preflight). Two reclassifications by this ruling: K5 FRICTION → INSTANCE-FAILURE
(revision drift, exemptions and omitted binding are implementation failures; standing defaults must apply before work,
and automatic landing receipts cannot declare the profile retroactively) and `P:code acceptance-evidence` BREAK →
FRICTION (below). "ADOPTED" on a FIT, UNEXERCISED or INSTANCE-FAILURE line records the stated evidence scope; it does
not certify complete conformance. Repeated instance-map and subject-table observations are answered with their
corresponding findings and are not counted again. Untested readings and headers are outside the census.

**The filed BREAK is reclassified FRICTION, and its text is substantially adopted.** The filing submitted
`P:code acceptance-evidence` as a BREAK with a `REPLACES:` proposal. The arbiter's reasoning: r11 permits a
satisfiable finite contract and does not require the open-ended or self-referential contracts in the three
counterexamples, so they demonstrate costly permitted contract design, not the impossibility of honest compliance with
the profile. The substance of the proposal is nevertheless adopted in `code.md` r12 Acceptance evidence: the contract
now binds finite enumerated checks and input domains and finite preflight and review round budgets, and
out-of-contract findings, including unreachable-domain mutants, open non-blocking follow-ups unless they expose a
production or binding-invariant breach. Not adopted universally: the one-round preflight cap and the blanket
prohibition on self-referential guards, which stay conditional to this bench's demonstrated non-enumerable apparatus,
not every finite integrity check. This rejection of a BREAK is explicit and reasoned, and it is not settled merely by
applying this text: under kernel §5 a disputed rejection of a BREAK is adjudicated by a project other than the
steward. If agent-bridge disputes the reclassification, that is where it goes.

Rule: kernel §5, not the owner-bench rule. **What changed: the kernel is unchanged at r5, 2,867 words (cap 3,500);
`code.md` moves r11 → r12 in this harvest, changing only the revision marker and four cells — Acceptance evidence
(K5), Independent key (K6), Resource terminals (K5) and Budgets — for 1,227 → 1,356 words.** The §5 reason: all six
filings of this harvest run one profile, `code`, so their convergent FRICTION is code-profile FRICTION and amends the
profile; no qualifying BREAK and no two-profile FRICTION establishes a kernel amendment. INSTANCE-FAILURE lines count
toward health, never toward conformance or a text change, and UNEXERCISED lines are not evidence about their clause.
This filing contributed to three of the four cells. Its `P:code acceptance-evidence` line, with adobe-ingester,
airmypc, cloudvore and mlv-app, supplies the finite enumerated checks and input domains and the finite preflight and
review round budgets now in Acceptance evidence; its `P:code resource-terminals` FRICTION, with airmypc and
corroborated by adobe-ingester, supplies the test-fixture-only classification in Resource terminals and the
non-blocking treatment of unreachable-domain findings in Acceptance evidence; its `P:code budgets` FRICTION is part of
the convergent delivery-share finding (Budgets). The one-round preflight cap and the ban on non-enumerable self-guards
stay conditional to this bench; the decision-to-merge ratio, acceptance trend and cost instrumentation stay
bench-scoped; universal 50% / 3.0 thresholds and any acceptance bypass are rejected. K8 is covered by the existing
text: the account-scoped pause marker is adopted conditionally for the rotation bench. The K5 line, now
INSTANCE-FAILURE, cannot supply a text-change basis.

Criterion 1: closed end-to-end subjects credited from this filing: 0. Why: aggregate identity, declaration and
contract binding, claims and dispatch prerequisites are not simultaneously established for a qualifying subject. The
162 reported merges remain real activity. Unresolved BREAKs: 0 (the one BREAK filed is reclassified FRICTION above; a
dispute would reopen that count).

Line format: `§<id> "<anchor>" | <DISPOSITION> | <reason>`. Anchors are verbatim quotes of the filing.

## Findings

§K1 "producer identity is self-attested in JSON" | ADOPTED | Retain the reported INSTANCE-FAILURE scope as an unresolved acceptance/attribution gap. Cryptographic attribution and tests written by non-producers are not universal K1 requirements; an independently controlled runner may execute producer-authored tests.
§K2 "open K2 gap" | ADOPTED | INSTANCE-FAILURE for unresolved reserved authority and potentially lost open escrows; no universal Class-C owner gate is inferred.
§K3 "no tool computes or binds K3's" | ADOPTED | INSTANCE-FAILURE for missing aggregate identity and observer-releasable claims. Worktree count is operability context, not an independent clause violation.
§K4 "task-specific positive completion evidence" | ADOPTED | INSTANCE-FAILURE retained within the reported completion-evidence gap. Mere refusal of a branch slug would not by itself violate K4.
§K5 "Manual pre-work K5 WAL lines" | REJECTED(FRICTION classification; reclassify INSTANCE-FAILURE) | Revision drift, exemptions and omitted binding are implementation failures. Standing defaults must apply before work; automatic landing receipts cannot retroactively declare the profile.
§K6 "SOL dissented in 25 of 60 rounds" | ADOPTED | FIT for attributed independent-family participation and dissent, without certifying every acceptance obligation.
§K7 "separate review acceptance from matched-head merge" | ADOPTED | FIT for the reported state separation, tree checks and post-merge verification.
§K8 "12 manual hub pause-file overrides" | ADOPTED-CONDITIONAL(agent-bridge account-scoped pause bench) | Retain FRICTION. Bind local pause state to the affected account/resource; preserve unaffected work. K8 already supplies the invariant.
§K9 "not wired into `Test-DispatchGate.ps1`" | ADOPTED | INSTANCE-FAILURE for incomplete spending-path enforcement; WAL size alone does not establish a new kernel limit.
§K10 "Account parity is verified before any provider work." | ADOPTED | INSTANCE-FAILURE. Reading an organization prefix is not verified parity.
§K11 "still cites `code@r10`" | ADOPTED | INSTANCE-FAILURE for disclosed version/reporting drift. Unmeasured token costs must remain labeled unmeasured.
§K12 "without filing a new kernel dogfood window" | ADOPTED | INSTANCE-FAILURE for cadence and stalled transport. Publication now does not erase the interval.

§P:code subject-identity "no launcher or receipt computes or records" | ADOPTED | INSTANCE-FAILURE for missing required aggregate identity; tree equality remains a useful narrower observation.
§P:code artifact-store "retention is checked ad hoc" | ADOPTED | Retain reported INSTANCE-FAILURE for incomplete durable evidence retention. Local-commit counts alone do not prove every evidence bundle is lost.
§P:code determinism-class "No central per-test flake register exists" | ADOPTED | Retain disclosed INSTANCE-FAILURE for missing per-test declarations. A centralized register is one mechanism, not a profile requirement.
§P:code acceptance-evidence "Open-ended acceptance clauses" | ADOPTED | Reclassify BREAK to FRICTION. Adopt finite enumerated contracts and budgets. The one-round preflight cap and ban on non-enumerable self-guards remain conditional to this bench.
§P:code independent-key "authenticating hub-executed CI digests." | ADOPTED | FIT for attributed static-key authentication and independent-family distinction.
§P:code resource-terminals "test-fixture / apparatus-only blockers" | ADOPTED | Retain FRICTION. Adopt distinct classification and bounded test repair; neither product-clear wording nor cap exhaustion supplies missing acceptance evidence.
§P:code delivery-target "via PR + matched-head merge" | ADOPTED | FIT for the reported target and delivery path, without qualifying closure credit.
§P:code human-gates "leaves Class-C owner gates unresolved" | ADOPTED | INSTANCE-FAILURE retained for unresolved authority and tool-boundary gaps.
§P:code budgets "governance overhead reached 885 decision files" | ADOPTED | Retain FRICTION. Adopt common delivery-share reporting. Decision ratios, acceptance trends and cost instrumentation remain bench-scoped; reject universal 50%/3.0 thresholds and any acceptance bypass.
§P:code claims "read-only by prompt only" | ADOPTED | INSTANCE-FAILURE. Prompt restrictions do not enforce isolation; concurrent hub changes must not automatically be attributed to reviewers.
§P:code dispatch-preflight "does not gate on account parity" | ADOPTED | INSTANCE-FAILURE for incomplete coverage and retained preflight evidence.

## Untested

§Untested-1 "Non-code profiles" | ROUTED(hardware-in-loop and measured-objective benches) | Obtain independent profile-specific findings; additional code projects cannot supply cross-profile convergence.
§Untested-2 "Automated token accounting for in-session Claude subagents" | ROUTED(agent-bridge host-telemetry bench) | Test wrapper or host accounting coverage and accuracy; do not relabel unmeasured costs as measured.

## Header

HEADER: providers | ROUTED(agent-bridge filing-provenance bench) | Supply filing-specific sentinel receipts; subject A/B/C and SOL reviews alone establish no filing-lane census.
HEADER: posture | ADOPTED | Retain attributed zero-role PARTIAL/NO-CROSS-FAMILY-VALIDATION. Empty-role computation does not establish independent review of this filing.
