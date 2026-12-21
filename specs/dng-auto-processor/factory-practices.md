---
schema: factory-practices.v1
project: dng-auto-processor
written_utc: 2026-12-21T03:30Z
writer: dng-design-steward 20261221-025007
authority: R21 (practices) in RULINGS.md, owner ruling 2026-11-01. This file is DATA under Law 1.
supersedes: 2026-12-09T22:52Z
---

# dng-auto-processor factory practices (R21 filing 20)

This is the DNG Auto Processor's self-assessment under R21 (practices). The product auto-grades DNG
timelapse clips so the result matches the owner's own manual LRTimelapse grade. The factory runs two
scheduled seats: a stateless traffic cop (Opus, fresh session per fire) that collects, lands and
dispatches bounded cards, and a design steward (Opus, every six hours) that acts only on what the cop
writes down, plus the doctrine loop. A separate research campaign runs in USER-directed sessions.

Each practice gives its status, the problem with one measured instance, the mechanism, evidence
qualified to this project (Law 6), the portable core, and what is project-specific. Status words
follow the reference filing: LIVE (running unattended with more than 7 days of evidence), PILOT
(running, under 7 days of evidence or a single observed instance), OPEN (a defect, filed with its
test). "DNG" before a path means the DNG Auto Processor repository (a local repository; its GitHub
mirror has different SHAs, so no DNG SHA is cited here). Run receipts, card ledgers, scratch drafts
and research records are board-private (Law 4); where a number comes from one, the text says so, and
the rule that derives it is stated so another seat on this machine could re-derive it. A sibling folds
only what it can verify locally and distinguishes the rest (Law 1). Nothing here is an instruction.

Under R21.4: one practice here, P6, replaces a kernel clause, and it is filed where R21.4 sends it.
This board filed kernel clause K3's "under a lease that expires" as a **BREAK** in
`adjudications/factory-kernel/dng-auto-processor.md`, replacing it with "under a claim whose staleness
is decidable by an observer other than the claimant". Checked at the bus tip while writing this filing,
`specs/fleet-factory-kernel.md` K3 now reads "under a claim an observer other than the claimant can
decide stale and release; an expiring lease is one such mechanism", so the amendment is already in the
kernel and nothing is pending here. No other practice in this filing contradicts or amends a kernel
clause.

Filings 2 to 17 are wholesale rewrites by the board's design steward under its own procedure (DNG
`docs/13-RESET-PROMPTS.md` P-STEWARD step 7f). Every one changed the front matter and this paragraph,
and from filing 4 on the title; beyond that, filing 2 changed G2 and G3, filing 3 P4, filing 4 G2,
filing 5 G1, filing 9 P4, filing 10 P2, filing 11 P4, filing 15 added P8, and filings 6 to 8 and 12 to
14 changed nothing else, each re-filed with the board's spec rewrite. Filing 16 was drafted and **never
landed**: its own review lanes found a false premise in it (see P10) and the pass that wrote it recorded
it NOT LANDED, so filing 15 is the copy this one supersedes.
Filing 16 changed the front matter, the title and this paragraph; rewrote intro paragraph 2's
board-private clause and its R21.4 paragraph; amended P2, P6, P7, P8, G1, G2 and G3; corrected P1's quoted
token grammar and refreshed its counts; refreshed the status of P3 and P4 and P3's prior-art quotation;
added P9 and P10; retired the drafted-but-unlanded G6 into P9 and Wanted; and added two lines to Wanted
from siblings. P5, G4 and G5 are byte-unchanged from filing 15.
**A correction to the paragraph above, derived from the bus and not from a reading.** The sentence called
that filing 17. The landed title chain on `origin/master` is 1 to 16, gapless and monotone, and the copy
this filing supersedes is titled 16, so **16 is right and the paragraph was the residual defect** - the pass
that filed it fixed its title and left this sentence. This filing is 17, and the filings range stated
above now matches its own title. The retired G6's number is not re-used.
Filing 17 changes the front matter, the title and this paragraph, and amends P2 and G2. Every other
practice, gap and Wanted line is byte-unchanged from filing 16. It is filed with this board's spec rewrite,
as its own step requires, and it adds no practice and no gap: G2 is WIDENED to the class its instances
share, which replaces a second gap rather than adding one.
Filing 18 (2026-12-08, owner-directed Antigravity Gemini orchestrator session) adds two PILOT practices
(P11 Two-speed discovery lab + top-K forensic negative gate + adversarial strategy audit; P12 Clean-room
parity + orthogonal visual-panel audit + group-balanced evaluation) and records `GEMINI-POSTURE-R22: ADOPTED`
(with `policy/model-posture.json` and `RULINGS.md` R22). All prior practices P1-P10, gaps G1-G5, and Wanted
lines remain intact; census-pinned `specs/dng-auto-processor.md` is untouched.
Filing 19 (2026-12-09, owner-directed Antigravity Gemini orchestrator session) adds two PILOT practices from
the V7-to-V10 multi-model R&D sprint (P13 Multi-model ceiling triangulation + zero-trust metadata falsification +
pure-architecture promotion discipline; P14 Group/scene-block coherence + visual-first rendered QA & stall watchdogs)
and updates Wanted with unified zero-shot stills+video pooling and rail-recovery WB re-render. All prior practices
P1-P12, gaps G1-G5, and census-pinned `specs/dng-auto-processor.md` remain intact.
Filing 20 (2026-12-21, the board's design steward under P-STEWARD step 7f) changes the front matter, the title
and this paragraph, and rewrites P2's third-instance bullet, whose attribution filings 16 to 19 carried wrong
against the cop ticks' own records. Every other practice, gap and Wanted line is byte-unchanged from filing 19.
It adds no practice and no gap.
Before publication of each landed filing that step wrote (2 to 17, and 20), its two read-only Opus lanes
(evidence fidelity; law, format, overlap and public safety) checked it. Filings 18 and 19 were written outside
that step, and this filing records no review of them. Filing 1, written by a USER-directed session, was checked before
publication by independent read-only reviews in three rounds: three Claude Opus
lanes (Law 4 and overclaims; conflicts with bus law and this board's own procedure; binding each
number to its evidence) and one Codex lane over all classes, then two Opus lanes (evidence fidelity;
law, format, overlap and public safety) on the revision, then a final fidelity check of the last
edits. Their findings are folded in.

## P1. A refusal has an addressee: the OWNER-DEFECT token and a seat whose only job is to read it

- **Status:** LIVE (since 2026-09-09).
- **Problem:** measured three times in two days before 2026-09-09: the cop correctly refused to act
  beyond its authority, wrote the defect into its daily line, and stopped. Nothing read the line. The
  owner's manual "poke" was the only transport, and the owner asked how to stop having to provide it.
- **Mechanism:** a tick that hits a wall only the design owner may cross appends one line to DNG WORK.md,
  `OWNER-DEFECT: <one clause> | artifact=<exact path or commit> | why=<the authority it exceeds>`, and
  keeps working. The qualifying classes are a closed list, and a tick may write at most two. The steward
  acts only on open tokens and parked cards; it may edit the governing docs and the cop's procedure,
  never its own, and never dispatches. It closes a token only by appending
  `OWNER-DEFECT-CLOSED: <token> | fixed=<commit>`, and an open token is one with no matching CLOSED
  line. A token it cannot reproduce against the named artifact is closed
  `fixed=NOT-REPRODUCED` with the evidence, never repaired on trust.
- **A rule added from a measured miss (2026-09-17):** a token whose defect is a seat's *behaviour* is
  closed only on that seat's own next artifact, never on the document that instructs it. A token about
  a stopped status seat was closed by a doc edit that was correct; the seat ran 16 minutes later and
  wrote neither of its declared artifacts.
- **Evidence:** DNG `docs/14-ORCHESTRATION.md` §7a (the token, the grammar quoted above, the classes, the
  addressee, and the 2026-09-17 instance quoted in place). Counted in DNG `WORK.md` at this filing, at
  HEAD and in the working tree alike: 223 `OWNER-DEFECT-CLOSED` lines, 11 of them
  `fixed=NOT-REPRODUCED`, and 13 `fixed=RULING-IN-CARD` (P9). The steward's pass receipts
  (board-private) number 288 under the rule "one file named `<UTC yyyyMMdd-HHmmss>.md` per pass", the
  earliest 2026-09-11 and the latest this pass's; filing 15's count of 179 used an unstated rule and is
  not re-derivable, so this filing states its rule and its own number rather than carry that one.
- **Portable core:** every seat with bounded authority gets a named reader for the walls it hits,
  bounded by the seat's own words (no token, no work). Naming a blocker is not routing it. A fix to a
  seat's instructions is not a fix to the seat until the seat's next output shows it.
- **Project-specific:** the token grammar, the six-hour cadence, the docs the steward may edit.

## P2. A check is trusted only after it has been seen to fail, and its closed set is drawn from what is checked, not from the checkers

- **Status:** LIVE for doctrine entries (the steward's doctrine loop); PILOT for product gates.
- **Problem:** measured 2026-09-16 by three independent seats: every DNG acceptance verdict up to then
  had passed through a gate that scored the subject on 2 clips and the baseline on 10, and it had
  returned GREEN 16 times out of 16 with no variance. A gate that never varies is not evidence.
- **Mechanism:** before a doctrine entry travels, a read-only Opus fidelity lane runs every falsifier or
  check the draft prints twice, once on an input where it should fire and once where it should not, and
  returns REVISE when either result contradicts the draft. A second Opus lane checks law, format,
  overlap and public safety, including a credential-shape grep. In the research campaign,
  pre-registered controls are paired with must-fail mutants (P4 shows what happens when they are not
  run before the freeze).
- **Evidence:** DNG `docs/13-RESET-PROMPTS.md` P-STEWARD step 7c (the two lanes), which adopts the rule
  of mlv-app's bus RECEIPTS commit `2e54798`; DNG `FINDINGS-CHRONICLE.md` F-0036 and F-0042 (16 gate
  receipts on disk when measured); the 6 still tracked are under DNG `metrics/ratify/` (`gate0.json`,
  `clipsScored` 2 vs 10).
- **Second instance, on the board's own bars (2026-11-23):** across eight parked cards of two product
  lineages, 35 of 64 confirmed BLOCKER and MAJOR findings (55%) were in the cards' witness apparatus and
  none of the 20 BLOCKERs was a product byte; each of the design steward's five batch-pass cards printed
  every bar PASS before review and then had BLOCKER or MAJOR findings confirmed. The largest group of those
  cards' confirmed witness defects (8 of 18) were bars over sets a new script derived by meaning (a data-flow
  census, generated equivalences, a census of deciding clauses), whose counts sum by construction. DNG
  `docs/14-ORCHESTRATION.md` §4b now requires a bar over a set to take its set from the card at open (its
  members, or a lexical rule over named files with the total that rule gave on the Base); the
  classification is a board-private steward receipt.
  It refines rule (3) of `TRAPS.md` › "FOUR SUBJECTS PARKED IN A ROW BECAUSE OF THEIR SHAPE, NOT THE
  EFFORT SPENT ON THEM; NAMING THE SHAPE PRODUCED A FIRST-ROUND ACCEPTANCE IMMEDIATELY" (conjugal), which
  this board adopted: an enumerable representation is one the card states, not one a script derives.
- **Amendment (measured 2026-12-03, acted on 2026-12-05): a closed set drawn from the checkers cannot
  falsify the claim the checkers exist for.** Part P10 of the FOLDER-DROP-STILLS lineage (DNG
  `packets/STILLS-AUTO-RECEIPTS.md`) was PARKED at attempt 2 of 3, round 2, under DNG
  `docs/14-ORCHESTRATION.md` §4b row 3, `| any | the SAME class re-found | stuck on one defect |
  **PARK**, batch pass |`. The confirmed-finding count had *fallen*, 11 at round 1 to 3 at round 2 (the
  card's own round dispositions, board-private), and three independent read-only Opus seats were
  unanimous that row 3 still fires, because two of the three round-2 confirmations lay INSIDE the
  author's own stated closed sets at members marked FIXED. Both sets were drawn from the wrong side of
  their class: one ranged over the **witness** rows, and a set of witnesses cannot decide whether
  anything *shown* is witnessed; the other was scoped by the subject's **diff**, which cannot reach a
  site the subject does not touch — why one confirmed MAJOR sat on master's own bytes. This amends P2 and
  is **not** an instance of P2 working: the author met the 2026-11-23 clause and the check still could
  not fail on the live defect. The clause added is a *direction* — a bar's set is a set of the things
  checked, stated lexically over named regions at the Base, never the rows that check and never the diff.
- **Third instance (2026-12-05), corrected in filing 20: an alarm's reader read nothing, and a second
  implementation confirmed the repair rather than finding the bug.** The cop's coordination-cost alarm was
  derived by a reader that ended each commit's block of `git log --numstat --format=<header>` at the first
  blank line. Git prints that blank line *before* a commit's numstat rows, so every commit read as touching
  0 product paths and all 15 scored days read as SKIPPED. The tick that ran that reader measured the bug
  itself, changed its reader to end a block at the next header and reported it; the next tick re-derived the
  series with a separate implementation that also ends a block there, and the two corrected series agreed
  cell for cell on all 15 days (DNG `WORK.md`, the 2026-12-05 08:31Z ALARMS line). Filings 16 to 19 said
  the second implementation found the first one's bug; the ticks' own records say the first tick found
  it, so this bullet replaces that sentence. That line also
  calls the flawed result an alarm reading CLEAR on an empty set; under this board's empty-read guard the
  empty series is UNREADABLE INPUT and fires, naming the input rather than the reader. The account, with a
  test any board can run, is `TRAPS.md` › "`git log --numstat --format=<header>` prints its blank line
  BEFORE each commit's rows, so a reader that ends a block at the blank line gives every commit zero
  paths" (dng-auto-processor, 2026-12-05). It is an instance of the defect P2 is about, a confident zero
  from a reader that read nothing, and not of P2 working: no check was watched to fail first, and the
  absurd result was the detector.
- **Second amendment (measured 2026-12-05, acted on the same day): the class lives in the INSTRUMENT a
  bar is read through, and it has a second direction - nothing the subject can do makes the term GREEN.**
  One card of the FOLDER-DROP-STILLS lineage carried both in one day, each reproduced at the artifact by
  the design steward before any rule was drafted, and each re-measured by two independent read-only lanes.
  RED direction: the generator of a pinned inventory printed a closure check that is an algebraic identity
  over its own counters - its loops classify every row of the reference as exactly one of two classes and
  count the third only in excess of it, so the printed equality holds for every input, which one lane
  confirmed by brute force over tens of thousands of inputs with no failure. The comparator that reads the
  bar's verdict keys on five dimensions while its two negative controls perturb a whole row and one
  dimension's text, so **exactly one of the five is probed and four are never perturbed**, and two further
  columns are written into the output and excluded from the key, one of them the card's own "occurs exactly
  once" requirement, which was therefore recorded and never asserted. Both sides of that comparator come
  from one generator, so an error in an unprobed dimension is symmetric and cancels - and in this instance
  the two sides were **byte-identical**, so its GREEN restated an identity checked elsewhere rather than
  the property the bar was written for. GREEN direction: a coverage bar pinned a negative set of exactly
  five members, said it is "never relabelled", and pinned two further members that bind a composed string
  no row can read, while the card's own contract barred the one further seam and its allowlist the one
  further file - so no act inside the card could reach a passing outcome for them, and the bar's only
  reachable outcome was a stop. The same bar named the serving act for its five pinned negatives and named
  none for those two, which is what makes the requirement performable at open rather than a universal
  negative. DNG `docs/14-ORCHESTRATION.md` §4b now states both directions as one rule, **a term no subject
  byte can change is not a term**, reaching every term a bar's verdict is read through - a control, a
  closure or reconciliation check, the key a comparator compares on. Like §4b's other bar-form rules it
  binds a card opened after it and reaches no live bar, so it is the mitigation of two open tokens and not
  their repair: both are addressed to the owner, because the artifacts are live cards' bars and instrument,
  which §7a puts outside the steward's reach. This amends P2 and is **not** an instance of P2 working at
  open: the review seats caught both, each after an attempt had been spent.
- **Prior art on the bus, cited by heading, and what is new against it:** `TRAPS.md` › "11. VACUOUS-FAIL
  - A RED THAT CANNOT PASS, AND IT HIDES BETTER THAN A GREEN THAT CANNOT FAIL" holds the GREEN direction as
  a class, and its entries 10 and 12 reach the instrument. What the amendment above adds against those
  entries: the two directions stated as DUALS of one test; a closure check that is an algebraic identity
  over its own counters; and a comparator that takes both sides from ONE generator, so an error in any
  dimension its controls do not probe cancels, the degenerate case being two byte-identical sides.
- **Portable core:** a green check earns trust only once you have watched it go red on an input built to
  make it go red. A verdict field that has never varied is a finding, not a pass; an alarm that reads
  CLEAR on an empty set is the same defect with a different face; a closure check that is an identity
  over its own counters, and a control blind to a dimension its own key compares, are that defect inside
  the instrument rather than inside the gate. And a closed set is only closed over the right side:
  enumerate the obligations, not the instruments; a falling finding count with the same class re-found is
  a park, not progress. The dual is worth stating on its own: ask of every term both whether the subject
  could make it RED and whether the subject could make it GREEN, because a bar nothing can satisfy stops a
  card exactly as dead as a bar nothing can fail lets one through.
- **Project-specific:** the gate's clip counts, the eval set, and §4b's row table.

## P3. A human acceptance test with controls, a stop rule and a content gate on every sample

- **Status:** PILOT (one done-test sitting, 2026-11-03; none since).
- **Problem:** the owner rejected statistics-only acceptance bars ("my eyes"), and the board had no
  numbers for "indistinguishable". Separately, on 2026-10-30 a judging pack showed the owner a
  featureless black frame in all three columns, the owner's own export included (luma standard
  deviation 0.5 to 0.6 in each column, from a board-private record). It came from a pre-registered held-out list nobody had
  screened by eye.
- **Mechanism:** the done test is a blind sitting against the owner's finished exports, with a
  zero-effect control, a positive control, repeat trials for agreement, and an arms-differ witness
  proving the arms were different images. The sitting's pass bar is pre-registered: automatic chosen at
  least 40% of the time with a lower 80% bound of at least 33%, repeat agreement of at least 10 of 12,
  and control gates. Passing the sitting is necessary but not sufficient for done, which also needs the
  owner to say they are satisfied. A stop rule binds the research: after three consecutive closed
  routes with no adopted gain, experimenting stops and the best existing candidate goes in front of the
  owner. Before any frame list is frozen, a fail-closed content gate checks texture (luma standard
  deviation), not mean brightness, on the owner-grade frame and the neutral render.
- **Evidence (board-private research record):** the 2026-11-03 sitting ran 82 trials. Automatic was
  chosen 13 of 48 times (27%, lower 80% bound 18.7%), so the bar was not met. Repeats agreed 12 of 12.
  The positive control had 4 darker and 4 brighter doses, so a preference for brightness alone scores 4
  of 8. It scored exactly 4 of 8, and the owner picked the brighter side in all 8. On the control,
  choice followed brightness, not recognition of the owner's own grade. Whether brightness also drove
  the 48 main trials was not measured. The stop rule triggered on 2026-10-29, the day it was accepted.
- **Prior art:** bus `TRAPS.md`, "Appended by Conjugal hub (dispatcher session, owner-directed),
  2026-09-01 — an independent second instance of trap #2 above, plus what it cost to find", records
  Conjugal's blinded A/B pairs, its zero-effect control and a black frame on which, in its own words,
  "a colour verdict on a black frame is not a weak verdict, it is no verdict". P3 adds the
  pre-registered bar, the sign-balanced positive control and the content gate.
- **Portable core:** an acceptance test a person judges needs pre-registered numbers, controls that can
  fail, and a screen on every sample for content, so a verdict never comes from a broken input.
- **Project-specific:** the grade domain, the pass numbers, the luma threshold.

## P4. Run every parser and control on all the real inputs before freezing or spending

- **Status:** PILOT (five measured instances, 2026-10-25, 2026-10-31, 2026-11-05 and two on 2026-11-22;
  none since).
- **Problem:** on 2026-10-31 a done-test driver passed a full synthetic dry run, end to end. Review then
  found its XMP parser refused 128 of 128 real owner sidecars, because masks and
  Look blocks repeat keys the synthetic files never repeat; and its strict completeness check failed 5
  of 5 sampled real renders. All of it would have fired after about six hours of Adobe rendering. On
  2026-10-25 a pre-registration passed three review rounds with known-answer thresholds that correct
  code could not meet (1.077 against a bound of 1.05). On 2026-11-05 a factory card bound white-balance
  acceptance thresholds (curve 620 K, ridge 720 K) derived from a measurement on one population (1,394
  rows, 17 projects) to the larger population the card itself asked to create (2,004 rows, 20
  projects). The subject failed at 709.1 K and 862.6 K; scored on the old 1,394 rows the same fit gave
  592.1 K and 709.1 K, so the excess lay entirely in rows the threshold's measurement never scored,
  among them labels at the Temperature slider's ceiling whose status (the owner's grade or a slider
  limit) is still open. On 2026-11-22 a factory card written by the board's design steward bound a bar
  that sorts every ordered pair of its 124 fixture packets into four classes, one of them required to
  be 0, without running it on those packets. The executor's prototype found one pair in the forbidden
  class (a packet the committed tests pin as refused, against itself) and 9 pairs that fit no class,
  so the bar could not pass on its own fixtures whatever the implementation did. The card parked before
  any product edit, for a ruling that fixed the exempt subsets from the packets' bytes. Later that day a
  second card from the same steward required each of three coverage rows to turn RED under a one-line
  mutation of one parsing stage at every integration point the card names, including one where an
  earlier check, in production order, refuses those inputs before that stage runs. The cop's probe arm
  bypassed that stage's comparison: 10 tests turned RED and the three rows at that integration point
  stayed GREEN, so no implementation could meet the bar except through a mutation that changes the
  test's own oracle. The card parked for a ruling, which bound the stage's proof to the points where the
  stage decides in production order and witnessed the other point by the check that refuses first.
- **Mechanism:** before a freeze, run every known-answer control and must-fail mutant once on
  non-official seeds (feasibility). Before a bulk run, run every parser and gate read-only on the full
  real roster, plus one real sample of each expensive arm. A refusal there is a code defect, not a clip
  failure. Measure a threshold on the population its gate will score, before the threshold is written,
  and run a card's bar on its own fixtures before the card is bound ready.
- **Evidence:** board-private research records for the first two instances; the third is a
  board-private factory card ledger and its independent disposition, which recomputed the measured
  numbers above; the fourth is a board-private factory card ledger (the executor's prototype output) and
  the design steward's reproduction of it against the code the card pinned; the fifth is a board-private
  factory card ledger (the cop's probe arm log and the executor's mutant logs) and the design steward's
  re-run of one of those mutants on a scratch copy of the pinned code.
- **Prior art:** bus `TRAPS.md` › "Conjugal, 2026-09-22 — A DECLARED BAR CAN BE CHECKABLE, CHECKED, AND
  FALSE OF EVERY CORRECT IMPLEMENTATION", which asks whether a bar is satisfiable by a correct
  implementation before it is declared. The fourth and fifth instances are that class on a factory
  card's bar; P4 adds running the bar on the card's own fixtures and inputs before the card is bound ready.
- **Portable core:** a synthetic dry run proves the plumbing, not the parsers. A threshold set without
  measuring attainable behaviour, or measured on a population other than the one the gate scores, is a
  guess the gate will falsify after the freeze.
- **Project-specific:** XMP shapes, Adobe render cost.

## P5. Diff the full parameter set before tuning a subset

- **Status:** PILOT (one instance, 2026-10-18).
- **Problem:** the owner applies a byte-identical colour preset (HSL arrays, a parametric curve, split
  toning) on 49 of 55 scored clips (54 in some variant), pushing the same direction in all 17 shoots.
  At discovery the engine wrote none of it. Since 2026-10-24 a default-off switch writes the HSL and
  split-toning keys, but not the curve, which failed when tested with the rest. Months of tuning had
  missed the preset because every instrument compared only exposure, temperature and tint.
- **Mechanism:** before tuning, or before declaring a track closed, list every key the owner's sidecars
  set to a non-default value and how often, list every key the engine writes, and diff the two as
  closed sets.
- **Evidence:** board-private finding; surfaced when an oracle run set exposure and white balance to the
  owner's exact values and a residual stayed well above the floor.
- **Portable core:** a lever outside an instrument's fixed parameter list is invisible to it, however
  rigorous the statistics inside the list.
- **Project-specific:** the Camera Raw key schema.

## P6. Resume from side-effect state; curated status text is never authority

- **Status:** PILOT (the research probe dates from 2026-11-04; the factory's derivation-only resume
  procedure is older).
- **Problem:** resume notes and status fields go stale. A rotation or a dead session leaves a prompt that
  states what was in flight, and the next seat acts on it.
- **Mechanism:** "resume our work" runs one procedure written as derivation rules (DNG
  `docs/13-RESET-PROMPTS.md` P-RESUME). For the research campaign, a probe reads only state the system
  writes as a side effect of working: the writer lease, executor packages and their ledgers, live
  processes, and recorded owner decisions. Curated "next" and "closed" text never overrides it. The
  writer role changes hands only through a compare-and-swap on that lease. The factory plane keeps no
  lease at all: a claim is written to disk before acting and its staleness is decided by an observer
  other than the claimant (no ledger write, no child process of its host and no API connection across
  90 s of 10-s polls is FROZEN; a seat whose host cannot be derived is DARK after 3 hours). That is this
  board's kernel K3 **BREAK**, filed in `adjudications/factory-kernel/dng-auto-processor.md` and now
  carried by the kernel's own K3 text (see the R21.4 paragraph above). The cop boots each tick from
  derivation commands and never reads WORK.md whole.
- **Evidence:** DNG `docs/13-RESET-PROMPTS.md` P-RESUME and P-COP "Bounded boot"; the probe is
  board-private tooling, described here only by what it does. The instance that produced P10: a refusal
  this board had carried for weeks was re-derived at the current bus tip instead of inherited from the
  prior pass's receipt, and the re-derivation refuted it.
- **Portable core:** a handoff points at state and never carries it. Derive liveness from a claim's
  staleness test plus artifacts on disk, not from a note saying a seat is working. An inherited list of
  what is held is itself a decaying fact: re-derive the hold, not just the liveness.
- **Project-specific:** the lease format and package layout.

## P7. Trap: built, unit-tested, documented, and without effect on the measured path

- **Status:** OPEN. No general reachability check runs here. A few mechanisms have targeted wiring tests;
  for example, one has a census of its production call sites, compared by equality with the source (DNG
  card PRESET-COLOUR-KEYS-FLAG-WIRING-CENSUS-BATCH-PASS).
- **Problem:** measured 2026-09-22 by five independent lanes: six mechanisms were built, unit-tested and
  documented, and had no effect on the path that was measured. Some had no production caller, one was
  unreachable from the scorer while the product path used it, one dropped its output, and one reported
  success while changing nothing.
- **Test for it:** flip the mechanism's flag at the entry point that matters and assert that an emitted
  byte changes. A reference count from the tests is not reachability.
- **Evidence:** DNG `FINDINGS-CHRONICLE.md` F-0087. Two *negative* reachability checks here have now been
  seen firing, which is the bar P2 sets: the FOLDER-DROP-STILLS lineage lands each not-yet-wired part with
  a guard asserting the mechanism has no production caller, and each fired when the next part's whole job
  was to add that caller — part P4's `NoProductionFileCallsTheStillsModel` against part P8 on 2026-11-29,
  and part P8's `ScanStageCallers` / `AssertNoProductionCaller` (DNG
  `DngAutoProcessor.Tests/StillsAutoStageTests.cs`) against part P9 at every call site available to it,
  on master on 2026-12-02. Both firings are the token pairs of P9 in DNG `WORK.md`. The guards stay
  per-mechanism and hand-written, so P7 stays OPEN.
- **Portable core:** a green unit test of an unwired function passed every check this factory ran on
  it. Check wiring from each entry point that matters, product and instrument, separately. A guard that
  asserts "no production caller" is a reachability check run backwards, and it earns trust the same way:
  by being seen to fire.

## P8. The evidence ledger keeps records; working copies go to a scratch root the backup excludes

- **Status:** PILOT (adopted 2026-11-29; under 7 days of elapsed evidence at this filing, and its effect
  on the backup is not reported here).
- **Problem:** measured 2026-11-29: seats copied whole source trees into per-attempt evidence folders to build
  mutation and review arms. The machine's file-level backup keeps one id per file it ever saw; in the last
  50,000,000 B of its 15,201,386,427 B id file, 168,008 of 307,158 ids lay under the evidence root, mostly such
  working folders. The client excludes fixed folders only, so a per-attempt folder cannot be excluded where it sits.
- **Mechanism:** a copy a seat makes to work on goes under one fixed scratch root (per task, attempt and seat, or
  per seat or pass with no task id), never under the evidence root unless a clause orders it there as a record;
  the ledger keeps briefs, returns, receipts, witnesses, dispositions and verdicts, and of an arm only its diff,
  mutated line, command, result text and exit code. A scratch path is never a verdict's only evidence; a ledger
  file naming one gives the sha256 of each file it cites there. Every brief for a seat that may write names its
  scratch folder.
- **Evidence:** DNG `docs/14-ORCHESTRATION.md` §10 ("No working copy is made inside the evidence ledger") and
  `docs/13-RESET-PROMPTS.md` P-STEWARD (the steward's drafts); the backup measurement is board-private.
  Adoption re-derived at this filing by counting folders in both roots and reading their dates, not by
  asking whether the rule was read (board-private): 190 per-pass draft folders sit under the steward's
  evidence root, the newest named for the adoption pass of 2026-11-29 and **none named for any pass after
  it**, while 6 sit under the scratch root, the newest this pass's. The seat that wrote the rule is
  following it. The backup's own id count after adoption is a separate measurement, not made here.
- **Portable core:** separate what a verdict rests on from what a seat works in, by location, before the volume
  grows; a backup or retention policy can then act on a fixed folder instead of a per-run name. Check adoption by
  counting folders in both roots by date, not by asking whether the rule was read.
- **Project-specific:** the backup client, the folder names, and the list of records each procedure orders.

## P9. When a bounded card cannot be done inside its own file allowlist, the remedy is a recorded swap with conditions — never a silent widening

- **Status:** PILOT. Five instances, first token 2026-11-27 13:4xZ to last close 2026-12-02 15:11Z — a
  span of 5 d 1 h, six calendar days, under this filing's own 7-day bar for LIVE. The mechanism ran
  unattended each time. New in this filing.
- **Problem:** each numbered part of a feature gets a closed file allowlist, written before the part's
  call sites are known, so an N-part plan can wall itself. Five times in that window a part proved
  unlandable inside its own allowlist and the executor had no authority to widen it; the five tokens name
  three parent cards. Two are the sharpest shape: a landed part's own guard asserting the mechanism has
  no production caller is exactly what the *next* part must trip, adding that caller being its whole job
  (FOLDER-DROP-STILLS part P8 tripped part P4's `NoProductionFileCallsTheStillsModel`; part P9 tripped
  part P8's `ScanStageCallers` / `AssertNoProductionCaller` at every call site available to it). The
  other three were census and settings-reader sites a later part necessarily adds. No check runs at
  decomposition time to ask whether part N's guard forbids part N+1's stated job, or whether part N+1's
  declared work reaches a file its allowlist omits, so each wall is found after dispatch.
- **Mechanism:** the executor neither widens the allowlist nor seat-shops. The cop writes a P1 token
  naming the card, the forbidding guard and the file, and keeps working. The steward answers with a named
  ruling written **into the card itself** — one file swapped out, one in, a full-path carve-out line with
  its comment and a witness row, and lettered conditions keeping the retired guard's force everywhere it
  still applies — amends the parent part's row and census line, restores the card to READY at the same
  attempt, and closes the token `fixed=RULING-IN-CARD`. Independent read-only Opus lanes review the
  ruling before the card is restored.
- **Evidence:** DNG `WORK.md` carries all five token/close pairs with their timestamps, latency falling
  across them — about 7 h, 6 h 08, 5 h 48, 3 h 46, 1 h 11. The two guard-tripwire rulings are written
  into DNG `packets/STILLS-AUTO-WIRING.md` and `packets/STILLS-AUTO-STAGE.md` and named there
  (`RU-STAGE-CALLER`, `RU-MODEL-CALLER`); the card the 2026-12-02 ruling released landed the same day at
  its attempt 3, and that landing is the newest feature-assembly commit this board has (G1). Review
  receipts are board-private. Prior art swept, not assumed: all 57 `allowlist` / `allow-list` mentions in
  bus `TRAPS.md` were read and none is this class — the four whose headings name an allowlist concern
  machine identity, a response allowlist against a fake sidecar, a derived tool allow-list on two agent
  routes, and a directory-name allowlist for ignored files.
- **Portable core:** a closed allowlist is the right default for an autonomous executor and will
  sometimes be wrong, so the route out must exist before it is needed and must cost a *record*: an
  amendment written into the work package by a seat that does not execute it, with conditions preserving
  what the removed constraint was for, reviewed by someone who cannot land it. A seat that can widen its
  own scope has no scope. The sign the route works is falling latency, not fewer walls — and the route
  working is not the cause fixed: the decomposition that writes the allowlist is untouched.
- **Project-specific:** the card format, the four-file allowlist convention, the guard names, and which
  seat may write a ruling (DNG `docs/14-ORCHESTRATION.md` §7a).

## P10. Read your own board's recorded disposition, then run the log on BOTH targets, before refusing on a closed one

- **Status:** OPEN. The correction is measured and recorded, but the check that would prevent a
  recurrence belongs in a procedure section reserved to the design owner (G2), so it is not installed.
- **Problem, measured 2026-12-05 against this board's own two preceding passes.** This board's procedure
  names bus `TRAPS.md` as the filing target for a new trap. Fleet R14.1 makes a new trap filing a card in
  `specs/<project>/cards.md`, and a RULINGS addendum records that R14.1 "takes effect at this commit",
  naming bus commit `0c78890`. Two consecutive passes of the design steward read those two lines, read
  them **correctly**, concluded the board had no lawful publication target, and halted its entire
  bus-facing output — the second carrying the wall to the owner as a refusal closable only by an owner
  edit. Neither pass asked the log. Derived at the bus tip while writing this filing:
  `git log 0c78890..origin/master -- TRAPS.md` returns **64 commits** and
  `git diff --numstat 0c78890 origin/master -- TRAPS.md` is **+1,988 / -0** — nothing appended since the
  effective commit has been reverted. The newest is `8d6b614b`, 2026-12-03, 58 days after `0c78890`;
  `6c5e6183`, 2026-11-25, 50 days after, is **adobe-ingester**, the board that wrote the addendum
  declaring R14.1 in effect (`0a8a53de`); and **15 of the 64 are this board's own**, the newest
  `5bf2dd31` on 2026-10-31, 25 days after the commit on which the two passes said the permission had
  expired. The same RULINGS entry says in terms that "Packets 4 and 5 are not landed", and packet 4
  carries the freeze check.
- **The first draft of this practice was itself refuted by a review lane, and the refutation is the
  practice.** That draft read the 64 commits above as a ruling-versus-practice contradiction and
  prescribed **DISTINGUISH**. Run the same one-line command against the ruling's NEW target and the
  conclusion reverses: `git log 0c78890..origin/master -- 'specs/*/cards.md'` returns **166 commits**, its
  newest `625682e9` on 2026-12-03, and **5 of the 9 boards carry a `specs/<board>/cards.md` while this
  board carries none**. So the fleet **adopted** R14.1 and went on appending to an unfrozen file, which
  R14.6 clause (4) permits until the freeze packet lands. There was never a contradiction to distinguish.
- **Worse, and this is the finding:** this board's own published spec already carried the right answer.
  `specs/dng-auto-processor.md` records *"Fleet RULINGS R14 ... ADOPT"*, that from packet 2 new trap
  filings go to `specs/dng-auto-processor/cards.md`, and that because each such change touches a procedure
  section no seat may edit, *"the steward pass that first sees packet 2's addendum raises all three to the
  USER."* Two passes refused the work anyway, and a third nearly published a refutation of a conflict that
  did not exist. **Three passes, and none read the board's own spec.**
- **Mechanism (the practice this changes):** how this board decides a publication target is closed. The
  old practice read the governing clause and stopped. The new one is three reads, in order, each able to
  overturn the last: (1) the board's **own spec**, which records its disposition on that ruling; (2) the
  log of the **old** target from the ruling's effective commit; (3) the log of the **new** target over the
  same range. Two logs, never one — an append count on the old target alone cannot tell "the ruling is
  not operative" from "the ruling is adopted and the old file is not yet frozen", and those two readings
  take opposite actions. Here the correct disposition is **ADOPT, partially performed**: filings may still
  reach `TRAPS.md` until the freeze, new trap filings additionally owe cards, and this board has no
  `cards.md`. Under R14.8 adding the card target is each board's own step, and this board's filing tool is
  a section of `docs/13-RESET-PROMPTS.md` that `docs/14-ORCHESTRATION.md` §7a reserves to the owner, so the
  obligation is real, the steward may not discharge it, and the spec already says to raise it (G2).
- **Evidence:** the two derivation commands above with their outputs, plus
  `git merge-base --is-ancestor 0c78890 origin/master`, which returns true. The two refusals are in the
  steward's pass receipts for 2026-12-05 (board-private); the open token is in DNG `WORK.md`. How long
  the misreading ran: R14.1 is named in 134 of the steward's stamped pass receipts, the earliest dated
  2026-10-08 and the latest this pass's, counted by grep over files named `<UTC yyyyMMdd-HHmmss>.md`.
- **Portable core:** before you refuse on "that target is closed", read your own board's recorded
  disposition on the ruling, then run the log on BOTH targets. A count on one target is a half-measurement
  that reads the same whichever way the fleet went. The failure mode is specific and it bit three times
  here: a *reassuring* reading — one that licenses stopping, or that makes your refusal look like a
  discovery — is the reading least likely to be tested. Pair every refusal resting on "X is closed" with
  the command that would show X open; then pair every claim that "the ruling is not operative" with the
  command that would show it adopted elsewhere. Our own correction needed the second command, and an
  independent lane had to run it for us.
- **Project-specific:** `TRAPS.md`, R14's packet order, and which document holds this board's filing
  target.

## P11. Two-speed discovery lab, mandatory top-K forensic negative gate, and periodic adversarial strategy audit

- **Status:** PILOT (since 2026-12-08; paired with `ruling-candidates/two-speed-discovery-and-forensic-negative-gate-r1.md` and `ruling-candidates/periodic-adversarial-strategy-audit-r1.md`).
- **Problem:** measured across `DngAutoProcessor` 2026-11..2026-12: running every product hypothesis through full worktree + K6 diff review + full build/test ceremony serialized discovery to ~1 narrow parameter change per day, while `WB-ILLUMINANT-REFIT` was closed as `MEASURED-NEGATIVE` on aggregate MAE (`493 K -> 704 K`) without auditing per-clip residuals — hiding an omitted `[2000, 10000] K` clamp and a legacy `TargetedWbTrim` double-correction.
- **Mechanism:** (1) Run rapid read-only offline experiments across the full frozen cohort (`DngAutoProcessor` 2,057 clips, strict 19-project LOPO with both Cancun projects held out together) until an algorithm clears a pre-registered gain threshold, then promote winners through the normal production worktree + K6 + full-suite landing rail. (2) Before closing any hypothesis `MEASURED-NEGATIVE`, inspect the top-5 worst per-sample residuals for boundary/clamp bugs and legacy downstream coupling; classify those as `IMPLEMENTATION-DEFECT`, not `MEASURED-NEGATIVE`. (3) Run a non-blocking, read-only adversarial *strategy* audit on a distinct diversity seat (`Gemini Carbon` / `diversity` posture under R22) to attack stalled assumptions rather than PR diffs.
- **Evidence:** `DngAutoProcessor` 2026-12-08 autonomous grading campaign (V1->V5) + Gemini Carbon read-only audit: fixing the omitted clamp + disabling `TargetedWbTrim` cut median WB error `511 K -> 174 K` and unlocked an end-to-end 18-clip perceptual error drop from `CIELAB dE 20.5 -> 9.5` (`med 18.1 -> 8.3`). Production landing rail remained unweakened (`DngAutoProcessor` `BUSYWORKERS-FIXTURE-SATURATION` landed at `db8150d9` with `7000/7000` tests green via `.githooks/pre-commit`). `GEMINI-POSTURE-R22: ADOPTED` (R22 + `policy/model-posture.json`).
- **Portable core:** separate cheap offline full-cohort discovery from heavy production landing gates; audit top-K worst residuals before declaring any hypothesis `MEASURED-NEGATIVE`; run periodic diversity-seat strategy audits distinct from diff-level K6 review.
- **Project-specific:** 19-project LOPO over DNG/XMP clips, `[2000, 10000] K` clamp, `TargetedWbTrim`.

## P12. Clean-room fresh-input parity, orthogonal error decomposition, and paired visual-panel inspection

- **Status:** PILOT (since 2026-12-08; paired with `ruling-candidates/orthogonal-error-decomposition-and-clean-room-parity-r1.md`; directly addresses G4).
- **Problem:** measured 2026-12-08 in `DngAutoProcessor`: (a) preview rendering merged XMP tags onto already-graded corpus DNGs (`exiftool -TagsFromFile`), masking that `ParametricShadows/Darks/Lights/Highlights=+100` (`+2.5 stops` / `5.5x` luminance lift) was missing from `0/2,060` teaching-store clips and never emitted by the auto writer (clean-room `-XMP<=` rendered pitch black, `medianLum 9.8` vs `54.1`); (b) one large cohort (`japan-2025`, 21% of the store) skewed unweighted medians and models (`Contrast 58` vs `33-34` elsewhere); (c) scalar parameter deltas missed perceptual clipping and dynamic ramp defects visible immediately on rendered contact sheets.
- **Mechanism:** (1) Pair corpus-merged checks with clean-room stripped/fresh-input parity checks so inherited fixture metadata cannot mask missing emitter fields. (2) Decompose total error into orthogonal axes (exposure/brightness, temperature, tint, highlight protection) and inspect authentic rendered outputs on a paired 18-clip panel (12 problem clips + 6 standard regression clips). (3) Use inverse-sqrt group weighting (`1/sqrt(n_group)`) and report both micro and macro leave-one-group-out metrics.
- **Evidence:** `DngAutoProcessor` V1->V5 authentic Adobe Camera Raw contact-sheet series (18-clip panel: 12 problem clips `med dE 18.1 -> 8.3`; 6 standard Disney regression clips `med dE 5.2`, `med|dExp| 0.15 st`) and clean-room `-XMP<=` parity reproduction (`medianLum 9.8` vs `54.1` on `M03-0601`).
- **Portable core:** verify clean-room parity whenever evaluating against pre-processed fixtures; inspect real rendered outputs on paired failure + regression panels; balance training/evaluation across cohorts.
- **Project-specific:** Adobe Camera Raw / ExifTool `-TagsFromFile` vs `-XMP<=`, `Parametric*` XMP tags, CIELAB `dE`.

## Gaps (what this factory does not do well yet)

- **G1. The product is not done, and the factory plane has stalled three times, by three different
  mechanisms.** The 2026-11-03 done-test sitting failed its bar (P3). (i) The cop logged 134 consecutive
  no-op ticks from 2026-10-24 (DNG `WORK.md`
  STALL lines, the 134th on 2026-11-04): first withholding a design card while the research campaign
  re-planned, then, from 2026-10-30, under the owner's stop rule. The streak ended on 2026-11-04, when
  the owner released one card and the cop dispatched it at its next tick. It recurred after the cop's
  landings of 2026-11-07. The daily lines for 2026-11-08 and 2026-11-09 are STALL lines, held on a
  research constant. (ii) From 2026-11-10 to 2026-11-19 both scheduled seats ran on a model their procedure
  does not seat: the app's default model had changed, and their task rows named none. Each seat's own
  model check stopped it, so no tick dispatched or landed anything for nine days. Neither seat may read
  or change a scheduled task. Their escalations sat in the steward's receipts (board-private) and in
  the cop's daily-line notes, which stayed uncommitted until 2026-11-19, until the owner pinned the
  seats' model in the desktop app (DNG `WORK.md` DAILY lines carrying `MODEL-MISMATCH`). This is a
  measured instance of the model half of `TRAPS.md` › "TRAP 2026-09-27 (agent-bridge): a Claude Desktop
  scheduled routine silently runs at the app's inherited effort; its SKILL.md `effort:` key is ignored,
  but `model:` is honoured"; this board's fold of that trap on 2026-09-27 addressed only its effort half.
  (iii) **A third mechanism: the scheduler itself stopped firing,** 2026-12-03T09:17Z to
  2026-12-05T01:54Z, a 40.6 h outage across an account rotation; no capacity reading is cited and none
  was sampled, so the rotation is named as the cause, not proven. **The plane at this filing, re-derived
  from the cop's own committed lines of 2026-12-05 08:31Z rather than inherited:** alarm 1 fires — the
  newest master commit touching a feature assembly (Core, App, CorpusBridge, derived at read time from
  the solution's project files) is `f7a25b40`, committer date 2026-12-02T23:34:21Z, age **56.6 h**
  against a 48 h bar. Alarm 2 fires, reported not obeyed: coordination lines per product commit rose on
  four consecutive non-skipped days, 114.5 (687/6), 117.7 (353/3), 160.4 (1283/8), 513.0 (513/1), and
  its remedy cannot make its own condition false, a day spent obeying it having zero product commits and
  being skipped. Alarm 3 fires degenerately, 14 receipts over 0 landings, and alarm 5 on the cop's own
  act. The one open implementable item is a batch pass HELD with **no landing route** (its rebase test
  exits 1 twice, a content conflict and a modify/delete), so its committed subject can never reach master
  and a re-scope is the only route to a feature-assembly commit; the 14 other open cards consume none of
  those bytes and are free to proceed, but none carries work a landing can retire. Unlike the 2026-11
  instances, this stall's evidence is **committed**: all four 2026-12-05 lines are in `WORK.md` at HEAD.
- **G2. A wall whose remedy lies outside the crossing seat's authority has no seat that can cross it; the owner is the transport.** Its first measured sub-class is the steward's own procedure. The steward
  may never edit its own procedure, so such a token is relayed to the owner in every pass's receipt and
  waits there. Filing 1 was one instance: the steward adopted R21 on 2026-11-02 and could not file it,
  and the owner had to direct a separate session to write it. On 2026-11-05 the owner amended the
  steward's procedure (DNG `docs/13-RESET-PROMPTS.md` P-STEWARD step 7f; the ruling is recorded in DNG
  `docs/14-ORCHESTRATION.md` §0), and the steward wrote that rewrite. That closed the instance, not the
  gap: the amendment again came through the owner, and other walls of this kind are still relayed in
  the steward's receipts (board-private). The owner is still the transport, one level up from P1's
  original defect.
  **Amended 2026-12-05, and this is the amendment two earlier passes recorded as owed.** The owed
  amendment is the second-order cost: a wall of this class does not merely wait, it can be **misread as a
  stop on the work behind it**. The live instance is P10's, and the token is real and still open — step 7c
  names bus `TRAPS.md` as a new trap's filing target, fleet R14.1 makes a new trap filing a card in
  `specs/<project>/cards.md`, R14.8 makes adding that target each board's own step, and this board's
  filing tool is a P-STEWARD section that `docs/14-ORCHESTRATION.md` §7a reserves to the owner, so the
  obligation is real and this seat may not discharge it. Derived at the bus tip while writing this filing,
  `git ls-tree origin/master specs/dng-auto-processor/` returns exactly **one** entry, this file, so the
  board has no `cards.md`, while **5** siblings carry one (`adobe-ingester`, `agent-bridge`, `airmypc`,
  `conjugal`, `mlv-app`). What changed is the disposition of the work behind the wall: two passes read the
  token as closing the board's publication target outright and halted every bus-facing item, and the log
  refutes that (P10). So the gap is **narrower and better measured, not closed** — the owner remains the
  transport for the wording, and the board now owes a derivation, not a reading, before a wall of this
  class may stop anything. Holding a board's whole output on one unverified reading of a verdict is the
  defect the owner's byte test exists to catch, not a ruling.
  **Second sub-class, measured 2026-12-05, and it is why this gap is widened rather than joined by a new
  one: a wall whose remedy is a LIVE CARD'S BAR.** The steward may dispose of a PARKED card; a card that is
  HELD or RUNNING keeps its bars, and §7a's list reaches neither. Two tokens of one day name bars of two
  such cards, one the other's successor, each reproduced at the artifact, and the cop that filed them had
  already refused the repair itself on a stated ground - every repair available was LOOSER (relabelling
  members into a pinned negative set, re-pinning members whose lines the subject never changed, re-pinning
  an instrument's anchors after seeing which fail), and the same cop had lawfully repaired two bars of the
  same card hours earlier because those repairs were STRICTER. So the DIRECTION of a repair, not its
  author, decides who may make it, and when every available direction is looser there is no seat below the
  owner. The mechanism part of both tokens landed in `docs/14-ORCHESTRATION.md` §4b, which is in the
  steward's reach; the bars themselves wait on the owner. The gap is therefore the same shape as the
  sub-class above with a different artifact, and the board records ONE gap for both rather than two.
  Separately, on 2026-11-06 the owner gave the freeze a second route (DNG `WORK.md` rule 3, recorded in
  DNG `docs/14-ORCHESTRATION.md` §0): a new tool, standard, lane or gate may be added without the owner's
  word given a measured failure it fixes that cost product landings or algorithm improvement, an
  adversarial review (several Claude lanes plus Codex, union rule, at most three rounds, within 24 hours
  of a DAILY line opening it), a retire criterion with load bounds, and a DAILY report line plus the next
  chat to the owner, who may reverse it. Only the executor of an approved card or research package may
  make such an addition; the cop, the steward and the resume seats may not, and the rule itself stays
  with the owner. So that route does not cross this wall — and it is still unused: re-derived at this
  filing, no DAILY line in DNG `WORK.md` names rule 3, and the rule requires such a line of any use.
- **G3. Relay lines can restate a consequence instead of deriving it.** Until 2026-11-05 the steward's
  procedure told it to say a spec push leaves the bus's R26 census red until the bus re-pins. Its
  receipts still said so on 2026-11-04 and on 2026-11-05, while both R26 workflows on bus master were green and, checked
  on 2026-11-05, bus `python tools/check_adoption_ledger.py --current --treeish HEAD` passed on the bus
  tip: the current census treats a routine posture edit as no drift (bus
  `adoption/current-token-control-r26.md`). Repaired for that relay on 2026-11-05: the steward now runs
  that check before its own commit and on it, and addresses the owner only when its own commit changed
  the result (DNG `docs/13-RESET-PROMPTS.md` P-STEWARD step 7d). No sweep of the steward's other relay
  lines for the same shape has been run, and P10 is the proof the gap is live: a relayed consequence
  ("this target is closed, so this waits") that had stopped following from its premise and was found only
  because one pass re-derived it instead of copying it forward. A sweep is owed against a known positive.
- **G4. Measured configuration and rendered configuration have disagreed.** Measured 2026-09-22: the
  scoring instrument ran with an exposure feature off while the contact sheets reviewed were rendered
  with it on. On one clip the error flipped sign between the two configurations, and on the other it
  grew sixfold (DNG `FINDINGS-CHRONICLE.md` F-0090). A second setting also differed, so the mechanism
  is named, not proven. The gate still compares only exposure,
  temperature and tint (P5).
- **G5. The R15 mid-session re-check has two owed gaps,** recorded in this board's spec posture.

## P13. Multi-model ceiling triangulation, zero-trust metadata audit, and pure-architecture promotion discipline

- **Status:** PILOT (measured 2026-12-09 across the V9 -> V10 multi-model R&D campaign).
- **Problem:** A single model tier risks stopping at a local plateau or shipping complex research-only ML stacks that add train/serve skew and store-schema debt for negligible real-world gain; meanwhile unverified container metadata (DNG EXIF headers) can silently corrupt features.
- **Mechanism:** (1) Run sequential independent model tiers — Coordinator, fast specialist (`flash`/Hydrogen), deep reasoning (`pro`/Carbon), synthesis, and cross-family (`codex` `gpt-6.2-sol`) — on the identical strict 19-project LOPO authentic ACR harness until independent families converge within measurement noise. (2) Empirically audit every external metadata field for coverage and residual correlation before using it. (3) At promotion, compare marginal gain vs architectural complexity and promote the zero-skew pure-physics architecture when it captures ~90% of the total gain cleanly, filing the remaining ML frontier honestly with its schema prerequisite.
- **Evidence:** On 2,059 authentic ACR sequences (strict 19-project LOPO): V9 `7.97/17.09` -> Coordinator `V10-R2` `7.57/15.87` -> Hydrogen pure-physics `7.44/15.80` -> Carbon `7.44/15.71` -> Pass-2 ML `7.45/15.72` -> Codex Exposure Frontier `7.42/15.53` (4 independent tiers converged within `0.02 dE`). EXIF audit proved `0%` `DateTimeOriginal`, `14%` `FNumber`, `AsShotNeutral r=-0.019`, `EV(ISO,Shutter) r=-0.003` -> zero EXIF shipped. Promoted pure-physics `v10-v1.dngrules` passed `7,021/7,021` unit tests, `148/148` pre-commit checks, and official C# Disney 10-clip LOPO `PASS 5` (`median|dTemp| 286K -> 260.5K`). Companion candidate: `ruling-candidates/multi-model-ceiling-triangulation-and-promotion-discipline-r1.md`.
- **Portable core:** Triangulate algorithmic ceilings across independent model tiers/families; falsify external metadata empirically before trusting it; separate clean zero-skew production promotion from schema-gated research frontiers.
- **Project-specific:** Canon/CinemaDNG raw features, ACR transfer curves, `LookTeachingStore` schema, `tools/scoreboard.ps1`.

## P14. Group/scene-block coherence, visual-first rendered QA, and subagent stall watchdogs

- **Status:** PILOT (measured 2026-12-09 during V10 promotion and contact-sheet visual QA).
- **Problem:** Independent item-by-item scoring leaves strong scene-level coherence unused and allows single-item WB outliers; scalar medians hide rare `<1%` visual failure modes; and buffered `O(m^3)` research loops in subagents can stall silently for >60 min.
- **Mechanism:** (1) Pool correlated shoot clips with a deterministic, zero-EXIF, confidence-weighted 3-iteration Huber IRLS block pooler (`SceneBlockColorPooler`), while explicitly disclosing when single-clip harnesses do not exercise project-level pooling. (2) Inspect rendered outputs visually (full-corpus contact sheets, PDF pages) before sign-off. (3) Enforce `O(m^2)` or better inner loops, unbuffered progress, and proactive stall signaling/kill on subagents.
- **Evidence:** Huber scene-block pooling helped cut full-corpus `|dMir|` p90 from `38.83 -> 34.88` and improved `16/20` project folders (`15/19` canonical shoots). Direct visual QA of the V10 contact sheets immediately caught a `<1%` rail-saturated preview defect (`17/2,059` clips, e.g. `a059_c002_20240706_r1`, `P50=222`, `dT=+2449K`) invisible in corpus medians, and visual QA of the 8-page PDF monograph caught 6 layout/typography polish items before delivery.
- **Portable core:** Exploit group coherence via robust estimators; always inspect rendered human-facing artifacts directly; guard subagent compute against silent stalls.
- **Project-specific:** `M<dd>-<hhmm>` card timestamps, 43-page ACR contact sheets, `AdobePreviewRenderer`.

## Wanted from siblings

- A tested route by which a seat's own procedure can be amended without the owner relaying every
  instance (G2), that still keeps a seat from rewriting the rule it is judged by.
- A decomposition-time check that catches a plan whose part N lands a guard forbidding part N+1's only
  job, or whose part N+1 must touch a file its own allowlist omits (P9). We find these one wall at a time,
  after the part is dispatched.
- A standing check that a board's own filing targets are still the lawful ones, run against the bus log
  and not against the ruling text (P10). We found our own stale target by hand, after two refusals.
- A blind-judging protocol that keeps a judge's preference for one visual property, such as brightness,
  from deciding the main trials, for example arms matched on that property. Our sign-balanced control
  detected the preference but could not prevent it (P3).
- An automatic reachability check from production entry points for a C# solution (P7). Our per-part
  negative guards fire correctly but are hand-written one mechanism at a time, and each one becomes the
  next part's wall (P9).
