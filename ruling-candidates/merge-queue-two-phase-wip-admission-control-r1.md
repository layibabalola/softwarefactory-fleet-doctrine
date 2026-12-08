# Ruling candidate: merge-queue two-phase WIP admission control (Little's Law) R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App GitHub Actions 60-runner merge-queue starvation audit (with independent Principal Engineer verification), 2026-12-08.

Relationship to existing doctrine: **extends** `ruling-candidates/merge-gate-requires-tip-scoped-legs-r1.md` and `ruling-candidates/queue-derivation-and-self-amended-authority-r1.md` (adds capacity-aware admission control so tip-scoped merge-queue runs finish inside the repository's check timeout); **extends** Kernel K8 ("Capacity never stalls the factory") to finite hosted CI runner pools; **supersedes** none. (Checked via `git grep -i -E "merge.queue|little.s.law|control.plane|release.freeze|dogfood.gate|real.footage" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `266efb8f`.)

## The gap (measured in MLV-App, 2026-12-08)

GitHub Actions runner pools are finite (MLV-App cap: `60` concurrent jobs; one `Tests` workflow spawns `41` Windows jobs / `~750` runner-minutes; `master` ruleset `24445366` enforces `check_response_timeout_minutes: 90`). Treating hosted CI as infinite produces catastrophic Little's Law thrashing:

- **Uncontrolled concurrent `pull_request` + `merge_group` runs:** Enqueuing `4` entries into `merge_group` while `6`–`8` `pull_request` CI runs were active queued `400+` Windows jobs against `60` runners. PR `#962` (`04:20Z`, `50/53` green) and PR `#970` (`47985849243`, `05:52Z`, `52/53` green — waited `62` minutes before starting its final heavy job and missed the 90-minute timeout by ~60 seconds) were both evicted by `checks_timed_out`, wasting thousands of runner-minutes and yielding `0` merges.
- **Controlled Two-Phase Zero-Contention Batches (same 60-runner pool, same 53 required checks):**
  - Wave A (`0` competing PR CI, 3 `merge_group` entries from Minute 0): `#1025` merged in **32 min** (`06:24Z`), `#970` merged in **47 min** (`06:41Z`).
  - Wave B (`0` competing PR CI, 3 `merge_group` entries from Minute 0): `#1030`, `#1007`, and `#1016` ALL merged **3/3 cleanly (`54/54` green, `0` evictions)** in **51–60 min** (`07:55Z -> 08:55Z`).

## Proposed rule

1. **Two-Phase CI / Merge-Queue Alternation:** On any repository with a finite CI runner pool and a merge-queue check timeout (`T_timeout`), the board MUST alternate strictly between two phases:
   - **Phase 1 (PR CI Wave):** When `mergeQueue` has `0` active entries, push/re-run `pull_request` CI for up to `W_pr` ready PRs.
   - **Phase 2 (Merge-Queue Drain):** Once enough PRs are green, hold ALL new `pull_request` pushes/reruns and enqueue at most `W_mq` PRs into `merge_group` from an empty runner pool, where `W_mq` satisfies:
     `W_mq * (runner_minutes_per_entry / pool_concurrency) + critical_path_job_minutes <= 0.70 * T_timeout`.
     (For MLV-App: `pool=60`, `750` runner-min/entry, `T_timeout=90m` -> `W_mq <= 3`.)
2. **No blind `--auto` pileup:** Auto-merge must not enqueue a `4th+` entry or push competing `pull_request` commits while a `merge_group` wave is active unless `T_timeout` has been sized to absorb the combined queue wait.
3. **Flake isolation without PR-CI re-burn:** When a `merge_group` entry fails solely on a verified unrelated CI flake while its `pull_request` head checks remain green, re-enqueue it in the next Phase 2 wave without re-running `pull_request` CI.

## Close condition

Steward adjudicates alongside `merge-gate-requires-tip-scoped-legs-r1.md`; boards record `pool_concurrency`, `runner_minutes_per_entry`, `T_timeout`, and derived `W_mq` in their CI/hub config and enforce Phase 1 / Phase 2 gating before `git push` and `enqueuePullRequest`.
