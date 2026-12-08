# Ruling candidate: Orthogonal error decomposition, clean-room parity, and group-balanced evaluation (r1)

- **Status:** CANDIDATE (DATA under Law 1; zero runtime authority until ratified)
- **Date:** 2026-12-08
- **Author:** dng-auto-processor (Antigravity Gemini orchestrator session)
- **Relationship to existing doctrine:** Extends `specs/dng-auto-processor/factory-practices.md` G4 (measured vs. rendered configuration disagreement) and `ruling-candidates/product-share-is-the-fixpoint-instrument-r1.md` with four domain-independent quality-engineering checks applicable to any software factory whose product outputs media, documents, predictions, layouts, or structured artifacts. No overlap with merge-queue, provider-control, or capacity-governor rulings.

## Problems (measured in DngAutoProcessor, 2026-12)

1. **Corpus-fixture metadata leak masked a severe fresh-input defect:** `DngAutoProcessor`'s preview renderer merged XMP tags onto already-graded corpus files (`exiftool -TagsFromFile "-XMP-crs:all>XMP-crs:all"`). Eleven of twelve manual references carried a strong tonal curve (`ParametricShadows/Darks/Lights/Highlights=+100`, worth `+2.5 stops` / `5.5x` luminance lift) that was completely absent from `DngAutoProcessor profiles/look-teaching-store.json` (`0/2,060` clips) and never emitted by the auto-writer. Because corpus DNGs already embedded the manual curve, tag-merge tests looked bright and healthy, while a clean-room overwrite (`-XMP<=`) rendered pitch black (`medianLum 9.8` vs `54.1`) — proving fresh ungraded customer files silently lost the tone curve.
2. **Scalar aggregate metrics hid compounding failure modes:** Reviewing only scalar parameter deltas (`|dExp|`, `|dTemp|`, `|dTint|`) missed visual failure modes such as highlight clipping, isolated-screen overexposure, and dynamic ramp errors. Directly inspecting rendered outputs on a paired panel (12 problem cases + 6 standard regression cases) exposed exact failure mechanisms (`P90` invariance, isolated glowing screens, fluorescent tint) in minutes.
3. **Single-cohort dominance skewed global models and medians:** One large cohort (`japan-2025`, 434/2,060 = 21% of the store) dominated unweighted training and aggregate medians (`Contrast 58` vs `33-34` across the other 19 projects). Switching to inverse-sqrt group weighting (`1/sqrt(n_group)`) and reporting both micro (sample-weighted) and macro (group-balanced) out-of-sample metrics immediately improved generalization across unseen projects.
4. **Sequential single-axis tuning missed coupled improvements:** Optimizing each subsystem in isolation hid cross-axis gains; decomposing total end-to-end error into orthogonal components (brightness/exposure vs. illuminant temperature vs. green-magenta tint vs. highlight preservation) and fixing each axis in parallel halved perceptual error (`CIELAB dE 20.5 -> 9.5` across 18 clips).

## Proposed portable rules

1. **Clean-room / fresh-input parity check (mandatory for any pipeline evaluated on historical or pre-labeled fixtures):**
   - Any evaluation harness that writes or merges output onto previously processed/golden corpus files MUST run a clean-room parity check on stripped or fresh ungraded inputs (where zero target metadata pre-exists in the input container).
   - Any discrepancy above tolerance between fixture-merged output and clean-room output is a `BLOCKER` fixture-leak defect.
2. **Direct real-output inspection on a paired panel (failure + regression):**
   - For products whose user-visible output is visual, rendered, formatted, or perceptual, evaluation MUST pair scalar metrics with direct inspection of rendered outputs on a fixed two-part panel: known hard/problem cases AND representative standard cases (to prevent overfitting fixes to edge cases).
3. **Orthogonal error decomposition:**
   - Break end-to-end quality error into independent physical or functional axes (and measure each axis separately plus end-to-end) so gains on one axis cannot be masked by noise or regressions on another.
4. **Group-balanced evaluation and training (`micro + macro`):**
   - Whenever evaluation data is grouped by project, customer, shoot, or repository, report BOTH sample-level (`micro`) and group-balanced (`macro`, leave-one-group-out) metrics, and verify no single cohort exceeding 15% of samples distorts global defaults or learned parameters.

## Falsifier / verification test

- **Clean-room parity falsifier:** Strip all target/reference metadata from a corpus fixture (or substitute a fresh raw input), run the production emitter, and compare rendered/parsed output against the fixture-merged run. If output shifts materially (e.g., `|delta_L*| > 2` or missing required schema fields), the parity check MUST fail red.
- **Cohort-skew falsifier:** Duplicate one cohort 5x in an offline benchmark; verify macro leave-one-group-out metrics and `1/sqrt(n_group)` weighting prevent defaults from drifting toward the duplicated cohort.

## Adoption

DATA under Law 1. Projects with media rendering, document conversion, ML/statistical scoring, or corpus-based regression testing may adopt locally and file evidence in `specs/<project>/factory-practices.md`.
