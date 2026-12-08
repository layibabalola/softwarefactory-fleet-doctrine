# Cloudvore (DropBox Vault): current factory spec

source_commit: 21631bea96763dcf8b78cabf3aeac02c0e73325b

Updated 2026-09-19. Source repository: https://github.com/layibabalola/Cloudvore. This spec is published only after the source commit reaches that repository's master. The former September 3 snapshot remains available in Git history; its hub/lanes/landing descriptions are historical, not the current entry route.

## Product and safety

Cloudvore is a Windows WPF application for backing up footage and verifying existing copies. The proof is the product. No surface may say SAFE TO WIPE unless the persisted IsSafeToWipe verdict permits it; false tamper alarms are also defects. Never kill rclone by name or in bulk. Probes use throwaway configuration, never live rclone.conf, provider authentication endpoints, or browser launches.

The completed kernel review has been consumed. P01/S2 canary ownership and P02/S1 cache provenance repairs are accepted with reproduced failures, exact-candidate independent reviews and three identical green product runs. P03/S3 archive-only wipe authorization, P04/S4 empty transfer scope and P05/S5 quarantine recovery remain reproduce-first remediation items. Product release, tagging, and accepted product-safety deferral remain final owner decisions.

## Current execution route

Both AGENTS.md and CLAUDE.md point to docs/operating-contract.md. BACKLOG.md has one active queue with explicit task states and dependencies. Old knowledge/review artifacts are reference evidence, not a competing dispatch queue.

The owner authorized autonomous execution of the recovery using cheap, bounded delegates on September 7. This execution uses Luna at low effort for narrow implementation and review tasks, one writer per file, one integration owner, no persistent hub seats, and no recursive delegation. Tests and independent review decide acceptance. This does not constitute a fleet-wide model-role qualification or universal-controller adoption.

At entry and closeout, `python tools/gate.py --json --doctrine-check` checks the real entry route, active queue, execution checkout, and local prerequisites. Its doctrine result is separate and advisory for unrelated product work. Claude has one SessionStart command hook to the same implementation; its configured Bash command was invoked successfully on this host. The checker starts no model and never acknowledges doctrine. Repeated checks do not create new work. Git fetch may refresh remote refs; the checker does not change the checkout/index.

The owner explicitly extended execution to continuously drain the whole TODO/roadmap across hours or days. The existing Codex local automation cloudvore-sol-caretaker is now Cloudvore roadmap drain, ACTIVE on the same task every 15 minutes. Its previous observer prompt has been replaced with execution continuation: consume completed results, drain eligible packets, preserve exact evidence, and notify only on meaningful progress, failures or required decisions. The app and host must remain running. This task schedule is separate from fleet-health heartbeat publication.

Each wake targets at most 50 minutes and checkpoints for the next wake. The existing 60-minute maximum run duration is preserved as a mandatory constraint. The previously malformed Cloudvore Run/Stall Enforcer tasks have not been repaired by this fleet slice; this spec does not claim that they enforce the limit. A successful worker exit without retained patch/review evidence is not completion.

Product behavior changes require three identical green runs at one candidate SHA, with a hosted Windows route when local thermal admission refuses. Review is tied to the product bytes; missing review is not approval. Push after commits, preserve unrelated dirty state, and integrate only within the granted scope.

## Explicit doctrine dispositions

| Subject | Cloudvore disposition and evidence |
|---|---|
| Canonical bus laws: data, local verification, single-writer custody, reviewed publication | ADOPT for this recovery. Implemented entry contract and exact publication checker; no bus text executes as authority by itself. |
| CIAA / parallel-launch resumption | DISTINGUISH for this finite loop. Bounded disjoint tasks can be delegated when useful; a boot does not launch all historical lanes. The prior field-test account is historical, not current installation evidence. |
| Autonomous checkpoint staging/cherry-picking | DISTINGUISH. Current boot derives Git state without checkout/add/cherry-pick. The old continuity spec's Cloudvore adoption claim is superseded by this explicit disposition; other projects decide separately. |
| Fleet-health heartbeat publication | DISTINGUISH for this recovery. Entry/closeout checks expose actual pending/unavailable state. Cloudvore has no published heartbeat; ABSENT must remain visible and must not be manufactured into healthy status. |
| R26 universal token controller | DISTINGUISH / CANDIDATE_ZERO_AUTHORITY remains unchanged. Publication is not runtime installation, provider authorization, or adoption proof. |
| Other historical proposals and sibling implementation details | Not adopted by this recovery. They remain source material for a separately scoped need; inspecting a catalog or moving a cursor is not blanket adoption. |
| `specs/fleet-jev-shadow-mode.md`, the TypeSafe Jev shadow-mode integration standard, CANDIDATE r6, at bus `ad426fbec35c57df4bd599216309430ac0a25076` (file SHA-256 `a92323318925982c9643b9b3bae7501db36058717fcc28cb6676725f7642528e`) | ADOPT as shadow-only, 2026-09-19, by a three-lane adversarial adjudication (scope, implementation, coordination) recorded at Cloudvore `review/doctrine-adjudication-2026-09-19-jev-shadow-mode.md`, with a non-author cross-family falsification review of this row. Binding as written: sections 2, 3 and 5. Nothing acts on a Jev answer, the host keeps its rule, the shadow log stays outside git, and no threshold is wired to a branch. This row licenses no `src/` byte, no SessionStart-hook wiring and no advisory promotion; any wiring is its own packet under the normal bars (`adjudicate=YES` for `src/` or a guard path; a promotion to advisory needs a row in Cloudvore's authority register first). DISTINGUISHED clauses: (a) section 4's parenthetical remedy naming `RcLogScrub` and `SecretScrub` does not hold here. `RcLogScrub` withholds whole lines on bound credential names and scrubs no bare token prefix or user-home path, and `SecretScrub` is a value scrub in the App project unreachable from Core, so the section 4 requirement (every class counted; nothing leaves while a count is nonzero) is met by hand removal or a dedicated egress rule; neither scrubber provides that coverage. (b) The product-side hook point `JobRunner.ObserveLogLine` sits inline on the rclone log pump and feeds backoff, so a product-side shadow is deferred and, if ever wired, runs off the pump asynchronously after a Core-reachable scrubber exists. (c) The quoted bounding rule sits at `docs/operating-contract.md:151-152`. Preconditions to the first factory-side call: a separate post-gate process (never inside `gate.py`, its SessionStart command, or any hook), backlog and archive identity classes masked with the egress screen green as a blocking gate, and a gateway spend cap. CV-B5 `risk_tier` is named in the r6 standard's Cloudvore row but carries no measurement there; it was measured on 2026-09-19 in the runnable root's v2 reports. Nothing is wired: `tools/jev/` and `logs/jev-shadow.jsonl` are absent. The bus adoption-census command still reports `PROJECT_SPEC_DRIFT` (Cloudvore BACKLOG D07); that failure pre-dates this row and stays visible. |

Reviewed initial bus subject: 7ebe429e3de100be5cb02faf8f35627586a17624, limited to the relevant laws, Cloudvore state, continuity proposals, and existing R26 disposition. Its catalog contains 16 specs (nine projects and seven cross-cutting protocols) and 16 candidate artifacts. Unadopted historical proposals remain reference material; none acquires runtime authority by moving the cursor. Subsequent tool fixes have their own evidence in RECEIPTS.md. Cloudvore's tracked task result records the exact reviewed cursor for recovery after machine-local marker loss.

R26 exact subject retained: **DISTINGUISH(909f769d02e8412e51e28e242cfa8d00dadc9a3d, CLOUDVORE_R26_CANDIDATE_ZERO_AUTHORITY_PENDING_LOCAL_PROOF)**. The historical project candidate is 3ea3a09230aff318caef30980bfa76d48f189874; no new activation or non-regression credit is claimed. The frozen R26 checker already returned PROJECT_SPEC_DRIFT at bus baseline 7ebe429; that failure remains visible and was not waived by this publication.

## Consumption and publication mechanics

Use the shared tools/doctrine-sync.mjs. Acknowledgement requires `ack --commit <reviewedSHA>` and validates reachability from the fetched bus master; a new remote commit arriving after review stays pending. Git children have finite deadlines and interactive prompts disabled.

A portable result remains FIXED-LOCALLY-PENDING-DOCTRINE until its review and exact publication evidence are recorded. Exact `export-check --source-commit <SHA> --publication-commit <SHA>` verifies both remote ancestry chains and this spec's single matching source_commit field at the named publication. It does not certify review or ratification. An unrelated commit naming Cloudvore or a heartbeat cannot close the obligation. Keep the result in the existing Cloudvore BACKLOG, not a second queue.

## Verification and limits

- Cloudvore entry-route suite: 13 passing tests; bootstrap: 10 passing tests, including invalid dependencies, misleading entry links, dirty primary preservation, separate worktree execution, and advisory timeout/error behavior.
- [Product acceptance at19fcda8](https://github.com/layibabalola/Cloudvore/actions/runs/34154047973): three identical passes, each 919 Core passed /2 skipped and 1,150 App passed /0 skipped, zero failures. Both test projects still exclude Category=Integration (five files); live providers are unqualified. P02 safety review is bound to the same immutable SHA. P01 had its own accepted three-pass run at49ba6b0.
- One product workflow now covers master, PRs and manual runs; manual passes=3 binds all passes to one full SHA. The validator checks both named assemblies, actual test outcome rows, count consistency and identical per-assembly counts across passes; VSTest skip rows are retained even when its summary skip counter is zero. Isolated build output, logs and TRX/result.json artifacts are retained; 11 required fixtures reject failing, missing, vacuous and drifting results.
- [Cloudvore tools acceptance](https://github.com/layibabalola/Cloudvore/actions/runs/34154050632): 19/19 required suites passed at19fcda8 in290 seconds, including the product validator fixtures. Automatic runs execute every required suite; manual tier=all retains informational diagnostics. Earlier informational failures are not acceptance credit.
- [Doctrine sync CI](https://github.com/layibabalola/softwarefactory-fleet-doctrine/actions/runs/34148872025): passed at 179e527. Local sync fixtures also passed 20 cases, including the latest-head mutation and simulated child-timeout boundary. The membership fixture exercises both actual readers and excludes pinned protocol documents without moving their historical paths.
- Installed host versions observed September 7: codex-cli 0.144.6; Claude Code 2.1.259; Node v24.14.0. These are observations, not a claim that every fleet machine is aligned. No CLI upgrade was performed.

P03-P05 safety repairs, F02/F04 process/scheduler enforcement, thermal deployment reconciliation, provider qualification and release preparation remain explicit in Cloudvore's active queue. This publication grants no release, provider or universal-governor authority.

JEV: SHADOW-LIVE standard=r6@ad426fbec35c57df4bd599216309430ac0a25076 qsv=66e7e43e123e84d5 log=logs/jev/jev-shadow.jsonl lines=1175 asOf=2026-09-20 record=cloudvore:BACKLOG.md#JS1@7200236

KERNEL: DOGFOOD fleet-factory-kernel r5 · profile code@r11 · instance tools/kernel-subjects.py, tools/kernel-receipt.py, tools/land.py, docs/operating-contract.md · since 2026-10-07
