# Commercial Convergent Factory Process (`r1`)

- **Status:** `RULING CANDIDATE` (owner-directed 2026-12-24, `DATA` under Law 1; complements `docs/COMMERCIAL-ROADMAP.md` Milestones C1 & C2).
- **Origin:** Measured execution data from MLV-App (`2026-12-24`) during high-throughput concurrent delivery (10 PRs merged in one session, integrated hardware verification, and multi-round review analysis).
- **Scope:** Fleet-wide process blueprint for `mlv-app`, `adobe-ingester`, `dng-auto-processor`, `cloudvore`, and the universal commercial Software Factory product.

---

## Measured Baseline (Why Current Process Leaks Throughput)

During the `2026-12-24` session, producer code fixes averaged **~3 minutes**, while each full review-and-infrastructure cycle averaged **~24 minutes**:

| Bottleneck | Measured Cost | Evidence Pattern |
|---|---|---|
| Non-convergent single-item review loops | `12` rounds (`r40 -> r51`, `4h45m`) on one 580-line PR | Fresh full-file review finds 1 new micro-edge-case per round instead of converging once |
| Re-flagged ruled-out split exclusions | Repeated on `6 / 12` adversary passes | Accepted scope exclusions lived in prose markdown rather than machine-readable metadata |
| Routine lane post-exit `worktreeSweep` | `206–278 s` (`98.6%` of post-exit time) on **every** lane exit | Rebuilds 14-day process/run-dir census per worktree before checking repo-wide `git stash list`; retires `0` whenever any stash exists |
| Host RAM / kernel pool pressure | `~21–22 GiB` nonpaged-pool leak gating every local lane | `HOST_COMMIT_REFUSED` / `MEMORY_PREFLIGHT_STAGGER` adds `2–4 min` wait per launch |
| Unrelated CI tail flakes in merge queue | `~3.5 hr` lost after `3/3 APPROVE` + `68/68` PR CI green | One heavy-shard timing flake or aggregator timeout ejects approved PRs |
| Late hardware verification | Found real user-facing auto-detection gap in `10 min` on real hardware | Synthetic unit-test polish ran for hours before target-hardware verification |
| Unmodeled provider refusals | Approved PR parked silently after a single `content-filter` refusal | No SLA, typed state, or explicit owner decision queue for refused heads |

---

## Six Ranked Process Improvements (Commercial Product Specification)

### P1 — Convergent Review Contract (Highest ROI: ~5–10x cycle & cost reduction)
1. **Round cap with hub triage:** After round `r3`, a PR cannot silently ping-pong. The orchestrator requires either:
   - a single structured pass enumerating **all** invariant breaks up front, or
   - an explicit design/split/hold ruling before round `r4` starts.
2. **Delta-scoped re-review:** When round `rN` touches only tests or a small bounded patch over a previously verified tree, re-review is scoped strictly to the delta + affected invariants (no redundant 13-minute full-PR sweep over unchanged code).
3. **Machine-readable `review-exclusions.json`:** Every hub-ruled scope split or accepted exclusion is stored as structured JSON (`{card, exclusion_id, ruling_ref, path_pattern, invariant_summary, target_followup_card}`). Both adversary and key reviewers ingest it automatically and stop re-flagging already-ruled items as blockers.

### P2 — Zero-Tax Routine Lane Exits (Immediate ~3–5 min saved per lane)
1. **Pre-check cheap repo-wide gates first:** In worktree sweepers (`Retire-LaneWorktree.ps1`), check repo-wide `git stash list` **once** before running any expensive process/run-dir census. Short-circuit immediately (`examined=0`) when non-empty.
2. **Budget routine exits separately from maintenance sweeps:** Pass `-BudgetSeconds 20` on routine lane exits; reserve full 180 s sweeps for dedicated maintenance windows.
3. **Bounded stderr scanning:** Slice launcher stderr scans to the preamble before scanning/normalizing so multi-MB tool logs never burn seconds in regex/replace passes.
4. **Acceptance proof:** Regression tests prove (a) non-empty stash short-circuits with `examined == 0` in `< 2 s`, and (b) 2 MB synthetic stderr scans in `< 500 ms`.

### P3 — Decoupled Control Plane & Off-Host Review Workers
1. **Stateless read-only review execution:** Keep orchestration and read-only reviews off developer/build-host RAM (zero local memory pressure from cloud orchestration/strategy/review seats).
2. **Automated host leak telemetry:** Track `availPhysGiB` and `nonpagedGiB` trends per host; trigger an explicit maintenance/reboot alert when nonpaged pool exceeds soft trip so the host stops silently throttling every dispatch.

### P4 — Flake-Resistant CI & Merge Queue
1. **Proactive solo-sharding of heavy tests:** Pin slow integration tests by exact name into dedicated shards before they hit 240 s / 50 min shard budgets (proven effective in PR `#1172` and PR `#1089` `exact-82` fix).
2. **Typed flake quarantine + bounded auto-retry:** Distinguish unrelated shard timeouts/infra cancellations from PR-authored failures; allow one automatic retry / re-enqueue for approved PRs ejected solely by quarantined flakes.
3. **Fail-fast CLI wrappers:** Non-interactive queue/merge helpers must reject missing mandatory flags immediately instead of blocking silently on interactive prompts.

### P5 — Hardware-First Product Truth Gate
1. **Target-hardware smoke before micro-polish:** For media, GPU, or hardware-sensitive cards, run a fast real-footage / target-device smoke pass immediately after integration (preserving all originals read-only) before investing hours in edge-case polish.
2. **Separate forced-path fixes from auto-detection gaps:** Report verified fixes per exact code path (e.g., forced path verified on hardware vs auto-detection gap filed as its own tracked card).

### P6 — Durable Commercial Orchestrator & Provider-Refusal SLA
1. **State machine over log scraping:** Replace ad-hoc shell watchers with a durable orchestrator store (SQLite/Postgres) tracking typed PR states, review rounds, cost per PR, flake rate, and hardware-verification status.
2. **First-class `PROVIDER_REFUSED` state:** When any model returns a content-filter or provider refusal:
   - preserve the hold strictly (never retry, rephrase, reroute, or credit partial prohibited reviews),
   - transition the card atomically to `HELD_PROVIDER_REFUSAL` with exact head SHA, seat, and timestamp, and
   - surface it in the owner decision queue with a visible SLA instead of letting it stall silently.

---

## Fleet Adoption Rollout
1. **Phase 1 (Immediate, zero-risk):** Ship P2 (`worktreeSweep` stash pre-check + `-BudgetSeconds 20`) and adopt `review-exclusions.json` pilot on active multi-round PRs.
2. **Phase 2 (Next 72 hrs):** Add P4 flake-quarantine metadata and P6 `HELD_PROVIDER_REFUSAL` typed state across fleet dashboards.
3. **Phase 3 (Commercial MVP):** Implement P1 round-cap/delta-review engine and P6 durable orchestrator DB + local Factory Health dashboard (aligned with Milestone C1 privacy-preserving telemetry).
