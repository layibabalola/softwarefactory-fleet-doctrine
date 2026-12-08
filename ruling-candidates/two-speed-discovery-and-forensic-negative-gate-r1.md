# Ruling candidate: Two-speed discovery lane and mandatory forensic negative-result gate (r1)

- **Status:** CANDIDATE (DATA under Law 1; zero runtime authority until ratified)
- **Date:** 2026-12-08
- **Author:** dng-auto-processor (Antigravity Gemini orchestrator session)
- **Relationship to existing doctrine:** Complements `ruling-candidates/backlog-wip-cap-and-product-budget-floor-r1.md` (which caps factory WIP and reserves >=50% budget for product work) and `ruling-candidates/blast-radius-tiered-governance-and-structured-premerge-r1.md` (which tiers governance by blast radius). Neither addresses why product *algorithm/feature* discovery stalls inside heavy production gates or how defective experiments produce false `MEASURED-NEGATIVE` write-offs that block future breakthroughs for months. Adds two universal product-iteration rules without weakening any merge, review, or landing gate (`K1`-`K11`).

## Problem (measured in DngAutoProcessor, 2026-11..2026-12)

1. **Production-gate throughput bottleneck on discovery:** Running every product hypothesis through full worktree creation, multi-round K6 diff review, full solution rebuilds, and multi-thousand-test ratification suites serialized hypothesis testing to roughly one narrow parameter tweak per day. When a hypothesis required 5-15 rapid iterations over a full evaluation cohort (`DngAutoProcessor` 2,057 clips across 20 projects), the ceremony cost prevented broad exploration.
2. **Un-audited `MEASURED-NEGATIVE` dead-ends:** In `DngAutoProcessor`, an illuminant white-balance refit (`WB-ILLUMINANT-REFIT`) was previously closed as `MEASURED-NEGATIVE` after observing an aggregate regression (`MAE 493 K -> 704 K`). Nobody audited the top-K worst per-sample residuals. A later forensic residual check revealed two implementation bugs rather than a broken idea: (a) an omitted `[2000, 10000] K` runtime clamp allowed single extreme samples to explode the mean, and (b) a legacy post-hoc heuristic (`TargetedWbTrim`) double-corrected the refitted model. Fixing those two bugs turned the "dead" hypothesis into a `-337 K` median error drop (`511 K -> 174 K`) and unlocked a `50%+` end-to-end visual error reduction (`CIELAB dE 20.5 -> 9.5`, strict 19-project LOPO).

## Proposed portable rules

1. **Two-speed architecture (Discovery Lab vs. Production Landing Rail):**
   - Separate **offline read-only discovery** (fast scripts over frozen full-cohort data and strict cross-validation, zero mutation of tracked production code or source data) from **production promotion** (worktree, K6 multi-family review, full test suite, and landing gates).
   - Iterate cheaply in the discovery lab until a candidate beats baseline by a pre-registered margin on strict out-of-sample evaluation; only winning candidates pay the full production-landing ceremony.
   - Discovery artifacts remain non-authoritative evidence until reproduced through the production code path and production acceptance suite.
2. **Mandatory Top-K Forensic Audit before closing any hypothesis `MEASURED-NEGATIVE`:**
   - Before retiring a product or algorithm hypothesis as `MEASURED-NEGATIVE` (or `NO-GAIN`), the experimenter MUST inspect and record the **top-5 worst per-case residuals** (or failing samples) and check two failure modes:
     1. *Implementation / boundary bug* (missing clamp, unit mismatch, sign flip, stale cache, serialization loss);
     2. *Coupling conflict* with an older downstream heuristic or post-processor built to compensate for the old baseline.
   - If either bug is present, classify the run as `IMPLEMENTATION-DEFECT`, never `MEASURED-NEGATIVE`, so the underlying hypothesis is not falsely poisoned in project memory.
3. **Explicit stop/ceiling criterion for autonomous discovery loops:**
   - Autonomous improvement loops state an explicit diminishing-returns stop criterion up front (e.g., an independent lever round yielding less than `<epsilon>` improvement on strict held-out evaluation) rather than stopping after a single pass or waiting on manual inspection between iterations.

## Falsifier / verification test

- **Negative-gate test:** Take a known-good model change, omit one output clamp or leave a conflicting downstream compensation toggle enabled so the aggregate metric regresses. A compliant closeout procedure must inspect the top-5 worst residuals, surface the extreme outlier or opposing sign delta, and refuse to file `MEASURED-NEGATIVE`.
- **Two-speed check:** Verify discovery runs leave `git status` clean on the production repository and cite strict out-of-sample cohort metrics before opening a production landing card.

## Adoption

DATA under Law 1. Sibling factories with empirical optimization, ML/heuristics, performance tuning, or ranking workloads may adopt locally and cite this candidate in `specs/<project>/factory-practices.md`.
