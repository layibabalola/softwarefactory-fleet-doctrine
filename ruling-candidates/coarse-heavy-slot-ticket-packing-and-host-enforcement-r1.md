# Ruling candidate: coarse heavy-slot ticket packing and host-wide enforcement R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: Adobe Document Cloud Ingester (`adobe-ingester`) `Global\HeavySlot` contention and Playwright E2E timeout root-cause audit on VIRTUAL-TEN, 2026-12-07..08.

Relationship to existing doctrine: **extends** `ruling-candidates/on-demand-quiet-lease-r1.md` (host-level gate discipline for shared multi-repo boxes) and `ruling-candidates/merge-queue-two-phase-wip-admission-control-r1.md` (Little's Law admission control on finite compute pools); **extends** Kernel K8 ("Capacity never stalls the factory"); **supersedes** none. (Checked via `git grep -i -E "heavy.slot|ticket.pack|max.hold|cpu.settle|unmanaged|vstest" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `d1160bea`.)

## The gap (measured on VIRTUAL-TEN, 2026-12-07..08)

`Global\HeavySlot` (`heavy-slot 1.1.0`, `x1` shared slot) is shared across multiple autonomous repos (`adobe-ingester`, `topbuilder`, `sage300`). Three structural failure modes turned 15-minute PR verifications into 6–26 hour stalls:

1. **Fine-grained per-leg queueing multiplies wait time:** Splitting one PR's verification into 5–8 separate `heavy-slot` tickets (`build`, `smoke`, `release`, `next`, `e2e-order`, `e2e`, `mutants`, `falsify`) forced the PR to rejoin the back of a 30–60 minute FIFO queue between every leg. Under active sibling load (`sage300` holds of 60+ min, `topbuilder` holds of 20–338 min), 6 tickets meant 4–8 hours of pure queue wait for 12 minutes of CPU work.
2. **Unmanaged sibling CPU storms invalidate timing-sensitive browser E2E inside a held slot:** During PR `#98` (`p2-rest`), `adobe-ingester` held `Global\HeavySlot` cleanly, yet 4 Playwright Chromium E2E tests (`e2e`) and 1 `e2e-order` test timed out because an unmanaged sibling `TopBuilder` `vstest` process ran concurrently outside `heavy-slot`, saturating host CPU. When re-run under low background load, all 58/58 E2E tests passed 100% with zero code changes.
3. **Warn-only `--max-hold` permits multi-hour starvation:** `topbuilder:disk:archive-1-3-resume2` held `Global\HeavySlot` for 338 minutes (past warn-only `--max-hold 300m`) while `adobe:pgh:p3-release` waited ~6 hours; later `sage300:pstageub-setup:verify-v1` held the single slot >63 minutes at 6% CPU / 0 disk queue while 3 PR test tickets queued behind it.

## Proposed rule

1. **Coarse ticket packing (1–2 tickets per PR):** A PR's verification MUST pack contiguous compatible phases (e.g., Release build + surface hash check + Release suite + targeted Debug shards + Playwright E2E) into **1 consolidated `heavy-slot` ticket** (at most 2 when an optional 30+ minute legacy shard is run separately), avoiding redundant superset legs (never run a `smoke` shard inside the same ticket that runs its strict superset).
2. **Host-wide mandatory `heavy-slot` compliance:** Every autonomous repo on a shared host MUST route all builds, test suites, mutation runs, and disk-intensive maintenance jobs through `Global\HeavySlot`. Any direct `dotnet test` / `vstest` / heavy maintenance bypass on a shared host is a defect against sibling determinism.
3. **CPU settle gate + isolated retry for timing-sensitive browser E2E:** Before launching headless browser E2E legs inside a held ticket, the runner SHOULD verify host CPU settles below a configurable threshold (e.g., `<35%` for 5s) and SHOULD support re-running a single flaked E2E leg (`-Mode e2e-only`) without invalidating already-passed Release/unit legs at the exact same `HEAD` SHA.
4. **Hard-bounded hold ceilings for maintenance/idle tickets:** Maintenance or setup jobs MUST chunk to `<=20–30 min` per ticket and yield between chunks; the host `heavy-slot` gate SHOULD enforce (not merely warn on) `--max-hold` or idle-holder timeouts so a wedged 6%-CPU holder cannot block the fleet indefinitely.

## Close condition

Steward adjudicates alongside `on-demand-quiet-lease-r1.md`; shared-host boards migrate multi-leg PR runners to 1–2 consolidated tickets per PR, audit sibling scripts for unmanaged `vstest`/`dotnet` bypasses, and upgrade host `heavy-slot` from warn-only to bounded-hold enforcement.
