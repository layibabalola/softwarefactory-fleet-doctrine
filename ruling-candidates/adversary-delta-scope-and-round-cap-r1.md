# Ruling candidate: delta-scoped adversary re-audits and hard round convergence cap R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App 12-workstream cross-session audit, 2026-12-07 (convergent with AirMyPC `73326db9` and Agent Bridge `e6c5566b`, same date).

Relationship to existing doctrine: **extends** `specs/fleet-factory-kernel/profiles/code.md` r11 (`Acceptance evidence (K5)` and `Budgets`), `specs/mlv-app/factory-practices.md` P4, `airmypc/20261207-separate-production-defects-from-synthetic-test-escapes`, `airmypc/20261207-enforce-r19-sol-default-and-cap-design-scope`, and `agent-bridge/20261207-forbid-open-ended-contracts-and-cap-preflight-rounds`; **supersedes** none. (Checked via `git grep -i -E "round.tail|delta.scope|adversary.*cap" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `7a74d41a`: no prior ruling candidate addresses adversary re-audit delta scoping or round convergence caps.)

## The gap (measured across three independent boards)

1. **MLV-App (2026-12-07):** `reconciler-stuck.json` holds **26 active `round-tail` cards (`r9`–`r24`)** — including PR `#962` (`r24`), PR `#970` (`r24`), PR `#868` (`r24`), PR `#982` (`r22`), PR `#987` (`r18`, pass 26), PR `#1008` (`r17`, 6,794-line / 395 KB full-PR re-audit taking 655 s for a 6-file fix delta), and PR `#1016` (`r14`). Re-auditing the entire PR diff on every pass discovers new edge-case majors faster than builds complete. Worse, static/allowlist constraints (e.g. MLV-App's spliced-body write scan in `BACHELOR-PRESENTMON-SWEEP-UNREACHABLE-1` r2 pass 4 A1) are invisible to the adversary prompt, producing unfixable `introduced=true` blockers.
2. **AirMyPC (`73326db9`, 2026-12-07):** Five items with zero production defects were parked/closed on synthetic test-adequacy escapes; product commits dropped to `2/21` (`9.5%`) with `0` READY / `42` HELD rows.
3. **Agent Bridge (`e6c5566b`, 2026-12-07):** Weekly scorecard acceptance fell monotonically across four RED scorecards (`100% -> 80% -> 60% -> 40% -> 20%`) with `5.46` decision files per merge as open-ended contracts let adversarial review invent unbounded synthetic mutants.

## Proposed rule (for `code` profile / board instances)

1. **Delta-scoped re-audits after pass 1:** Pass 1 audits `base..HEAD` against the bound acceptance contract. Pass `k >= 2` audits **only** `prevReviewedHead..HEAD` plus verification of previously OPEN findings. Pre-existing issues outside the delta open a separate follow-up card unless they prove a concrete production invariant breach on the shipped behavior.
2. **Hard convergence cap (3 fix rounds):** A PR that does not converge within **3 review-fix rounds** triggers mandatory adjudication (split landable core, descope, accept documented `DISTINGUISH` residuals, or close) instead of dispatching `r4..r24`.
3. **Separate production defects from test-fixture / synthetic-mutant findings:** Production code that passes behavioral acceptance and declared contract checks must not be blocked on reviewer-invented unreachable mutants or test-wrapper tweaks; route test-only hardening to a bounded follow-up.
4. **Inject hard static/allowlist invariants into verifier prompts:** Every repo-enforced static rule (spliced-body allowlists, API restrictions, NA rules) that constrains the diff must be declared in the verifier's rubric so reviewers do not demand forbidden primitives as blocking fixes.

## Close condition

Steward adjudicates alongside `adjudications/factory-kernel/mlv-app.md`, `airmypc`, and `agent-bridge` filings under kernel §5; boards publish `ADOPT` / `DISTINGUISH` / `REJECT` in `specs/<project>.md`.
