# Pattern: Immediate Owner-Blocker & Policy-Hold Escalation SLA

- **Published:** 2026-12-27 (from `MLV-App` PR `#1197` `NO_GO` postmortem)
- **Scope:** All software factory hubs, orchestrators, and commercial deployments
- **Status:** Active mandatory pattern

## Failure Mode (Measured Incident)

PR `#1197` (self-hosted `merge_group` runners, **`65/65` CI green**, `opus` + `fable` **`APPROVE`**) sat silently parked for **5+ hours** (`12:10 PM → 5:27 PM CST`) because:
1. A design review returned **`NO_GO`** citing a prior **`2026-10-31` policy ruling** that only the **owner** could supersede.
2. Periodic status ticks reported only the raw check label (`review/ci-integrity: FAILURE` / `UNSTABLE`) without pulling the latest comment body or flagging an **owner-only decision**.
3. A token permission gap (`HTTP 403` on `/actions/runners` and `/actions/variables`) was likewise not surfaced until the owner explicitly asked.

## Commercial-Grade Prevention Rule

Whenever any tracked PR, queue item, or automation dependency hits a **human/policy/permission blocker**, orchestrators **must escalate it immediately** (within 1 tick / ≤ 15 min) instead of echoing a generic `UNSTABLE` / `BLOCKED` status:

| Blocker Class | Detection Signal | Required Escalation Format |
|---|---|---|
| **`OWNER_RULING_CONFLICT`** | Latest comment contains `NO_GO`, `ruling`, `withdraws`, `supersedes`, or `owner decision` | Pull exact quoted reason + age + **one-line copy/paste ruling** to unblock |
| **`PERMISSION_GAP`** | Any `HTTP 403` / missing scope on GitHub/API calls | Name exact endpoint + required scope + manual UI fallback |
| **`REPEATED_FAILURE`** | Same check/shard fails `>= 2` consecutive runs | Pull actual `[FAIL]` line immediately — **never** keep rerunning blindly |
| **`STALE_BLOCKER`** | Any PR sits `UNSTABLE` / `BLOCKED` unchanged for **`> 60 min`** | Auto-inspect latest review comment bodies on the next tick |

## Output Contract (Top of Status Update)

Always place **Actionable Owner Blockers** *above* the routine PR table:

```markdown
### NEEDS YOUR DECISION (Escalated Immediately)
- **[OWNER_RULING_CONFLICT · age 5h 17m] PR #1197:** Blocked by `2026-10-31` hosted-only ruling despite `65/65` CI green.
  - **One-line unblock:** "supersede the 2026-10-31 ruling — route trusted merge_group runs onto mlv-win-fast"
```

## Why This Matters for a Commercial Factory
- Prevents silent multi-hour stalls on high-leverage PRs (`#1197` blocked **entire-repo CI throughput** for 5+ hours).
- Separates **machine-solvable work** (keep executing silently) from **human-only authority** (surface loudly, once, with a 1-line decision).
- Complements `pattern-anti-stall-execution-gate-2026-12.md` and `pattern-host-concurrency-cap-and-priority-2026-12.md`.
