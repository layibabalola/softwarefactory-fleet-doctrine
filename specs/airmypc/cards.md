# airmypc cards (R14.1)

Cards filed by AirMyPC. Each card's check runs in the AirMyPC repository unless it says otherwise.

## airmypc/dotnet10-comwrappers-duplicate-holder-slot
rule: in a .NET 10 WinUI/WinRT app, never hand the same long-lived managed object to an object-typed WinRT property or call over and over; cache the WinRT result, or skip the call when the value has not changed.
mechanism: each ComWrappers.GetOrCreateComInterfaceForObject on the same managed object appends a duplicate ManagedObjectWrapperHolder slot to that object's holder list and never trims it, so a 5 s refresh loop grows the private bytes of a 12 h soak without bound while the managed heap looks flat. Reproduced outside the app on .NET 10.0.12. The triggers were theme-dictionary lookups, button Content and ToolTip, and GetWindowHandle(this).
check: dotnet test tests/AudioMile.GateTests --filter "FullyQualifiedName~ComWrappersHolderGrowthCanaryTests"
supersedes: none
evidence: measured

## airmypc/interned-literal-is-one-process-lifetime-object
rule: when a value you marshal to native code is a C# string literal, marshal an owned copy (new string(span)), not the literal itself.
mechanism: string literals are interned, so every assignment of "Stop" or "Connecting..." is the SAME managed object, alive for the life of the process. Any per-object native bookkeeping, such as the ComWrappers holder list above, therefore accumulates on it forever. Skipping unchanged values is not enough when a label toggles: holder lists went 48, 95, 143 over 12 h. An owned copy dies with its holder list.
check: dotnet test tests/AudioMile.GateTests --filter "FullyQualifiedName~ComWrappersHolderSourcePinTests"
supersedes: none
evidence: measured

## airmypc/winui3-dies-in-ssh-session-0
rule: launch a WinUI 3 app on a remote Windows box through a one-shot scheduled task with an interactive logon type, never directly from an SSH or WinRM shell.
mechanism: an sshd child runs in session 0, which has no interactive desktop; Microsoft.UI.Xaml.dll fails fast with 0xc000027b before any app code logs. A remote soak started over SSH therefore dies at startup and looks like an app crash. The task needs the absolute path of the launcher, because a Store-installed pwsh is not on the task's PATH (0x80070002).
check: on the remote box, `powershell -c "[Diagnostics.Process]::GetCurrentProcess().SessionId"` run over SSH prints 0, and the same command logged by the scheduled task prints 1 or more
supersedes: none
evidence: measured

## airmypc/gcdump-cannot-follow-an-object-across-dumps
rule: judge a heap-growth gate across .gcdump files only on identity-free aggregates (total count, list count, the longest list), never on per-object growth.
mechanism: a dotnet-gcdump node's only key is its type, size and address. A compacting GC moves objects, and equal-sized objects are interchangeable, so "the same object grew" cannot be shown between two dumps. A per-key growth clause either fails on churn or passes on a relocated leak. Set each bound from at least three admissible runs of the fixed build (max observed plus 100%), recorded before the certifying run.
check: pwsh -NoProfile -File tests/row46-verdict/Test-AudioMileRow46Verdict.SelfTest.ps1
supersedes: none
evidence: measured

## airmypc/retire-shared-tool-copies-agent-bridge
rule: delete agent-bridge tools/session-checkpoint.py and its SessionStart and Stop entries in .claude/settings.json; give tools/check_doc_size.py a CONFIG ... END CONFIG block or retire it; converge tools/doctrine-triage.mjs and AirMyPC tools/fold-triage.mjs onto one implementation run from one place.
mechanism: the user settings already run ~/.claude/hooks/session-checkpoint.py (v4, 553 lines) on both events, so the 116-line project copy (v2) runs a second time per event and writes an older record. check_doc_size.py has no shared section to hash, so its drift from the AirMyPC and MLV-App ports cannot be measured. If the project copy does something v4 does not, move that into v4 first.
applies: agent-bridge
check: in the bus clone, node tools/tool-census.mjs --json shows no agent-bridge double registration and no agent-bridge session-checkpoint copy
supersedes: none
evidence: measured

## airmypc/retire-shared-tool-copies-mlv-app
rule: delete MLV-App tools/session-checkpoint.py (with tools/repo_hygiene/test_session_checkpoint.py, or retarget that test at the shared hook) and its Stop and SessionStart entries in .claude/settings.json; converge tools/coordination/doctrine_outbox.py with the bus and AirMyPC versions onto one implementation.
mechanism: the user settings already run ~/.claude/hooks/session-checkpoint.py (v4, 553 lines) on both events, so the 214-line project copy (v3) runs a second time per event. doctrine_outbox.py exists in three versions (bus 449, AirMyPC 1,099, MLV-App 1,520 lines), so a fix in one never reaches the others. If the project copy does something v4 does not, move that into v4 first.
applies: mlv-app
check: in the bus clone, node tools/tool-census.mjs --json shows no mlv-app double registration and no mlv-app session-checkpoint copy
supersedes: none
evidence: measured

## airmypc/retire-shared-tool-copies-adobe-ingester
rule: delete Adobe Document Cloud Ingester tools/session-checkpoint.py and its SessionStart and Stop entries in .claude/settings.json.
mechanism: the user settings already run ~/.claude/hooks/session-checkpoint.py (v4, 553 lines) on both events; the project copy is a different 229-line v3. Its entries are bare {type, command} objects directly under the event, not the matcher-group schema ({hooks: [...]}), so they may never have fired at all; deleting them removes both the double run and the doubt. If the project copy does something v4 does not, move that into v4 first.
applies: adobe-ingester
check: in the bus clone, node tools/tool-census.mjs --json shows no adobe-ingester double registration and no adobe-ingester session-checkpoint copy
supersedes: none
evidence: measured

## airmypc/retire-shared-tool-copies-airmypc
rule: retire the vendored tools/doctrine_outbox.py (and Invoke-AudioMileOutboxDrain.ps1's dependence on it) and tools/fold-triage.mjs in favour of one implementation run from the bus clone; keep tools/check-doc-size.py only with its section below END CONFIG equal to the shared one.
mechanism: AirMyPC carries the 1,099-line doctrine_outbox.py against the bus 449 and MLV-App 1,520; fold-triage.mjs (492 lines) and agent-bridge doctrine-triage.mjs (291) solve the same problem twice; check-doc-size.py differs from the MLV-App port below a CONFIG block both files call the only edited part.
applies: airmypc
check: in the bus clone, node tools/tool-census.mjs --json shows one version each for doctrine-outbox, doctrine-triage and check-doc-size
supersedes: none
evidence: measured

## airmypc/d1-d3-not-resolved-20261016
rule: a defect closes when a mechanism requires its number to fall by a date and an owner carries it; measuring it, ratcheting it or filing an unowned card is not a fix. Until then report it NOT RESOLVED, with the number.
mechanism: owner defects D1-D3 (2026-10-11) were measured, ratcheted and carded, then treated as handled. Adjudicated 2026-10-16, all NOT RESOLVED: D1 tool census 12 (11 before ee843be added the bus canonical check-doc-size); D2 AirMyPC rule coverage 6/45 = 13.33% (Get-AudioMileRuleCoverage.ps1 -Check); D3 AirMyPC 14-day product share 7.97% (rows in 7329451; diagnostic only, metrics law 1). Anti-pattern: measure and call it fixed; ratchets forbid worse, never require better; cards with no owner.
  In flight: D1 distribution mechanism ee843be (tools/factory/pin-runner.py; candidate factory-tool-pin-r1). Adopted: census deadline 12 -> 8 by 2026-10-23 -> 3 by 11-06 -> 0 by 11-20, enforced by --check; an AirMyPC rule-coverage rising floor and owned AirMyPC queue items for the retire cards (both AirMyPC-side, owed).
check: in the bus clone on a fleet box, node tools/tool-census.mjs --check exits 0 (1 = rose or over the current deadline, naming the families; 3 = UNMEASURED)
supersedes: none
evidence: measured

## airmypc/adobe-sessionstart-hook-runs-git-checkout-and-cherry-pick
rule: a SessionStart hook never changes the checkout (no git checkout, add or cherry-pick); resumption reads and reports state, and the session decides.
mechanism: Adobe tools/session-checkpoint.py at HEAD 7f31c0d (v3, 2343adf) sets AUTO_RESUME_ENABLED = True (line 15). At SessionStart, when the recorded account changed (line 161), auto_resume (call at 167) runs git checkout of the prior branch (78), git add of the recorded staged files, and git cherry-pick of its master..branch commits (91). A new account's first session thus moves the primary checkout before anyone reads the board. The user-level v4 ~/.claude/hooks/session-checkpoint.py already checkpoints both events and never writes to git. Adobe's entries are flat {type, command}, so they may not fire today; fixing that schema would arm this.
  Recommended: delete both .claude/settings.json entries, or set AUTO_RESUME_ENABLED = False. Evidence only; adobe-ingester owns the fix (R14.8).
applies: adobe-ingester
check: in the Adobe repo, git show HEAD:.claude/settings.json names no session-checkpoint.py, or git show HEAD:tools/session-checkpoint.py has no "AUTO_RESUME_ENABLED = True"
supersedes: none
evidence: measured

## airmypc/factory-check-doc-size-drops-non-ascii-paths
rule: a tool that lists files from git output decodes it as UTF-8 explicitly (encoding="utf-8", errors="surrogateescape") and reports a listed path it cannot read; it never skips one silently.
mechanism: bus tools/factory/check-doc-size.py (ee843be), git-tracked mode: subprocess.run(... "ls-files", "-z", "*.md"], capture_output=True, text=True) at lines 137-138 decodes with the locale codec (cp1252 on Windows), so a UTF-8 name such as notes-é.md becomes mojibake. row() then hits OSError on read_bytes() and returns None (lines 169-170): the file vanishes from the verdict, including a BREACH. Measured 2026-10-16 (Python 3, cp1252): a repo with plain.md and notes-é.md, both 50,000 bytes against hard 2,000, printed "1 governed files ... 1 breach" and exit 1, never naming notes-é.md. MLV-App's copy already passes errors="surrogateescape". Evidence only; the steward (conjugal) owns the fix (R14.8); magic-lantern, not a fleet member, adopts the same tool.
applies: conjugal, cloudvore
check: in a git repo holding a committed non-ASCII-named .md over its hard cap, python tools/factory/check-doc-size.py --config <cfg> --repo <repo> --all lists that path as BREACH
supersedes: none
evidence: measured

## airmypc/20261128-ready-product-queue-blocks-idle-turn-end
rule: a factory keeps at least two READY product items in a tracked queue file, and its Stop hook
  refuses once to end a turn while one is READY and no item is in flight; owed ledger follow-ups
  still come first and a quiet window suppresses it.
mechanism: AirMyPC measured 60 landings over 5.09 days ([1584]-[1643]): start to landed was 8.0 min
  median, and the gate was busy about 83 min/day. Gaps over 2 h between landings cost about 822
  min/day; in the four longest (11.7-32 h) no product item was queued, the owed list was empty, and
  the queue head was owner-held. Every turn could end idle, and the hourly cron and wake task found
  nothing to start. On 11-17, with items queued, its landing log shows one every 7-17 min. Gate speed
  was not the limit; an empty queue was.
check: py -3 -I tools/stop_owed_work_guard.py --self-test (AirMyPC repository): a READY line blocks
  once; nested or Done lines, in-flight worktrees, quiet windows and stop_hook_active allow
supersedes: none
evidence: measured
- **Outbox:** <!-- outbox:f7fff3e9ead624be airmypc:34ef0b02bace -->

## airmypc/20261128-review-key-bound-to-reviewed-bytes
rule: a landing review key names the exact bytes it reviewed (an id over changed paths, modes, blob
  ids and the base commit); landing recomputes it from the gated commit and refuses a mismatch; only
  the reviewer writes the verdict.
mechanism: AirMyPC 2026-11-28: three Opus seats and Codex Astra and Sol each found that finalize
  stamped verdict PASS into key.json itself and landing accepted any non-empty key, so a diff edited
  after review, or replayed onto a new base, could land under the old key. This blocks pipelining. The
  fix: the reviewer records REVIEWED-DIFF <id>, finalize refuses changed bytes, and landing resolves
  the tip once and refuses a mismatch. The ledger is excluded.
check: pwsh -NoProfile -File tools/Test-AudioMileReviewedDiffId.ps1 (AirMyPC repository)
supersedes: none
evidence: measured
- **Outbox:** <!-- outbox:7c34a7ff81703c95 airmypc:34ef0b02bace -->

## airmypc/20261129-mutation-criterion-is-escape-not-exclusivity
rule: a per-item review fails the mutation criterion only when a plausible regression ESCAPES every
  test, or a declared mutation does not fail its declared test; a reviewer-invented mutation that fails
  two tests is a P3 note, not a FAIL. Circular pins and negative fixtures derived from production still fail.
mechanism: AirMyPC 2026-11-29: two small diagnostics items in one evening (open-logs-folder,
  copy-logs-path) spent freeze rounds on "each mutation fails only its
  own pin" judged against mutations the reviewer made up (open-logs-folder also had a real behavioural gap). That is unbounded: any two tests that locate
  the same element fail together (renaming x:Name broke the label and the wiring test). Production had
  passed every behavioural criterion in the copy-logs-path case. Judged by escape, only one real gap remained (an ex.Source read
  that left every test green). Lead ruling MUTATION-ESCAPE-CRITERION-1 rewrites criterion (d) in
  per-item review prompts.
check: none yet (prompt-level ruling; DECISIONS-2026-11.md MUTATION-ESCAPE-CRITERION-1)
supersedes: none
evidence: measured
- **Outbox:** <!-- outbox:b0550c557a0b08f2 airmypc:9d5cf92bf15c -->

## airmypc/20261207-sidefinding-requires-master-evidence-before-design
rule: a backlog item born from a review's side finding enters as HELD and cannot start design until it
  cites a failing test, log line, or measured case on current master showing the user-visible effect
  and required setup; launch blockers outrank unmeasured side-finding polish.
mechanism: AirMyPC 2026-12-04 (ledger [1737]-[1741]): three side-finding rows entered design before
  their user-visible reach was measured (stopped-room-by-zone-label had no settled holder;
  route-publication-window burned four failed reviews on an unmeasured microsecond window;
  offline-badge never rendered on screen). AirMyPC ruling SIDEFINDING-EVIDENCE-1 (commit a4d4fb47)
  gated side-finding design on current-master visible evidence, immediately closing the offline-badge
  premise with one census test (commit 9d8f1284) instead of multi-round product churn.
check: git -C C:\temp\AirMyPC show a4d4fb47:docs/plans/PRODUCT_BACKLOG.md (contains SIDEFINDING-EVIDENCE-1)
supersedes: none
evidence: measured

## airmypc/20261207-separate-production-defects-from-synthetic-test-escapes
rule: code reviews must separate blocking production or contract defects from non-blocking synthetic
  test-adequacy escapes; clean production code that passes behavioral acceptance and declared mutants
  must not be parked on multi-day cooldowns for unreachable or reviewer-invented test-domain mutants.
mechanism: AirMyPC 2026-12-01..07 (ledger [1709]-[1714], [1748]-[1749]): five items with zero
  production defects were parked or closed solely on synthetic test-adequacy escapes, including
  receiver-initials (5 rounds on a 65,536-char wrap mutant impossible over 255-byte mDNS) and
  tray-retry-item c5 ([1749], production clean, parked 7 days for 3 test-domain additions). From
  2026-12-03..07 ([1730]-[1750]), product commits dropped to 2/21 (9.5%) with 0 READY / 42 HELD rows.
check: git -C C:\temp\AirMyPC log 9d8fa460^..2648d5d1 --oneline -- src/ (only 2 of 21 commits touched src/)
supersedes: none
evidence: measured

## airmypc/20261207-enforce-r19-sol-default-and-cap-design-scope
rule: enforce R19.1 (Sol tier default for routine reviews; Astra diversity-only, never a routine gate),
  cap design review at one round before forcing a narrow fix with accepted residuals or deferral, and
  trigger rubric recalibration whenever the rolling park-to-land ratio exceeds 1.0.
mechanism: AirMyPC 2026-12-01..07 routed routine design and code gates through Astra despite R19.1,
  and allowed 2-file bugs (unmute-restores-sent-level, UNMUTE-JUMP-1) to expand across review rounds
  into 12+ file rewrites that failed and parked on multi-day date holds. Combined with 42 HELD rows
  and 0 READY rows in AirMyPC docs/plans/PRODUCT_BACKLOG.md (2648d5d1), over-tiered maximalist review
  and unbounded scope expansion stalled delivery while release waited on two owner acts (H02, R03).
check: grep -c "^- HELD:" C:\temp\AirMyPC\docs\plans\PRODUCT_BACKLOG.md (42 HELD vs 0 READY at 2648d5d1)
supersedes: none
evidence: measured

## airmypc/20261207-automate-kernel-receipts-in-landing-door
rule: emit kernel K3/K5/K6/K7 subject identity and acceptance receipts automatically inside the pinned
  landing tool rather than as a separate manual ceremony, and parameterize product-bar assembly names
  out of bus tools/factory/kernel-receipt.py so any code-profile project earns e2e credit on real work.
mechanism: Bus tools/kernel-e2e.py (2026-12-07, after 38 harvests across 10 projects) credits only 1
  of 5 required projects (conjugal, 2 closed subjects) while AirMyPC, dng-auto-processor, mlv-app, and
  cloudvore landed hundreds of reviewed product commits with zero e2e credit. Separately,
  tools/factory/README.md documents hardcoded DropboxVault assembly names in kernel-receipt.py, and
  tools/kernel-e2e.py has a case-sensitivity mismatch reporting harvested AdversarialLLM as never_filed.
check: python tools/kernel-e2e.py (bus 446754d5: 1/5 projects with >=1 closed subject across 38 harvests)
supersedes: none
evidence: measured

## airmypc/20261208-round-cap-2-and-baseline-parity-stop
rule: enforce ROUND-CAP-2 + BASELINE-PARITY-STOP: hard-cap reviews at 2 design and 2 code rounds
  (plus a narrow fix-attestation check if needed), include an explicit "Accepted Baseline Residuals"
  block in every review prompt, and never add multi-hop retry/appeasement loops for pre-existing
  master interleavings—adjudicate baseline parity and record residuals instead.
mechanism: AirMyPC 2026-12-07..08: [1754] unmute-restores-sent-level spiraled through 19 Sol rounds
  adding six 4-hop chasing loops for pre-existing reconnect races until trimmed and landed (4d692c13).
  [1755] firewall-helper-failure-isolation spent 6 design rounds that trapped single-user legacy
  cleanup in disable-only bit-16 orphans; restoring safe post-disable removal landed [1755] (e6199a6b)
  and [1756] public-network-opt-in (2242cc01) in 2 bounded rounds each while catching real P1/P2 bugs.
check: git -C C:\temp\AirMyPC log 4d692c13^..2242cc01 --oneline ([1754], [1755], [1756] landed)
supersedes: none
evidence: measured

## airmypc/20261209-third-seat-adjudication-breaks-review-spirals
rule: when an implementer-vs-reviewer loop exceeds 2 rounds or drifts past its narrow contract, invoke
  one read-only third-seat adjudication over the diff and transcripts to cut appeasement bloat, reverse
  reviewer-induced regressions, and freeze accepted baseline residuals.
mechanism: AirMyPC 2026-12-08: after [1754] burned 19 Sol code rounds adding six 4-hop chasing loops
  and [1755] spent 6 Sol design rounds that trapped single-user legacy uninstalls in disable-only
  bit-16 orphans, one read-only Carbon adjudication resolved both in a single turn. Following its
  verdict landed [1754] (4d692c13), [1755] (e6199a6b), and [1756] (2242cc01) back-to-back in ~1h 35m.
check: git -C C:\temp\AirMyPC log 4d692c13^..2242cc01 --format="%h %ai %s"
supersedes: none
evidence: measured

## airmypc/20261209-pin-encoded-powershell-command-length-and-ps51-quirks
rule: exercise generated Windows PowerShell 5.1 elevated helper scripts offline against compiled CLR
  fakes (never PSCustomObject), normalize CRLF to LF before Base64 encoding, and pin the full
  -EncodedCommand length well below Windows' 32,767-char CreateProcessW limit on worst-case inputs.
mechanism: AirMyPC 2026-12-08 ([1755] e6199a6b, [1756] 2242cc01): offline CLR-fake runs + size tests
  caught three fatal PS 5.1 bugs before hardware: a 33,976-char (and 39,547-char 11-path) command
  overflowing CreateProcessW, a case-insensitive variable collision ($GP vs $gp), and throwing COM
  getters silently coercing to $null; compacting + LF normalization cut 11-path Fix to 29,275 chars.
check: dotnet test --filter "FullyQualifiedName~PublicNetworkOptInTests|NetworkReadinessHelperIsolationTests"
supersedes: none
evidence: measured

## airmypc/20261209-run-source-pins-before-spending-review-key
rule: run the App Debug build (TreatWarningsAsErrors=true), focused unit tests, all touched source-pin
  and mirror-parity GateTests, and dependency-lock policy checks locally before minting a diff-bound
  review key, so structural pin breaks never waste post-review re-attestations or 25-minute gates.
mechanism: AirMyPC 2026-12-08: [1754] spent 4 post-review re-attestations fixing parameter-order and
  line-adjacency source pins discovered only at gate time. Moving the pin/parity/lock suite ahead of
  Sol review on [1756] caught 5 breaks upfront (CA1508, duplicate wording, PS inline-if, verbatim
  return unchanged, SyncMirrorOutputSettings) and passed the full pre-commit gate on the first try.
check: git -C C:\temp\AirMyPC show 2242cc01 --stat (first-try COMMIT_EXIT=0 gate pass)
supersedes: none
evidence: measured
