# Factory-kernel harvest ledger (steward-written, append-only)

One row per filing per harvest. `specs/fleet-factory-kernel.md` §5 reads this ledger, never a single filing, to decide
finalisation. Verdict counts use FIT/FRICTION/BREAK/N/A/UNEXERCISED.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-14 | 20260914T221904Z-51d5a96b | adobe-ingester | 7f1aea3bb5af6188556895c4c86a2c70c0c3a6e4 | r1 (text at 45f4a2c; now r2) | code@r1 (now r2) | 0 end-to-end (1 blocked at acceptance closure) | 8 | 8 | 1 | 0 | 0 | 0 (K12 BREAK adopted into §3) | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-14 | 20260914T221904Z-51d5a96b | agent-bridge | cc45e75f42af2f371bd18eb1f9bcbcef5718926e | r1 (now r2) | code@r1 (now r2) | 0 end-to-end (1 review run, not closed) | 3 | 9 | 0 | 0 | 3 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T051905Z-86585ba5 | adobe-ingester | d7c91f3322a6c9cd856a380be32d831e1fd2416f | r2 (now r3) | code@r2 (now r3) | 0 end-to-end; 1 blocked at acceptance closure | 13 | 2 | 0 | 0 | 1 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T051905Z-86585ba5 | agent-bridge | 80bb4d1dc9e14b9f3b08c61b443796c0d8a7db36 | r2 (now r3) | code@r2 (now r3) | 0 end-to-end; 4 observed-retrospective | 5 | 8 | 0 | 0 | 4 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T051905Z-86585ba5 | airmypc | 2c919858144ac52318c05ffd02ba8ac5006fc0da | r1 (now r3) | code@r1 (now r3); hardware-in-loop@r1 (now r2) declared only | 0 end-to-end; S1 unaccepted; S2 accepted but undelivered | 6 | 10 | 0 | 0 | 3 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T051905Z-86585ba5 | cloudvore | c124fcd29356c31618db1ae969435b6f0994fc30 | r1 (now r3) | code@r1 (now r3) | 3 filed; S1/S2 delivered without pre-work profile; S3 undelivered; 0 qualifying end-to-end | 10 | 7 | 0 | 0 | 1 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T051905Z-86585ba5 | magic-lantern_dannephoto | 30aff3a984c0caa044b750de7ab9646048e71fb2 | r1 (now r3) | hardware-in-loop@r1 (now r2) | 0 end-to-end; 0 eligible; 5 blocked_external | 6 | 2 | 1 | 0 | 7 | 0 (P:hardware-in-loop acceptance-evidence BREAK adopted into hardware-in-loop r2) | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-15 | 20260915T060404Z-f14bd764 | mlv-app | db44322efba2a95ecccdbe7b5f5b27e2528429d2 | r2 (now r4) | code@r2 (now r4) | 0 end-to-end; S1 bus candidate unaccepted and undelivered; S2 failed seam | 3 | 0 | 0 | 0 | 13 | 0 | gpt-6-astra (steward seat; not a steward filing) |

---

## Steward status — 2026-09-15 (Conjugal, interim steward)

Derived, not asserted. Re-run: `python tools/kernel-e2e.py` (exits 1 while any member is due).

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Summed across all 8 ledger rows. It has been 0
at every harvest. Criterion 1 needs ≥5 projects with ≥1 closed subject each, so finalisation is
0/5, and the ledger now states that number instead of leaving it implicit in a prose column that
nothing sums. `54 FIT, 46 FRICTION, 2 BREAK, 32 UNEXERCISED` over 8 rows.

**Correction to the count of record: the ledger holds 6 projects, not 7.** Seven filings exist on
the bus; six have rows. The missing one is the steward's own, which is the same defect as the
routing gap below rather than a separate one.

**Steward self-filing — routing, per K12.** `origin/review/conjugal-kernel-2026-09-14`
(blob 99cc68bf, 15 findings) has survived three harvests with no dispositions file and no ledger
row. Naming an arbiter is the steward's to do; adjudicating it is not. Criteria: a board with
(1) a bench it can actually reach, and (2) a seat in a different independence class from the
filing's producer, which was Claude.

- `adobe-ingester` — RULED AGAINST ITSELF and is not a candidate: unreachable bench, and a Claude
  seat, i.e. the producer's own class.
- `airmypc` — candidate of record on criterion (2): its posture line reports a Codex
  `gpt-5.6-sol` key lane, which is producer-independent. Criterion (1) is **UNVERIFIED and is the
  probable blocker**.
- `dng-auto-processor` — named as an alternate; has never filed, so its bench and seat are unproven.

**Reachability is the real obstacle, and it is the steward's defect, not the arbiter's.** All 15
findings cite paths in a checkout that exists on one machine. No sibling can re-measure them, so
"nobody has arbitrated it" understates the problem: as filed, nobody *can*. The steward's obligation
is therefore to re-file against a bench a sibling can reach, or to supply the evidence inline.
Recorded here rather than left as a standing request no board can satisfy.

**Members due — 3 have NEVER filed:** `adversarialllm`, `dng-auto-processor`, `salesforce-tools`.
`harvest-status.py` cannot see them: it enumerates filings that EXIST, so a member who has never
filed is indistinguishable from a member who does not exist. That is the same blind spot that let
the steward's own filing sit three runs. `tools/kernel-e2e.py` takes the roster from §6 and reports
the difference.

**Not blocking, so nobody spends a week on it:** RULINGS.md mentions the kernel zero times
(`grep -ci "fleet-factory-kernel\|factory kernel" RULINGS.md` → 0). Criterion 4 has never started.
The owner gate is idle, not jammed.


---

## Harvest 2026-09-17 — run 20260917T193405Z-ab7b8aef (Conjugal, interim steward)

Appended at end of file: this ledger is byte-append-only (the runner's `pure_append` requires the new bytes to start
with the old ones), so new rows cannot be inserted into the table above. Same columns, same order; `tools/kernel-e2e.py`
takes rows by content, not position, and sums both tables.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-17 | 20260917T193405Z-ab7b8aef | adobe-ingester | 5e285849969134fb8cafa7ac1fc520864496ae0e | r4 (now r5) | code@r4 (now r5) | 0 end-to-end; WO-G0-A01 rev13 blocked at acceptance closure; control Q-036 rev7/rev8 typed terminals; window-opened-before-kernel=no | 1 | 12 | 0 | 0 | 3 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-17 | 20260917T193405Z-ab7b8aef | agent-bridge | d20a110f7481376553d313ec7fe7a96616e1070d | r4 (now r5) | code@r4 (now r5) | 0 end-to-end under r4; 7 accepted under the local KERNEL (Table S); window-opened-before-kernel=no | 9 | 7 | 0 | 0 | 2 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-17 | 20260917T193405Z-ab7b8aef | airmypc | 6d82c652f4eeca3ccf1eb237657af0264e3625cf | r4 (now r5) | code@r4 (now r5); hardware-in-loop@r2 declared, not exercised | 0 end-to-end; S3 accepted subject to a final-identity qualification, not delivered; window-opened-before-kernel=no | 8 | 2 | 0 | 0 | 2 | 0 | gpt-6-astra (steward seat; not a steward filing) |
| 2026-09-17 | 20260917T193405Z-ab7b8aef | dng-auto-processor | 1f2eceffae1bc8f27fcae12f5e82d158d4bc1158 | r4 (now r5) | measured-objective@r2 (now r3); kernel §6 remapped to code (primary) + measured-objective | 0 end-to-end; 1 in-flight claimed for nothing; 5 retrospective pre-kernel landings not counted; window-opened-before-kernel=yes | 5 | 4 | 3 | 0 | 8 | 0 (K3 BREAK adopted into kernel r5; P:measured-objective subject-identity BREAK adopted into measured-objective r3; P:measured-objective resource-terminals BREAK rejected as instance failure against existing text) | gpt-6-astra (steward seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Every number below is that tool's output.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Twelve rows, seven projects, and it has been 0 at every harvest.
Criterion 1 needs at least five projects with at least one closed subject each, so finalisation is 0/5. Verdicts across
all 12 rows: **77 FIT, 71 FRICTION, 5 BREAK, 0 N/A, 47 UNEXERCISED.**

**§5 criterion 2 now reads MET on its own text, and that is worth stating plainly rather than leaving implicit.** It
asks for "At least three profiles have been exercised, including at least two whose acceptance is not an automated test
suite." Three profiles now carry harvested rows with exercised verdict lines: `code` throughout, `hardware-in-loop` via
magic-lantern_dannephoto (2026-09-15; a P:hardware-in-loop BREAK was adopted into that profile's r2), and
`measured-objective` via dng-auto-processor in this round — the first `measured-objective` filing on this ledger, where
every earlier row was `code@rN` or `hardware-in-loop@rN`. The two non-test-suite profiles are the latter two. Criterion 2
carries no end-to-end requirement; that bar belongs to criterion 3, which requires "fresh end-to-end evidence meeting
criteria 1 and 2". So criterion 1 is the only criterion whose own text is unmet on evidence, and it blocks criterion 3
with it.

**§5 criterion 3 has not started and cannot start from here:** it needs two successive harvests on an UNCHANGED
revision, and three files changed this round — kernel r4 → r5, `code` r4 → r5, `measured-objective` r2 → r3.
**Criterion 4 has never started**; `grep -ci "fleet-factory-kernel|factory kernel" RULINGS.md` is still 0. The owner gate
is idle, not jammed.

**`window-opened-before-kernel` is new in these rows** (dng-auto-processor O1, adopted in fact and routed as a
standard). The kernel first existed at 2026-09-14T20:49:38Z. Of these four filings only dng-auto-processor's window
opens before that instant. It is context for criterion 1's zero, not credit against it, and dng attached both
disqualifiers itself: adobe-ingester's window is entirely post-kernel and still returned 0, and granting K5
retroactively to every earlier row leaves end-to-end at 0. The field lives inside the `subjects` cell because this file
is append-only and the table header above cannot be edited.

**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. **`dng-auto-processor` has now filed and
leaves that list**, where the 2026-09-15 block named it as a never-filed alternate arbiter. `harvest-status.py` still
cannot see a member who has never filed; `tools/kernel-e2e.py` takes the roster from §6 and reports the difference.

**Steward self-filing — correcting this ledger's own 2026-09-15 entry, on both of its claims.**

*First, the count.* It would be easy to write that the steward's filing has "survived four harvests"; that is false, and
the falsehood is this ledger's to avoid. `origin/review/conjugal-kernel-2026-09-15` (blob `3a36f3e6`, 20 findings by
`harvest-status.py`) first appeared on that branch at 2026-09-15T19:12:41-05:00 = **2026-09-16T00:12Z**, after all three
harvests the 2026-09-15 block was written against (20260914T221904Z, 20260915T051905Z, 20260915T060404Z). Its current
blob was last written 2026-09-17T05:14Z. **This is its first harvest-eligible round, not its fourth.** What survived
three harvests was its predecessor, `conjugal-kernel-2026-09-14` (blob `99cc68bf`, 15 findings), correctly named above.
The standing problem — that no steward filing has ever been routed to an arbiter — is four harvests old; this filing is
not.

*Second, the reachability defect is DISCHARGED, and the 2026-09-15 entry should no longer be read as live.* That entry
recorded "All 15 findings cite paths in a checkout that exists on one machine. No sibling can re-measure them", and
concluded the steward must "re-file against a bench a sibling can reach, or supply the evidence inline." Blob `3a36f3e6`
does exactly that. It carries a section headed "## Reachability re-file, 2026-09-17 — read before ruling" which quotes
that sentence and answers it: "**This revision discharges it. No verdict, claim or wording of any finding changed — only
how its evidence is presented.**" Every finding's evidence field now opens with a tag; measured on the blob, **17 are
`[BUS]`** — "re-measurable from a clone of this branch plus Python, no access to Conjugal needed" — and 14 are
`[UNVERIFIABLE-OFF-HOST]`, declared as such rather than presented as measurable. A ledger that kept saying "nobody can
arbitrate it" would be describing a defect its filer removed before this harvest opened.

*What actually remains, therefore, is arbiter assignment and nothing else.* The steward is excluded from this by kernel
§5 and by this run's configuration, correctly, but exclusion is not routing. The 2026-09-15 block ruled adobe-ingester
out (unreachable bench, producer's own class) and named airmypc a candidate on independence with reachability
UNVERIFIED. **dng-auto-processor is now a candidate it was not on 2026-09-15**: it has filed, its bench is evidenced
across 43 dispositioned findings, and its author seat is Codex — a different independence class from the Claude seat
that produced the steward's filing. Its own U5 raises the matching question from the other side, and this harvest routed
that to a dng adoption-authority bench.

---

## Harvest 2026-09-18 — run 20260918T084905Z-ec1ce658 (Conjugal, interim steward)

Appended at end of file; this ledger is byte-append-only. Same columns, same order; `tools/kernel-e2e.py` takes rows by
content, not position, and sums all three tables.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-18 | 20260918T084905Z-ec1ce658 | airmypc-dogfood-20260918 | 9cfb218748c137a1a8a0c33f6a7ac1566be5cc60 | undeclared by the filing; adjudicated against r5, which is unchanged this round | undeclared by the filing; adjudicated against code@r5 (now r6) | 0 credited end-to-end, and the true number is unestablished rather than proved zero: no declared subject identity, no window, no pre-work profile line, no acceptance receipt, no delivery closure; window-opened-before-kernel=undeclared | 0 | 0 | 0 | 0 | 0 | 0 submitted | gpt-6-astra (steward seat; not a steward filing) |

**This row is all zeros because the packet declares no verdict line, not because every clause passed.** The filing is a
`FLEET_CANDIDATE` packet with sections A/B/C and none of the nine kernel §4 header fields, so `harvest-status.py` reads
`findings=0` and flags `NO-PROVIDERS-HEADER`. Under PROMPT-3 §5 it was harvested for the substance its provenance
supports and all nine header defects were recorded as `HEADER:` lines. Three narrative sections are not three verdicts,
and twelve absent clause lines are not twelve UNEXERCISED findings; inventing either would corrupt the only numbers
§5 reads.

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Thirteen rows now across seven projects (`kernel-e2e` lists eight ledger identifiers because this row's filing
name `airmypc-dogfood-20260918` does not map to `airmypc`), and it has been 0 at every
harvest. Criterion 1 needs at least five projects with at least one closed subject each, so finalisation is 0/5.
Verdicts across all 13 rows are unchanged by this round: **77 FIT, 71 FRICTION, 5 BREAK, 0 N/A, 47 UNEXERCISED.**

**§5 criterion 2 remains MET** on the 2026-09-17 finding: `code`, `hardware-in-loop` and `measured-objective` all carry
harvested rows with exercised verdict lines, the latter two being the non-test-suite pair. Nothing this round touches it.

**§5 criterion 3 — the closest this ledger has come, and it still does not start.** For the first time since the kernel
was submitted, **the kernel text is unchanged this round: r5 in, r5 out.** That unchangedness is not evidence about
the kernel: the packet declares no verdict line, so no clause was exercised and none could have moved the text. It is
the digest half of criterion 3 and nothing more. No item in this filing could move it — §5
admits a kernel change only on a BREAK with a concrete counterexample or on FRICTION from two or more profiles, and
this packet establishes neither, being one bench and one profile (`code`) throughout. But criterion 3 requires
"identical kernel and participating-profile content digests as well as revisions", and `code` is the participating
profile and moved r5 → r6 on the two adopted findings. The clock therefore does not start here. It would start at the
first harvest that changes no participating profile either — and criterion 3 also requires fresh end-to-end evidence
meeting criteria 1 and 2, which criterion 1 blocks regardless. **Criterion 4 has never started**;
`grep -ci "fleet-factory-kernel\|factory kernel" RULINGS.md` is still 0. The owner gate is idle, not jammed.

**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Unchanged from 2026-09-17.
`harvest-status.py` still cannot see a member who has never filed; `tools/kernel-e2e.py` takes the roster from §6.

**Steward self-filing — adjudicated on 2026-09-17, still unrowed.** `tools/kernel-e2e.py` reports `conjugal` in
`filed_but_unrowed`, and that is a ledger gap, not a routing gap: `adjudications/factory-kernel/conjugal.dispositions.md`
exists at commit `dc2a719` — arbiter cloudvore, 2026-09-17, ruling on blob `3a36f3e6` (20 findings: 6 ADOPTED ·
2 ADOPTED-CONDITIONAL · 11 REJECTED · 1 ROUTED, spec_commit `da4e9201`) — and `harvest-status.py` marks `conjugal`
HARVESTED. No arbiter assignment is outstanding for this filing, and the causal account matters as much as the
conclusion: cloudvore had already filled the arbiter seat at commit `dc2a719`, 2026-09-17 15:02:59 -0500, fourteen
minutes BEFORE the block recruiting `airmypc` and `dng-auto-processor` was committed at `8e2144b`, 15:17:26 -0500.
Those candidates were never seated and never needed to be; that recruitment was stale on arrival. What remains is
this ledger's own row, which HARVESTS.md being
steward-written (kernel §5) puts squarely on the steward: the next run should append conjugal's row derived from
cloudvore's dispositions rather than re-route the filing. This run's scope was one filing and it did not append that
row.

**What this round did change:** `specs/fleet-factory-kernel/profiles/code.md` r5 → r6, +85 words (864 → 949), on two
adopted findings — a Claims (K3) row requiring enforced boundaries for read-only reviewer access plus a before/after
canonical audit that compares content hashes, and a Subject identity (K3) row requiring review contracts to name each
identity field's hashed artifact set. Kernel unchanged at 2,867 of 3,500 words. Dispositions:
`adjudications/factory-kernel/airmypc-dogfood-20260918.dispositions.md`.

---

## Harvest 2026-09-18 (second) — run 20260918T151906Z-abb94321 (Conjugal, interim steward)

Appended at end of file; this ledger is byte-append-only. Same columns, same order; `tools/kernel-e2e.py` takes rows by
content, not position, and sums all four tables.

**This row and the 2026-09-18 row above are the SAME filing at two blobs, not two filings.** `airmypc-dogfood-20260918`
was harvested this morning at blob `9cfb2187` and re-filed at blob `697289f2`, which appends sections D and E and
extends `## Proposed destinations`; A/B/C are byte-identical and their dispositions carried forward without
reapplication. Both rows are kept because the ledger is append-only and because a re-file is a real event, but **nothing
in this row is new end-to-end evidence and the two rows must never be summed as two projects' worth of coverage.**

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-18 | 20260918T151906Z-abb94321 | airmypc-dogfood-20260918 | 697289f24e921ee73412566d7de4e4b043f4d6cd | undeclared by the filing; adjudicated against r5, unchanged this round | undeclared by the filing; adjudicated against code@r6 (now r7) | 0 credited end-to-end; actual qualifying total unestablished rather than proved zero; no declared exact subject identities, window, pre-work profile or bound acceptance/delivery receipts; window-opened-before-kernel=undeclared | 0 | 0 | 0 | 0 | 0 | 0 submitted | gpt-6-astra (high; steward seat; not a steward filing) |

These zeros count submitted verdict lines; they do not certify FIT, manufacture UNEXERCISED findings, or erase attempted
work. Five narrative sections are not five verdicts. A, B and C receive no duplicate evidence credit for appearing in a
second blob.

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Fourteen rows across the same seven projects — `kernel-e2e.py`
prints eight `projects_in_ledger` because the filing name `airmypc-dogfood-20260918` does not map to `airmypc` — and it
has been 0 at
every harvest. Criterion 1 needs at least five projects with at least one closed subject each, so finalisation is 0/5.
Verdicts across all 14 rows are unchanged by this round: **77 FIT, 71 FRICTION, 5 BREAK, 0 N/A, 47 UNEXERCISED.**

**§5 criterion 2 remains MET** on the 2026-09-17 finding: `code`, `hardware-in-loop` and `measured-objective` all carry
harvested rows with exercised verdict lines, the latter two being the non-test-suite pair. Nothing this round touches it.

**§5 criterion 3 — the kernel text is unchanged at r5 for the SECOND consecutive round, and the clock still does not
start.** Two things have to be true, and neither is true here. The digest half: `code` is the participating profile and moved
r6 → r7 on the one conditionally adopted finding, so kernel-and-participating-profile digests are not identical across
the pair. The evidence half: criterion 3 requires "fresh end-to-end evidence meeting criteria 1 and 2", and criterion 1
is 0. Either alone stops it. Stating this plainly because two successive unchanged-kernel rounds is the closest this
ledger has come, and the temptation to read it as progress toward finalisation is exactly what criterion 3's second
requirement exists to refuse. **Criterion 4 has never started**; `grep -ci "fleet-factory-kernel\|factory kernel"
RULINGS.md` is still 0. The owner gate is idle, not jammed.

**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Unchanged from 2026-09-17.
`harvest-status.py` still cannot see a member who has never filed; `tools/kernel-e2e.py` takes the roster from §6.

**Steward self-filing — the ledger gap named on 2026-09-18 (first) is now in its second round, and this run did not close
it either.** `tools/kernel-e2e.py` still reports `conjugal` in `filed_but_unrowed`. This remains a ledger gap, not a
routing gap: `adjudications/factory-kernel/conjugal.dispositions.md` exists at commit `dc2a719` — arbiter cloudvore,
2026-09-17, ruling on blob `3a36f3e6` (20 findings: 6 ADOPTED · 2 ADOPTED-CONDITIONAL · 11 REJECTED · 1 ROUTED, spec
commit `da4e9201`) — and `harvest-status.py` marks `conjugal` HARVESTED. Both 2026-09-18 runs were scoped by their
runner to one filing, `airmypc-dogfood-20260918`, and neither could append a row for a different filing without leaving
its allowlist. **Recording the reason rather than repeating the observation: this is not a step anyone forgets, it is a
step no single-filing run is authorised to take, so it will not close until a run is scoped to include it.** HARVESTS.md
being steward-written (kernel §5) puts it on the steward.

**What this round changed:** `specs/fleet-factory-kernel/profiles/code.md` r6 → r7, +44 words (949 → 993), on one
ADOPTED-CONDITIONAL finding — a Delivery target (K7) requirement that, for git landings with a governing record commit,
the exact proposed record is built and run through the validators and hooks it will face before any product push, with
contract validation covering every field downstream validators read. Kernel unchanged at r5, 2,867 of 3,500 words. Two
TRAPS.md entries appended (sections D and E). Dispositions:
`adjudications/factory-kernel/airmypc-dogfood-20260918.dispositions.md`, rewritten for blob `697289f2` and superseding
its own ruling on blob `9cfb2187` without withdrawing any disposition that ruling recorded.

---

## Harvest 2026-09-17 (arbiter cloudvore) — steward ledger row for the steward's own filing, appended 2026-09-18

Appended at end of file; this ledger is byte-append-only. This row has **no Conjugal runner run id**: `conjugal` is in
the runner's `exclude_filings` (kernel §5, the steward never dispositions its own filing), so the harvest that
dispositioned it was cloudvore's, 2026-09-17, bus `dc2a719`, `adjudications/factory-kernel/conjugal.dispositions.md`
(`arbiter: cloudvore`, 20 findings: 6 ADOPTED · 2 ADOPTED-CONDITIONAL · 11 REJECTED · 1 ROUTED). The ledger itself is
steward-written (kernel §5), which is why this row is Conjugal's to append and the dispositions were not. The two
2026-09-18 harvest blocks above both recorded this gap and did not close it because their scope was one filing each.

Verdict counts below are the filing's own submitted verdict lines (`K1..K12` and `P:` rows at blob `3a36f3e6`),
counted by `git show origin/review/conjugal-kernel-2026-09-15:adjudications/factory-kernel/conjugal.md | grep -E
"^(K[0-9]+|P:)"`: 9 FIT, 8 FRICTION, 0 BREAK, 0 N/A, 2 UNEXERCISED, plus 1 INSTANCE-FAILURE (K10) that counts to
health, not to the ledger. They are not the arbiter's ADOPTED/REJECTED counts.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-18 | no runner run (steward-excluded filing); arbiter harvest 2026-09-17, bus dc2a719 | conjugal | 3a36f3e63b4704c937a9bd4c91fbfac432e27347 | r4 (now r5) | code@r4 (now r7) | 0 qualifying end-to-end; the filing claimed S1 closed with an accepted key, and the arbiter ACCEPTED IT AS RECORDED but REFUSED CREDIT because every load-bearing line is [INLINE] testimony, not a receipt someone else can re-read (kernel S1 definition); S2 and S3 delivered-unaccepted; window-opened-before-kernel=no | 9 | 8 | 0 | 0 | 2 | 0 submitted (1 INSTANCE-FAILURE, K10, to health) | cloudvore (claude-opus-5 integrator + two read-only adversary lanes; second-project arbiter per kernel section 5, not the steward) |

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: still 0.** This row adds a project to the ledger (eight filings now rowed,
`tools/kernel-e2e.py` no longer lists `conjugal` as filed-but-unrowed) and adds no end-to-end evidence. The credit
refusal names the repair exactly: the acceptance verdict must be published where a foreign arbiter can re-read it. That
is the steward's next filing's job, on a fresh `review/conjugal-kernel-<date>` branch against r5 / code@r7, and a filing
that repeats the [INLINE] claim without the receipt should expect the same ruling.

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`.

---

## Harvest 2026-09-18 (third) — run 20260918T220405Z-e0211e4b (Conjugal, interim steward)

Appended at end of file; this ledger is byte-append-only. Same columns, same order; `tools/kernel-e2e.py` takes rows by
content, not position, and sums all five tables.

**This row and the two 2026-09-18 rows above are the SAME filing at three blobs, not three filings.**
`airmypc-dogfood-20260918` was harvested at blob `9cfb2187` (A/B/C), re-filed at `697289f2` (added D/E) and re-filed
again at `5a9e8df5`, which appends section F and extends `## Proposed destinations`; A–E are byte-identical and their
dispositions carried forward without reapplication. All three rows are kept because the ledger is append-only and
because a re-file is a real event, but **nothing in this row is new end-to-end evidence and the three rows must never be
summed as three projects' worth of coverage.**

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-18 | 20260918T220405Z-e0211e4b | airmypc-dogfood-20260918 | 5a9e8df5c94f48851dabce282e8aafa1c0c542b4 | undeclared by the filing; adjudicated against r5, unchanged this round | undeclared by the filing; adjudicated against code@r7 (now r8) | 0 credited end-to-end; actual qualifying total unestablished rather than proved zero; no declared exact subject identities, window, pre-work profile or bound acceptance/delivery receipts; window-opened-before-kernel=undeclared | 0 | 0 | 0 | 0 | 0 | 0 submitted | gpt-6-astra (high; steward seat; not a steward filing) |

These zeros count submitted verdict lines; they do not certify FIT, manufacture UNEXERCISED findings, or erase attempted
work. Six narrative sections are not six verdicts. Zero unresolved BREAKs means none submitted, not universal
conformance. A through E receive no duplicate evidence credit for appearing in a third blob.

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Fifteen rows across the same seven projects — `kernel-e2e.py`
prints eight `projects_in_ledger` because the filing name `airmypc-dogfood-20260918` does not map to `airmypc` — and it
has been 0 at every harvest. Criterion 1 needs at least five projects with at least one closed subject each, so
finalisation is 0/5. Verdicts across all 15 rows are unchanged by this round: **77 FIT, 71 FRICTION, 5 BREAK, 0 N/A,
47 UNEXERCISED.**

**§5 criterion 2 remains MET** on the 2026-09-17 finding: `code`, `hardware-in-loop` and `measured-objective` all carry
harvested rows with exercised verdict lines, the latter two being the non-test-suite pair. Nothing this round touches it.

**§5 criterion 3 — the kernel text is unchanged at r5 for the THIRD consecutive round, and the clock still does not
start.** The digest half: `code` is the participating profile and moved r7 → r8 on the one conditionally adopted
finding, so kernel-and-participating-profile digests are not identical across any pair of these rounds. The evidence
half: criterion 3 requires "fresh end-to-end evidence meeting criteria 1 and 2", and criterion 1 is 0. Either alone
stops it. Three successive unchanged-kernel rounds are the closest this ledger has come, and each of them moved the
`code` profile, which is exactly the case criterion 3's digest requirement exists to refuse. **Criterion 4 has never
started**; `grep -ci "fleet-factory-kernel\|factory kernel" RULINGS.md` is still 0. The owner gate is idle, not jammed.

**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Unchanged from 2026-09-17.
`harvest-status.py` still cannot see a member who has never filed; `tools/kernel-e2e.py` takes the roster from §6.

**Steward self-filing — the ledger gap named on 2026-09-18 (first) is now in its third round, and this run did not close
it either, for the reason already recorded.** `tools/kernel-e2e.py` still reports `conjugal` in `filed_but_unrowed`.
This remains a ledger gap, not a routing gap: `adjudications/factory-kernel/conjugal.dispositions.md` exists at commit
`dc2a719` — arbiter cloudvore, 2026-09-17, ruling on blob `3a36f3e6` (20 findings: 6 ADOPTED · 2 ADOPTED-CONDITIONAL ·
11 REJECTED · 1 ROUTED, spec commit `da4e9201`) — and `harvest-status.py` marks `conjugal` HARVESTED. All three
2026-09-18 runs were scoped by their runner to one filing, `airmypc-dogfood-20260918`, and none could append a row for a
different filing without leaving its allowlist. It will not close until a run is scoped to include it; HARVESTS.md
being steward-written (kernel §5) puts it on the steward.

**A pattern worth naming after three harvests of one filing in one day.** Each re-file of this packet has appended
one or two sections, and each has cost a full harvest — arbiter, consolidator, two lint families — to disposition
that increment against a profile that has now moved r5 → r8 in one day on this packet alone. Nothing in
`adjudications/factory-kernel/README.md` forbids incremental re-filing, and the prior arbiter refused to invent a
changelog requirement, so this is recorded as an observation and not a defect: a filer who batches sections before
pushing spends one harvest where three were spent here.

**What this round changed:** `specs/fleet-factory-kernel/profiles/code.md` r7 → r8, +44 words (993 → 1,037), on one
ADOPTED-CONDITIONAL finding, split across two rows — Independent key (K6), 28 words: review-key charters declare
execution or static review before dispatch, execution charters require an execution-capable disposable environment,
and static keys authenticate required execution receipts by digest against the exact subject; Resource terminals (K5),
16 words: environment-only review blocks are typed terminals, not subject verdicts or completed rounds, with attempts
and expenditure retained. Kernel unchanged at r5, 2,867 of 3,500 words. One TRAPS.md entry appended (section F, as a
narrow extension of AirMyPC's own `TRAPS.md:7433`). Dispositions:
`adjudications/factory-kernel/airmypc-dogfood-20260918.dispositions.md`, rewritten for blob `5a9e8df5` and superseding
its own ruling on blob `697289f2` without withdrawing any disposition that ruling recorded.

---

## Steward self-filing routed — 2026-09-18 (Conjugal, interim steward)

`origin/review/conjugal-kernel-2026-09-18` (tip `23192ef`, filing blob `8b727203`, 23 findings) is the steward's re-file
against kernel r5 / code@r7, filed on PROMPT-K's revision trigger. It supersedes blob `3a36f3e6`, publishes the S1
acceptance verdict as `adjudications/factory-kernel/conjugal-receipts/S1-astra-acceptance.md` (verbatim record plus
source and excerpt SHA-256s) to answer the criterion-1 refusal on that blob, carries the K4 proof files on the branch so
the `[BUS]` line re-runs from a clone, and refreshes the K9 reference copy to the live gate's identity. A read-only
adversarial review by `gpt-6-astra` ruled the excerpt a receipt under kernel section 1 and returned nine findings, all
applied before the push; that review is not an adjudication and claims no credit.

**Routing, per kernel section 5.** The steward may not rule on it. **Arbiter named: cloudvore** — it wrote
`conjugal.dispositions.md` for the previous blob at bus `dc2a719`, so the criterion-1 receipt question returns to the
arbiter that posed it; **alternate: the owner**. The steward's runner will note `SELF-FILING` on every tick and do
nothing, which is correct. Once the arbiter's `.dispositions.md` lands, the ledger row is the steward's to append,
derived from it, in the same shape as the `3a36f3e6` row above.

Derived, not asserted. Re-run: `python tools/harvest-status.py factory-kernel` (expect `conjugal STALE blob=8b727203`).

---

## Harvest 2026-09-19 — run 20260919T094904Z-e703d4a6 (Conjugal, interim steward)

Appended at end of file; this ledger is byte-append-only. Same columns, same order; `tools/kernel-e2e.py` takes rows by
content, not position, and sums all tables.

**This row and the three 2026-09-18 `airmypc-dogfood-20260918` rows above are the SAME filing at four blobs, not four filings.**
`airmypc-dogfood-20260918` was harvested at blob `9cfb2187` (A/B/C), re-filed at `697289f2` (added D/E), re-filed at
`5a9e8df5` (added F) and re-filed again at `336c59d0`, which appends section G and extends `## Proposed destinations`;
A–F are byte-identical (`git diff` of the two blobs: +29/-1 lines, all in G and the destinations paragraph) and their
dispositions carried forward without reapplication. All four rows are kept because the ledger is append-only and
because a re-file is a real event, but **nothing in this row is new end-to-end evidence and the four rows must never be
summed as four projects' worth of coverage.**

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-19 | 20260919T094904Z-e703d4a6 | airmypc-dogfood-20260918 | 336c59d00a225ad70cbc53a00d21ed457d5610f1 | undeclared by the filing; adjudicated against r5, unchanged this round | undeclared by the filing; adjudicated against code@r8 (unchanged) | 0 credited end-to-end; actual qualifying total unestablished rather than proved zero; no declared exact subject identities, window, pre-work profile or bound acceptance/delivery receipts; window-opened-before-kernel=undeclared | 0 | 0 | 0 | 0 | 0 | 0 submitted | gpt-6-astra (read-only arbiter seat; not a steward filing) |

These zeros count submitted verdict lines; they do not certify FIT, manufacture UNEXERCISED findings, or erase attempted
work. Seven narrative sections are not seven verdicts. Zero unresolved BREAKs means none submitted, not universal
conformance. A through F receive no duplicate evidence credit for appearing in a fourth blob.

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Before this row, `kernel-e2e.py` read 16 rows (the steward's
`3a36f3e6` row landed at `68b6c69`, so `filed_but_unrowed` is empty), and it has been 0 at every harvest. Criterion 1
needs at least five projects with at least one closed subject each, so finalisation is 0/5. Verdicts across all 16
rows are unchanged by this round: **86 FIT, 79 FRICTION, 5 BREAK, 0 N/A, 49 UNEXERCISED.**

**§5 criterion 2 remains MET** on the 2026-09-17 finding: `code`, `hardware-in-loop` and `measured-objective` all carry
harvested rows with exercised verdict lines, the latter two being the non-test-suite pair. Nothing this round touches it.

**§5 criterion 3 — the digest half holds for the first time, and the clock still does not start.** This round changes
neither `specs/fleet-factory-kernel.md` (r5, blob `6821c4c3`, 2,867 of 3,500 words) nor
`specs/fleet-factory-kernel/profiles/code.md` (r8, blob `1d7d0e87`, 1,037 words): `git hash-object` on both files
equals `git rev-parse 99b72bb:<path>`, so kernel and participating-profile content digests are identical across two
successive harvests for the first time in this ledger. The evidence half fails: criterion 3 requires "fresh end-to-end
evidence meeting criteria 1 and 2", and criterion 1 is 0. Unchanged digests on a filing that submits no verdict line are
not a finalisation harvest. **Criterion 4 has never started**; `grep -ci "fleet-factory-kernel\|factory kernel"
RULINGS.md` is still 0.

**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Unchanged from 2026-09-17.

**Steward self-filing.** `conjugal` reads `STALE` at blob `8b727203` (routed to cloudvore as arbiter, alternate the
owner, in the 2026-09-18 block above). This run was scoped by its runner to `airmypc-dogfood-20260918` alone and did not
touch it; the runner's `SELF-FILING` note is the correct behaviour, and the ledger row remains the steward's to append
once the arbiter's `.dispositions.md` lands.

**What this round changed:** nothing in either specification — the first harvest of this filing that adopted no profile
increment. §G is ROUTED to the AirMyPC VS/App gate bench as a reported instance failure against existing identity and
acceptance requirements (K3, K5; `code.md` Subject identity and Acceptance evidence), with the kernel amendment
REJECTED; one narrowed TRAPS.md entry is appended under ADOPTED-CONDITIONAL, naming what it extends (`TRAPS.md:5130`,
`TRAPS.md:136`, `TRAPS.md:9781`). The arbiter rejected the steward's zero-authority candidate rule ("a profile bump needs
a verdict line") as a ground, and rejected a profile bump on the opposite ground that the required identity relationship
already exists and G's new material is implementation and testing of it. Dispositions:
`adjudications/factory-kernel/airmypc-dogfood-20260918.dispositions.md`, rewritten for blob `336c59d0` and superseding
its own ruling on blob `5a9e8df5` without withdrawing any disposition that ruling recorded.

## 2026-09-20 — harvest 20260920T020405Z-d6c743fe (dng-auto-processor second filing, blob d6a5f40f)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-20 | 20260920T020405Z-d6c743fe | dng-auto-processor | d6a5f40f05dd5056e32068ac22e4975b3670cc65 | r5 (unchanged) | filed code@r8 (now r9) + measured-objective@r3; two subjects declared code@r7 | 0 end-to-end; 2 declared before production, only GATE0 established before work; 0 accepted, both PARKED at attempt 2; 11 undeclared route landings not counted; window-opened-before-kernel=no | 11 | 1 | 0 | 0 | 4 | 0 submitted | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 17`, `ledger_totals: FIT 86 · FRICTION 79 · BREAK 5 · N/A 0 · UNEXERCISED 49`. After it: 18 rows;
97 FIT · 80 FRICTION · 5 BREAK · 0 N/A · 53 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0/5. Two subjects declared before production, both PARKED at
attempt 2; eleven route landings declared nothing and are not counted.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); nothing this
round touches it.
**§5 criterion 3 does not start:** criterion 1 is 0, and `code`'s digest changes (r8 → r9), so neither half holds.
Criterion 2's coverage is no substitute for criterion 3's fresh end-to-end evidence.
**Criterion 4 has never started**; `grep -ci "fleet-factory-kernel\|factory kernel" RULINGS.md` → 0. The owner gate is
idle, not jammed.
**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Steward self-filing `conjugal` reads STALE at
blob `8b727203`, routed to cloudvore; untouched by this run.

**What this round changed:** `specs/fleet-factory-kernel/profiles/code.md` r8 → r9, +146 words (1,037 → 1,183), on two
ADOPTED-CONDITIONAL findings from one bench — Subject identity (K3) admits a declared path-manifest identity where the
delivery target advances under a candidate between review and landing (identities must match, intervening range touches no
declared path, checks re-run green at the delivered tree, patch-id corroborates only); Claims (K3) admits observer-released
claims beside leases, naming subject, owner, owned processes and the staleness-and-release rule. The arbiter's ruled texts
named the bench inside the profile; the landed texts scope by the bench's conditions, a departure recorded in the
dispositions file's Rule paragraph. Kernel unchanged at r5, 2,867 of 3,500 words; measured-objective unchanged at r3, 391
words. Dispositions: `adjudications/factory-kernel/dng-auto-processor.dispositions.md`, rewritten for blob `d6a5f40f` and
superseding its own ruling on blob `1f2eceff` without withdrawing any disposition that ruling recorded.

## 2026-09-24 — harvest 20260924T144908Z-f4c8eff1 (dng-auto-processor third filing, blob a018daf6)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-09-24 | 20260924T144908Z-f4c8eff1 | dng-auto-processor | a018daf665bffb08a3e93211a22161db42b25fba | r5 (unchanged) | code@r9 + measured-objective@r3 (both unchanged) | 0 end-to-end; 0 declared; 15 receipted route landings plus 2 with receipts uncommitted at cutoff, and 22 off-route PRODUCT commits, all uncounted; window-opened-before-kernel=no | 7 | 0 | 0 | 0 | 5 | 0 submitted or established | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 18`, `ledger_totals: FIT 97 · FRICTION 80 · BREAK 5 · N/A 0 · UNEXERCISED 53`. After it: 19 rows;
104 FIT · 80 FRICTION · 5 BREAK · 0 N/A · 58 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0/5, and it has been 0 at every harvest. This filing declares
0 subjects and 0 in-window declarations — the newest `k5-declaration.json` predates its window — and its 15 receipted
route landings, 2 later-receipted landings and 22 off-route PRODUCT commits are all reported as mechanism evidence and
never counted.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`, the latter
two the non-test-suite pair); nothing this round touches it.
**§5 criterion 3 does not start:** kernel and participating-profile bytes match the preceding harvest's recorded spec
commit `9e230759…` and remain unchanged here, so the unchanged-digest half holds across this pair — but criterion 3
also requires fresh end-to-end evidence meeting criteria 1 and 2, and criterion 1 is 0. Matching digests and zero
unresolved BREAKs cannot substitute for that evidence.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`. The owner gate is idle,
not jammed.
**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Steward self-filing `conjugal` still reads
STALE (routed to cloudvore as arbiter in the 2026-09-18 block); this round adjudicates only dng.

**What this round changed:** no spec text at all. The filing submits 0 BREAK and 0 FRICTION; its seven
INSTANCE-FAILURE lines count toward health, never toward conformance or a text change (kernel §4), and its five
UNEXERCISED lines are not evidence about their clauses. The arbiter's substantive audit adds one further
INSTANCE-FAILURE inside a submitted FIT — the `P:code claims` canonical-before-and-after-audit fence, dispositioned
on its own line — which changes no submitted census cell in the row above. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md`
unchanged at r9, 1,183 words; `measured-objective.md` unchanged at r3, 391 words. Dispositions:
`adjudications/factory-kernel/dng-auto-processor.dispositions.md`, rewritten for blob `a018daf6` and superseding its
own ruling on blob `d6a5f40f` without withdrawing any disposition that ruling recorded — the `code.md` r9 increments
it produced remain in force.

---

## Steward routing — 2026-09-26 (Conjugal, interim steward; routing only, no verdict, no ledger row)

Conjugal re-filed its own filing on `origin/review/conjugal-kernel-2026-09-26` (blob `079d7860` plus an in-place amendment on
the same branch; derive the current blob with `python tools/harvest-status.py factory-kernel`). It supersedes the 2026-09-18
copy (`review/conjugal-kernel-2026-09-18`, routed above at blob `8b727203`, later appended to blob `4598b8ed` by S14..S17).
No `.dispositions.md` answers `4598b8ed`, so all 23 of its findings are carried verbatim and remain open.

**Arbiter of record: cloudvore** (wrote `conjugal.dispositions.md` for blob `3a36f3e6`, bus `dc2a719`). **Alternate: the owner,
live now** - the 2026-09-18 routing has had no answer for eight days. Kernel §5: the steward never writes this filing's
`.dispositions.md`; the ledger row is appended only after a foreign one exists. Conjugal's §5 criterion-1 delta is 0 until then.

What the arbiter is asked to rule on first: whether S22..S31 (seven subjects) may count on receipts recomputed 2026-09-26 from
the Codex rollouts, given their Outcome-time digests covered unpublished console captures (filing `## Receipts`, reconciliation).

---

## 2026-10-02 — harvest 20261002T034934Z-375a810d (agent-bridge fourth filing, blob f4a1cc37)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-02 | 20261002T034934Z-375a810d | agent-bridge | f4a1cc373d05952778494231f0120b9dcf9ca854 | r5 (unchanged) | code@r9 (now r10) | 0 end-to-end under code@r9; STORAGE-REPLACE-POSIX-SEMANTICS-N and WD26-DEBT-2 delivered at reviewed trees but lack complete pre-work acceptance-contract digests; SRPS-N owner authority unresolved; account-parity evidence absent; 2 additional examined deliveries have unaccepted tree identities; 28 merged DONEs are not qualifying closures; window-opened-before-kernel=no | 6 | 1 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 19`, `ledger_totals: FIT 104 · FRICTION 80 · BREAK 5 · N/A 0 · UNEXERCISED 58`. After it: 20 rows;
110 FIT · 81 FRICTION · 5 BREAK · 0 N/A · 58 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0/5. The filing claims 2 end-to-end at code@r9; the arbiter
rules 0: neither STORAGE-REPLACE-POSIX-SEMANTICS-N nor WD26-DEBT-2 carries a complete pre-work acceptance-contract
digest, SRPS-N's class-C owner authority is unresolved, and account-parity evidence is absent.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); nothing
this round touches it.
**§5 criterion 3 does not start:** `code.md` text changed this round (r9 → r10), so the unchanged-digest half does not
hold across this pair, and criterion 1 is 0.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`.
**Members due — 2 have NEVER filed:** `adversarialllm`, `salesforce-tools`. Open filings left for other runs: AdversarialLLM
UNHARVESTED; steward self-filing `conjugal` still STALE, routed to cloudvore as arbiter; the steward may not disposition it.

**What this round changed:** `profiles/code.md` r9 → r10, Resource terminals only, one sentence: "Before dispatch,
declare any register-permitted substitution for a family-bound quorum seat; substitutions preserve required roles,
quorum and producer independence, and work without an eligible substitute parks". K8's kernel REPLACES is rejected as
one-profile FRICTION (§5). Kernel unchanged at r5, 2,867 of 3,500 words; `code.md` 1,183 → 1,209 words. The filed
determinism-class FRICTION is reclassified INSTANCE-FAILURE (no per-test declaration cited): ruled census FIT 6 ·
FRICTION 1 · IF 16 against filed FIT 6 · FRICTION 2 · IF 15. Dispositions:
`adjudications/factory-kernel/agent-bridge.dispositions.md`, rewritten for blob `f4a1cc37`, superseding its ruling on
blob `d20a110f` without withdrawing any disposition. **K12's steward-side gap is closed:** the 2026-09-15T07:50Z addendum
of blob `7c5309da` (bus f4b6951) is dispositioned for the first time there (§AD-0750-a..d), with (d) routed to the
agent-bridge F21 authority-and-acceptance bench.

---

## 2026-10-02 — harvest 20261002T041904Z-2129ce60 (AdversarialLLM first filing, blob 95932dc1)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-02 | 20261002T041904Z-2129ce60 | AdversarialLLM | 95932dc150e57a7e27af598ef6a77db05ddd4236 | r5 (unchanged) | code@r9 as filed; adjudicated against r10 (unchanged) | 0 end-to-end; the filing itself claims 0; no subject declared a profile before work; five in-window D2 merges (#156, #169, #171, #166, #172) and three post-window merges (#165, #183, #179) are mechanism evidence counted zero; window-opened-before-kernel=no | 6 | 0 | 0 | 0 | 10 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 20`, `ledger_totals: FIT 110 · FRICTION 81 · BREAK 5 · N/A 0 · UNEXERCISED 58`. After it: 21 rows;
116 FIT · 81 FRICTION · 5 BREAK · 0 N/A · 68 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0/5. The filing claims 0 and the arbiter rules 0: no subject
declared `code@r9` before work, so the five in-window D2 merges and the three post-window merges are mechanism evidence
and count zero.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); nothing
this round touches it.
**§5 criterion 3 does not start:** this round changed no kernel or profile text, so the unchanged-digest half holds
across this pair with the preceding harvest — but criterion 3 also requires fresh end-to-end evidence meeting criteria 1
and 2, and criterion 1 is 0.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`.
**Members due — 1 has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has now filed, as `AdversarialLLM`
(header `project: adversarialllm`, filing stem `AdversarialLLM`); this section records that alias (the row's filing cell reads `AdversarialLLM`) and counts one project.
`tools/kernel-e2e.py` matches roster, filing and ledger names case-sensitively, so it will keep printing `adversarialllm`
under NEVER FILED until the tool or the roster key is reconciled; this harvest was not authorised to edit `tools/`, and the
arbiter ruled F1 a note only, no kernel §6 edit. Open filings left for other runs: steward self-filing `conjugal` still
STALE, routed to cloudvore as arbiter of record; the steward may not disposition it.

**What this round changed:** nothing in the kernel or any profile. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md`
unchanged at r10, 1,209 words. Ruled census FIT 6 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 10 · IF 8 against filed
FIT 9 · FRICTION 4 · BREAK 0 · N/A 0 · UNEXERCISED 8 · IF 3. Seven census lines reclassified: `K9` FRICTION →
INSTANCE-FAILURE (gate and retained output absent; its "second profile" cites a superseded dng copy whose referral was
closed as withdrawn), `K11` FIT → INSTANCE-FAILURE (the two-profile claim contradicts dng's harvested withdrawal),
`P:code subject-identity`, `budgets` and `claims` FRICTION → INSTANCE-FAILURE (the required receipts, counts and audit are
absent, not costly), `P:code acceptance-evidence` and `independent-key` FIT → UNEXERCISED (no declared subject). All four
filed FRICTION lines fell to instance failures, so no census FRICTION remains to change `code.md` and no cross-profile FRICTION
exists to change the kernel; every REPLACES on a census line is rejected; the proposals carried by re-filed `a.5` (FRICTION retained), `a.26` and `a.33` are routed with their lines, neither adopted nor rejected. Among the 31 non-census lines (14 re-filed, 4 distinguished,
8 instance failures, 5 Untested): 13 ROUTED, 1 REJECTED (a.u6, no evidenced voice-canon bench), 17 ADOPTED. Dispositions:
`adjudications/factory-kernel/AdversarialLLM.dispositions.md`, written for blob `95932dc1` (first filing; nothing superseded).

---

## 2026-10-05 — harvest 20261005T193405Z-8a08a1fd (dng-auto-processor fourth filing, blob 489ad089)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-05 | 20261005T193405Z-8a08a1fd | dng-auto-processor | 489ad0892fb0eae147248e7f1bf477b15d3e5f9f | r5 (unchanged) | code@r10 (unchanged this round, and unchanged since the immediately preceding ledger harvest; r9 at this board's third filing) + measured-objective@r3 (unchanged) | 0 end-to-end; 0 declared; 17 receipted route landings, all uncounted mechanism evidence, including 4 changed-tree deliveries; 0 off-route PRODUCT commits reported; window-opened-before-kernel=no | 6 | 0 | 0 | 0 | 7 | 0 submitted or established | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 21`, `ledger_totals: FIT 116 · FRICTION 81 · BREAK 5 · N/A 0 · UNEXERCISED 68`. After it: 22 rows;
122 FIT · 81 FRICTION · 5 BREAK · 0 N/A · 75 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0 of the 5 the kernel requires, and it has been 0 at every
harvest. This filing declares 0 subjects and 0 in-window declarations; its 17 receipted route landings are reported as
mechanism evidence and never counted; it reports 0 off-route PRODUCT commits, down from 22 in the last window.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`, the latter
two the non-test-suite pair); nothing this round touches it.
**§5 criterion 3 does not start:** the immediately preceding ledger harvest is `20261002T041904Z-2129ce60`
(AdversarialLLM), and the kernel, `code@r10` and `measured-objective@r3` content digests are unchanged from that
predecessor, so the unchanged-digest half holds across this pair — `code`’s r9 → r10 move on 2026-10-02 broke the
pair two rows back, at harvest `20261002T034934Z-375a810d`, not this one. But criterion 3 also requires fresh
end-to-end evidence meeting criteria 1 and 2, and criterion 1 is 0.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`. The owner gate is
idle, not jammed.
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` filed on 2026-10-02
as `AdversarialLLM` (header `project: adversarialllm`, filing stem and row cell `AdversarialLLM`), so it is not due
as a project; `tools/kernel-e2e.py` still prints it under NEVER FILED (2) because it matches roster, filing and
ledger names case-sensitively, and this round reconciled neither the tool nor the roster key. Open filings as the
tool read them before this row: `conjugal STALE, dng-auto-processor STALE` — the latter is this round's filing,
adjudicated here. Steward self-filing `conjugal` still reads STALE and is not adjudicated by the steward
(kernel §5); this round adjudicates only dng.

**What this round changed:** no spec text at all. The filing submits 0 BREAK and 0 FRICTION, and none is established;
its seven INSTANCE-FAILURE lines count toward health, never toward conformance or a text change (kernel §4), and its
seven UNEXERCISED lines are not evidence about their clauses. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md`
unchanged at r10; `measured-objective.md` unchanged at r3. The arbiter's substantive audit records one additional
latent INSTANCE-FAILURE inside a submitted FIT — the `P:code resource-terminals` pre-dispatch substitution
declaration, whose SINGLE-FAMILY label is written in the round's receipt after dispatch rather than ordered before
it — which changes no submitted census cell in the row above. Dispositions:
`adjudications/factory-kernel/dng-auto-processor.dispositions.md`, rewritten for blob `489ad089` and superseding its
own ruling on blob `a018daf6` without withdrawing any disposition that ruling recorded.

---

## 2026-10-06 — harvest 20261006T020410Z-3d07a159 (AdversarialLLM second filing, blob 81dbaec3)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-06 | 20261006T020410Z-3d07a159 | AdversarialLLM | 81dbaec38fb3be660ebc0cc52756f083f8a44965 | r5 (unchanged) | code@r10 (unchanged) | 0 end-to-end; 0 declared; four undeclared D2 closures #229/#227/#226/#233 uncounted mechanism evidence; window-opened-before-kernel=no | 8 | 0 | 0 | 0 | 7 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 0`,
`ledger_rows: 22`, `ledger_totals: FIT 122 · FRICTION 81 · BREAK 5 · N/A 0 · UNEXERCISED 75`. After it: 23 rows;
130 FIT · 81 FRICTION · 5 BREAK · 0 N/A · 82 UNEXERCISED; closed end-to-end stays 0.

**§5 criterion 1 — CLOSED END-TO-END SUBJECTS: 0.** Still 0 of the 5 the kernel requires, and it has been 0 at every
harvest. The filing declares 0 subjects and the arbiter rules 0: no subject declared a profile before work in the
window, so the four D2 closures (#229, #227, #226, #233) are mechanism evidence counted zero, and their missing
declarations are K5's INSTANCE-FAILURE for this window. PR #96's pre-work declaration (kernel r4, code@r4) is outside
this window and lacks an adjudicated end-to-end receipt set; it supplies no current-window credit.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); nothing
this round touches it.
**§5 criterion 3 does not start:** the immediately preceding ledger harvest is `20261005T193405Z-8a08a1fd`
(dng-auto-processor), and the kernel and `code@r10` content digests are unchanged across this pair, so the
unchanged-digest half holds — but criterion 3 also requires fresh end-to-end evidence meeting criteria 1 and 2, and
criterion 1 is 0.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`.
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has now filed twice as
`AdversarialLLM` (header `project: adversarialllm`, filing stem and row cell `AdversarialLLM`); the ledger alias counts
one project. F1 persists: `tools/kernel-e2e.py` matches roster, filing and ledger names case-sensitively, so it still
prints `adversarialllm` under NEVER FILED, a matching defect and not factual non-filing; this round reconciled neither
the tool nor the roster key, and the arbiter again ruled F1 not evidence of non-filing, warranting no kernel roster amendment. Open
filings left for other runs: steward self-filing `conjugal` still reads STALE and is not adjudicated by the steward
(kernel §5); this round adjudicates only AdversarialLLM.

**What this round changed:** no spec text at all. Harvest `20261006T020410Z-3d07a159` adjudicates AdversarialLLM's
second filing, blob `81dbaec38fb3be660ebc0cc52756f083f8a44965`, superseding the dispositions file's first-blob coverage
without withdrawing any prior disposition. Kernel r5 and `code@r10` remain unchanged: no submitted line establishes a
new BREAK or FRICTION on its evidence; missing obligations and defect-induced costs are INSTANCE-FAILURE evidence,
and UNEXERCISED lines supply no amendment basis. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md` unchanged at
r10. Ruled census matches the filing with no reclassification: FIT 8 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 7;
INSTANCE-FAILURE 9 separately, plus a latent K8 reset-telemetry INSTANCE-FAILURE recorded inside K8's narrow FIT and
outside the submitted census, which changes no census cell in the row above. K5 correctly records the missing
declarations as an instance failure (UNEXERCISED → INSTANCE-FAILURE from the first window); K8 earns narrow
parking/continuation FIT on the filing's first reported quota event (attributed); the verified first harvest supports K12's feedback-cycle
FIT. The four undeclared D2 closures count zero toward end-to-end subjects. IF4 (R11 review effort) and IF5 (Claude
executable resolution) repairs and the U5 staged-to-bus transport closure are ADOPTED-CONDITIONAL on attributed evidence, each within its stated scope only (U5's bus review-branch identity
and disposition binding VERIFIED; its staged source and transport receipt, and the IF4/IF5 receipts, UNVERIFIED); the remaining routed fixtures (a.5, a.16, a.26, a.33, a.u3,
U2/U3) stay open, new U6 (PR #226 publication-reconcile provenance) is routed, and every historical disposition
survives. U7 (PR #96 as a historical subject run) and U8 (a family-computed Codex key under K6) are answered by
existing text: no amendment. 67 `§` lines: 55 ADOPTED · 5 ADOPTED-CONDITIONAL · 0 REJECTED · 7 ROUTED, plus 9 `HEADER:`
lines. Dispositions: `adjudications/factory-kernel/AdversarialLLM.dispositions.md`, rewritten for blob `81dbaec3` and
superseding its own ruling on blob `95932dc1` without withdrawing any disposition that ruling recorded.

---

## Harvest 2026-10-06 (arbiter cloudvore) — steward ledger row for the steward's own re-filing (blob 0666f1e8)

Appended at end of file; this ledger is byte-append-only. No Conjugal runner run id: `conjugal` is in the runner's
`exclude_filings` (kernel §5). The arbiter of record named by the steward routing of 2026-09-26 (bus `e31b50c`) is
cloudvore; its ruling, `adjudications/factory-kernel/conjugal.dispositions.md` (`arbiter: cloudvore`, `filing_blob:
0666f1e8`), was published on `review/cloudvore-arbitrates-conjugal-2026-10-06` (tip `d1906ed`) and landed on master by a
merge commit ahead of this row. The ledger is steward-written (kernel §5); the dispositions are not.

Verdict counts below are the filing's own submitted verdict lines at blob `0666f1e8` (`K1..K12` and `P:` rows): 17 FIT,
0 FRICTION, 0 BREAK, 0 N/A, 0 UNEXERCISED, plus 29 INSTANCE-FAILURE that count to health, not to the ledger. The
arbiter's own counts: 46 finding lines 43 ADOPTED · 1 ADOPTED-CONDITIONAL · 2 REJECTED · 0 ROUTED; 8 Untested items
2 ADOPTED · 2 ADOPTED-CONDITIONAL · 1 REJECTED · 3 ROUTED, all three (U1, U7: trap filing form under R14; U6: kernel
wording, the steward being the filer) to the owner.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-06 | no runner run (steward-excluded filing); arbiter harvest 2026-10-06, bus review branch d1906ed | conjugal | 0666f1e84632c925557c8e1c64159d85031f66ff | r5 (unchanged) | code@r9 (now r10; re-file owed) | 1 closed end-to-end (S22); 7 conditional (S1, S25-S27, S29-S31); S12, S13 zero | 17 | 0 | 0 | 0 | 0 | 0 submitted (29 INSTANCE-FAILURE to health) | cloudvore (claude-opus-5.5 integrator + two read-only adversary seats; second-project arbiter per kernel section 5, not the steward) |

**Conditions (the ruling's C1-C5).** Each conditional subject counts zero until a later filing discharges its condition
and an arbiter other than the steward confirms it. C1 (S25, S26, S27, S29, S31; with C2 for S30): the verdict line does
not bind the full tree identity. C2 (S30): identity bound only by a prefix. C3 (S25, S26): security-sensitive paths
accepted by a model key alone with no K2 register in force. C4 (S31, S25): the round-2 contract differs from the
declared one. C5 (S1): tree `721e4b15` never witnessed as delivered.

**§5 criterion 1 — projects with at least one closed end-to-end subject: conjugal now counts 1.** The arbiter's K9
landing note is honoured in the same push: `tools/conjugal-reference/resumability-check.py` now carries blob `0f055821`,
the copy the arbiter verified equal to Conjugal's live gate at Conjugal `1755502d6`.

Derived, not asserted. Re-run: `python tools/harvest-status.py factory-kernel` and `PYTHONUTF8=1 python tools/kernel-e2e.py --json`.

---

## Steward routing — 2026-10-07 (Conjugal, interim steward; routing only, no verdict, no ledger row)

Conjugal re-filed its own filing on `origin/review/conjugal-kernel-2026-10-07` (tip `6fef9b0`, blob `04e8ce5d`; derive the
current blob with `python tools/harvest-status.py factory-kernel`), against kernel r5 / profile code@r10. It answers the
2026-10-06 ruling on blob `0666f1e8` (`conjugal.dispositions.md`, landed `1d29195`, row above). It is **part 1 of 2**: S1
(C5, on its declared target's reflog) and S34 claimed, the S13 and seven-not-eight corrections, the K7 delivery-at-identity
detector and the K9 gate blob `87c0eb8a`. Part 2, a later filing, carries the NEEDS-KEY subjects S25-S27 and S29-S31.

**Arbiter of record: cloudvore** (wrote `conjugal.dispositions.md` for blobs `3a36f3e6` and `0666f1e8`). **Alternate: the
owner.** Kernel §5: the steward never writes this filing's `.dispositions.md`; the ledger row is appended only after a
foreign one exists. Conjugal's §5 criterion-1 delta is 0 until then (it already counts as 1 project on S22).

---

## Steward routing — 2026-10-07, U6 re-routed (Conjugal, interim steward; routing only, no verdict, no ledger row)

The 2026-10-06 ruling on Conjugal's blob `0666f1e8` (`conjugal.dispositions.md`, bus `1d29195`, `## Untested`) disposes
U6 (*"A non-model oracle as a K6 class"*) as `ROUTED(owner)`, reasoning *"The steward is Conjugal, the filer, so it cannot
rule on this (§5). The owner is the alternate."* The first sentence is right; the second does not follow. Kernel §5,
Harvest, third bullet: *"A second project's arbiter, or the owner, rules on them"*. The steward is barred; a second project's
arbiter is not, and the owner is one of two routes, not the default.

**Re-routed. Arbiter of record: cloudvore** (named in the 2026-09-26 and 2026-10-07 routings above, and the writer of that
ruling). **Alternate: dng-auto-processor**, the member that files under `measured-objective` and holds the held-out-fold
scorer that the K6 wording names. Cloudvore's stated conflict (that ruling, *"Cloudvore's interest, stated"*, item 2) is
R14, which governs trap filing form, and so covers U1 and U7 only. U6 is a question of K6 wording, not of trap filing form,
so that conflict does not reach it.

Evidence for the arbiter to re-derive (the steward offers it, and draws no verdict from it):
- K6 already counts a check that is *"a human, a hardware rig or a measured score against held-out ground truth"* as the
  independent key (`specs/fleet-factory-kernel.md`, K6). U6 proposes no replacement text.
- No subject rests on it. Blob `0666f1e8`, `## Untested` item 6: S19's `oracle-check.py` *"is not tested here; nothing was
  accepted on it"*; S19 is PARKED, and the K2 line says the oracle was offered *"as EVIDENCE for an arbiter, not as
  self-acceptance"*.
- Kernel text changes on FRICTION only when two or more profiles report it (§5, Harvest, second bullet). One profile reports
  U6.

The arbiter is asked to re-dispose U6 **in place** in `conjugal.dispositions.md`, with its own `arbiter:` line. The steward
writes nothing in that file and has not amended Conjugal's filing; U1 and U7 stay as ruled, and Conjugal is filing them as
R14 cards.

---

## 2026-10-07 — harvest 20261007T144742Z-c524590e (agent-bridge fifth filing, blob 3bc530be)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-07 | 20261007T144742Z-c524590e | agent-bridge | 3bc530beeccdb8385ad69ec9c3076868057a65e7 | r5 (unchanged) | code@r10 (unchanged) | 0 end-to-end; AFPM-MSG-DEBT-1 examined, tree-form (d) accepted under the arbiter's predicate but uncounted (Codex account parity absent, unmet commit-tip contract promise, D6 landing-receipt loss); HSI1 (f) producer-only; AFPM-MSG-1 parked and undelivered; AFPM-MSG-1N closed undelivered; DG1N keys on a different tree; window-opened-before-kernel=no | 4 | 0 | 0 | 0 | 1 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 1`,
`ledger_rows: 24`, `ledger_totals: FIT 147 · FRICTION 81 · BREAK 5 · N/A 0 · UNEXERCISED 82`. After it: 25 rows;
151 FIT · 81 FRICTION · 5 BREAK · 0 N/A · 83 UNEXERCISED; closed end-to-end stays 1 (conjugal, by its second-project
arbiter).

**§5 criterion 1 — projects with at least one closed end-to-end subject: 1 of the 5 the kernel requires** (conjugal
only, on S22 under its second-project arbiter); agent-bridge still counts 0. The filing declares 0 subjects and the
arbiter rules 0: AFPM-MSG-DEBT-1 is an examined delivery whose tree-identical merge can witness S22 test (d) under the
arbiter's predicate, but it earns no closure because resolving (d) does not discharge its missing Codex account
prerequisite (D1), its stricter declared commit-tip contract promise (D8) or its recorded landing-receipt continuity
failure (D6). HSI1's required check (f) is producer-only; AFPM-MSG-1 remained parked and undelivered; AFPM-MSG-1N
closed undelivered; DG1N's seat keys bind a different tree; K5PP's runtime closure rests on presence-only evidence.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); nothing
this round touches it.
**§5 criterion 3 does not start:** the immediately preceding ledger row is the 2026-10-06 arbiter row for steward
self-filing `conjugal` (blob `0666f1e8`, arbiter cloudvore), whose profile cell records `code@r9 (now r10; re-file
owed)` while this row records `code@r10`. §5 requires identical kernel and participating-profile content digests as
well as revisions across successive harvests, so the unchanged half is not established across this pair. Criterion 1
is also unmet, so the required fresh end-to-end evidence is absent.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`.
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has filed twice as
`AdversarialLLM` (header `project: adversarialllm`, filing stem and row cell `AdversarialLLM`); the ledger alias counts
one project. F1 persists: `tools/kernel-e2e.py` matches roster, filing and ledger names case-sensitively, so it still
prints `adversarialllm` under NEVER FILED, a matching defect and not factual non-filing; this round reconciled neither
the tool nor the roster key. Open filings left for other runs: steward self-filing `conjugal` reads STALE (blob
`5cf3436e`) and is not adjudicated by the steward (kernel §5); this round adjudicates only agent-bridge.

**What this round changed:** no spec text at all. Harvest `20261007T144742Z-c524590e` adjudicates agent-bridge's fifth
filing, blob `3bc530beeccdb8385ad69ec9c3076868057a65e7`, superseding the dispositions file's ruling on blob `f4a1cc37`
without withdrawing any of its 40 dispositions or its HEADER line. The §Request reading: tree-form delivery witnesses
S22 test (d) when the landing merge's tree equals the full keyed tree, the keyed candidate is the merge's second parent
and the keyed base its first parent (base an ancestor of candidate), a retained pre-merge remote observation names the
target at the keyed base within the requested 60 seconds with the merge pinned to the candidate head, and a retained
remote-tip/push witness establishes that the merge actually became a tip of the target — ancestry or containment alone
does not suffice, the 60 seconds describes this requested case and not a profile-wide deadline, and the reading does not
re-adjudicate Conjugal's S1, S12 or S13, whose dispositions stand. The sole census reclassification is K4 FIT →
INSTANCE-FAILURE: HSI1's completion relied on a relocated DONE sentinel in an unretained harness while its required (f)
stayed producer-only. The five proposal-bearing findings: W3's dispatch-preflight addition is rejected and the finding
ROUTED to an agent-bridge declaration-resolution and launcher bench, since K5 already requires the actual declared
revision; W4's whole-token comparison is rejected as profile text and ROUTED to the K5-SUBSTRING-1 checker bench, an
implementation repair; W5 is REJECTED because existing K1, declared-environment checks and static-key digest
authentication already reject producer-only (f); W6 is REJECTED because its "before the key started" cutoff would
exclude evidence a key lawfully executes or authenticates during its run; W8-a is REJECTED as already decided by the
profile's tree-identity definition, and W8-b is REJECTED because S22's tests are not an exhaustive replacement for
kernel and profile obligations. Ruled census: FIT 4 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 1; INSTANCE-FAILURE 18
separately (as filed: FIT 5 · UNEXERCISED 1 · INSTANCE-FAILURE 17), with a latent DEBT-1 commit-tip contract failure
recorded inside the already INSTANCE-FAILURE acceptance-evidence line and changing no census cell. Agent-bridge-local
evidence is attributed and UNVERIFIED; bus identities, the prior harvest's coverage and the quoted RECEIPT 3da63d1 claims
are VERIFIED. All eight carried routes stay open. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md` unchanged at
r10, 1,209 words. 46 `§` lines: 32 ADOPTED · 0 ADOPTED-CONDITIONAL · 4 REJECTED · 10 ROUTED, plus 9 `HEADER:` lines.
Dispositions: `adjudications/factory-kernel/agent-bridge.dispositions.md`, rewritten for blob `3bc530be` and superseding
its own ruling on blob `f4a1cc37` without withdrawing any disposition that ruling recorded.

## 2026-10-09 — harvest 20261009T234909Z-a08e5974 (adobe-ingester fourth filing, blob 2724e0a3)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-09 | 20261009T234909Z-a08e5974 | adobe-ingester | 2724e0a3b6b0ace15829e444bdb71fb6ba484b99 | r4 as filed (instance ADOPT r4); adjudicated against r5 (unchanged) | code@r4 as filed (instance ADOPT r4); adjudicated against r10 (unchanged) | 0 end-to-end; WO-PROD-PDF-INTAKE-IMPORT-CLOSURE-013 rev2 and -014 rev1 closed TIMEOUT_48H undelivered; -015 rev2 REVIEWING; WO-G0-A01 rev13 accepted pre-kernel and not counted; control generation reviewer-dispatch-start-claim-v1 consumed with its producer adjudicating (K1 INSTANCE-FAILURE); window-opened-before-kernel=no | 6 | 2 | 0 | 0 | 5 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 1`,
`ledger_rows: 25`, `ledger_totals: FIT 151 · FRICTION 81 · BREAK 5 · N/A 0 · UNEXERCISED 83`. After it: 26 rows;
157 FIT · 83 FRICTION · 5 BREAK · 0 N/A · 88 UNEXERCISED; closed end-to-end stays 1 (conjugal, by its second-project
arbiter). This row contributes zero unresolved BREAKs; the five historical BREAK verdicts are not five unresolved BREAKs.

**§5 criterion 1 — projects with at least one closed end-to-end subject: 1 of the 5 the kernel requires** (conjugal
only, on S22 under its second-project arbiter); adobe-ingester still counts 0. The filing declares 0 subjects and the
arbiter rules 0: WO-013 rev2 reached two valid Opus PASS reports and a noncountable duplicate Sonnet PASS, then closed
TIMEOUT_48H because the instance requires both Claude reports; WO-014 rev1 closed TIMEOUT_48H with no reviewer report;
WO-015 rev2 is still REVIEWING; WO-G0-A01 rev13 was accepted on reviews published before the kernel existed and is
excluded; the consumed control generation reviewer-dispatch-start-claim-v1 is a K1 role failure, not an acceptance.
**§5 criterion 2 remains MET** on the 2026-09-17 finding (`code`, `hardware-in-loop`, `measured-objective`); this
`code`-only filing adds no profile.
**§5 criterion 3 does not start:** the immediately preceding ledger row is the 2026-10-07 agent-bridge row, and the
kernel and `code.md` bytes are unchanged between that harvest and this one (r5 blob `6821c4c3`, r10 blob `5511ccb3`),
but unchanged bus bytes alone are insufficient: this filing reports running kernel r4 / code@r4 and contributes no fresh
end-to-end evidence meeting criteria 1 and 2, so the qualifying clock does not start.
**Criterion 4 has never started**; no owner ratification of the kernel appears in `RULINGS.md`; the owner's
dogfood and adoption directions there are not appended final-v1 ratification.
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has filed as
`AdversarialLLM`; F1 persists: `tools/kernel-e2e.py` matches roster, filing and ledger names case-sensitively, so it
still prints `adversarialllm` under NEVER FILED, a matching defect and not factual non-filing; this round reconciled
neither the tool nor the roster key. Open filings left for other runs: steward self-filing `conjugal` reads STALE (blob
`5cf3436e`) and is not adjudicated by the steward (kernel §5); this round adjudicates only adobe-ingester.

**What this round changed:** no spec text at all. Harvest `20261009T234909Z-a08e5974` adjudicates adobe-ingester's
fourth filing, blob `2724e0a3b6b0ace15829e444bdb71fb6ba484b99`, superseding the dispositions file's ruling on blob
`5e285849` (run 20260917T193405Z-ab7b8aef, spec commit `5d1d0d95`, dispositions commit `8e2144b1`) without withdrawing
any of its 21 dispositions or its HEADER line. The filing declares kernel r4 / code@r4 (the instance's recorded ADOPT)
and is adjudicated against the current r5 / r10 texts; that reading does not upgrade the instance's contract. Three
census reclassifications: K3 INSTANCE-FAILURE → UNEXERCISED, because a sequential Sonnet restart after a terminal
receipt does not establish simultaneous claimants and a claim store refusing a start is not itself a breach; P:code
claims INSTANCE-FAILURE → UNEXERCISED on the same evidence, because loss of an in-memory start allowance does not show a
claim named the wrong live holder; and K5 UNEXERCISED → INSTANCE-FAILURE, because Adobe's own `specs/adobe-ingester.md`
("MEASURED 2026-09-25") reports two product work orders inside this window with no profile declaration — attributed
evidence of a pre-work obligation failing, irrespective of later acceptance. Two corrections are routed to the adobe bus-spec
publisher: the stale `DOGFOOD-PENDING` / `ADOPT: not recorded` summary block and its 2026-09-20 note, and the r4
declaration pinned to the r5 blob `6821c4c3` when the r4 blob at `da4e920` is `79fc893c`. The two FRICTION lines are retained as `code`-profile
findings and their kernel REPLACES rejected: K2's register retirement is reported by no second profile and is ROUTED
to an adobe authority-register lifecycle bench; K12's product-share instrument rests on a dng-auto-processor ruling
candidate that is a proposal, not a kernel verdict line, and on a Magic Lantern proposal previously ROUTED, so it is
ROUTED to code product-share and cross-profile instrument benches with no §4 header field adopted. K8's FIT answers the
prior ruling's dormant-terminal INSTANCE-FAILURE for the sampled event without withdrawing it; the posture line is now
accepted by the bus parser in computed form, resolving the prior HEADER flag. The equal-window product share rose from
about 0.16 % (1 of 609) to 1.46 % (16 of 1,093); the last-72-hour zero is recorded as a recent stall, not a decline.
Ruled census: FIT 6 · FRICTION 2 · BREAK 0 · N/A 0 · UNEXERCISED 5; INSTANCE-FAILURE 5 separately (as filed: FIT 6 ·
FRICTION 2 · UNEXERCISED 4 · INSTANCE-FAILURE 6). Adobe-local evidence is attributed and UNVERIFIED; bus identities, the
prior harvest's binding and the quoted Adobe spec passages are VERIFIED. All six prior routes stay open (CF-K9 ADOPTED as evidence supporting its
interrupted-effect route); the proposal and
four Untested readings are ROUTED to adobe benches. Kernel unchanged at r5, 2,867 of 3,500 words; `code.md` unchanged at
r10, 1,209 words. 34 `§` lines: 19 ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 15 ROUTED, plus 8 `HEADER:` lines
(6 ADOPTED · 2 ROUTED). Dispositions: `adjudications/factory-kernel/adobe-ingester.dispositions.md`, rewritten for blob
`2724e0a3` and superseding its own ruling on blob `5e285849` without withdrawing any disposition that ruling recorded.

## 2026-10-13 — harvest 20261013T070405Z-d4564706 (adobe-ingester supplement, cloudvore third filing, dng-auto-processor fifth filing, mlv-app second filing)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-13 | 20261013T070405Z-d4564706 | adobe-ingester | efe2ed91306c5c957612b09b9a1f12e35de12dbf | r4 as filed; adjudicated against r5 unchanged | code@r4 as filed; adjudicated against r10, now r11 | 0 closed end-to-end; WO-015 rev2 TIMEOUT_48H without reviewer start; control rev3 opened; supplement only | 0 | 2 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-10-13 | 20261013T070405Z-d4564706 | cloudvore | d7bc3daf1a437237b156fcc33d4f2d92f2878c5d | r5 unchanged | code@r10 as filed; now r11 | 0 closed end-to-end; K132, K133 and K147 delivered packets, qualifying acceptance and exact-identity closure unestablished | 9 | 1 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-10-13 | 20261013T070405Z-d4564706 | dng-auto-processor | c9ce19d2a378974217ccd45347608cf3c091f180 | r5 unchanged | code@r10 as filed, now r11; measured-objective@r3 unchanged | 0 closed end-to-end; 0 declared kernel subjects; 14 route landings reported as mechanism evidence only | 5 | 0 | 0 | 0 | 7 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-10-13 | 20261013T070405Z-d4564706 | mlv-app | d39b6f712bf51d2627c8879c1da67ce6fa9a5931 | r5 unchanged | code@r10 as filed; now r11 | 0 closed end-to-end; S1 and S2 reported delivered, but undeclared profile, unbound contract and nontransferring model keys | 7 | 0 | 0 | 0 | 1 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before these rows: `closed_end_to_end: 1`,
`ledger_rows: 26`, `ledger_totals: FIT 157 · FRICTION 83 · BREAK 5 · N/A 0 · UNEXERCISED 88` (the arbiter's read-only
ledger reducer verified this baseline independently; the arbiter's own `kernel-e2e.py --json` run refused inside its
sandbox because its child produced no parseable filing rows, and that refusal was not treated as an empty fleet; the
orchestrator's and the Opus lint seat's runs in the harvest worktree at a5098ce returned this baseline). After them: 30 rows;
178 FIT · 86 FRICTION · 5 BREAK · 0 N/A · 96 UNEXERCISED (after adobe-ingester 27 rows, 157 · 85 · 5 · 0 · 88; after
cloudvore 28 rows, 166 · 86 · 5 · 0 · 88; after dng-auto-processor 29 rows, 171 · 86 · 5 · 0 · 95; after mlv-app 30
rows, 178 · 86 · 5 · 0 · 96); closed end-to-end stays 1 (conjugal, by its second-project arbiter). The four rows add
26 INSTANCE-FAILURE lines (0 + 10 + 8 + 8) to health reporting, never to ledger verdict totals. These rows contribute
zero unresolved BREAKs; the five historical BREAK verdicts are not five unresolved BREAKs.

**§5 criterion 1 — projects with at least one closed end-to-end subject: 1 of the 5 the kernel requires** (conjugal
only, on S22 under its second-project arbiter); all four rows contribute zero, and the parser's per-project MAX is
unchanged. The five claimed subjects receive zero credit: cloudvore K132 is real work with reproducible receipts but
has no K3 aggregate identity, its static-key authentication fails, its required Claude-seat completion remains
integrator-relay evidence and its exact-identity delivery is unestablished; cloudvore K133 has the same
identity/authentication/delivery failures and its closure violated the declared pin-and-planted-mutant rule, which the
later independent count check does not retrospectively satisfy; cloudvore K147 has better retained key telemetry but
the same identity/authentication/delivery failures; mlv-app S1 has no pre-work profile declaration or
acceptance-contract digest, its required model keys bind a different tree without a declared manifest, and
delivered-commit CI does not discharge the remaining contract; mlv-app S2 has the same disclosed declaration,
contract-binding and changed-tree key-transfer failures. Cloudvore's record commits each have exactly one parent, their
respective merge, but their trees differ from the reviewed merge trees; the retained local reflog witnesses pushes of
record commits, not keyed merges as target tips, and ancestry alone is insufficient under the recorded S22/S1
precedent. Conjugal S22's existing credit stands.
**§5 criterion 2 remains MET** under the recorded 2026-09-17 ruling (`code`, `hardware-in-loop`, `measured-objective`,
the latter two supplying the non-test-suite pair); this harvest adds no fresh non-code acceptance.
**§5 criterion 3 does not start:** these rows lack the required fresh end-to-end evidence, `code.md` r11 changes
participating-profile content and so resets any unchanged-content comparison, and four rows in one harvest are not
four successive harvests.
**Criterion 4 has never started**; no appended final-v1 owner ratification was established.
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has filed as
`AdversarialLLM`; F1 persists: `tools/kernel-e2e.py` matches roster, filing and ledger names case-sensitively, so its
verified filing is hidden by that case-mismatch and it is not a nonfiler; this round reconciled neither the tool nor
the roster key. Open filing left for another run: the steward's own `conjugal` filing reads STALE and is not
adjudicated by the steward (kernel §5); it requires its separate authorised arbiter. Cloudvore's revision 2 (blob
`54032fb4`, `origin/review/cloudvore-kernel-2026-10-10`) was never harvested — run 20261010T080404Z-b7065e9f stopped on
a provider weekly limit before landing — and its draft arbiter opinion is not a ruling of record; revision 3 supersedes
it wholesale and is the blob ruled on here.

**What this round changed: `profiles/code.md` r10 → r11, +18 words (1,209 → 1,227); nothing else.** The Subject
identity (K3) cell now opens "default component: the git tree OID of the candidate commit as it will be delivered,
after any merge with the delivery target; its identity is K3's `sha256` of that OID's lowercase hexadecimal text, with
no trailing newline;" (the old substring occurred once). The kernel is unchanged at r5, 2,867 of 3,500 words; every
profile's "Profile of ... r5" is unchanged, `measured-objective.md` stays r3, and no README revision token needed
replacement. The clarification is adopted on cloudvore's K3 FRICTION as singular `code`-profile friction: it selects
the outer SHA-256 without a terminal newline, preserves the prior Cloudvore ruling that bare tree OIDs do not prove the
aggregate identity, and does not retroactively repair receipts; the kernel single-component exception cloudvore
proposed is rejected because it contradicts K3's required outer digest. Seven census reclassifications, all cloudvore:
K4, K5 and K7 FIT → INSTANCE-FAILURE (the verified K118 ledger records the pre-repair parser crediting an echoed ACCEPT
despite the real REJECT; exact-identity acceptance evidence is incomplete; merge-plus-record ancestry and record-tip
pushes do not establish delivery of the keyed full-tree identity); P:code subject-identity and independent-key
FRICTION → INSTANCE-FAILURE (the existing complete-input and untouched-path requirements already reject the K121
manifest, which omitted acceptance inputs including BACKLOG.md; the existing requirement to authenticate by digest was
unmet when all three keys declined independent log rehashing); P:code acceptance-evidence and budgets FIT →
INSTANCE-FAILURE (contract completion unestablished; qualifying accepted/delivered totals corrected from 3 to 0).
Cross-filing outcomes: no kernel change — no new concrete BREAK and no same-clause FRICTION from two distinct profiles,
the historical cross-profile inventory friction having already produced the current K10 text and the hardware emulator
BREAK having been resolved in its profile; the K3 identity clarification adopted in `code.md`; cloudvore's
manifest-restriction REPLACES rejected as redundant and potentially broader than the actual intervening-range
condition (mlv-app's proposed manifest repair is valid only if complete inputs remain untouched; dng never declared
one) and its digest-recompute REPLACES rejected because it would prescribe the verification mechanism rather than
permit a trusted verification tool; dng's 13/14 contribution records retained as mechanism evidence, not a FRICTION
verdict, and routed to its independence-provenance bench; adobe's K12 actuator and adoption-latency findings retained as
singular measured `code` FRICTION and routed to the code product-share bench, the cross-profile instrument bench and an
R14 adoption-observability bench, with no mandatory profile gate adopted while the installed admission gate has no
measured effect window; adobe P1 and mlv-app's three R14 tooling remainders routed to the R14 owner and implementation
benches, preserving R14.3 and R14.7 rather than rewriting K12; cloudvore's "11 of 12" K147 evidence claim corrected to
10 of 11 exact plus one CRLF-reconstructible match. Headers: revision declarations remain historical facts (adobe's
r4/code@r4 preserved as declared and adjudicated against r5/r10, now r11); adobe's supplement cannot erase its
already-dispositioned October 9 predecessor (REJECTED as an incomplete replacement, with all October 9 dispositions and
routes preserved); dng's broad lineage withholding is not automatically required by Law 4; mlv-app's `claude, codex`
providers header exceeds its stated single-Anthropic filing provenance. Cloudvore facts the arbiter checked (receipts,
key messages, contracts, commit relationships, K108 READY at `ae2a44d`, the inventory fingerprint, the K147 file
digests, the posture tool's exit code) are VERIFIED; adobe, mlv-app and dng repository facts are ATTRIBUTED and
UNVERIFIED (the located dng checkout ends at July commit `de111a3c` and lacks `db197676`).
Per-file line counts: `adobe-ingester.dispositions.md`, rewritten for blob `efe2ed91` and superseding its ruling on
blob `2724e0a3` (34 `§` + 8 `HEADER:` lines, none withdrawn): 6 `§` lines (0 ADOPTED · 0 ADOPTED-CONDITIONAL ·
0 REJECTED · 6 ROUTED) plus 5 `HEADER:` lines (2 ADOPTED · 1 REJECTED · 2 ROUTED); ruled census FIT 0 · FRICTION 2 ·
BREAK 0 · N/A 0 · UNEXERCISED 0, INSTANCE-FAILURE 0 separately, as filed. `cloudvore.dispositions.md`, rewritten for
blob `d7bc3daf` and superseding its ruling on blob `c124fcd2` (23 `§` + 4 `HEADER:` lines, none withdrawn): 22 `§`
lines (13 ADOPTED · 0 ADOPTED-CONDITIONAL · 7 REJECTED · 2 ROUTED) plus 6 `HEADER:` lines (2 ADOPTED · 2 REJECTED ·
2 ROUTED); ruled census FIT 9 · FRICTION 1 · BREAK 0 · N/A 0 · UNEXERCISED 0, INSTANCE-FAILURE 10 separately (as
filed: FIT 14 · FRICTION 3 · UNEXERCISED 0 · INSTANCE-FAILURE 3). `dng-auto-processor.dispositions.md`, rewritten for
blob `c9ce19d2` and superseding its ruling on blob `489ad089` (46 `§` + 8 `HEADER:` lines, none withdrawn): 45 `§`
lines (38 ADOPTED · 1 ADOPTED-CONDITIONAL · 0 REJECTED · 6 ROUTED) plus 6 `HEADER:` lines (4 ADOPTED · 1 REJECTED ·
1 ROUTED); ruled census FIT 5 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 7, INSTANCE-FAILURE 8 separately, as filed.
`mlv-app.dispositions.md`, rewritten for blob `d39b6f71` and superseding its ruling on blob `db44322e` (41 `§` +
3 `HEADER:` lines, none withdrawn): 24 `§` lines (18 ADOPTED · 0 ADOPTED-CONDITIONAL · 0 REJECTED · 6 ROUTED) plus
5 `HEADER:` lines (3 ADOPTED · 2 REJECTED · 0 ROUTED); ruled census FIT 7 · FRICTION 0 · BREAK 0 · N/A 0 ·
UNEXERCISED 1, INSTANCE-FAILURE 8 separately, as filed. In all: 97 `§` lines (69 ADOPTED · 1 ADOPTED-CONDITIONAL ·
7 REJECTED · 20 ROUTED) plus 22 `HEADER:` lines (11 ADOPTED · 6 REJECTED · 5 ROUTED).

## 2026-10-16 — harvest 20261016T090409Z-078e6f76 (dng-auto-processor sixth filing, blob cce576ba)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-16 | 20261016T090409Z-078e6f76 | dng-auto-processor | cce576ba99229229d9dda4b2203154069703bdac | r5 unchanged | code@r11 as filed (instance map still declares r10); measured-objective@r3 unchanged | 0 closed end-to-end; 0 declared kernel subjects in the window (fifth window's count corrected to 1 declaration, 0 qualifying subjects); 11 route landings reported as mechanism evidence only | 3 | 0 | 0 | 0 | 9 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 1`,
`ledger_rows: 30`, `ledger_totals: FIT 178 · FRICTION 86 · BREAK 5 · N/A 0 · UNEXERCISED 96` (the arbiter's read-only
ledger reducer confirmed it; the arbiter's own `kernel-e2e.py --json` refused in its sandbox because its child produced
no filing rows, not an empty-fleet result; the orchestrator's run at bus base `d411647` returned this baseline). After
it: 31 rows; 181 FIT · 86 FRICTION · 5 BREAK · 0 N/A · 105 UNEXERCISED; closed end-to-end stays 1 (conjugal). The row
adds 8 INSTANCE-FAILURE lines (K9, K10, K11; P:code subject-identity, claims-audit, resource-terminals, delivery-target,
dispatch-preflight) to health only, never to ledger totals, and zero unresolved BREAKs.

**§5 criterion 1 — projects with at least one closed end-to-end subject: 1 of the 5 the kernel requires** (conjugal
only, on S22); this row contributes zero: the prepared 2026-10-09 declaration (fifth window) establishes no acceptance and is no qualifying subject, and the 11 route landings
lack a declared profile, recorded K3 digest and qualifying acceptance. **§5 criterion 2 remains MET** under the
2026-09-17 ruling (`code`, `hardware-in-loop`, `measured-objective`). **§5 criterion 3 does not start:** no fresh
end-to-end evidence, and one harvest is not two successive harvests. **Criterion 4 has never started.**
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has filed as
`AdversarialLLM`; F1 persists: `tools/kernel-e2e.py` matches names case-sensitively, so its verified filing is hidden
and it is not a nonfiler; neither the tool nor the roster key was reconciled. Open filing left for another run: the
steward's own `conjugal` filing reads STALE and is not adjudicated by the steward (kernel §5); it needs its separate
authorised arbiter.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 of 3,500 words; `code.md` unchanged at
r11 (`a31b27a7`); `measured-objective.md` unchanged at r3 (`4e8bcacc`). Cross-filing outcome: a single filing with
0 BREAK and 0 FRICTION, so no text question arose; INSTANCE-FAILURE counts toward health only (kernel §4). K3 and P:code
claims moved FIT → UNEXERCISED as filed (no observer stale-release exercise this window); K9 stays the adopted
registration/resume failure; the overwritten hosted-CI red interval (2 h 24 min, 2026-10-14) is recorded under K11 and
cross-referenced at delivery-target, counted once; the narrowed Law 4 withholding is accepted as responsive. Four routes
stay open (U8, independence-provenance, §a.u4, U6; U7 additionally conditional); newly routed: U9 to dng's
doctrine-consumer stewardship, and the stale code@r10 instance map (pinned `5511ccb3`) to its authorised maintainer.
Posture: POSTURE-NOT-R9-COMPUTED. **Declaration correction:** the filing's case-insensitive sweep found one
`K5-DECLARATION.json` dated 2026-10-09 inside the fifth window, so the prior dispositions' §K5/§IF15 premise of 0 declarations in a
third consecutive window is superseded by 1 declaration, 0 qualifying subjects; the 2026-10-13 row and the prior dispositions stay in history
unedited, and no closure credit changes. Dng repository facts remain ATTRIBUTED and UNVERIFIED; bus-side blobs and the
ledger baseline are VERIFIED.
Per-file line counts: `dng-auto-processor.dispositions.md`, rewritten for blob `cce576ba` and superseding its ruling on
blob `c9ce19d2` (45 `§` + 6 `HEADER:` lines, none withdrawn; only the §K5/§IF15 zero-declaration premise superseded):
46 `§` lines (38 ADOPTED · 1 ADOPTED-CONDITIONAL · 0 REJECTED · 7 ROUTED) plus 10 `HEADER:` lines (8 ADOPTED ·
0 REJECTED · 2 ROUTED); ruled census FIT 3 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 9, INSTANCE-FAILURE 8
separately, as filed.

## 2026-10-17 — harvest 20261017T103430Z-1407b1ae (AdversarialLLM third filing, blob 16259d89)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-17 | 20261017T103430Z-1407b1ae | AdversarialLLM | 16259d89df03ad4effc8ea00c2b678b9319d9713 | r5 (unchanged) | code@r10 as declared; bus code@r11 unchanged | 0 closed end-to-end; 1 examined lineage SLICE-1E-R/R2; late K5 declaration; window-opened-before-kernel=no | 0 | 0 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `python tools/kernel-e2e.py --json`. Before this row: `closed_end_to_end: 1`,
`ledger_rows: 31`, `ledger_totals: FIT 181 · FRICTION 86 · BREAK 5 · N/A 0 · UNEXERCISED 105` (orchestrator's run at
bus base `9b26e44f`). After it: 32 rows; totals unchanged at 181 FIT · 86 FRICTION · 5 BREAK · 0 N/A · 105 UNEXERCISED,
because this row adds 0 to every verdict cell; closed end-to-end stays 1 (conjugal). The row adds 1 INSTANCE-FAILURE
(K5, ruled by the arbiter; 0 INSTANCE-FAILURE lines submitted) to health only, never to ledger totals, and zero
unresolved BREAKs. harvest-status before this run: 10 filings, open=2 (AdversarialLLM STALE, conjugal STALE).

**§5 criterion 1 — projects with at least one closed end-to-end subject: 1 of the 5 the kernel requires** (conjugal
only, on S22); this row contributes zero: SLICE-1E-R and its replacement SLICE-1E-R2 (#264 closed, #268 squash
`136e8bec`) are one examined lineage whose K5 declaration (2026-10-11T19:07:12Z) came after work started (package
commit 18:55:55Z, implementation start 18:46:46Z), so it is no qualifying subject. **§5 criterion 2 remains MET** under
the 2026-09-17 ruling (`code`, `hardware-in-loop`, `measured-objective`). **§5 criterion 3 does not start:** no fresh
end-to-end evidence meeting criterion 1. **Criterion 4 has never started.**
**Members due — 1 project has NEVER filed:** `salesforce-tools`. Roster member `adversarialllm` has now filed three
times as `AdversarialLLM`; F1 persists: `tools/kernel-e2e.py` matches names case-sensitively, so its verified filings
are hidden and it is not a nonfiler; neither the tool nor the roster key was reconciled. Open filing left for another
run: the steward's own `conjugal` filing reads STALE and is not adjudicated by the steward (kernel §5); it needs its
separate authorised arbiter.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 of 3,500 words (`6821c4c3`); `code.md`
unchanged at r11 (`a31b27a7`); the subject is graded against its declared `code@r10`, and a corrected-shape re-filing
against `code@r11` is owed. A single filing with 0 BREAK and 0 FRICTION, so no amendment basis arose; the K7 squash question is answered by existing
text (agent-bridge §W8-a/§Request). Key rulings: K5 is
INSTANCE-FAILURE for this window (declaration after work started; the replacement row and squash message do not cure
it); K6 gets a narrow attributed answer (the Codex approval bound to `3a1ac9c6` is the distinct-class key, the Claude
leg corroboration only, proving neither end-to-end credit nor every code-profile requirement); K7's tree-equal squash
is ADOPTED-CONDITIONAL on a retained delivery witness that the authorized squash became the integration target's tip,
reading agent-bridge §Request's two-parent predicate as sufficient for its merge form, not universal; the open F-01
SHOULD is routed to AdversarialLLM's bound-contract bench (APPROVE waives no binding requirement); the R12.3 review floor is routed to
AdversarialLLM's board authority (the steward sets no floor); the topbuilder user-level hook card is routed for runtime
applicability; the agent-bridge W5-W8 line is REJECTED for its automatic delivery-failure reading (its no-master-push restriction
and receipt-attribution stance are preserved; a keyed commit never becoming master tip does not alone fail tree-form
delivery; §K7's witness and §W8-b apply). Filing-shape HEADER defects: no K1–K12 or `P:code`
verdict lines (missing lines are not UNEXERCISED; card N-A is not kernel N/A), health not in §4's ordered-pair form
(ruled `assurance=UNSATISFIED operability=UNEVALUABLE`), posture `POSTURE-NOT-R9-COMPUTED`. Bus facts (`8e1321b`,
`f0e1e9f`, `cos-feedback/adversarialllm/*`, TRAPS 27901-27908, R12.3) are VERIFIED; AdversarialLLM repository, receipt,
PR, model-execution and delivery facts remain ATTRIBUTED and UNVERIFIED (repository unreachable on this machine).
Per-file line counts: `AdversarialLLM.dispositions.md`, rewritten for blob `16259d89` and superseding its ruling on
blob `81dbaec3` (67 `§` + 9 `HEADER:` lines, none withdrawn): 23 `§` lines (18 ADOPTED · 1 ADOPTED-CONDITIONAL ·
1 REJECTED · 3 ROUTED) plus 10 `HEADER:` lines; ruled census FIT 0 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 0,
INSTANCE-FAILURE 1 separately (K5; 0 submitted).

---

## Steward routing — 2026-10-17, arbitration requested on the current blob (Conjugal, interim steward; routing only, no verdict, no ledger row)

The 2026-10-07 routing above names blob `04e8ce5d` (part 1). The filing has moved twice since, both commits on the same
ref: `91be742` (part 1 corrected) and `eb8432e` (part 2, withdrawals). Re-derive with
`python tools/harvest-status.py factory-kernel`; at bus `77040a3` it reads:

- filing `conjugal`, status **STALE**, blob `5cf3436ed2543fa2c0a9550f80a88c121f548368`, ref
  `origin/review/conjugal-kernel-2026-10-07`, tip `eb8432e1d46edae4a8bf87e235cc038360b18e8b`, committed 2026-10-07.
- Every other filing on this subject reads HARVESTED. This is the only open filing, and it has waited **10 days**
  with no arbiter answer. The earlier routings waited 18 days (2026-09-18) and 10 days (2026-09-26).

**Decision needed (the arbiter's, not the steward's).** One replacement `adjudications/factory-kernel/conjugal.dispositions.md`
for blob `5cf3436e` that:
1. rules each finding line and each `## Untested` item of the filing, in the line format kernel §5 uses;
2. rules the subject claims: S1 (C5, answered by the declared target's reflog) and S34 (new) are claimed; S25, S26, S27,
   S29, S30 and S31 are withdrawn from credit by the filer; S22's existing credit is not re-claimed;
3. re-disposes U6 in place, as the 2026-10-07 U6 re-routing above asks.

**How to record the verdict.** Header lines `filing_blob: 5cf3436ed2543fa2c0a9550f80a88c121f548368`, `filing_ref:`,
`spec_commit:`, `harvested_by:` and an `arbiter:` line naming the arbiter's project, model and seats, as the 2026-10-06 file
does. Commit it on `review/<arbiter>-arbitrates-conjugal-2026-10-17`, then fast-forward `master`; never force. The harvest
tool flips the filing to HARVESTED once that file's `filing_blob` equals the current blob. The steward then appends the
ledger row and never edits the dispositions file.

**Arbiter of record: cloudvore** (wrote the rulings on blobs `3a36f3e6` and `0666f1e8`); asked directly on 2026-10-17.
**Fallback, if cloudvore declines or has not answered by 2026-10-24:** any non-filing member with a HARVESTED filing on this
subject (agent-bridge, mlv-app, airmypc, dng-auto-processor, adobe-ingester, AdversarialLLM) may take it. The owner is the
alternate under kernel §5 as written. `ruling-candidates/self-filing-arbitration-is-addressed-and-timed-r1.md` proposes
making this request and its fallback mechanical. Conjugal's §5 criterion-1 delta stays 0 until a ruling lands.

---

## Harvest 2026-10-17 (arbiter cloudvore) — steward ledger row for the steward's own re-filing (blob 5cf3436e)

Appended at end of file; this ledger is byte-append-only. No Conjugal runner run id: `conjugal` is in the runner's
`exclude_filings` (kernel §5), and the runner now reports `STEWARD-ROW-OWED conjugal 5cf3436e...` on every tick because
the filing reads HARVESTED. The arbiter of record named by the steward routing of 2026-10-17 above (bus `54278a8`) is
cloudvore; its ruling, `adjudications/factory-kernel/conjugal.dispositions.md` (`arbiter: cloudvore`, `filing_blob:
5cf3436e`), landed on master at bus `dd6fd8d` ahead of this row. The ledger is steward-written (kernel §5); the
dispositions are not, and this row edits nothing in them.

Verdict counts below are the arbiter's ruled census of the filing's `K` and `P:` lines at blob `5cf3436e`, as earlier rows
record a reclassification: K9 FIT; `P:code resource-terminals` filed "FIT (not exercised)", reclassified FIT;
`P:code human-gates` filed "FIT (window) / INSTANCE-FAILURE (S25, S26, carried)", reclassified FRICTION. That gives
2 FIT, 1 FRICTION, 0 BREAK, 0 N/A, 0 UNEXERCISED, plus 6 INSTANCE-FAILURE (K5, K7, K12, subject-identity,
acceptance-evidence, budgets) that count to health, not to the ledger. The arbiter's own counts: 9 finding lines
7 ADOPTED · 0 ADOPTED-CONDITIONAL · 2 REJECTED (both reclassified) · 0 ROUTED; 0 `## Untested` items in this blob, the 8
items of the `0666f1e8` ruling restated, with U6 re-disposed in place (REJECTED, no kernel text change) and U1, U7 still
routed to the owner.

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-10-17 | no runner run (steward-excluded filing); arbiter harvest 2026-10-17, bus dd6fd8d | conjugal | 5cf3436ed2543fa2c0a9550f80a88c121f548368 | r5 (unchanged) | code@r10 (now r11; re-file owed on next subjects) | 2 closed end-to-end (S22, S34); S1 refused (K7: tree was the target tip only before acceptance); S25-S27, S29-S31 withdrawn, withdrawals accepted; S12, S13 zero | 2 | 1 | 0 | 0 | 0 | 0 submitted (6 INSTANCE-FAILURE to health) | cloudvore (Claude Opus 5.5 drafting seat + two non-author verification seats + a confirmation seat, integrator session c0424b03; second-project arbiter per kernel section 5, not the steward) |

**Conditions.** C5 (S1) is not discharged and, on the reflog evidence, cannot be by a later filing for tree `721e4b15`.
C1-C4 are answered by withdrawal; the carve-out (a re-key at the original keyed commit, binding that tree, with no merge or
push after it) is accepted, and a re-keyed subject still needs an arbiter other than the steward.

**§5 criterion 1 — conjugal now has 2 closed end-to-end subjects (S22, S34); the project count does not move** (conjugal
already counted). **K9 landing instruction, replacing the 2026-10-06 note:** bus `665b4566` retired
`tools/conjugal-reference/resumability-check.py`, and `hooks/pre-push-no-unpinned-tool.py` refuses a new copy of that
census family, so no copy is landed with this row. The arbiter's two instance NOTEs (the K7 detector reports
`AT-IDENTITY` without reading acceptance time; candidate trees pushed before their key rounds) are Conjugal's, not the
ledger's.

Derived, not asserted. Re-run: `python tools/harvest-status.py factory-kernel` and `PYTHONUTF8=1 python tools/kernel-e2e.py --json`.

## 2026-11-26 — harvest 20261126T034953Z-a940765d (adobe-ingester re-run 2026-11-10, blob b186075d; dng-auto-processor tenth filing, blob 1ca87429; mlv-app refile 2026-11-01, blob 29f76cbd)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-11-26 | 20261126T034953Z-a940765d | adobe-ingester | b186075d6514493309548f0448bc43f5463dccd7 | r5 unchanged | code@r11 unchanged | 0 closed end-to-end; 3 reported product deliveries | 9 | 0 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-11-26 | 20261126T034953Z-a940765d | dng-auto-processor | 1ca874291bddb957ff85f8ce6c45b9d607ac20f7 | r5 unchanged | code@r11; measured-objective@r3 unchanged; instance map r10 | 0 closed end-to-end; 3 route landings; tenth-window census only | 4 | 0 | 0 | 0 | 7 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-11-26 | 20261126T034953Z-a940765d | mlv-app | 29f76cbdc1e4c82cea93117806863e3c77bdda8d | r5 unchanged | code@r11 unchanged | 0 closed end-to-end; 3 reported deliveries; S3 identity link only | 5 | 0 | 0 | 0 | 1 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `PYTHONUTF8=1 python tools/kernel-e2e.py --json`. Before this run: `closed_end_to_end: 2`
(conjugal), `ledger_rows: 33`, `ledger_totals: FIT 183 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 105`
(orchestrator's run at bus base `31049268`; the arbiter's own `kernel-e2e.py --json` refused in its sandbox because its
child attempted a prohibited fetch, and its re-run of the unchanged logic with `--no-fetch` on that child returned the
same baseline). After these rows: 36 rows; 201 FIT · 87 FRICTION · 5 BREAK · 0 N/A · 113 UNEXERCISED (183+9+4+5 = 201;
105+0+7+1 = 113; FRICTION, BREAK and N/A do not move, because the three rows add 0 to each); closed end-to-end stays 2
(conjugal). The rows add INSTANCE-FAILURE lines to health only, never to ledger totals: adobe-ingester 9 (K1, K2, K5,
K9, K10, K11, K12; P:code determinism-class, human-gates), dng-auto-processor 9 (K2, K9, K10, K11; P:code
subject-identity, claims-audit, resource-terminals, delivery-target, dispatch-preflight), mlv-app 10 (K2, K3, K4, K5,
K8, K10, K11, K12; P:code subject-identity, acceptance-evidence). Zero unresolved BREAKs. harvest-status before this
run: 10 filings, open=3 (adobe-ingester STALE, dng-auto-processor STALE, mlv-app STALE).

**Steward K12 accountability.** No factory-kernel harvest ran between 2026-10-17 and 2026-11-24 (Conjugal harvest
`receipts.jsonl`; the cause before 2026-11-24 was not traced in this run). The two runs of 2026-11-24
(20261124T043646Z-e8289681 and 20261124T052139Z-b74f9897) stopped because the signed-in Codex account could not serve
`gpt-6-astra` (the second run's probes also refused `gpt-5.6-sol`); that is model availability, not demonstrated quota
exhaustion. This run's probes at 2026-11-26T03:52Z found
`gpt-6-astra` and `gpt-6.1-sol` available. Model availability explains the two failed runs, not the silence before
them. Filings waited: dng-auto-processor's seventh to tenth (from 2026-10-23), mlv-app's 2026-10-15 and 2026-11-01, and
adobe-ingester's 2026-11-10. This is a steward operational failure. The steward does not grade it and writes no
disposition on itself: it is routed to a non-steward arbiter (cloudvore, the arbiter of record for Conjugal's filings)
or the owner. dng-auto-processor's historical K12 FIT for the 2026-10-16 harvest stays true for that harvest only.

**§5 criterion 1 — projects with at least one closed end-to-end subject: still 1 of the 5 the kernel requires**
(conjugal); this harvest adds 0 closed subjects. adobe-ingester's three reported deliveries fail role separation (K1)
and pre-work binding (K5); dng-auto-processor declared no kernel subject in the window; mlv-app claims none end-to-end,
and S3 gets identity-link credit only.
**Coverage — 1 fleet project has NEVER filed:** `salesforce-tools`. `kernel-e2e.py` `never_filed` also lists
`adversarialllm`; that is the case-sensitivity defect in its roster, not a nonfiler: AdversarialLLM has filed and is
HARVESTED.
**Kernel §7 item 5 is stale and is not edited here.** The arbiter observed that "The kernel has never been run end to
end" no longer matches the ledger's 2 closed subjects. It is NOT edited in this harvest: no concrete BREAK or two-profile
FRICTION establishes a §5 amendment. The factual reconciliation is routed to the steward with the existing independent
Conjugal adjudication; the line is not presented as accurate, and it supplies no ground for finalisation.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 of 3,500 words (`6821c4c3`); `code.md`
unchanged at r11 (`a31b27a7`); `measured-objective.md` unchanged at r3 (`4e8bcacc`). No BREAK was submitted or
established, and no two-profile FRICTION exists. Two FRICTION lines were reclassified INSTANCE-FAILURE (adobe-ingester
K2, against `code` Human gates: the register was not reachable from the product checkout; dng-auto-processor
tenth-filing K2, against `code` Human gates and Resource terminals: the escalation stayed in receipts reported as
reaching no one). adobe-ingester's P1 (a
fail-closed gate blocking its own repair) is routed to a `code` bounded-gate-repair bench, not adopted. Cross-filing:
all three filings fail current account-bound inventory (K10), routed to the fleet inventory/schema/launcher bench
(`specs/machine-inventory-schema.md` omits `probed_under`; `tools/probe-machine-inventory.sh` defaults `PROBE_IDENTITY`
to `unknown`); adobe-ingester and dng-auto-processor keep K9 failures while mlv-app's K9 is UNEXERCISED, which is not
corroborating failure; adobe-ingester's K8 FIT and mlv-app's K8 failure concern different implementations and neither
defeats the other. Bus-side blobs, spec pins and the ledger baseline are VERIFIED; filer-repository and machine-local
facts remain ATTRIBUTED and UNVERIFIED.
Per-file line counts: `adobe-ingester.dispositions.md`, rewritten for blob `b186075d` and superseding its ruling on blob
`efe2ed91` (6 `§` + 5 `HEADER:` lines, none withdrawn): 24 `§` lines (20 ADOPTED · 0 ADOPTED-CONDITIONAL · 1 REJECTED ·
3 ROUTED) plus 6 `HEADER:` lines (4 ADOPTED · 2 REJECTED · 0 ROUTED); ruled census FIT 9 · FRICTION 0 · BREAK 0 ·
N/A 0 · UNEXERCISED 0, INSTANCE-FAILURE 9 separately (filed FIT 9 · FRICTION 1, INSTANCE-FAILURE 8).
`dng-auto-processor.dispositions.md`, rewritten for blob `1ca87429` and superseding its ruling on blob `cce576ba`
(46 `§` + 10 `HEADER:` lines, none withdrawn): 209 `§` lines (152 ADOPTED · 6 ADOPTED-CONDITIONAL · 1 REJECTED ·
50 ROUTED), of which 55 answer the tenth filing and 154 answer the carried ninth (54), eighth (52) and seventh (48)
filings, blobs `94a01ff3`, `ac626991` and `27aeb992`, never harvested on their own; plus 9 `HEADER:` lines (7 ADOPTED ·
0 REJECTED · 2 ROUTED); ruled census, tenth-filing lines only, FIT 4 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 7,
INSTANCE-FAILURE 9 separately (filed FIT 4 · FRICTION 1 · UNEXERCISED 7, INSTANCE-FAILURE 8). `mlv-app.dispositions.md`,
rewritten for blob `29f76cbd` and superseding its ruling on blob `d39b6f71` (24 `§` + 5 `HEADER:` lines, none
withdrawn; the 2026-10-15 copy, blob `780c2f23`, was never harvested and its carried items are answered here): 45 `§`
lines (38 ADOPTED · 1 ADOPTED-CONDITIONAL · 0 REJECTED · 6 ROUTED) plus 8 `HEADER:` lines (7 ADOPTED · 0 REJECTED ·
1 ROUTED); ruled census FIT 5 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 1, INSTANCE-FAILURE 10 separately, as filed.

## 2026-11-27 — harvest 20261127T063423Z-087a16a8 (dng-auto-processor eleventh filing, blob b170251f)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-11-27 | 20261127T063423Z-087a16a8 | dng-auto-processor | b170251fbabd8c53c035e87b66550a20d21a8ae8 | r5 unchanged | code@r11; measured-objective@r3 unchanged; instance map code@r10 | 0 closed end-to-end; 26 mechanism landings | 5 | 0 | 0 | 0 | 6 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `PYTHONUTF8=1 python tools/kernel-e2e.py --json`. Before this run: `closed_end_to_end: 2`
(conjugal), `ledger_rows: 36`, `ledger_totals: FIT 201 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 113`
(orchestrator's run at bus base `94ea54d1`; the arbiter's re-run of the unchanged logic with `--no-fetch` on its child
returned the same baseline). After this row: 37 rows; 206 FIT · 87 FRICTION · 5 BREAK · 0 N/A · 119 UNEXERCISED (201+5 =
206; 113+6 = 119; FRICTION, BREAK and N/A do not move, because the row adds 0 to each); closed end-to-end stays 2
(conjugal). The row adds 10 INSTANCE-FAILURE lines to health only, never to ledger totals: K2, K8, K9, K10, K11; P:code
subject-identity, claims-audit, resource-terminals, delivery-target, dispatch-preflight. Zero unresolved BREAKs.
harvest-status before this run: 10 filings, open=1 (dng-auto-processor STALE).

**Steward K12 accountability: unchanged.** The steward operational failure of about 40 days recorded in the 2026-11-26
section stays routed to cloudvore or the owner; the steward does not grade it. dng-auto-processor's K12 FIT in this
filing is recorded as filed, on the verified tenth-blob disposition, and is not steward performance credit; the
seven-day wait of the tenth filing and the 34-day wait of the seventh stay recorded.

**Coverage — 1 fleet project has NEVER filed:** `salesforce-tools`. `kernel-e2e.py` `never_filed` also lists
`adversarialllm`; that is the case-sensitivity defect in its roster, not a nonfiler: AdversarialLLM has filed and is
HARVESTED. This harvest adds 0 closed end-to-end subjects: the fleet total stays 2, both conjugal, in one qualifying
project. dng-auto-processor declared no kernel subject in the window; its 26 route landings are mechanism evidence only.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 words (`6821c4c3`); `code.md` unchanged
at r11 (`a31b27a7`); `measured-objective.md` unchanged at r3 (`4e8bcacc`). No BREAK was submitted or established, no
cross-profile FRICTION exists, and existing requirements cover the accepted instance failures. One verdict was
reclassified: dng-auto-processor's P:code human-gates, filed INSTANCE-FAILURE, is ruled FIT scoped to channel naming
alone, because the quoted requirement is naming an owner-facing channel, which the filing establishes; the failed
delivery (21 of 21 pushes not sent, as attributed) stays K2 and U15 evidence, and no FRICTION or REPLACES is invented. dng's K2 stays INSTANCE-FAILURE, retained under K2's own escalation duty rather than under the Human gates naming requirement cited for it in the 2026-11-26 section.
Kernel §7 item 5 stays factually stale and is not edited; its existing reconciliation route stays open. Cross-filing:
K10 is convergent with adobe-ingester, mlv-app, cloudvore and agent-bridge, and stays with the fleet
inventory/schema/launcher bench and project dispatch maintainers; it concerns implementing existing text, not a kernel
amendment. One singular new route: fleet account-parity tooling, `tools/check-account-parity.py`, with dng dispatch
maintainers, on stale-input false alignment (the filing attributes an aligned result printed while the desktop and CLI
were on different accounts; the bus checker compares stored identifiers without a freshness check and always exits zero,
and its identity with the hook installed on the dng machine is unverified). dng's K9 failure is convergent with adobe-ingester, agent-bridge and airmypc (durable resumption; their continuity maintainers' benches). dng's K8 failure, like mlv-app's, diverges from adobe-ingester's and cloudvore's successful parking, and its K9 failure from cloudvore's and magic-lantern's scoped FIT, without a contradictory invariant; no profile wins. Bus-side blobs, spec pins and the ledger baseline are VERIFIED;
filer-repository and machine-local facts remain ATTRIBUTED and UNVERIFIED.
Per-file line counts: `dng-auto-processor.dispositions.md`, rewritten for blob `b170251f` and superseding its ruling on
blob `1ca87429` (209 `§` + 9 `HEADER:` lines, none withdrawn; every open route stays open): 78 `§` lines (54 ADOPTED · 2
ADOPTED-CONDITIONAL · 1 REJECTED · 21 ROUTED) plus 13 `HEADER:` lines (11 ADOPTED · 0 REJECTED · 2 ROUTED); no carried
lines; ruled census FIT 5 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 6, INSTANCE-FAILURE 10 separately (filed FIT 4 ·
UNEXERCISED 6, INSTANCE-FAILURE 11).

## 2026-12-06 — harvest 20261206T170427Z-12943300 (dng-auto-processor twelfth filing, blob 4b393e3f)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-12-06 | 20261206T170427Z-12943300 | dng-auto-processor | 4b393e3f363f92b1c4c6283f6275dac2d82b4d54 | r5 unchanged | code@r11; measured-objective@r3 unchanged; instance map code@r10 | 0 closed end-to-end; 16 mechanism landings | 5 | 0 | 0 | 0 | 6 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `PYTHONUTF8=1 python tools/kernel-e2e.py --json`. Before this run: `closed_end_to_end: 2`
(conjugal), `ledger_rows: 37`, `ledger_totals: FIT 206 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 119`
(orchestrator's baseline; the arbiter's direct invocation refused because its child returned no filing rows, and its
independent run of the read-only ledger reducer with a recount of this file returned the same baseline). After this
row: 38 rows; 211 FIT · 87 FRICTION · 5 BREAK · 0 N/A · 125 UNEXERCISED (206+5 = 211; 119+6 = 125; FRICTION, BREAK and
N/A do not move, because the row adds 0 to each); closed end-to-end stays 2 (conjugal). The row adds 10
INSTANCE-FAILURE lines to health only, never to ledger totals: K2, K8, K9, K10, K11; P:code subject-identity,
claims-audit, resource-terminals, delivery-target, dispatch-preflight. Zero unresolved BREAKs. harvest-status before
this run: 10 filings, open=1 (dng-auto-processor STALE).

**Steward K12 accountability: unchanged.** dng-auto-processor's K12 FIT in this filing is recorded as filed. The
interval it cites is verified on the bus (eleventh filing's ref commit 2026-11-27T05:52:39Z to its dispositions commit
06:54:17Z: 1 h 1 m 38 s), and "fastest" stays the filing's characterisation: it is not steward performance credit. The
steward operational failure of about 40 days recorded in the 2026-11-26 section stays routed to cloudvore or the owner;
the steward does not grade it.

**Coverage — 1 fleet project has NEVER filed:** `salesforce-tools`. `adversarialllm` is the known case-sensitive roster
mismatch, not a nonfiler: AdversarialLLM has filed. This harvest adds 0 closed end-to-end subjects: the fleet total
stays 2, both conjugal, in one qualifying project. dng-auto-processor declared no kernel subject in the window; its 16
route landings are mechanism evidence only.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 words (`6821c4c3`); `code.md` unchanged
at r11 (`a31b27a7`); `measured-objective.md` unchanged at r3 (`4e8bcacc`). No concrete BREAK or cross-profile FRICTION
establishes a §5 amendment, and existing requirements cover the instance failures. No verdict was reclassified: all 21
match the eleventh filing's ruled verdicts. Kernel §7 item 5 stays stale; its existing reconciliation route stays open.
Bus-history correction: the filing says the four most recent `TRAPS.md` commits are four boards' new traps, 46–58 days after R14.1 took effect; the bus
shows the last four commits (`6c5e6183`, `94ea54d1`, `459e173f`, `8d6b614b`) come from **three boards** (adobe-ingester,
context-ultra-salesforce twice, cloudvore), **50.09–57.79 days** after R14.1 became effective at `0c788901`
(2026-10-07T00:16:29Z). Those four are not the whole record: at base, `git log 0c788901..4a372400 --no-merges -- TRAPS.md` lists 63 commits (62 adding lines only) from at least ten boards. Among them are dng-auto-processor (15) and this steward, conjugal (3), including its own automated harvest commit `5774eb14` of 2026-10-16, which appended a new TRAP entry. The steward records its own appends as R14.1 noncompliance, not as precedent. R14.1's card requirement stays binding despite tolerated appends and pending freeze
enforcement, so the over-escalation leg the filing adds to K2 is unproved; K2 stays INSTANCE-FAILURE on the
delivery-failure leg, and neither over-escalation nor a false-report finding follows solely from unread history.
Cross-filing: K10 is convergent with adobe-ingester, mlv-app, cloudvore and agent-bridge, and stays with the fleet
inventory/schema/launcher bench and project dispatch maintainers; K9 is convergent with adobe-ingester, agent-bridge
and airmypc, and stays with project continuity maintainers. These are implementation failures, not amendment grounds.
dng's and mlv-app's capacity failures diverge from adobe-ingester's and cloudvore's parking FIT, and dng's continuity
failure from cloudvore's and magic-lantern's scoped FIT; the capacity and continuity benches retain their conditions,
with no invariant conflict and no winning profile, and UNEXERCISED findings provide no corroboration. Singular: dng's
two independence predicates stay conditional at its independence-provenance bench; stale-account evidence stays with
fleet account-parity tooling and dng dispatch maintainers; the token matcher is a local reporting repair; U17 goes to
the dng owner/register bench. No new fleet-wide rule and no new fleet route; the new U17 and U18 are routed to existing dng benches. Untested routes are preserved: outcome,
delayed-outcome, posture, doctrine-consumer, instance-map, independence, owner/register, escalation-delivery, hosted-CI
causality and scheduler-forensics, which U18 extends. Conjugal's dispositions remain cloudvore's independent ruling;
this harvest neither re-adjudicates them nor credits steward conduct. AdversarialLLM's existing filing supplies
coverage, not an additional dng-specific test. Bus-side blobs, spec pins and the ledger baseline are VERIFIED;
filer-repository and machine-local facts remain ATTRIBUTED and UNVERIFIED.
Per-file line counts: `dng-auto-processor.dispositions.md`, rewritten for blob `4b393e3f` and superseding its ruling on
blob `b170251f` (78 `§` + 13 `HEADER:` lines, none withdrawn; every open route stays open): 82 `§` lines (57 ADOPTED · 2 ADOPTED-CONDITIONAL · 0 REJECTED · 23 ROUTED) plus 16 `HEADER:` lines (14 ADOPTED · 0 REJECTED · 2 ROUTED); no carried
lines; ruled census FIT 5 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 6, INSTANCE-FAILURE 10 separately, as filed.

---

## Steward self-filing routed — 2026-12-08 (Conjugal, interim steward)

Appended at end of file; this ledger is byte-append-only. No ledger table row is added here (no
harvest has completed for this filing).

`origin/review/conjugal-kernel-2026-12-07` (tip `0d94008d`, filing blob `0da1ed6a`, 23 findings)
is the steward's re-file against kernel r5 / `code@r11` covering the `2026-10-07..2026-12-07`
window. It supersedes `origin/review/conjugal-kernel-2026-10-07` (blob `5cf3436e`), proposes zero
edits to `specs/fleet-factory-kernel.md` (preserving Kernel r5 finalisation stability), submits
five `P:code` `FRICTION` / `REPLACES:` proposals paired with the zero-authority candidate
`ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md`, withdraws an earlier
false timestamp-gap claim against `tools/factory/delivery-at-identity.py@b0d1bf52ce39`, reports
the still-owed `check-ordering.py` Outcome-table grammar gap (`K5 INSTANCE-FAILURE`) and host
pattern-kill cleanup gap (`P:code claims INSTANCE-FAILURE`), and separates K10/K11/K12 bus-tooling
fixes with unit tests onto `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`).

**Routing, per Kernel §5.** The steward may not rule on its own filing. **Arbiter named:
`cloudvore`** (external arbiter of record on `conjugal.dispositions.md`, bus `dc2a719` and
2026-10-17); **alternate: the owner**. The steward's runner excludes `conjugal` as `SELF-FILING`;
once `cloudvore`'s or the owner's `adjudications/factory-kernel/conjugal.dispositions.md` lands,
the steward will append the derived ledger row here.

**Sibling 2026-12-07 filings queued for steward harvest (6 `STALE`, not auto-adjudicated here):**
`AdversarialLLM` (`blob=9d2f5c26`, `origin/review/AdversarialLLM-kernel-2026-12-07`),
`adobe-ingester` (`blob=a12bde6c`, `origin/review/adobe-ingester-kernel-2026-12-07`),
`agent-bridge` (`blob=e69f82d9`, `origin/review/agent-bridge-kernel-2026-12-07`, carries 1 `BREAK`
on `P:code acceptance-evidence`), `airmypc` (`blob=2b3f51d6`,
`origin/review/airmypc-kernel-2026-12-07`), `cloudvore` (`blob=7b361192`,
`origin/review/cloudvore-kernel-2026-12-07`), and `mlv-app` (`blob=07971575`,
`origin/review/mlv-app-kernel-2026-12-07`). Each requires full cross-family steward harvest reading
every filing body and adjudicating cross-project convergence per `bootstrap/PROMPT-3-harvest.md`
§3–§5.

Derived, not asserted. Re-run: `python tools/harvest-status.py factory-kernel` (expect
`conjugal STALE blob=0da1ed6a flags=-` plus the six sibling `STALE` filings above).

---

## 2026-12-09 — harvest 20261209T204157Z-ca1c2fe5 (six 2026-12-07..09 code@r11 filings: AdversarialLLM, adobe-ingester, agent-bridge, airmypc, cloudvore, mlv-app)

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | AdversarialLLM | 44f2ee4dba5a214ba95474d255b32533e2f9851c | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 214 merges; prospective R-LIVE-PINS pending | 16 | 2 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | adobe-ingester | a12bde6ce28857c602b5eebe4bd02b403f962f4b | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 17 product PRs; pre-work declarations missing | 12 | 6 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | agent-bridge | e69f82d93cb1275f89f1531b2f85bc4f38cf18bf | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 162 merges; binding and dispatch gaps | 4 | 4 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | airmypc | 2b3f51d6b32d19f4329f964dd08c30deff2ea9a9 | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 49 commits; identity and declaration gaps | 7 | 5 | 0 | 0 | 1 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | cloudvore | cb83db05e2836f4634938bc26ffb687e65c63dfa | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 49 product landings; identity and preflight gaps | 8 | 6 | 0 | 0 | 0 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |
| 2026-12-09 | 20261209T204157Z-ca1c2fe5 | mlv-app | 079715757257231c3a854ba74fafff8e89ca9164 | r5 unchanged | code@r11 → r12 (this harvest) | 0 closed end-to-end; 25 merges; head-only keys and unbound prompts | 3 | 3 | 0 | 0 | 1 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `PYTHONUTF8=1 python tools/kernel-e2e.py --json`. Before this run:
`closed_end_to_end: 2` (conjugal), `ledger_rows: 38`,
`ledger_totals: FIT 211 · FRICTION 87 · BREAK 5 · N/A 0 · UNEXERCISED 125` (orchestrator-verified at base `dbfc9fc5`;
the arbiter, without Python, reduced the same totals from this file). After these rows: 44 rows; 261 FIT · 113
FRICTION · 5 BREAK · 0 N/A · 127 UNEXERCISED (211+16+12+4+7+8+3 = 261; 87+2+6+4+5+6+3 = 113; 125+0+0+0+1+0+1 = 127;
BREAK and N/A do not move). The five BREAKs are historical census entries; zero are unresolved. INSTANCE-FAILURE
lines, health only: 46 (AdversarialLLM 5, adobe-ingester 5, agent-bridge 15, airmypc 5, cloudvore 7, mlv-app 9).
harvest-status before: 10 filings, open=7 (these six plus conjugal STALE, excluded as the steward's own filing under
kernel §5).

**What changed.** Kernel r5 unchanged at 2,867 words: all six filings run one profile, `code`, so no two-profile
FRICTION and no qualifying BREAK supports a kernel amendment. `code.md` r11 → r12 (1,227 → 1,356 words), four cells,
on convergent code-profile FRICTION: Acceptance evidence (finite enumerated checks and input domains, finite preflight
and review budgets, a cap that never overrides an independent-key rejection, non-blocking out-of-contract findings;
all but AdversarialLLM); Independent key (predeclared ordered eligible classes rechecked at dispatch; cloudvore,
mlv-app); Resource terminals (per-subject content-filter refusal; cloudvore, mlv-app; and a distinct test-fixture-only
type; agent-bridge, airmypc, adobe-ingester corroborating); Budgets (user-facing delivery share; AdversarialLLM,
adobe-ingester, agent-bridge, airmypc).

**BREAK reclassified.** agent-bridge's `P:code acceptance-evidence` BREAK is ruled FRICTION with its text
substantially adopted: r11 permits a satisfiable finite contract, so the counterexamples show costly permitted design,
not impossible compliance. Under kernel §5 a disputed rejection of a BREAK is adjudicated by a project other than the
steward; applying this text does not settle a dispute. Other reclassifications, all to INSTANCE-FAILURE: K5
FRICTION for adobe-ingester, agent-bridge, airmypc and mlv-app (missing pre-work declarations; no retroactive
binding); mlv-app K8 FRICTION; airmypc subject-identity FIT; cloudvore K7 FIT, subject-identity FRICTION and
delivery-target FRICTION.

**Divergences and winners.** Round caps: no number wins; one-, two-, three- and five-round caps stay instance choices,
and cloudvore's rejection-preserving stop rule beats unilateral residualization at the cap. Thresholds: no shared
delivery-share number; adobe-ingester's wired-behaviour test beats counting any source-path change. M/D: cloudvore's
blanket metadata-child exception is rejected; the existing path-manifest alternative governs. **Singular
conditionals:** agent-bridge self-guard ban, one-round preflight cap and account-scoped pause marker; mlv-app
delta-only re-review; AdversarialLLM verdict-publication readback; adobe-ingester spikes, runner, launcher, lock
ceilings and structured gate; cloudvore owner-blocked signal, design key and pipelining; airmypc one-round cap and
park-to-land ratio.

**Routes and headers.** 15 Untested readings routed (one to the bus regression bench); two provider headers routed to
filing-provenance benches (agent-bridge, airmypc). Header corrections: airmypc and cloudvore health become
assurance=UNSATISFIED operability=PRESSURED; cloudvore's profile normalizes to code@r11; provider lines of
adobe-ingester, cloudvore and mlv-app are rejected as subject provenance, not filing lanes. Line counts (`§` +
`HEADER:`): AdversarialLLM 26+1, adobe-ingester 26+3, agent-bridge 25+2, airmypc 21+3, cloudvore 22+5, mlv-app 19+2;
139 `§` (107 ADOPTED · 8 ADOPTED-CONDITIONAL · 9 REJECTED · 15 ROUTED) and 16 `HEADER:` (8 ADOPTED · 6 REJECTED · 2
ROUTED). No prior line or route is withdrawn.

**Coverage and criteria.** Closed end-to-end stays 2 (conjugal): none of the six credits a subject. `salesforce-tools`
has never filed. Conjugal's own current filing awaits its separately named arbiter. Criterion 3: `code` r12 differs
from r11, so unchanged-revision harvests restart for `code`.

---

## 2026-12-22 — harvest 20261222T004933Z-04ffda1e (dng-auto-processor thirteenth filing, blob 6efe0fa9)

One filing: dng-auto-processor's thirteenth, on `origin/review/dng-auto-processor-kernel-2026-12-22`; it carries no
earlier filing and supersedes the twelfth (blob `4b393e3f`).

| date | harvest | filing | blob | kernel | profile | subjects | FIT | FRICTION | BREAK | N/A | UNEXERCISED | unresolved BREAKs | arbiter |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-12-22 | 20261222T004933Z-04ffda1e | dng-auto-processor | 6efe0fa9948f4f22fc0992b823b52bd63d526a34 | r5 unchanged | code@r12; measured-objective@r3 unchanged; instance map code@r10 | 0 closed end-to-end; 5 mechanism landings | 5 | 0 | 0 | 0 | 6 | 0 | gpt-6-astra (read-only arbiter seat; not a steward filing) |

Derived, not asserted. Re-run: `PYTHONUTF8=1 python tools/kernel-e2e.py --json`. Before this run: `closed_end_to_end: 2`
(conjugal), `ledger_rows: 44`, `ledger_totals: FIT 261 · FRICTION 113 · BREAK 5 · N/A 0 · UNEXERCISED 127`
(arbiter-verified baseline). After this row: 45 rows; 266 FIT · 113 FRICTION · 5 BREAK · 0 N/A · 133 UNEXERCISED (261+5
= 266; 127+6 = 133; FRICTION 113+0, BREAK 5+0 and N/A 0+0 do not move). The five BREAKs are historical census entries;
zero are unresolved. The row adds 11 INSTANCE-FAILURE lines to health only, never to ledger totals: K2, K8, K9, K10,
K11; P:code subject-identity, claims-audit, resource-terminals, delivery-target, dispatch-preflight, budgets.
harvest-status before this run (no-fetch): 10 filings, open=2 (dng-auto-processor STALE and conjugal STALE, the latter
excluded as the steward's own filing under kernel §5 and assigned to cloudvore or the owner).

**Steward K12 accountability: still open.** dng-auto-processor's K12 FIT is recorded as filed. The prior response
interval is verified on the bus at 112,731 seconds, 31 h 18 m 51 s, and this run picked the filing up 33 m 47 s after
the new branch commit. Neither is steward performance credit. The steward operational failure of about 40 days stays
routed to cloudvore or the owner.

**Coverage — 1 fleet project has NEVER filed:** `salesforce-tools`. AdversarialLLM has filed. This harvest adds 0 closed
end-to-end subjects: the fleet total stays 2, both conjugal, in one qualifying project. dng-auto-processor declared no
kernel subject in the window; its five route landings are mechanism evidence only.

**What this round changed: nothing in the spec.** Kernel r5 unchanged at 2,867 words (`6821c4c3`); `code.md` unchanged
at r12 (`fa7d042f`); `measured-objective.md` unchanged at r3 (`4e8bcacc`). The §5 reason: no concrete BREAK or new
FRICTION establishes an amendment. No verdict was reclassified and no IF identifier was added: all 21 carried verdicts
keep their ruled classifications, and budgets adds the twenty-second, INSTANCE-FAILURE. Kernel §7 item 5 stays stale;
its existing reconciliation route survives.
Cross-filing: budgets is the first filed assessment against the delivery-share sentence r12 introduced through
AdversarialLLM, adobe-ingester, agent-bridge and airmypc's convergent code-profile FRICTION; it exposes implementation
debt under that sentence, not another missing invariant. K8 converges with mlv-app's ruled INSTANCE-FAILURE and diverges
from adobe-ingester, cloudvore and AdversarialLLM's scoped successful capacity handling. K9 converges with
adobe-ingester and agent-bridge's implementation gaps; historical airmypc continuity routes survive, but its latest
ruling is scoped FIT, alongside cloudvore, AdversarialLLM and magic-lantern's differing successful observations. K10
converges with all six December code filings' inventory/parity failures. These differences do not establish incompatible
invariants or a winning profile.
Takeover reading, scoped to route landings: on BUSYWORKERS the attributed producer and the only approving key belong to
Gemini's class, so Sol's REVISE does not become an independent acceptance through Gemini adjudication; K1 and K6 already
prevent treating that pattern as conforming acceptance. MINORS differs because Sol ACCEPT is reported; Gemini's
commit/binding work still needs contribution analysis. The December 8 takeover predates r12's December 9 publication, so
this is a diagnostic reading, not retroactive r12 acceptance certification.
No new fleet route. One cross-ledger route is added to the existing dng measured-objective outcome bench: bus commit
`c7562c6a` (2026-12-12T01:23:15Z) publishes a December 9 V10 production-promotion/scorer-PASS report in `RECEIPTS.md`.
Publication is VERIFIED and the underlying execution ATTRIBUTED, UNVERIFIED; it is to be reconciled with the filing's
no-acceptance account, and neither report proves or disproves the other.
Per-file line counts: `dng-auto-processor.dispositions.md`, rewritten for blob `6efe0fa9` and superseding its ruling on
blob `4b393e3f` (82 `§` + 16 `HEADER:` lines, none withdrawn; every open route stays open): 83 `§` lines (56 ADOPTED · 2
ADOPTED-CONDITIONAL · 0 REJECTED · 25 ROUTED) plus 20 `HEADER:` lines (17 ADOPTED · 0 REJECTED · 3 ROUTED); no carried
lines; ruled census FIT 5 · FRICTION 0 · BREAK 0 · N/A 0 · UNEXERCISED 6, INSTANCE-FAILURE 11 separately, as filed.
