# Software Factory Commercialization Roadmap

Status: **LIVING ROADMAP** (owner-initiated 2026-12-08; DATA under Law 1). Tracks commercial-product milestones that build on the internal fleet doctrine without breaking any sealed internal pins.

---

## Milestone C1 — Privacy-Preserving Fleet Telemetry & Customer-Approved Pattern Sharing

- **Owner ask (2026-12-08):** Enable commercial Software Factory users to opt into anonymous telemetry and share reusable efficiency/churn/throughput findings without risking private code, paths, credentials, or proprietary project data.
- **Reference architecture:** `ruling-candidates/commercial-privacy-preserving-fleet-telemetry-r1.md` (extending `tools/factory/model-posture.py` and `schemas/model-posture-rollup-v1.schema.json`).
- **Deliverables:**
  - [ ] **C1.1 — Closed-Vocabulary Aggregate Schema (`commercial-factory-telemetry-v1.schema.json`):** `additionalProperties: false`, closed enums + bounded integers only (zero free-text fields, coarse period buckets, product-vs-factory ratio, review rounds p50/p90, stall-class histograms, provider/model/effort mix).
  - [ ] **C1.2 — Open-Source Client-Side Reducer & Fail-Closed Egress Screen:** Local window aggregation, `k >= 5` rare-bucket suppression, rotating non-identifying tokens, decoded-JSON Law 4 screen (refuse/drop on any email, path, token, UUID, or `>=12`-char hex run).
  - [ ] **C1.3 — "Glass-Box" Audit Log & Preview UI/CLI:** Local append-only `telemetry-sent.jsonl`, `factory telemetry preview`, and UI **"Inspect Exact Bytes Sent"** viewer.
  - [ ] **C1.4 — Four Privacy Tiers & Verifiable Air-Gap Mode:** Tier 0 (Off / zero-packet enterprise default), Tier 1 (Opt-in anonymous structural aggregates), Tier 2 (Per-card human-previewed & approved abstracted trap/pattern sharing), Tier 3 (Self-hosted private enterprise doctrine bus inside customer VPC).
  - [ ] **C1.5 — Dedicated Telemetry Endpoint & Reciprocal Fleet Benchmarks:** Isolated telemetry host verifiable by corporate egress proxies + local Factory Health dashboard (free offline) with opt-in anonymized fleet benchmark comparisons.
- **Acceptance proof:** Zero-free-text schema check, decoded/escaped PII red tests (0 bytes emitted on refusal), loopback air-gap 0-packet test, and payload-hash-bound approval test for Channel B qualitative submissions.

---

## Milestone C2 — Provider-Agnostic Multi-Family Orchestration & Discovery Lab

- **Reference architecture:** `RULINGS.md` R22 (`policy/model-posture.json`), `ruling-candidates/gemini-provider-onboarding-and-posture-r1.md`, `ruling-candidates/two-speed-discovery-and-forensic-negative-gate-r1.md`, `ruling-candidates/orthogonal-error-decomposition-and-clean-room-parity-r1.md`, `ruling-candidates/periodic-adversarial-strategy-audit-r1.md`.
- **Deliverables:**
  - [ ] **C2.1 — Provider-Agnostic K6 Gate Routing:** Any two distinct independence classes (`{claude, codex, gemini}` + future onboarded providers) with zero hardcoded two-vendor stalls.
  - [ ] **C2.2 — Built-In Two-Speed Discovery Lab + Mandatory Top-K Forensic Negative Gate:** Fast read-only offline evaluation lane + automated top-K residual check before retiring experiments as `MEASURED-NEGATIVE`.
  - [ ] **C2.3 — Clean-Room Parity & Periodic Adversarial Strategy Audit:** Automated fresh-input parity check and non-blocking diversity-seat strategy audits on product stalls.
