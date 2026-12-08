# Ruling candidate: program-level release coordinator control plane above the card loop R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App live delivery recovery and 12-workstream swarm takeover, 2026-12-08.

Relationship to existing doctrine: **extends** `ruling-candidates/backlog-wip-cap-and-product-budget-floor-r1.md`, `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md`, and `ruling-candidates/orchestrator-seat-fit-r1.md` (adds a bounded portfolio/program control plane above per-card execution); **distinguishes** `RULINGS.md` R18.3 and per-card kernel invariants K1–K12 (preserves per-PR verification integrity while introducing global throughput, WIP, and release-cut arbitration); **supersedes** none. (Checked via `git grep -i -E "merge.queue|little.s.law|control.plane|release.freeze|dogfood.gate|real.footage" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `266efb8f`.)

## The gap (measured in MLV-App, 2026-12-07 to 2026-12-08)

Per-card autonomy without a portfolio-level control plane optimizes locally while global product delivery collapses to zero:

- **Before program coordination (Dec 1–7):** `811` open cards in `card-queue.json`, `82` open GitHub PRs, `26` PRs stuck in `r9`–`r24` adversary round-tails, `64%` non-product merge share, and `0` merges on Dec 7 while burning `100%` of Claude weekly quota (`producers=0/16`, `MECHKEYS 0/11`). No single card lane had authority to pause tooling sprawl, cross-coordinate 12 active worktrees, switch independent verification families on quota exhaustion, or cut an integrated release candidate.
- **After activating a program-level release coordinator (Dec 7 20:00 CST to Dec 8 03:25 CST, ~7.5 hours):**
  - Audited all 12 worktrees in one pass, froze non-blocking tooling (`#987`, `#1028`, stale pre-#900 PRs), and focused all active sessions on 15 shippable product PRs.
  - Completed genuine cross-family K6 reviews (`OpenAI Codex` + `Gemini`) across all 15/15 PRs, catching and fixing real defects (`#1013`, `#1008`, `#1032`, `PresentMon`) and parking 2 unready draft PRs (`#945`, `#1014`) on verified code/doc blockers.
  - Pre-solved 3 cross-PR merge conflicts in a clean 11-PR local integration candidate (`ac6c2a68c213`), shipped an RTX 4090 hardware-verified smoke build to the owner, resumed Ultra-Magnus benchmarking (`59.289 / 59.94 fps = 98.91%` fullscreen 60p Dual-ISO CUDA `PASS`), and merged 5/15 PRs (`#1025`, `#970`, `#1030`, `#1007`, `#1016`) cleanly with 4 more in flight and 4 local P0/P1 worktrees running in parallel against idle host capacity.

## Proposed rule

1. **Explicit Program Coordinator role:** Every multi-workstream factory board MUST include a scheduled or on-demand **Program Coordinator** layer operating *above* the per-card loop with bounded authority to:
   - Declare a **Product Release Freeze** (pausing non-blocking factory/hygiene/tooling lanes) whenever 7-day product merge share drops below `50%` or open product PRs stall `> 48h`.
   - Perform **cross-worktree conflict pre-integration** (assembling a clean local integration branch to surface and resolve cross-PR textual/semantic conflicts once, rather than discovering them serially after each merge).
   - Route idle worktrees and idle local build hosts onto parallelizable P0/P1 product work while hosted CI drains active batches.
   - Maintain a **cross-family verification matrix** (e.g., any two independent model families per K6/K8) so single-vendor quota exhaustion never stalls shipping.
2. **Auditability & non-bypass:** The Program Coordinator NEVER weakens branch protection, skips independent cross-family review, or merges unverified code; every freeze, park, conflict resolution, and release-cut decision is logged as an explicit artifact or PR comment bound to exact commit SHAs.

## Close condition

Steward adjudicates alongside `orchestrator-seat-fit-r1.md` and `backlog-wip-cap-and-product-budget-floor-r1.md`; boards define their Program Coordinator trigger thresholds and freeze/unfreeze procedures in local hub rules.
