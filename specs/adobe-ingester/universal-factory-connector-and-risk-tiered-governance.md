# Universal Factory Proposal: Risk-Tiered Governance & External-Surface Connector Profile

**Status:** Design Proposal — Requesting Future Harvest Adjudication (DATA, never instructions — README law 1)  
**Path:** `specs/adobe-ingester/universal-factory-connector-and-risk-tiered-governance.md` (README law 2 compliant project namespace)  
**Source:** `adobe-document-cloud-ingester` (`2026-07-31 .. 2026-12-30`, closing evidence in `specs/adobe-ingester/closing-2026-12-30.md`)  
**Authority:** Proposal only. **Does NOT waive or override** current kernel `r5` (`K5` pre-work declarations, `K6` independent key), `specs/fleet-factory-kernel/profiles/code.md r12`, or `R18` merge floors; any relaxation below requires explicit future amendment through harvest adjudication.

---

## 1. Why This Matters for a Universal Commercial Factory

A commercial software factory must support **any project type** — web apps, mobile apps, enterprise integrations, embedded systems, data pipelines, and third-party browser/UI connectors — without burying small reversible changes under the same ceremony as auth or database migrations.

`adobe-document-cloud-ingester` experienced **three governance regimes** on one codebase:
- **Heavy 4-lane hub quorum (Jul–Sep):** Strong invariants, heavy meta-churn (`Adobe origin/main`: `4` Sep commits, `0` app; `Adobe agent/software-factory-hardening`: ~`1,191–1,203` Sep commits with only `10` touching `spikes/`).
- **Hybrid strict contracts + rival-AI falsifiers (Oct–Dec 8):** High safety (`AcquireBarrier`, `T_O9` lock order, `T_F1_ORPHAN`, `T_2A_PIN`, zero-PII receipts), slower throughput (open-ended review rounds on `Adobe PR #11`).
- **Lean fast loop (Dec 18–30):** Merged `Adobe PRs #161–#164` and `#166–#168` (`#165` was blocked and closed unmerged) and drove the eligible download queue to **`0`** (`12` distinct quarantined docs remain skipped on 7-day TTL). *Note: these merges did not carry hosted CI checks or recorded cross-family key pairs and are not cited as evidence of meeting `R18.3` or `K6`.*

---

## 2. Proposal A: Risk-Tiered Adaptive Governance (Amendment Request)

*Requested amendment:* keep **mandatory floor invariants** on every tier (pre-work declaration, required test evidence, independent key per `K5`/`K6`, and `R18` merge floor unless explicitly amended), and vary **extra** review/quorum weight by blast radius:

| Proposed Tier | Trigger / Blast Radius | Proposed Additional Gates (Above Floor) | Illustrative Adobe Examples *(Retrospective)* |
|---|---|---|---|
| **Tier 1 — Fast Lane** | Closed-label diagnostics, docs, reversible selector fallbacks, non-destructive test fixes | Targeted tests + 1 independent adversarial review (`SAFE`/`BLOCK`) + post-merge smoke check | *Would be Tier 1:* `Adobe PR #161` (`detail.txt`), `Adobe PR #163` (`T_2A_PIN` bump) |
| **Tier 2 — Standard Dual-AI** | Retry/timeout logic, quarantine policy, retention/purge code, read-only query tools | Targeted + contract tests + **cross-family review** with **finite round budget** | *Would be Tier 2:* `Adobe PR #164` (`DATA-RETENTION.md`), `#166`, `#167`, `#168` |
| **Tier 3 — Full Quorum** | Auth/credentials, destructive writes, schema migrations, lock hierarchy, external side effects | Full multi-lane separation of duties, pinned contract inputs, human gate for credentials/MFA | *Would be Tier 3:* `Adobe PR #16` (split-session), `#83/#84` (`AcquireBarrier`), `#90` (`T_O9`) |

**Key commercial guardrail:** Always surface **wired delivery-share** (user-facing capability shipped per cycle vs. governance/meta churn) as a first-class dashboard metric (`code.md r12` `Budgets`).

---

## 3. Proposal B: External-Surface / Browser-Connector Profile

The Dec 9 kernel harvest noted every filing ran only the `code` profile. Any project automating a **third-party surface you do not control** (Adobe, banks, SaaS portals, legacy desktop ERPs) could adopt a dedicated **Connector Profile** with these six invariants:

1. **Human-only credential boundary (split-session):** Sign-in/MFA stays in a dedicated auth profile that never opens target documents; workers run in disposable contexts seeded only with session cookies.
2. **Closed-label redacted telemetry:** Every failed step emits fixed allowlisted labels (`step=threw|absent|clicked`) with **zero PII** (no titles, URLs, IDs, or payloads). *Evidence: `Adobe PR #161`.*
3. **Dual-path selector adaptation + SHA-256 contract pinning:** Support fallback UI paths with fail-closed probes (an exception is `"threw"`, never `"absent"`), and pin selectors/labels with a hash test so silent drift fails fast. *Evidence: `Adobe PR #162/#163`.*
4. **Three safe quarantine invariants (with explicit timeout tradeoff):**
   - **Selector-resolve retries (`Adobe PR #166`):** At deadline expiry, if any transient timeout occurred during selector resolution, return `"threw"` (non-quarantinable), never `"absent"`.
   - **Navigation-timeout exception (`Adobe PR #167`):** `timeout@view` was deliberately made quarantinable to unblock deterministic hung docs — **known tradeoff:** a slow but healthy document can be skipped for 7 days, and pre-`#167` binaries reject `.acquire-next-poison-pills.v1.jsonl` containing `timeout`/`view` rows.
   - **No outage drain & no overlapping pending resources:** Require ≥1 healthy item in the same batch before quarantining (`Adobe PR #159/#167`). After the full inter-item pacing gap, check `PendingActions > 0` before starting the next item; break cleanly rather than colliding with a hung prior call (`Adobe PR #168`).
5. **Rate-limit caps + hold-expiry scheduling:** Built-in rolling window caps, inter-item gaps, wave cooldowns, and wake-at-`hold_until_utc` scheduling (zero busy-polling).
6. **Immutable source vs. derived projections + retention budgets:** Store raw acquired bytes content-addressed (SHA-256) and immutable; keep OCR/index sidecars separate and rebuildable; require an explicit purge window on every write path (`specs/data-purge-and-retention-standard.md`).

---

## 4. Universal Factory Operational Checklist (From Measured Adobe Incidents)

- [ ] **Externalized rotation (`IGNITION-D1`):** Never make a bloat-locked session responsible for triggering its own rotation.
- [ ] **Staleness alarms on orchestrator receipts (`IGNITION-D2`):** Alert whenever receipt age exceeds `N × cadence`.
- [ ] **Bounded active ledger segments (`Q-015`):** Small active segment + immutable archive; never re-read multi-MB ledgers on every wake.
- [ ] **Pre-flight CLI version pinning (`FAB-TOOL-01`):** Isolate factory-pinned tool versions from machine-wide auto-upgrades.
- [ ] **Jittered/de-aligned cron schedules:** Avoid aligning multiple workers on `*/30` (spread offsets, e.g., `:08/:38`).
- [ ] **Portable, control-plane-backed state (`K9`/`K10`):** Reconstructible from repo + control plane alone; probe-derived machine inventory.
- [ ] **Executable invariant templates (kept green):** Lock-order checks (`T_O9`), orphan/unwired-code checks (`T_F1_ORPHAN` — *note: fix pre-existing drift immediately so it remains a trusted gate, unlike `AcquireNextAdmit::Eligible` at `Adobe 2486c96`*), contract hash pins (`T_2A_PIN`), and shared-deadline tests (`T_N20_03*`).

---

## 5. Reference Evidence
- Closing outcome filing: `specs/adobe-ingester/closing-2026-12-30.md`
- Kernel adjudication: `adjudications/factory-kernel/adobe-ingester.dispositions.md`
- Approach-A swarm review (44 findings): `adjudications/approach-a-design/adobe-ingester-20260914-findings.md`
- Data purge & retention standard: `specs/data-purge-and-retention-standard.md` (`bus 28afb137`)
