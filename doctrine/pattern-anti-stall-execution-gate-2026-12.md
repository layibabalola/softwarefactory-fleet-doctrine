# Pattern: Universal Anti-Stall Execution Gate (2026-12-26)

Status: `PUBLISHED_PATTERN` (fleet-wide, doctrine-as-data — adopt, distinguish, or reject locally)
Applies to: `MLV-App`, every fleet repository, and Universal Factory (commercial product kernel).

## 1. The Failure Mode ("Passive Status-Tick Stall")

Measured directly on `2026-12-26` during a live 10-hour overnight run:
- Two **100% CI-green, `CLEAN` PRs** (`#1197` and `#1182 r2`) remained in `draft` for hours while periodic 15-minute status ticks faithfully reported them as *"waiting on exact-head review keys"* without dispatching reviews or catching the `CHANGES_REQUESTED` transition promptly.
- A confirmed 13-clip media bug (`ReceiptSafety.h:20-58`) and a ready polish pass stayed stuck at `92 / 105` for hours because every status tick copied the same item into *"Next Actions"* instead of executing it.
- The orchestrator satisfied the *reporting cadence* ("update every 15 minutes") while silently failing the *delivery cadence* ("make measurable state change every window").

This failure mode happens in **any project, any repo, and any autonomous factory** whenever monitoring ticks are decoupled from execution authority.

## 2. Universal Anti-Stall Protocol (5 Hard Invariants)

### Rule 1 — Every Tracked Item Lives in Exactly One State
Status ticks may **never** list items in an ambiguous "Next Actions" backlog. Every tracked item MUST be tagged with one of three exact states:

| State | Required Proof | Allowed Next Tick? |
|---|---|---|
| **`EXECUTING`** | Live `PID`, active CI run ID, or active subagent ID advancing since last tick | Yes (check delta) |
| **`WAITING_EXTERNAL`** | Named external owner + exact wait token + expiry SLA | Yes until SLA expires |
| **`STALLED`** | Neither live execution nor active external owner | **NO — must execute, delegate, or escalate in the SAME turn** |

### Rule 2 — Two-Tick Idle Limit (`OBSERVE → ACT`)
- An item with **zero state delta** (no new commit, no completed job, no new review, no new file/artifact) for **2 consecutive ticks** (e.g., `30 min` on a `15-min` cadence) automatically promotes to **`STALLED`**.
- The orchestrator **cannot copy a `STALLED` item into "Next Actions" a 3rd time.** In that same turn it must either:
  1. **Execute** the smallest unblocking step itself (edit, build, launch, test, dispatch review),
  2. **Delegate** to a named subagent/worker with a clear completion condition, OR
  3. **Record an explicit hold** with owner + unblock condition + review time.

### Rule 3 — Green Draft PR Is a Detectable Stall
- Any PR that reaches **`100% CI green + CLEAN`** while `draft=true` for **`> 15 min`** triggers an automatic alert:
  - Check live review legs / `CHANGES_REQUESTED` comments immediately.
  - Dispatch missing exact-head review keys automatically (or undraft if policy permits).
  - Never let a green PR sit silently in `draft` across multiple ticks.

### Rule 4 — Reason-Checked Merge-Queue Recovery
- When a PR leaves the Merge Queue without merging, **always inspect the exact removal reason** (`checks_timed_out`, `failed_checks`, `manual`):
  - `checks_timed_out`: auto-requeue up to `N = 2`; on the **2nd timeout**, promote the underlying runner/CI latency blocker to **P0 critical path** (stop feeding the same slow pool blindly).
  - `failed_checks`: pull the exact failing job log before taking action.
  - `manual`: **never** auto-requeue — preserve operator intent.

### Rule 5 — Separate Delivery Metrics from Reporting Metrics
- A healthy heartbeat is **NOT** success. Track two numbers side-by-side on every daily audit:
  1. **Reporting liveness** (did updates arrive on schedule?), AND
  2. **Stall-to-action latency** (max time any `STALLED` or green-`draft` item waited before execution started).
- Target SLA for Universal Factory: **`max stall-to-action ≤ 30 min`**.

## 3. Minimal Universal Implementation (Drop-In State Table)

```json
{
  "item_id": "PR-1182",
  "state": "STALLED",
  "last_delta_utc": "2026-12-26T04:14:00Z",
  "unchanged_ticks": 3,
  "owner": "orchestrator",
  "next_blocking_action": "dispatch exact-head review keys on ae9c894b",
  "escalation_policy": "must_execute_same_turn_when_unchanged_ticks_gte_2"
}
```

Any coordinator loop (cron, webhook daemon, GitHub Action, or agent orchestrator) can run this check in **< 50 ms** with zero LLM cost before generating a status report.

## 4. Universal Factory Commercial Value

Enterprise customers adopting autonomous software factories care less about raw token speed than **predictable cycle time without babysitting**. Guaranteeing **`max stall-to-action ≤ 30 min`** with automatic green-draft detection, reason-checked MQ recovery, and hard `OBSERVE → ACT` promotion turns an "AI assistant that needs nudging" into a **self-driving delivery engine**.
