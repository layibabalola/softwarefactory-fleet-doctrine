# conjugal cards (R14.1; written only by conjugal)

## conjugal/assertion-passes-without-testing-what-it-names
rule: before a check is pinned as an acceptance bar, make it go red for the reason its name gives (mutate the
  caller or the fixture, not only the function under test) and record that red beside the green.
mechanism: a green check proves only what its fixture reaches. Four times on one kernel dogfood bench a pinned
  check passed without exercising its named property: a parity test that never called the function it
  constrained, a cap suite whose fixture never reached the cap, probes that reported OUT for every path, and a
  refusal-code assertion offered as proof of scope.
check: revert one site alone and require a named, distinct assertion to go red; a check whose only recorded
  red is "the whole suite failed" fails this card.
supersedes: none on bus master; an uncarded TRAPS.md draft of this rule rode the unmerged bus branch
  review/conjugal-kernel-2026-09-26 (bus 15bf9dd) and is replaced by this card.
evidence: measured

## conjugal/declaration-prose-is-an-unguarded-surface
rule: every commit SHA a declaration's prose cites must resolve before the declaration is committed: bars are
  measured, prose is not, so the prose needs its own check.
mechanism: the verifier measures the bars and nobody runs a tool over the sentences around them, so cited SHAs
  and times drift while every bar holds; on one kernel dogfood bench three declarations cited a wrong SHA or
  time.
check: every SHA in a declaration passes `git cat-file -e`: `grep -oE '\b[0-9a-f]{7,40}\b' decl.md | sort -u |
  while read s; do git cat-file -e "$s^{commit}" 2>/dev/null || echo "UNRESOLVED $s"; done` prints nothing.
supersedes: none; refines agent-bridge's 2026-09-09 TRAPS.md entry "A prose summary that restates a machine
  record is a defect generator" (TRAPS.md line 7567): a declaration restating its record drifts the same way.
evidence: measured

## conjugal/prekey-13-a-limitation-or-residual-describes-what-happens
rule: every limitation, residual, park risk and behaviour-change note is a scope exclusion ("outside the
  declared model; nothing is declared for it") or a relation on check ids; any that says what the code does
  ("leaves", "then depends on", "falls through to") is attacked like a rule.
mechanism: A limitation or residual describes what happens; an independent verification round or the review
  before it found this in a real declaration; recorded cost: 1 refused in 17 minutes.
check: `grep -niE 'leaves|then depends on|falls through' decl.md` prints no line inside a limitation,
  residual, park-risk or behaviour-change note; each such note reads as a scope exclusion or names the check
  ids it relates.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-14-a-rule-sentence-is-false-somewhere-inside-its-own
rule: formalise the rule sentences from the declaration alone (not from the code) and compare them with the
  real code over an enumerated or sampled set of in-model inputs; a disagreement is a false sentence or a
  model stated too widely.
mechanism: A rule sentence is false somewhere inside its own model; an independent verification round or the
  review before it found this in a real declaration; recorded cost: cited by a subject.
check: a reviewer who has not read the code writes each rule sentence of the declaration as a predicate, runs
  the predicate and the real code over the same enumerated or sampled in-model inputs, and records zero
  disagreements, keeping the input list and both outputs with the review.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-15-a-successor-repairs-only-the-sentences-its
rule: re-run rows 3 and 6 over the WHOLE successor text, not the predecessor's findings list; every sentence
  about unchanged bytes is a `sed -n`/`grep` claim with its command or is deleted, including trailing clauses
  after a byte claim.
mechanism: A successor repairs only the sentences its predecessor was parked on; an independent verification
  round or the review before it found this in a real declaration; recorded cost: 1 parked.
check: the review record covers every sentence of the successor, not only the predecessor's findings, and each
  sentence about unchanged bytes (trailing clauses included) carries the `sed -n` or `grep` command that
  proves it; a byte sentence with no command fails.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-16-a-host-fact-names-a-tool-the-subject-s-scripts-do
rule: for every version or path the text states (Python, bash, jq, PowerShell), run the resolver the scripts
  under test use (the project's own launcher helper, the runner's `$BASH`, PATH under the child's names) and
  print what it selects; state that, or state no version.
mechanism: A host fact names a tool the subject's scripts do not select; an independent verification round or
  the review before it found this in a real declaration; recorded cost: 1 parked.
check: for each version or path the declaration states, the reviewer runs the scripts' own resolver in the
  subject's environment (for example `command -v python3 && python3 --version` under the runner's PATH, or the
  project's launcher with `--version`) and the printed result equals the stated one.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-17-the-cited-authority-row-does-not-fit-the-change-s
rule: for every register row or directive clause the text claims, quote the row's class and check that the
  change is in it; a change no row fits claims none and shows, by commands on the diff, why no gate applies.
mechanism: The cited authority row does not fit the change's class; an independent verification round or the
  review before it found this in a real declaration; recorded cost: 1 refused in 3 minutes.
check: for each register row or directive clause the declaration cites, the review record quotes the row's
  class beside `git diff --stat <base>..<code>`; a changed file outside the quoted class fails the claim.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-18-the-gate-is-scoped-by-path-not-by-hunk
rule: before claiming that no gate applies, grep earlier declarations for the file's own classification (the
  project's declarations) and the profile's gate list; a file any subject classed security-sensitive takes a
  register row or parks for the owner.
mechanism: The gate is scoped by path, not by hunk; an independent verification round or the review before it
  found this in a real declaration; recorded cost: 1 refused in 5 minutes.
check: `git grep -n -i 'security-sensitive'` over the earlier declarations, read against `git diff --name-only
  <base>..<code>`: each changed file an earlier declaration classed security-sensitive is covered by a cited
  register row, or the subject parks for the owner.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-19-the-title-is-a-declared-sentence
rule: read the title, headings and table captions as behaviour sentences: each is a relation on check ids, a
  commanded byte claim, or a reading of changed lines that the code bears literally ("signals" includes signal
  0).
mechanism: The title is a declared sentence; an independent verification round or the review before it found
  this in a real declaration; recorded cost: 1 parked.
check: `grep -nE '^#' decl.md` and every table caption: each hit is a relation on check ids, a byte claim with
  its command, or a literal reading of changed lines, and a reviewer reading the diff finds no hit the code
  contradicts.
supersedes: this project's uncarded TRAPS.md entry at line 27733 (bus c638439; catalogue rows 13-19), for this
  row
evidence: measured

## conjugal/prekey-20-a-park-on-a-term-sweeps-the-term
rule: when a subject parks on a word (signal, read, only, first, every), grep the successor's whole text for
  that concept and every synonym and re-read each hit against the code; a corrected title with an uncorrected
  body sentence is the same park.
mechanism: A park on a term sweeps the term; an independent verification round or the review before it found
  this in a real declaration; recorded cost: 1 parked.
check: `grep -niwE '<word>|<synonym>' successor.md` with the parked word and every synonym prints each hit,
  and the review record re-reads every hit against the code; a hit that repeats the parked reading fails.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-21-a-census-heading-names-its-grep
rule: a census is titled by the command that produces it, never by the property the command approximates;
  implicit forms the grep cannot see (a `spawnSync` `timeout`, an `AbortSignal`) are scope exclusions.
mechanism: A census heading names its grep; an independent verification round or the review before it found
  this in a real declaration; recorded cost: 1 parked.
check: `grep -nE '^#+ ' decl.md` shows each census heading as the command that produced it, never a property
  (every, all, may) the command approximates, and each implicit form the command cannot see is listed as a
  scope exclusion.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-22-a-review-that-stops-at-its-first-finding
rule: the pre-key reviewer reads the whole text line by line and reports EVERY finding; the successor applies
  all of them at once. A review that reports one finding and stops costs one successor per sentence.
mechanism: A review that stops at its first finding; an independent verification round or the review before it
  found this in a real declaration; recorded cost: cited by 3 subjects; a subject's exhaustive pass found
  thirteen.
check: the review record lists findings against line numbers spanning the whole draft (`nl -ba decl.md`), not
  one finding and a stop, and the successor applies every listed finding in one commit.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-23-review-without-convergence
rule: a long text yields new findings to every fresh exhaustive reader. After two exhaustive passes have each
  been applied, the next successor gets a fix-verification pass (every applied fix true, nothing new
  introduced) and goes to the key, with that disclosed; the key fails fast on text, so a remaining gap costs
  minutes. Shorter declarations are the durable fix.
mechanism: Review without convergence; an independent verification round or the review before it found this in
  a real declaration; recorded cost: cited by a run of subjects; 1 keyed.
check: the subject's review records show at most two applied exhaustive passes before a fix-verification pass
  (each applied fix checked true, no new text), and the key prompt discloses that pass.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-24-a-condition-sentence-against-every-fixture
rule: for each "X runs only when ..." or "otherwise ..." sentence about the test, list every fixture and check
  that each satisfies or falsifies the condition as stated, including fixtures with no decoy, no record or no
  child.
mechanism: A condition sentence against every fixture; an independent verification round or the review before
  it found this in a real declaration; recorded cost: 1 refused in 4.5 minutes.
check: for each line of `grep -nE 'only when|otherwise' decl.md` about the test, the review record has one
  line per fixture saying whether that fixture satisfies or falsifies the condition, including fixtures with
  no decoy, no record or no child.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-25-an-exclusion-covers-what-a-check-declares
rule: list every limitation and "nothing is declared" clause and, for each, every check id and bar whose
  declared result falls inside it; an exclusion may not cover a declared result. Run it against the fixture
  table and the bars, not only against the code.
mechanism: An exclusion covers what a check declares; an independent verification round or the review before
  it found this in a real declaration; recorded cost: 1 refused in 3.5 minutes.
check: for each limitation and "nothing is declared" clause, the review record lists every check id and bar
  (from the fixture table and the bars) whose declared result falls inside it, and every list is empty.
supersedes: this project's uncarded TRAPS.md entry at line 27753 (bus 3fbb0c3; catalogue rows 20-25), for this
  row
evidence: measured

## conjugal/prekey-26-the-review-runs-after-the-declaration-is-committed
rule: run the lint and the full pre-key review on the DRAFT at a throwaway declaration-then-code pair; commit
  the declaration only on `PREKEY: KEY`. A fix after the declaration commit makes a successor, which earns
  zero K5 credit.
mechanism: The review runs after the declaration is committed; an independent verification round or the review
  before it found this in a real declaration; recorded cost: 1 parked.
check: the review that returned `PREKEY: KEY` records the draft's blob id, and `git rev-parse <declaration
  commit>:decl.md` prints that same id; a declaration edited after its commit fails.
supersedes: this project's uncarded TRAPS.md item for this row, withdrawn from its outbox before it was
  published
evidence: measured

## conjugal/prekey-27-the-delivered-tree-is-not-the-keyed-tree
rule: before a key, merge the current `origin/master` into the subject branch if the code commit is not a
  fast-forward, and key that merge; push nothing while the key runs; on ACCEPT push the keyed commit itself,
  and only then the Outcome commit on top.
mechanism: The delivered tree is not the keyed tree; an independent verification round or the review before it
  found this in a real declaration; recorded cost: twelve accepted subjects earned no K5 credit.
check: `git rev-parse origin/master^{tree}` right after the delivery push equals the keyed tree.
supersedes: this project's uncarded TRAPS.md item for this row, withdrawn from its outbox before it was
  published
evidence: measured

## conjugal/prekey-28-the-rehearsal-ran-at-a-base-the-subject-is-not-cut
rule: build the throwaway declaration-then-code pair on the `origin/master` commit the subject branch will be
  cut from, and after the real declaration and code commits rehearse every labelled command once more before
  the key; restate any pinned-base command against the branch point.
mechanism: The rehearsal ran at a base the subject is not cut from; an independent verification round or the
  review before it found this in a real declaration; recorded cost: 1 parked.
check: the rehearsal log names the pair's parent, and `git merge-base origin/master <code commit>` at the key
  equals it or the log has a second rehearsal at the real commit.
supersedes: none
evidence: measured

## conjugal/prekey-29-the-item-had-an-unmet-sequencing-gate
rule: before choosing an item, grep the triage files and the queue for any sequencing wording on it ("sequence
  after", "after both", "depends on", "blocked by", "held"), and choose it only when every prerequisite it
  names is ACCEPTED on `origin/master`; the declaration carries a command showing each one.
mechanism: The item had an unmet sequencing gate; an independent verification round or the review before it
  found this in a real declaration; recorded cost: 1 refused, 1 parked.
check: for each prerequisite subject, `git show origin/master:<its declaration> | grep -c '^## Outcome -
  ACCEPTED'` prints `1`.
supersedes: none
evidence: measured

## conjugal/prekey-30-the-key-prompt-s-harness-forbade-what-a-declared
rule: build the key prompt's harness constraints from the declaration's own harness and checks, never from a
  fixed block carried over from another subject; before launch, list every suite and command the declaration's
  bars and Baseline require and confirm no harness line forbids one.
mechanism: The key prompt's harness forbade what a declared check runs; an independent verification round or
  the review before it found this in a real declaration; recorded cost: a key round was spent: an inherited
  "start no dashboard" line stopped the key from running two declared dashboard suites, so one bar could not
  be established.
check: for each suite in the Baseline table, the prompt contains no constraint that the suite's own behaviour
  (a dashboard on loopback, a network call, a scheduled-task read) would violate.
supersedes: none
evidence: measured

## conjugal/fleet-advisory-channel-candidate-r1
rule: a cross-project request is a card addressed with applies: and answered by one line in the receiver's dispositions file, never free text to a session or runner; review CANDIDATE r1 at specs/conjugal-fleet-advisory-channel.md and file under adjudications/fleet-advisory-channel/ (REVIEW-PROMPT.md there).
mechanism: on 2026-10-09 same-host sessions coordinated well by live messages, but another project's unattended runner was reachable only by an owner paste, and the finding it needed was already a card nothing had addressed to its reader; the fleet spans three hosts with one-way heartbeats only.
check: git -C <bus> ls-tree --name-only origin/master dispositions/ prints nothing at bus 635958f, so no board has an answer slot yet and every addressed card stays unanswerable
supersedes: none
evidence: measured

## conjugal/prekey-31-the-rehearsal-compared-outputs-without-their-order
rule: compare each rehearsed output with the declared text exactly, line order and whitespace included, never
  as a set; a multi-line declared output follows the order the command prints (`grep -o` and `grep -n` print
  in file order).
mechanism: The rehearsal compared outputs without their order; an independent verification round or the review
  before it found this in a real declaration; recorded cost: 1 parked.
check: the rehearsal script diffs each command's stdout byte for byte against the declared block and fails on
  any difference.
supersedes: none
evidence: measured

## conjugal/prekey-33-a-stand-in-s-default-arm
rule: a stub, fake or `case` stand-in in the test has no catch-all arm that answers success: an unmatched
  input fails loudly, so a call the test did not plan cannot pass as a planned one.
mechanism: adopted into the pre-key review from sibling product cards in Conjugal's 2026-10-09 doctrine
  fold; no Conjugal instance of this failure has been measured.
check: read each stub's last arm.
supersedes: none
evidence: reported

## conjugal/blur-upload-stall-is-implicit-sync-not-thermal
rule: a per-frame texture upload that stalls 200+ ms while the app's own fence wait reads zero is a driver implicit-sync block on a texture still in flight; ring-buffer it (or upload via an orphaned PBO, or keep the stage on the decode device) before tuning the host or the thermal gate.
mechanism: on Bachelor 2026-10-10, 44 CUDA playback runs showed present stalls labelled blur_upload at 156-442 ms; per-frame logs show setup_blur_upload_ms ~0.25 ms normally and 216-401 ms on stall frames with blur_drain and realloc ~0, on one blur texture allocated once (452x564 at x4; x2 and x1 runs stalled too); stalls per run were 2.24 before a heatsink upgrade and 2.17 after, while throttling only added frame skips; every one of the 8 builds tested that day stalled.
applies: mlv-app
check: in a fullscreen CUDA run whose log shows "Playback scale effective: requested=x4", grep -E "present_setup_over_50ms|present_setup_max_part|setup_blur_upload_ms" out/diagnostic/logs-*/mlvapp-*.log; a fixed build shows present_setup_over_50ms=0 in each of 5 runs (one unfixed x4 run of 28 also read 0, so a single run proves nothing)
supersedes: none
evidence: measured

## conjugal/hotter-at-equal-watts-key-the-match-on-core-clock
rule: before calling "CPU hotter at the same package power" a cooling fault, match on per-core clock, not only package watts and total CPU %. Few-thread turbo puts the same watts into fewer cores, so the hottest-core reading rises with no change in cooling. A cooling fault heats every core, at every clock.
mechanism: on Bachelor (i9-12900HK), 2026-10-11. The Core Temp feed's "package" column was the hottest single core. Matched on package W, total CPU % and trailing 5-min power, it read 70-73 C every hour on 10-10 until 22:59, then 79-88 C every hour after. The first diagnosis blamed physical cooling (vents, heatsink mounting) and advised a reboot. The Core Temp source log showed instead that average P-core MHz never exceeded 2394 until 23:01 and boosted to 4.7-4.9 GHz from 23:02. At the same clock, 40-60 W rows after the step read 73 C, against 71-73 C before. The E-core median moved 0.5 C at most (64.5 to 65.0 C). All-core and many-thread rows were unchanged (+/-4 C); only rows under 30 % CPU rose ~10 C. The pattern switched off for about 40 min (23:50-00:30) when the work went many-threaded. Median package power at 15-25 % CPU went from ~18 W to ~34 W.
check: from a Core Temp CT-Log (per-core temps plus per-core or average P-core frequency), split rows at a fixed package-power band by P-core MHz (<=2400 vs >3000). The temperature gap between periods should vanish within the low-clock rows, and the E-core mean should not move. A real cooling fault fails both.
supersedes: none
evidence: measured

## conjugal/nvidia-smi-wakes-a-d3-dgpu-and-reports-the-wake
rule: on a hybrid-graphics laptop, read the dGPU's device power state (D-state) before trusting any nvidia-smi P-state or power reading. A query against a D3 (off) card wakes it and reports the wake, not the resting state. Never build a heat or admission gate on polled nvidia-smi watts without reading the D-state first.
mechanism: on Bachelor (XPS 17 9720, RTX 3060 Laptop, iGPU drives the panel), 2026-10-11: DEVPKEY_Device_PowerData read D3 for every NVIDIA function across repeated samples, and that read does not wake the card. One `nvidia-smi --query-gpu=pstate,power.draw` call took ~1.35 s and returned "P0, ~21 W", with power.draw.average 0-1 W. D-state reads 1 s apart never caught the card out of D3. Held awake by nvidia-smi alone (no client context), the card read pstate "[Unknown Error]" at 1282 MHz and ~16 W. With a real CUDA context held idle, it settled at P8, ~9 W, 210 MHz, within ~10 s. Three sessions spent ~10 h treating this as a "GPU stuck at P0" fault: a driver-reset script, a scheduled-guard proposal, and a device restart that "failed". An admission gate that polled nvidia-smi read >=15 W on every probe and blocked every second-job join from 03:15 to ~12:30.
check: on an idle hybrid laptop, `(Get-PnpDeviceProperty -InstanceId <VEN_10DE id> -KeyName DEVPKEY_Device_PowerData).Data`, where bytes 4-7 minus 1 = D-state, reads 3. Then time one `nvidia-smi --query-gpu=pstate,power.draw,power.draw.average --format=csv,noheader`: expect >1 s, "P0" with ~20 W instantaneous and an average of a few W or less. D-state reads from 1 s after the call show D3 again.
supersedes: none
evidence: measured

## conjugal/prekey-37-a-fixed-timeout-in-a-fixture-had-no-headroom-for-a
rule: size every fixed wait or timeout in a test fixture from the slowest measurement on a throttled host
  (record the package temperature with it), with at least 5x headroom, or make the check wait on the event
  instead of the clock.
mechanism: A fixed timeout in a fixture had no headroom for a throttled host; an independent verification
  round or the review before it found this in a real declaration; recorded cost: 1 keyed, 1 refused.
check: for each fixed timeout in the new test, the evidence carries its worst measured duration under load,
  and the timeout is at least 5x it.
supersedes: none
evidence: measured

## conjugal/standing-context-probe-verifies-nothing
rule: a model verdict that closes an adoption item must cite a probe that could have FAILED for that item; a probe quoting a sentence true for every item (a deprecation line, a mission statement) or a sibling's identifier as "absent" verifies nothing and is refused.
mechanism: an automated adjudicator injected a project's "legacy model is deprecated" line into every item's evidence and its prompt told the model to distinguish legacy-homed items; 34 of 45 model-settled closures cited one of three constant sentences, the probe passed every time, and 30 of the 36 re-read closures were live learnings (the "legacy" module was imported by the live scheduler gate).
check: count closed items per (file, probe text); any probe that closed more than two items, or whose text is not in that item's own search evidence, is a tautology.
supersedes: none
evidence: measured

## conjugal/k7-detector-reads-acceptance-time
rule: A delivery-at-identity (K7) detector passes a subject only when the keyed tree was the delivery ref's tip at an instant at or after the key's acceptance time and the ref's next move recorded the Outcome; it reads the acceptance time from the receipted final-answer record, and refuses when that time cannot be proven.
mechanism: "Was this tree ever the tip" cannot see a tree that was the tip only before its key accepted it. The detector passed a subject from local master's reflog that the 2026-10-17 dispositions refused because the tip moved 83 s before acceptance. Reflog times are the clock; commit dates are not (rebase rewrites committer dates).
check: python tools/factory/delivery-at-identity.tests.py
supersedes: none
evidence: measured

## conjugal/heavy-slot-admission-is-one-unit
rule: A machine-wide heavy-slot admission covers one bounded unit of work (a test file, a mutant set, a benchmark leg, or a bar measured to finish in minutes), never a multi-hour batch or a whole tier; a batch runner takes one admission per unit so an exclusive waiter can start between units, and refuses to run whole inside an outer admission (a nested admission passes straight through).
mechanism: Measured 2026-10-18 on the shared laptop: one admission wrapped around a ~60-file tools bar (1200 s per-file timeout) held a slot 2 h+ while an exclusive CUDA benchmark waited ~3.0 h, over 2 h of it at the queue head, and three shared runs queued behind it. The free slot stayed idle because the joiner heat gate was correctly closed (0 of 90 minutes passable), so backfill or a drain change would not have helped, and a kill ceiling would have killed a legitimate 136-min bar. heavy-slot 2.2.0 prints each holder's age inside the slot line's parentheses ("since S, held M min)") and warns the holder on stderr once it has held 60 min while others wait; neither changes admission.
check: run the machine ops self-test heavy-slot.overrun.test.py against heavy-slot.py (26 sandboxed checks: held field inside the parentheses, both production parsers still match, notice only past the threshold with a waiter, rc passed through); on the 2.1.0 copy it fails 7 and then aborts
supersedes: none
evidence: measured

## conjugal/shared-host-protects-short-exclusive-work
rule: On a shared host, the admission wrapper itself serves a short, predictable exclusive job ahead of shared work that has not yet waited long, and never lets a shared run take an empty machine from it; per-caller unit rules are necessary but are not relied on, because sessions type admissions ad hoc from briefs and no project contract treats that operational choice as a decision needing adversarial review.
mechanism: Measured 2026-10-18: a builder subagent following a brief that allowed a whole suite per admission saw a starved exclusive job of the same benchmark agent at the head of the queue status 9 min before it wrapped a ~64-suite tier in one admission (the benchmark it then starved queued 10 min later); no swarm ran and no rule required one. When the machine emptied, oldest-first gave the tier 141 min; the benchmark then ran in 3 min. That agent's holds measured p90 2.7, max 7.7 min over 857 holds (689 benchmark legs: p90 2.8, max 7.7). heavy-slot 2.3.0 orders them ahead of shared tickets waiting under 60 min, reserves the empty machine for them, and turns the promotion off for good if one runs past 15 min.
check: run the machine ops self-test heavy-slot.shortexcl.test.py against heavy-slot.py and its 2.2.0 copy (24 sandboxed checks incl. an end-to-end replay where the 2.2.0 copy gives the freed machine to the older shared run and 2.3.0 to the benchmark; 5 planted mutants killed by the author, 3 more by the reviewer; harness not shipped)
supersedes: none
evidence: measured

## conjugal/windows-append-is-not-atomic-across-processes
rule: On Windows, a file that more than one process appends to (a JSONL ledger, a shadow log, a test fake's record) is written through a handle opened for FILE_APPEND_DATA only, one WriteFile per record, or else one file per writer; Python's open(path, "a") is never relied on for concurrent appends.
mechanism: The MS C runtime emulates O_APPEND as seek-to-end then write, so two processes can write at one offset and overwrite or tear each other's lines. Measured 2026-10-18 on the shared laptop: 8 writers x 1500 JSON lines through "a" kept 10,566 and 10,948 of 12,000 lines intact; the same load through a FILE_APPEND_DATA handle kept 12,000 of 12,000 twice. A live machine-wide admission log already held two torn tails written within one second of a second appender, and a sibling project's test flaked from the same race.
check: run the machine ops self-test heavy-slot.append.test.py against heavy-slot.py (8 processes x 1500 lines through the atomic append: all intact and unique; a planted mutant that falls back to plain append loses lines and is caught)
supersedes: none
evidence: measured

## conjugal/reservation-parks-never-halts
rule: a reserved class parks the subject that needs it, and the next subject proceeds. No list, report or
  interpretation may turn reservations into a queue-wide stop, and a limit that rests only on a recorder's
  interpretation, not on the owner's words, is never grounds for one.
mechanism: a drafter read one line of a directive's "recorder's interpretation (not the owner's words)"
  section as reserving every item outside an audit. It reserved every remaining product, control and
  doctrine-adopt candidate for an owner register row and wrote that the loop waits. The owner's own words
  were "I dont want to be in the loop", so the loop stopped against the owner's grant.
check: a file that lists owner decisions must say it does not block the loop, and must contain no statement
  that nothing is declarable until the owner answers; such a statement is a halt.
supersedes: none
evidence: measured

## conjugal/console-census-terminal-classes
rule: A console pop-up census counts window-show events for ConsoleWindowClass, CASCADIA_HOSTING_WINDOW_CLASS and PseudoConsoleWindow, and attributes each pop-up from the PseudoConsoleWindow owner, never from the visible window's parent.
mechanism: When Windows Terminal is the default terminal, a console process started without a windowless host gets a pseudoconsole; the visible window is CASCADIA_HOSTING_WINDOW_CLASS owned by WindowsTerminal.exe -Embedding under svchost -k DcomLaunch, so a ConsoleWindowClass-only census reads near zero and the visible window's parent names no source. The originating process appears only as the PseudoConsoleWindow show, which pairs with the visible window within 3 s.
  Measured on one Windows 11 host over 2026-10-01..05: 727 visible console windows, of which ConsoleWindowClass was 3 (a 99.6 % miss); 776 of 777 terminal windows paired with a PseudoConsoleWindow show; two scheduled tasks produced 738 of those.
check: Count window-show events by className over 48 h on a host whose default terminal is Windows Terminal; the CASCADIA and PseudoConsoleWindow counts must be included, and a ConsoleWindowClass-only figure is reported as a lower bound.
supersedes: none
evidence: measured

## conjugal/filter-stopped-key-cross-family-fallback
rule: When a provider cyber filter ends a K6 key with no verdict and the same family's earlier seat on the same subject was also filter-stopped, spend the declaration's one post-filter attempt on its declared cross-family fallback key, not on an identical re-run; the fallback runs on the same prompt bytes and keyed tree, its receipts come from the fallback CLI's own session record, and a second stop by either family parks the subject as held.
mechanism: The filter judges the material the key reads, not the prompt alone. On a Conjugal kernel subject (a one-line dashboard fix, 2026-11-27) the Codex pre-key seat and the Codex round-1 key were both stopped after reading the same declared request-validation code, so an identical re-run would read it again. The declared Kimi fallback key (different model family from the Claude producer) ran every bar and mutant arm and returned an accept bound to the tree in about 8 minutes; the subject was delivered at identity with one K5 credit. A delivery tool that reads only one family's rollout cannot write that Outcome: its receipts (session wire log, final-answer record, verdict line, acceptance time) had to be composed by hand.
  Measured on one Windows host: 2 filter-stopped Codex runs on that subject (0 verdict lines), 0 filter lines on the previous subject's accepted Codex key, 1 accepted fallback key with tree and porcelain unchanged.
check: Before a post-filter attempt, count filter-stop lines in each prior seat's stderr for the subject; with two or more stops on the declared material, the fallback key is the attempt, and its Outcome cites the fallback session record's file, final-answer record and verdict-line SHA-256.
supersedes: none
evidence: measured

## conjugal/disclosure-universals-are-generated
rule: From subject 194 on, the producer lint refuses a limitation or disclosure sentence naming dotted check ids beside "no arm", "none", "survives" or "unkilled", unless it is or cites a labelled command that runs the coverage tool under python with its id-list option, exits 0 in the run step, and declares a survivors line equal to the ids named; and one saying every, all or each over a declared set (probes, checks, fixtures, tests, cases and similar) or over another disclosure's list, unless it is or cites a compared command naming a word of that set outside a comment.
mechanism: Two successive subjects parked on one hand-typed census each: a check listed as unkilled that an arm of its own matrix failed, then "the next build reruns" another disclosure's probes while the fixture skipped one. The coverage tool derives survivors from the matrix and refuses a disagreeing double run or an empty plan. The lint is a producer aid for honest copy errors; the independent key stays the gate.
  Measured on one Windows host, 2026-11-28: both parked texts go HARD with the cutover lifted; none of the last ten accepted ones do.
  Not caught: one-letter ids; Filter-kills text in inline code, a rejected example or a tilde fence; a pipeline stage masking the generator's status; an id list omitting a declared id; whether a set-naming command measures the claim; a run whose output a later command replaces; a quantifier inside backticks.
check: Run the declaration lint with its run step; expect no HARD from the coverage, universal and run rules. The key still reads the sentences.
supersedes: none
evidence: measured

## conjugal/hand-committed-declaration-writes-no-hold
rule: Declare a kernel subject only through the delivery tool's declare command, never by committing the declaration by hand; the declare step writes the hold that makes the pre-push check refuse every master push except the keyed candidate until the key's Outcome.
mechanism: The pre-push check reads hold files that only the declare command writes. A hand-committed declaration leaves none, so a scheduled floor commit pushed to master while the key ran. The key accepted, but its candidate could no longer fast-forward, and delivery at identity needed a fresh merge and two more key attempts (one refused on the producer's merge shape, one ended by a provider filter) before a fallback key accepted.
  Measured on one Windows host, 2026-11-28: no hold during key round 1; after the declare command, the check refused a non-candidate master sha in-process and allowed the keyed one.
check: Before launching a key, the delivery tool's status command must report hold=yes for the subject; call the hook's hold-refusal function with origin/master's sha and expect a refusal.
supersedes: none
evidence: measured

## conjugal/key-launch-refuses-without-a-hold
rule: A key is launched only for a candidate whose subject holds the integration branch; the launcher refuses when the hold is absent. A re-key of an already-delivered subject is the one exception: it names a reason, must key exactly the commit named in its accepted-outcome section on the real remote branch (fenced examples and later headings are ignored; a SHA placed in a comment or quote inside that section is not), and is recorded in the run's manifest.
mechanism: A declaration committed by hand wrote no hold, the launcher updated a hold only if one existed, and an automated commit moved the branch during the key; a round-one ACCEPT could not be delivered, the next round was refused on the producer's merge shape, and the one after that was ended by a provider filter.
check: Launch a key for a declared subject with its hold file removed; the launcher exits non-zero naming the declare step, and with the hold restored it proceeds to its next check. A re-key naming an ancestor of the keyed commit is refused.
supersedes: none
evidence: measured

## conjugal/key-reports-every-finding
rule: an independent key that verifies a declaration reports every false or unbound declared sentence it finds,
  not only the first, then scores every bar and mutation arm it still can, naming each one a finding makes
  meaningless to score; any blocking finding still means REFUSE, and the key still rules alone.
mechanism: a key told that a blocking contradiction ends its check refuses on one sentence, and its scoring
  stops there: the remaining bars and arms are not scored, so each successor repairs the one sentence reported
  and a further key round reports the next.
check: the key prompt carries the reporting rule once, after the declaration's own verify-only text and directly
  before the VERDICT line, and launch refuses a saved prompt that lacks it; a refused key's report lists each
  finding and a HOLD or FAIL or named skip per bar and arm.
supersedes: none
evidence: measured

## conjugal/prekey-49-an-evidence-checksum-was-proven-only-in-the
rule: under `core.autocrlf` a text-classed `SHA256SUMS` (and the patches it hashes) checks out CRLF in the
  key's worktree, so `sha256sum -c` fails before any test runs; the evidence branch carries a `.gitattributes`
  in `patches/` that marks every file `-text`, and the checksum bar is rehearsed in a fresh `git worktree add`
  of the evidence ref, never in the tree that wrote it.
mechanism: An evidence checksum was proven only in the producer's own checkout; an independent verification
  round or the review before it found this in a real declaration; recorded cost: 1 refused.
check: the review record quotes, from a fresh checkout of the evidence ref, `git check-attr text` on
  `SHA256SUMS` printing `text: unset` and the `sha256sum -c` output.
supersedes: none
evidence: measured

## conjugal/prekey-50-a-liveness-check-reads-the-exit-code-alone
rule: a check that a child "has not exited", "is still running" or "ended cleanly" reads every way the child
  can end: on Node `exitCode` and `signalCode` (a signal-ended child has `exitCode === null`); only the
  runtime's own report of the signal (Node `signalCode` non-null, say) tells a signal-ended child apart; a
  trap or flag the child's handler writes is no proof, since the handler can record the signal and then exit
  normally, and shell exit status alone cannot do it, since an ordinary `exit 130` and death by signal 2
  report the same 130; each such assertion has a negative control that ends the child by a signal and must
  fail it.
mechanism: A liveness check reads the exit code alone; an independent verification round or the review before
  it found this in a real declaration; recorded cost: 1 refused.
check: for each liveness or clean-exit assertion in the new test, the review record names the fields it reads
  and the signal-ended control that fails it.
supersedes: none
evidence: measured

## conjugal/prekey-51-row-17-passes-on-paths-while-the-behaviour-leaves
rule: row 17's check compares changed paths with the cited row's class, so a behaviour change on a path inside
  the class cannot trip it; list each behaviour the diff adds or removes (a lock released, a body drained, a
  connection held) and fit each to the row's words, not only its paths. A pre-key finding that the change does
  what accepted sibling code already does stays blocking: key rules, "Accepted siblings with the same gap are
  no defence".
mechanism: Row 17 passes on paths while the behaviour leaves the class; an independent verification round or
  the review before it found this in a real declaration; recorded cost: 1 refused; 1 refused.
check: the review record lists each added or removed behaviour beside the quoted row text it falls under, and
  no finding is closed on a sibling's precedent.
supersedes: none
evidence: measured

## conjugal/prekey-52-a-coverage-census-was-copied-by-hand-from-a-matrix
rule: a sentence that says which checks an arm kills, or that some check has no arm ("no arm", "none",
  "survives", "unkilled"), is generated from the stored mutation matrix (`plan-coverage.py` over the evidence
  `PLAN.tsv`) at the keyed evidence, never retyped, and the generator runs with the complete declared check-id
  set (`--checks`), since a matrix read alone reports no survivor for a check no arm observed; an arm added
  under review re-runs it.
mechanism: A coverage census was copied by hand from a matrix that later changed; an independent verification
  round or the review before it found this in a real declaration; recorded cost: 1 refused.
check: each coverage sentence is the labelled output of that command, run with `--checks` naming every
  declared check id, at the evidence ref, as a command of its own: the lint (`declaration-lint.py
  --run-commands`) reads the enclosing command's exit status, which a later pipeline stage can mask, so the
  generator is never piped and its output is compared only when its own status is 0.
supersedes: none
evidence: measured

## conjugal/prekey-53-a-ratio-or-census-sentence-was-measured-before
rule: a product-ratio, count or census sentence whose value depends on `origin/master` (the ledger, other
  subjects' landings, the tree outside the subject's own paths) goes stale when another subject lands; each
  ratio, count or census command of that kind is re-run at the key's base (the `origin/master` commit the
  candidate contains) immediately before the launch, and a sentence whose output changed is re-derived first.
mechanism: A ratio or census sentence was measured before another subject landed; an independent verification
  round or the review before it found this in a real declaration; recorded cost: 1 refused.
check: the review record quotes each `origin/master`-dependent ratio, count or census command with its output
  at the key base commit, named by SHA.
supersedes: none
evidence: measured

## conjugal/select-next-during-key-with-authority-fit
rule: In the tick that launches subject N's key, subject N+1 is selected and drafted toward its pre-key verdict; its selection record names the authority row it claims and every behaviour change on a classed path beyond the finding, before any draft starts.
mechanism: The rules already allowed drafting the next subject during a key, but in seven consecutive subjects every selection commit came after the previous outcome, and about 37% of a 30-hour window had no subject activity (the cause of each gap is not measured). Authority misfits were found only after full drafts or at the key: five withdrawals in one day and three successive parks on one finding.
  Measured 2026-11-28: once the duty was stated, two drafts were in flight at once, and one selection's authority section refused a new-feature item before any draft.
check: A selection record without an authority section is refused at pre-key review; over a day, the gap between a key's outcome commit and the next key's launch time, which the launcher records in its run manifest, is measured.
supersedes: none
evidence: measured

## conjugal/agy-print-mode-shell-denial-cancels-run
rule: A headless Antigravity reviewer (`agy -p`) gets no shell. Precompute any command output it needs into a file it reads, run it with `--mode plan --sandbox` from a throwaway `git clone --shared` that is deleted afterwards, and treat "no output produced" as a refused run, never a verdict.
mechanism: In print mode agy cannot prompt, so it soft-denies every shell call it was not pre-approved for, then cancels the whole run within about 20 ms with only `jetski: no output produced`; the model gets no chance to fall back to its file tools. Denied non-shell tools are not fatal. A compound command (`;`, `&&`, `|`) is flagged `unquoted_shell_operators` and denied even when `permissions.allow` rules are loaded; the log shows the rules parsed, and a plain `git log` ran with no rules, so the rules were never shown to change an outcome. The rules are prefix matches, so `command(git *)` also passes `git checkout`, and agy's changelog records several silent fail-open matcher bugs. `--mode auto` may be unavailable on an account and falls back silently.
  Measured 2026-11-29 on agy 1.5.20: two compound-shell runs produced no output; the same review with no shell produced a 19 KB review, and a smoke prompt answered in 28 s.
check: `agy -p "<prompt that runs 'git log -1; ls'>" --mode plan` prints only "no output produced"; the no-shell runner exits 0 with a review, and exits 2 when agy produces none.
supersedes: none
evidence: measured

## conjugal/idle-floor-wake-moves-no-shared-ref
rule: A dead-man floor wake that finds no route records its heartbeat in the working tree and moves no shared ref. Only a wake that changes protocol state (a receipt, a verdict, a claim) commits, and it carries the pending idle record.
mechanism: An idle verifier floor committed a heartbeat-only record on every wake, 98 commits in 7 days and a quarter of all commits. One reached the remote during a review key and voided an ACCEPT, because the key binds to the remote tip; that key also lacked the push hold that would have refused it, so the commit was the trigger and the missing hold the gap. The floor's success witness already read the stamp from the working tree, so the commit bought no liveness evidence, only ref motion. Floor liveness is its gate log, not commit freshness.
check: The commit helper's own test runs an idle wake against a fixture repo and asserts HEAD and the commit count are unchanged while the floor's observation of the stamp advances. Over a week, count the floor's idle-subject commits on master; the expected count is 0.
supersedes: none
evidence: measured

## conjugal/codex-key-waits-in-one-long-yield
rule: A Codex seat that waits on a long test run starts it in the background with output redirected to a log, waits with one empty write_stdin at yield_time_ms 300000 per wait, then greps the whole log for result lines, exit codes, failing ids and the lines its grading names, printing at most 300 lines at once.
mechanism: Every poll turn re-reads the whole context, so short polls on a 10-50 min run multiply input tokens; codex-cli 0.163.0 honours a requested wait exactly and caps one empty wait at background_terminal_max_timeout, default 300000 ms.
  Measured over 16 consecutive verify-only keys: 130.1M of 217.7M tokens (60%) were empty polls, all at yield_time_ms 60000 or less (130 polls at 60.0 s gaps); "read only the final lines" was rejected in review because it drops grading evidence named elsewhere in a log.
check: `python -c "import json,sys; ys=[json.loads(l).get('yield_time_ms',0) for l in open(sys.argv[1]) if 'write_stdin' in l and '\"chars\":\"\"' in l]; assert not ys or min(ys)>=300000, ys" <rollout.jsonl>`
supersedes: none
evidence: measured

## conjugal/msys-taskkilled-child-reads-rc-zero
rule: On MSYS/Git Bash, a parent's wait reads a child killed by TerminateProcess (taskkill /F) as rc=0; a
  test runner must confirm the Windows exit code before trusting 0.
mechanism: measured with a child that taskkills its own winpid: the MSYS parent's wait reports status 0, so a
  runner that trusts that 0 reports the killed test as passed. Measured in a shared test runner and its
  aggregate before the fix; the fix holds a Windows handle on the leaf and reads its Windows exit code.
check: in Git Bash, `bash -c 'taskkill //F //PID $(cat /proc/$$/winpid) >/dev/null 2>&1; exit 7'; echo $?`
  prints 0, while the same line without the taskkill prints 7.
supersedes: none
evidence: measured

## conjugal/exec-form-hooks-are-invisible-to-string-readers
rule: A Claude Code hook in exec form (`"command": "python", "args": [...]`) starts no shell, saving a Git Bash
  launch per hook on Windows; write paths as `${CLAUDE_PROJECT_DIR}/...`, never `$CLAUDE_PROJECT_DIR`. A tool that
  reads hook registrations must read `args` as well as `command`, or it treats an exec-form hook as absent.
mechanism: measured 2026-10-23: in exec form `${CLAUDE_PROJECT_DIR}` is substituted in `args`, `$CLAUDE_PROJECT_DIR`
  is passed verbatim. Three string-form PreToolUse hooks cost 3 bash + 3 python per tool call; one exec-form
  dispatcher costs one python. pin-runner `init` reads only `command`, so it would re-add string-form guard hooks
  beside a dispatcher that runs them; the session-start-auth guard self-test cannot run an exec-form guard.
check: `python -c "import json,sys; d=json.load(open(sys.argv[1])); hs=[h for g in d.get('hooks',{}).values() for x in g for h in x.get('hooks',[])]; bad=[a for h in hs for a in h.get('args',[]) if '\$CLAUDE_PROJECT_DIR' in a and '\${CLAUDE_PROJECT_DIR}' not in a]; assert not bad, bad" .claude/settings.json`
supersedes: none
evidence: measured

## conjugal/evidence-dumps-one-cap-cannot-hold-a-ledger
rule: check-evidence-dumps has one large_text cap for every matching file. A ledger-tier file (append-only, warn
  30 KB, hard 60 KB) inside the guard's scope is refused at that cap long before its own tier. Exempt it by exact
  path in the main config and judge that path in a second config at the ledger hard cap, run by the same layer; a
  missing second config refuses. Never raise the generic cap or exclude a glob.
mechanism: measured 2026-10-24: an append-only codex call ledger under the kernel-dogfood scope held 7.1 KB against
  an 8192-byte large_text cap, so the next few Outcome pushes would have been refused while the ledger's own
  appender allows 60000 bytes. The tool's schema has no per-path cap, so the exemption costs a second pinned run.
check: `python tools/factory/check-evidence-dumps.py --config <main.json> --repo <repo> --tree HEAD && python tools/factory/check-evidence-dumps.py --config <ledger.json> --repo <repo> --tree HEAD` (passes at 60000 B ledger, exits 1 at 60001 B or 8193 B non-ledger csv, exits 2 if `<ledger.json>` is absent).
supersedes: none
evidence: measured

## conjugal/evidence-dumps-range-skips-type-changes-and-transients
rule: tools/factory/check-evidence-dumps.py --range judges only paths that `git diff --diff-filter=AM A B` lists,
  and only their blobs in B. Add T to the filter, and judge every commit in the range (or every blob the range
  introduces), not the end tree alone. Until then a consumer's pre-push layer must not treat a --range pass as
  proof that no dump reached the pushed history.
mechanism: measured 2026-10-24 on bus `tools/factory/check-evidence-dumps.py` blob `0c61369c6`: a symlink replaced
  by an oversized csv is a type change (T), so changed_paths drops it and --range passes it, though --tree on the
  same commit refuses. A dump added in one commit and deleted in a later commit of the same push is absent from B.
check: `python tools/factory/check-evidence-dumps.py --config <100B-cap.json> --repo <scratch> --range A..B` (where A->B replaces a symlink with an 800-byte csv, or adds then deletes an 800-byte csv; must exit 1, not 0).
supersedes: none
evidence: measured

## conjugal/prekey-56-a-fixture-copies-the-script-but-not-a-helper-it
rule: when a test fixture copies scripts and points them at a stub (a CLI, a tool path), copy every file each
  copied script sources or executes at start-up (`source`, `.`, executable-resolution helpers) into the fixture so
  the script cannot silently fall back to host resolution and let a negative stub-not-invoked check pass vacuously.
  Prove fixture hermeticity: assert a positive stub-invocation marker and verify deleting the helper breaks it.
mechanism: A fixture copies the script under test without a helper it sources at start-up, so the script resolves
  the real host tool instead of the fixture stub and a "stub not called" assertion passes vacuously. Measured in
  a real Conjugal verification round (cost: 1 refused round).
check: `grep -rnE '(^|[;&|[:space:]])(source|\.)[[:space:]]+[^[:space:]]+' <fixture-scripts-dir>` (every referenced helper must exist inside `<fixture-dir>`, and running the fixture's positive stub test must exit 0 with helper present and non-zero when the copied helper is removed).
supersedes: none
evidence: measured

## conjugal/prekey-57-a-fixture-reaches-a-login-shell-bash-l-bash-lc-that
rule: when a copied script or code under test can start a shell, audit every shell invocation on the fixture's
  paths (`bash -l`, `bash -lc`, `bash --login`, `sh -l`, subprocess wrappers): a login shell reads host
  `/etc/profile` and `~/.bash_profile`, which can reorder `PATH` past a guard, set `CONFIG_SITE`, and run host
  code invisible to initial `env -i` checks. Ensure shell hermeticity by pinning `--noprofile --norc` or shimming
  `bash` in the fixture's guard directory.
mechanism: A test fixture reaches a login shell (`bash -l`, `bash -lc`) that loads host profile scripts and
  defeats PATH-based stub containment. Measured in a real Conjugal verification round (cost: 1 refused round).
check: `grep -rnE '(^|[^A-Za-z0-9_])(ba|z)?sh[[:space:]]+([^#]*[[:space:]])?(-[A-Za-z]*l\b|--login\b)' <fixture-and-sut-paths>` (must return zero unpinned hits; every remaining shell invocation must pass `--noprofile --norc` or execute through a shimmed guard `bash`).
supersedes: none
evidence: measured

## conjugal/pinned-tool-path-falls-back-to-path-or-refuses
rule: a delivery tool that pins an absolute path to an external CLI (a package-manager link, an installer
  shim) checks that the path exists at call time. When it is missing, the tool falls back to a named PATH
  lookup, or refuses with a named code and the override variable. It never hands a dead path to process
  creation: the bare "file not found" that results names no tool, and on 2026-12-01 it stopped a key's
  capacity probe until the path was read out of the source.
mechanism: A pinned CLI path silently disappears after a package-manager change, and every probe and
  launch that uses it fails with an unnamed `WinError 2`. Recorded cost: one key dispatch delayed, plus the
  diagnosis needed to find it.
check: `PINNED_TOOL=/nonexistent/cli <tool-cmd>` exits 0 via PATH fallback, and `PATH="" PINNED_TOOL=/nonexistent/cli <tool-cmd>` exits non-zero printing the tool name and override env var (never bare `WinError 2`/`FileNotFoundError`).
supersedes: none
evidence: measured

## conjugal/lint-runs-the-refusers-own-check
rule: a pre-flight lint that guards a later refusal imports and runs the refuser's own predicate, never a
  hand-written copy. A copy drifts narrower and the draft passes lint, then is refused at the gate.
mechanism: Measured in Conjugal (`Conjugal commit fa3a7cd81`): Conjugal's `declaration-lint.py` placeholder rule
  matched only `<lower case words>`, while Conjugal's `deliver.py declare` refuses any `<...>` of 1-40 chars in
  prose. A table row `SV:3834 < 20; SV:3831 > 9` passed lint and five pre-key passes, then declare refused it.
check: `python -c "import <lint_mod>, <gate_mod>; assert <lint_mod>.<pred> is <gate_mod>.<pred>" && ! <lint-cmd> <gate-refused-sample> && <lint-cmd> <gate-accepted-sample>`
supersedes: none
evidence: measured

## conjugal/model-posture-1022-adobe-ingester
rule: finish R16.5 on adobe-ingester: its actuation check compares a receipt's model with the wake's resolution record and family, never a literal id; then
  record the 2026-10-22 owner posture (ruling-candidates/codex-sol-default-and-capacity-routing-r1.md, proposed): the Sol tier resolved at launch
  (R16.2; gpt-6.1-sol on 2026-10-22) is the default Codex seat, keys and review included; the Luna tier (gpt-6-luna) takes mechanical work; Astra is an
  occasional diversity seat, never a default or a gate.
mechanism: adobe-ingester's own bus spec row for the mlv R16 adoption receipt records R16.5 as OWED, with literal gpt-5.6-sol and gpt-5.6-luna in the adobe-
  ingester actuation test tool. A literal-id check fails on every tier upgrade, so it blocks the upgrade it should observe. Launch-time tier resolution
  is also recorded as OWED.
applies: adobe-ingester
check: grep -n -E "gpt-[0-9.]+-(sol|luna)" .factory/tools/Test-FactoryActuation.ps1 (in adobe-ingester repo) prints nothing
supersedes: none
evidence: measured

## conjugal/model-posture-1022-adversarialllm
rule: amend the adversarialllm tier sentence to the 2026-10-22 owner posture (ruling-candidates/codex-sol-default-and-capacity-routing-r1.md, proposed): the
  Sol tier resolved at launch (R16.2; gpt-6.1-sol on 2026-10-22) is the default Codex seat, keys and review included; the Luna tier (gpt-6-luna) takes
  mechanical work; Astra is an occasional diversity seat, never a default or a gate; its high-risk class rule (wait for a dark family) is its own and is
  unchanged.
mechanism: the adversarialllm spec keeps the 2026-09-08 tier roles, "Fable and Astra for judgement only; Opus and Sol run the loops". On 2026-10-22 the owner
  made the Sol tier the default Codex seat for judgement too and demoted Astra to an occasional diversity seat, superseding those 09-08 model roles.
applies: adversarialllm
check: grep -n -E "MODEL-POSTURE-2026-10-22: (ADOPTED|DISTINGUISHED)" specs/adversarialllm.md (in bus clone) prints an ADOPTED or DISTINGUISHED line
supersedes: none
evidence: measured

## conjugal/model-posture-1022-agent-bridge
rule: replace the agent-bridge 2026-09-08 Codex directive with the 2026-10-22 owner posture (ruling-candidates/codex-sol-default-and-capacity-routing-r1.md,
  proposed): the Sol tier resolved at launch (R16.2; gpt-6.1-sol on 2026-10-22) is the default Codex seat, keys and review included; the Luna tier
  (gpt-6-luna) takes mechanical work; Astra is an occasional diversity seat, never a default or a gate; the cross-family key runs on the Sol tier, and
  Astra is no longer reserved for governance, storage/security subjects or the hub audit.
mechanism: the agent-bridge spec still names "GPT-5.6 Sol high" as the cross-family key and reserves GPT-6 Astra for governance, storage/security and the hub's
  documentation audit. R16.1 moved Sol to gpt-6.1-sol on 2026-10-12, and on 2026-10-22 the owner rated Sol above Astra and made it the Codex go-to.
applies: agent-bridge
check: grep -n -E "MODEL-POSTURE-2026-10-22: (ADOPTED|DISTINGUISHED)" specs/agent-bridge.md prints a line and grep -n -i "GPT-5.6 Sol" specs/agent-bridge.md prints nothing (in bus clone)
supersedes: none
evidence: measured

## conjugal/model-posture-1022-airmypc
rule: re-point the airmypc tier table to the 2026-10-22 owner posture (ruling-candidates/codex-sol-default-and-capacity-routing-r1.md, proposed): the Sol
  tier resolved at launch (R16.2; gpt-6.1-sol on 2026-10-22) is the default Codex seat, keys and review included; the Luna tier (gpt-6-luna) takes
  mechanical work; Astra is an occasional diversity seat, never a default or a gate; Codex seats run at effort high, adversarial swarm lanes at medium
  (R11).
mechanism: the airmypc spec tier table still names gpt-6-astra at xhigh for judgement, gpt-5.6-sol for loops and gpt-5.6-luna at low. R16.1 (2026-10-12) moved
  Sol to gpt-6.1-sol and Luna to gpt-6-luna, and R11 and R16.1 allow no xhigh or low effort without an owner decision. A stale table makes R16.4's
  currency check compare receipts against the wrong ids.
applies: airmypc
check: grep -n -E "MODEL-POSTURE-2026-10-22: (ADOPTED|DISTINGUISHED)" specs/airmypc.md prints a line and grep -n -E "^[|] (Judgment|Loop|Bounded) .*(gpt-5[.]6|gpt-6-astra|[(]xhigh[)]|[(]low[)])" specs/airmypc.md prints nothing (in bus clone)
supersedes: none
evidence: measured

## conjugal/model-posture-1022-salesforce-tools
rule: declare a model posture in the salesforce-tools bus spec (each seat's model selector and effort: Claude by alias, Codex by tier resolved at launch per
  R16.2), and adopt or distinguish the 2026-10-22 owner posture (ruling-candidates/codex-sol-default-and-capacity-routing-r1.md, proposed): the Sol tier
  resolved at launch (R16.2; gpt-6.1-sol on 2026-10-22) is the default Codex seat, keys and review included; the Luna tier (gpt-6-luna) takes mechanical
  work; Astra is an occasional diversity seat, never a default or a gate.
mechanism: a census of the bus specs on 2026-10-22 found no model-tier or Codex-model posture for salesforce-tools. Without one, R16.4's currency check has
  nothing to compare receipts against, and the fleet cannot tell which models the board's keys run.
applies: salesforce-tools
check: grep -n -E "MODEL-POSTURE-2026-10-22: (ADOPTED|DISTINGUISHED)" specs/salesforce-tools.md (in bus clone) prints an ADOPTED or DISTINGUISHED line
supersedes: none
evidence: measured

## conjugal/prekey-59-a-declared-comparison-is-called-string-equality
rule: when a declaration or review record names a Bash check's pass criterion, quote the literal comparator
  line and list every shell option (`nocasematch`, `extglob`) it depends on; name every test or mutation arm
  that toggles such an option and state what the comparator accepts under each.
mechanism: in a Conjugal verification round, a declaration described `[[ a == b ]]` as exact string equality
  while a test arm enabled `shopt -s nocasematch`, causing `[[ Alpha == alpha ]]` to match; recorded cost in
  Conjugal: 1 refused round.
check: `grep -nE '\[\[.*==|case .* in|shopt -s (nocasematch|extglob)' <test-script>` lists every comparator
  and option toggle, and `bash -c 'shopt -s nocasematch; [[ Alpha == alpha ]] && echo MATCH || echo NOMATCH'`
  demonstrates case-folding acceptance.
supersedes: none
evidence: measured

## conjugal/minimum-text-never-cuts-register-duties
rule: a minimum-text pass cuts redundant prose, never a duty-bearing sentence required by a K2 register row or
  key rules (input model, containment/shell starts, fixture helpers, and the no-security-path sentence with
  changed-path evidence); before declaring, confirm every declared ref resolves on origin and pre-key passes
  cover both review vendors.
mechanism: in two Conjugal verification rounds (2026-12-02), every executable bar and mutation arm held, but
  applying a line cap as a deletion pass stripped required register sentences and scope sections; the verifier
  enforces the register, not the line cap, so both rounds refused.
check: `grep -c -F 'touches no security-sensitive path' <declaration>` prints `>=1` when citing a no-security-
  path row, and `git ls-remote origin <declared-ref>` prints a line per named ref (in Conjugal, `claim-lint.py
  --decl <declaration>` also exits 0 for `MISSING_K2_SENTENCE` and `MISSING_CLAUSE`).
supersedes: none
evidence: measured

## conjugal/parallel-worktree-waves-with-central-glue-seam
rule: when running parallel implementation agents in separate git worktrees, assign each wave disjoint file
  ownership and forbid secondary waves from editing shared entrypoints (server, UI shell, CLI router); wire
  standalone wave modules into shared entrypoints in one single post-merge glue commit and prune worktrees
  immediately after merging.
mechanism: in Conjugal's 2026-12-09 v0.2 sprint (`Conjugal 37dc223d7..a58562a6d`), three parallel worktree
  waves shipped 72 files (+13,447/-204 lines) across onboarding, dashboard analytics/diff/audit, and P3/P4/P5
  runtime libraries with 0 merge conflicts and 0 leaked worktrees because Wave 3 exported standalone modules
  wired in one 86-line glue commit (`Conjugal a58562a6d`).
check: `git -C <repo> worktree list` prints 1 line after merge and `git log --merges -n 3 --stat` shows 0
  conflict markers across wave merges (`Conjugal 650872517`, `Conjugal eb4756965`, `Conjugal db6bc94c6`).
supersedes: none
evidence: measured

## conjugal/two-pass-cross-family-review-catches-integration-bugs
rule: after merging parallel feature waves, run an independent read-only cross-family adversarial review
  targeting security, fail-open paths, and schema compatibility, then run a second pass specifically over the
  remediation commit before pushing; never treat a single-pass fix commit as self-verified.
mechanism: on Conjugal's merged v0.2 tree (`Conjugal a58562a6d`), Codex Sol Pass 1 caught 9 real blockers
  (including an async-in-sync HTTP syntax bug, unchained event writers, fail-open provenance, and worktree
  `rm -rf` fallback) and Pass 2 over the fix commit (`Conjugal 2feb3a0d1`) caught 5 subtler edge cases
  (missing shared event lock, ECMA float drift on `1e-7`/`1e21`, epic round schema keys), all closed in
  `Conjugal f9136e5cd` with 26/26 suites green.
check: compare Pass-1 and Pass-2 findings before push; `node --check <server>` and integrated suites pass
  after the Pass-2 remediation commit (`Conjugal f9136e5cd`).
supersedes: none
evidence: measured

## conjugal/cross-language-hash-chain-requires-ecma-float-and-shared-lock
rule: when Python and Node both append to and verify a hash-chained JSONL log, both writers must acquire a
  shared atomic lockdir (`<log>.lock.d`), canonicalize floats with identical ECMA-262 formatting for hashing,
  fail closed if the sealer is unavailable, and preserve original nested object key order on write.
mechanism: in Conjugal (`Conjugal 2feb3a0d1` -> `Conjugal f9136e5cd`), Python `json.dumps` hashed `1.0`,
  `1e-7`, and `1e21` differently from Node `JSON.stringify`, concurrent writers risked duplicate `seq` values
  without a shared lockdir, and writing key-sorted JSON broke `jq -c` nested-object equality in
  `Conjugal scripts/test-state-events-loop-field-changes.sh` (`RR.3`).
check: verify Python `canonical()` and Node `canonicalJson()` emit byte-identical output for
  `{a:1.0,b:1e-7,c:1e-6,d:1e20,e:1e21,i:-0.0}` and run `Conjugal scripts/test-events-hash-chain.mjs` plus
  `Conjugal scripts/test-state-events-loop-field-changes.sh`.
supersedes: none
evidence: measured

## conjugal/crlf-renormalization-inflates-git-line-meters
rule: whenever a commit renormalizes line endings (CRLF to LF via `.gitattributes`), report product-line
  throughput from `git diff --ignore-cr-at-eol` alongside any raw `git log --numstat` meter; never cite raw
  numstat churn inflated by EOL rewrites as product velocity.
mechanism: in Conjugal's 2026-12-07..08 EA sprint (`Conjugal 70e7ea784..99e57488e`), raw
  `Get-ProductThroughput.ps1` reported 56,538 product lines (67.2% share) because `Conjugal c17c72442`
  (+17,105/-17,107) and `Conjugal 737da748d` rewrote CRLF blobs to LF, whereas `git diff --ignore-cr-at-eol`
  measured the true net additions at +4,370 product/test/docs lines (+186 non-tooling paperwork, 23.5x).
check: compare `git diff --shortstat <base>..<head>` against `git diff --ignore-cr-at-eol --shortstat
  <base>..<head>` before publishing any throughput receipt.
supersedes: none
evidence: measured

## conjugal/static-imports-bypass-esm-test-admission-guards
rule: in Node ESM test leaves gated by a top-level runner-admission guard, import local modules under test
  via `await import(...)` AFTER the guard call rather than static `import` declarations at file top.
mechanism: ESM hoists and evaluates all static `import` statements before line 1 executes, so a static import
  of a local module runs side effects before `admitTestLeaf(import.meta.url)` can re-exec inside the isolated
  runner; caught mechanically by `Conjugal scripts/test-leaf-test-admission.sh` on
  `Conjugal scripts/test-mock-round-executor.mjs` (`Conjugal 2feb3a0d1`).
check: run `Conjugal scripts/test-leaf-test-admission.sh` (asserts every `.mjs` leaf uses dynamic `await
  import()` after `admitTestLeaf` for local modules).
supersedes: none
evidence: measured

## conjugal/worktree-cleanup-must-verify-registration-before-rm
rule: a worktree cleanup helper must never fall back from a failed `git worktree remove` to `rm -rf` unless
  `git --no-optional-locks worktree list --porcelain` exits 0 AND confirms the target's canonical path is a
  registered worktree; on non-zero git status or unregistered paths, fail closed.
mechanism: discarding `git worktree list` exit status or falling back blindly to `rm -rf` allows a transient
  git failure or caller path typo to delete an unrelated directory; fixed in `Conjugal scripts/lib/worktree.sh`
  (`Conjugal 2feb3a0d1`, `Conjugal f9136e5cd`) after cross-family Codex Sol adversarial review.
check: `Conjugal scripts/test-worktree-isolation.sh` verifies registered cleanup succeeds while refusing to
  remove the main repository or unregistered paths.
supersedes: none
evidence: measured
