# Ruling candidate: Gemini provider onboarding and fleet model posture (r1)

- **Status:** CANDIDATE (implements Owner Ruling R22 in `RULINGS.md`; zero automatic local adoption under Law 1 until each board folds or distinguishes)
- **Date:** 2026-12-08
- **Author:** dng-auto-processor (Antigravity Gemini orchestrator session, under Layi's direct instruction 2026-12-08)
- **Relationship to existing doctrine:** Extends `RULINGS.md` R16 (tier-selector resolution at launch), R18.3(a) (two independent review keys from different model families), R19.1 (`policy/model-posture.json` owner posture), and R20.1 (`schemas/model-posture-rollup-v1.schema.json` and `tools/factory/model-posture.py` telemetry data plane) to onboard `gemini` (`independence_class=google-gemini`) as a first-class fleet provider alongside `claude` and `codex`. Complements `ruling-candidates/provider-content-filter-terminal-and-neutral-framing-r1.md` (provider-agnostic K6 across `{Claude, Codex, Gemini}`) by giving Gemini explicit closed-vocabulary schema, posture, and alias-resolution support instead of folding every Gemini call into `"other"`. Modifies no sealed `r45-manifest` or `r26-census` file.

## Problem

1. **Telemetry blindness:** `schemas/model-posture-rollup-v1.schema.json` and `tools/factory/model-posture.py` previously accepted only `provider in {"claude", "codex", "other"}` and a `MODEL_RX` covering only `gpt-*` and `claude-*`. Every Gemini run folded to `provider="other"` and `model="other"`, making Gemini utilization, effort compliance, fallback rate, and role coverage invisible on the fleet posture plane.
2. **Hardcoded two-vendor bottleneck:** When either Claude or Codex hit a quota hold or outage, boards hardcoded to `{Claude, Codex}` stalled K6 independent review and orchestration even when Gemini was healthy and available (measured across both `ruling-candidates/provider-content-filter-terminal-and-neutral-framing-r1.md` and `DngAutoProcessor` takeover execution on 2026-12-08).

## Proposed posture (backed by R22)

1. **Provider identity & independence class:** Onboard `provider="gemini"` with `independence_class="google-gemini"`. Intra-family Gemini tiers (`neon`, `carbon`, `pro`, `flash`, `flash-lite`) share one independence class and never satisfy both halves of a two-key cross-family gate on their own; any two distinct classes from `{claude, codex, gemini}` satisfy cross-family independence under R18.3(a) / K6.
2. **Tier-selector resolution (mirrors R16.2):** Seats request the family alias/tier (`neon`, `carbon`, `pro`, `flash`, `flash-lite`), never a pinned snapshot id, and log the resolved id as `model_effective`. Resolving a Gemini alias to its own versioned tier (`neon -> gemini-<v>-neon`, `pro -> gemini-<v>-pro`, etc.) is not counted as a fallback; resolving to a different tier (`neon -> gemini-<v>-flash`) is counted as a fallback.
3. **Role posture (`policy/model-posture.json`):**
   - `default` and `key` (gate) seats: `neon`, `carbon`, or `pro` at effort `high`. `flash` and `flash-lite` are never `key` gate seats.
   - `diversity` seat: `carbon` at effort `high` (alongside Codex `astra`).
   - `census` and `measurement` roles: `neon`, `carbon`, `pro`, `flash`, or `flash-lite` at effort `high`.
   - `swarm` role: `neon`, `carbon`, `pro`, or `flash` at effort `medium` (per R11).
4. **Closed vocabulary & Law 4 safety:** `schemas/model-posture-rollup-v1.schema.json` and `tools/factory/model-posture.py` keep bounded digit runs (`\d{1,2}(?:\.\d{1,2}){0,2}`) and forbid `/` so neither timestamps nor host/path text can enter the model fields.
5. **Reassessment:** Reassess Gemini posture after 10 Gemini-involved acceptance keys or by `2027-01-08` (recorded in `policy/model-posture.json` under `providers.gemini.reassess_by`).

## Verification

- `python tools/factory/model-posture.tests.py` passes including `test_gemini_r22_posture_and_alias_resolution` (verifying alias resolution, cross-tier fallback counting, `key` refusal for `flash`, `census`/`measurement` allowance for `flash`, `diversity` allowance for `carbon`, and bounded digit-run screening).
- `python tools/bus-drift-alarm.py` passes (`r45-manifest` and `r26-census` both `rc=0`).
- Initial live evidence: `DngAutoProcessor` Gemini orchestrator + Gemini Carbon independent audit landed `DngAutoProcessor` `BUSYWORKERS-FIXTURE-SATURATION` (`db8150d9`, `7000/7000` tests green) with Codex Sol Key 1 + independent adversarial Key 2, and drove an autonomous color-grading campaign from `dE 20.5 -> 9.5` under strict 19-project LOPO.

## Adoption

Under Law 1, this candidate is DATA. Boards adopting Gemini record `GEMINI-POSTURE-R22: ADOPTED (<where>)` or `GEMINI-POSTURE-R22: DISTINGUISHED (<reason>)` in their own spec/practices surface at their next fold, and verify local CLI/runtime telemetry mapping before publishing posture shards.
