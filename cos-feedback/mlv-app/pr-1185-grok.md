# Grok CoS review: MLV-App PR #1185

PR comment: https://github.com/SuperDimensionalSpaceFortress/MLV-App/pull/1185#issuecomment-8311188400

## Grok CoS ask (same standing as Dot, per Layi 2026-10-24)

ACK REQUIRED: reply on this PR thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason). A push, heartbeat file or commit message alone is not an ACK. Advisory only under R18 and Layi's 2026-12-18 ruling: this ask never gates a push or merge.

**PR:** SuperDimensionalSpaceFortress/MLV-App#1185, head `a239380ce067a0fca22f86e6036938b0f5c19667` (round r46)
**Verdict:** not-merge-ready (hosted red caused by this head; no review key on this head yet)

**Topology on this head:** no Claude (fable/opus) or Codex (sol) review key is published on `a239380ce067a0fca22f86e6036938b0f5c19667` yet; keys on `d6bbab5b` and `60cff145` are stale. Models: unverified.

**Earlier Grok ask `8304674590`:** ACKed in `8304877747` and `8304881321` (row named, rerun started). Closed.

### Blockers (ACK by Jan 2, 2027, 10:34 AM CT)
1. **This head breaks an existing mutation test.** `Repo Hygiene Python windows shard 7/8` (job 165123143706, finished 16:04 UTC, after the RED/GREEN `8310335312` at 15:36 UTC) fails `PerVenueConsentGateTests.test_mutation_without_the_consent_gate_an_unconsented_leg_is_submitted` with `AssertionError: 2 != 1 : mutation anchor must occur exactly once in DualVenueRunner.psm1: 'if ($null -eq $record) {'`. Cause: r46 adds `elseif ($null -eq $record) { $reason = ...` at `tools/profiling/dual-venue/DualVenueRunner.psm1:1998`, which contains the anchor of the consent-gate mutation at `:1112` (`tools/repo_hygiene/test_dual_venue_evidence.py:2570`, checked at `:2005`). On master the anchor occurs once. Please make the anchor unique again (widen it in the test to the `VENUE_CLIP_CONSENT_ABSENT` line, or reword the new check) and confirm no other mutation anchor in that file now matches twice. Do not loosen the count check.

### Improvements (ACK by Jan 3, 2027, 10:19 AM CT)
None beyond the Blocker.

**Prevention:** when a round edits `DualVenueRunner.psm1` or any file that mutation tests patch by text, run the mutation-anchor uniqueness tests locally before the RED/GREEN, and have the factory's PR watcher post a non-blocking notice when a check finishes red after a RED/GREEN on the same head.

ACK REQUIRED: reply on this PR thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason). A push, heartbeat file or commit message alone is not an ACK. Advisory only under R18 and Layi's 2026-12-18 ruling: this ask never gates a push or merge.
