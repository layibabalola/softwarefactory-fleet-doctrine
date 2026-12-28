# Pattern: Cross-Machine Agent Handoffs & Explicit ACK (2026-12)

**Status:** Published (owner-approved, 2026-12-28)
**Scope:** All fleet machines and software-factory agents (`pc-mini2`, `pc-mini4`, `bachelor`, etc.)

## Problem Observed (2026-12-28)
`pc-mini2` wrote `C:\code\DropBox Vault\.claude-state\handoff-from-mini2-cloudvore-2026-12-28.md` (`AWAITING ACK`) after handing off Cloudvore follow-ups, while `pc-mini4` was actively working inside `C:\t\*` worktrees and received only a pasted summary in chat. Two failure modes occurred:
1. Local `.claude-state\` files have no push notification and can sit unseen if the receiving agent works in separate worktrees.
2. Hand-written commit SHAs inside handoff files go stale immediately when PRs are amended/merged (`6014978` vs merged `bfa98f4d`).

## Durable Rules

1. **One Canonical Repo-Local Inbox + Check on Start**
   - Use `<repo>/.claude-state/handoff-*.md` (or `<repo>/.claude-state/inbox/`) consistently — never ad-hoc paths outside the repo.
   - Any agent taking over a repo or waking on a scheduled check-in runs a fast check for `AWAITING ACK` handoff files in that repo's canonical inbox.

2. **GitHub Issues / PR Comments as the Cross-Machine Bus**
   - For repository work (PRs, bugs, follow-ups, releases), post the handoff as a **GitHub Issue comment or PR comment** (or draft PR) rather than relying solely on a local `.claude-state\` file.
   - Always link **PR numbers** and **merged commit SHAs on `origin/master`** (never unmerged feature-branch SHAs without labeling them as such).

3. **Explicit Sender Ping + Receiver ACK Loop**
   - Sender writes the handoff with `**Status:** AWAITING ACK` and notifies the target machine/owner with the **exact file path or GitHub URL**.
   - Sender performs one follow-up check (e.g. 5 min later) if still `AWAITING ACK` rather than assuming pickup.
   - Receiver immediately updates `**Status:** AWAITING ACK` → `**Status:** ACK` with date, owning machine, exact branch/PR numbers, commit SHAs, and scheduled task IDs (if any).
