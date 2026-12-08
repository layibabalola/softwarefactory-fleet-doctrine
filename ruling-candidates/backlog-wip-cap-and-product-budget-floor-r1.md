# Ruling candidate: backlog WIP cap, intake backpressure, and product-budget floor R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App 12-workstream cross-session audit, 2026-12-07 (extending `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md` and `ruling-candidates/governance-as-output-r1.md`; convergent with `airmypc/20261207-sidefinding-requires-master-evidence-before-design` and `agent-bridge/20261207-throughput-gates-must-not-starve-critical-path-mvp`).

Relationship to existing doctrine: **extends** `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md` (adds concrete intake-control mechanisms to the measurement instrument), `ruling-candidates/governance-as-output-r1.md` (operationalizes anti-fixpoint backpressure), and `specs/mlv-app/factory-practices.md` P2 (pairs evidence-based retirement with intake caps); **distinguishes** `mlv-app/20261206-review-capacity-goes-to-the-users-features-first` (broadens from review capacity to total card/PR intake and WIP limits); **supersedes** none. (Checked via `git grep -i -E "wip.cap|intake.guard|fixpoint|product.share" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `7a74d41a`.)

## The gap (measured in MLV-App, 2026-12-07)

`product-share-is-the-fixpoint-instrument-r1.md` proved that a factory can pass governance checks while redirecting almost all capacity onto itself. MLV-App's 2026-12-07 measurements show how this persists even after adopting a live roadmap and evidence-based retirement:

- **Queue inflation:** `card-queue.json` reached **811 open cards** (`387` unclassified, `180` factory, `105` hub-tooling, `33` ci-flake, `13` hygiene, `70` product — of which ~55 are misclassified `VENUE-*`/`DVE-*`/`HUB-*` harness items, leaving only ~12–15 true user-facing product tasks).
- **PR pileup:** **82 open GitHub PRs** (30+ factory/CI/venue PRs, 25+ superseded/parked stale DIRTY branches back to `#397`, 5 dead Dependabot PRs, and only ~14 active end-user product PRs).
- **Throughput inversion:** Dec 1–6 landed `25` PRs (`16/25` = `64%` tooling/CI/venue vs `9/25` = `36%` product); Dec 7 landed `0` PRs while queuing `23` new cards and burning `100%` of Claude's weekly quota (`3,550` lane receipts in 7 days).

## Proposed rule

1. **Strict product-vs-tooling taxonomy gate:** Queue admission must verify that `kind=product` cards touch user-facing product behavior (`src/`, `platform/`, release packaging, or user docs). Harness, venue, CI-flake, and hub-tooling cards must never enter `kind=product` or the product roadmap count.
2. **Open-PR & tooling-card WIP cap (intake backpressure):** When open non-product PRs exceed `10` OR 7-day product merge share falls below `50%`, the dispatcher refuses new factory/hygiene/tooling cards unless they directly unblock an active release-critical product PR or fix a measured P0 host/broker outage (e.g. HeavySlot starvation).
3. **Side-finding evidence gate (convergent with AirMyPC):** Review advisories and side findings file as `HELD` backlog notes and cannot consume a producer slot without a current-master user-visible failure or explicit release-blocker tag.
4. **Automated stale-PR retirement sweep:** Any PR that has been `DIRTY` and superseded/parked for `> 14 days` is automatically flagged for deterministic closure with an audit comment linking the superseding PR or ruling, preventing 80+ PR board rot.

## Close condition

Steward adjudicates alongside `product-share-is-the-fixpoint-instrument-r1.md` and `governance-as-output-r1.md`; boards adopt concrete numeric WIP caps in their local instance config and report product merge share in `metrics/product-share-lines.jsonl`.
