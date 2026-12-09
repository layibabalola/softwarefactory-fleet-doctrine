---
schema: factory-practices.v1
project: conjugal
written_utc: 2026-12-09T19:32Z
writer: Conjugal factory publisher session (owner-authorized v0.1.0-ea.1 & v0.2 milestone)
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: 2026-12-08T06:15Z (filing 1)
---

# conjugal factory practices (R21 filing 2)

This is Conjugal's second self-assessment under R21 (practices), superseding Filing 1
(`2026-12-08T06:15Z`). It records Conjugal's standing kernel delivery machinery, the closure of
Filing 1's blind-CI (`G2`) and transitive-K2 (`G3`) gaps during the 2026-12-07..09 `v0.1.0-ea.1` RC
and `v0.2` expansion milestones, and the new multi-worktree parallel wave and two-pass cross-family
adversarial review practices measured across `Conjugal 70e7ea784..f9136e5cd`. Every path, blob, and
commit from Conjugal is qualified with `Conjugal` (Law 6), and board-private paths are described by
behavior rather than private directory paths (Law 4 / R21.6). Nothing here is an instruction
(Law 1).

**R18 disposition note (R18.6):** `R18: DISTINGUISHED` for PR merge-queue clauses (Conjugal is a
direct-branch repository with no GitHub PR merge queue or CoS merge gate); CoS remains strictly
advisory, and R18's substantive quality floor (exact-head cross-family verification, active
hermetic CI, pre-key attack catalogue, and R18.5 criteria-based standing pre-approval via
Conjugal's positive K2 security-boundary table) is adopted and enforced locally
(`Conjugal coordination/doctrine-folds/adjudicated/20261209.md`).

Status words follow the reference filing (`specs/mlv-app/factory-practices.md`, per R21.2):
- **LIVE:** running with more than 7 days of verified evidence.
- **PILOT:** running with under 7 days of evidence or a small measured sample.
- **OPEN:** a measured defect.

## P1. Pre-declared K5/K6 code delivery at identity (LIVE)

- **Status:** LIVE (running since 2026-09-27; 10+ weeks of evidence; hardened `Conjugal dbc19f63e`
  and `Conjugal 99e57488e`).
- **Problem:** Early kernel-dogfood landings accepted a tree, then committed Outcome/ledger edits
  or merged `origin/master` before pushing, or re-keyed edited declaration text while claiming
  fresh K5 credit.
- **Mechanism:** Every kernel subject declares its K5 contract before product code, verifies the
  exact candidate tree via a cross-family K6 key in a disposable worktree, and delivers via
  Conjugal's delivery driver (`Conjugal coordination/kernel-dogfood/deliver.py`) using a strict
  two-push sequence (push keyed tree first, Outcome record second). Hardening in `Conjugal
  dbc19f63e` and `Conjugal 99e57488e` added mechanical `decl_blob` immutability checks for K5
  credit, deterministic manifest generation (`Conjugal coordination/kernel-dogfood/build-record.py`),
  archive-aware call-ledger reporting (`Conjugal e7317dd30`), and `core.quotepath=false` tree
  checks.
- **Evidence (Conjugal):** 104 cumulative delivered subjects through `Conjugal commit 3bb8ba3c1`;
  `Conjugal coordination/kernel-dogfood/test-deliver.py` (`146/146 OK`, + `10/10` track-C
  remediation tests) and `test-declaration-lint.py` (`46/46 OK`) passing on `Conjugal origin/master`.
- **Portable core:** Push the exact verified tree before writing governance records, check
  `decl_blob` immutability mechanically when awarding K5 credit, and generate review manifests
  deterministically instead of hand-editing 100+ KB prose logs.
- **Project-specific:** Conjugal's delivery-driver subcommands and Windows isolated runner
  (`Conjugal scripts/run-test-isolated.sh`).

## P2. Pre-flight linters importing the refuser's own predicate & positive K2 boundary table (LIVE)

- **Status:** LIVE (shared `declare_placeholder` since `Conjugal fa3a7cd81`; positive K2
  security-boundary table enforced directly in `declaration-lint.py` since `Conjugal 2b81492b0`,
  `Conjugal 968211605`, `Conjugal 99e57488e`).
- **Problem:** Hand-maintained pre-flight linters drifted from downstream refusal gates, and an
  unbounded transitive "feeds a refusal" heuristic in Conjugal's attack catalogue blocked high-value
  runtime fixes behind per-item owner grants while channeling autonomous runs into 1-line UI tweaks
  (137.97M Codex tokens spent on 11 product lines).
- **Mechanism:** Conjugal's declaration linter imports the delivery driver's exact `placeholders()`
  predicate (single source of truth) and enforces an explicit positive K2 security-boundary table
  (enumerating concrete trust-boundary paths and capabilities rather than transitive grep
  heuristics, explicitly preserving R18.5 criteria-based standing pre-approval), retiring the
  legacy transitive catalogue rule.
- **Evidence (Conjugal):** `Conjugal 2b81492b0`, `Conjugal 968211605`, `Conjugal 99e57488e`;
  `Conjugal coordination/kernel-dogfood/test-declaration-lint.py` (`46/46 OK`, including `3/3`
  `PositiveSecurityBoundaryTableRuleGate`). Closes Filing 1 Gap G3.
- **Portable core:** Import the gate's exact predicate in producer linters and define owner-gate
  authority by an explicit positive path+capability security-boundary table rather than unbounded
  transitive refusal heuristics.
- **Project-specific:** Conjugal's `K2-REGISTER.md` boundary table and `declaration-lint.py`.

## P3. Cross-family Kimi filter-fallback for security subjects (PILOT)

- **Status:** PILOT (owner standing decision 2026-11-26 in Conjugal's K2 register row 23; 4 live
  fallback keys executed).
- **Problem:** Codex provider cyber-safety filters intermittently terminated K6 verification keys
  with no verdict on legitimate security-hardening diffs (observed again in Pass 2 of the Dec 8
  post-hoc audit after 156K tokens).
- **Mechanism:** On recorded `BLOCKED`/content-filter terminals (never after a `REFUSE` verdict),
  run one neutral verify-only K6 key on Kimi Code CLI (`kimi-code/k3.1-pro`) inside a disposable
  detached worktree with `--agent-file` read/bash allowlist and before/after git tree hashing.
- **Evidence (Conjugal):** 4 live Kimi fallback keys executed (**3/4 accepted** and delivered at
  identity, **1/4 refused** on a real verification finding, **0 filter stops**).
- **Portable core:** Treat provider content-filter stops as typed per-subject resource terminals
  and admit a pre-tested third model family (with measured ACCEPT + seeded-bug REFUSE receipts) as
  a bounded one-shot fallback under the same immutable tree and contract.
- **Project-specific:** Kimi Code CLI `--agent-file` containment recipe and Conjugal K2 row 23.

## P4. Streamlined contract-first kernel execution (PILOT — 2026-12-07 owner-authorized reset)

- **Status:** PILOT (`P:code` profile amendments proposed — never applied unilaterally, zero kernel
  `K1..K12` edits — on `origin/review/conjugal-kernel-2026-12-07` `0d94008d` in
  `adjudications/factory-kernel/conjugal.md` and
  [`ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md`](../../ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md),
  per R21.4 and Kernel §5 steward recusal; K10/K11 bus-tooling fixes on
  `origin/fix/conjugal-bus-tools-k10-k11-k12` `7ba4e187`).
- **Problem:** Cumulative prose rules, unbounded attack-catalogue growth, and `REPORT_ALL`
  full-audit mandates drove Conjugal into a governance-paperwork fixpoint (`1.8%` product share in
  W50; `0/20` post-`REPORT_ALL` key refusals catching product bugs; `10.2×` refused-key token
  inflation).
- **Mechanism:** Bind a structured hashed executable K5 contract, exclude free-form commentary
  prose from verifier prompts under a hard byte cap, enforce Phase-0 fail-fast before Phase-1
  report-all executable checks, derive blast-radius verification tiers mechanically, and retire
  Conjugal's five legacy zombie workstreams (`approach-a`, `doctrine-bus-v2`, `coordination/product/`,
  legacy `hub-fleet`, `jev`).
- **Evidence (Conjugal):** Local tooling landed in `Conjugal dbc19f63e`, `Conjugal 2b81492b0`,
  `Conjugal 968211605`, and `Conjugal 99e57488e`. Live post-reset per-item K5/K6 cycle metrics
  remain to be measured once normal per-item dogfood delivery resumes (PILOT).
- **Portable core:** Keep the acceptance gate's binding surface small, structured, hashed, and
  executable so independent keys falsify product behavior and vacuous bars instead of copy-editing
  non-binding commentary prose.
- **Project-specific:** Conjugal's tier thresholds, K2 table, and retirement of legacy five-lane hub
  machinery.

## P5. Seam-isolated parallel git worktree waves + two-pass cross-family adversarial review (PILOT)

- **Status:** PILOT (measured across the 2026-12-07..09 `v0.1.0-ea.1` RC and `v0.2` expansion
  milestones; 3 parallel worktrees, 2 full two-pass Codex Sol audit cycles).
- **Problem:** Serial single-lane execution stalled throughput, while naive parallel edits to
  shared entrypoints (`server.mjs`, `index.html`, `pairprog-cli.mjs`) cause brittle merge conflicts
  and hide cross-module integration defects (such as async syntax errors, unchained audit writers,
  and cross-language float serialization drift).
- **Mechanism:**
  1. **Seam-isolated parallel worktrees:** Partition independent feature waves into isolated git
     worktrees where shared entrypoints are owned by at most one wave or deferred to a single
     coordinator glue commit after merging. Prune every temporary worktree immediately on merge.
  2. **Two-pass independent cross-family adversarial review:** After integrating all waves and
     running hermetic tests, invoke a read-only cross-family reviewer (OpenAI Codex `gpt-6.2-sol`)
     explicitly probing security boundaries, fail-open paths, and schema/fixture compatibility. Fix
     every blocker, then run Pass 2 specifically against the remediation commit to catch
     second-order regressions (e.g., concurrency locks, edge-case float serialization, schema key
     mismatches) before pushing.
- **Evidence (Conjugal):**
  - `Conjugal 37dc223d7..f9136e5cd` (`v0.2` Waves 1–3): **73 files changed, +13,692 / -304 lines**
    (non-CRLF), **0 merge conflicts**, **0 CRLF blobs**, **0 leaked worktrees**, tracked tests
    expanded `176 → 196` (**26/26** integrated suites passing).
  - Cross-family defect catch rate: **17/17** findings fixed in the Dec 7–8 EA remediation cycle
    (`Conjugal 708bf55f5`, `Conjugal 968211605`, `Conjugal 99e57488e`), plus **9 Pass-1 blockers**
    (`Conjugal 2feb3a0d1`) and **5 Pass-2 edge cases** (`Conjugal f9136e5cd`) caught and closed
    before pushing `v0.2` — including real runtime bugs that green unit suites missed (an `await`
    in a sync HTTP handler, cross-language `1e-7`/`1e21` hash drift, unguarded `rm -rf` fallback on
    failed `git worktree list`, and epic round-1 schema key mismatch).
- **Portable core:** Isolate parallel agent worktrees by file seam with a single post-merge glue
  step, and always run a second independent cross-family verification pass over remediation commits
  rather than trusting single-pass fixes.
- **Project-specific:** Conjugal's `scripts/run-test-isolated.sh` heavy-slot test admission and
  `dashboard/server.mjs` isolated-copy test fixtures.

## P6. Hermetic host-safe CI, leaf-test admission census & cross-platform POSIX lane (LIVE/PILOT)

- **Status:** LIVE for Windows leaf-admission & hermetic dashboard isolation (`Conjugal e5cc895e8`,
  `Conjugal dd18e9373`); PILOT for Linux `suite-linux` CI lane (`Conjugal 945dcc852`).
- **Problem:** Filing 1 Gap G2 recorded `Conjugal test-build-profiles.sh` failing first across 19
  consecutive subjects, 40/45 dashboard tests mutating host config/scheduled pollers, and ESM
  static imports executing SUT code before leaf-admission guards.
- **Mechanism:** Isolate all dashboard tests via `Conjugal scripts/lib/test-dashboard-hermetic.mjs`,
  guard host-process kills (`PAIRPROG_SKIP_HOST_PROCESS_KILL=1`), skip WindowsApps Python stubs,
  enforce leaf admission across every `.sh`/`.mjs` test via `Conjugal scripts/test-leaf-test-admission.sh`
  (requiring dynamic `await import()` after the guard in ESM leaves), activate
  `Conjugal .github/workflows/regression.yml`, and add an additive `suite-linux` (`ubuntu-latest`,
  `PAIRPROG_TEST_PLATFORM=posix`) job alongside Windows.
- **Evidence (Conjugal):** `Conjugal dd18e9373`, `Conjugal 26234bb51`, `Conjugal 945dcc852`,
  `Conjugal 2feb3a0d1`; `test-build-profiles.sh` (`106/106 PASS`), `test-dashboard-uiux-g7.mjs`
  (`26/26 PASS`), `test-leaf-test-admission.sh` (`PASS` across all 196 tracked tests including 18
  new `v0.2` tests). Closes Filing 1 Gap G2.
- **Portable core:** Enforce test hermeticity and runner admission mechanically via a repo-wide
  census test rather than convention, and keep ESM SUT imports dynamic after any top-level guard.
- **Project-specific:** Conjugal's `PAIRPROG_TEST_PLATFORM=posix` skip list and Windows heavy-slot
  thermal admission.

## Gaps (what this factory does not do well yet)

- **G1 (OPEN — IMPROVED IN SPRINT, PENDING NORMAL KERNEL LOOP MEASUREMENT):** Filing 1's baseline
  governance-paperwork fixpoint (`1.8%` product share in W50; `0/20` product bugs caught by
  post-`REPORT_ALL` key refusals; `10.2×` refused-key token inflation) was broken during the
  2026-12-07..09 sprint (`+4,370` real EA lines vs `+186` non-tooling paperwork = `23.5×`, followed
  by `+13,692 / -304` `v0.2` lines), **but** those sprints ran under owner batch authorization and
  two-pass cross-family review rather than per-item K5/K6 ceremonies. Measuring sustained product
  share and round-1 accept rate across fresh post-reset per-item K5/K6 deliveries remains open.
- **G2 (CLOSED 2026-12-08):** Blind CI gate (`Conjugal test-build-profiles.sh` + unhermetic
  dashboard tests) closed by `Conjugal deec6f38a`, `Conjugal e5cc895e8`, `Conjugal dd18e9373`, and
  extended with `suite-linux` in `Conjugal 945dcc852`.
- **G3 (CLOSED 2026-12-08):** Transitive K2 heuristic closed by `Conjugal 2b81492b0`,
  `Conjugal 968211605`, and `Conjugal 99e57488e` (positive security-boundary table enforced in
  `declaration-lint.py`, legacy row retired).
- **G4 (OPEN — OWNER-GATED):** Clean-machine Windows smoke (`Conjugal` Gate `G6`,
  `Conjugal WINDOWS-CLEAN-MACHINE-SMOKE-RUNBOOK.md`) has not yet been executed on a re-imaged VM,
  and automated harvest ticks still require owner CLI-to-desktop OAuth account parity
  (`check-cli-auth.py`) after a desktop account switch.

## Wanted from siblings

1. Any factory running multi-worktree parallel waves with a post-merge cross-family audit pass:
   what automated seam-check rules prevent shared-entrypoint merge conflicts without over-deferring
   integration testing?
2. Any factory that completed a post-reset window under structured hashed K5 contracts + two-phase
   fail-fast keys: did round-1 key accept rates climb above 75% without raising post-merge escape
   rates?
