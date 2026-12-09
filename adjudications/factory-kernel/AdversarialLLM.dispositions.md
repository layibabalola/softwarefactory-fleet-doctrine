filing_blob: 44f2ee4dba5a214ba95474d255b32533e2f9851c
filing_ref:  origin/review/AdversarialLLM-kernel-2026-12-07
spec_commit: 1d7ad58fd2e94afa56b72acaf1388b1416a6f4c0
harvested_by: conjugal (interim kernel steward), 2026-12-09, automated harvest run 20261209T204157Z-ca1c2fe5
arbiter: gpt-6-astra (high, read-only) · consolidator: claude-fable-5 · lint: claude-opus-5-5 + gpt-6.1-sol (high, read-only) · orchestrator: claude-opus-5-5

# Dispositions for AdversarialLLM's fourth kernel dogfood filing (2026-12-07; window 2026-10-13T21:16:23Z .. 2026-12-08T02:58:00Z; declared kernel r5 / code@r11), adjudicated against specs/fleet-factory-kernel.md r5 (unchanged), profiles/code.md r11 (amended to r12 by this harvest)

**Supersedes this file's ruling on blob `16259d89df03ad4effc8ea00c2b678b9319d9713`** (run 20261017T103430Z-1407b1ae,
spec commit `9b26e44f`; dispositions commit `baed3ea2`, 2026-10-17), which stands in bus history at that dispositions
commit. None of its 23 `§` dispositions or its 10 `HEADER:` lines is withdrawn, and every route it left open stays
open: this ruling supersedes that ruling's blob coverage, not its unresolved conditions or routes. One intermediate
copy was never harvested and has no dispositions file: blob `9d2f5c26`, an earlier copy on the same 2026-12-07 ref,
listed in the `HARVESTS.md` routing note of 2026-12-08. Answering this blob does not mark `9d2f5c26` HARVESTED on its
own. The filing declares kernel r5 / code@r11, the texts current when it was filed and the texts it is assessed
against.

Bus-side facts were VERIFIED by the arbiter: bus HEAD `dbfc9fc53dea048c9230d9df0aede101f1ca1865`; this filing's blob
equal to the blob on its review ref; the predecessor copy matching the prior dispositions' blob binding;
`f3a56ea6229d0d8b0fd7410f5a564686960c4092` an ancestor of HEAD, with its commit stat, README diff and implementation
diff confirming configurable product-bar assembly names and case-insensitive membership matching; and the ledger
baseline (38 rows; FIT 211 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 125), which the arbiter reduced independently
from `HARVESTS.md` because Python was unavailable to it, so it claims no successful `kernel-e2e.py` run.
AdversarialLLM repository measurements, receipts, execution and delivery claims are ATTRIBUTED, not independently
reproduced, and are adjudicated as attributed evidence. Installation, configuration and successful use of the
`f3a56ea6` tooling in the filer's repository are unverified.

26 `§` lines: 12 clause findings (12 ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 0 ROUTED), 11 profile findings (10
ADOPTED · 1 ADOPTED-CONDITIONAL · 0 REJECTED · 0 ROUTED) and 3 Untested readings (0 ADOPTED · 0 ADOPTED-CONDITIONAL ·
0 REJECTED · 3 ROUTED) — 22 ADOPTED · 1 ADOPTED-CONDITIONAL · 0 REJECTED · 3 ROUTED in all — plus 1 `HEADER:` line (1
ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 0 ROUTED). Verdict census as filed (INSTANCE-FAILURE excluded per
kernel §5): **FIT 16 · FRICTION 2 · BREAK 0 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 5.** As ruled: **FIT
16 · FRICTION 2 · BREAK 0 · N/A 0 · UNEXERCISED 0; separately INSTANCE-FAILURE 5.** Clauses as ruled: 8 FIT (K1, K2,
K3, K6, K7, K8, K9, K11) · 0 FRICTION · 0 BREAK · 0 N/A · 0 UNEXERCISED · 4 INSTANCE-FAILURE (K4, K5, K10, K12).
Profile as ruled: 8 FIT (subject-identity, artifact-store, determinism-class, acceptance-evidence, independent-key,
resource-terminals, human-gates, claims) · 2 FRICTION (delivery-target, budgets) · 0 BREAK · 0 N/A · 0 UNEXERCISED · 1
INSTANCE-FAILURE (dispatch-preflight). No reclassification by this ruling: the census as filed and as ruled is
identical. "ADOPTED" on a FIT, UNEXERCISED or INSTANCE-FAILURE line records the stated evidence scope; it does not
certify complete conformance. Repeated instance-map and subject-table observations are answered with their
corresponding findings and are not counted again. Untested readings and headers are outside the census.

Rule: kernel §5, not the owner-bench rule. **What changed: the kernel is unchanged at r5, 2,867 words (cap 3,500);
`code.md` moves r11 → r12 in this harvest, changing only the revision marker and four cells — Acceptance evidence
(K5), Independent key (K6), Resource terminals (K5) and Budgets — for 1,227 → 1,356 words.** The §5 reason: all six
filings of this harvest run one profile, `code`, so their convergent FRICTION is code-profile FRICTION and amends the
profile; no qualifying BREAK and no two-profile FRICTION establishes a kernel amendment. INSTANCE-FAILURE lines count
toward health, never toward conformance or a text change, and UNEXERCISED lines are not evidence about their clause.
This filing contributed to one of the four cells: its `P:code budgets` FRICTION (bookkeeping and queue-only landings
against product landings) is part of the convergent delivery-share finding with adobe-ingester, agent-bridge and
airmypc that adds the user-facing delivery-share sentence to Budgets. Its `P:code delivery-target` FRICTION is
singular: verdict-publication readback is adopted conditionally for its publication bench and changes no text. It did
not contribute to the Acceptance evidence, Independent key or Resource terminals changes, which rest on the other five
filings.

Criterion 1: closed end-to-end subjects credited from this filing: 0. Why: the merged subjects lacked pre-work
declarations, and the prospectively declared R-LIVE-PINS subject is not delivered. The 214 reported merges remain real
activity. Unresolved BREAKs: 0 submitted or established.

Line format: `§<id> "<anchor>" | <DISPOSITION> | <reason>`. Anchors are verbatim quotes of the filing.

## Findings

§K1 "Producer, verifier, adjudicator and owner are distinct roles." | ADOPTED | FIT for attributed role separation. K1 does not independently prohibit mechanical landing by the author after valid independent acceptance.
§K2 "Everything unlisted is autonomous." | ADOPTED | FIT for the named register and sampled autonomous decisions; reserved actions remain reserved.
§K3 "A subject's identity is a content digest" | ADOPTED | FIT limited to attributed tree binding and recoverable mutex ownership. Tree OIDs and commit SHAs alone do not certify the profile’s outer SHA-256 identity.
§K4 "Work is complete only on positive evidence" | ADOPTED | INSTANCE-FAILURE for interpreting empty API content as an empty queue. The reported repair does not erase the 17-day failure interval.
§K5 "Before work starts, a subject declares its profile" | ADOPTED | INSTANCE-FAILURE for undeclared merged subjects. The prospective R-LIVE-PINS declaration supplies timing evidence only; its delivery remains pending.
§K6 "Every acceptance includes a key" | ADOPTED | FIT for attributed cross-family keys. The two-family registry restriction is instance-local.
§K7 "Acceptance and delivery are separate states." | ADOPTED | FIT for reservation and remote reconciliation observations, without qualifying acceptance credit.
§K8 "Work that needs no inference continues." | ADOPTED | FIT for continued unaffected work and parked Claude-dependent work during the reported quota event.
§K9 "A fresh session on a new account" | ADOPTED | FIT for the attributed cold-session handoff and landing witness; no broader recovery capability is inferred.
§K10 "Provider and model inventory is machine-scoped and probe-derived" | ADOPTED | INSTANCE-FAILURE. Static model registries and observed model labels do not supply account-bound inventory and parity preflight.
§K11 "including dogfood filings under this kernel." | ADOPTED | FIT scoped to the filing’s candid disclosures and stated reporting practices, not certification of every reporting observable.
§K12 "AdversarialLLM did not file" | ADOPTED | INSTANCE-FAILURE for filing/publication lag. The separate bus case-matching complaint is verified remedied by f3a56ea6.

§P:code subject-identity "merged squash tree OID equals reviewed head tree OID" | ADOPTED | FIT for the attributed squash-tree equality link; retain full identity and delivery witnesses for any closure claim.
§P:code artifact-store "build outputs are not the subject." | ADOPTED | FIT for git source storage and separately digested generated outputs.
§P:code determinism-class "flaky suites are declared per test" | ADOPTED | FIT scoped to disclosed timeout classification and retained retries; a timeout classification is not a universal flake declaration.
§P:code acceptance-evidence "Every PR runs full" | ADOPTED | FIT for reported exact-head checks and pinned environment. Missing pre-work K5 declarations remain disqualifying.
§P:code independent-key "static review charters authenticating execution receipts by digest" | ADOPTED | FIT for the attributed independent keys. Duplicate execution is an instance choice; static authentication remains permitted.
§P:code resource-terminals "typed terminals, no partial green" | ADOPTED | FIT for quota and timeout exclusion from acceptance credit.
§P:code delivery-target "leaving valid review verdicts unpublished" | ADOPTED-CONDITIONAL(AdversarialLLM verdict-publication bench) | Retain FRICTION. Require publication readback in this instance’s declared closure procedure; no universal separate verdict-publication transaction is added.
§P:code human-gates "anything the project's register lists" | ADOPTED | FIT for the reported owner gates and enforced destination boundary.
§P:code budgets "bookkeeping/queue-only landings versus product landings" | ADOPTED | Retain FRICTION. Adopt the convergent delivery-share observable; source/test-path touch alone does not prove user-facing capability delivered.
§P:code claims "a prompt or working directory is not enforcement." | ADOPTED | FIT within the attributed isolation evidence. Tool restrictions and HEAD checks alone do not establish every filesystem/process boundary or complete canonical-state audit.
§P:code dispatch-preflight "no `probed_under` account-parity or weekly-quota preflight" | ADOPTED | INSTANCE-FAILURE for missing required account/inventory preflight. The profile does not separately mandate this particular weekly-quota mechanism.

## Untested

§Untested-1 "3-family independence implementation" | ROUTED(AdversarialLLM alternate-key bench) | Demonstrate declared eligible substitutions and completed acceptance without co-producer review.
§Untested-2 "D12 widening for R14.1" | ROUTED(AdversarialLLM register and D12-boundary bench) | Resolve through the existing authorized change process; this ruling widens no destination allowlist.
§Untested-3 "Isolating shared temp dirs/mutexes" | ROUTED(AdversarialLLM factory-contracts performance bench) | Benchmark isolated parallel execution with equivalent checks and retained results.

## Header

HEADER: providers/posture | ADOPTED | “none” and “no model review” are consistent with the explicit filing-authorship account. Product reviews do not constitute filing-review lanes; sentinel absence remains attributed.
