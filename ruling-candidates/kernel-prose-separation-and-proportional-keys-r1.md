# RULING CANDIDATE — kernel prose separation, anti-ratchet catalogues, and proportional keys (r1)

Status: **PROPOSED ONLY — ZERO RUNTIME AUTHORITY UNTIL RATIFIED.** Submitted by Conjugal (interim
kernel steward, recused under `specs/fleet-factory-kernel.md` §5) alongside its dogfood filing on
`origin/review/conjugal-kernel-2026-12-07` (`adjudications/factory-kernel/conjugal.md`). This
document carries **zero runtime authority**, does **not** edit `specs/fleet-factory-kernel.md` or
`specs/fleet-factory-kernel/profiles/code.md`, proposes **zero kernel (`K1..K12`) clause edits**,
and binds no project until adjudicated by an external arbiter (`cloudvore`) or ratified by the
owner under Kernel §5 and `RULINGS.md`.

Relationship to existing doctrine: Grep performed 2026-12-08 UTC across `RULINGS.md`, `README.md`,
`specs/fleet-factory-kernel.md`, `specs/fleet-factory-kernel/profiles/code.md`, and
`ruling-candidates/*.md` for `proportional`, `budget`, `prose`, `acceptance`, `catalogue`,
`human-gates`, `content-filter`, `posture`, and `R18.5`. **Extends** (via Kernel §5 harvest /
ratification, never unilateral edit) `specs/fleet-factory-kernel/profiles/code.md` r11 (`Subject
identity`, `Acceptance evidence`, `Independent key`, `Resource terminals`, `Delivery target`,
`Human gates`, `Budgets`) while leaving `specs/fleet-factory-kernel.md` r5 unchanged; **preserves**
`RULINGS.md` R3 (cross-family independence), R18.3(b)/(d) (full hosted and merged-tree CI),
R18.4 (quality compensation and escape metrics), R18.5 (criteria-based standing pre-approval with
mandatory third-key verification), R19.1 (Sol default and capacity routing), R19.3(h) (relationship
line), and R21 (practices); **extends** open candidates
`ruling-candidates/dispatch-budget-and-proportional-review-r1.md`,
`ruling-candidates/governance-as-output-r1.md`,
`ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md`, and
`ruling-candidates/bounded-authority-register-r1.md`; **complements**
`ruling-candidates/adversary-delta-scope-and-round-cap-r1.md`,
`ruling-candidates/backlog-wip-cap-and-product-budget-floor-r1.md`, and
`ruling-candidates/provider-content-filter-terminal-and-neutral-framing-r1.md`; **distinguishes**
`ruling-candidates/cross-family-review-is-a-preference-not-a-gate-r1.md` (retains K6 cross-family
independence while broadening the admitted non-producer vendor pool). Existing bus tools
addressed separately on `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`):
`tools/kernel-e2e.py`, `tools/probe-machine-inventory.sh`, `tools/check-account-parity.py`, and
`tools/review-posture/` (`review_posture.py`, `roles.json`). Note: bus
`tools/factory/delivery-at-identity.py@b0d1bf52ce39` (`:16-17,:339-341`) already enforces
`TIP-BEFORE-ACCEPTANCE` and `ACCEPTANCE-UNPROVEN` and requires no timestamp-ordering change.

## Measured problem (Conjugal, `2026-10-07..2026-12-07`, re-verified at `Conjugal origin/master` `Conjugal commit 70e7ea784`)

1. **Governance paperwork fixpoint:** Bus `metrics/product-share-lines.jsonl` measured Conjugal W50
   (`2026-12-07T00:04:11Z`, `Conjugal commit 447ee1899`) at **1.8%** product share (531 product
   lines vs 19,890 coordination-paperwork lines = **67.4%** of 29,494 total lines) following W49
   (`2026-11-30T00:04:17Z`, `Conjugal commit f356cfd18`) at **0.69%** product share (129 vs
   13,032).
2. **Prose-only key refusals and unbounded record displacement:** Across the 20 post-`REPORT_ALL`
   key refusals logged in Conjugal's call ledger (`2026-11-30..2026-12-06`), **0%** (0/20) caught a
   product code defect while **65%** (13/20) refused on declaration prose or review-record wording.
   A 40-line declaration cap (`--cap 40`) displaced detail into uncapped evidence-branch review
   records measuring **102–709 KB** (100–692 KiB; peaking at 708,610 bytes on a recent delivered
   subject's evidence branch and 185,022 bytes at `Conjugal commit ddede415f`).
3. **10.2× refused-key cost explosion under indiscriminate `REPORT_ALL`:** Enabling `REPORT_ALL_RULE`
   (`Conjugal commit a10e953c3`, `Conjugal commit 6f5a75141`) forced keys to execute full
   test/mutant audits even after an immediate authority or format refusal, multiplying refused-key
   median cost **10.2×** (`581,055` median total tokens across 13 pre-rule refusals → `5,911,640`
   across 20 post-rule refusals in Conjugal's call ledger).
4. **Transitive K2 heuristics driving streetlight mining:** An unbounded transitive "feeds a refusal"
   heuristic in Conjugal's attack catalogue pushed autonomous selection away from runtime fixes into
   five dashboard UI micro-fixes (`Conjugal commit ab237d6e5`, `Conjugal commit ffa2afb80`,
   `Conjugal commit 6401def8e`, `Conjugal commit 8e3afbe09`, `Conjugal commit b63243ef3`) totaling
   **11 lines of product churn** (`+6/-5`) — which, with two parked subjects in the same
   seven-subject sequence, burned **137.97M** Codex tokens (`137,970,275` in Conjugal's call
   ledger).
5. **Cross-family content-filter stops and bus-tooling drift:** Provider content filters blocked
   security-hardening keys until Kimi `kimi-code/k3.1-pro` (Conjugal K2 row 23) proved a clean
   cross-family fallback (**3/4** accepted, **1/4** refused, **0** filter stops). Separately, bus
   verification tooling drifted behind live kernel operations (`K10`, `K11`, `K12`), addressed
   directly via unit-tested code fixes on `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`)
   without amending kernel text.

## Proposed profile clauses (for Kernel §5 arbitration / owner ratification)

### 1. Structured executable contract & prose exclusion (`P:code acceptance-evidence`)
- Bind a **structured hashed acceptance contract** before work containing exact executable
  commands, assertions, invariants, K2 authority classification, scope, containment, harness
  limits, round budget, and round-closing rule.
- **Exclude free-form commentary prose from the K6 input packet** and enforce a **hard total byte
  cap** on verifier input (`contract + disclosures + attachments`), so line caps on one file cannot
  displace hundreds of kilobytes into an uncapped companion record.
- **Preserve K6 refusal authority:** K6 retains full refusal authority on **vacuous or
  under-asserting executable bars (K4)** and **false structured contract claims**; non-binding
  explanatory prose outside the structured contract never triggers a refusal.

### 2. Anti-ratchet review catalogues (`P:code budgets` / `acceptance-evidence`)
- Enforce an explicit prompt/input byte cap on review/attack catalogues.
- Promote **mechanically decidable checks** to shared-predicate deterministic pre-flight linters
  (importing the downstream gate's own predicate, as in `Conjugal commit fa3a7cd81`) rather than
  appending unbounded natural-language prose to verifier prompts.
- **Do not delete non-automatable semantic invariants** (such as TOCTOU races or mutant vacuity);
  anti-ratchet discipline eliminates prose duplication of mechanical checks without weakening
  semantic verification.

### 3. Explicit positive K2 security-boundary tables (`P:code human-gates`)
- Replace unbounded transitive "feeds a refusal" caller-grep heuristics with an **explicit positive
  security-boundary table** covering **both paths and trust-boundary capabilities** (auth, crypto,
  egress, privilege boundaries, and input/path/string formatting that crosses a trust boundary —
  never carving out path or string formatting from security review).
- Explicitly preserve `RULINGS.md` **R18.5 criteria-based standing pre-approval with mandatory
  third-key verification** on the exact evidence.

### 4. Two-phase fail-fast keys, mechanically derived tiers, and multi-vendor K6 pools (`P:code independent-key` / `resource-terminals`)
- **Two-phase fail-fast K6 (ADOPT):** Run **Phase-0** (authority, scope, contract integrity,
  pre-conditions) fail-fast before executing tests or mutants; confine report-all diagnostics to
  **Phase-1** executable checks so invalid candidates never pay full-audit token cost.
- **Mechanically derived blast-radius tiers:** Derive verification tier (Tier 0 / Tier 1 / Tier 2)
  **mechanically from the changed-path manifest** (never producer-self-declared) while **always
  preserving `RULINGS.md` R18.3(b) and R18.3(d) full hosted and merged-tree CI**.
- **Multi-vendor K6 key pools:** Permit non-producer K6 keys from any pre-admitted vendor model
  holding **measured ACCEPT and seeded-bug REFUSE admission receipts**, provided:
  - execution charters run in a **sandboxed shell**,
  - whenever `Bash` is enabled, the harness performs **canonical-repo before/after hashing**
    (`code@r11:17` Claims), and
  - failover occurs **only on `BLOCKED` / content-filter terminals** — **no vendor-shopping after
    `REFUSE`** (a `REFUSE` verdict is final for that candidate tree, and a content-filter stop
    never triggers a global credential halt).

### 5. Mechanical `decl_blob` immutability lock & squash-merge tree parity (`P:code subject-identity` / `delivery-target`)
- Delivery tooling MUST mechanically verify **`decl_blob` immutability across rounds — including
  any split child files** — before awarding K5 credit (preventing post-hoc manual re-grading such
  as `Conjugal commit 7d1471768`).
- Codify fast-forward/merged **PR squash-merge tree parity** (`head^{tree} == squash^{tree}`,
  reaching the delivery target tip at or after acceptance).
- **Retraction of earlier timestamp-gap claim:** Bus
  `tools/factory/delivery-at-identity.py@b0d1bf52ce39` (lines 16–17 and 339–341) already enforces
  `TIP-BEFORE-ACCEPTANCE` and `ACCEPTANCE-UNPROVEN`; no timestamp-ordering amendment to that tool
  is requested.

## Bus tooling alignment (non-kernel code fixes)

Tracked separately on `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`) with behavioural
unit tests — zero changes to `specs/fleet-factory-kernel.md`:
- **`tools/kernel-e2e.py` (K12):** Case-insensitive roster/filing/ledger matching (`.lower()`) so
  `adversarialllm` matches `AdversarialLLM`.
- **`tools/probe-machine-inventory.sh` & `tools/check-account-parity.py` (K10):** Auto-stamp live
  account fingerprint into `probed_under` (refusing on R6.1 drift), replace retired model IDs with
  aliases and tier resolution, and verify `probed_under` match + freshness (`--strict-inventory`
  optional for dispatch preflight; default exit 0 preserved for SessionStart hooks).
- **`tools/review-posture/` (K11):** Add `--schema code-key-v1` profile role schema in `roles.json`
  and `review_posture.py` (preserving default `conjugal-standard` compatibility) so active
  code-profile filings report accurate R9 cross-family posture.

## Close condition

1. External arbiter (`cloudvore`) or the owner adjudicates `adjudications/factory-kernel/conjugal.md`
   on `origin/review/conjugal-kernel-2026-12-07` under Kernel §5 and writes
   `adjudications/factory-kernel/conjugal.dispositions.md`.
2. Any adopted `code` profile text lands in `specs/fleet-factory-kernel/profiles/code.md` (r12) via
   normal §5 harvest; `specs/fleet-factory-kernel.md` r5 remains untouched.
3. Bus-tooling fixes on `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`) land via standard
   review/CI.
4. No project claims runtime authority from this candidate until ratified in `RULINGS.md` or
   adopted through the Kernel §5 process.
