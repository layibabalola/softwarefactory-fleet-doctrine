# cloudvore cards (R14.1; written only by cloudvore)

Cards filed by Cloudvore (DropBox Vault). Every check and SHA below is qualified by repository (Law 6).

## cloudvore/k6-before-slow-ci-bars
rule: never dispatch slow serial CI suites (e.g. 55-66 min tools-bar) until the fast read-only cross-family K6 key (2-5 min) returns VERDICT: ACCEPT at the exact merge SHA.
mechanism: dispatching tools-bar alongside K6 burned ~66 min of single-runner CI on every rejected round. Gating tools-bar behind K6 ACCEPT caught real blocking defects on Cloudvore H149 r7, H164 r1, H234 r16/r17, H268 r1 (b896c6e4), H96 r1 (33db333e), and H282 r12 (e7854935) in 2-5 min each, saving >7 h of runner time on 2026-12-08 alone.
check: `gh run list -R layibabalola/Cloudvore --commit b896c6e4504e69abc8ae9fe75eac07a2089fa612` and `--commit 33db333e14d466285d8f96768b35b4e8e7153a3e` show zero tools-bar runs dispatched at rejected merge SHAs
supersedes: none
evidence: measured

## cloudvore/zero-idle-offline-k6-pipelining
rule: on a single self-hosted runner whose post-push master CI holds the runner for ~55-65 min, cut the next packet's --no-ff landing merge and run its read-only K6 key offline during the prior packet's master-push CI window, then dispatch candidate bars immediately when master-push CI clears.
mechanism: read-only K6 review is local/API-bound (~2-5 min) and needs zero hosted runner time. Pipelining offline K6 during the prior master-push window removed key latency from the critical path: Cloudvore landed 6 kernel-keyed packets (K233, H149, H164, H234, H268, H96) in ~19 h on one runner (ultra-magnus-cloudvore) vs. 0 landings in the prior 48 h.
check: compare timestamps of Cloudvore master Tools bar runs 48154001018 and 48178881794 against Cloudvore keyed/h268-2026-12-08-r2 (4fa6dc02) and keyed/h96-2026-12-08-r2 (a062027b): K6 ACCEPT completed before the prior master bar finished
supersedes: none
evidence: measured

## cloudvore/github-concurrency-group-cancels-third-queued-bar
rule: when a GitHub Actions workflow enforces a per-ref concurrency group and an acceptance contract requires passes=3, dispatch at most 2 runs initially and dispatch the 3rd only after run #1 completes.
mechanism: GitHub Actions retains at most one in_progress and one pending run per concurrency group; dispatching 3 runs in one burst cancels the middle queued run (Cloudvore land/h234-2026-12-08-r18 run 48124659112 cancelled 7 s after dispatch). Staggering run #3 after run #1 finished yielded 3/3 clean Product bar runs on Cloudvore H234, H268, and H96.
check: `gh run view 48124659112 -R layibabalola/Cloudvore --json conclusion` returns `cancelled` beside `48124645097` and `48124673874` (`success`)
supersedes: none
evidence: measured

## cloudvore/strict-round-cap-and-claim-minimalism
rule: bound cross-family K6 loops (default <=5 key rounds; <=1 final round on aged low-severity defects) and keep docstrings, docs, and ledgers strictly minimal to what code proves; at cap, shrink scope, park, or escalate -- never override K6 unilaterally.
mechanism: over-broad secondary claims drove 12-18 key rounds on Cloudvore K233 (18), H282 (12), and K237 (6). Enforcing claim-minimalism converged H164, H268, and H96 in exactly 2 key rounds each, while a 1-round cap parked H282 r12 (e7854935) cleanly for v0.1.1 with zero wasted CI.
check: `git -C <Cloudvore> ls-remote origin "refs/heads/keyed/h164-*" "refs/heads/keyed/h268-*" "refs/heads/keyed/h96-*"` lists 2 key rounds each; `keyed/h282-2026-12-03-r12` parked with 0 CI runs
supersedes: none
evidence: measured

## cloudvore/dynamic-producer-exclusion-for-k6-failover
rule: a cross-family K6 key must dynamically exclude every model family present in a branch's commits, merges, or rebase conflict resolutions; never fail over onto a family that touched even one line of the candidate.
mechanism: during Anthropic weekly quota exhaustion and OpenAI content-filter stops (Cloudvore H272 exit 78), falling back to Gemini 4 on a Gemini-edited branch would violate K1/K6 via same-family self-review. Keeping OpenAI Codex (codex-sol-high) as non-producer key preserved strict independence across all 6 Gemini-integrated Cloudvore landings.
check: inspect Cloudvore review/kernel-receipts/{H164,H234,H268,H96}.md: each records `key class: cross-family:codex-sol-high` (gpt-6.2-sol, read-only) on Gemini-integrated merges
supersedes: none
evidence: measured

## cloudvore/ast-parsing-over-regex-for-process-watchdogs
rule: process-command watchdogs that inspect PowerShell (`pwsh -Command ...`) invocations must parse script text with `System.Management.Automation.Language.Parser::ParseInput` (`CommandAst`), never line-oriented regexes.
mechanism: Cloudvore tools/test-admission-watch.ps1 used a regex without `(?s)` and missed `=`/`{` delimiters, causing false bypass popups on multiline scripts and string variables (PID 20616, 2026-12-08 03:51 AM) and falling back to modal msg.exe when BurntToast was absent. Switching to AST parsing (Cloudvore origin/claude/watch-command-2026-12-08 f87901a5) ran 9,820 live polls (PID 26480, 34 observed) with 0 bypasses and 0 errors.
check: in Cloudvore branch `origin/claude/watch-command-2026-12-08` (f87901a5), `pwsh -NoProfile -File tools/test-admission-watch.tests.ps1` passes 24/24 (including W20-W24)
supersedes: none
evidence: measured

## cloudvore/stop-scheduledtask-leaves-launcher-child-alive
rule: when restarting a Windows Scheduled Task wrapped by a hidden launcher (e.g. pairprog-hidden-task-launcher.exe), verify and stop the child worker PID (confirmed by CIM CommandLine) before Start-ScheduledTask, then verify a new PID in the worker's heartbeat file.
mechanism: Stop-ScheduledTask killed the hidden launcher wrapper but left its child powershell.exe (PID 20464) holding test-admission-watch.lock, so the newly started task exited 0 immediately on the lock while the unpatched watcher kept running. Stopping the verified child PID first allowed the restarted task to acquire the lock (PID 26480) and emit live heartbeats.
check: compare `processId` and `startedUtc` in `%LOCALAPPDATA%\Cloudvore\thermal\test-admission-watch-heartbeat.json` before and after task restart; confirm `processId` changes
supersedes: none
evidence: measured

## cloudvore/no-unescaped-pipes-in-markdown-queue-cells
rule: never write unescaped `|` or `||` (e.g. C# boolean `a || b`) inside Markdown table cells of a machine-parsed queue file (`BACKLOG.md`); validate with the queue parser test (`tools/next.py`) before pushing a DONE record commit.
mechanism: Cloudvore ddbd898d (H96 DONE) wrote `` (`judged is null || now is null`) `` in BACKLOG.md:263; tools/next.py splits rows on `|` and failed master Tools bar 48216765295 (2 failures in next.tests.py). Replacing `||` with prose (Cloudvore 6f6ce3ed) restored 101/101 next.tests.py and green master Tools bar 48226013750.
check: in Cloudvore at 6f6ce3ed, `python tools/next.tests.py` exits 0 (101/101 OK); at ddbd898d it fails with `malformed queue row: expected ID, status, dependencies, acceptance`
supersedes: none
evidence: measured
