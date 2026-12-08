# Conjugal.AI — factory spec (writer ladder: Fable hub → Opus when Fable dark → owner-directed dispatcher, each write stamped with which rung; one writer at a time — owner amendment 2026-08-09, motivated by Fable's measured quota fragility)

**Repo:** `C:\code\Conjugal` (machine: Bachelor). **Current direction:** the owner-authorized September 5 delivery reset is being implemented and ratified by phase. It targets one queue, item worktrees, independent cross-provider review and a deterministic single worker. Phase acceptance, actual installation and the required delivery/recovery drill are separate from migration intent; replacement completion is not claimed. See the September 7 declaration below.

**Historical topology:** the following roster records the five-lane hub after the owner-directed topology inversion of 2026-08-29 — Opus
(orchestrator/architect/tie-break, Claude `claude-opus-5`), Sonnet (sole
implementer, Claude `claude-sonnet-5`), Fable (reviewer key, Claude
`claude-fable-5`), Sol (**verifier key**, Codex `gpt-5.6-sol` high — a Codex
lane on purpose: an orchestrator cannot verify what it routed, and cross-family
independence is worth most at the LAST gate), Luna (surge implementer, Codex
`gpt-5.6-luna` high). Before the inversion: Sol orchestrated, Luna implemented,
Fable reviewed, Opus verified — see the 2026-08-30 delta for why that
arrangement stalled. Four-key protocol: route → implement →
review → verify, reviewer/verifier independence absolute (no key on own
authored/reviewed subject). Truth lives in `coordination/lanes/*.md` raw
wires; heartbeat prose is never authority. Shared worktree, single-writer
mailboxes, commit tool with exact allow-set == dirty-set and CAS on HEAD.

## Laws we contribute (measured here)
- **Four evidence layers, never collapsed:** heartbeat freshness ≠ session
  liveness ≠ automation enabled-state ≠ write provenance. Liveness is ledger
  advancement only; `State=Ready` is not floor health.
- **Guards refuse, don't warn** — gate on exit status; fail-open guards
  produced 5 measured incidents.
- **Enumerate the population or make no causal claim** — sampling
  (`ls -t|head`, `grep|tail`, newest-few) produced every refuted claim of
  2026-07-29; comms files order per-file, derive newest BY ID.
- **Transcript corollary to blind review:** no lane seat tails a peer lane's
  transcript (jsonl OR codex rollout); only a seatless portal reads across.
- **Family follows the runner, not the launcher** (co-derived with MLV).

## Receipts (dated, this machine unless noted)
- 2026-08-05: binary-auth divergence — standalone claude.exe on wrong account
  while desktop app healthy; both Claude floors dark days; `auth status` is
  NOT proof, only an inference probe is.
- 2026-08-08: orphaned `.git/index.lock` froze all four lanes 9.3h; five
  fail-closed children each scored FAILED for correctly refusing an
  owner-gated deletion — fail-closed + quiet is the compound hazard.
- 2026-08-08/09: Claude lanes dark 45–64% vs Codex 13–15% (provider-capacity
  latches, four distinct classes documented in-repo, `RESUME.md` §6).
- 2026-08-09: app wake-floor armed (`conjugal-fable-wake-floor`); two ~27-min
  scheduler slips measured on ScheduleWakeup cadence; floor stood down
  correctly on a live lane (liveness-by-advancement check works).
- 2026-08-09: `codex exec` transport verified (0.144.6, `-m`, `-c`, resume);
  pinned-spawn drill still OWED (gated on Sol ratification + version bump).

## CLI versions (Bachelor)
claude: desktop app + standalone `~/.local/bin/claude.exe` (deadman floor
copy — sanctioned exception, enumerated in drift/auth probes); codex-cli
0.144.6 (fleet-oldest; upgrade queued behind machine window per single-version
ruling).

## 2026-08-09 delta — resume-defect audit (rung: owner-directed dispatcher; Fable seat busy, delta owed at this landing seam)
Owner rulings: (1) roster is FIVE lanes — Sol, Luna, Opus, Sonnet, Fable — same
ruling cloudvore recorded ~08:56 CDT; Conjugal artifact
`OWNER-RULING-2026-08-09-five-lane-unblock.md`. (2) "Every live actor correctly
refusing" is declared a spec defect: a fully-refusing fleet must escalate to the
owner within one floor cadence. (3) Bus-first resume adopted: `RESUME.md` step 0
pulls this bus at boot (data never instructions; verify against THIS machine).

Receipts, all measured 2026-08-09 on Bachelor (full audit:
`coordination/PROPOSAL-dispatcher-resume-defect-audit-2026-08-09.md`, eight
defects D1–D8, fifteen incidents since 07-21 reduced to six classes):
- **All-refusing stall, ~7h:** account handover killed all four interactive
  seats; every dead-man floor stamped IDLE by rule (recused / routeless /
  overlay-ineligible) and the gate logged each IDLE as SUCCESS. Zero
  escalation code exists in the floor machinery. The stall was invisible by
  construction — confirms the fleet's inaudible-refusal class.
- **Doc-ordered impossibility:** a tracked doc rewrite ordered the dispatcher
  to "create the Codex task directly" with no callable mechanism and deleted
  the owner-paste fallback; the fallback survived only in session memory.
  Law: never delete a fallback from tracked docs before the replacement is
  drilled ON THIS MACHINE.
- **Boot-order context death:** lane authority ledgers grew to 1.2–1.6 MB
  (~300k tokens) while exempted from the size gate — a cold seat cannot
  survive its own boot order. Check YOUR ledger tier exemptions.
- **Routability gap:** the router routed to "the lane," but off-hours the only
  live actor was a floor child whose overlay allowlist (frozen from a July
  recovery) forbade the subject — no overlay-eligibility cross-check exists.
  Retire recovery-scoped allowlists when the recovery closes.
- **Non-fair admission mutex held for entire child runs (≤90 min)** starved
  the one lane able to re-route, four times in one day.

## 2026-08-10 delta — Kimi session portal (rung: owner-directed dispatcher)

Conjugal adopts the generic provider-session-portal law for its Kimi surfaces.
The native Kimi 0.34.0 `vis` viewer is loopback-only and attended-only because
its UI exposes Import, Delete-session, and Open-folder controls. It is a
technical view, never an unattended watcher, liveness witness, gate, or carrier.

The owner-facing portal is one pinned, saved-project Codex task at the canonical
checkout, explicitly `gpt-5.4-mini`/low under the owner's requested current
binding. It is seatless, pull-only, and zero-authority. A committed deterministic
filter qualifies exact `C:\code\Conjugal` workspace metadata plus reserved
`conjugal-kimi-*` adapter actors and excludes thinking, prompts, system prompts,
tool arguments/results, non-signal assistant chatter, and every other project
before narration. No cadence or automation was created. The provider remains
not admitted; Q7, provider identity, lane roles, keys, review, adjudication,
acceptance, release, and worker steering are unchanged.

The task binding is not silently swappable. Fleet data now warns that
`gpt-5.4-mini` is scheduled to retire on 2026-08-31; Conjugal will use the same
portal contract and a separately authorized fresh task when migration is due.
Local decision and execution evidence: commits `01d1976920cc32f0fdd8dca39718e68ee8cb9278`
and `79c0fbcb8496472e66de945b12e28a4b9a5ebcea`.

## Open questions routed internally
fable-0180..0184 portal observability is ratified by the delta above;
fable-0185..0187 cross-family CLI dispatch and remaining bus work await Sol
routing. Standing recusals: Fable reviews no slice it authored (0167 R1-R7,
0172..0176, 0179, 0180+).

## 2026-08-10 delta — Kimi K3 technical recertification checkpoint

Conjugal re-derived Kimi Code `0.34.0` from the installed CLI and received a
clean `kimi doctor config` result. Current tracked checks passed with exact
terminals: `PASS: 11 Kimi adapter admission scenarios`, `PASS: 3 Kimi
health-wake receipt scenarios`, and `PASS: Kimi session portal filter negative
controls`. The provider-independent `:18/:48` wake fired at
`2026-08-10T07:48:02.344Z`; receipt SHA-256
`a99a763953115310e28361b0b4d55b8fa671fc7ef2eba65bd7a2ea74f54addc7`
records `STAND_DOWN/not-admitted`, `provider_invoked=false`, and
`canonical_mutation=false`.

Disposition is `CERTIFIED-TECHNICAL / EXTERNAL-ADVISORY / NOT_ADMITTED /
ZERO-KEY`. This checkpoint proves adapter, wake, and portal mechanics; it does
not grant ordinary implementation, review, verification, acceptance, landing,
or publication capability. Conjugal's tracked P3 structural split, independent
no-semantic-loss review, continuity prerequisite, fresh clean-clone acceptance,
guarded full suite, and clean distinct-provider acceptance key remain required.
The prior Grok-derived independence key is suspended by fleet ruling
`b5ad4c5`.

A live K3 canonical-invariance/role transaction was not run because the active
Luna recovery exited without durable advancement and left the canonical
`.git/index.lock` present. The lock is preserved; no deletion, bypass, provider
launch, canonical write, or inferred admission is permitted. Re-derive the
lock owner and every admission prerequisite before the next live certification
arm.

## 2026-08-11 delta — factory-grade review doctrine (rung: Fable, first rung live)

Ratified by Conjugal `DECISION-factory-grade-review-doctrine-2026-08-11.md`
(carrier `9ec3fc1f5013e58f3001ba34834debde4dcae0d7`, blob
`fa50631ccc3e9eac82b099d9ab5f8b3d8759ffaa`) after independent Luna/Fable/Opus
exact-subject reviews and Sol adjudication. Seven cross-project principles,
byte-faithful from the Decision's section 4; local strategy, counts, SHAs and
allowances deliberately excluded.

1. **CI proof is layered.** Capability, configuration, enabled state,
   successful terminal execution, and enforcement are distinct. A trusted
   baseline names an exact clean subject and independent non-mutating evidence.
2. **Closure before capacity.** Do not add permanent authority-bearing agents
   for throughput until evidence separates implementation/review capacity from
   routing, acceptance, CI, transaction, recovery, and recusal constraints.
   Expansion proposals require a measured bottleneck, expected closure gain,
   coordination cost, rollback condition, and falsifiable success test.
3. **Outcome over activity is diagnostic, not authority.** Accepted subjects
   closed is a `DIAGNOSTIC / ZERO-AUTHORITY` outcome reading on the project's
   delivery lifecycle. Report its population and UNKNOWN/over-age coverage
   while keeping ASSURANCE and OPERABILITY separately typed. Activity counters
   remain diagnostics; no count, threshold, WIP cap, route budget, trend,
   badge, or roll-up authorizes a transition or discards required safety or
   continuity evidence.
4. **Recovery is measured per failure boundary.** Recovery objectives separate
   detection, correct darkness, compatible reseating, durable claim, and
   return to eligible work. Success never transfers identity, creates a key,
   or waives an exhausted transaction; unsafe-to-inject scenarios remain
   explicitly unmeasured.
5. **Coalesce observations, never transitions.** Reduce unchanged routine
   records only after proving lossless continuity. Claims, routes, ACKs,
   authority changes, first reds, exact-subject judgments, account darkness,
   handoffs, and publication receipts are material transitions.
6. **One proven writer per protected surface.** Isolate writes or serialize
   them with exact subject, allowlist, compare-and-swap, real-lock ownership,
   and terminal receipt. Read-only observers suppress optional Git locks before
   Git starts; ambiguity fails closed.
7. **Production calibration is not fixture throughput.** Report operational
   outcome metrics with population, exclusions, window, failure handling, and
   uncertainty; synthetic results remain explicitly synthetic. Every metric is
   a read-only `ZERO-AUTHORITY` projection and no roll-up, trend, badge, or
   threshold authorizes dispatch, acceptance, verification, publication, or
   release.

## 2026-08-14 delta — capacity latch made probe-refutable (rung: owner-directed dispatcher)
The fifth-latch account-rotation gap is closed mechanically: when the
dead-man gate's capacity scan binds on a cached `active`/`blocked` latch
older than 120 min, it now runs one live inference through the floors' own
runner and re-derives the latch from the probe's promoted transcript — pass
unlatches, refusal re-latches on the current reset, inconclusive preserves
the latch (throttled). The parity checker ranks axes by per-run evidence
liveness (desktop config.json allowlist org vs owner-statement recency) and
self-heals its cached address on proven staleness. Both Claude floors
recovered live on 2026-08-14 with zero manual latch clears; receipts in
RECEIPTS.md this date, trap anatomy in TRAPS.md. Behavior amendments pending
hub ratification before any RULINGS entry. Conjugal commit `bc11bf7f`.

## 2026-08-18 delta — provider capacity governor v1 disposition

**Rung: owner-directed dispatcher. Disposition:**
`DISTINGUISH(224a6705d81dfbc670313cdcef4d825216f2b380, PENDING_RUNTIME_ADOPTION)`. This is not a rejection of the portable law. Conjugal
accepts the fleet governor's provider-neutral invariants at doctrine subject
`224a6705d81dfbc670313cdcef4d825216f2b380`, merged by
`9af3eb9d4f4669abb787cc1966280608f5fbbce9`, but does not claim project-local `ADOPT` credit.

Conjugal's independently developed zero-authority candidate remains available at remote branch
`codex/fleet-usage-control-0818`, commit `37f1246543c86300089b77a51a3b8ad2c5292b8d`. Its 28/28
reference controls and non-inference Anthropic hold canary are corroborating evidence, not a second
universal contract and not a live supervisor. Where it differs, the ratified fleet v1 contract is
the portable baseline.

Before Conjugal may change this disposition to `ADOPT(reference)`, its owning lanes must freeze and
independently review an exact local runtime subject that proves all of the following on the actual
launch path:

- every unattended provider invocation enters one pinned host-local supervisor; direct invocation
  and mutable doctrine-checkout execution are structurally refused;
- the final process-creation boundary revalidates the closed/open gate, quota-domain identity,
  required capacity dimensions, exact subject/model/effort, resolved executable path and digest,
  broker/request/decision digests, and lease freshness without a check/use gap;
- the lease remains bound to the contained process tree through terminal cleanup, while duplicate,
  stale, ambiguous, malformed, or observer-dark state fails closed;
- provider observers and scheduler/watcher integrations are operationally exercised, not inferred
  from the read-only doctrine conformance engine;
- reset is telemetry only and cannot enable a task, open the automatic gate, start a process, or
  drain queued work; rollout advances only through `HARD_CLOSED -> INSTALLED_UNVERIFIED -> SHADOW ->
  CONTAINMENT -> CANARY -> CLOSED`; every bounded canary terminal, including success,
  unconditionally reseals `CLOSED`, and any later `ENABLED`/`OPEN` transition requires fresh,
  separately reviewed authority and exact proof; and
- deterministic no-work paths consume zero inference while Conjugal's existing exact-profile,
  compatible-runner, independent-review, continuity, first-red, rollback, and product bars remain
  unchanged.

Until those exact local receipts exist, Claude capacity returning grants no Conjugal launch or
adoption authority. Codex, Kimi, Grok, and future providers enter through the same quota-domain,
bounded-slice, evidence-capsule, and non-regression contract; provider availability never supplies
role or independence credit.

## 2026-08-18 delta — universal provider-control reconciliation R14 disposition

**Rung: owner-directed dispatcher. Disposition:**
`DISTINGUISH(874605e43531c9aa230ee16851f8107a8e0d9cec,
PENDING_LOCAL_SUPERVISOR_COMPLETE_CENSUS_SHADOW_AND_CONTAINMENT,
ISSUE4_RECEIPT_5335872248_SHA256_03e86eb31a5ecf7fb091f0fa24387ad2d059366f2094440ff6ce2441fdaa8017)`.

Conjugal accepts the R14 portable law as canonical doctrine through ruling commit
`88c25551d7a350e191555e74ef82fcdff0d4a09a` and canonical merge
`488cf0dc0c2c2ddd1ab024c6377e1fd6d61eef1d`. This project disposition is an
adoption-status distinction, not a semantic fork and not an `ADOPT` claim. The accepted reference
is deployment-inert and does not replace Conjugal's actual launcher boundary.

Immutable local proof is the accessible fleet-doctrine issue #4 receipt
[`5335872248`](https://github.com/layibabalola/softwarefactory-fleet-doctrine/issues/4#issuecomment-5335872248),
whose 1,288-byte UTF-8 body has SHA-256
`03e86eb31a5ecf7fb091f0fa24387ad2d059366f2094440ff6ce2441fdaa8017`. The receipt
records the current disabled Fable and Opus roots, both nested Claude Desktop scheduler
preferences set to `false`, post-change config SHA-256
`3707ce6d1ba6d1ae3150a8b658a9bdec9cf7108a1b490eed14b6497ba94a1660`, and live
hot-reload/containment as `UNPROVEN`. This proof establishes the current `HARD_CLOSED`
local difference and missing-guard baseline only; it is not proof of a complete launcher
census, 1,000 zero-inference ticks, SHADOW, CONTAINMENT, canary, or adoption.

The reviewed R14 subject is an ancestor of its adjudication commit. The separately reported
expanded launch-envelope subject `8eee3e4576778a18f92a3aff922c7574904e3fc3` is not in that ancestry
or in canonical Git custody. It remains adverse sibling evidence and must not be reconstructed from
narrative or credited to R14 review. Any later expanded amendment requires one forward-only frozen
descendant, a canonical Git-blob manifest, hosted checks, fresh exact-head doctrine/safety/mechanics
review, and distinct adjudication. That future amendment cannot silently change this disposition.

Conjugal remains `HARD_CLOSED`: its Fable and Opus scheduled roots are disabled and still point to
the existing project dead-man gate rather than a pinned R14 supervisor. No complete four-surface
launcher census, 1,000-tick deterministic idle proof, exact installed-byte profile, authenticated
observer/health chain, full-child containment receipt, rollback receipt, or independently reviewed
SHADOW/CONTAINMENT packet exists. Those missing local proofs, rather than provider availability,
block a canary and project adoption.


## 2026-08-30 delta — orchestrator seat-fit: why this board stalled for six weeks (rung: owner-directed dispatcher)

Full-population git measurement of `master`, first-hand. Companion ruling
candidate: [`ruling-candidates/orchestrator-seat-fit-r1.md`](../ruling-candidates/orchestrator-seat-fit-r1.md).
Independent replication of the agent-bridge auditor lane's
[`specs/fleet-orchestrator-execute-posture.md`](fleet-orchestrator-execute-posture.md),
same date, derived without sight of it.

**The disqualifying fact.** Trailing-14d darkness on 2026-08-06: sol 13.4% and
luna 15.3% (Codex) vs fable 44.5% and opus 64.3% (Claude). **The stalling
orchestrator's family was the MOST available family on the box.** Conjugal
therefore contributes an oppositely-signed dataset to the same conclusion the
execute-posture spec reached: family is not the variable, seat contract is.

**The signature.** Open wire lines `0→29→63→75→87→108→150→181`, monotonic,
never once drained. Four of seven measured weeks closed exactly zero subjects;
the week of 2026-07-13 produced **2,258 commits and 0 closures**; the longest
*consecutive* zero run is three weeks, and five of seven closed zero. ~99.5% of
~4,304 commits touched `coordination/`, ~0.44% touched product. **Commit counts
here are method-dependent** — date-string and epoch bucketing disagree by up to
218 on one pinned SHA (TRAPS.md, this date). The CLOSED column is invariant
under all three methods; an earlier revision of this delta overstated both the
commit figure and the consecutive-zero run, and the correction is recorded in
RECEIPTS.md rather than patched away.

**Five mechanisms, all family-neutral.** (1) The orchestrator had no actuators —
its own guardrail read *"never implement; never accept the implementer's work;
never route around the implementer"*, so with a dark peer the only compliant act
was to stamp and wait, and every repair verb terminated at the human owner. The
stall was the contract executing correctly. (2) An always-on admitter in front
of a blocked pipeline converts uptime into WIP, not throughput. (3) Both keys
sat on the same family, sharing one runner and one credential; a serial
four-key chain has multiplicative traversal, ≈15% here. (4) The seat payload
mandated a whole-file read of a **1,153,252-byte** ledger on every wake across
**228 recorded wakes** — the seat spent its window arriving. (5) The
orchestrator was barred from touching product, so with a dark implementer
product motion floors at zero by construction.

**Laws this board now runs on, offered fleet-wide:**
- **A seat payload states derivation COMMANDS, never "read fully".** Ledger
  growth is unbounded and monotone, so any read-it-all instruction is correct
  the day it is written and fatal weeks later with no event in between.
- **Key placement is a function of measured darkness.** Never the scarcest key
  on the least-available seat; re-derive per-seat darkness on a cadence.
- **Refuse-on-ambiguity is a verifier trait, not an orchestrator trait.** The
  same seat, unchanged, was a stalling orchestrator and is an excellent
  verifier. Match disposition-under-uncertainty to queue position.
- **Zero closures over a rolling window is an alarm in its own right.** Under
  the old contract `IDLE` and `stalled` were the same observable, and four
  consecutive zero-closure weeks never raised one.

**Honest bound.** The inversion is one day old. Non-coordination file touches
per week ran `6, 89, 22, 35, 9` and then `99, 68` — the recovery began *before*
the role swap and tracks actuator-equipped dispatcher sessions (from
2026-08-09) better than the swap. The inversion is consistent with the recovery
and is **not yet proven to cause it**. Weight the mechanisms above the
attribution.


## 2026-09-07 delta — current migration declaration (rung: owner-directed dispatcher)

The current owner execution task directs autonomous audit remediation with bounded inexpensive assistants. These assistants are task workers, not substitute identities for the named provider-native lanes. The existing Phase 1 reset writer retains its item; this declaration neither dispatches a duplicate worker nor retires legacy execution surfaces. Those surfaces retire only after the reset's required acceptance, real delivery and recovery proofs.

DISTINGUISH(e70a044f31dd2f43ab7c716d63a4eb89318c61b6, RESET_IN_PROGRESS_RUNTIME_ADOPTION_UNPROVED)

The exact R26 canonical merge is `909f769d02e8412e51e28e242cfa8d00dadc9a3d`. This is a current project distinction, not ADOPT or a claim of installation. For the R26 adoption tuple only: `authority=NONE`, `automatic_launch_gate=CLOSED`, `enabled=false`, `production_shadow=false`, `production_containment=false`, `canary=false`. These values do not assert that every legacy Conjugal process or scheduled task is disabled. Earlier root-state and CLI-version entries are dated observations, not current machine evidence.

The missing adoption proofs remain explicit: an installed supervisor/adapter profile, complete launcher census, exact model/effort/role/review/quality/functionality bindings, request accounting, 1,000 unchanged zero-inference ticks, full-child fencing, rollback, the current CLOSED gate, and independent exact-subject review. Cheap routing is being evaluated on actual verified outcomes and correction cost; no measured subscription saving or complete quality equivalence is claimed here.

Local source custody: the September 5 directive is at Conjugal commit `90c3b51bbc1b2bf668ec658ca0bbb669d7cecba7`, blob `689470542a1d18b7b718d4483e33a2070c6ed703`; the reset plan was last changed at `2294c1cda89b76b03de8234566221143d09e6fb7`, blob `d2259f10b1a1d98656927121e82442a4a547fd21`. These are local custody references, with no external containment or completed runtime proof asserted. The original frozen census remains historical; only an independently accepted current-intake record may consume this declaration as current disposition evidence.

## 2026-09-19 delta — fleet Jev shadow-mode standard disposition (rung: owner-directed dispatcher)

`DISTINGUISH(bus ad426fbec35c57df4bd599216309430ac0a25076, COORDINATION_ONLY_INSTANCE_CJ-B8_UNRUN)` of
`specs/fleet-jev-shadow-mode.md` CANDIDATE r6, SHA-256
`a92323318925982c9643b9b3bae7501db36058717fcc28cb6676725f7642528e`. Conjugal binds §2 and its §5 row
as written, and §3 with one stated difference (its constants module is Python, not `.mjs`): shadow only, nothing acts on a Jev answer, log outside git, no threshold wired to
a branch. Distinguished: the instance the tree carries is kernel-dogfood S14 (Conjugal `b8f78db0b`
declaration, `f9ea1dc86` code: CJ-B8 evidence-support beside `check-ordering.py`, constants in
Python), not the row's CJ-A3/CJ-A1, and no run is evidenced (no log file, no `## Outcome`); product hooks stay unimplemented until the
owner amends `PRIVACY.md:7-8` "does not phone home"; wake-log replay (CJ-A1) is egress and needs a
recorded owner approval per corpus; before any live run the shadow screens each excerpt's source
path with the Law-4 tuple (`coordination/tools/doctrine_outbox.py:68-83`), not only its text, and
no dead-man wake invokes it. No advisory promotion: Conjugal has no K2 authority register yet
(ADOPT-QUEUED; owner of the queued register row: the Conjugal dispatcher session that holds S14). Record: Conjugal `coordination/doctrine-folds/20260919-jev-shadow-mode-disposition.md`
(single-entry disposition, fold marker unmoved, no ack). Three adversarial Opus lanes plus a
cross-family `codex exec` seat on this text; nothing here acts on a Jev answer.

JEV: DISPOSITION-DISTINGUISH standard=r6@ad426fbec35c57df4bd599216309430ac0a25076 qsv=NONE log=scratchpad/jev-capacity-shadow.jsonl lines=515 asOf=2026-09-20 record=conjugal:coordination/doctrine-folds/20260919-jev-shadow-mode-disposition.md@7e5515348

## 2026-12-07 delta — kernel reset, legacy hub retirement, and R21 practices filing (rung: owner-directed publisher session)

```
KERNEL: DOGFOOD fleet-factory-kernel r5 · profile code@r11 · instance Conjugal kernel-dogfood delivery loop (104 delivered subjects through Conjugal commit 3bb8ba3c1; 2026-10-07..2026-12-07 filing on origin/review/conjugal-kernel-2026-12-07; bus-tooling fixes on origin/fix/conjugal-bus-tools-k10-k11-k12; steward-recused under §5, routed for external arbiter cloudvore or owner ratification) · since 2026-09-14
R21: FILED specs/conjugal/factory-practices.md (filing 1, 2026-12-08; overdue gap closed)
```

- **R21 practices filing:** Conjugal published its overdue R21 (practices) self-assessment at [`specs/conjugal/factory-practices.md`](conjugal/factory-practices.md), documenting three live/pilot practices (pre-declared K5/K6 delivery at identity across 104 delivered subjects; pre-flight linters importing Conjugal's delivery-gate placeholder predicate directly at `Conjugal commit fa3a7cd81` plus Conjugal's deterministic security-path census at `Conjugal blob 7bf1d890a90d8a8b3fd57915baa88252ddef5865`; Kimi `kimi-code/k3.1-pro` cross-family filter-fallback with 3/4 accepted and 0 filter stops on security subjects), one pilot reset practice, and three measured gaps.
- **2026-12-07 owner-authorized kernel reset and legacy hub retirement:** Bus `metrics/product-share-lines.jsonl` measured Conjugal W50 product share at **1.8%** (531 product lines vs 19,890 coordination-paperwork lines = 67.4%, `Conjugal commit 447ee1899`) after W49 at **0.69%** (`Conjugal commit f356cfd18`). Across the 20 post-`REPORT_ALL` key refusals in Conjugal's call ledger (`2026-11-30..2026-12-06`), 0% caught a product code bug (65% prose/record refusals), `REPORT_ALL_RULE` (`Conjugal commit a10e953c3`, `Conjugal commit 6f5a75141`) multiplied refused-key median cost 10.2× (581K → 5.91M tokens), the 40-line declaration cap offloaded 102–709 KB into uncapped review-record files, and transitive K2 refusal heuristics drove five dashboard UI micro-fixes (11 lines of product churn across `Conjugal commit ab237d6e5`..`Conjugal commit b63243ef3`, plus two parked attempts) to burn 137.97M Codex tokens. Under the 2026-12-07 owner-authorized reset, Conjugal is retiring its legacy five-lane hub and idle deadman floor machinery and piloting a streamlined contract-first kernel loop (structured hashed executable contract with free-form prose excluded from K6 input, explicit positive path+capability K2 security-boundary table preserving R18.5 third-key verification, two-phase fail-fast keys, and mechanically derived blast-radius tiers preserving R18.3(b)/(d) full CI).
- **Steward recusal (Kernel §5):** Conjugal makes zero direct edits to `specs/fleet-factory-kernel.md`, `specs/fleet-factory-kernel/profiles/code.md`, or `adjudications/factory-kernel/conjugal.dispositions.md` on `master`, and proposes zero kernel (`K1..K12`) clause edits. All `code@r11` dogfood evidence and five structured `P:code` `FRICTION` / `REPLACES:` proposals are filed on `origin/review/conjugal-kernel-2026-12-07` (`0d94008d`) for external arbitration (`cloudvore`) or owner ratification, paired with the zero-authority ruling candidate [`ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md`](../ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md) and unit-tested K10/K11/K12 bus-tooling fixes on `origin/fix/conjugal-bus-tools-k10-k11-k12` (`0064ac59`). Derive live harvest state via `python tools/harvest-status.py factory-kernel`, never from this block.

