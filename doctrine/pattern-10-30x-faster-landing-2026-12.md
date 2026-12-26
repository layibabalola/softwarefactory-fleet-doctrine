# Pattern: 10–30× Faster Code Landing Without Sacrificing Quality

Status: `PUBLISHED_PATTERN` (`2026-12-26`, owner-authorized speed initiative)
Applies to: `MLV-App`, all fleet repositories, and Universal Factory (commercial product blueprint).
Does **not** weaken independent review keys, HIGH-RISK third keys, deterministic defect gates, or owner-reserved approvals.

## 1. Live Bottleneck Evidence (Measured 2026-12-26 UTC on `MLV-App`)

Even with GitHub Merge Queue batching already enabled (`ruleset 24445366`: `max_entries_to_build=8`, `max_entries_to_merge=8`, `grouping_strategy=ALLGREEN`, `check_response_timeout_minutes=90`), PRs still take **90–180+ minutes** to merge and suffer `checks_timed_out` ejections (e.g., `#1186` queued `00:55:46Z` → ejected `03:54:41Z` with `checks_timed_out`).

Direct inspection of two live `merge_group` runs (`tests.yml`, 58–65 jobs each):

| Run ID | Elapsed | Passed | Remaining | Root Bottleneck Measured |
|---|---:|---:|---:|---|
| `51893226179` (`03:54:45Z`) | `~50 min` | `54 / 58` | `4` | ALL `4` remaining jobs are `Repo Hygiene Python windows unittest heavy` (`3/23`, `9/23`, `10/23`, `18/23`), which did not even receive a runner until `13–28 min` after run start (`04:07Z–04:23Z`) |
| `51893713616` (`03:59:42Z`) | `~45 min` | `31 / 58` | `27` | `27` Windows jobs sat waiting **`24–30 min` just to start** (`04:23Z–04:29Z`) on the shared GitHub-hosted Windows runner pool |

Key systemic causes:
1. **Unscoped full-matrix execution on every `pull_request` AND `merge_group`:** A small C/C++ diff (e.g., `DUALISO-EV2RAW-POW-TABLE-COST-1`, `src/mlv/video_mlv.c`, `src/batch/ReceiptApplier.cpp`) triggers **23 Windows Python `unittest heavy` shards + 8 Windows `shard` + 2 `coordination heavy` + `lane containment`**, none of which test that C/C++ diff.
2. **Double execution of identical slow suites:** Running the full 65-job matrix once on PR open/update *and* again in `merge_group` multiplies queue congestion across the shared hosted Windows pool.
3. **Slow/flaky Windows Python shards on the blocking merge gate:** A single cancelled/flaky shard triggers cascading `CANCELLED` results (e.g., `#1138`: `Repo Hygiene Python (ubuntu-latest)` failed solely on `SHARDS_RESULT: cancelled`) or burns hours (e.g., `#1180`: `unittest heavy 15/23`).
4. **Late discovery of trivial policy failures:** Missing commit trailers (`BAD_DOCTRINE_EXPORT` on `#1180`) consume a full CI cycle instead of failing in `<5 s` pre-push.
5. **Idle gap after green CI:** Fully green, hardware-verified PRs (e.g., `#1182 r2`, `65/65` green, `CLEAN`) sit waiting for review-key dispatch instead of being claimed immediately on CI-green webhooks.

## 2. Target Architecture (10–30× Faster Landing)

Target end-to-end latency for a small scoped fix: **`4–12 hours → 10–30 minutes`**, with **zero** reduction in real defect catching.

### A. Free / Structural Changes (Biggest ROI, Implement First)

1. **Path-based / impact-scoped blocking gates (`protected-check-route` drives ALL heavy matrices)**
   - C/C++/Qt-only diffs (`src/**`, `platform/**`) run: C++/Qt build + unit/oracle tests + fast smoke/policy checks. Skip unrelated Python `unittest heavy` (23 shards) and `coordination heavy` matrices on the blocking gate.
   - Python/tooling/docs diffs (`tools/**`, `docs/**`) run: targeted Python/hygiene tests only. Skip C++/Qt builds and Product Oracles.
   - Shared/workflow/policy diffs (`.github/**`, `tests.yml`, `protected_check_router.py`) run the full matrix.
   - **Invariant:** A skipped non-impacted suite is allowed *only* when the fail-closed route receipt proves zero impacted paths; unknown paths fall back to full matrix.

2. **Two-tier CI: Fast Deterministic Merge Gate vs. Continuous Post-Merge Matrix**
   - **Tier 1 (Blocking PR + `merge_group`, target `≤ 8–12 min`):** Compile affected targets, run affected deterministic unit tests, static/policy checks, and fast smoke tests.
   - **Tier 2 (Post-merge / hourly scheduled on `master`, auto-bisect + auto-revert):** Exhaustive 23-shard Windows `unittest heavy`, soak/stress suites, cross-OS full matrices, and slow oracles.
   - Failed Tier 2 automatically opens a P1 regression card and proposes/executes revert of the offending merge group.

3. **Move Python hygiene tests off Windows except true Windows-API tests**
   - `Repo Hygiene Python` runs 23 heavy Windows shards + 8 Windows shards largely executing pure Python logic. Running pure Python tests on Linux runners is **3–6× faster per job** and eliminates contention on the scarce Windows runner pool. Keep Windows-only tests (CIM, registry, junctions, PowerShell 5.1/7, Win32 paths) in a slim **2–3 shard** Windows-specific matrix.

4. **Automatic Flaky-Test Quarantine SLA**
   - Any test with >2% non-deterministic failure rate across 50 runs is automatically moved out of Tier 1 into a non-blocking quarantine lane with an auto-filed fix card. Flaky tests never eject unrelated PRs from the Merge Queue.

5. **5-Second Pre-Push Local Gate**
   - Run commit trailer verification (`Doctrine-Export:`), pinned-token checks, formatting, and quick lint locally before `git push` (git hook + CI wrapper). Kills avoidable 2-hour CI round trips.

6. **Event-Driven Review Dispatch (Zero Idle Wait on Green CI)**
   - Trigger required reviewer lanes immediately upon Tier 1 CI green (webhook/event-driven), rather than waiting for polling ticks. Keep all independent key requirements and HIGH-RISK third keys intact.

### B. Paid / Compute-Backed Accelerators (Where Spending Money Buys 5–10× Immediately)

Because the owner authorized additional spend to reach 10–30× faster landing, prioritize spend strictly by measured wall-time shaved per dollar:

1. **GitHub Actions Larger Runners (or Dedicated Ephemeral Runner Pool) — Highest Immediate ROI**
   - Replace standard 2–4 vCPU shared Windows runners with **8–16 vCPU larger Windows runners** (or an autoscaling ephemeral Windows/Linux pool) so the 20+ minute runner queue wait collapses to **`<30 s`** and each shard runs **2–4× faster**.
   - Separate runner groups for **`merge_group`** (high priority, never starved by PRs) vs. **`pull_request`** vs. **post-merge Tier 2**.

2. **Persistent Remote Build Cache (`sccache` / `ccache` + prebuilt Qt/dependency cache)**
   - Shared object cache across all runners cuts incremental C++/Qt compiles from **minutes → seconds**.

3. **Dedicated Higher-Tier Concurrent Review Capacity**
   - Reserve parallel reviewer slots specifically for **green, merge-ready PRs** and **HIGH-RISK third keys** so review latency stays `<5–10 min` instead of hours.

4. **Optional Merge-Queue Parallelism & Speculative Batching**
   - Pair Tier 1 (`≤ 10 min`) with `grouping_strategy=ALLGREEN`, `max_entries_to_build=8`, and dedicated `merge_group` runners. If Tier 1 takes 8 min instead of 90 min, an 8-PR merge group lands **~1 PR/minute** effective throughput.

## 3. Fleet Rollout Checklist

Every repo adopting this pattern verifies locally (doctrine-as-data) and records:
- [ ] Measured baseline: p50/p90 PR-to-merge latency, MQ queue-wait vs. execution time, top 5 slowest blocking jobs.
- [ ] Path-based fail-closed routing separating C++/app vs. tooling/docs vs. workflow diffs.
- [ ] Pure-Python test migration from Windows heavy shards → Linux (`ubuntu-latest`) with slim Windows-only slice retained.
- [ ] Tier 1 (fast blocking merge gate) vs. Tier 2 (continuous post-merge + auto-revert) split documented.
- [ ] Flaky-test quarantine lane + auto-filed bug SLA.
- [ ] Dedicated `merge_group` runner priority (via larger hosted runners or autoscaling self-hosted pool).
- [ ] `<5 s` pre-push trailer/policy hook enabled.
- [ ] Remote build cache (`sccache`/`ccache`) active for compiled targets.
- [ ] Event-driven review dispatch on Tier 1 green, preserving all independent keys & HIGH-RISK third keys.

## 4. Universal Factory Product Value

Packaging this pattern as a turnkey module inside Universal Factory delivers an immediate commercial differentiator: **most AI coding agents can write code, but teams stall on CI/review latency**. Combining fail-closed quality gates with 10–30× faster landing (path routing + runner isolation + flaky quarantine + auto-review dispatch + continuous post-merge Tier 2) lets customers ship safely at enterprise speed.
