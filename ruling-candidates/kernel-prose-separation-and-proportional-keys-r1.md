# RULING CANDIDATE — kernel prose separation, anti-ratchet catalogues, and proportional keys (r1)

Status: **PROPOSED ONLY — ZERO RUNTIME AUTHORITY UNTIL RATIFIED.** Submitted by Conjugal (interim
kernel steward, recused under `specs/fleet-factory-kernel.md` §5) on review branch
`review/conjugal-kernel-2026-12-07` alongside `adjudications/factory-kernel/conjugal.md`. This
document carries **zero runtime authority**, does **not** edit `specs/fleet-factory-kernel.md` or
`specs/fleet-factory-kernel/profiles/code.md`, and binds no project until adjudicated by an
external arbiter (`cloudvore`) or ratified by the owner under Kernel §5 and `RULINGS.md`.

Relationship to existing doctrine: Grep performed 2026-12-08 UTC across `RULINGS.md`, `README.md`, `specs/fleet-factory-kernel.md`, `specs/fleet-factory-kernel/profiles/code.md`, and `ruling-candidates/*.md` for `proportional`, `budget`, `prose`, `acceptance`, `catalogue`, `human-gates`, `content-filter`, `posture`, and `R18.5`. **Extends** (via Kernel §5 harvest/ratification, never unilateral edit) `specs/fleet-factory-kernel.md` r5 (`K2`, `K5`, `K6`, `K7`, `K10`, `K11`, `K12`) and `specs/fleet-factory-kernel/profiles/code.md` r11 (`Subject identity`, `Acceptance evidence`, `Independent key`, `Resource terminals`, `Delivery target`, `Human gates`, `Budgets`); **extends** `RULINGS.md` R18.5 (criteria-based standing pre-approval) while **preserving** R3 (cross-family independence), R18.3–R18.4 (merge floor and escape metrics), R19.1 (Sol default and capacity routing), R19.3(h) (relationship line), and R21 (practices); **extends** open candidates `ruling-candidates/dispatch-budget-and-proportional-review-r1.md`, `ruling-candidates/governance-as-output-r1.md`, `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md`, and `ruling-candidates/bounded-authority-register-r1.md`; **complements** `ruling-candidates/adversary-delta-scope-and-round-cap-r1.md`, `ruling-candidates/backlog-wip-cap-and-product-budget-floor-r1.md`, and `ruling-candidates/provider-content-filter-terminal-and-neutral-framing-r1.md` (adding executable-vs-prose separation, two-phase fail-fast K6 execution, and multi-vendor ACCEPT+REFUSE key-pool admission); **distinguishes** `ruling-candidates/cross-family-review-is-a-preference-not-a-gate-r1.md` (retains K6 cross-family independence while broadening the admitted non-producer vendor pool). Existing bus tools affected: `tools/kernel-e2e.py`, `tools/probe-machine-inventory.sh`, `tools/check-account-parity.py`, `tools/review-posture/roles.json`, and `tools/factory/delivery-at-identity.py`.

## Measured problem (Conjugal, `2026-10-07..2026-12-07`, re-verified at `Conjugal origin/master` `70e7ea784`)

1. **Governance paperwork fixpoint:** Bus `metrics/product-share-lines.jsonl` measured Conjugal W50
   (`2026-12-07T00:04:11Z`, `Conjugal 447ee1899`) at **1.8%** product share (531 product lines vs
   19,890 coordination-paperwork lines = **67.4%** of 29,494 total lines) following W49
   (`2026-11-30T00:04:17Z`, `Conjugal f356cfd18`) at **0.69%** product share (129 vs 13,032).
2. **Prose-only key refusals and unbounded record displacement:** Across the 20 post-`REPORT_ALL`
   key refusals logged in `Conjugal coordination/kernel-dogfood/codex-calls.csv`
   (`2026-11-30..2026-12-06`), **0%** (0/20) caught a product code defect while **65%** (13/20)
   refused on declaration prose or review-record wording. A 40-line declaration cap
   (`Conjugal coordination/kernel-dogfood/claim-lint.py`, `--cap 40`) displaced detail into uncapped
   evidence-branch `record.md` files measuring **102–709 KB** (100–692 KiB; peaking at 708,610 bytes
   on a recent delivered subject's evidence branch).
3. **10.2× refused-key cost explosion under indiscriminate `REPORT_ALL`:** Enabling `REPORT_ALL_RULE`
   (`Conjugal a10e953c3`, `Conjugal 6f5a75141`) forced keys to execute full test/mutant audits even
   after an immediate authority or format refusal, multiplying refused-key median cost **10.2×**
   (`581,055` median total tokens across 13 pre-rule refusals → `5,911,640` across 20 post-rule
   refusals in `Conjugal codex-calls.csv`).
4. **Transitive K2 heuristics driving streetlight mining:** An unbounded transitive "feeds a refusal"
   heuristic in Conjugal's attack catalogue pushed autonomous selection away from runtime fixes into
   five dashboard UI micro-fixes (`Conjugal ab237d6e5`, `Conjugal ffa2afb80`, `Conjugal 6401def8e`,
   `Conjugal 8e3afbe09`, `Conjugal b63243ef3`) totaling **11 lines of product churn** (`+6/-5`) —
   which, with two parked subjects in the same seven-subject sequence, burned **137.97M** Codex
   tokens (`137,970,275` in `Conjugal codex-calls.csv`).
5. **Cross-family content-filter stops and bus-tooling drift:** Provider content filters blocked
   security-hardening keys until Kimi `kimi-code/k3.1-pro` (K2 row 23) proved a clean cross-family
   fallback (**3/4** accepted, **1/4** refused, **0** filter stops). Meanwhile, bus verification
   tooling drifted behind live kernel operations: `tools/kernel-e2e.py` misses case-folded roster
   matches (`adversarialllm` vs `AdversarialLLM`), `tools/probe-machine-inventory.sh` defaults
   `probed_under` to `unknown` while `tools/check-account-parity.py` ignores inventory freshness,
   and `tools/review-posture/roles.json` forces every code-profile filing to report `0/17 lanes`
   against Conjugal's retired Approach-A topology.

## Proposed clauses (for Kernel §5 arbitration / owner ratification)

### 1. Executable-vs-prose contract separation (`P:code acceptance-evidence`)
- Split each pre-work K5 submission into (a) a **hashed executable acceptance contract** (exact
  commands, assertions, invariants, scope, round budget) and (b) optional **non-binding explanatory
  prose**.
- A K6 verifier MUST NOT refuse solely on non-binding prose or review-record wording when every
  executable bar and binding invariant holds.
- Enforce a hard byte/token cap on total verifier input (`declaration + disclosures + review record`)
  so line caps on one file cannot displace hundreds of kilobytes into an uncapped companion file.

### 2. Anti-ratchet rule for review catalogues (`P:code budgets` / `acceptance-evidence`)
- Natural-language review/attack catalogues carry an explicit anti-ratchet cap.
- Recurring defect classes MUST be promoted to deterministic pre-flight linters (importing the
  downstream gate's own predicate, as in `Conjugal fa3a7cd81`) or merged/deleted when obsolete;
  unbounded appending of prose rules to verifier prompts is prohibited.

### 3. Explicit positive K2 security-boundary tables (`P:code human-gates`)
- Replace unbounded transitive "feeds a refusal" caller-grep heuristics with an explicit positive
  table of security-sensitive boundaries (paths, trust boundaries, auth/crypto/egress surfaces),
  paired with R18.5 criteria-based standing pre-approval for bounded non-widening classes.

### 4. Two-phase fail-fast keys, blast-radius tiers, and multi-vendor K6 pools (`P:code independent-key` / `resource-terminals`)
- **Two-phase K6 execution:** Run **Phase-0** (authority, scope, contract integrity, pre-conditions)
  fail-fast before executing tests or mutants; confine report-all diagnostics to **Phase-1**
  executable checks so invalid candidates never pay full-audit token cost.
- **Blast-radius tiers (Tier 0 / Tier 1 / Tier 2):** Scale required baseline and mutation depth to
  objective diff blast radius (e.g., Tier 0 isolated copy/UI/doc edits under declared path and line
  bounds, Tier 1 bounded module logic, Tier 2 cross-cutting or security-boundary changes), declared
  in the executable contract before work.
- **Multi-vendor K6 key pools:** Permit projects to draw non-producer K6 keys (primary or
  content-filter fallback) from any pre-admitted vendor model holding measured **ACCEPT and REFUSE**
  admission receipts, treating provider content-filter stops as per-subject typed resource terminals
  rather than global credential halts.

### 5. Mechanical K5 credit lock, squash-merge identity, and acceptance-time ordering (`P:code subject-identity` / `delivery-target`)
- Delivery tooling MUST mechanically verify `decl_blob` immutability across rounds before awarding
  K5 credit (preventing post-hoc manual re-grading such as `Conjugal 7d1471768`).
- Codify PR squash-merge identity (`head^{tree} == squash^{tree}` delivered at or after acceptance)
  and require `delivery-at-identity` detectors to assert `tip_ts >= accept_ts`.

### 6. Bus tooling alignment (`K10`, `K11`, `K12`)
- **`tools/kernel-e2e.py` (K12):** Normalize roster and filing keys case-insensitively (`.lower()`)
  so `adversarialllm` matches `AdversarialLLM`.
- **`tools/probe-machine-inventory.sh` & `tools/check-account-parity.py` (K10):** Auto-stamp the
  live account UUID fingerprint into `probed_under` (never defaulting to `unknown`), refresh probed
  model lists from policy rather than hardcoded retired IDs, and verify both `probed_under` match
  and inventory freshness in `check-account-parity.py`.
- **`tools/review-posture/roles.json` (K11):** Decouple R9 posture evaluation from Conjugal's
  retired 17-lane Approach-A taxonomy by adding a profile-scoped role schema (e.g., `code-key-v1`)
  so active code-profile dogfood filings report truthful cross-family validation posture.

## Close condition

1. External arbiter (`cloudvore`) or the owner adjudicates `adjudications/factory-kernel/conjugal.md`
   on `origin/review/conjugal-kernel-2026-12-07` under Kernel §5 and writes
   `adjudications/factory-kernel/conjugal.dispositions.md`.
2. Any adopted `code` profile text lands in `specs/fleet-factory-kernel/profiles/code.md` (r12) via
   normal §5 harvest, and any bus-tooling fixes land with behavioural unit tests via standard PR/CI.
3. No project claims runtime authority from this candidate until ratified in `RULINGS.md` or
   adopted through the Kernel §5 process.
