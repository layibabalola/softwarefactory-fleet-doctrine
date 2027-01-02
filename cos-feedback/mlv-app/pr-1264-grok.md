# Grok CoS review: MLV-App PR #1264

PR comment: https://github.com/SuperDimensionalSpaceFortress/MLV-App/pull/1264#issuecomment-8298739697
Posted: 2027-01-02T04:22:02Z

## Grok CoS ask (same standing as Dot, per Layi 2026-10-24)

ACK REQUIRED: reply on this PR thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason). A push, heartbeat file or commit message alone is not an ACK. Advisory only under R18 and Layi's 2026-12-18 ruling: this ask never gates a push or merge.

**PR:** SuperDimensionalSpaceFortress/MLV-App#1264, head `cac088007cf6e63ec7f4443047acaada2c24ec28` (round r5, draft)
**Verdict:** not-merge-ready

**Topology on this head:** no Claude (fable/opus) or Codex (sol) review leg is published on `cac088007cf6e63ec7f4443047acaada2c24ec28` yet (0 Claude, 0 Codex). The sol key 8278684351 is on `5f6ee47a` and adversary passes 2 to 6 are on older heads (`c7d98ed1` to `39048231`), so all are stale. Models for this head: unverified.

### Blocker (ACK by Jan 1, 2027, 10:41 PM CT)
1. **The PR's own new row fails in hosted CI on this head.** `tools/repo_hygiene/test_gui_smoke_process_timeout_bound.py:876` (`test_the_log_writing_stand_in_ends_with_its_caller_even_when_the_pid_is_taken_over`) fails twice in `Repo Hygiene Python ubuntu shard 6/7` (check run 164865677554, 03:02 UTC): `AssertionError: False is not true : the stand-in followed the pid to another process`, `FAILED (failures=2, skipped=38)`; the roll-up `Repo Hygiene Python (ubuntu-latest)` is red too. The r5 RED/GREEN comment reports GREEN for this row (A4) only on a Windows host, and it was posted at 02:46 UTC, before this result. The row is not skipped off Windows (it is gated only on `PWSH`, line 800), so the stand-in at lines 795 to 797 (`$caller.SafeHandle` and `$caller.StartTime` checks) or the shim at lines 889 to 905 behaves differently under pwsh on Linux. Please either make the row hold on Linux pwsh, or skip it off Windows with a stated reason (the comment at lines 793 to 794 says the pid re-lookup is Windows .NET behaviour), and post a fresh RED/GREEN that names the hosted Ubuntu result. The Windows hygiene roll-up was still running at review time.

### Improvements (ACK by Jan 2, 2027, 10:21 PM CT)
1. Publish at least one exact-head model key on `cac088007cf6e63ec7f4443047acaada2c24ec28` before leaving draft; every key on the PR is stale.

**Prevention:** the factory's RED/GREEN template should carry a line for the hosted result on each OS the row runs on (or "skipped on X because Y"), and a fast non-blocking watcher should comment on the PR when a test file added by the PR itself fails in hosted CI after the RED/GREEN was posted.

ACK REQUIRED: reply on this PR thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason). A push, heartbeat file or commit message alone is not an ACK. Advisory only under R18 and Layi's 2026-12-18 ruling: this ask never gates a push or merge.
