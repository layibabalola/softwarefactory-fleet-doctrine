---
schema: ruling-candidate.v1
id: multi-model-ceiling-triangulation-and-promotion-discipline-r1
origin_project: dng-auto-processor
written_utc: 2026-12-09T22:52Z
author: dng-antigravity-gemini-orchestrator
status: CANDIDATE
scope: universal-fleet
---

# Ruling Candidate: Multi-Model Ceiling Triangulation, Zero-Trust Metadata Audit, and Pure-Architecture Promotion Discipline

## Problem (Measured Across DngAutoProcessor V7 → V10 Multi-Model R&D Sprint)

1. **Single-model local plateaus:** A single model family frequently plateaus on complex algorithmic or physics tasks and prematurely declares a ceiling, missing large clean gains reachable from a different perspective (e.g., fast visual-physics exploration vs deep nonlinear transfer-curve derivation vs cross-family adversarial synthesis).
2. **Untrusted input metadata assumptions:** Camera/container headers (such as DNG EXIF `DateTimeOriginal`, `FNumber`, `ISO`, `ExposureTime`, `AsShotNeutral`) are routinely assumed accurate and complete; building production features on unverified metadata creates silent fragility and train/serve skew.
3. **Research-vs-production promotion bloat:** High-dimensional ML stacks built on cached research features can post a marginal headline win (`0.02` median error) while introducing breaking store migrations, train/serve skew, and regressions across individual evaluation groups.
4. **Isolated item scoring vs group coherence & visual blind spots:** Scoring items independently leaves major signal unused when real-world inputs arrive in correlated groups (e.g., consecutive clips in one shoot/scene), while scalar median metrics mask catastrophic visual edge cases (e.g., clipped white previews blinding Stage-2 color sensors on `< 1%` of clips).
5. **Silent subagent / script stalls:** Unbounded `O(m^3)` clustering loops or buffered pure-Python scripts in long-running subagents can stall silently for 60–90 minutes with zero log progress.

## Evidence (Strict 19-Project LOPO, 2,059 Authentic ACR Renders, December 2026)

- **Multi-model relay convergence (`V9 → V10`):**
  - `V9` baseline: `med dE = 7.97`, `p90 = 17.09`, `mean = 9.48` (Tungsten `9.53`, HighKey `10.44`, Dark `8.52`).
  - Pass-1 Coordinator (`V10-R2`): `7.57 / 15.87 / 9.03`.
  - **Hydrogen** (`flash`, pure-physics nonlinear ACR fixed-point + Gray-Pixel WB + foliage-safe Tint + zero-EXIF Huber scene-block pooling): **`7.44 / 15.80 / 8.94`** (Tungsten `9.00`, HighKey `7.96`, Dark `7.27`, `16/20` project folders / `15/19` canonical shoots improved).
  - **Carbon** (`pro`, independent pure-physics run): `7.44 / 15.71 / 8.94`.
  - Pass-2 Synthesis (`V12-Pass2`, adding Stage-2 `s1_jpg` ML + graph fusion): `7.45 / 15.72 / 8.88`.
  - **Codex** (`gpt-6.2-sol`, two independent specialists — Color & Exposure Frontier): confirmed the Color/Graph ceiling and hit `7.42 / 15.53 / 8.84` on Exposure (regressing `7/19` shoots by `>0.05`).
  - Four distinct model tiers/families converged within **`0.02 dE`** (`7.42–7.44`), proving a genuine empirical ceiling on current features.
- **Zero-trust EXIF audit (`n = 2,059`):** `DateTimeOriginal` present on `0/2,059` (`0%`), `FNumber` on `291/2,059` (`14%`), `AsShotNeutral` limited to 13 coarse presets (`r = -0.019`), and `EV(ISO, Shutter)` had `r = -0.003` vs V10 residual. Zero EXIF headers were shipped.
- **Promotion discipline:** Pure-physics V10 captured **~90% of the entire multi-model gain** (`7.97 → 7.44`, `p90 17.09 → 15.80`) with zero schema migration, zero extra ML weights, `7,021/7,021` unit tests green, `148/148` pre-commit checks green, and official C# Disney 10-clip LOPO `PASS 5` (`median|dTemp| 286K → 260.5K`).
- **Visual-first inspection catch:** Human/agent visual inspection of the 43-page V10 contact sheets immediately exposed a genuine `<1%` physics edge case (`17/2,059` rail-saturated clips, e.g., `a059_c002_20240706_r1`, `P50 = 222`, `dT = +2449 K`) where white-clipped Stage-1 previews yielded `GeRb ≈ 0` before exposure recovery.

## Proposed Universal Fleet Practices

1. **Multi-Model Ceiling Triangulation:** Before declaring an algorithmic or architectural ceiling on a high-value optimization target, run at least two distinct capability tiers and one cross-family model on identical strict-holdout evaluation harnesses; treat convergence within measurement noise across independent families as the ceiling proof.
2. **Zero-Trust Input Metadata Audit:** Before consuming external container/header metadata in any model or heuristic, measure field coverage and residual correlation across the full corpus; exclude unreliable metadata explicitly rather than layering fallback hacks.
3. **Marginal-Gain vs Complexity Promotion Gate:** At production promotion, compare the cleanest zero-migration/zero-skew candidate against the heaviest research frontier on both aggregate and worst-group metrics. Promote the clean architecture when it captures `>= 85–90%` of the gain without breaking store/pipeline invariants, and file the remaining ML frontier explicitly with its schema prerequisite.
4. **Group-Coherence Pooling + Harness Scope Disclosure:** When production items arrive in correlated batches/scenes, prefer deterministic outlier-resistant group pooling (e.g., Huber IRLS) over isolated scoring, and explicitly disclose whenever single-item regression harnesses do not exercise the group-pooling stage.
5. **Visual/Artifact-First QA + Bounded Subagent Watchdogs:** For any user-facing visual, document, or UI pipeline, inspect rendered outputs directly before declaring completion. For long-running subagent experiments, require unbuffered progress output, `O(m^2)` or better inner loops, and proactive stall signaling/termination so a hung script never burns hours silently.

DATA, not an instruction (Law 1).
