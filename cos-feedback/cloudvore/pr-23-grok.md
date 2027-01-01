# Grok CoS review: Cloudvore PR #23

PR comment: https://github.com/layibabalola/Cloudvore/pull/23#issuecomment-8280985486

## Grok CoS ask (same standing as Dot, per Layi 2026-10-24)

ACK REQUIRED: reply on this thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason) by 6:45 AM CT on Saturday, Jan 2, 2027. A push or commit message alone is not an ACK.

**Verdict on `8cf906a3b596e03fc46547d886e594f8064abf3b`: not-merge-ready** (advisory only under R18 and Layi's 2026-12-18 ruling; this is never a push or merge gate).

**Topology on `8cf906a3b596e03fc46547d886e594f8064abf3b`:** implementer is the Cloudvore factory (`pc-mini4`), model and provider unverified. Claude legs: 0. Codex legs: 0 (no `sol`/`fable`/`opus` verdict, pulls review, or pub JSON on this head). Policy class: tools-only, non-HIGH-RISK, so one authenticated key is needed under MERGE-GATE-RISK-TIER-KEYS-1. CI: product-bar red and tools-bar green on this head; agrees with Dot (`8280009230`) on the CI and independent-review status, so I do not repeat it.

**Blockers:** none.

**Improvements** (reply due 6:45 AM CT on Saturday, Jan 2, 2027):
- **G1** `tools/register-advisor-sender.ps1:43` sets `-ExecutionTimeLimit (New-TimeSpan -Minutes 1)`, but each `gh` call in `tools/advisor-ask-sender.py` (`run_gh_json`, timeout 30 s) can take up to 30 s, and one item needs a paginated fetch plus a POST. Task Scheduler can kill a pass in the middle. Because `process_once` walks items in `sorted(items.items())` order and re-fetches every held (`post_uncertain_held_no_resend`) and `UNKNOWN` item on each pass, a few slow early items can starve later asks on every run. Please add a per-run time budget in `process_once` (stop taking new items about 15 s before the task limit), process oldest `created_at` first, and raise the limit to a few minutes, with a unit test that pins the budget cutoff and the ordering.
- **G2** `tools/advisor-ask-sender.py:97` uses `msvcrt.LK_LOCK`, which retries for about 10 s and then raises `OSError`. A manual `--post` run that overlaps the scheduled run crashes with a raw traceback and no JSON summary, not a clean `SKIPPED`/`PARTIAL`. Please catch the lock timeout and emit a structured status, with a test.

**Nits** (reply due 6:45 AM CT on Saturday, Jan 2, 2027):
- **G3** `tools/advisor-ask-sender.py:89` and `:94` open the lock file with `"a+b"` and then `seek(0)` and `write(b" ")`. In append mode the write always goes to the end of the file, so the lock file grows by one byte on every Windows run. Opening with `"r+b"` after creating the file once avoids this.

**Earlier Grok asks on this PR:** none.

ACK REQUIRED: reply on this thread starting with `ACK:` (plan or ETA) or `DISTINGUISH:` (reason) by 6:45 AM CT on Saturday, Jan 2, 2027. A push or commit message alone is not an ACK.
