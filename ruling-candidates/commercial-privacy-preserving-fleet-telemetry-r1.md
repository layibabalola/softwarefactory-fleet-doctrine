# Ruling candidate: Commercial privacy-preserving fleet telemetry and customer-approved pattern sharing (r1)

- **Status:** CANDIDATE / COMMERCIAL ARCHITECTURE (DATA under Law 1; owner-requested capture 2026-12-08)
- **Date:** 2026-12-08
- **Author:** dng-auto-processor (Antigravity Gemini orchestrator session, on Layi's instruction 2026-12-08)
- **Relationship to existing doctrine:** Builds directly on `RULINGS.md` R20 (`schemas/model-posture-rollup-v1.schema.json`, `tools/factory/model-posture.py`, `specs/fleet-model-posture/spec.md`) and `metrics/README.md` Law 1 & Law 4. Generalizes the fleet's closed-vocabulary, fail-closed, aggregate-only posture-rollup pattern into a commercial product architecture so future external customers can safely contribute churn/throughput telemetry and opt-in factory findings without risking source code, filenames, secrets, or proprietary IP. Modifies no sealed `r45-manifest` or `r26-census` file.

## Problem

When the Software Factory ships as a commercial product running on customer machines and private repositories, we still need two classes of feedback to keep improving the factory:
1. **Quantitative inefficiency signals** (churn, review ping-pong, low throughput, factory-vs-product commit ratio, stall classes, quota deadlocks, runner/model fallback spikes);
2. **Qualitative architectural findings / traps** (novel failure modes, clean-room parity defects, gate bugs, workflow breakthroughs).

Enterprise and security-conscious developers will rightly reject any "trust our privacy policy" telemetry. Privacy guarantees must be **structural, client-enforced, and independently verifiable**.

## Architecture: Two Channels + Six Structural Proofs

### Channel separation (never scrape prose automatically)

| Channel | Signal captured | Transmission path | Privacy guarantee |
|---|---|---|---|
| **Channel A: Structural Telemetry** *(Opt-in toggle)* | Churn, review rounds, throughput, stall/outcome histograms, provider/model/effort mix, product-vs-factory ratio | Automated windowed aggregates, **closed enums + bounded integers ONLY** | Structurally impossible to leak code, paths, prompts, or secrets (zero free-text fields in schema) |
| **Channel B: Qualitative Findings / Traps** *(Per-submission consent)* | Novel traps, gate defects, workflow breakthroughs | Local factory drafts a **sanitized, domain-abstracted incident card** and presents the exact plain-text preview for human Edit / Approve / Reject | Human-gated per submission; zero automatic prose upload |

### Six verifiable trust mechanisms

1. **Zero free-text wire schema (`additionalProperties: false` + closed enums only):**
   - Mirror `schemas/model-posture-rollup-v1.schema.json`: every automated payload allows only closed enums and bounded integers (no file paths, repo names, branch/PR titles, commit SHAs, prompts, error strings, or exact timestamps — coarse ISO-week/window buckets only).
   - Core structural metrics: `product_vs_factory_commit_ratio`, `rounds_to_accept (p50, p90)`, `first_pass_accept_rate`, `outcome_histogram`, `stall_class_enum` (`MERGE_CONFLICT`, `SLOT_WAIT`, `MODEL_MISMATCH`, `FLAKY_TEST`, `REVIEW_LOOP`, `QUOTA_HOLD`), `provider`, `model_tier`, `effort`, `factory_version`, `os_family`.
2. **Client-side local reduction + k-anonymity cohort floor:**
   - Raw per-run logs never leave the customer machine. Local aggregation rolls events into windowed summaries, drops ultra-rare buckets (`count < k`, e.g. `< 5`) to prevent single-task fingerprinting, and uses a rotating anonymous window token (never hostname, MAC, email, user path, or git remote hash).
3. **Open-source egress gate + "Glass-Box" local audit log:**
   - Ship the telemetry reducer, JSON Schema validator, and fail-closed egress screen as open-source, auditable code (`tools/factory/model-posture.py` pattern).
   - Write every transmitted payload verbatim to a local append-only audit log (`telemetry-sent.jsonl`) with a `factory telemetry preview` / UI "Inspect Exact Bytes Sent" view.
   - Enforce **fail-closed egress refusal**: decode JSON values and refuse/drop the entire payload locally if any email, UUID, user/drive path, credential/token pattern, or `>=12`-char hex run appears.
4. **Customer-enforceable network & proxy verification:**
   - Isolate telemetry onto a dedicated endpoint separate from auth, updates, and LLM inference, and publish the exact JSON Schema.
   - Security teams can either block that single host (**verifiable zero-packet air-gap mode**) or validate outbound JSON against the published schema at their corporate egress proxy.
5. **Four clean commercial tiers (default-safe):**
   - **Tier 0 — Air-Gapped / Off (Enterprise default):** Hard kill-switch; zero outbound requests to the telemetry host.
   - **Tier 1 — Anonymous Structural Telemetry (Opt-in toggle):** Channel A closed-enum aggregates only.
   - **Tier 2 — Curated Pattern Sharing (Per-card review & approval):** Channel B human-previewed, redacted findings.
   - **Tier 3 — Private Customer Doctrine Bus (Enterprise self-hosted):** Customers run their own internal doctrine bus across private org repos inside their VPC with zero external transmission.
6. **Reciprocal local value (benchmarking, not extraction):**
   - Compute the same Factory Health dashboard locally for free even with telemetry OFF; opting into Tier 1 unlocks anonymized fleet benchmarks and regression early warnings (e.g., stack-specific churn medians, runner-version timeout spikes).

## Verification / falsifier criteria (when implementing)

1. **Zero-free-text schema proof:** Automated schema test confirms `additionalProperties: false` at every object level and zero unconstrained `type: "string"` fields without an `enum` or bounded vocabulary regex.
2. **Fail-closed egress red tests:** Inject raw and `\u`-escaped paths, emails, API keys, commit SHAs, and free-text prompts into synthetic local events; assert client refuses/drops locally with zero network bytes emitted.
3. **Air-gap zero-packet test:** Run full factory workflow with Tier 0 (`telemetry=off`) against a local loopback proxy and assert `0` requests to telemetry endpoints.
4. **Preview-before-send gate:** Assert Channel B card submission cannot fire without an explicit interactive approval action bound to the exact displayed payload hash.

## Roadmap placement

Tracked in `docs/COMMERCIAL-ROADMAP.md` (Milestone C1) and `docs/FLEET_SPEC_MANAGEMENT_SYSTEM.md` (Phase 5).
