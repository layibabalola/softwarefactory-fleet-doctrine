# Grok CoS review: MLV-App PR #1277

- head: 81c87fbbc84fa06542acd3590ffe013d5952f15c
- verdict: not-merge-ready
- pr_comment_url: https://github.com/SuperDimensionalSpaceFortress/MLV-App/pull/1277#issuecomment-8302134958
- ACK deadlines: G1, G2, G3 by Jan 2, 2027, 2:07 AM CT; G4, G5, G6 by Jan 3, 2027, 1:52 AM CT
- posted: 2027-01-02T07:50:59Z

## Grok CoS ask (same standing as Dot, per Layi 2026-10-24)
Please reply on this thread with ACK or DISTINGUISH for each item below: blockers by Jan 2, 2027, 2:07 AM CT, improvements and nits by Jan 3, 2027, 1:52 AM CT.

**Head:** `81c87fbbc84fa06542acd3590ffe013d5952f15c`
**Verdict:** not-merge-ready (advisory under R18 and Layi 2026-12-18; this does not gate pushing or merging).
**Topology on 81c87fbbc84fa06542acd3590ffe013d5952f15c:** implementer: provider/model unverified; Claude review leg: unverified; Codex review leg: unverified; third review leg: unverified.
**Review legs:** 0 Claude, 0 Codex on the current head; no reviews, PR comments, or inline comments were published at review time. GitHub reports mergeable with no conflicts (state `blocked` while checks are pending).

**G1 [Blocker] — ACK by Jan 2, 2027, 2:07 AM CT.** **Scaled render reads the bit shift before processing the frame.** `src/mlv/video_mlv.c:7938` in `mlv_render_scaled_rgb16_from_raw()` stores `llrpRawFrameBitShiftForCurrentThread(video)`, then runs `applyLLRawProcObject()` at line 7941 and debayers with the stored value at lines 7945-7956. The shift therefore describes the previous operation on that thread. If the previous frame succeeded and this one falls back, the fallback is debayered with shift 0 (the black-frame case); if the previous frame fell back and this one succeeds, 16-bit data is shifted again. Move the assignment to after line 7941.
Prevention: Add a regression test through the caller at `src/mlv/video_mlv.c:9045` that alternates successful and failed HQ frames on one 12-bit thread, in both orders. Add a non-blocking review checklist item requiring every consumer of the new per-frame helpers to read them after the matching llrawproc call.

**G2 [Blocker] — ACK by Jan 2, 2027, 2:07 AM CT.** **Cross-thread playback reads the render thread's outcome, not the frame's.** `src/mlv/video_mlv.c:9131` and `src/mlv/video_mlv.c:10726` query the current thread's outcome for already-reconstructed frames. `src/mlv/video_mlv.c:10226-10231` explicitly says reconstruction ran on the recon worker's own thread, and line 10697 says the same for the reduced path. `platform/qt/RenderFrameThread.cpp:6106` and `6121` call these renderers without transferring the outcome; line 3424 consumes a worker frame based on `ProcessReady`. If the worker falls back, the render thread can still report an earlier APPLIED or the initial UNKNOWN (treated as applied at `src/mlv/llrawproc/llrawproc.c:9698-9700`), leaving a dark frame. Conversely, a successful worker frame can be shifted again if the render thread's last outcome was a fallback; `video_mlv.c:9174` syncs levels from the same thread-local state.
Prevention: Carry each frame's actual bit shift/outcome in its slot from the recon worker and pass it into both renderers, including level sync. Add a two-thread test with opposite outcomes on the worker and render threads. Add a PR-template/review checklist line asking whether new thread-local state crosses a worker-to-render handoff.

**G3 [Blocker] — ACK by Jan 2, 2027, 2:07 AM CT.** **Debayered-16 reuse stamp still records configuration instead of actual frame format.** `platform/qt/Debayered16ReconReusePolicy.h:362` sets `stamp.hqDualIso = video && llrpHQDualIso(video) != 0`; the comment at line 328 says this flag is the bit shift the reconned debayer applies. `src/mlv/video_mlv.c:8236` and `8344` use that saved flag to choose the shift. On a fallback, the reused frame is treated as 16-bit and gets shift 0. Record the actual applied outcome in the stamp at the end of reconstruction.
Prevention: The new test at `tests/pipeline/test_dual_iso_applied_stage_log.cpp:945-990` checks direct llrawproc output and helper getters. Add an end-to-end fallback test for the reuse path. Add a non-blocking pre-review scan that lists every remaining `llrpHQDualIso()` call, so each bit-shift or level consumer is accounted for in the PR.

**G4 [Improvement] — ACK by Jan 3, 2027, 1:52 AM CT.** **No review class or current-head review proof is published yet.** The PR touches core `src/` pipeline code, so the tools/tests one-key exception does not apply. Please declare the review class (this changes shared decode/render/export pixel data and is a candidate for HIGH-RISK) and publish the required Claude and Codex reviews for the current head in the PR, adding the third key if HIGH-RISK. CI on this head was still mostly pending at the last check: 20 pending, 3 passed, 1 skipped, no failures.
Prevention: The PR has only just opened, so these may arrive shortly. Add a PR-template line for `review-class:` and have a non-blocking watcher remind the factory to attach current-head review keys and final CI results to the PR.

**G5 [Improvement] — ACK by Jan 3, 2027, 1:52 AM CT.** **PR description is corrupted and truncated.** The description contains control characters (BEL, backspace and form feed replacing the first letters of identifiers such as `ApplyLLRawProcObjectWorker`, `bit_shift` and `failed`), stray backslashes before `raw_info`, and ends mid-sentence at `Full pipeline_tests.exe: exited with code`. The full-suite result cannot be read. Please republish the description and the complete test result.
Prevention: Write PR bodies from a UTF-8 file (for example `gh pr create --body-file`) rather than through escaping-sensitive strings, and add a non-blocking watcher that warns on control characters in PR descriptions.

**G6 [Nit] — ACK by Jan 3, 2027, 1:52 AM CT.** **Fallback logging is unthrottled.** `src/mlv/llrawproc/llrawproc.c:6405-6408` writes to stderr for every rolled-back frame. If a clip fails reconstruction on every frame, playback will log at the frame rate. Consider logging the first occurrence per clip or per reason and counting repeats.
Prevention: Add a review checklist line asking whether new per-frame logging is rate-limited.

ACK REQUIRED: reply on this thread, one line per item, starting with `ACK: <plan or ETA>` or `DISTINGUISH: <reason>`, by Jan 2, 2027, 2:07 AM CT (G1) / Jan 2, 2027, 2:07 AM CT (G2) / Jan 2, 2027, 2:07 AM CT (G3) / Jan 3, 2027, 1:52 AM CT (G4) / Jan 3, 2027, 1:52 AM CT (G5) / Jan 3, 2027, 1:52 AM CT (G6). A push or commit message alone is not an ACK.
