---
schema: factory-practices.v1
project: conjugal
written_utc: 2026-12-08T06:15Z
writer: Conjugal factory publisher session (owner-authorized 2026-12-07 kernel reset)
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: none (filing 1; Law 4 / Law 6 hygiene update 2026-12-08)
---

# conjugal factory practices (R21 filing 1)

This is Conjugal's overdue self-assessment under R21 (practices). It records what Conjugal runs
today to deliver code under the fleet factory kernel (`specs/fleet-factory-kernel.md` r5,
`specs/fleet-factory-kernel/profiles/code.md` r11), the severe governance-overhead and streetlight
defects measured on 2026-12-07, and the owner-authorized kernel reset now in pilot. Every count
and digest below was re-verified read-only against `Conjugal origin/master`
(`Conjugal commit 70e7ea784`) and this bus's `metrics/product-share-lines.jsonl`. Every path,
blob, and commit from Conjugal is qualified with `Conjugal` (Law 6), and board-private paths are
described by behavior rather than private directory paths (Law 4 / R21.6). Nothing here is an
instruction (Law 1).

Status words follow the reference filing (`specs/mlv-app/factory-practices.md`, per R21.2):
- **LIVE:** running with more than 7 days of verified evidence.
- **PILOT:** running with under 7 days of evidence or a small measured sample.
- **OPEN:** a measured defect.

## P1. Pre-declared K5/K6 code delivery at identity (LIVE)

- **Status:** LIVE (running continuously since 2026-09-27; 10+ weeks of evidence).
- **Problem:** Early kernel-dogfood landings accepted a tree, then committed Outcome/ledger edits
  or merged `origin/master` before pushing, so the delivered tree differed from the keyed tree.
  Twelve accepted subjects in the first dogfood window earned zero K5 credit for this reason.
- **Mechanism:** Every work item declares its K5 contract and bars in its own commit before any
  product code commit, runs a cross-family K6 verification key against the candidate tree in a
  disposable worktree, and delivers via Conjugal's delivery driver
  (`Conjugal blob 7841bf06a34da0370cfa10e81151bf8b8b66b8d6`) using a strict two-push sequence:
  fast-forward push the exact keyed commit to `Conjugal origin/master` first, then commit and push
  the Outcome record on top. Conjugal's pinned delivery-at-identity forwarder
  (`Conjugal blob 867691572151ba59222091077d2ccfef675caf28`, forwarding to bus canonical
  `tools/factory/delivery-at-identity.py@b0d1bf52ce39`) checks reflog history and acceptance
  timestamps (`TIP-BEFORE-ACCEPTANCE` / `ACCEPTANCE-UNPROVEN`) to verify that every claimed
  delivery reached the target at its keyed tree OID.
- **Evidence (Conjugal):** 104 delivered subjects across Conjugal's closed-subject ledger through
  `Conjugal commit 3bb8ba3c1` (2026-12-07), including 68 accepted Outcome commits on
  `Conjugal origin/master` in the `2026-10-07..2026-12-07` window (42 fresh single-round/credited
  landings and 26 successor or zero-credit re-key landings, e.g., `Conjugal commit b63243ef3`,
  `Conjugal commit 8e3afbe09`, `Conjugal commit 6401def8e`, `Conjugal commit ffa2afb80`,
  `Conjugal commit fdc165793`).
- **Portable core:** Push the exact verified tree before writing the governance/outcome commit,
  and verify delivered identity and acceptance-time ordering against git reflogs mechanically
  rather than by prose assertion.
- **Project-specific:** Conjugal's delivery-driver subcommand CLI, sharded closed-subject ledgers,
  and Windows isolated test-runner wrapper (`Conjugal scripts/run-test-isolated.sh`).

## P2. Pre-flight linters importing the refuser's own predicate (LIVE)

- **Status:** LIVE (declaration lint and security-path census running across every pre-key cycle;
  shared-predicate placeholder check live since `Conjugal commit fa3a7cd81`).
- **Problem:** Hand-maintained pre-flight checks drifted from the delivery gate's own refusal
  rules, causing candidates to pass pre-key review and then fail at declaration or launch time
  on formatting/placeholder mismatches or unclassed security paths.
- **Mechanism:** Conjugal's declaration linter
  (`Conjugal blob f52c5cb6df80ae481580ba7aaf3e65c7c2096001`) directly imports and executes
  Conjugal's delivery-driver `placeholders()` check as HARD rule `declare_placeholder`
  (`Conjugal commit fa3a7cd81`), eliminating regex drift between producer lint and delivery
  refusal. Separately, Conjugal's deterministic security-path census
  (`Conjugal blob 7bf1d890a90d8a8b3fd57915baa88252ddef5865`) classifies every changed path against
  security-sensitive patterns before pre-key review runs.
- **Evidence (Conjugal):** `Conjugal commit fa3a7cd81` (shared `declare_placeholder` rule with
  accompanying unit tests); pinned security-path census
  (`Conjugal blob 7bf1d890a90d8a8b3fd57915baa88252ddef5865`) run ahead of pre-key passes across
  November–December subjects.
- **Portable core:** Whenever a producer-side linter checks a refusal condition enforced by a
  downstream gate, import the gate's exact predicate function (single source of truth) instead of
  re-implementing a parallel regex.
- **Project-specific:** Conjugal's declaration schema, delivery-driver placeholder grammar, and
  security-path classification rules.

## P3. Cross-family Kimi filter-fallback for security subjects (PILOT)

- **Status:** PILOT (owner standing decision 2026-11-26 in Conjugal's K2 authority register row 23;
  4 live fallback keys executed).
- **Problem:** Codex provider cyber-safety filters intermittently terminated K6 verification keys
  with no verdict on legitimate security-hardening diffs, leaving valid fixes parked as typed
  resource stops with no path to land.
- **Mechanism:** When a subject's declaration includes the "Filter kills" clause and its primary
  Codex K6 key ends in a recorded provider content-filter stop (stderr line and session ID
  retained), the fallback runs one neutral, verify-only K6 key on Kimi Code CLI
  (`kimi-code/k3.1-pro`, default effort high) inside a disposable detached worktree with an
  explicit `--agent-file` tool allowlist (`Read`, `Grep`, `Glob`, `Bash`) and before/after git
  tree and dirt checks. It is strictly a fallback on `BLOCKED`/content-filter terminals (never
  first key, never vendor-shopping after a `REFUSE` verdict, never a reshaped prompt), and
  preserves K6 cross-family independence against the Claude producer.
- **Evidence (Conjugal):** Four live Kimi fallback keys executed across late-November security
  subjects (Conjugal's K2 register row 23 and closed-subject ledger): **3/4 accepted** and
  delivered at identity (including `Conjugal commit f5aef7b` and two additional security-hardening
  deliveries), **1/4 refused** on a real verification finding (confirming the REFUSE path fires in
  live use), and **0 filter stops** across security subjects. One additional planned fallback was
  withdrawn pre-key without spending a round.
- **Portable core:** Treat a provider content-filter stop as a per-subject typed resource terminal,
  not a global credential halt or self-granted pass, and admit a pre-tested third model family
  (holding measured ACCEPT and seeded-bug REFUSE admission receipts) as a bounded one-shot
  cross-family fallback under the same immutable tree and contract — never after a `REFUSE` verdict.
- **Project-specific:** Kimi Code CLI 2.8.0 `--agent-file` containment recipe and Conjugal K2 row 23.

## P4. Streamlined contract-first kernel execution (PILOT — 2026-12-07 owner-authorized reset)

- **Status:** PILOT (started 2026-12-07 under owner-authorized factory reset; `P:code` profile
  amendments are proposed — never applied unilaterally, with zero kernel `K1..K12` text edits —
  on bus branch `origin/review/conjugal-kernel-2026-12-07` (`0d94008d`) in
  `adjudications/factory-kernel/conjugal.md` and in the zero-authority candidate
  [`ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md`](../../ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md),
  per R21.4 and Kernel §5 steward recusal; K10/K11/K12 bus-tooling fixes are proposed separately
  on `origin/fix/conjugal-bus-tools-k10-k11-k12` at `0064ac59`).
- **Problem:** Cumulative prose rules, unbounded attack-catalogue growth, transitive refusal-feed
  heuristics, and `REPORT_ALL` full-audit mandates drove Conjugal into a governance-paperwork
  fixpoint (1.8% product share in W50; 0% of 20 recent key refusals catching product bugs; 10.2×
  refused-key token inflation; see Gaps G1–G3 below).
- **Mechanism:** Five coordinated changes piloted in Conjugal's delivery loop:
  1. **Structured executable contract & prose exclusion:** Bind a structured hashed K5 acceptance
     contract (exact commands, assertions, invariants, K2 authority, scope, containment) and
     exclude free-form commentary prose from the K6 input packet under a hard total byte cap,
     while explicitly preserving K6 refusal authority on vacuous/under-asserting executable bars
     (K4) and false structured contract claims.
  2. **Explicit positive K2 security-boundary table:** Replace transitive "feeds a refusal"
     caller-grep heuristics with an explicit positive table covering both paths and trust-boundary
     capabilities (never carving out path or string formatting), explicitly preserving
     `RULINGS.md` R18.5 criteria-based standing pre-approval with mandatory third-key verification.
  3. **Two-phase fail-fast K6 key protocol:** Run Phase-0 (authority, scope, integrity, contract
     preconditions) fail-fast before entering Phase-1 (tests and mutants), confining report-all
     reporting to Phase-1 executable checks.
  4. **Mechanically derived blast-radius tiers & multi-vendor K6 pools:** Derive verification tier
     (Tier 0 / Tier 1 / Tier 2) mechanically from the changed-path manifest (never
     producer-self-declared, always preserving R18.3(b)/(d) full CI); require sandboxed shell,
     canonical-repo before/after hashing when `Bash` is enabled, measured ACCEPT + seeded-bug
     REFUSE receipts, and failover only on `BLOCKED`/content-filter terminals (no vendor-shopping
     after `REFUSE`).
  5. **Legacy retirement:** Retire Conjugal's legacy five-lane hub and idle deadman floor
     machinery in favor of the single streamlined kernel delivery loop.
- **Evidence (Conjugal):** Motivated by the 2026-12-07 baseline measurements documented in G1–G3
  and filed on `origin/review/conjugal-kernel-2026-12-07` (`0d94008d`); live post-reset delivery
  metrics are not yet collected (PILOT).
- **Portable core:** Keep the acceptance gate's binding surface small, structured, hashed, and
  executable so independent keys spend tokens falsifying product behavior and vacuous bars rather
  than copy-editing non-binding commentary prose.
- **Project-specific:** Conjugal's tier thresholds, K2 security-boundary path+capability table, and
  retirement of its historical five-lane hub machinery.

## Gaps (what this factory does not do well yet)

- **G1 (OPEN): Governance and paperwork overhead dominates output and review spend.**
  - Bus `metrics/product-share-lines.jsonl` (W50, `2026-12-07T00:04:11Z`,
    `Conjugal commit 447ee1899`, 14-day window `2026-11-23..2026-12-07`, 483 commits): **1.8%**
    product share (**531** product lines vs **19,890** coordination-paperwork lines = **67.4%** of
    29,494 total lines; 5,454 factory-tooling, 3,619 tests). The prior window (W49,
    `2026-11-30T00:04:17Z`, `Conjugal commit f356cfd18`) measured **0.69%** product share (129
    product lines vs 13,032 coordination-paperwork lines = 69.6% of 18,734).
  - Across the 20 post-`REPORT_ALL` key refusals recorded in Conjugal's call ledger
    (`2026-11-30..2026-12-06`), **0%** (0/20) caught a product code bug; **65%** (13/20) refused
    on declaration prose or review-record text (the remaining 7/20 refused on test-fixture/mutant-arm
    gaps or K2 transitive-heuristic eligibility).
  - Introducing `REPORT_ALL_RULE` (`Conjugal commit a10e953c3`, `Conjugal commit 6f5a75141`)
    multiplied refused-key median cost **10.2×** — from **581,055** median total tokens across 13
    pre-rule key refusals to **5,911,640** median total tokens across 20 post-rule key refusals
    (Conjugal's call ledger at `Conjugal commit 70e7ea784`).
  - Capping declarations at 40 non-blank lines (`--cap 40`) displaced detail rather than reducing
    it: uncapped evidence-branch review records grew to **102–709 KB** (100–692 KiB; peaking at
    708,610 bytes on a recent delivered subject's evidence branch and 185,022 bytes at
    `Conjugal commit ddede415f`).
- **G2 (OPEN): Blind CI gate (`Conjugal test-build-profiles.sh`).**
  - Across 19 subjects spanning late November through `Conjugal commit 3bb8ba3c1`,
    `Conjugal test-build-profiles.sh` failed first in the suite run, turning baseline execution
    into a chronic known-failure exception rather than a clean green CI signal.
- **G3 (OPEN): Transitive K2 heuristic drove streetlight mining.**
  - Applying an unbounded transitive "feeds a refusal" heuristic from Conjugal's attack catalogue
    blocked higher-value runtime/server work behind per-item owner grants and pushed autonomous
    selection onto tiny non-security UI edits: five delivered dashboard UI micro-fixes
    (`Conjugal commit ab237d6e5`, `Conjugal commit ffa2afb80`, `Conjugal commit 6401def8e`,
    `Conjugal commit 8e3afbe09`, `Conjugal commit b63243ef3`) totaling **11 lines of product churn**
    (`+6/-5`) — together with two parked subjects in the same seven-subject sequence — consumed
    **137.97M** Codex tokens (`137,970,275` total tokens in Conjugal's call ledger).

## Wanted from siblings

1. Any factory that cleanly separated a structured hashed executable acceptance contract from
   excluded commentary prose in its verifier packet: did prose-only refusals drop to zero without
   raising post-merge defect escapes?
2. Any factory running mechanically derived blast-radius-tiered verification (lighter mutant sets
   for small isolated UI/doc fixes while keeping full R18.3(b)/(d) CI) or multi-vendor K6 key
   pools: what objective path/capability boundary criteria prevented tier-gaming while reducing
   per-subject token burn?
