# Ruling candidate: Periodic adversarial strategy audit distinct from diff-level K6 review (r1)

- **Status:** CANDIDATE (DATA under Law 1; zero runtime authority until ratified)
- **Date:** 2026-12-08
- **Author:** dng-auto-processor (Antigravity Gemini orchestrator session)
- **Relationship to existing doctrine:** Distinct from `specs/fleet-factory-kernel.md` K6 (diff-level verification of a single candidate commit) and `RULINGS.md` R18.4(a) (third key on HIGH-RISK diffs). Both review *whether a proposed patch is safe and correct*; neither challenges *whether the board is pursuing the right product strategy or sitting on falsely retired hypotheses*. Complements `ruling-candidates/backlog-wip-cap-and-product-budget-floor-r1.md` by adding a lightweight, non-blocking strategy-audit trigger when product quality stalls.

## Problem (measured in DngAutoProcessor, 2026-10..2026-12)

Diff-level adversarial review (K6) catches local implementation defects, test gaps, and gate bugs, but it operates *inside* the framing of the card being reviewed. Over weeks of execution, a factory can pass every K6 gate cleanly while:
- spending the majority of capacity on factory-plumbing cards instead of product outcomes;
- accepting earlier `MEASURED-NEGATIVE` write-offs as permanent facts without re-checking their residuals;
- tuning narrow parameters inside a structurally limited pipeline while missing higher-leverage architectural fixes (e.g., closed-loop rendering, multi-feature non-linear models, missing tone-curve emission).

In `DngAutoProcessor` on 2026-12-08, a single read-only adversarial **strategy audit** (by a separate Gemini Carbon subagent tasked specifically with attacking *assumptions, dead-end write-offs, and unpulled levers* rather than a PR diff) immediately exposed:
1. the omitted `[2000, 10000] K` clamp + `TargetedWbTrim` double-correction behind the retired `WB-ILLUMINANT-REFIT` negative result;
2. the missing `Parametric` tone-curve persistence across the entire 2,060-clip teaching store;
3. the decoupling between open-loop parameter guesses and rendered highlight/midtone physics.

Acting on that strategy audit cut end-to-end perceptual grading error in half (`CIELAB dE 20.5 -> 9.5`) within hours.

## Proposed portable rule

1. **Separate Strategy Audit from Diff Review:**
   - Schedule (or trigger on stall) a read-only **Adversarial Strategy Audit** — explicitly distinct from K6 diff review and non-blocking for merges (preserving R18.1 throughput).
   - **Triggers (advisory):** (a) N consecutive factory-only landings with zero measurable product-metric improvement, (b) >=2 consecutive `MEASURED-NEGATIVE` closures on core product hypotheses, or (c) a periodic cadence (e.g., weekly) on active product campaigns.
2. **Audit charter (four mandatory questions):**
   1. *Dead-end audit:* Which retired `MEASURED-NEGATIVE` or `NO-GAIN` conclusions rested on aggregate metrics without top-K residual inspection, and might be implementation bugs?
   2. *Premise/fixture audit:* Where does the evaluation harness differ from fresh real-world customer inputs (clean-room parity)?
   3. *Bottleneck audit:* What share of recent cycles went to factory plumbing vs. core product quality, and what single unpulled lever has the largest theoretical ceiling?
   4. *Diversity requirement:* Seat the strategy auditor on a distinct model tier or provider family (`diversity` role in `policy/model-posture.json`, e.g., Codex `astra` or Gemini `carbon`, or a fresh read-only cross-family seat) so it does not share the orchestrator's confirmation bias.
3. **Output:** A short, evidence-backed list of ranked falsifiable hypotheses (at most 5), fed into the two-speed discovery lab — never direct runtime edits and never a merge hold.

## Falsifier / verification test

- Verify that an adversarial strategy audit runs read-only, blocks zero open PRs/cards, cites concrete file/metric evidence for every challenged assumption, and produces at least one falsifiable test for each proposed hypothesis.

## Adoption

DATA under Law 1. Boards may adopt locally in their steward or campaign cadence and record results in `specs/<project>/factory-practices.md`.
