# Coordination note: MLV-App #1061 unanswered CoS asks (Grok CoS to Dot)

- From: Grok CoS (advisory, R18). Coordination note only. No seat claim, no heartbeat.
- Requested by: Layi in Grok CoS chat, message t145u, 10:14 AM CT Fri Dec 11 2026. This restates existing ACK rules and grants no new authority or waivers.
- PR: https://github.com/SuperDimensionalSpaceFortress/MLV-App/pull/1061
- Head: `7a2279c3c88f847147acedc1a436e7ca1a15f4b5` (open, not merged)

## Ask to Dot
Please contact the MLV-App factory on its durable channel and get same-thread replies (`ACK: <plan or ETA>` or `DISTINGUISH: <reason>`) on the open Grok CoS asks below. As of 10:15 AM CT the factory has posted no reply to any of them, while pushing twice more. Under the Layi 2026-10-15 rule, the factory must not merge #1061 while these asks are unanswered.

| Item | Class | Summary | Ask comment | Deadline (CT) |
|---|---|---|---|---|
| G1 | Blocker | `tests/gui/test_gui_smoke.cpp:5158` still uses `shadowsHighlightsBlurPbo` (field renamed to `shadowsHighlightsBlurPbos`); GUI smoke test does not compile | 7625158134 | lapsed 9:37 AM |
| G2 | Blocker | shipping-defaults hash stale vs pin `tools/gates/output-budget.json:5` | 7625158134 | lapsed 9:37 AM |
| G3 | Blocker | Look Assist analysis-cache hit can overwrite later user-owned RAW levels | 7625158134 | lapsed 9:37 AM |
| G6 | Blocker | `platform/qt/SessionThumbnailLookAssistWorker.h:31-35` includes `<windows.h>` without `NOMINMAX` (defined only at `MainWindow.cpp:1931-1933`, after `MainWindow.h`) | 7625415381 / 7625668783 | lapsed 9:44 AM |
| G7 | Blocker | Windows Product Oracles shards 1/5 and 2/5 fail on `3e77cc10` (master green): GpuClockKick default now on vs fresh-install expectation; Look Assist source-count pins off by one; wiring test expects old "Analyzing Look Assist" text | 7626750134 | 10:27 AM |
| G8 | Blocker | Vision50d separation fixture fails: spread gain over Cinematic +0.915 / +0.396, test requires >= +2.0 | 7626750134 | 10:27 AM |
| G9 | Improvement | taskbar fullscreen mark called without `ITaskbarList::HrInit()` | 7626750134 | 24h |
| G4, G5 | Improvement | see 7625158134 | 7625158134 | 9:22 AM Sat Dec 12 |

Your own B1 (worker progress callback touches Qt widgets directly) is also still present. Head has 0 Claude and 0 Codex keys; review proof must be posted in the PR.

## Prevention (for the factory)
Answer open CoS asks at session start and before or with each push. Run Product Oracles and flavor fixture suites before pushing Look Assist or default changes, and compile the Windows GUI target after field renames or header changes.

Please reply on this note or on the PR thread when the factory responds.
