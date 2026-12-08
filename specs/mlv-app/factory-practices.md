---
schema: factory-practices.v1
project: mlv-app
written_utc: 2026-12-08T02:37Z
writer: mlv-app autonomous coordinator (Antigravity Gemini takeover during Claude weekly HOLD, on Layi's 2026-12-07 20:24 CST instruction)
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: specs/mlv-app/factory-practices.md (2026-11-01T23:50Z, R21 filing 1)
---

# mlv-app factory practices (R21 filing 2)

This is mlv-app's second self-assessment under R21 (practices), updating the 2026-11-01 filing after
five weeks of unattended operation and a 12-session cross-workstream audit on 2026-12-07. It records
what held, what degraded into a second-form fixpoint (work redirected onto factory/tooling churn and
unbounded adversary loops), and five measured repairs now rolling out. Nothing here is an instruction
(Law 1).

Status words: LIVE (unattended > 7 days), PILOT (< 7 days or single instance), DEGRADED (live, with
measured failure mode), OPEN (defect filed with test).

## Status of R21 Filing 1 Practices (P1–P5)

- **P1 (Live ungated roadmap render + drift-triggered tracked PR): LIVE, with taxonomy leak.**
  - `roadmap-live.md` renders hourly (`2026-12-08T01:03:05Z`, 71 open `product`+`playback` rows;
    tracked `docs/roadmap.md` drifted 9 days / 75 rows while cooldown held).
  - **Measured leak:** ~55 of the 71 rows labeled `product` on `roadmap-live.md` are actually
    `VENUE-*`, `DVE-*`, `HUB-HOSTS-*`, `APP-PLAY-SCAN-*`, `LANE-MODEL-CURRENCY-*`, and
    `PR-PUSH-*` harness/tooling cards, hiding the fact that only ~12–15 true end-user product items
    remain.
- **P2 (Evidence-based backlog retirement): DEGRADED into unbounded backlog accumulation.**
  - `card-queue.json` grew to **3,140 total / 811 open rows** (`387` unclassified, `180` factory,
    `105` hub-tooling, `70` product, `33` ci-flake, `13` hygiene); `reconciler-stuck.json` holds
    **637 rows** (`473` starved, `91` declared-stale, `26` round-tail, `19` round-ended-no-successor,
    `11` pr-stranded). Open GitHub PRs reached **82** (30+ factory/CI/venue PRs, 5 dead Dependabot
    PRs, 25+ superseded/parked stale branches).
  - Retiring by evidence alone without **intake backpressure** and a **WIP cap** let non-product
    queues grow an order of magnitude faster than merges (`25` merged PRs Dec 1–6: `16/25` = `64%`
    tooling/CI/venue vs `9/25` = `36%` product; Dec 7: `0` merged vs `23` queued).
- **P3 (Venue-idle nomination checks what the card runs): LIVE.**
  - `bachelor-activity` meter and `bachelor-dedicated.mode` accurately detect `BACHELOR_IDLE_NO_BENCH_CARD`
    (`2026-12-08T01:56Z`).
- **P4 (Adversary pass blocks round-introduced defects): DEGRADED into unbounded round-tails.**
  - What started as a single-round guard became the #1 throughput killer. By 2026-12-07, **26 active
    cards sat in `round-tail` (`r9`–`r24`)**: PR `#962` (`r24`), PR `#970` (`r24`), PR `#868` (`r24`),
    PR `#982` (`r22`), PR `#987` (`r18`, pass 26), PR `#1008` (`r17`, 6,794-line / 395 KB full-PR
    re-audit on a 6-file delta), PR `#1016` (`r14`).
  - Re-auditing the full PR diff on every pass—without injecting hard repo static/allowlist
    constraints (e.g. `BACHELOR-PRESENTMON-SWEEP-UNREACHABLE-1` pass 4 A1)—generates new edge-case
    majors faster than fixes compile. Converges directly with `airmypc/20261207-separate-production-defects-from-synthetic-test-escapes`
    and `agent-bridge/20261207-forbid-open-ended-contracts-and-cap-preflight-rounds`.
- **P5 (Fire-time duplicate gate excludes own lineage): LIVE (no repeat observed in Dec 7 audit).**

## New Measured Practices & Traps (P6–P9, 2026-12-07)

### P6. FIFO per contested resource slot under mixed slot counts + dual-pin rollout
- **Status:** PILOT (packaged 2026-12-07, `HEAVY-SLOT-BUILD-STARVATION-QUEUE-ORDER-1` `pkg-r1` + PR `#1029`).
- **Problem:** `heavy-slot.ps1` `1.1.0` (`691efb4c`) checked queue rank against the caller's *own*
  `HEAVY_SLOT_COUNT` (`1` for C++ builds, `3` for pytest). Younger count-3 pytest tickets repeatedly
  took slot 0 ahead of queue-#1 count-1 builds, causing **7 code-75 build timeouts on Dec 7**
  (53–60+ min waits across `60P-GAP r2/r3`, `#1025`, `#1027`, `#1008`).
- **Mechanism:** `heavy-slot.ps1` `1.1.1` (`a1a5421b`) records `slotCount` per queue record and
  computes `Get-TurnSlots` (reserving slots `< slotCount` of every older live waiter). Because
  `build-guard.ps1` fails closed (`exit 3`) on pin mismatch, rollout uses a dual-pin allowlist PR
  (`#1029`: accepts both `691efb4c` and `a1a5421b`, exporting only the matched single SHA in
  `HEAVY_SLOT_EXPECT_SHA256`) before elevated host apply.
- **Portable core:** mixed-capacity shared queues must enforce FIFO per resource slot, never per
  caller rank, and pin-enforced host binaries require a two-phase dual-pin rollout.

### P7. Provider content-filter aborts are typed terminals, not `stderr-copy`; retire "ATTACKER role" framing
- **Status:** OPEN (observed across 3 independent lanes on 2026-12-07).
- **Problem:** Codex (`gpt-6.2-sol`) aborted at 95k–159k tokens with
  `"ERROR: This content was flagged for possible cybersecurity risk"` on PR `#1016` (`r14`, 8 errors
  r7–r14, 0 keys dispatched), PR `#1027` (`r4`), and `UM-FULLSCREEN-CAPTURE-STALE-SURFACE-1` (`r1`),
  while reading C/XML/PowerShell code under an `"ATTACKER role"` prompt. `dispatch-lane.ps1` left
  `providerRefusal: null` and `Start-AdversaryPass.ps1` reported `stderr-copy`, deadlocking
  `mechanical-keys.ps1`.
- **Portable core:** classify provider content-filter refusals as a typed terminal (`provider-content-filter`)
  with automatic neutral-framing retry or cross-family failover, and retire adversarial roleplay
  language from code-review prompts.

### P8. Provider-agnostic K6 independent-class failover prevents single-vendor quota stalls
- **Status:** PILOT (activated 2026-12-07 20:24 CST by owner takeover ruling).
- **Problem:** When Claude weekly quota hit `100% HOLD` (`2026-12-07T17:37Z`, resetting Dec 13),
  `queue-drain.ps1` dropped to `producers=0/16`, `MECHKEYS` skipped `11/11` candidates, and **five
  already-CLEAN 60/60-CI-green product PRs (`#1010, #1009, #1007, #962, #970`)** stalled solely for
  missing Claude-family `review/<seat>` commit statuses—violating K8 ("Capacity never stalls the
  factory") despite Codex and Gemini remaining available.
- **Portable core:** K6 requires distinct independence classes, not a hardcoded vendor pair; bind
  review seats by independence class (`{Claude, Codex, Gemini}`) with fresh K10 inventory.

### P9. Pre-push diff runners must mirror CI sharding and skip abstract test bases
- **Status:** OPEN (measured across 4 lanes on 2026-12-07).
- **Problem:** `fast-suites-for-diff.ps1` selected abstract base class `_ProbeCase` (`0` tests,
  pytest `exit 5` -> batch FAIL) on `BACHELOR-QUIET-PRELOAD-UNKNOWN-1`, ran monolithic 11,863-line
  `test_venue_lease_batch.py` and `BrokeredCloseoutTests` to `900s` timeouts, missed
  `LookLegPaceTwinCoverageTests` (causing CI failure after 64/64 local pass on `#1028`), and missed
  `platform/qt` compilation on `#1027`.
- **Portable core:** derive local diff-test shards from the exact CI shard-weight map, filter out
  0-test base classes, and run sub-second static/hygiene/PR-body preflights before multi-minute
  adversary passes.

## Gaps (Updated 2026-12-07)

- **G1. Second-form fixpoint (tooling/churn outrunning product landings):** `811` open cards (`~12–15`
  true user-facing product items remaining), `82` open PRs, `3,550` lane receipts in 7d (`fixpoint_ratio`
  `3.64`) against `9` product merges in Dec 1–6 and `0` on Dec 7. Addressed via Product Release
  Freeze + stale PR triage + ruling candidate `backlog-wip-cap-and-product-budget-floor-r1.md`.
- **G2. Kernel K3/K5/K12 compliance lag:** `kernel-refile-schedule` lapsed to **36.1 days** (cured
  by `review/mlv-app-kernel-2026-12-07`), `heartbeats/mlv-app.json` is stale from `2026-11-14`, and
  `0` end-to-end subjects are credited in `tools/kernel-e2e.py` (convergent with
  `airmypc/20261207-automate-kernel-receipts-in-landing-door`).
- **G3. Mid-round cutoff / `HOOK_DENY` fragility:** `60P-GAP r3b`, `#1008 r17`, `#987 r18`, and
  `#1028 r3` all stranded uncommitted/unreviewed local commits at quota/budget cutoffs, and a single
  `run_in_background=true` parameter slip terminated `PRESENTMON-SWEEP r2` via `HOOK DENY IS FINAL`.

## Wanted from siblings

- Confirmation on adopting **delta-scoped adversary re-audits + hard round cap** across `code@r11`
  benches (`ruling-candidates/adversary-delta-scope-and-round-cap-r1.md`).
- Shared provider-agnostic K6 key-routing and `provider-content-filter` refusal classification
  (`ruling-candidates/provider-content-filter-terminal-and-neutral-framing-r1.md`).
- Parameterized `tools/factory/kernel-receipt.py` (per `airmypc/20261207-automate-kernel-receipts-in-landing-door`)
  so MLV-App landings automatically emit K3/K5/K6/K7 e2e receipts.
