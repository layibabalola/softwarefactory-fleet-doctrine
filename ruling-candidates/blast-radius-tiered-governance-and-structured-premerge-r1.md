# Ruling candidate: blast-radius tiered governance and structured pre-merge contracts R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: Adobe Document Cloud Ingester (`adobe-ingester`) PRs `#83`–`#99` governance-overhead and `Test-PreMerge.ps1` prose-rejection audit, 2026-12-07..08.

Relationship to existing doctrine: **extends** `ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md` (adds concrete `.NET` `#if DEBUG` vs Release blast-radius tiering and structured PR pre-merge gate schema) and `ruling-candidates/adversary-delta-scope-and-round-cap-r1.md`; **complements** `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md`; **preserves** R3 (cross-family independence), R18.3(d), and hard safety/privacy invariants; **supersedes** none. (Checked via `git grep -i -E "blast.radius|tier|prose.regex|structured.premerge|mutant|IL.guard" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `d1160bea`.)

## The gap (measured in `adobe-ingester`, 2026-11-28..2026-12-08)

Applying identical maximum-assurance machinery to every slice regardless of blast radius produced severe meta-work inversion without accelerating shipped product value:

1. **Unwired `#if DEBUG` slices bore Tier-1 Release verification costs:** Across PRs `#83`–`#96` (14 PRs, 9 days), `acquire-next` accumulated +11,128/-740 `#if DEBUG` product LOC vs +24,285/-922 test LOC, 268.1 MB (12,986 files) of gate artifacts, 95 Codex runs, custom IL-walking guards, and per-PR mutation campaigns (`#91` burned 5 consecutive Codex rounds r3–r7 debugging its mutant driver rather than product code) — while `IsWired` remained `false`, Release bits were untouched, and **0 live bulk downloads** shipped.
2. **Prose regexes in `Test-PreMerge.ps1` caused repeated false merge refusals:** Mechanical pre-merge checks scanning free-form PR body prose rejected valid PRs on `#85` (quoted `"ACK REQUIRED"`), `#88`/`#97` (naming an off-repo tool file on a line containing "changed"), and `#98` (naming `OfflinePathGate.cs` in a sentence reading `Zero overlap with OfflinePathGate.cs` on a line also containing `6 files changed`), requiring manual prose wordsmithing while proving zero code safety.
3. **Reviewers spent rounds on speculative offline models refuted immediately by 10-second live probes:** `#89`'s merged A-7 assumption was refuted 1 hour after merge by `FI-HOP2` (206/206 docs); `D0` live discovery overturned multiple unit-tested UI label assumptions in minutes; and an adversarial review of the consolidated roadmap uncovered 5 live-execution landmines (25.25h rolling cap, 24h hold on `exit 37`, 10s transfer timeout on large PDFs, exact `fileSize` check, and page/host clock skew) that 14 offline hardening PRs had never exercised.

## Proposed rule

1. **Two-tier blast-radius verification policy:** Classify every PR mechanically from its diff + Release surface delta:
   - **Tier 1 (Release surface, security/privacy boundary, OS containment, or live-activation flip):** Full cross-family Codex falsification, full Debug + Release suites, Release surface hash audit, and targeted mutation/falsifier proofs where warranted.
   - **Tier 2 (`#if DEBUG`-only, byte-identical Release surface, non-activated plumbing or tests):** Bounded 1-pass Codex adversarial review (`gpt-6.1-sol`), 3-seat review, Release surface equality check, and targeted subsystem test suites — **no** custom per-PR mutant harnesses or new IL-walking meta-guards. Reserve full end-to-end live verification and full legacy suites for the activation PR (`IsWired = true`) and live dogfood milestone.
2. **Structured machine-readable pre-merge gate block:** Replace free-form prose regexes (`VERDICT: UNSAFE` substring scans, `"changed"` + filename heuristics) in pre-merge scripts with a delimited structured JSON/YAML gate manifest (binding `head_sha`, `review_legs[]`, `test_runs[]`, `release_surface_sha256`, and `off_repo_refs[]`). Free-form narrative explanation outside the structured block MUST NEVER trigger a mechanical pre-merge refusal.
3. **Mandatory live-probe / dogfood milestone budget:** Any multi-PR feature that has shipped `>=3` consecutive PRs behind an unwired flag (`IsWired = false`) MUST halt further offline meta-hardening and schedule a bounded live-probe + activation slice before adding new internal guard PRs.

## Close condition

Steward adjudicates alongside `kernel-prose-separation-and-proportional-keys-r1.md`; adopting boards declare Tier-1 vs Tier-2 triggers in `factory-config.json`, migrate `Test-PreMerge` checks from prose regexes to a structured gate block, and track wired-delivery share + live dogfood latency alongside test pass counts.
