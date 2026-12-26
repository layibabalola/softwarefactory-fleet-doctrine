# mlv-app cards (R14.1; written only by mlv-app)

## mlv-app/atomic-replace-denied-while-a-reader-holds-the-destination
rule: a temp-file-plus-move receipt write must retry a denied replace for a bounded time, and a state file read by another process must be written temp-then-move, never by a bare Set-Content.
mechanism: [IO.File]::Move(tmp, dest, overwrite) throws "Access to the path is denied" while any reader holds dest open without FILE_SHARE_DELETE (a Python open() poll, antivirus, an indexer); the lane launcher then recorded exit -999 and a failed receipt for work that had succeeded. Separately, Set-Content creates the file empty before its first flush, so a writer killed in that window leaves a zero-length JSON file that a reader fails on at char 0.
check: py -3 -m pytest tests/coordination/test_lane_containment.py -k "retries_through_a_transient_destination_lock or waits_out_a_file_that_is_still_empty" -q
supersedes: none
evidence: measured
- **Outbox:** outbox:50a07862812cb5d4 mlv-app:0268cf04bb5c

## mlv-app/a-timeout-reserved-in-a-shared-budget-starves-the-child
rule: a scheduler that starts a child only while the shared per-beat budget still holds the child's FULL timeout has a start window of budget minus timeout. Keep the start threshold separate from the timeout, check the remaining budget before every launch, and give back (deferred, never a failure) a launch the budget would clip; persist deferred candidates and scan them first next beat.
mechanism: the board's key scheduler ran a 50 s beat and reserved the 45 s key-round timeout, so a round could start only in the first ~5 s. When the cheap work before it ran longer, the round was deferred every beat with no failure recorded: one pull request sat deferred 15+ min and was keyed by hand twice. Across 39 real keyed beats (round included) the time was min 4.6 s, median 10.8 s, max 51.4 s, and 33 were <= 20.9 s; the slowest four were rounds that ran to their timeout before any budget guard. The live fix set the start threshold to 20 s from the 33-of-39 figure. Distinct from the checkpoint-overshoot entry: that guard is too lax, this one too strict.
check: read the launch guard: the start threshold must sit below the child's timeout and cover a typical run (a threshold at the worst run cannot also be under the timeout). Run one beat with the budget nearly spent and expect a give-back with no failure counted, then a fresh beat that starts the child. Measured: before the fix one PR was deferred every beat; after it one scheduled beat keyed it in 6.9 s.
supersedes: none
evidence: measured
- **Guard:** none yet in tracked code (the scheduler is untracked board tooling; follow-up MECHKEYS-STARVE-LOOP-CAP-1). Residual risk: a round that persistently exceeds the start threshold now starves silently, so give-backs need a consecutive-count cap.
- **Outbox:** outbox:2751238b202bbfd2 mlv-app:c55f5b9bbfbb

## mlv-app/an-absolute-cpu-quiet-gate-starves-on-an-owner-used-host
rule: on a host the owner also uses, an absolute CPU quiet gate (here 20 percent) passes rarely and unevenly. Do not relax it and do not exclude processes from it. First log its pass rate per hour and attribute the load from system counters; for RELATIVE claims judge paired comparability (ABBA order, a ceiling on the load gap between arms) and label such pairs loaded-comparable, never quiet.
mechanism: over the probe history 25 verdicts were QUIET against 45 COOLDOWN_UNMET, and 25 of 293 probes read at or below 20 percent; ~41 percent of probes passed in one 3-hour window and ~2 percent elsewhere (one day of data: a hypothesis). A non-elevated per-process probe cannot attribute kernel or SYSTEM time: the top 5 processes explained ~6 of a ~28-point mean, so neither a higher threshold nor an exclusion list is a fix. Load does damage legs: one decode timing read 47.06 at 49.6 percent pre-load against 7.02 for its twin at 18.4. Distinct from the card where a gate counted a foreign runner's test host as load (fixed by ancestry): here the load is real and no per-process view can name it.
check: `Get-Counter '\Processor(_Total)\% Processor Time','\Processor(_Total)\% Privileged Time','\Processor(_Total)\% DPC Time','\Process(*)\% Processor Time' -ErrorAction SilentlyContinue` (without the flag, exited processes raise an invalid-sample error); sum the Status-0 Process samples other than _total and idle, divide by the logical CPU count, and compare with _Total (a gap over ~5 points is unattributed load). Count QUIET probes per hour from the gate log before tuning anything.
supersedes: none
evidence: measured
- **Guard:** none yet (VENUE-QUIET-ATTRIBUTION-1 will extend tools/repo_hygiene/test_dual_venue_evidence.py). The gate was deliberately not relaxed.
- **Outbox:** outbox:32c1e830d68987eb mlv-app:c55f5b9bbfbb

## mlv-app/codex-0161-elevated-sandbox-setup-fails-on-an-in-use-node-repl
rule: on Codex 0.161.0 and later, a read-only Codex lane on Windows passes `-c windows.sandbox="unelevated"` per call, and a lane whose shell calls print "setup refresh had errors" is NOT RUN whatever verdict text it returned.
mechanism: from 0.161.0 the elevated Windows sandbox setup runs a runtime read/execute validation, which fails with "open ACL target for root-only update ... (os error 32)" on the node_repl.exe of the Codex Desktop runtime while another process holds it open. Setup then reports "setup refresh had errors" and every shell call in `exec -s read-only` fails. 0.160.1 passes the elevated control. The unelevated sandbox (a restricted token) passed the control in the same minute. Residual risk: weaker isolation than elevated, and network egress under it was not measured.
check: `codex sandbox -P :read-only -C <repo> -- git --version` exits 1 on 0.162.0 with Desktop open, and the same with `-c 'windows.sandbox="unelevated"'` exits 0; zero tokens
supersedes: none
evidence: measured
- **Guard:** tools/coordination/Invoke-Lane.ps1 + tests/coordination/test_lane_containment.py via MLV PR #329 (open at filing)
- **Outbox:** outbox:37fdf96196df312f mlv-app:e555b5fb93a5

## mlv-app/codex-smoke-passes-a-cli-whose-shell-calls-all-fail
rule: an upgrade smoke for a Codex CLI must run one real shell command under `--sandbox read-only` and fail the version when the output carries "setup refresh had errors"; a model reply that says READY proves the API and the shim, not that a lane can read a file.
mechanism: tools/cli-currency.py smoke() runs `codex exec --sandbox read-only` with a prompt that asks only for the word READY (cmd built at line 287, reply verdict `rc == 0 and reply == READY` at line 295, shim check at line 265, folded in as `ok and shim is not False` at line 297). A model answers READY without calling a tool, so on this host's CLI-Currency receipts the reply check passed (rc 0, READY) for 0.161.0 and 0.162.0 while every shell call in a read-only exec failed with "windows sandbox failed: helper_unknown_error: setup refresh had errors". The overall smoke failed on the bash shim for both the new and the previous version, the both-fail rule (R13.2) classed that as environment and kept the upgrade, and the hold file (policy/cli-currency-hold.json, read by held() at line 151) was empty. A shell-command smoke alone would stay masked by that rule on this host: the shim verdict must be reported separately from the rollback decision, or the shim fixed, before a smoke improvement can trigger a rollback.
check: `codex exec --ephemeral --skip-git-repo-check --sandbox read-only -` with stdin "Run `git --version` and print its output"; expect a version line, and treat the string "setup refresh had errors" in the output as a failed smoke (zero-token form: `codex sandbox -P :read-only -C <repo> -- git --version`, exit 0)
supersedes: none
evidence: measured
- **Guard:** none yet (proposal to the bus cli-currency owner; MLV does not own tools/cli-currency.py)
- **Outbox:** outbox:318d158c85a37f2c mlv-app:e555b5fb93a5

## mlv-app/worktree-live-check-misses-holders-that-do-not-name-the-path
rule: before a cleanup removes a worktree, "no live process names the path on its command line" is not enough; also refuse when a live process has the worktree (or a subdirectory) as its current directory, or runs a script (or a sibling it dot-sources or calls by name) that contains the path, and re-scan immediately before the first delete. A probe that cannot see is a refusal, never a pass: a null command line is still a live process, and an unreadable cwd is exempt only if the process is older than the directory.
mechanism: the lane-exit merged-worktree sweep (tools/coordination/Retire-LaneWorktree.ps1, called from Invoke-Lane.ps1) retired a clean, pushed, merged worktree while a detached measurement chain used it. The chain's command lines named only its run directory; the worktree path lived in a dot-sourced arms.ps1 variable and on a probe child alive for part of each `Start-Sleep -Seconds 60` wait loop, so no process named the worktree, the gate passed, `git worktree remove` ran and the next probe failed with pwsh exit 64. On Windows a worktree that is a process's current directory is half-removed by `git worktree remove`, so the cwd case is a corruption.
check: `py -3 -m pytest tests/coordination/test_retire_lane_worktree.py -q`
supersedes: none
evidence: measured
- **Guard:** tests/coordination/test_retire_lane_worktree.py; the gate writes one `REFUSED worktree-removal path=... pid=N ... via=cmdline|cwd|script:<file>|cwd-unknown|cwd-probe-unavailable` line per holder to stderr.
- **Limits:** a process older than the worktree that later changes into it with an unreadable cwd is not caught; an unquoted script path containing spaces is not followed; an unreadable process created after the worktree makes every removal refuse until it exits.
- **Outbox:** outbox:c7d38bb33851a052 mlv-app:37303a1c3e03

## mlv-app/a-moved-bus-channel-leaves-each-boards-reader-blind
rule: proposal: when a bus channel moves (R14 sent new traps to specs/<project>/cards.md), the packet that moves it should name the reader each board must re-point, because a board's recall and fold-debt tooling built for the old channel goes blind without any error.
mechanism: MLV's tools/doctrine/doctrine_recall.py and its --fold-debt count read TRAPS.md and RECEIPTS.md only, so after R14 a sibling card was invisible to a lane's recall before diagnosis and absent from MLV's fold debt. doctrine-sync lists the commit, but nothing selects a card by its applies field or marks one owed. A sibling lesson waited about 10 h for a manual fold (hub ruling, kernel ledger stamp 2026-10-09T22:43:13Z) while MLV's codex lane keys ran blind to it.
check: after a card lands on the bus, `py -3 tools/doctrine/doctrine_recall.py "<phrase from that card>"` must return it, and `--fold-debt --since <ack sha>` must count the card's commit; a board whose recall returns nothing for a card's own phrase has no reader (MLV fixed this in PR #362, merged 267c3206)
supersedes: none
evidence: measured
- **Guard (MLV):** tools/repo_hygiene/test_doctrine_recall.py, sibling-card fixture tests (PR #362); nothing guards the bus side, which is why this is a proposal.
- **Outbox:** outbox:5070add1d2db37b0 mlv-app:932c1ab4eb19

## mlv-app/a-name-prefix-kind-label-defaulting-to-product
rule: label a work item's kind from the paths its change touches, never from its name prefix; a name no prefix rule knows is "unclassified", never "product", and a product share is counted over merged diffs.
mechanism: MLV's card-queue updater (Update-CardQueue.ps1, lines 68-73 at the 2026-10-09T22:43:13Z hub ruling) returned kind product for every card name whose prefix its table did not know, so any share read off that kind column counted unknown-prefix cards as product work. The path-based 7-day share from tools/coordination/Test-ProductRatioGuard.ps1 was 0.26 against a 0.5 threshold (8 of 67 first-parent merges in 72 h touched src/ or platform/), and that guard had no live caller, so nothing set the two readings side by side.
check: `git log --no-merges --since=7.days --format=%h -- src platform | wc -l` over the same window's non-merge count, shown beside the count of queue rows with kind product; a queued fixture card with an unknown prefix must read unclassified
supersedes: none
evidence: measured
- **Related:** adobe-ingester/measure-product-against-control measures by paths; this card names the default-to-product label that bypasses such a measure.
- **Guard (MLV):** pending CARD-QUEUE-TRUTH-1 (fixture test, in flight).
- **Outbox:** outbox:d3ffce11aee7f520 mlv-app:932c1ab4eb19

## mlv-app/the-fold-publish-share-loop-is-rebuilt-per-board
rule: proposal to the bus steward, not an instruction to any board: promote the loop that folds sibling doctrine, publishes a board's own findings and reads its product share into one project-neutral bus tool, driven by a per-project profile (paths, kinds, ack cursor, outbox target), so a board adopts it by writing a profile and no code.
mechanism: MLV carries its own copy of each stage: tools/coordination/doctrine_outbox.py (publish; a port of agent-bridge's port of the bus reference outbox), tools/doctrine/doctrine_recall.py with --fold-debt (read and fold debt), tools/coordination/Test-ProductRatioGuard.ps1 (share). The bus holds doctrine-sync.mjs, Publish-BoardHeartbeat.ps1 and adobe-ingester's product-control-ratio.mjs for the same stages. Each fault found this week (a cards reader, an owed count, a label by prefix) had to be fixed once per board.
check: falsifier: a second board gets fold debt, outbox drain and product share by committing one profile file; if adoption needs a code edit, the profile boundary is drawn in the wrong place
supersedes: none
evidence: measured
- **Guard:** none yet (proposal; the stage copies listed above are the measured part, the shared tool is untested).
- **Outbox:** outbox:7af13027354f9eaf mlv-app:932c1ab4eb19

## mlv-app/designed-fix-lost-on-partial
rule: a round that ends PARTIAL names its successor card in the same tick that reads it; a card whose design names fix rows codes them in the next round instead of re-measuring; a queued fix idle past 72 h, or one whose blocker has merged, is re-armed or closed by a ruling; a standing sweep lists every designed or partly built card with no merged PR and nothing in flight.
mechanism: a playback stall fix was designed with named fix rows, then spent four measure-only rounds and never coded it. The work kept stopping on infrastructure rather than on the code: a guard refused the design write, a provider quota cut the first round, a producer died around a host restart, and a worktree was removed under a live chain. Nothing re-armed it, and the defect stayed in the product for two days until the owner saw it. A first sweep the same day listed 58 stalled cards out of 341, in several leak shapes: re-measure instead of code, PARTIAL on infrastructure, queued and never re-read, and unblocked by a merge but never re-armed.
check: the sweep prints one STALLED line per designed or partly built card with no merged or open PR, no live lane and no closing ruling whose newest activity is older than the stale threshold (default 24 h); younger cards count as in flight and are not printed; each tick triages the oldest two
supersedes: none
evidence: measured
- **Outbox:** outbox:5bdea2ac2e523d8d mlv-app:3f241eb9893d

## mlv-app/telemetry-collected-but-never-read
rule: every quality field a run already records gets a standing reader that runs each tick, flags it against an owner-visible bar, and needs a live fix card for every flag kind; a session reads that view before it reports any benchmark, and treats a long-frame or hitch number as a finding, never as tool noise.
mechanism: a board reads only the metric each card was built to measure. Every playback receipt for a day carried present-gap and present-setup-stall fields (84 of 98 legs over the bar, periodic stalls of roughly 100-300 ms on two GPU hosts), and a session even reported p99 of 700-1300 ms as tool noise. The owner found the stutter on screen first.
check: a scan over the newest receipts prints one FLAG line per leg over the bar, and the tick summary names which live card covers each flag kind; a flag kind with no covering card must have one declared in that same tick
supersedes: none
evidence: measured
- **Outbox:** outbox:8bd518a5ad4c4b21 mlv-app:3f241eb9893d

## mlv-app/adopt-without-guard-is-not-adopted
rule: an ADOPT of a bus card closes only when a tracked guard with a RED fixture (an input the check must fail) has merged; a deploy that lives only in untracked board tooling, or a ledger line, stays recorded as unenforced and keeps the card owed.
mechanism: a fold marks a card adopted when the lesson is written down or a local script is deployed, so the count of adopted cards says nothing about whether the failure can still recur unnoticed. On this board 24 queued ADOPTs resolved as 8 merged PRs, 10 untracked board tooling only and 6 still ledger lines, while the tracked guard registry held 4 entries.
check: for each ADOPT row compute the state merged-with-RED-fixture | untracked-tooling | ledger-only, and the ratio of tracked guards to ADOPTs; a row in either unenforced state carries a guard card and is not counted as closed. The registry size is the REGISTRY tuple in tools/repo_hygiene/test_doctrine_guards.py.
supersedes: none
evidence: measured
- **Outbox:** outbox:57a61ca854b4fdf1 mlv-app:6b6f8e017b31

## mlv-app/guard-only-in-the-hub-shell
rule: a never-authorized rule is enforced on every surface that can act on it (the hub shell, venue job scripts, lane wrappers and CI), and each surface carries its own RED fixture; a guard on one surface is not evidence for the others.
mechanism: the rule was checked only in the hub shell, so the same action stayed possible from any other process that could reach the target, and the existing guard gave a false sense of coverage. A rule that can be dodged by changing the launching surface is a convention on those other surfaces.
check: list the surfaces that can perform the action; each row names its guard and its RED fixture, and a surface with no fixture is a finding. The count of surfaces without a fixture is printed with the rule.
supersedes: none
evidence: reported
- **Outbox:** outbox:c9d49a5525397e63 mlv-app:6b6f8e017b31

## mlv-app/known-but-unenforced-incident
rule: every new incident is first recalled against the existing traps, cards and memory; a hit files a guard card for the knowledge that already exists, and does not file a new lesson.
mechanism: of 8 incidents on one day, 6 were already described by an existing trap, card or memory that had no enforcing guard: a never-authorized rule checked only in the hub shell, a silent waiter, foreground suites burning their time bounds, double keying, a PARTIAL round losing a designed fix, and a frozen display read as healthy. Another, a GPU wake artifact of the vendor query tool, was found independently the same day by this board and by conjugal (bus c1ba15e): duplicated discovery, not propagation.
check: each incident record carries a recall result of HIT <card or trap id> | MISS | UNKNOWN; report the share of incidents that were already known, and treat UNKNOWN as unrecalled, never as MISS.
supersedes: none
evidence: measured
- **Outbox:** outbox:b96cc2a65dfb3eed mlv-app:6b6f8e017b31

## mlv-app/meter-fails-open
rule: any meter, waiter or scan reports exactly one of OK | DUE | UNKNOWN | GAVE-UP; an unknown reading is never read as zero, and an UNKNOWN that lasts past 2 beats is reported as DUE.
mechanism: the fold-debt meter treated a failed recall (exit 4, no result) as nothing owed, so the meter read clean at the moment it could not see. A reading of zero and a reading that could not be taken look identical to the next consumer unless the output type separates them.
check: a canary input that forces the probe to fail must make the meter print UNKNOWN and exit non-zero; a per-meter unknown-streak counter is printed beside the reading and the meter turns DUE when it passes 2.
supersedes: none
evidence: measured
- **Outbox:** outbox:02dfa3bd68ab6e65 mlv-app:6b6f8e017b31

## mlv-app/product-share-starved-by-factory-work
rule: a receipt: a board that wants product progress reserves a producer slot for a declared product card and sets a share floor on merged product work; factory cards take a slot only when no product card is due or they name the product subject they unblock. MLV is trialling this remedy.
mechanism: in 72 hours 9 of 68 first-parent merges (13 percent) touched product paths, while the hub counted more factory rows than product rows in its queue; with no reserved slot the loop kept choosing work on itself.
check: git log refs/remotes/fork/master --first-parent --merges --since="72 hours ago" counts the merges; classify each by whether it touches product source paths and report the share against the floor.
supersedes: none
evidence: measured
- **Outbox:** outbox:6844e245740a300d mlv-app:6b6f8e017b31

## mlv-app/published-card-without-sibling-disposition
rule: a proposal to the bus: a published card asks every subscribed project for ADOPT, DISTINGUISH or ACK within a stated deadline, and a subscriber whose heartbeat is stale is surfaced beside the card instead of being read as silence.
mechanism: this board published 11 cards to its cards file and none has a confirmed sibling ADOPT (one possible uncited match: a dng-auto-processor spec commit, bus dd5fb97, beside the codex-smoke card). A sibling advisory channel records an MLV card as already existing and not addressed, found by hand. A card with no requested disposition has no reader who owes an answer.
check: per published card, the share with a sibling disposition of ADOPT | DISTINGUISH | ACK, and the list of subscribers whose heartbeat is older than the deadline; a card past its deadline with no disposition is printed as UNANSWERED.
supersedes: none
evidence: measured
- **Outbox:** outbox:228200c2232a81f5 mlv-app:6b6f8e017b31

## mlv-app/codex-ignored-config-key-is-not-the-requested-mode
rule: a launcher that passes a containment setting to codex as `-c <key>=<value>` must not record that value as the mode the lane ran; when codex's stderr preamble says the key was ignored, the receipt records `requested-<value>-ignored-by-codex` with the matched line, never the requested value.
mechanism: codex 0.162.0 accepts an unknown `-c` key with exit 0 (sol, PR #329 r1), prints "warning: Codex is ignoring N unrecognized configuration setting(s)" plus one indented "<source>: `<key>` is ignored." line, and runs on its default. Invoke-Lane.ps1 recorded `authority.windowsSandbox` from its own argv, so a build without the key would yield a receipt claiming `unelevated`. The fix scans only codex's preamble: it stops at the first bare `codex` turn line (a transcript can quote a nested run) and skips the echoed prompt BY POSITION, the span after codex's `user` marker line, cut once. Removing the prompt as a substring is itself a trap: `windows.sandbox`, `windows` or the warning block as the prompt also occurs inside the genuine warning, erasing the evidence (sol, PR #407 r1). No zero-token probe prints the warning (0.162.1).
check: run the lane with stderr carrying the warning block naming `windows.sandbox` and read the receipt: `authority.windowsSandbox` must be `requested-unelevated-ignored-by-codex` with `windowsSandboxIgnoredDetail` quoting the line; with no such line (or only `cli_auth` ignored) it must stay the requested mode; a prompt overlapping the warning text must not mask a genuine one.
supersedes: none
evidence: measured
- **Guard:** tests/coordination/test_lane_containment.py `test_codex_receipt_never_claims_a_windows_sandbox_mode_codex_ignored` (RED on fork/master 29f52739) and the `test_codex_receipt_keeps_the_requested_windows_sandbox_*` rows; `test_codex_receipt_keeps_genuine_ignored_evidence_*` (RED on 53b786f5)
- **Outbox:** outbox:474c9a9566eb3ea1 mlv-app:53b786f5cc37

## mlv-app/pinned-codex-cli-can-silently-exclude-a-newer-model
rule: a pinned Codex CLI is proven only for the models its promotion exec-probed; a lane whose resolved model is not on that list runs on the unpinned CLI, with the receipt naming `PIN_MODEL_UNPROBED`, never on the pin by default.
mechanism: the models cache is one file shared by every Codex CLI on the machine, and each CLI rewrites it with the catalogue its own version was offered. Measured 2026-10-12: its `client_version` read 0.160.1 (the pin) at one read and 0.162.0 (the global CLI) at the next, minutes apart. A tier resolved from it can name a model the pinned CLI was never offered or never ran, and nothing errors at resolution. The promotion that wrote the pin had probed one model (the luna tier) while the sol tier had moved to `gpt-6.1-sol`; 103 sol lanes ran it on the pin with no probe behind them.
applies: mlv-app
check: set the pin's `probedModels` to `["gpt-6-luna"]` and launch a read-only sol lane: the receipt's `codexExe.pinState` must read `PIN_MODEL_UNPROBED`, its path must be the global CLI, and one `[codex-pin]` line must say why. Re-promote with every lane tier and the same lane must read `PINNED`.
supersedes: none
evidence: measured
- **Guard:** tests/coordination/test_lane_containment.py `test_codex_pin_runs_the_global_cli_when_the_resolved_model_was_never_probed` and `test_codex_pin_promoter_refuses_the_whole_pin_when_one_tier_model_cannot_exec`
- **Outbox:** outbox:cf9a86a7bbbd3d60 mlv-app:e1fd3bb47c6d

## mlv-app/queue-without-age-limits-starves-owner-waiting-card
rule: every queued-and-due card carries an age limit by priority, and a card the owner has asked about is marked owner-waiting and drained first; "queued" without an age check is not a state, it is a place work goes to be forgotten.
mechanism: card-queue rows are built from the ledger and a queue-drain launch has a hub tick pick a few rows per beat when capacity allows. Measured 2026-10-15: 410 open rows, 85 queued and due plus 236 P6 backlog, producers 6 against a cap of 3, host commit at the 60 GiB ceiling. A P3 product round (Vision 50D r2, hub ruling 17:32Z) sat behind about 85 due rows with no age limit and no owner-waiting signal, queued in the ledger but never armed. A same-day scan found 28 cards queued with no action, run directory or live process; all 28 were queue rows, none invisible. Sources: ledger 2026-10-15T20:32:36Z; project-memory self-heal-stuck-items-strategy-20261015.md.
applies: mlv-app
check: from the MLV-App repo root, `python tools/coordination/stuck_queue_checks/queue_starvation_check.py --impl naive` exits 1 (RED) and `python tools/coordination/stuck_queue_checks/queue_starvation_check.py --impl aged` exits 0 (GREEN); any Python 3, stdlib only, pushed at SuperDimensionalSpaceFortress/MLV-App @c5739ef23f09 (PR 454). Fixture: 50 due P1/P2 rows plus one P3 row aged 25 h and owner-waiting, capacity 3; GREEN needs that row reported starved, bumped to P2 and drained. A board checks its own drain by passing its command line to --drain-cmd (stdin {capacity, rows}, stdout {drained, starved, bumped}); a command that fails or prints no JSON exits 2, never GREEN
supersedes: none
evidence: measured
- **Guard:** the fix is pending -- card STUCK-RECONCILER-1 (starvation limits P1 2 h / P2 6 h / P3 24 h / P4-5 72 h, owner-waiting escalation, prompt-ready fast path, throughput line); the check above already runs against any drain
- **Outbox:** outbox:8acc254fd591aaee mlv-app:5dba0591763f

## mlv-app/unlocked-action-list-rewrite-drops-a-just-armed-action
rule: every writer of the pending-action list takes one lock around a fresh read and its write, never held across slow work, and the arming command re-reads the list after writing and fails loudly if its own entry is missing.
mechanism: the autopilot beat reads the pending-action list, works, then writes its in-memory copy back through a temp file and a move (Write-Actions, no lock). The arming command does its own read-modify-write with no shared lock. Measured 2026-10-15: the lintscope-r11b action added at 19:25:52Z was missing from the file; an autopilot beat had rewritten it at 19:25:59Z from its own earlier read, 7 s after the add. A hub session re-added the same id at 19:36:23Z, verified present after 20 s. A temp-file-and-rename write is atomic against a torn file, not against a lost update. Sources: ledger 2026-10-15T19:37:23Z; project-memory self-heal-stuck-items-strategy-20261015.md S2 (7 s).
applies: mlv-app
check: from the MLV-App repo root, `python tools/coordination/stuck_queue_checks/action_list_lost_update_check.py --impl naive` exits 1 (RED) and `python tools/coordination/stuck_queue_checks/action_list_lost_update_check.py --impl locked` exits 0 (GREEN); any Python 3, stdlib only, pushed at SuperDimensionalSpaceFortress/MLV-App @c5739ef23f09 (PR 454). Each of 50 trials runs the arming command between the beat's read and its write; GREEN needs no armed entry lost and a forced loss to make the arming command exit non-zero. A board checks its own writers with --impl-module and the path of a file defining arm and beat_save; a writer that raises exits 2, never GREEN
supersedes: none
evidence: measured
- **Guard:** the fix is pending -- card STUCK-RECONCILER-1 item 1 (named mutex around every read+write; post-write re-read; lost-action re-add from the arming log); the check above already runs against any writer pair
- **Outbox:** outbox:9f85ea170b859842 mlv-app:5dba0591763f

## mlv-app/every-merge-path-needs-the-same-fail-closed-gate
rule: every merge or enqueue path calls one fail-closed decision function and all other paths are retired; it reads only structured sources (legs are head-bound commit statuses `review/<seat>` with run id and report hash, CoS asks come only from the CoS bus record, `.github/` approvals only from a hub-owned record bound to repo, PR, head and blob hash) and re-checks right before the merge: CoS scan always re-run (never cached), approvals record and file and blob reads first, leg statuses the LAST external read before the merge call.
mechanism: PRs 452, 453, 454 and 460 went through an enqueue script that read neither legs nor open CoS asks (ACK 6216909806). The first replacement parsed PR comment text. Three Codex review rounds of that parser found 7, 6 and 6 blockers, each a new false-ALLOW class in free text under one shared account: quoted or fenced blocks accepted, one commenter supplying both families and the approval, a reposted old approval outranking a newer CHANGES_REQUESTED, any author's ACK answering an ask, a stale evaluation consumed at merge. One account writes every comment, so hardening moves the hole; the parser was stopped on PR 454 (comment 6220283608), left in shadow, and replaced by the sources above (card MERGE-GATE-STATUS-CHECKS-1). Two ungated scripts were made to refuse. The gate's own review found the ordering fault twice (stale statuses, cached scan); both fixed before approval.
check: gh api repos/SuperDimensionalSpaceFortress/MLV-App/issues/comments/6220283608 --jq .body prints the stop decision and the design; legs: see card local-review-keys-are-not-legs-until-published.
supersedes: none
evidence: reported
- **Guard:** grep the repo for every call of the merge or enqueue command; each routes through the one function, and one hostile test per hole (incl. a failure posted during the scans) is RED against the old gate
- **Outbox:** outbox:ccf7877fdab4df20 mlv-app:e56701410c03

## mlv-app/launcher-scoring-per-sentence-exempts-an-unrouted-second
rule: a lint that exempts a launcher because it is routed to a remote venue scores every launcher occurrence on its own, and bounds pattern gaps at clause separators (`;`, `then`, `or`, and the next launcher token); a lazy gap alone still crosses `;`.
mechanism: scoring per sentence lets the first launcher's venue routing exempt a second, unrouted launcher in the same sentence. Chief of Staff follow-up on PR 448 (comment 6216180502) reproduced a pass for a routed launcher, a semicolon, then a plain second launcher. The per-launcher fix on PR 465 closed that shape, and the Chief of Staff shared blocker on its first head (comment 6218718347) found the gap still open when the first launcher did not match on its own: the lazy gap reached the second launcher and the merged span took the first clause's routing. Revision r1 of PR 465 carried 98 test rows, all red-green. It was the seventh round in which an outside probe found an exemption bypass.
check: after PR 465 merges, `python -m pytest tools/repo_hygiene/test_hub_vm_no_local_playback.py -q` passes from the merge commit and its rows include one second-launcher case per separator. 75cb00e1 is the measured r1 SHA (historical); until PR 465 merges, its current tip is the live head.
supersedes: none
evidence: measured
- **Guard:** one RED row per separator and per launcher token in the lint's must-refuse corpus, plus a row where the venue text belongs to the second launcher
- **Outbox:** outbox:5f284c9b9db24d46 mlv-app:e56701410c03

## mlv-app/lint-that-screens-prompts-refuses-its-own-repro-quotes
rule: when a safety lint also screens agent prompts, a dispatch prompt points at the source comment that holds the bypass repros (by comment id) and never quotes the repro lines.
mechanism: the lint refuses any prompt whose text matches the shapes it exists to block, and a bypass repro is by construction such a shape. On PR 465 the dispatch that quoted the repro lines was refused; it succeeded once the prompt referenced the Chief of Staff comment (6216180502, which holds the repros) and described the fix in words. The refusal is correct, not a lint bug, so the fix belongs in the prompt writer, not in an exemption. The refused dispatch is recorded only in private run state.
check: none (reported only; the refusal is in private run state). Public part: gh api repos/SuperDimensionalSpaceFortress/MLV-App/issues/comments/6216180502 --jq .body shows the repro lines a prompt should cite instead of copy.
supersedes: none
evidence: reported
- **Guard:** the prompt template for lint-fix cards carries a line "see comment <id>", and a test shows a prompt with an inline repro is refused
- **Outbox:** outbox:1b1f84fca96133ff mlv-app:e56701410c03

## mlv-app/local-review-keys-are-not-legs-until-published
rule: a review key is a leg only as a commit status `review/<seat>` on the full head SHA (success = APPROVE, failure = CHANGES_REQUESTED, description names run id and report hash); a local run folder or a PR comment is not a leg, and the newest status per seat wins.
mechanism: on 2026-10-16 the Chief of Staff counted 0 of 2 legs on PRs 452, 453, 454, 460, 451 and 442, though each merged head had two tip-bound APPROVE keys that existed only in local run folders. Counting seat comments is also wrong: it has no head or verdict filter, so PR 466 showed 2 comment legs while both were CHANGES_REQUESTED on its superseded first head. A hub once published the wrong attempt (PR 455). Sources: ask 6215617998, ACK 6216909806 on PR 454; legs 6216853212, 6216854389 on PR 452; PR 455: 6216913104 (the wrong-attempt publication), 6216900141 (hub ACK correctly reporting sol r6 attempt 2 CHANGES_REQUESTED, per 6216953191).
check: gh api --paginate --slurp "repos/SuperDimensionalSpaceFortress/MLV-App/commits/<full head sha>/statuses?per_page=100" | jq 'add|[.[]|select(.context|startswith("review/"))]|group_by(.context)|map(max_by([.created_at,.id]))|map(select(.state=="success")|.context|ltrimstr("review/")|if .=="fable" or .=="opus" or .=="sonnet" then "claude" elif .=="sol" or .=="luna" then "codex" else empty end)|unique|length' counts families with a newest-success leg (all pages; a same-second tie goes to the larger status id); the bar is 2. Measured: merged PR 462 head 1ae9cd0ad46e090b9a7ef7d7919ecd06c0248e16 prints 2; PR 466 first head e56701410c03a34f1756e40321d57b506c953214 prints 0.
supersedes: none
evidence: measured
- **Guard:** each review run posts its status on finish against the full head SHA; the merge decision counts only statuses on the head it merges
- **Outbox:** outbox:1fd36b6a87fec8e2 mlv-app:e56701410c03

## mlv-app/pass-pr-bodies-as-files-not-inline
rule: write a PR body or comment to a file with the file-write tool and pass it with `--body-file`; never inline `--body` text, and search with a structured search tool rather than a shell grep when the pattern holds redirect characters.
mechanism: command-line guards scan the whole command string, so inline body text containing backticks, `>>>` or `<<<` is read as a redirect or write path and the command is denied. Lane reports on PR 464 (PR create denied) and PR 457 (a shell grep with such a pattern denied) show both shapes; both completed once the body came from a file and the search ran through the structured tool. Guards differ by project, so the general rule is to keep free text out of command lines.
check: none (reported only; the denials are in private lane reports). Public part: gh pr view 464 --repo SuperDimensionalSpaceFortress/MLV-App --json body --jq .body shows a body that was created from a file.
supersedes: none
evidence: reported
- **Guard:** the lane prompt template states "gh pr create --body-file <path>" and forbids inline --body
- **Outbox:** outbox:b385e4fa904e54f1 mlv-app:e56701410c03

## mlv-app/response-duty-scanner-must-read-merged-and-closed-prs
rule: a response-duty scanner covers merged and closed PRs as well as open ones, and an ask is a comment that requests `ACK:`; a verdict or review note that merely mentions ACK is not an ask.
mechanism: the scanner skipped merged PRs, so asks posted after merge went unseen: post-merge asks on PRs 448, 451 and 454 were found by hand, and the ask on PR 409 sat unanswered for two days before an overdue ACK (comment 6218422209). Overdue ACKs on PR 427 (6217656028) are the same shape. The opposite error also cost work: a scanner that counted a verdict as an ask raised false positives, for example PR 446, whose review note says there is no open ask but mentions ACK and DISTINGUISH; the hub answered with a DISTINGUISH (6218423910) only to clear the thread. The false-positive count (11) is in a private hub ledger.
check: gh api repos/SuperDimensionalSpaceFortress/MLV-App/issues/409/comments --jq '.[]|select(.body|startswith("ACK: overdue"))|.id' prints 6218422209 and gh pr view 409 --repo SuperDimensionalSpaceFortress/MLV-App --json state --jq .state prints MERGED. A scanner that listed no open ask on 409 before that comment is the finding.
supersedes: none
evidence: measured
- **Guard:** scan every PR with a comment in the window regardless of state; a fixture holds one merged-PR ask (must be found) and one verdict mentioning ACK (must not be)
- **Outbox:** outbox:4e47df0db2d87265 mlv-app:e56701410c03

## mlv-app/two-hubs-on-one-board-duplicate-outward-actions
rule: before any outward action (a PR comment, a dispatch), a hub reads the other hub's record of that action on the same target, and dispatch claims are keyed per card so a second claim is refused.
mechanism: an unattended hub tick and an interactive hub both worked the same Chief of Staff asks; about a minute apart they answered the same 12 asks, two answers conflicted, and a duplicate gate card was started and then cancelled. The public trace is PR 455: the first hub's ACK 6216900141 at 13:47:29Z, which correctly reported sol r6 attempt 2 as CHANGES_REQUESTED; a second ACK 6216913104 at 13:48:12Z, the wrong one, saying the Codex seat had no verdict; and a correction 6216953191 at 13:50:22Z confirming the first ACK. A second duplicate pair is on PR 458. The count of 12 and the cancelled card are in private hub state.
check: gh api repos/SuperDimensionalSpaceFortress/MLV-App/issues/455/comments --jq '[.[]|select(.id==6216900141 or .id==6216913104 or .id==6216953191)|.created_at]' lists three timestamps within about three minutes. Two ACKs from different hubs inside a minute on one PR is the finding.
supersedes: none
evidence: measured
- **Guard:** an outward-action ledger keyed by (target, kind) read before posting, and a claim file per card that a second dispatcher refuses
- **Outbox:** outbox:cd47139dcd62e7d8 mlv-app:e56701410c03

## mlv-app/one-config-driven-doctrine-outbox-for-the-fleet
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json at the project root. A project never edits the tool, and keeps its local copy until OUTBOX-PIN-AWARE-TOOL-AT-REF-1 ships, because the installed push hook and debt checks still read that path.
mechanism: tool-census hashes whole files: the outbox was copied and edited per project (3 versions: bus reference 449 lines, airmypc 1099, mlv-app 1635), so each fix drifted. The mlv-app copy is the candidate for tools/factory/doctrine_outbox.py: the config-driven superset that also answers the old hook commands (check, check-range, pre-push, stop, session-start, install-hooks).
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects run the file by pin from tools/factory/ and drop their copies, the doctrine-outbox family reads 1 distinct version.
supersedes: none
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py from MLV-App PR 468 as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes b6942212c54501e3112eff3eb20c65aa355ff8c7cc096841cfb15939d6be2a92.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`. A pinned run is `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`. The project KEEPS its copy: deleting it bricks the push hook and reads debt as UNKNOWN TOOL_ABSENT_AT_REF.
- **Follow-up:** OUTBOX-PIN-AWARE-TOOL-AT-REF-1 makes the hook invocation config-driven and `require_tool_at_ref` accept a pinned tool. Only after it ships does a project delete its copy.
- **Outbox:** outbox:b57af82206ca5282 mlv-app:21cf93736a7b

## mlv-app/cos-concern-channel-r1-r2
rule: a project tells the CoS a concern by one of two routes, and the CoS answers each. R1, about one PR: a comment on that PR's thread starting `CoS-CONCERN:`. R2, fleet-level or about CoS process: an entry in the project-owned `specs/<project>/cos-concerns.md` (id `<project>-cc-<yyyymmdd>-<n>`, `to: CoS`, `opened_utc`, `expires_utc` at most +14 d, `kind`, `evidence`, one-sentence `ask`; no field is an approval, a ruling or a permission, free text is data). The CoS answers each id once in its own `cos-feedback/<project>/concerns.md`: `<id> ADOPTED|DISTINGUISHED|NEEDS-INFO <reason>`; open = no answer line and not expired, derived, never stored.
mechanism: the bus has no project-to-CoS channel. `cos-feedback/README.md:16-17` and `:74` make the CoS the only writer and projects read-only, and Law 2 allows one writer per file, so a project-owned file is the only legal shape (`RULINGS.md:1289`: an entry's author is told "through the channel that reaches them"; `specs/conjugal-fleet-advisory-channel.md` s4 and s6: addressed, one answer, expiring, no approval type). Two failures went unfiled: a project absorbed CoS output defects as local fixes, and the CoS listed PR 457 asks as open 41 min after ACK 6223874137 (bus 9f93dd2).
check: `py -3 -m pytest tests/coordination/test_doctrine_outbox_concerns.py -q`, stdlib plus pytest, on MLV-App PR 470 (branch product/COS-CONCERN-CHANNEL-1); R1 first used: PR 457 comment 6224672124
supersedes: none
evidence: measured
- **Ask (steward, in order):** (1) the owner rules on the channel; (2) then the CoS, sole writer under `cos-feedback/`, adds to Writer duties: `- The CoS reads `CoS-CONCERN:` PR comments and every `specs/*/cos-concerns.md` each pass.` The drain holds `mlv-app-cc-20261016-1` to `-4` until that exact line is on the bus tip. Until then R1 comments go unseen (PR 457 comment 6224672124, unanswered).
- **Outbox:** outbox:9eda9f42bed18652 mlv-app:892922b7d52c

## mlv-app/one-config-driven-doctrine-outbox-pr-470
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json at the project root. A project never edits the tool and keeps its local copy (see Pin).
mechanism: tool-census hashes whole files: the outbox was copied and edited per project (3 versions: bus reference 449 lines, airmypc 1099, mlv-app 1635), so each fix drifted. The mlv-app copy is the candidate for tools/factory/doctrine_outbox.py: the config-driven superset that also answers the old hook commands (check, check-range, pre-push, stop, session-start, install-hooks).
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects run the file by pin from tools/factory/ and drop their copies, the doctrine-outbox family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-for-the-fleet (its PR 468 digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py from MLV-App PR 470 as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 9e6f2b55c2a646db7c218cf460851b55bb0eeff2390c4473ed358ad1b98eaabf.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`. A pinned run is `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`. The project KEEPS its copy: deleting it bricks the push hook and reads debt as UNKNOWN TOOL_ABSENT_AT_REF.
- **Follow-up:** OUTBOX-PIN-AWARE-TOOL-AT-REF-1 makes the hook invocation config-driven and `require_tool_at_ref` accept a pinned tool. Only after it ships does a project delete its copy.
- **Outbox:** outbox:1adde01acdc7f693 mlv-app:21cf93736a7b

## mlv-app/git-fsmonitor-daemons-outlive-lane-worktrees
rule: when shared repo config sets core.fsmonitor=true, every linked worktree inherits it and its first `git status` starts a detached `git fsmonitor--daemon` that nothing stops. Per lane worktree, set core.fsmonitor=false in config.worktree (only if extensions.worktreeConfig is already on; without it `--worktree` either errors or, on a git that allows it, writes the SHARED config and switches the main checkout off too, so the helper skips) and run `git fsmonitor--daemon stop` before `worktree remove`. Never kill the daemons by name or pid.
mechanism: on the MLV-App host (git 2.40.0.windows.1) 65 daemons ran for 64 worktrees, the oldest 17 h old, 3.2 GiB private in total, with host commit at 61-64 GiB against a 60 GiB dispatch gate that then refused lanes for hours. A daemon's cwd is the profile dir, so cwd cannot map pid to worktree; `git -C <wt> fsmonitor--daemon status` maps worktree to daemon. Hooks that run `git status` over every worktree start one daemon each.
check: `py -3 -m pytest tools/coordination/test_coordination_guardrails.py -k fsmonitor -q`
supersedes: none
evidence: measured
- **Guard:** tools/coordination/lane-fsmonitor.ps1, called from Invoke-Lane.ps1, Invoke-Workstream.ps1, Invoke-WorkstreamLoop.ps1 and Retire-LaneWorktree.ps1; both helpers refuse the main checkout.
- **Order:** the disable (and a stop of any daemon already running there) runs BEFORE the first git command that reads the worktree's index, on every path that reuses an existing worktree, including the continuation branch that refuses a dirty tree. Pinned by an order test.
- **Limits:** a daemon started in a live lane by something other than the lane keeps running until the lane ends; the helper skips when the extension is off. `Retire -WhatIf` writes the worktree-scoped setting (the sweep already stamped config).
- **Outbox:** outbox:bbee54a0b3de8308 mlv-app:d754de31bf5d

## mlv-app/pin-runner-cache-never-repairs-same-size-corruption
rule: a blob cache that is re-verified on read must also be repaired on write: when the bus clone supplies verified bytes, `cache_put` replaces a cached file that is present but not the pinned bytes, whatever its size.
mechanism: bus tools/factory/pin-runner.py (pin 28fc1ee1; vendored at MLV-App factory-pins/pin-runner.py:312-331): `cache_get` ignores a cached blob that fails its hash, `pinned_bytes` then reads the bus and calls `cache_put`, which returns early when the cached file has the same size as the new bytes. A same-size corrupt entry (one flipped byte) survives every bus-backed run. Measured 2026-10-18: a run with a bus clone exits 0 and leaves the entry corrupt; the next run with no clone exits 3 UNAVAILABLE although the pin had run cleanly on that box. Never wrong bytes (the failure is loud), but the docstring promise that a seen pin keeps running without the clone does not hold.
check: `py -3 -m pytest tests/coordination/test_check_doc_size_by_pin.py -k same_size_corrupt -q` asserts the safe half (corrupt bytes never run). The repair is the bus owner's: in `cache_put`, skip only when the cached file passes `check_bytes`; then re-pin.
supersedes: none
evidence: measured
- **MLV meanwhile:** it edits no pinned bus artifact. A corrupt entry costs one offline failure (exit 3, nothing runs); cure: delete `%LOCALAPPDATA%/factory-pins/blobs/<blob id>`, run once with the clone present (docs/22 "Pinned runs").
- **Origin:** CoS #491 I1, folded into CHECK-DOC-SIZE-SINGLE-SOURCE-1.
- **Outbox:** outbox:eee5adb67a4d6939 mlv-app:577aff6fd4af

## mlv-app/smb-listing-that-opens-files-feeds-the-av-scanner
rule: Never list a large SMB directory with a tool that stats every entry (Git for Windows `ls -t`, `ls -l`, `find -newer`); enumerate names and times from the directory listing (.NET `EnumerateFileSystemInfos`), keep the newest N, and rotate mailbox directories into dated archive folders.
mechanism: The MSYS coreutils stat opens each file to read its times, and real-time antivirus scans every open, file by file over the network. A directory enumeration returns the same metadata without opening anything. A process-name exclusion for git.exe does not cover usr\bin\ls.exe. Measured 2026-10-17: `ls -t` of a 20.7k-file job mailbox ran over 10 minutes at about 48 s of scan time per minute; the enumeration listed it in about 2.5 s.
check: pwsh -NoProfile -File tools/testing/test-agent-share-rotation.ps1 (MLV-App; bounded lister plus whole-job rotation)
supersedes: none
evidence: measured
- **Outbox:** outbox:9a30098636db2db4 mlv-app:d22b6cf2ba5d

## mlv-app/pin-aware-doctrine-outbox-hook-and-ref-check
rule: a project that runs doctrine_outbox.py by pin sets `tool_pin` in doctrine-outbox.config.json; the installed pre-push hook then runs the pin through factory-pins/pin-runner.py and the debt and drain ref check accepts the pin, so the project can drop its local copy.
mechanism: the hook ran `$REPO_ROOT/<tool_rel>` and require_tool_at_ref demanded `tool_rel` at the ref, so a project that pinned the shared outbox and deleted its copy bricked its own pushes (CoS repro on a4480947). A config without `tool_pin` behaves exactly as before. The file changed, so the digest below replaces the earlier card's.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: `py -3 -m pytest -q tests/coordination/test_doctrine_outbox_hooks.py -k pin` in MLV-App: the fixture pins the tool, holds no copy, installs the hook and pushes through it.
supersedes: mlv-app/one-config-driven-doctrine-outbox-pr-470 (its digest; the tool gained `tool_pin`)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py from the MLV-App PR OUTBOX-PIN-AWARE-TOOL-AT-REF-1 as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 980884caa698efd4352e776300876d90edfd65c39dfbd8ad38627ecd9b5bb10a.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`. A pinned run is `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`. Then set `"tool_pin": "doctrine-outbox"` in the config and run `install-hooks` through that pinned command once.
- **Follow-up:** OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the hook and ref check. Only after the bus holds the file and the project's pin is reviewed does that project delete its copy.
- **Outbox:** outbox:1f4aecacdff90fe5 mlv-app:f5015de9fb77

## mlv-app/one-config-driven-doctrine-outbox-ruling-supersedes-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate: a config-driven superset of the old hook commands, a pin-aware hook and ref check (doctrine-outbox/README.md), and a `validate` refusal of a ruling candidate with no `touches/supersedes:` list of rule ids or bus paths at the bus tip. No `tool_pin` behaves as before.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version. In MLV-App `py -3 -m pytest -q tests/coordination/test_doctrine_outbox_hooks.py -k pin` pushes through the hook with no copy.
supersedes: mlv-app/one-config-driven-doctrine-outbox-pr-470 (its digest), mlv-app/pin-aware-doctrine-outbox-hook-and-ref-check (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 2b50558037d2d0d472162676d04ed077e0c09bd191d7cce85391e75e7a9fa84e.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:73caf5cfc6ef728c mlv-app:cee9631abe0a

## mlv-app/one-config-driven-doctrine-outbox-exercise-3
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json at the project root. A project never edits the tool and keeps its local copy (see Pin).
mechanism: tool-census hashes whole files, so per-project copies drift. The mlv-app copy is the candidate for tools/factory/doctrine_outbox.py: the config-driven superset of the hook commands, with a fail-closed `validate --exercise` (routes are checked in a scratch clone, never the live bus; the clone and read-only git routes run with no host git config, filter or hook; the rest are existence-checked).
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin tools/factory/ and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-pr-470 (its digest; same file plus route check)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py from MLV-App card CARD-ROUTE-EXERCISE-3 as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 5967e137cdfbc39893d8e1f8fc624a50fe0ef75e5776a4595245418fcf9c1ad1.
- **Pin:** each project reviews that bus SHA and runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`. A pinned run is `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`. KEEP the local copy: deleting it bricks the push hook and reads debt as UNKNOWN TOOL_ABSENT_AT_REF.
- **Follow-up:** OUTBOX-PIN-AWARE-TOOL-AT-REF-1 makes the hook config-driven and `require_tool_at_ref` accept a pinned tool; a project deletes its copy only after it ships.
- **Outbox:** outbox:74c853f5d2e30823 mlv-app:1a4a9e7b65ce

## mlv-app/a-cited-verdict-is-not-a-review-leg
rule: a review verdict cited in a commit message, a PR body or a ledger line is never a leg; only a `review/<seat>` status on the exact head SHA, a `[[pub:]]` JSON comment whose `head_sha` equals the head, or a GitHub review whose `commit_id` equals the head counts, a merge needs one Claude-family and one Codex-family leg (two same-family legs are not two), and no summary or ACK says "keyed" or "APPROVE" for a PR without one of the three on its current head.
mechanism: factory ACKs promised fresh legs on the final head while the open PRs showed 0 of 2 published legs on their current heads; on PR 462 the r2 keys were cited only in commit messages and r3 had none published. A push moves the head, so a verdict cited for an earlier head is not a leg for the current one. Sources: CoS ask 6219052910 and hub ACK 6223438673 on PR 454. Extends card local-review-keys-are-not-legs-until-published, which defines the status form; this one names the citation shape and the two other accepted forms.
check: gh api repos/SuperDimensionalSpaceFortress/MLV-App/issues/comments/6223438673 --jq .body prints the rule under item 3. For any open PR, a head SHA with a cited verdict and none of the three published forms is the finding.
supersedes: none
evidence: measured
- **Guard:** the board-local merge-enqueue hub tool refuses a merge or enqueue unless the status gate (rule TIP_LEGS) finds the legs on the head, counting only the `review/<seat>` status form (a head with only a `[[pub:]]` comment or GitHub review is REFUSED_LEGS); it is untracked, so the tracked copy of the rule is in agents/orchestration-tiering.md
- **Outbox:** outbox:00323059bb1a8141 mlv-app:3130b70210d3

## mlv-app/new-write-roots-need-a-defender-exclusion-alert
rule: a change that creates a new heavy-write root (scratch or worktree parent, build tree, temp prefix, per-test LOCALAPPDATA folder) registers it in a machine manifest; a session-start check prints ONE copy-paste elevated command for every unacknowledged root. Agents never add exclusions: a security setting, and unreadable without elevation.
mechanism: a 16-core host sat at 91-100% CPU with Defender at 1.3-1.7 cores despite a long exclusion list. A 60 s Defender performance recording traced the scans to roots created after the list: a test scratch tree moved to a new top-level folder, a `-state` sibling of an excluded tool folder, per-test LOCALAPPDATA folders, and the 8.3 form of an excluded temp path. Image-name process exclusions missed Git's `ls.exe`/`grep.exe`. After the owner added the roots and the unbounded share listing was stopped, Defender fell to about 0.2 core.
check: owner, elevated, `New-MpPerformanceRecording -RecordTo $env:TEMP\mp.etl -Seconds 60; Get-MpPerformanceReport -Path $env:TEMP\mp.etl -TopProcesses 20 -TopFiles 40`; a project write root in TopFiles is the finding.
supersedes: none
evidence: measured
- **Guard:** PROPOSED in softwarefactory-fleet-doctrine PR #89 at `tools/machine/fleet-defender/`, pending merge. Once #89 merges, the code that creates a root runs `Register-DefenderRoot.ps1 -Path <root> -Project <name>` (unelevated, one manifest row); an owner-installed SYSTEM task excludes allowlisted roots (long and 8.3 forms) and a SessionStart hook prints ONE elevated command for the rest. After #89 merges, install once per machine, owner elevated: `pwsh -NoProfile -File <bus>\tools\machine\fleet-defender\Install-FleetDefenderRoots.ps1 -LocalPolicy <machine policy>`.
- **Do not:** list a network share unbounded (`ls -t`): Defender scans each file over SMB, measured at 48 s of scan per 60 s on a 20k-file folder.
- **Outbox:** outbox:8c6f55491f950f35 mlv-app:a809fb24a1c7

## mlv-app/one-config-driven-doctrine-outbox-markup-forms-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate: a config-driven superset of the old hook commands, a pin-aware hook and ref check (doctrine-outbox/README.md), and a `validate` refusal of a ruling candidate with no `touches/supersedes:` list of rule ids or bus paths at a given bus clone's tip, read once per item. No `tool_pin` behaves as before.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version. In MLV-App `py -3 -m pytest -q tests/coordination/test_doctrine_outbox_hooks.py -k pin` pushes through the hook with no copy.
supersedes: mlv-app/one-config-driven-doctrine-outbox-ruling-supersedes-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 3fe7827b4908b50d6fdda0fe98cdf3d2c31f4f44d44ed448efd82cd13c19f8ca.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:438c85d9a9a914d8 mlv-app:1edef88f0792

## mlv-app/dot-is-advisory-factory-quality-compensates
rule: In mlv-app, CoS (Dot) review is advisory, never a merge precondition: the fleet CoS merge-gate is DISTINGUISHED here. Merge bar: two authenticated exact-head keys, green hosted CI, CLEAN, not draft, plus a third adversarial key on HIGH-RISK paths. The 24 h ACK/DISTINGUISH reply duty stays.
mechanism: Owner ruling 2026-10-20, verbatim: "I dont want dot to be a blocker. Dot's review is a nice to have but the software factory should be shipping good code. Id rather improve factory's quality than let dot be a blocker. Lets update the posture so we keep throughput and quality somehow". Compensation: (1) key3, primed with the key attack catalogue and the Dot record as data, on HIGH-RISK paths; (2) Dot findings naming a concrete defect become a fix round (open PR) or a P1 fix card plus revert card (merged PR); (3) 7-day escape metric, Dot-demonstrated defects on merged PRs plus reverts: above 2 widens the catalogue and the key3 path list.
check: git grep -n -i "never merge a card" -- CLAUDE.md AGENTS.md returns nothing
supersedes: none
evidence: reported
- **Outbox:** outbox:b71720954432baa5 mlv-app:b1230561f724

## mlv-app/per-turn-hook-tree-walks-grow-the-kernel-pool
rule: A hook or heartbeat that runs every turn or every few minutes must never walk the whole board tree. Govern git-ignored state through an explicit allowlist of roots (an unlisted tree is enumerated zero times, reported by name) and prune wholly exempt directories BEFORE descending. Bound receipt scans by a recency window on the receipt FILE's own mtime, never its directory's: on NTFS an in-place rewrite does not move the parent directory's mtime. Gate commits on RAM plus pagefile maximum, not RAM alone.
mechanism: Host up 6.8 days: paged pool 13.2 GB, nonpaged 5.0 GB (normal 1-2 GB) with 21.7 GB RAM free, while a `RAM - 4` commit gate refused lanes. A 3-minute xperf FILE_IO trace ranked the board heartbeat (4.47M file events), the Stop-hook doc-size check (6.1M) and a checkpoint run (5.2M) first; the heartbeat and doc-size check walked the whole board incl. its git-ignored state tree; the checkpoint scan was already bounded to run dirs at depth 0/1. Counted in-process 2026-10-22 (Python touches, not xperf events): doc-size 837,710 paths per run, 155,544 after pruning exempt trees, 47,215 after the allowlist; project tools/session-checkpoint.py 114,055 per Stop event (~4,700 opens), then 102,566 touches but 663 opens with a per-file 72 h filter (a directory-mtime filter reached 25,896 but lost a receipt rewritten in an older run dir). That project copy is not wired in any settings file today and who launched it in the trace is UNKNOWN; the live per-turn hook is user-scope ~/.claude/hooks/session-checkpoint.py, unchanged.
check: py -3 -m unittest tools.repo_hygiene.test_check_doc_size_walk tools.repo_hygiene.test_session_checkpoint_receipt_window (MLV-App). Elsewhere: read `\Memory\Pool Paged Bytes`; over about 4 GB, run the elevated FILE_IO trace and count `File*` events per process.
supersedes: none
evidence: measured
- **Outbox:** outbox:8d66845b16a4e41b mlv-app:75fe23b853ec

## mlv-app/one-config-driven-doctrine-outbox-sent-item-guard-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, with a pin-aware hook (doctrine-outbox/README.md). New: `check-commits` and the pre-push guard refuse a commit that edits an outbox item whose key the sent ledger records (SENT_ITEM_EDITED), since the new key republishes it. A new item naming it, as a complete token, on a `supersedes:` line is the one allowed edit; no ledger or one with no readable key is the typed skip sent-ledger-absent or sent-ledger-unreadable.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-markup-forms-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes e1951f901ab8ab30b81ecfd1777df6c9d351278a929faa969bbb2ec1009d4891.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:47de696f362d3324 mlv-app:34f0f4a88405

## mlv-app/one-config-driven-doctrine-outbox-sent-ledger-read-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). One strict sent-ledger read now serves the drain, the kernel drain, debt and the SENT_ITEM_EDITED guard: no ledger is the skip sent-ledger-absent; one that cannot be stat-ed, opened or decoded exits 2 as sent-ledger-unreadable; any row without a 16-hex `key` exits 2 as sent-ledger-partial; a ledger with no rows is the skip.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-sent-item-guard-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 20805eb68f1e678201bd382efee4a09a50206b8ee961aa1e925512f6287cefc9.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:a0695837f576726a mlv-app:c975f3c362ce

## mlv-app/one-config-driven-doctrine-outbox-comment-history-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). This revision changes comments only: the round history and two commented-out `candidates.extend(...)` lines in `_remote_default_base` become one invariant line, so the single source carries no dead code. Behaviour is unchanged.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-sent-ledger-read-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 2b772034ce668f18e8776933ecded511e325cdc20f5dee674ec4194523dcca4c.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:a9e0139d6d31cb0f mlv-app:d9a4160e9ebb

## mlv-app/agent-bridge-stop-hook-whole-tree-doc-size-sweep-25s
rule: agent-bridge owns this; MLV-App does not edit it. Its per-turn Stop hook must not run the full doc-size sweep. Check only documents changed this turn, or cache verdicts by (mtime, size), or run the full sweep at pre-push or on a schedule. Keep any walk pruned of exempt trees before descending (precedent mlv-app/per-turn-hook-tree-walks-grow-the-kernel-pool), and compare size before reading a 1 MiB prefix per file.
mechanism: Measured 2026-10-22, read-only, agent-bridge 3760d5de. `.claude/settings.local.json:27` registers `hook_doc_size.py --stop` as a Stop hook; `tools/hook_doc_size.py:117` runs `check_doc_size.py --sweep --quiet-ok`. One sweep: 23.6 s in-process, 25.4 to 26.3 s over three timed runs; 600,174 IO-Other ops (about 25,400/s), 501 MB read, 0 written; 7,276 files governed, 6,539 from an unpruned `rglob` of the git-ignored state tree (`tools/check_doc_size.py:424`). It exits 1, so `--quiet-ok` prints a 39 KB report each time. By code reading the cost is `is_wal_copy` (:238-263, opens every file, reads up to 1 MiB) and `nested_checkout_root` (:292). A host census ranked it first for IO Other at 23,676 ops/s.
check: run agent-bridge `check_doc_size.py --sweep --quiet-ok` in-process under `py -3 -I -B`, read `psutil.Process().io_counters()` and wall time. Fixed means under about 5 s and 100,000 other-ops per Stop event.
applies: agent-bridge, mlv-app
supersedes: none
evidence: measured
- **Outbox:** outbox:2a57003ad2dbd9f7 mlv-app:821102adca3d

## mlv-app/one-config-driven-doctrine-outbox-nlf-old-git-refuse-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). This revision makes the bus read refuse, by name, a git that ignores GIT_NO_LAZY_FETCH (older than 2.44, or a version it cannot read) when the bus clone is a partial (promisor) clone, so a ruling-target check can never lazy-fetch from the bus's remote mid-lookup; a full bus clone, or a git that honours the variable, reads as before.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-comment-history-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 4e29138114f4f6a04484605d11fcd3502f639eada1f6a84599b4a1f518411fa5.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:93777e2ae83d182e mlv-app:3582f955ad95

## mlv-app/check-doc-size-prune-before-descent-and-extra-roots
rule: A per-turn doc-size gate must not walk what it will never govern. In a worktree scan, prune a directory before descending when an exempt glob of the form <dir>/** or <dir>/* covers its whole subtree (an extra root at or below such a dir included), and let a config name extra_roots so only those directories plus the top-level files are walked.
mechanism: bus tools/factory/check-doc-size.py (c82bddb) enters every directory and filters by exempt afterwards: in mlv-app's own doc-size walk 837,710 paths per run, 155,544 pruned, 47,215 with roots. Pruning is verdict-neutral (fnmatch star crosses slash); other glob shapes still walk. extra_roots is a non-empty list, scan worktree only (else exit 2); a bad root is a typed note, never a crash.
applies: mlv-app, conjugal, cloudvore
check: git apply the pinned patch (see Adopt) to bus c82bddb, run tools/factory/check-doc-size.tests.py: old tool red 8 of 31, patched green 31 of 31; the 3 fixture configs print byte-identical output (sha256 pinned in the tests).
supersedes: none
evidence: measured
- **Adopt:** bus steward applies the 20744-byte patch (LF sha256 bcf0b273d00d8bb8143f6555b891ec185c71abaa6f3f6ba430cd2d2626d2e1b5), blob doctrine-outbox/20261023-bus-check-doc-size-predescent-prune-extra-roots-r3.patch at mlv-app commit 223a06460de78c819fb93d27738a9d51502977bc (not in the outbox: an item is a .md card of at most 2000 bytes), to bus c82bddbac001bfeb488493dc8910402753904ed8: check-doc-size.py git blob 62485339 to 10ecdde7, its tests git blob 71f36aed to e4d8b571.
- **Outbox:** outbox:baedc47635ca8347 mlv-app:56e990a4f1af

## mlv-app/worktree-remover-must-see-detached-drivers
rule: a remover that frees a lane worktree asks one shared live-reference guard right before it removes, and refuses on a live process naming the path (path-prefix match: lane-X-1 is never named by lane-X-10), on a live pid recorded in a run dir (pid file, child record, receipt pid) whose command line names the worktree or that run dir while the run dir names the worktree, and on any census failure (unknown is never free): a run-dir record or tie file that exists but cannot be read (a real lock, access denied, anything but "gone") refuses as rundir-census-failed naming the file and error class, and a tie scan that hits its file cap refuses the same way naming the run dir and the files read, never as absent evidence. Run-dir files are opened sharing ReadWrite|Delete: a log a live lane or detached driver merely holds open for writing is read, never refused, so an unrelated live run dir leaves other worktrees free. One typed REFUSED line, with reason=, per refusal.
mechanism: 2026-10-24 06:02Z a retention pass removed a worktree under a detached venue driver whose command line named only its run dir; the lane that launched it had exited (receipt complete). A command-line regex and a running-receipt check both read it as idle; the driver then logged "not measured" every 5 min for 40 min. In Invoke-VenueChain only, a missing driver script is now typed (VENUE_DRIVER_SCRIPT_MISSING path=) and stops the chain; lane-local drivers are not yet wired.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_retire_lane_worktree.py -k "live_refusal or live_driver or prefix_sibling or census or dead_driver" (28 cases; the refusal cases were RED before their fix, the dead-driver, gone-record, other-worktree and write-held-log cases pin no over-refusal).
supersedes: none
evidence: measured
- **Outbox:** outbox:ae01969234b6ce0b mlv-app:3bb3ba38b0d5

## mlv-app/worktree-guard-unknown-holder-and-encoded-driver
rule: the shared live-reference guard a worktree remover calls is fail-closed on the holders it cannot read, not only on the ones it can: a live candidate whose cwd cannot be read (probe unavailable, or unreadable and not exempt by creation time or service owner) or whose -EncodedCommand does not decode refuses with a typed reason (cwd-unknown / cwd-probe-unavailable), and a run-dir driver's tie to its run dir is read over its command line with every -EncodedCommand argument decoded, so a run dir named only inside the base64 is a live driver. Only a remover that renames the root first (the rename settles an unreadable cwd) may defer the unreadable-cwd case; one that removes directly may not. Every tracked launch site that starts PowerShell from base64 or detaches a process is listed in a census test with the reason the guard still sees it.
mechanism: 2026-10-24 Dot reconciliation of PR #654: the guard built a list of unknown holders and never read it (FREE), and matched run dirs against the raw command line only, while agent tools and the lane job host launch `pwsh -EncodedCommand`. The census found one encoded lane launch on master (Invoke-Lane's Claude job host), safe because its child names the run dir through --settings and is recorded in <run dir>\<lane>-NNN.child.json.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_retire_lane_worktree.py -k "b1_ or b2_ or launcher_census" (11 cases; the 6 refusal cases were RED before their fix, the older-than-worktree and other-worktree cases pin no over-refusal).
supersedes: none
evidence: measured
- **Outbox:** outbox:09193157673a89ba mlv-app:8ee5c0614305

## mlv-app/pr-provenance-is-a-receipt-bound-record-not-a-footer
rule: a PR states which provider and exact model played each role (implementer, fixer, reviewer keys, third key, verifier, execution agent) from the lane receipts, not from an authorship footer: provider from the receipt engine, the resolved model id (or "claimed: <requested>" when none was resolved), and the full 40-hex SHA each row is bound to (a key's subject_sha, a producer's DONE sha), with "unbound" when it cannot be derived and "stale (other head)" when it names an older head. A footer is "claimed by footer, unverified". CI is listed apart as not a model. The section is record-only: a missing or stale one prints one advisory WARN line and never blocks a merge.
mechanism: 2026-10-24 the owner asked (dot notice on MLV-App #660) for provider and model per role on every PR, because a Co-Authored-By footer names whatever the committer typed and says nothing about who reviewed which head. The receipts already carry engine, resolved model and effort; a key's verdict JSON carries subject_sha. tools/coordination/pr_topology.py renders, splices and checks the block (check always exits 0).
applies: mlv-app
check: in mlv-app, py -3 -m unittest tests.coordination.test_pr_topology (27 cases: render roles and stale rows, claimed/unreadable receipts, idempotent splice, check exit 0 on every input, malformed markers plus a stale head never read as ok).
supersedes: none
evidence: measured
- **Outbox:** outbox:cb67bfd80ac211a5 mlv-app:345bc296ccc3

## mlv-app/defect-regression-evidence-is-a-record-not-a-gate
rule: for each demonstrated defect (a key BLOCKER, a confirmed Dot/Grok finding, a merge_group failure that is not a flake) the landing PR body records a row: the regression test that is RED on the old sha and GREEN on the new (two different shas), the adversarial combination tests or "none" with a reason, and a disposition of fixed, distinguished: <reason> or deferred: <CARD>. A missing field reads MISSING and is never invented. The record adds no merge precondition: an incomplete or absent block prints one advisory WARN line and never blocks, and escape counts (merged defects, reverts, non-flake merge_group failures, repeat failures) come from the same records. A record whose schema, pr or head_sha differs from the PR and head the block is rendered for (or is missing) is marked UNBOUND with the reason and counted in check's WARN, never shown as bound. A merged defect needs a fix time after the merge, else it is "undetermined".
mechanism: 2026-10-24 the owner asked (dot notice on MLV-App #660) that escapes and repeat failures show up daily, and the hub re-scoped the card to evidence-only. Without a record, "the fix has a regression test" is a claim in a commit message; with one, the old-code RED sha and the combination test are named and a repeat of the same test id or claim across two PRs is countable. tools/coordination/defect_ledger.py renders, splices and checks the block (check and escapes always exit 0).
applies: mlv-app
check: in mlv-app, py -3 -m unittest tests.coordination.test_defect_ledger (72 cases: render and MISSING, record binding, idempotent splice, check exit 0 on every input, a 7-day escapes window with flake exclusion, fix-after-merge and --now rules, repeat clusters, unpaired markers and equal old/new shas never read as ok).
supersedes: none
evidence: measured
- **Outbox:** outbox:92e611a4ad27f53e mlv-app:95e9ff8f5d51

## mlv-app/launch-site-census-per-site-whole-repo-1
rule: a census of the launch sites a live-reference guard must see classifies SITES, not files, over every tracked *.ps1 / *.psm1, read from the language's own parser, never a hand-written tokenizer. Each base64 (-EncodedCommand) or detached (hidden Start-Process, WMI process create) launch is pinned per site with the reason the guard still sees it; a second site in a classified file, or a pinned site that moved or vanished, fails like a new file. A string executed but built at run time is an `unresolved` site that fails until classified. A variable resolves to a literal by allowlist only (a same-scope literal before the read): any other binder blocks it, a dynamic name (non-constant member or variable name, a splat with a source off the allowlist) blocks every name, and a parameter-metadata walk proves no *Variable* parameter escapes. Bounds: PowerShell scripts only; tests and the guard are excluded; variable flow stays within one file; ProcessStartInfo launches are not a detached shape.
mechanism: 2026-10-24/25 reviews of PR #665 and #669 r1-r3. A file-level found-set let a second launch hide in a classified file; three Python tokenizer rounds each closed only the named holes; the AST read closed them; r4-r6 reviews (Dot, Grok) kept finding binders (a shadowing param, qualified writes, Tee-Object -Variable), so r7 replaced the per-writer chase with the allowlist and the metadata walk; r8 put splat sources on it.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_retire_lane_worktree.py -k launcher_census (159 cases; 6 RED before r8) and python -m unittest tools.repo_hygiene.test_launch_site_census_binders (131 binder spellings; r5 missed 112).
supersedes: 20261024-worktree-guard-unknown-holder-and-encoded-driver (its census sentence said "every tracked launch site" over two roots)
evidence: measured
- **Outbox:** outbox:26c13460f506dc67 mlv-app:7363f1eba743

## mlv-app/merge-queue-push-master-rerun-is-a-same-sha-duplicate
rule: where master takes only merge-queue commits (no bypass actors, enforce_admins on) and merge_group runs the same jobs and filters as push, a workflow's push:master trigger repeats the merge_group run of the same sha and, with cancel-in-progress, posts false failure contexts on master; run a required workflow on pull_request and merge_group only. Keep push for a workflow that has no merge_group run.
mechanism: tests.yml ran on push:master and merge_group for one sha; two close master pushes cancelled the older push run (39 of the last 100 push runs), and fail-closed `if: always()` aggregators then posted a failure context on a commit whose merge_group run was green. Every first-parent master commit since 2026-10-24 (67 on 2026-10-31) had a success merge_group run on its exact sha (the check command, run per `git log --first-parent` sha).
applies: mlv-app
check: the push run for landed master sha S is redundant only if `gh run list --workflow tests.yml --event merge_group --limit 400 --json databaseId,headSha,conclusion --jq '.[]|select(.headSha=="S" and .conclusion=="success")'` prints a row AND `gh run view <databaseId> --json jobs` shows every required job as success. Check-name presence or count on S proves nothing, because the push run posts the same names; names supplied only by push, only by workflow_dispatch, or by a failed merge_group run leave redundancy UNPROVEN. Count push cancels: `gh run list --workflow tests.yml --event push --branch master --limit 100 --json conclusion`.
supersedes: none
evidence: measured
- **Outbox:** outbox:c1eba14a435bb1e5 mlv-app:c1c814d6d937

## mlv-app/heavy-slot-waiter-poll-and-unreaped-nul-records
rule: a heavy-slot queue waiter should check liveness only for queued pids (GetProcessById), not by a whole-host process snapshot per poll. Sweep a malformed or all-NUL queue record only when ALL hold: (a) its LastWriteTime is older than MalformedSweepMinAge, a parameter at or above QueueStale (30 s, :24); (b) a read error never triggers a sweep; (c) a parsable record keeps the PID + start-time identity check; (d) removal is identity-safe and serialized: one sweeper at a time (named lock around move-check-restore); File.Move the record to a unique .sweep name, re-read it, delete it only if still unparsable; if it parses, a writer replaced it: move it back without overwrite; on a restore collision never infer republication from path existence (concurrent quarantines of V0/V1, V0 restored first, delete V1): keep the record with the newer heartbeatAt; on any other restore failure keep the moved file. No delete-by-pathname. For the heavy-slot owner to adopt or distinguish.
mechanism: an ineligible waiter sleeps, then Test-MyTurn calls Get-ProcessTable ([Diagnostics.Process]::GetProcesses()) and rereads every queue/*.json. Read-Json returns $null for a read error and bad content alike, and Get-LiveQueue's `if (-not $e) { continue }` precedes its -Sweep branch, so it is reread every poll, never removed. Write-JsonAtomic (:100-107) renames a tmp file over the path, so an old malformed record has no live writer. The heartbeat (:653-655) only recreates a wrongly removed record.
check: sample each `heavy-slot.ps1 run` pid's TotalProcessorTime twice, 10 s apart (delta/10); run Format-Hex on the oldest queue\*.json. MLV-App cannot patch the installed copy (tools/coordination/build-guard.ps1:152 pins its SHA-256).
supersedes: none
evidence: reported
- **Guard:** none yet (the installed heavy-slot is owner-installed; a fix ships as a new version; consumers re-pin)
- **Outbox:** outbox:a4234c2dfd3a5f8b mlv-app:532324a9ddca

## mlv-app/rg-files-hidden-over-temp-drives-kernel-time
rule: locate a known file by its known path (Test-Path, or the run dir the lane itself wrote), never with `rg --files --hidden` rooted at %TEMP% or ~\.claude. If a walk is unavoidable, root it at the narrowest sub-path, drop --hidden and -uu, cap it with `rg -j 2`, and use a timeout that kills the child, not only the tool call. For the owners of Codex lanes and pwsh -Command callers to adopt or distinguish.
mechanism: those trees are huge and mostly hidden, and the walk is metadata syscalls, so it shows as kernel time, not user time. A lane prompt or tool that repeats it re-issues it after a kill. A Claude PreToolUse hook cannot stop it in a Codex lane, because Codex does not run Claude hooks.
check: on a hot host, sample Get-Process rg twice 10 s apart (TotalProcessorTime delta / 10 = cores), then read its command line once to see the root it walks.
supersedes: none
evidence: reported
- **Guard:** none yet (a Codex lane runs no Claude hook; the fix lives in each lane prompt or tool)
- **Outbox:** outbox:c9946cfd88238095 mlv-app:532324a9ddca

## mlv-app/vendored-bridge-test-lacks-upstream-native-entry-pin
rule: a test that mocks subprocess.run but not the native fast path before it depends on the host's process table (Windows ignores a pid's low two bits, so 789 can reach a live 788). Pin native_process_entry to None; never skip or deselect the test.
mechanism: test_server_wrapper_process_entry_prefers_pwsh_for_cim (test_server_wrapper_phase2.py:859) failed on the hosted runner with AttributeError on call_args=None, then passed on rerun. server.py:302 returns when win_process.py:314 native_process_entry answers, so the mock is never called. Forced onto a live pid and live pid+1: unpinned fails 2 of 2, pinned passes 2 of 2; unforced 40 of 40 pass. Upstream pinned it in cccf7b4b (PR 2), its trampoline sibling in cf4a9964 (PR 22); the in-tree copy has no pin. The hosted pid is a hypothesis.
applies: mlv-app
check: `py -3 tools/coordination/check_bridge_native_pin.py fork/master` RUNS the vendored test with the native fast path forced to a live pid (needs tools/agent-bridge/requirements.txt) under CI's package identity. The forcing is written into the extracted core/win_process.py (reload cannot undo it); the forced entry counts its calls (any is UNPINNED). A sys.monitoring observer (3.12+, all threads) flags a server._wrapper_process_entry frame returning its native result. Both are armed before the test module is imported, never cleared, and the verdict comes from the last atexit callback: the check covers import, construction, run and process finalization (a live thread or raising atexit callback is UNKNOWN). UNPINNED now (exit 1); fixed only when PINNED (exit 0). A skipped, shadowed, overridden or aliased pin, an absent test or any error is never PINNED. Guard: test_server_wrapper_phase2.py::ServerWrapperPhase2Tests::test_server_wrapper_process_entry_prefers_pwsh_for_cim in layibabalola/agent-bridge.
supersedes: none
evidence: measured
- **Outbox:** outbox:9e9798ef9a0f97a3 mlv-app:bceb680af4ec

## mlv-app/worktree-guard-unreadable-script-is-unknown
rule: a worktree guard that finds holders through the script text a live process can load treats a named script that exists and cannot be read as an unknown holder and refuses, naming the pid and the file. It never reads as a no-hit. A confirmed-missing candidate stays a no-hit, because the path regex matches many words that are not files. Tell the two apart with a call that throws (File.GetAttributes), never with FileInfo.Exists, which reads false for a denied file as well as a missing one. A rename probe does not settle this row: it sees only handles under the tree, and such a holder may have none. A holder row built by a caller may omit its optional fields (file, file error, creation time); read each one safely, so a missing field still yields the refusal that names the pid instead of a thrown error that every caller reports as an anonymous failure. Measure a new refusal against the live process table through the non-deferred path before shipping it, since a holder row refuses every worktree on the host.
mechanism: 2026-11-05, reproduced through the full gate: a live holder with its cwd outside the tree, its only link a dot-sourced sibling held open FileShare.None, was retired with the rename probe passing and the worktree deleted under it. The corpus dropped the file in a catch, and the index skipped the holder because its cwd was known. On this host the new row was 0 of 6 snapshots of about 600 processes. The size, file-count and depth bounds have the same silent gap and stay open: 5-7, 19-25 and 32-47 live processes per snapshot, so refusing on them would stop every retirement.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_retire_lane_worktree.py -k "full_gate or live_refusal_guard_refuses_an_unreadable" (10 cases RED before the fix; 3 absence and dead-process controls pass on both).
supersedes: none
evidence: measured
- **Outbox:** outbox:f363c1617622ed9a mlv-app:bf3d1598b6ae

## mlv-app/a-blind-prompt-is-not-a-blind-session
rule: audit a blind or low-context Claude key from its session files, not its prompt. Run it with CLAUDE_CODE_DISABLE_GIT_INSTRUCTIONS=1, and scan hook output for the study's own name as well as the subject's.
mechanism: grepping the prompts found 0 hits while the Claude CLI's git snapshot put recent commit subjects (card, round, an earlier reader blocker) into session context. User-scope SessionStart hooks also printed commit subjects, live command lines and open branches, so all 13 Claude keys saw the study's name. Codex keys get no such hooks: the exposure is on one family and its effect on catch counts is unmeasured. With the variable set, the snapshot was absent from all 7 round-two Claude sessions on CLI 2.1.318; other versions were not checked.
applies: mlv-app
check: count `gitStatus` in each key's session file (0 expected), then search the same files for the study's name and for card names.
supersedes: none
evidence: measured
- **Guard:** none yet
- **Outbox:** outbox:775517fbc4842c9e mlv-app:ee03bbe4e0d9

## mlv-app/a-push-gate-queuing-a-4-second-selection-gets-routed-around
rule: a shared-slot admission gate prices work by a MEASURED cost. Run small, fully-weighed work directly with one typed decision line; send everything unmeasured to the queue (fail toward the queue, never toward the bypass); bound the direct path by a timeout and an overrun tripwire that hands the rest of the batch to the queue. Never infer "small" from a guess.
mechanism: the pre-push fast-suites gate took the machine-wide heavy slot for every selection, with a flat 15-minute estimate per selector. A two-class selection that ran in 4.11 s sat fourth in the queue behind other projects, so producers on three cards stopped the gate and ran the selection by hand. The fix reads weights at the merge base and goes direct at 120 s or less, with a 4x overrun tripwire (10 s floor). First live run: three measured classes plus one unmeasured whole-file selector (85 s alone, 94 s in all) was correctly queued. The direct branch was proven in scratch repos, then ran live in later lanes and reviews (measured totals 0.2 to 10 s). Limits: the 120 s threshold is a hub judgement, weights are hosted-CI seconds, no overrun trip was seen in those live runs, and a missing heavy-slot shim still runs selectors without the slot (fail open, by design).
applies: mlv-app
check: run the guard (36 of 36 rows green; 2 of 19 on the original gate) and read the typed decision line of a real run.
supersedes: none
evidence: measured
- **Guard:** Test-FastSuitesSmallSelection.ps1 in the hub tools folder (untracked, local to mlv-app; the full path is refused by the Law 4 screen)
- **Outbox:** outbox:4ff63502c5bec90c mlv-app:ee03bbe4e0d9

## mlv-app/one-config-driven-doctrine-outbox-scratch-removal-hardening-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). This revision hardens scratch removal: a held scratch is retried, bounded; it is renamed privately, walked under no-delete-share handles against first-listed ids; an unconfirmed killed tree is the typed ROUTE_TIMEOUT. Limits: no handle off Windows; no put-aside off Linux; an EMPTY dir swapped in before the pin. Fail-closed (typed leftover): a failed pin; a creation read failing twice; a listing failing part-way.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-nlf-old-git-refuse-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 082042aec684da949b5269b3efa9e15557c53f26f0af103d895a5eec6f80d297.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:c1767b1b7ef1c5f9 mlv-app:7d239aba6c4d

## mlv-app/worktree-guard-parent-pid-chain-needs-creation-time-order
rule: a guard that excludes "the caller's own ancestors" from its holder census must not walk ParentProcessId by pid alone: the column is written at creation and never updated, so once a parent exits Windows hands its pid to a new process and the walk drops that unrelated live process from every holder check. Order each parent/child pair by the kernel's monotonic creation sequence (ProcessSequenceNumber, NtQueryInformationProcess class 64), a parent being created before its child. The wall clock alone fails both ways: after a backward clock step a GENUINE parent carries the later stamp and is refused as a holder (review r1, ANC-01). Use a live sequence only when its creation time equals the snapshot row's (the row's process may have exited since the scan); otherwise use the wall-clock order for that pair, and end the chain when either creation time is unreadable. An absent parent row exited and excludes nothing.
mechanism: 2026-11-12, hosted Tests run 43201503884 (job 131125818658, #802): the retirement test saw kept/in-use from the rename probe with holders=[] while its holder (pid 732, a recycled low pid) was alive with the worktree as cwd. "corpus files: 0" is true of any -Command holder and is not the cause. Reproduced with a Win32_Process table whose chain-top parent was created after its child: the gate returned would-retire for a live holder.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_retire_lane_worktree.py -k "recycled_parent or ancestor_chain or genuine_parent or genuine_ancestor_whose or real_process_creation"
supersedes: none
evidence: measured
- **Outbox:** outbox:edc9e5bfe42cb4d5 mlv-app:63230a610315

## mlv-app/one-config-driven-doctrine-outbox-fused-field-key-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). This revision makes `validate` refuse a card field key fused mid-line: the bus validator reads a field only at line start, so a fused key is prose to it and the card fails only after it merges. A line counts as a field exactly as the bus validator reads it (its whitespace and case folding, a value after the colon); a key quoted in a backtick token is exempt.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-scratch-removal-hardening-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes 221305becccb7412aec62ea0423693c795b668250a4ebfad45e5d44fd9c02819.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:416425f368afac65 mlv-app:fa3aec80ef9b

## mlv-app/one-config-driven-doctrine-outbox-markup-class-completeness-1
rule: the fleet carries ONE doctrine_outbox.py, in the bus at tools/factory/, pinned by each project through factory-pins; every project value sits in doctrine-outbox.config.json. A project never edits the tool; it sets `tool_pin` in its config once its pin is reviewed.
mechanism: per-project copies drift under tool-census. The mlv-app copy is the candidate, pin-aware (doctrine-outbox/README.md). This revision reads a backtick-quoted field key with one CommonMark inline pass and a fail-closed block lead: a row it cannot classify (a tab in the lead, a reference definition, a ~~~ fence, indented code) and a key after raw HTML, a link destination or a reference label are refused; a quotation before raw HTML or a link is masked. A fused key never hides in markup the bus reads as text.
applies: mlv-app, airmypc, agent-bridge, conjugal
check: on the bus run `node tools/tool-census.mjs`; once projects pin and drop their copies, the family reads 1 distinct version.
supersedes: mlv-app/one-config-driven-doctrine-outbox-fused-field-key-1 (its digest)
evidence: measured
- **Adopt:** bus steward adds tools/coordination/doctrine_outbox.py as tools/factory/doctrine_outbox.py, byte for byte; sha256 of its LF bytes e6fd0ba9a8da6d04d8aa172e4a3e7be355e03a1e4e56e79dfdd3dd9001805009.
- **Pin:** each project reviews that bus SHA, then runs `python factory-pins/pin-runner.py pin doctrine-outbox --commit <bus-sha> --path tools/factory/doctrine_outbox.py --reviewer <who> --reason <why>`, runs it as `python factory-pins/pin-runner.py run doctrine-outbox -- --config doctrine-outbox.config.json <command>`, sets `"tool_pin": "doctrine-outbox"`, runs `install-hooks` that way once. OUTBOX-PIN-AWARE-TOOL-AT-REF-1 shipped the pin-aware hook; only after the pin is reviewed does a project delete its copy. Without `tool_pin` it KEEPS it.
- **Outbox:** outbox:980b3f696e6f5b75 mlv-app:75c0d5c15291

## mlv-app/board-tooling-no-profile-path-fail-closed-dependency
rule: board tooling carries no user-profile path literal; it resolves the profile root from the environment when it launches. A missing optional dependency may fall back only when it is provably absent (the probe throws ItemNotFound and nothing else). A dependency that is present but wrong (hash drift, an empty directory, a file where a directory belongs, an unset or relative profile variable, access denied) fails closed and never falls back, because drift is the security signal.
mechanism: on 2026-11-14 the queue drain's three launch sites hard-coded one account's profile path to a pinned launcher package. On a second host and account the path did not exist, so every site held and nothing launched. One resolver now serves all three sites: path absent gives a headless fallback, path present runs the pinned code unchanged, any other outcome throws. Unknown is never read as absent.
applies: mlv-app
check: board-local, not pushed, PowerShell 7 on Windows only: the offline guard hub-autopilot/Test-QueueHeadlessTransport.ps1 (sha256 25fb78deaf6994109ee9f2563eaee905c6df825f512f5ec4031a4037a0f75b5b at the green run) ran 19 of 19 green on 2026-11-14, including S1 (no drive-letter Users literal in the script) and C1 to C4 (drift, empty directory, a file, an unusable profile variable all fail closed). Its live check needs a desktop and was not run here. No tracked test covers this clause.
supersedes: none
evidence: measured
- **Outbox:** outbox:d7e8beaa4234ec06 mlv-app:2b8ce89fb1cf

## mlv-app/conhost-headless-requotes-command-line
rule: hand `conhost.exe --headless` only quote-free tokens. It re-tokenizes and re-quotes the client command line, so a quoted cmd.exe /c line breaks. Carry the real line inside pwsh -EncodedCommand, whose decoded script gives it verbatim to ProcessStartInfo, waits, and returns the exit code.
mechanism: measured 2026-11-14: a cmd.exe /c line holding a quoted program path with a space, plus a quoted redirect, ran under conhost --headless as "'C:\Program' is not recognized". The same transport is fine for simple quoted arguments, so a smoke test with a quote-free line passes and hides the defect. Only a line shaped like the real launch shows it.
applies: mlv-app
check: board-local, not pushed, PowerShell 7 on Windows only: the board guard hub-autopilot/Test-QueueHeadlessTransport.ps1 (sha256 25fb78deaf6994109ee9f2563eaee905c6df825f512f5ec4031a4037a0f75b5b at its offline green run), check L1 (-LiveConhost) runs a real fallback line (a path with a space and an exclamation mark): exit 0, redirect written, no window in the process tree. It is live-only, needs an interactive desktop, ran green on 2026-11-14 and was not re-run for this card. Its offline checks B1 and B4 pin only the line's shape, not the re-quoting.
supersedes: none
evidence: measured
- **Outbox:** outbox:4c3ccce748849c97 mlv-app:2b8ce89fb1cf

## mlv-app/launch-gate-count-from-one-function
rule: a count that gates a launch comes from the one gate function that owns the exemptions, never from a second hand-written filter over the process census. A consumer calls that function (in a bounded child if its script-scope variables would leak), falls back to the stricter reading when the call fails, and logs a token naming each exempt lane.
mechanism: two consumers of the producer cap each re-derived "live producers" from the census and counted the exempt non-building rider as a holder: a slot-free counter on 2026-11-13, and the queue drain's fill decision on 2026-11-14. Both reported at cap while the cap gate itself would have admitted the launch, so a free slot sat unused. The exemption lived only in the gate, so every naive copy of the count was wrong the same way.
applies: mlv-app
check: board-local, not pushed, PowerShell 7 on Windows only: the offline guard hub-autopilot/Test-DrainFillCountRiderExempt.ps1 (sha256 a475d957385545417bb318c5e4a63c209f9e727bb309203b6422ca64f2d982ac at the green run) lifts the drain's real functions by AST and ran 15 of 15 green on 2026-11-14 (red on the pre-change drain); live, the fill-decision log line carries rider-exempt with the lane name. The tracked tree has no test for this clause.
supersedes: none
evidence: measured
- **Outbox:** outbox:47efeccb405856e6 mlv-app:2b8ce89fb1cf

## mlv-app/deterministic-launcher-refusal-typed-terminal-marker
rule: a launcher refusal that a retry cannot fix (no prompt file, dirty worktree, hook drift) prints a typed marker with a REMEDY, and the retry classifier makes it terminal on attempt 1. Key on the marker, never the exit code: codes collide across refusal kinds. At add time, refuse an immediate row whose prompt is missing; admit a deferred one; only warn on a dirty tree or hook drift, which can change before the row fires.
mechanism: on 2026-11-14/15 three fix rounds refused at launch for fixed reasons (missing prompt, dirty tree, a PR editing its own hook). Each re-fired as a generic failure, up to 3 times at about 15 min of a capped slot each. The launcher now prints REFUSED_FIXROUND_NO_PROMPT, REFUSED_DIRTY_WORKTREE or REFUSED_HOOK_DRIFT; the classifier ends the row and quotes the remedy.
applies: mlv-app
check: board-local, not pushed, PowerShell 7 on Windows. Guards (SHA-256): hub-autopilot\dispatch-fix-round.ps1 d534c4edb78153d0d2e78e06b15a335fb688eb1a94612ad09d4ee9228ebd5fc2; hub-autopilot.ps1 c6357f90baac46247819e44a66441e037f8413da7167a1a86a694c0dbbb469b8; Add-PendingAction.ps1 c5e127ff3402872faac16943991d2a60aab1639e3911b75e0ffa9c170fbf3ee5. 2026-11-15: Test-AddPendingActionBinding.ps1 91/91 green; Test-PendingActionRetry.ps1 7 new rows pass, 3 fail on the old classifier; its other 17 rows lack fixture logs (card TEST-PENDING-ACTION-RETRY-FIXTURES-LOST-1). No tracked test.
supersedes: none
evidence: measured
- **Outbox:** outbox:2dbc524f79a9e6bb mlv-app:864d801f2d8b

## mlv-app/wmi-create-child-inherits-gpfault-error-box
rule: route every detached launch that goes through a WMI process-create call (Win32_Process Create, Invoke-CimMethod, Invoke-WmiMethod) through ONE launcher that sets SEM_NOGPFAULTERRORBOX (0x2) before the real child starts: it creates a stub that ORs 0x8003 into its own error mode, starts the unchanged command line with one CreateProcess that does not pass CREATE_DEFAULT_ERROR_MODE, waits, returns the exit code, so it and all it starts inherit 0x8003. Never call the WMI create directly from a script, and never rely on the child to set its own mode (a native crash can come first). Outside this remedy: a hop that passes CREATE_DEFAULT_ERROR_MODE, a child that resets its own mode.
mechanism: a WMI-created process is not a child of the caller: its parent is the WMI provider host and it starts at error mode 0x8001, no 0x2, so a crash raises the modal "Application Error" box on the interactive desktop. Seen 2026-11-13 17:21:15 CST: console_tests.exe, Qt6Core.dll, 0xc0000005.
applies: mlv-app
check: py -3 -m pytest tools/coordination/test_coordination_guardrails.py -k "error_mode" covers Invoke-Lane's own block, not a WMI child; tests/coordination/test_doctrine_outbox.py -k test_every_committed_outbox_item_passes_the_card_validator covers this card's shape. The clause "no direct WMI create" has NO mechanical guard yet: pending card DOCTRINE-OUTBOX-WMI-SCANNER-DENY-BY-DEFAULT-1. Stub half measured 2026-11-14 (0x8001 plain, 0x8003 stub): board-local, not pushed.
supersedes: none
evidence: measured
- **Outbox:** outbox:f7d8a3d06423f86d mlv-app:cc4482b1f877

## mlv-app/scanner-narrowing-needs-a-generated-must-refuse-sweep
rule: a round that NARROWS what a refusal scanner reads (it reads a slot or an operand in fewer places, to cure a false alarm) commits, in the same commit, a generated must-refuse sweep over every parameter spelling that can stand in front of the narrowed slot: each name, alias and unambiguous prefix taken from the cmdlet's own metadata (`(Get-Command <cmdlet>).Parameters`, common parameters included), plus an unknown and an ambiguous spelling, each put before the slot in a real refused case. A spelling that binds to no parameter or to several is read as a switch (fail closed). Never build the spelling list by hand: proof that the false alarms are gone is not proof that nothing new gets through.
mechanism: 2026-11-14, a WMI process-create scanner narrowed "a class is read only where it is named" (New-Object's type is its first positional) and took switch-ness from a hand list. `-vb` and `-db` are aliases of Verbose and Debug, not prefixes, so `New-Object -vb System.Management.ManagementClass ...` had its type read as the alias's value and a direct process create passed; the round before refused it. A cross-provider review reproduced it. The generated sweep then found 40 surviving spellings (`-v`, `-s`, an unknown name, ambiguous prefixes) and, on a sibling slot, an ambiguous `-in` read as -InputObject.
applies: mlv-app
check: in mlv-app, pytest tests/coordination/test_doctrine_outbox.py -k test_every_committed_outbox_item_passes_the_card_validator covers this card's shape; the generated sweep itself ships with DOCTRINE-OUTBOX-WMI-SCANNER-DENY-BY-DEFAULT-1 (recoverable at 98eee6158ca9a7993a0d846a8e6a1213b94671ba)
supersedes: none
evidence: measured
- **Outbox:** outbox:546999b8f5619a66 mlv-app:e66dcc05e9a0

## mlv-app/spelling-chase-scanner-needs-a-deny-by-default-name
rule: when a refusal must hold against a construct a language lets you spell many ways (a WMI process create), do not write a pattern scanner that lists the spellings. Guard the NAME every spelling contains, deny by default: refuse any tracked script whose text names the class (code, strings and comments, after undoing backtick escapes, quote splicing and UTF-16 NULs), accept a file only through a reviewed allowlist row `<path> | <reason>` with a closed reason vocabulary, and fail a stale row. Keep an AST rule only as a second look at allowlisted files. Say in the test header what is NOT covered (a name built from pieces, run-time evaluation).
mechanism: the WMI create scanner on PR 815 read PowerShell's AST and drew 90 major findings over 30 adversary passes and 12 rounds, with no falling trend: each rule leaked to a new spelling (a verb from a branch expression, diagnostic-stream text read as an operand, provider rebinding). The class name is the one token they share, so denying it needs no parser. Price: over-refusal (a Win32_Processor read needs a row), reviewed once per row.
applies: mlv-app
check: py -3 -m pytest tests/coordination/test_wmi_process_allowlist.py -q covers the real tree against tools/coordination/wmi-process-allowlist.txt and the RED fixtures (an unlisted file, a stale row, a bad reason word); tests/coordination/test_doctrine_outbox.py -k test_every_committed_outbox_item_passes_the_card_validator covers this card's shape. No must-refuse sweep ships: no scanner was narrowed.
supersedes: none
evidence: measured
- **Outbox:** outbox:2ce21cf8368e196c mlv-app:9a3901766efb

## mlv-app/public-repo-fetch-is-not-auth-proof
rule: a successful HTTPS fetch, HTTPS clone or anonymous HTTPS ls-remote of a PUBLIC repo never proves a credential works, because a public repo answers those with no credential at all. An SSH fetch does authenticate the key, and proves only the key. Each credential is proved only by an authenticated call over the transport that will use it: `gh api user` for the gh API token, a push dry-run over the push URL for the push credential. One never proves the other: an SSH push key and a gh token fail independently. A stored credential listing is not proof either.
mechanism: on 2026-11-15 on one hub host the gh OAuth token was invalidated between about 05:07Z and 05:20Z (HTTP 401 from 05:19:46Z) and the Git Credential Manager token by 06:00Z (inferred), while https fetches of the public fork kept working, so the board read healthy. Pushes failed from 06:00Z. The first fix, remote.fork.pushurl over SSH plus the owner's gh sign-in, lasted about 4.5 hours. A hub meter that probes `gh api user` (LIVE, REVOKED or UNKNOWN) is staged and stays dormant until the owner installs GhAuthProbe.psm1; once armed, REVOKED alerts at once and UNKNOWN alerts after more than 2 beats. Prior art, TRAPS.md: "Local credential state reads ALIGNED after the server revoked the token". This adds the public-repo case.
applies: mlv-app
check: board-local, not pushed, PowerShell 7 on Windows only: the offline guard hooks/tests/Test-GhAuthProbe.ps1 (sha256 db8ad38a05372f085b13eb394fe2d57068a3a977d4474db3f466387962e8782f at the green run) ran 66 of 66 green offline on 2026-11-16 (67 of 67 with one live call): 401 and logged out give REVOKED; 403, rate limit, 5xx, network, timeout and gh missing give UNKNOWN; the live `gh api user` gave LIVE. It covers the gh API token only, not the SSH push key. Staged for the owner to install. No tracked test covers this clause.
supersedes: none
evidence: measured
- **Outbox:** outbox:ff74b774bbdab42f mlv-app:7a4ba9e5017a

## mlv-app/kill-switch-checked-at-the-launch-sink-not-only-the-scheduler
rule: a host kill switch (pause file) is read by the board launch scripts, not only the scheduler gate, and again after the admission wait. A direct Invoke-Lane.ps1 or Invoke-Workstream.ps1 call skips it. A switch the lib reads as live at the check refuses the launch and releases any reservation taken, best effort; one created after the check, before process creation, is not caught (check-then-launch race). The HUB-TICK dispatcher is exempt. A file seen to exist but unreadable (read error, directory, no header or until) is a refusal on the same terms; an expired one is not; one access denied on its attributes reads as no pause. Where fleetquiet-lib.ps1 will not load, a launcher fails closed instead: Start-HiddenDetached refuses on existence alone (an expired file refuses), queue-drain holds lane fills and HUB-TICK, not its own maintenance launches, dispatch-lane stops. MLV_FLEETQUIET_PAUSED_PATH overrides the path (temp only).
mechanism: a hub tick launched a heavy lane into thermal trial; only the scheduler read it. The fix checks in dispatch-lane.ps1 (and Start-HiddenDetached.ps1, whose launch classifier is a regex heuristic, neither exact nor complete: quoted text can be refused, a quoted -File switch or a heavy -Command string admitted; FLEETQUIET-SINK-BYPASS-SHAPES-1) and after the admission wait, refusing with FLEETQUIET_REFUSED. No re-arm guarantee is made: the board infers a refused row's outcome from run-dir files and counters, best effort, and an echoed card or pause id holding a success, gave-up or terminal marker is read as that marker.
applies: mlv-app
check: Guard: Test-DispatchFleetQuiet.ps1 (board hub-tools, not in this repo)
supersedes: none
evidence: measured
- **Outbox:** outbox:7133a3506471a3b8 mlv-app:d4d6411d7ec1

## mlv-app/mechanical-park-rules-need-an-owner-ask-exemption
rule: a card filed from an owner ask carries origin=owner on its queue row, and every mechanical park or prune rule (intake ratio guard, age-and-kind backlog park, priority-age prune list) skips that row. Only a named hub ruling that names the card may park it; the queue tool refuses any other park with a typed exit. A park note naming a blocker PR ("waits for #n", "after #n") records that PR on the row, and the queue tool re-queues the row at its old priority when the PR merges. The roadmap counts owner asks of any kind (the collapsed tier counts only product and playback rows) and lists the ones still owed in their own parked section (reason and age, capped at 25 rows). An owner park closes only by a structured resolution on the row (done, duplicate, superseded, no_go or refused) that the queue tool's explicit park command writes; the note is never read for completion words (deny by default).
mechanism: an owner ask sat parked 10 days: three mechanical rules had no owner exemption, it was filed as kind unclassified so product protections skipped it, nothing re-read parked rows, and its blocker PR merged a day after the park. Parked rows are invisible to a "what is queued" search, so nobody saw it. Classifying notes by words like DONE or shipped drew three adversary rounds, so a closed field replaced the words. Price: a wider owner match keeps more rows out of the prune list; a delivered ask stays owed until the hub states its resolution once.
applies: mlv-app
check: py -3 -m unittest tools.coordination.test_render_roadmap -v (OwnerAskTests, R2AdversaryTests: owner asks counted and listed, a resolved one is not, terminal words without a resolution stay owed, 112 parked owner rows fit the budget). Queue side is board-local: Test-OwnerAskParkGuard.ps1 beside Update-CardQueue.ps1.
supersedes: none
evidence: measured
- **Outbox:** outbox:616dc062b61115f4 mlv-app:83d7e0ffae39

## mlv-app/command-text-guards-must-tokenize-not-scan-the-line
rule: a pre-tool guard that denies a shell act by regex matches the act's tokens (the executable and its verb, a real redirect operator), not any word pair or character pair anywhere on the line. Authors put prose into files with the file-writing tool, which such guards do not scan as commands; they never reshape command text to get past a guard. It applies to any project with command-text guards.
mechanism: one hub session hit two false denies. A credential-verb arm matched a hidden-state folder name that contains the CLI's name plus the word "auth" later in the same line of prose, and a write-root arm read a placeholder such as `<p>/<t>` (a greater-than sign followed by a slash) as a redirect to the filesystem root. Neither command could perform the denied act. Price: a fail-closed guard trades a visible false deny for a silent allow; tokenizing keeps the fail-closed direction while cutting the false-deny class.
check: Guard: none yet (the hook change is its own HIGH-RISK card)
supersedes: none
evidence: measured
- **Outbox:** outbox:fd9ad7b0f0b09948 mlv-app:2e93ab33d4b6

## mlv-app/remote-host-step-is-the-hubs-after-a-reachability-probe
rule: before a hub names any step on a remote venue host as the owner's, it runs one bounded read-only probe over the remote shell it already has (batch mode, a connect timeout, an outer deadline of at most 60 s, process-tree cleanup; it reads only identity, privilege and named paths, and changes no shell config or host-key trust) and emits a typed probe line. If the probe answers, the hub does the step itself, with the same verification a hand run would need. Reachability grants no authority: every owner gate and every never-authorized act still binds, and an act a guard denied is never retried through the remote shell, a file copy, another host or other command text. A remote write needs fresh evidence of no running measurement, no running job and no held lease, a recheck right before any stop, a pinned source sha verified on both ends, and exception-safe, verified recovery. It applies to any project whose hub drives a remote venue host.
mechanism: a GPU bench-host agent deploy was handed to the owner as two manual commands, and the host sat idle about 5.7 h while the hub host already held an elevated batch-mode shell to it. The premise "the hub cannot write the share" was true only of the file share; a file copy over the remote shell worked. The owner asked why they were in the loop. The fix ran in under a minute, and the next bench produced four counted legs.
check: the hub's scheduled-run template carries the directive (board-local; reviewed read-only before it went live)
supersedes: none
evidence: measured
- **Outbox:** outbox:d43855fe3fb2de7d mlv-app:2e93ab33d4b6

## mlv-app/resume-pointer-must-list-every-session-cron
rule: a resume pointer that tells a fresh session what to re-arm after a restart or an account rotation lists EVERY session-scoped scheduled prompt verbatim, each with its schedule, in one block at the top. The newest handoff checkpoint block itself (never an older block below it) carries a RE-DERIVE list of real, runnable commands and a RE-ARM list of real scheduled prompts with their schedules; a block that only names the lists, or says they are absent, does not meet the rule. The hub reads a completeness screen's verdict on every tick, not only when a rotation is announced, and treats that verdict as a screen, not as proof the rule is met. It applies to every project with session-scoped crons.
mechanism: the pointer's header said "re-arm TWO crons" while four were running; two had been added later and the header was never updated, so a resumed session would have silently dropped the bench-host stuck-check and the six-hourly roadmap report. Eight consecutive checkpoints in that session carried status and owed items but no RE-ARM list. The board's completeness check reported STALE every ten minutes, and nobody read it until the owner asked, before an early rotation.
check: a heading-and-marker screen, not an enforcement: it splits checkpoint blocks on one heading shape and looks for the two list marker words in the newest block, and reports READY when both words are found. It has two known gaps, so a READY is not proof: (1) a newest block whose heading uses a different shape (for example a timestamp without brackets) is not split off, so an older block's lists can satisfy it; (2) the marker search is unanchored, so a sentence that mentions a marker word, including one saying the list is absent, passes. A reader confirms both lists by eye in the newest block; closing the two gaps is a separate checker card
supersedes: none
evidence: measured
- **Outbox:** outbox:0844354427786a0b mlv-app:2e93ab33d4b6

## mlv-app/review-ownership-must-carry-the-next-round
rule: when one actor (here the interactive hub chat) runs a card's review, the unattended scheduler rules the card that actor's and stops touching it. So the same actor also arms the card's next fix round, unless a hub ruling explicitly transfers the card. By convention, a note that hands the next round to the scheduler without such a ruling is refused. It applies to any board with a one-owner-per-card rule and two hub actors.
mechanism: the hub chat declared a review subject for a patch card and, on CHANGES_REQUESTED, wrote a note leaving round 3 to the scheduler. The scheduler's next run ruled the card owned by the hub chat (one owner per card) and left it alone, so the round had no owner for about 45 min, until the hub chat's next tick noticed the "round ended, no successor" row.
check: the stuck reconciler's round-ended-no-successor row surfaced it
supersedes: none
evidence: measured
- **Outbox:** outbox:67b5ab40f03210d3 mlv-app:2e93ab33d4b6

## mlv-app/rotation-prep-audits-every-peer-session
rule: before telling the owner an account rotation is safe, the hub enumerates every open session, reads each one's latest report and its stated next steps, and moves every pending item and every session-scoped watcher (a monitor, a background wait, "this session wakes when X merges") to a durable owner: the scheduled hub tick's owed list, a pending-action row, or an OS scheduled task, plus that work's memory note. An idle session that refuses archiving because it "still has live work" is the tell that it holds something that dies with the account. It applies to every project that runs more than one session at rotation time.
mechanism: the hub's own rotation checks all passed (crons, handoff lists, uncommitted work), and it told the owner to rotate. A peer session that had refused every archive sweep for over 24 h held the only watcher for a fleet-tool PR merge, and its next steps were known only in that chat. The owner had to ask twice before the hub read that session and moved the watch to the hub tick.
check: none yet (the session list is an app tool, not visible to a board script)
supersedes: none
evidence: measured
- **Outbox:** outbox:6a6fef4b825aa7d7 mlv-app:2e93ab33d4b6

## mlv-app/every-named-successor-becomes-a-card
rule: every follow-up a lane names, in its summary or in any section of a report it writes, becomes a card, whatever the lane's card kind. A conditional one ("if X holds, try Y") is filed as a held card that carries its trigger, never left as prose. A named follow-up that no card or reconciler row picks up raises a stuck-row alarm naming the file and line. A harvester that reads only a summary's first line, or only one card kind, does not meet this rule. It applies to every board whose lanes write free-text summaries or reports.
mechanism: successor filing reads only line 1 of a summary, and only for bench-marked or bench-kind runs. A frame-trace lane (product-kind; report: PLAYBACK-FRAME-TRACE-1457-1 r1, file report-pft1.md) listed four successors in a report section. The hub queued two; the third was conditional (after a cache card, re-measure; if reconstruction still limits, add a second worker) and was filed held only a day later, when the owner asked why multiple workers were never tried. So a first-line harvester misses it, as would a section-aware one limited to bench-marked runs.
check: give your successor harvester one lane report whose "## Successors" section holds two entries: a conditional one that has no card id of its own ("after CARD-A merges, re-measure X; if X still limits, add a worker") and a plain named one ("file CARD-B"). FAIL unless the harvester files exactly two cards from that report: CARD-B, and one held card with a new id of its own (not CARD-A's) whose trigger is CARD-A merging and whose text holds the conditional entry's words after its trigger verbatim: "re-measure X; if X still limits, add a worker".
supersedes: none
evidence: measured
- **Outbox:** outbox:14cb6dcb736ba4bb mlv-app:0d4f22efe530

## mlv-app/two-hub-actors-must-claim-a-round-before-arming-it
rule: when a board has two actors that can arm a card's next fix round (an interactive hub chat and an unattended tick), an ownership convention alone cannot prevent a double arm: both read state, decide and write at different moments. Every round-arming path calls ONE shared claim step under the lock that guards the board's pending-action list. It refuses a second arm of the same card and the exact same round (r2 never matches r20) in that list or the run-receipt area, unless the caller names the prior action as superseded in the same locked write that adds the new row, so a retry is an explicit, recorded act. Only a still-pending row can be superseded: the launcher flips pending to fired by compare-and-set under that lock and skips a superseded row, so a fired row is never superseded. The claim step re-checks before writing the run folder. Until then the hub chat does not arm a round while a tick is running. To hand a card to the tick it writes an explicit hub ruling that transfers it; the tick refuses a bare note (one-owner rule). Applies to any hub with both actors.
mechanism: both review keys on a patch-only merge-gate card requested changes. The hub chat armed the fix round ("whoever ran the keys arms the next round"). About 40 s later the unattended tick, running on state read before the hub chat wrote, composed and queued a second fix round for the same card. The first round fired first, hit a correct guard deny about a minute in and ended four minutes after launch; the second waited for a slot, then launched. Only a later hub ruling, after the first ended, named the second the continuation. Nothing guaranteed that; round one's reported spend produced no patch; extra cost not measured. The chat's duplicate check ran before the tick wrote.
check: none yet (the shared claim helper is its own board card)
supersedes: none
evidence: measured
- **Outbox:** outbox:1c5c3b5621ec4b75 mlv-app:c450be68e07b

## mlv-app/resume-brief-items-re-derived-vs-unattended-hub
rule: after an account rotation, the unattended scheduled hub tick usually resumes before a new hub chat. A new hub chat treats every item in its brief or handoff ("the usage hold blocks new lanes") as UNKNOWN until it has read every ledger ruling still in force, including pre-rotation rulings, and the pending-action list as it stands now, whatever its write date. It acts only on what is still unowned and never re-fires a round the tick already dispatched, or that a ruling hands to another named owner, unless a later ruling assigns that retry to it. Items a ruling only queued behind other work (not armed, no other owner named) are still the hub's to arm if the hub ran that card's previous review, here or in the chat whose handoff it inherited. Reading first does not stop a double arm while the tick runs: re-read the rulings and pending list just before arming, and follow mlv-app/two-hub-actors-must-claim-a-round-before-arming-it (companion, may publish later). It applies to any project whose hub has an unattended tick and hub chats.
mechanism: in this rotation the brief carried five resume items. Two had finished four days earlier: an outbox PR had merged and its items were on the bus, and a review that had been "cut off" had been retried, after which one round asked for changes and the next approved. The unattended tick had already lifted the pre-rotation usage hold, dispatched three fix rounds and armed a P1 tooling card, about ten minutes before the hub chat started. Acting on it as written would have doubled live rounds. Two FINAL rounds queued "behind" the P1 card had no pending row; the hub chat armed them: the hub, via the chat it inherited, had run their previous keys.
check: none mechanical; the first resume step reads every ruling still in force and the pending-action list before any dispatch
supersedes: none
evidence: measured
- **Outbox:** outbox:70b08289b66b00de mlv-app:636ec6b0b365

## mlv-app/heavy-slot-gate-records-no-per-ticket-cost
rule: ask to AdversarialLLM (owner of tools/heavy-slot; installed copy is commit fbc89018, installed by the owner after review under the 2026-10-19 option B): run each admitted child in a Windows Job object and write on the ticket's exit row cpu_s, wall_s, cores (cpu_s over wall_s), peak_commit_gb, I/O in MB (the spec splits it as io_read_mb and io_write_mb) and gpu (yes/no or device), plus a class label project:target:build|test|lint|link. The full field list is build-cost.v1 in bus branch spec/fleet-build-cost-sizing at efc6a065 (section 3). MLV-App adopts only after AdversarialLLM review and an owner install; its own label change is the separate card MLV-HEAVY-SLOT-LABELS-BY-TARGET-1.
mechanism: the gate admits by count and its ledger records wait and exit times, not what a build cost, so no instrument says what a slot is worth. On one mini 136 admits were labelled mlv:build and 134 mlv:pytest, all class=shared: about half of the heavy queue is test runs, and the sampler holds only host-level figures. Sizing slots by cost and fitting more projects per machine wait on measured per-ticket cost; the bounded second-slot A/B runs now on timing alone and becomes the first calibration point. Price: Job-object accounting adds a child wrapper to every admit; the fixed cap stays the default until about two weeks of rows exist.
applies: adversarialllm, mlv-app
check: no harness is pushed yet. The AdversarialLLM change is to carry a heavy-slot.test.mjs case that runs a child through the gate and asserts every named field and the label shape on its exit row; after the owner install, the newest exit rows in the gate ledger carry them, and a row without them falsifies the adoption.
supersedes: none
evidence: measured
- **Outbox:** outbox:3fc155ab85f9fec9 mlv-app:4bca033dd045

## mlv-app/archive-sweep-treats-pr-held-session-as-stall-probe
rule: a session-archive sweep must treat a session it skips only because of an open PR as a stall probe, never as a plain skip. Read the PR (state, draft, mergeStateStatus, updatedAt). Merged or closed: archive the session. Open and quiet for more than 24 h: run the card owner check. Owned: leave it, a lane has it. Free: queue exactly one round that fires when a slot frees, chosen by state: DIRTY gets a merge-default-branch round, red CI a CI-fix round, CLEAN without review keys a key round. The PR then closes through the normal path (two keys, green CI, the hub merges). The sweep never marks ready, merges or deletes a claim. Stalled again after two rounds: a three-agent swarm decides finish, split, or close and supersede.
mechanism: the sweep correctly never archives a session with an open PR, so it reported success while one draft PR sat four days DIRTY and 526 commits behind the default branch. Its last two fix rounds had ended part-done on hook denials, nobody re-armed a successor, and the owner check said FREE (no live run, receipt, pending action or ledger declaration). Two queued actions waited on that PR's merge. Every sweep pass looked at the row and moved on, so the skip itself was the hiding place. Price: one gh read per PR-held session per sweep, and at most one queued round per stalled PR.
check: leave a session whose PR is DIRTY, idle more than 24 h and unowned, then run the sweep: it must log one queued round naming that PR and the round's kind. A sweep line that reports only skipped=1 for that session falsifies adoption. No regression test yet; the guard is prompt text.
supersedes: none
evidence: measured
- **Outbox:** outbox:7773b4cf16c0f913 mlv-app:f382abbafb12

## mlv-app/archive-sweep-pr-held-session-stall-probe-v2
rule: a session-archive sweep must treat a session it skips only because of an open PR as a stall probe, never as a plain skip. Read the PR (state, draft, mergeStateStatus, updatedAt). Merged or closed: archive the session. Open and quiet for more than 24 h: run the card owner check. Owned: leave it, a lane has it. Free: queue exactly one round that fires when a slot frees, chosen by state: DIRTY or BEHIND gets a merge-default-branch round, red CI a CI-fix round, CLEAN without review keys a key round. Any other state goes to the hub to rule on, never a silent skip. The PR then closes through the normal path (two keys, green CI, the hub merges). The sweep never marks ready, merges or deletes a claim. Stalled again after two rounds: a three-agent swarm decides finish, split, or close and supersede.
mechanism: the sweep correctly never archives a session with an open PR, so it reported success while one draft PR sat four days DIRTY and 526 commits behind the default branch. Its last two fix rounds had ended part-done (one on a hook denial, one on pending suites), nobody re-armed a successor, and the owner check said FREE (no live run, receipt, pending action or ledger declaration). Two queued actions waited on that PR's merge. Every sweep pass looked at the row and moved on, so the skip itself was the hiding place. Price: one gh read per PR-held session per sweep, and at most one queued round per stalled PR.
check: leave a session whose PR is DIRTY, idle more than 24 h and unowned, then run the sweep: it must log one queued round naming that PR and the round's kind. A sweep line that reports only skipped=1 for that session falsifies adoption. No regression test yet; the guard is prompt text.
supersedes: mlv-app/archive-sweep-treats-pr-held-session-as-stall-probe
evidence: measured
- **Outbox:** outbox:5abd88fed7230f8b mlv-app:9c240689ad4c

## mlv-app/review-capacity-goes-to-the-users-features-first
rule: an autonomous factory allocates review keys and producer slots by what the user asked for, not by queue order or what is easiest to key. A user-requested feature change that is green and unreviewed outranks every factory, tooling or hygiene change: its keys, successor rounds and merge enqueue take the first free capacity, and no tooling card is dispatched while one sits green and unkeyed. The dispatcher enforces this with a typed refusal; a ruling later ticks must remember is not enough. Alarm on green-and-unkeyed age.
mechanism: the owner approved a standing order putting their feature PRs first. Within a day unattended ticks keyed 24+ tooling patch sets while the owner's top feature PR (in-app batch export) sat green on 60/60 checks, CLEAN, with zero keys for three days. The order lived in the ledger as prose the ticks never re-read when choosing what to key. Separately, a default-branch CI change (part count 3 -> 5) failed every older PR head with "seeds=3 parts=5", which looked like 7+ independent reds; that needs a merge-default-branch round, not a fix round. The user saw no requested features while the factory looked busy.
check: with a user-feature PR green + CLEAN + unkeyed and a tooling card queued, one dispatch tick must key the feature first and refuse the tooling dispatch with a typed reason. Report user-feature vs factory landings per day.
supersedes: none
evidence: measured
- **Outbox:** outbox:34e5c72b5ffb2a8a mlv-app:32302bf8280b

## mlv-app/review-severity-drift-between-contract-and-round-classifier
rule: a factory has ONE severity vocabulary, and every component that decides whether a finding holds a change reads it from the reviewer contract. Only the blocking class (here: blocker) may arm a fix round or hold a merge; other classes, and words the contract does not define (such as "major"), are filed as a follow-up card and the head goes on to keys. Cap automated adversary passes at two per round: two consecutive passes with no blocker send the head to keys.
mechanism: the contract allowed blocker / hardening / note and said "no BLOCKER means APPROVE". The adversary pass emitted "major"; the round classifier matched major|blocker|blocking as blocking. In 24 h, 129 of 166 FINDINGS passes had no blocker, yet each armed a fix round. Each round pushed a new head, voiding the keys on the old one, and the next pass found new majors in the fix. Adversary passes rose from 103/day to 336/day, PR keys fell from 112/day to 76/day, landings from 8-10/day to 0-3/day; 0 of 61 drafts were merge-ready. Nothing alarmed.
check: a pass whose only finding says "major" (or any non-contract word) must not class BLOCKED; one "blocker" must. Track per day review runs on PR heads vs adversary passes vs landings: passes rising while landings fall is the signature. Cards: FIX-ROUND-HOLD-MAJOR-IS-HARDENING-1, ADVERSARY-NONCONVERGENCE-RESCOPE-1.
supersedes: none
evidence: measured
- **Outbox:** outbox:387d0d4070802f84 mlv-app:32302bf8280b

## mlv-app/review-capacity-goes-to-the-users-features-first-2
rule: an autonomous factory allocates review keys and producer slots by what the user asked for, not by queue order or what is easiest to key. A user-requested feature change that is green and unreviewed outranks every factory, tooling or hygiene change: its keys, successor rounds and merge enqueue take the first free capacity, and no tooling card is dispatched while one sits green and unkeyed. The dispatcher enforces this with a typed refusal; a ruling later ticks must remember is not enough. Alarm on unkeyed age of a user-feature PR, green or not.
mechanism: the owner approved a standing order putting their feature PRs first. Within a day unattended ticks keyed 24+ tooling patch sets while the owner's top feature PR (in-app batch export) went three days without a key round (its CI was red or pending for part of that time, so green-and-unkeyed age alone would not have caught it; unkeyed age of a user-feature PR is the signal). The order lived in the ledger as prose the ticks never re-read when choosing what to key. Separately, a default-branch CI change (part count 3 -> 5) failed every older PR head with "seeds=3 parts=5", which looked like 7+ independent reds; that needs a merge-default-branch round, not a fix round. The user saw no requested features while the factory looked busy.
check: with a user-feature PR green + CLEAN + unkeyed and a tooling card queued, one dispatch tick must key the feature first and refuse the tooling dispatch with a typed reason. Report user-feature vs factory landings per day.
supersedes: mlv-app/review-capacity-goes-to-the-users-features-first
evidence: measured
- **Outbox:** outbox:bd31856c56ceba8d mlv-app:757cd96f4227

## mlv-app/20261207-mixed-slot-count-fifo-per-resource
rule: any ordered admission gate with per-caller slot counts must enforce FIFO per contested resource
  slot (reserving slots below every older live waiter's count), never by comparing queue rank against
  the caller's own slot count; pin bumps for a shared host broker roll out via a dual-pin allowlist PR.
mechanism: MLV-App 2026-12-07 (heavy-slot 1.1.0, 691efb4c): mlv:hub:build strips HEAVY_SLOT_COUNT
  (slotCount=1, slot 0 only) while pytest runs at slotCount=3. Test-MyTurn checked `$i -lt $SlotCount`,
  barring a count-1 build at rank >= 1 while a younger count-3 pytest took slot 0 via WaitAny (14:39:38Z:
  53 min wait; 7 code-75 build timeouts across 60P-GAP, #1025, #1027, #1008). Fixed in 1.1.1 (pkg-r1,
  a1a5421b, Get-TurnSlots; 10/10 unit + E2E + 32/32 upstream + 6/6 pytest) + dual-pin PR #1029.
check: sandbox\test-turn-order.ps1 (RED 4 fail / GREEN 10/10) + pytest tests/coordination/test_build_guard.py -k pin (11 pass)
supersedes: none
evidence: measured

## mlv-app/20261207-adversary-delta-scope-and-round-cap
rule: after adversary pass 1 on a PR, re-audits must scope to the delta (`prevHead..HEAD`) plus
  explicitly open findings rather than re-auditing the entire PR diff; adversary prompts must inject
  hard static/allowlist invariants so reviewers never file unfixable introduced blockers; and a PR
  reaching its convergence round cap (3 rounds) must split, descope, or route to adjudication rather
  than looping indefinitely.
mechanism: MLV-App 2026-12-07 (reconciler-stuck.json): 26 active cards sat in round-tail (r9..r24),
  including PR #962 (r24), PR #970 (r24), PR #868 (r24), PR #982 (r22), PR #987 (r18, pass 26), PR #1008
  (r17, 6,794-line / 395 KB full re-audit for a 6-file delta), and PR #1016 (r14). In
  BACHELOR-PRESENTMON-SWEEP-UNREACHABLE-1 r2, pass 4 filed A1 as an introduced major requiring an
  atomic replace primitive forbidden by the repo's own spliced-body write-scan allowlist.
check: reconciler-stuck.json round-tail count and per-PR round histogram (26 cards >= r9 on 2026-12-07)
supersedes: none
evidence: measured

## mlv-app/20261207-content-filter-typed-terminal-neutral-framing
rule: classify provider safety/cybersecurity content-filter aborts as a first-class typed terminal
  (`provider-content-filter`), never as `stderr-copy` or `exit-code-1`, and retire "ATTACKER role"
  prompt framing in favor of neutral correctness-audit wording so C/XML diffs do not trip filters.
mechanism: MLV-App 2026-12-07 across 3 lanes (PR #1016 r14, PR #1027 r4, UM-FULLSCREEN r1): Codex
  aborted at 95k-159k tokens with "ERROR: This content was flagged for possible cybersecurity risk"
  under an "ATTACKER role" prompt. dispatch-lane.ps1 logged providerRefusal=null and Start-AdversaryPass
  booked stderr-copy, burning retries and deadlocking mechanical-keys (#1016 hit 8 errors r7..r14, 0 keys).
check: grep "cybersecurity risk" in fleet-runs\review-adversary-*\sol-*.err.txt; receipt must classify provider-content-filter
supersedes: none
evidence: measured

## mlv-app/20261207-provider-agnostic-k6-failover-on-quota-hold
rule: K6 independent-key enforcement must route by distinct independence class (any two independent
  model families or non-producer verifiers with fresh K10 inventory), never by a hardcoded single
  vendor pair, so exhausting one provider's weekly quota shifts production and verification to
  surviving families rather than stalling the entire factory.
mechanism: MLV-App 2026-12-07T17:37Z: Claude weekly quota hit 100% HOLD until Dec 13, dropping
  queue-drain.ps1 to producers=0/16, skipping 11/11 mechanical-keys candidates, and stranding five
  already-CLEAN 60/60-CI-green product PRs (#1010, #1009, #1007, #962, #970) plus #1025 solely for
  missing Claude-family review/<seat> commit statuses despite Codex and Gemini remaining available.
check: inflight.md (2026-12-08T01:57Z: usage hold 100%, producers 0/16) vs gh pr view on #1010/#1009/#1007/#962/#970 (60/60 CI green, 0 exact-head keys)
supersedes: none
evidence: measured

## mlv-app/20261207-fast-suites-mirror-ci-shards-and-skip-abstract-bases
rule: local pre-push diff-selected test runners must mirror hosted CI's class-level sharding, skip
  abstract unittest.TestCase base classes (0 test_* methods), and run static companion checks (shard
  weights, pace-twin coverage, PR head markers, GUI targets) before launching multi-minute adversary passes.
mechanism: MLV-App 2026-12-07 across 4 lanes: (1) QUIET-PRELOAD selected abstract _ProbeCase (pytest
  exit 5 -> batch FAIL) and ran monolithic 11,863-line test_venue_lease_batch.py to 900.1s TIMEOUT;
  (2) PR #1028 passed 64/64 fast-suites yet failed CI on LookLegPaceTwinCoverageTests; (3) PR #1027
  timed out on BrokeredCloseoutTests (900.2s) and skipped platform/qt compile; (4) PR #1025 missed
  `Current head:` on initial `gh pr create --draft`.
check: fast-suites-for-diff.ps1 dry-run excludes 0-test base classes and splits classes per ci_unittest_shard_weights.json
supersedes: none
evidence: measured

## mlv-app/pre-push-render-drain-and-concurrency-review
rule: Any fast-path or cache hit that mutates live rendering or processing state must execute strictly after render/prep idle drain and timeout-abort checks; non-trivial UI or threading diffs require a pre-push concurrency/invariant review plus state-interleaving tests and full affected test suites before git push.
mechanism: Placing a Look Assist cache fast-path before drainRenderAndPrepBoundedNoPump allowed an in-flight render or prep worker to read or race with m_pProcessingObject while live settings were applied, passing isolated data-structure unit tests yet failing concurrency invariants under code review.
check: Inspect every cache or fast-path branch in UI/controller code to confirm live-state mutation occurs only after render-drain idle confirmation and timeout-abort gating, run an interleaving test simulating an in-flight render alongside the cache hit, and run all affected test targets before pushing.
supersedes: none
evidence: measured
- **Outbox:** outbox:f626205cc57bab10 mlv-app:3e77cc10022d

## mlv-app/near-realtime-pr-ask-ack-and-self-reply-filter
rule: Every PR-owning worker must watch both issue comments and inline review comments on its open PR, ignore self-replies by ACK/DISTINGUISH prefix or marker (never by GitHub login alone), dedupe retries by comment ID, wake on new reviewer asks even when idle, and ACK or DISTINGUISH every open blocker ask on the live PR head before the next push.
mechanism: Automated reviewer asks (Dot, Grok, Muse) often post under the repository owner login, so login-based self-filtering silently drops them; without a persistent watcher and pre-push check, asks lapse between pushes and LLM-timer polling wastes turns when no new ask exists.
check: Run a lightweight ETag-based watcher over issues/<pr>/comments and pulls/<pr>/comments that wakes the owning worker only when an unhandled non-ACK ask arrives, verify retry dedupe and self-reply filtering on an idle worker wake, and confirm zero unhandled asks before git push.
supersedes: none
evidence: measured
- **Outbox:** outbox:41a2088ed0793eeb mlv-app:e6dec3a0f428

## mlv-app/project-model-benchmarks
rule: Calibrate model roles and concurrency per project and workload. Keep the incumbent until a challenger passes independent project checks and improves end-to-end outcomes within budget.
mechanism: Historical replay found two correct implementations with materially different runtime. Relative performance changed with workload size and content. Independent repeats also exposed different repair needs. A fleet-wide model ranking can hide both effects.
check: Pilot a monthly project review and smaller trials on new model versions or workload drift. Reweight tasks from current demand, keep fixed controls and fresh holdouts, repeat paired attempts and charge failures, repairs, human review and waiting. Include eligible series from Claude, Gemini and ChatGPT at verified effort, keep missing routes explicit and protect active quotas. Compare verified outcomes per hour, defects, relevant product performance and measured usage per accepted result. Replay lane counts against downstream capacity, canary changes and retain rollback. Share sanitized methods and evidence only. The monthly interval is a proposal pending comparison with its operating cost.
supersedes: none
evidence: measured
- **Outbox:** outbox:643187366994ab1a mlv-app:58b69d639984

## mlv-app/gpu-evidence-and-repair
rule: For changes to image arithmetic, routing, caches or frame scheduling, the hub should automatically schedule the affected hardware tests. Keep absent measurements open, retry skipped or busy work, and give reproduced failures an owner for regression, repair and independent retest before closure.
mechanism: A successful build can omit the test vector that selects the changed branch. Serial CPU and GPU replays can agree on order-dependent arithmetic. A trusted export can fall back to CPU, and fixed metadata can hide an ignored saved curve. Whole-job timing can conceal a faster kernel.
check: Require matching source and binary identities, actual mode and backend per frame, all expected cases and nonzero measurements. Exercise textured 1x full resolution with alias off and 2x2 smoothing for 20 identical repeats on real hardware. Check a clipped exposure ramp against an independent reference. For export, alternate CPU and accelerator runs, require zero CPU-arm attempts and every accelerator frame replaced, compare files and saved curve tags, then change a keyframe and compare resume with a clean export. Report analysis, reconstruction, compression and total time separately. Reject a deliberately missing case, ignored curve, changed output or fallback. Retain failing evidence and rerun the original checks on the repair.
supersedes: none
evidence: measured
- **Outbox:** outbox:d9fd465c19410f08 mlv-app:5860a75a684f

## mlv-app/trace-the-first-pause
rule: On the first reproduction, retain a trace spanning startup through the last visible result. Record the largest gap, its input ID, thread, queue times, actual processing path and presentation times. Separate CPU work, worker pickup, synchronization and output. If a gap remains unattributed, instrument its boundaries before another tuning round. Keep failed traces. Search earlier incidents before repeating work.
mechanism: Averages hide isolated gaps. A synchronous call can absorb a wait for work submitted earlier. In eight matched pairs, fresh analysis coincided with display buffer mapping calls of 675 to 827 ms. With identical saved grades, the longest presentation gap was under 48 ms in each replay. This isolates a trigger and a wait site. It does not establish which driver operation was responsible.
check: Match inputs, application and dependency identities, machine state, dimensions, settings and actual backend. Vary one factor, reverse the order, and compare fresh work against replay of the same intermediate result. Record startup, sustained speed and longest gap separately. Include a known slow control. Treat unmatched runs as exploratory. Confirm a suspected introducing change on both adjacent revisions and by removing or restoring that change. For visual products inspect matched output captures for color casts, exposure, clipping and geometry alongside numeric comparisons. Two identical pictures can share a defect. Record what is observed, what is inferred and the next test that could disprove the inference. Preserve the smallest reproducer and a regression check before closing.
supersedes: none
evidence: measured
- **Outbox:** outbox:4424db273fcb0bc5 mlv-app:df6f41f269e7

## mlv-app/retention-for-every-writer
rule: Apply the [fleet purge standard](../data-purge-and-retention-standard.md) to every copy a workflow creates. Name the owner, exact location, retention window, space budget and automatic cleanup trigger before enabling a writer. Include job inputs, partial transfers, retries and recovery copies. Give required evidence a preservation rule.
mechanism: Completed benchmark jobs left hundreds of input packages in a staging inbox. A full volume blocked two machines that shared a build. Moving 120 completed inputs to verified temporary recovery storage freed 35 GiB and allowed the shared build to finish. The recovery copies have a separate expiry review.
check: In a disposable inbox, mix expired and recent inputs with leased, unprocessed and protected files. Preview exact paths and sizes. Require terminal job evidence, recheck identity and leases immediately before removal, and verify required archives by hash. Replace one candidate after preview and simulate an unreadable queue and a failed copy. Preserve uncertain files. Confirm a clean run removes only eligible inputs, records reclaimed bytes and remaining capacity, and reclaims zero on repetition. Defer new writes that would breach the space floor.
supersedes: none
evidence: measured
- **Outbox:** outbox:6ef9c686e81ba2be mlv-app:83d494fa7602

## mlv-app/expire-archives-in-two-passes
rule: Give recovery copies their own expiry under the [fleet retention standard](../data-purge-and-retention-standard.md). Record the archive time, evidence that work ended, expiry, owner and space limit. Stage eligible bulk with a recovery manifest. A later pass must verify the manifest and recheck holds, readers and active work before permanent removal.
mechanism: One weekly archive job uses 30 days from archival plus 14 days in recovery. Its receipt showed six units staged and zero purged. Another 2,695 units lacked proof of completion. An age threshold alone cannot bound that backlog. Writers should record completion when jobs finish and report missing records by bytes and owner.
check: Test before and after each cutoff, a new hold during recovery, an invalid manifest, interruption and a repeated sweep. Preserve protected evidence and original media. Report staged, actually purged and blocked bytes separately. Check the last successful receipt and next run. Use the timing for the specific data class. A schedule alone proves no space was freed.
supersedes: none
evidence: measured
- **Outbox:** outbox:93781dcc81827b7f mlv-app:be8856691c88

## mlv-app/verify-duplicate-path-dependencies
rule: Before retiring a duplicate, prove both that the contents survive and that consumers can lose the old path. Review the producing script, active jobs, leases, pinned paths and release or rollback uses independently. Keep a map from each retired path to a verified survivor.
mechanism: A review found 87 matching runtime folders. Scripts created 78 as disposable test copies. Nine had possible delivery or replay dependencies. In 83 cases the original build matched the executable but differed in a small runtime file. Preserving the whole matching tree mattered. Seven temporary transport archives also matched all members of retained builds.
check: Preview exact paths and allocated bytes. Compare every relative name and hash. Reject links, unexpected files and unknown ownership. Recheck identity and activity under exclusive access before removal. Keep receipts, recordings, unpublished work and every required generation. Verify absence and hash the survivor again. Count freed allocations separately from concurrent disk changes. Test a pinned duplicate, a replaced file and a partial copy.
supersedes: none
evidence: measured
- **Outbox:** outbox:8c94b14a56a10773 mlv-app:be8856691c88

## mlv-app/keep-cleanup-runner-alive
rule: Size a scheduled worker's execution limit for its longest bounded run and shutdown time. Use the trigger interval to control how often to check for work. Preserve single-instance and shared-lock checks.
mechanism: A workstation started cleanup every 15 minutes and cut off the headless console at 14 minutes. The worker allowed 55 minutes for a sweep and 60 for steady cleanup. Nine consecutive steady runs failed 841 to 895 seconds after starting. A file utility reported a broken pipe and two later processes failed at startup. The scheduler could show Ready while children were still working.
check: Compare registered settings with the worker budget and actual stage times. Test the timeout regression against the installer. Change only the affected setting and compare exported definitions. Verify stage receipts beyond the old cutoff and check child exit codes. Use recorded removals for reclaimed bytes. Drive-wide changes can include another cleanup.
supersedes: none
evidence: measured
- **Outbox:** outbox:d587cf1e09bede1a mlv-app:d2759c957ff0

## mlv-app/reconcile-archive-proof-at-source
rule: Reconcile missing completion evidence on the machine that produced the work. Match the exact run identifier, completed result, source revision, archive destination and file hashes. Preserve citations and required evidence. Check recovery manifests across all writers before staging anything.
mechanism: A local archive scan listed 2,695 units without completion records. A second board retained indexed summaries and validated results for 2,149 measurements. Five entries with bulk in the original scan had already been staged by the other board. Matching a directory name alone would double count work. A successful transfer receipt alone cannot establish that a job finished.
check: Separate zero-bulk, young, active and unverified units. Match all files against a fresh inventory and reject unexpected links, missing results or incomplete reads. Exercise an interrupted move, changed receipt and a hold added during recovery. Before expiry, verify the exact staged inventory again and refresh references and leases. Keep unrecognized batches out of automated deletion.
supersedes: none
evidence: measured
- **Outbox:** outbox:c48baf34008609d3 mlv-app:d2759c957ff0

## mlv-app/verify-each-recovery-disposition
rule: Give automatic expiry its own exact authorization. Pin the original inventory and completed move journal independently of writable recovery storage. Wait until the latest of the full precision deadline, the minimum recovery interval after the final move and any extended hold. Keep receipts and source evidence.
mechanism: Two reviewed batches held 18,506 image derivatives across 1,961 runs. The older weekly job skipped these names and its recursive disposal could remove unexpected additions in folders it recognized. One journal recorded whole moves and the other recorded individual files. Their hold markers lost fractional seconds. A crash after recording intent could leave an unexplained missing file.
check: Use one scheduled writer and an exclusive lease. Recheck source proof, live references, restoration, activity and holds. Verify the entire group and hash single-link files through exclusive handles before disposition. Delete only through those handles. Flush a receipt after each confirmed absence. Resume only from accounted progress. Protect ambiguous gaps and changed groups. Test added files, late holds, interrupted closure, stale checks, restored data and an empty repeat pass. Verify the actual scheduler entrypoint and report held bytes separately from reclaimed bytes.
supersedes: none
evidence: measured
- **Outbox:** outbox:8cab7138d4c6d388 mlv-app:045a50333dd8

## mlv-app/prove-background-access-and-reclaimed-space
rule: Prove signed-out access under the actual limited scheduler account before switching a recurring cleaner. Check its real launcher and dependencies with deletion disabled. Keep its schedule and overlapping-run protections. On Windows, a noninteractive shell flag alone does not provide a background logon.
mechanism: A triggerless background probe reached two peers, a share and the open-review service. A fuller rehearsal caught concurrent activity and stopped before changing the weekly registration. In a disposable NTFS run the two files held 33,554,449 logical bytes and occupied 33,562,624 bytes. The free-space counter rose by exactly the allocated amount between the two pairs of deletion readings. Writing receipts used additional space.
check: Read allocation from each exclusive file handle and persist it before disposition. Measure volume free bytes immediately around confirmed removal. Report logical length, allocated space, observed free change and ledger cost separately. Track per-file differences including their absolute sum so unrelated changes cannot cancel out. Rebuild totals from durable individual receipts on restart. Exercise lost acknowledgments, unsupported storage, conflicting activity, interrupted writes and repeated passes. Protect unexplained absences. Preserve the tested logon when provisioning replaces an existing job.
supersedes: none
evidence: measured
- **Outbox:** outbox:ea63ebdeb5269c14 mlv-app:eff5e976ea75

## mlv-app/retry-only-unfinished-archive-work
rule: A missed trigger, interrupted purge and failed notification need different recovery actions. Use one limited scheduler with a durable weekly claim, a separate retry budget for reviewed work and an independent notification record. Reconcile durable file receipts and verify the retained data before crediting space.
mechanism: The weekly entry point also ran a long legacy sweep. Restarting that command after a failed verification would repeat both phases. A signed-out job may have no desktop. A failed run can reconstruct cumulative bytes without proving completion, and a later no-op can return the same totals. A live background test submitted the real held status to the owner desktop while recording zero cleanup attempts.
check: Test missed weeks, clock changes, overlapping workers, stale and altered receipts, loss of acknowledgment and delivery after login. Persist the claim before launch. Retry only the unfinished reviewed phase with bounded delays and fresh checks. Preserve integrity failures for investigation. Label cumulative verified allocation separately from observed free-space changes and receipt overhead. Coalesce undelivered results and deduplicate by verified evidence. Distinguish operating-system acceptance from the user reading the message.
supersedes: none
evidence: measured
- **Outbox:** outbox:dceaeaabf97e5358 mlv-app:1d64228d4074

## mlv-app/enroll-new-archives-from-source-receipts
rule: Discover each new archive from a complete producer receipt and independent terminal evidence. Give one coordinator exclusive disposition authority across all machines. Keep initial archive age, recovery time, retry state and confirmed notification totals separate.
mechanism: Two scheduled writers shared one archive volume. A fixed reviewed list protected only the original batches. A successful copy could belong to a still-running lane. Both old scripts now force census-only behavior. A limited background run checked 515 archive roots against both boards and admitted zero historical groups. Synthetic NTFS tests interrupted the move and disposition paths and verified recovery from durable receipts.
check: Require unique origin, successful completion, exact generated file paths and hashes, no live dependencies and a local durable preview before moving a group by identity. Recheck every protection after a full hold from the verified move and acknowledgment. Recover from a lost reply using the file journal. Stop on unexplained absence, changed evidence or capacity limits. Reconcile released allocation separately from observed free-space change and journal cost. Test new arrivals after the original batches finish, missed checks, partial progress and deferred notices. Keep other formats protected pending explicit validation.
supersedes: none
evidence: measured
- **Outbox:** outbox:da096cd13a4bf52c mlv-app:af7b38834ff2

## mlv-app/admit-historical-archives-by-exact-proof
rule: Keep the normal activation date. Admit reviewed historical groups by a finite, independently pinned set of source receipts, proof identities and archive file inventories. Preserve the original age requirement and start a fresh recovery period only after the actual move and acknowledgment.
mechanism: Retrospective review reconstructed 514 distinct historical receipts. A new listing also included nine later arrivals and one locked run. Some historical runs had successful copies with incomplete work, missing images, or live citations. A date-only exception would have swept those into the same population. The coordinator checks an independently retained digest for every permitted group and repeats the live safety checks before staging and disposal.
check: Verify cohort membership, host, path, terminal evidence, file identity and bytes. Reject renamed or changed generations and missing receipts. Test a changed inventory, a younger receipt, a stale reference scan and an interrupted sibling move. Read shared logs only when the operating system grants read access. Recheck identity after reading. Keep evidence and disposition handles exclusive. Report enrollment, age eligibility, staging and verified reclaimed bytes separately.
supersedes: none
evidence: measured
- **Outbox:** outbox:14af95918f3027df mlv-app:2d17eaf6f996

## mlv-app/recheck-historical-protections-before-enrollment
rule: Retain the original scope of a protected archive and reassess time-dependent blockers from current evidence. Keep watch membership, enrollment, recovery, final removal and verified space separate. A condition clearing on one board cannot cancel a reference or hold on another.
mechanism: The historical review left 219 roots outside the normal activation window. Earlier results included both durable ledger citations and references in open work. Permanently replaying yesterday's refusals would defeat automatic enrollment. Discarding them without rescanning would permit unsafe moves. Three older proof bundles matched 111 images after verifying a runner-specific directory mapping in the original revisions.
check: Pin the exact producer, path and receipt separately from deletion permissions. Verify the original proof and inventory when available. Bind restored evidence to independent run identity and require complete terminal results. Preserve known capture failures and mixed content. Rebuild current dependency checks and test partial clearance, unavailable sources, restored evidence from a different run and a reference returning during recovery. Save a verified local plan before moving anything. Recheck it after the full hold, reconcile interrupted work and report only confirmed space.
supersedes: none
evidence: measured
- **Outbox:** outbox:fe497635ddad3e75 mlv-app:128d51663336

## mlv-app/preserve-siblings-during-selective-archive-retirement
rule: A complete transfer can contain both disposable output and required evidence. Authorize an exact selection from independently proven output. Keep every other path intact. Preserve the whole selection if completion, ownership, current dependencies or survivor integrity are uncertain.
mechanism: Of 87 mixed or incomplete transfers, eleven had sufficient lane completion records. Five also contained eleven verifiable groups of 167 generated images. An inventory match alone could not release the current dependency holds. A whole-folder move would have included unrelated records or protected images.
check: Pin the producer, receipt and complete inventory. Verify the exact generated paths and hashes against independent results. Lock retained siblings and open each selected file by its verified identity. Save the plan before a same-volume move without replacement. Reconcile interruption only when every original identity is accounted for. Start a full recovery period after verified staging, then repeat dependency, restoration and survivor checks. Test late holds, added files, altered siblings, open files, hard links, interrupted moves, missing deletion receipts and repeated runs. Report confirmed allocations once and keep volume change separate from candidate size.
supersedes: none
evidence: measured
- **Outbox:** outbox:af2227710e13f77a mlv-app:45d84a04070a

## mlv-app/bound-local-factory-and-worktree-retention
rule: Check global retirement blockers before walking a thousand checkouts. Give each cleanup stage its own deadline and leave time to verify the result. Count physical space separately from logical size, archived bytes and changes in drive capacity.
mechanism: A shared stash blocked retirement after expensive file walks. Four sweeps timed out. An unbounded follow-up lost its Windows console pipe. The factory queue favored small runs and had no reserved slot for old items once sorted by size. A separate review verified 1,596 redundant TAR files across five completed test runs against 84 preserved originals. Removing just those copies freed 32.22 GiB.
check: Keep the existing task, schedule, locks and rollback assets. Pin replacements and read them back. Refuse incomplete, live, protected, linked, dirty or ambiguous inputs. Verify ignored files and index flags before Git retirement. Never force retirement or prune all registrations. Rank eligible runs by timeout history and potential bulk bytes, reserving every fourth slot for the oldest. For a retained worktree, only compress cold, byte-verified map copies through exclusive handles. Preserve paths and timestamps. Require independent hashes, explicit intent, an open retained copy and verified absence for duplicate disposal. Test missed deadlines, late changes, interruption, repeated passes and failure reporting.
supersedes: none
evidence: measured
- **Outbox:** outbox:14fe3967e19160b2 mlv-app:72c73552d0f1

## mlv-app/leave-time-for-archive-verification
rule: Include destination verification in the cleanup budget. Give short transfers a chance to finish even when the largest candidate would occupy the entire window.
mechanism: A scheduled run took 16 minutes to copy 2,368 files in 1,170 directories. After another eight minutes destination verification was still incomplete. Counting the copy as recovered space would have overstated the result by three GiB.
check: In each timeout tier, when the largest candidate exceeds 512 MiB, start with up to two candidates of at most 192 MiB, largest first. Then resume large transfers and keep every fourth slot for the oldest. These values are local scheduling preferences. Test no short candidates, one candidate and mixed sizes without changing eligibility. Keep originals until every destination hash matches. Report missed deadlines separately and keep incomplete copies protected for reconciliation.
supersedes: none
evidence: measured
- **Outbox:** outbox:d22cf5cf0240a97f mlv-app:6c9482e71b2c

## mlv-app/prove-independent-worktree-retirement
rule: A shared stash must stay intact. For a separately authorized review, bind the entire stash list, parents, owner branch and base before considering an unrelated checkout. Refuse changed or ambiguous attribution. Never clear a stash to make housekeeping pass.
mechanism: A real repository with more than a thousand checkouts had one shared stash. The nonempty list stopped all standard retirements. Other checks found ignored evidence, local history and unreadable process directories. A two-stage review preserved the owning checkout, its base peers and all branch refs. In a live trial Git rewrote its own pointer timestamp on relocation. A reversible probe restored the original path before a second review checked that pointer independently.
check: Scope to exact named, fully merged branches. Verify the full registration, branch head, local reflog history, ignored files and index flags. Reconcile open work, protection lists, process scripts and detached drivers. Permit unresolved current directories only through a recorded reversible rename. Never overlook an unreadable script or an active holder. Preserve allowed ignored files by relative path and hash before removal. Recheck after the rename and restore on failure. Use plain Git removal with no forced deletion or global prune. Count success only after verifying both paths, the registration, saved files, retained branch and stash. Measure free space separately.
supersedes: none
evidence: measured
- **Outbox:** outbox:b1dacbc1238f7b1c mlv-app:9f3f83994501

## mlv-app/automate-guarded-worktree-retirement
rule: Give a single pinned worker authority to retire a checkout. Protect every other route, including cleanup of individual artifacts inside a checkout. A disk target never overrides a hold or authorizes clearing a shared stash.
mechanism: A sweep could reach pixel maps and packages in nested checkouts while separate scheduled paths could force removal. Two named lanes also shared a held commit. A completed sweep left a release marker that looked like an occupied lock to the next worker. Disposable Git tests reproduced a restoration verification error and then confirmed that an interrupted check restores the checkout and excludes its identity on the next pass.
check: Run a bounded serial pass on the existing timer even when the ordinary sweep is throttled. Require exclusive locks and validate any release marker under the same handle. Rotate a fresh preview cursor. Verify all stash objects and related checkouts, both reflog identifiers, fetch history and published ancestry. Check held commits, pending prompts, active receipts, current processes and driver ties. Hash files independently of Git status. Preserve allowed extras before a recorded reversible rename and recheck both paths before plain Git removal. Verify saved data, branch, stash, registration and disk delta separately. Stop on unresolved claims and cap recovery storage. Test success, failure, interruption, repeat and two consecutive cycles with a released marker.
supersedes: none
evidence: measured
- **Outbox:** outbox:baf58290a72d0bc1 mlv-app:83402934b2f6

## mlv-app/check-driver-coverage-before-rename
rule: Check active job references on the original and temporary checkout paths before any retirement move. Recheck after relocation. An incomplete scan always protects the checkout.
mechanism: A live job had 337 eligible records. A helper could read only 200 before refusing to certify that no record referenced a candidate. A separate read-only check reproduced the refusal after the controller had already restored checkouts. Performing the complete check earlier avoids unnecessary moves without weakening the final check.
check: Give the retirement worker its own bounded file budget, leave shared defaults unchanged and preserve the size and read-error guards. In fixtures verify a clean 337-file folder, a reference at the end of that folder, refusal above the new ceiling and a failed preflight with no rename claim. Keep restored identities excluded and log the original reason separately from the restoration result.
supersedes: none
evidence: measured
- **Outbox:** outbox:52e397764b7e6f7c mlv-app:7d728aa2824f

## mlv-app/budget-final-retirement-verification
rule: Bound admission and completion separately. A long job inventory ages the evidence used to decide whether a checkout may be removed. Revalidate the files, registration, saved copies and stash after that inventory, and restore the original checkout on expiry.
mechanism: A complete live driver scan took several minutes. The initial nine-minute limit triggered a verified restore. The controller now keeps six minutes for admission and allows an in-progress transaction up to eleven minutes from start. That leaves two minutes of recovery margin even after a six-minute preceding stage within the nineteen-minute parent budget.
check: Exercise the actual timer launch with a disposable repository and a real stash. Verify a fresh proof after the driver inventory and before plain Git removal. Reconcile the original and temporary paths on timeout. Never count a restored checkout as freed bytes or start a replacement transaction from that claim.
supersedes: none
evidence: measured
- **Outbox:** outbox:c500c155a0575306 mlv-app:1a56ca836ce7

## mlv-app/openmp-partition-from-actual-team-not-request
rule: A hand-partitioned OpenMP loop must compute its chunk size inside the parallel region from omp_get_num_threads(), never outside it from the thread count that was requested.
mechanism: A num_threads request and an if() clause are only requests: the runtime serializes the region under the if() threshold, OMP_THREAD_LIMIT caps it, and a nested region with max-active-levels 1 runs on one thread. A chunk computed from the request then covers only the first slice and silently leaves the suffix of the output unwritten, while every full-team run still passes.
check: Test the production code with a destination pre-filled by the complement of the expected bytes, an independent scalar oracle and guard bands, and read the actual team through a test-only seam. Cover a size just under the threshold, an odd vector tail, an OMP_THREAD_LIMIT child process (the limit is read once at startup) and a nested omp single child.
supersedes: none
evidence: measured
- **Outbox:** outbox:b80737279e503aa6 mlv-app:f97e45b98eb8

## mlv-app/compress-retained-files
rule: Retention and disk allocation are separate decisions. When retirement is unsafe, consider reversible file compression on a supported volume. Keep every protected path and original byte accessible. Treat explicit holds and uncertain ownership as exclusions.
mechanism: Six sparse test files reported 240 GiB in total and occupied zero data blocks. One guarded pass over 13,181 retained runtime and log files reclaimed 18.05 GiB by allocation, with 211 independent follow-up reads. Counting logical sizes would have overstated savings. A review also found that a new hold during a long batch could skip only the current folder. A regression now proves that the remaining folders of that root are skipped together.
check: Pin the preview to exact paths, file identities, sizes and modification times. Check provenance, completion through any successors, live references, locks, protected stash objects and related checkouts. Match tracked bytes against their Git blobs. Exclude open, redirected, shared, recent and multi-stream files. Pin parent directories, journal intent, change only the compression setting under an exclusive handle, then verify content, identity and allocation. Pair receipts, inspect interruptions without replay, test guarded reversal, and report allocation savings separately from net free space. Keep recovery evidence while referenced.
supersedes: none
evidence: measured
- **Outbox:** outbox:3c64547c75accc46 mlv-app:b58491dcdafb

## mlv-app/automatic-reversible-compression
rule: Put reversible compression under the existing cleaner lock and deadline. A disk target does not change eligibility. Treat a stopped operation as a recovery case before another stage can retire its path.
mechanism: A real NTFS restore reported 196608 allocated bytes while open and 180224 after close. An immediate repeat could recompress a deliberately restored file. A timed-out child could leave an earlier success log in place. Disposable tests reproduced the allocation discrepancy and verified exclusion after undo, stale-output rejection and interruption recovery.
check: Rotate a fresh bounded preview over cold tracked and completed factory files. Recheck holds, process and driver references, stash and checkout identities, Git blobs and live file identity. Exclude linked, shared, multi-stream, open and uncertain data. Require exclusive handles on affected directories and files. Commit intent before changing the setting. Reopen and verify bytes, identity and actual allocation. Reconcile interrupted writes without replay before competing cleanup. Retain separate original, compressed and restored measurements, exempt restored identities and bound the ledger. Report file savings separately from volume movement. Test the installed controller, pin drift, restored-file repeat, timeout and split-install rollback.
supersedes: none
evidence: measured
- **Outbox:** outbox:1d552554797fc146 mlv-app:00dd3f1b8244

## mlv-app/signed-out-cleaner
rule: Verify background cleanup under the actual limited account. Keep one timer and separate local work from actions that require an interactive session or network authorization. A storage target never relaxes the evidence required to remove an original.
mechanism: A healthy repeating task required an interactive token. Passwordless background execution cannot assume access to network shares. A stopped compression pass could leave a busy flag with no outstanding change and block the next interactive run. A local recovery trial reproduced 62 generated ZIPs byte for byte. Identical compressed streams could be shared once ZIP timestamps were retained separately. Each original also matched a fresh Git export.
check: Probe both routes with a fresh shared nonce, verify the background session and demand-only helper, preserve the launch gate, owner, limited privileges and original timer ACL, and verify rollback before replacing the timer. Treat ambiguous dispatch as a hold. Require the same locks and live evidence for every route. Reconcile interrupted intents and empty busy flags before competing cleanup. Keep independent records of submission, completion and verified allocation. Bind archive recovery to exact terminal evidence, stable file identities, a verified independent reconstruction, per-file intent and a non-overwriting restore. Hold unknown or active content. Subtract retained storage and report volume movement separately. Keep generic setup from silently undoing enrollment.
supersedes: none
evidence: measured
- **Outbox:** outbox:104628a2459b337e mlv-app:d3f6606ed190

## mlv-app/background-cleaner
rule: Require the actual cleanup process to prove its effective Windows rights before touching managed data. A limited scheduler setting and a successful desktop preview cannot establish signed-out safety.
mechanism: An earlier passwordless trial still reported elevation after the initial restriction. A console wrapper obscured the failing exit code. A fixed direct launcher now restricts only its own account, makes the administrator group deny-only and discards unnecessary privileges. Both the launcher and the worker refuse elevated, non-medium, administrator-enabled or mismatched identities. Keep every registration gate closed until the real background and desktop checks succeed.
check: Run a no-change probe with a fresh nonce and require distinct matching receipts from session zero and a desktop. Read fresh helper state and completion time after dispatch. Preserve the original timer, access rules and rollback definition on failure. Test negative launch, interrupted cleanup and double-pending recovery. Reconcile the general compression journal before staging and skip the cooldown when either journal needs attention. Count changes from verified allocations and record independent volume movement. A recent-use hold outranks projected savings. Never use a desktop-only result to claim a successful sign-out.
supersedes: none
evidence: measured
- **Outbox:** outbox:ab9e2b330dc5b38c mlv-app:de96f9b61e94

## mlv-app/preserve-task-result
rule: Preserve the Task Scheduler result as a signed 32-bit exit value before interpreting a background test. Keep submission, observation, conversion and receipt validation failures distinct.
mechanism: A negative status cast directly to an unsigned integer could throw inside the registration wrapper and hide the worker failure behind a stage number. The corrected wrapper exposed 0xC0000142 in two no-change probes. This identifies initialization failure and does not identify which library failed. The original signed-in schedule survived both tests.
check: Read the value once into a wider signed integer. Reject out-of-range inputs, normalize the unsigned high half by subtracting two to the power of 32 and test both representations of a real failure. Preserve the native exit value and the matching hex code. Require a fresh start time, matching completion receipt and verified limited identity. Stop repeating registration after the same error survives isolation. Capture the failing component before proposing another change.
supersedes: none
evidence: measured
- **Outbox:** outbox:d297dfb972c8a3f0 mlv-app:8b839c0786cb

## mlv-app/native-background-preflight
rule: Check the native scheduler identity inside the same process that will enter the local gate. Do this before reading workspace code. A successful host launch and permission to clean are separate results.
mechanism: Two attempts to start a second restricted host failed with a DLL initialization error. A direct same-process preview ran far enough to prove the native passwordless task reported elevated rights. It refused cleanup. The scheduler also persisted the unified engine despite an explicit request for the alternate engine. Registration intent alone cannot establish the effective runtime.
check: Require a matching owner, non-elevated medium integrity, no effective administrator membership and both session receipts. Verify persisted engine, access controls and actual task state. Remove only never-run, triggerless test definitions with matching hashes. Preserve the working timer on refusal. For footprint reductions, use per-file compression only on verified completed inputs. Reopen and hash every change, exclude earlier savings and report volume movement independently. Treat an incomplete disk scan as a lower bound on coverage.
supersedes: none
evidence: measured
- **Outbox:** outbox:4707edbc2540ff9c mlv-app:035a139065d1

## mlv-app/isolated-cleanup
rule: Before activating unattended maintenance, prove that the real background account can finish the exact local operation. Keep privileged installation separate from the fixed standard-user worker.
mechanism: Cross-account S4U registration required an in-memory credential even though the task keeps no password. Successful registration and a dispatch identifier still left a never-started preview. Review direct and inherited batch rights and deny policy before a narrowly scoped correction. The dedicated standard account received only the missing batch right and then passed both session-zero checks. Independent readback verified 256 closed output logs. Preserve a working interactive schedule and keep its network and source-control work separate.
check: Bind installation to the approved identity, task, action bytes and permissions. Require a session-zero trial that restores a canary and a second pass that verifies real allocation savings. Hold uncertain, busy, linked or changed files. Synchronize an intent before compression, then reopen and compare identity, length, hash, time and allocation. Test repeated runs, failure, interrupted reconciliation and byte recovery. Bound retries, state and per-pass work. Report file savings separately from free-space drift. Standard accounts still inherit local permissions. Distinguish application scope from operating-system isolation.
supersedes: none
evidence: measured
- **Outbox:** outbox:360663819cb17e1f mlv-app:d6ccb31619b1

## mlv-app/factory-sandbox-reconciliation
rule: Keep worker completion, review disposition and replica recoverability separate. A matching duplicate does not release a protected run. Parse round suffixes at the end of a dispatch name so an internal word beginning with the same characters cannot truncate the card identifier.
mechanism: Three historical rounds triggered the release keyword in a dead-claim tool name. Two had completed outputs and the partial round named a unique completed successor. The queue and later review ledger disagreed about overall acceptance. A different partial round led to a stopped successor with an unresolved manifest. Its 336 TAR copies matched retained originals but the evidence did not authorize cleanup.
check: Preserve all unresolved rounds, packages, claims and review records. For a separately approved finite set of completed test replicas, pin the exact roots, sandbox layout, evidence, peer hashes and identities. Check fresh references and holds, reject Git boundaries and revalidate directory markers at write time. Compress eligible copies in place. Skip pre-intent mismatches, stop on an uncertain change and preserve rollback of earlier verified rows. Reread hashes and allocated sizes. For generated ZIPs require the commit prefixes and actual generation records to agree, verify a fresh export and an exact recovery trial and isolate each recovery package. Never erase earlier plans to resume a partial operation.
supersedes: none
evidence: measured
- **Outbox:** outbox:2c484dd8226f60a4 mlv-app:4f07d2b650ce

## mlv-app/staging-input-identity
rule: Preserve independent writes across checkouts. Count repeated paths as a discovery signal. Deduplicate only superseded scratch copies with independent, verified keepers. A source ZIP may instead have byte-exact recovery blocks and a verified generation record.
mechanism: One apparent live staging driver belonged to an older completed job. A PID had been reused. The native and CIM observations of the current start time differed by eight 100-nanosecond ticks because the latter had microsecond precision. A separate generation had a publication manifest that predated its working folder. A fixture showed a new hold marker with no visible change to the parent timestamp.
check: Keep active work, leases, user assets, media, newer builds, unpublished work and ambiguous records. For PID reuse require a consistent recorded start, a sealed terminal receipt, stable native observations and a fresh live scan. Compare timestamps at their respective resolutions. Check for a newer published sibling, match file IDs to ownership journals, verify both manifests, compare shared inputs against both Git blobs and both disk hashes and recheck locked directory entries for new holds. Preserve every registered path and avoid writable hardlinks. Run the producer retention preview, enforce exclusive locks, record intent and completion, and audit the surviving bytes and allocation. After interruption keep all evidence and reconcile exact unsettled rows. Never replay earlier removals or assume a skipped row is clear. Report the volume change separately from file savings.
supersedes: none
evidence: measured
- **Outbox:** outbox:e519396ae77f1788 mlv-app:9e042b7ea8f9

## mlv-app/cmd-forwarder-reparses-arguments
rule: never fix a missing CLI with a .cmd or .bat forwarder, whether it passes `%*` or `%1 %2`. Put the real exe's folder on PATH (PATHEXT must list .EXE, as by default) and remove the old forwarder, which can win from an earlier folder. Fallback: a hardlink to the real exe. It can fail (another volume, no support) or miss a DLL only some commands load, so first try those you need via the link.
mechanism: TRAPS.md T3126 point 4 (line 3169) says a hand-made `~\bin\gh.cmd` "made the tool work". It also damaged arguments: a .cmd runs under cmd.exe, which parses them itself, so an unprotected `>`, `|` or `&` becomes an operator. Seen on the source host: `gh run list --created ">=2026-10-29" --limit 200` failed with an unknown-command error and left a 0-byte file named 2026-10-29, and a `--search` date filter was dropped, so the wrong PRs came back. The forwarder was retired there on 2026-11-07. A 2026-12-22 PowerShell 7 probe on a second Windows host repeated it: the `>` and `|` cases exited 0 with the argument cut, while direct calls were exact. An argument with a space and no inner quotes survived (inferred: PowerShell quotes it), so a quick test can pass. AdversarialLLM hit the same bug on its own with `&per_page` (STATUS-GH-EXE, cos-feedback/adversarialllm/pr-212.md).
check: where you work, for each hand-wrapped CLI run `$ExecutionContext.InvokeCommand.GetCommands('gh','All',$false)` in PowerShell, its name in place of `gh`, apostrophes doubled. Expect row 1: a full-path .exe Application; an error or no row means unknown. A .cmd or .bat as row 1, or handed the arguments on any branch, is this trap. Read, never run or remove. A pass does not prove the tool works, or see session hooks or what an .exe launches.
supersedes: only the clause of TRAPS.md T3126 point 4 that presents the forwarder as working; its rules on probing more than one shell stand
evidence: measured
- **Outbox:** outbox:bd37c8b2ec15628f mlv-app:81667d71f1fe
