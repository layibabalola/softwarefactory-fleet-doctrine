# Ruling candidate: typed provider content-filter terminal, neutral verifier framing, and provider-agnostic K6 failover R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App 12-workstream cross-session audit, 2026-12-07.

Relationship to existing doctrine: **extends** `specs/fleet-factory-kernel.md` r5 (`K6`, `K8`, `K10`), `specs/fleet-factory-kernel/profiles/code.md` r11 (`Independent key (K6)` and `Resource terminals (K5)`), `specs/multi-provider-failover-pattern.md`, and `TRAPS.md:13386` (adversary prompt framing); **supersedes** none. (Checked via `git grep -i -E "content.filter|cybersecurity|failover|ATTACKER" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `7a74d41a`: no prior ruling candidate classifies provider content-filter refusals or bans adversarial roleplay framing in verifier prompts.)

## The gap (measured in MLV-App, 2026-12-07)

1. **Content-filter aborts masked as generic errors:** Across three independent lanes — PR `#1016` (`DEBAYER-ADVISOR-1` r14, 8 consecutive errors r7..r14 with 0 keys dispatched), PR `#1027` (`RECEIPT-XML-ADJACENT-ELEMENTS-1` r4), and `UM-FULLSCREEN-CAPTURE-STALE-SURFACE-1` r1 — Codex (`gpt-6.2-sol`) aborted at 95k–159k tokens with `"ERROR: This content was flagged for possible cybersecurity risk"` while inspecting ordinary C/XML/PowerShell parser code under an `"ATTACKER role"` / `"Attack each invariant"` prompt. The launcher recorded `providerRefusal: null` and the adversary runner logged `errorCause: "stderr-copy"`, burning retries and deadlocking `mechanical-keys.ps1` (`KEY_DISPATCH_HEAD_UNREVIEWED`).
2. **Single-vendor quota hold deadlocks K6 review gates:** When Claude's weekly quota hit `100% HOLD` on `2026-12-07T17:37Z` (resetting Dec 13), `queue-drain.ps1` dropped to `producers=0/16`, `MECHKEYS` skipped `11/11` candidates, and **five already-CLEAN 60/60-CI-green product PRs (`#1010, #1009, #1007, #962, #970`)** stalled solely because review seats were hardcoded to Claude + Codex rather than any two independent K6 classes (despite Codex and Gemini remaining available).

## Proposed rule

1. **First-class `provider-content-filter` terminal:** Launchers must detect provider safety/cybersecurity content-filter aborts on stdout/stderr/exit-status and record `providerRefusal.kind = "provider-content-filter"` (never `null` or `stderr-copy`). A content-filter abort is a typed provider terminal with zero subject penalty and triggers automatic neutral-framing retry or cross-family verifier failover.
2. **Neutral verifier framing:** Retire `"ATTACKER role"` / `"Attack each invariant"` / exploit-simulation phrasing from all verifier and adversary prompt templates. Use neutral correctness, concurrency, and boundary-condition audit wording.
3. **Provider-agnostic K6 seat routing:** Independent verification under K6 binds to **distinct independence classes** (e.g., any two distinct families from `{Claude, Codex, Gemini}` with fresh K10 inventory, or a non-producer hardware/CI/human verifier), never a hardcoded vendor pair. Exhausting one provider's quota routes both production and verification to surviving independent families so the factory satisfies K8 ("Capacity never stalls the factory").

## Close condition

Steward adjudicates alongside `adjudications/factory-kernel/mlv-app.md` under kernel §5; member projects update launcher refusal parsers, verifier prompt templates, and K6 seat tables, then publish `ADOPT` / `DISTINGUISH` / `REJECT`.
