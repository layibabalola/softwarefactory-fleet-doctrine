# Data Purge and Retention Standard

**Status:** Owner Directive (published `2026-12-21`)  
**Scope:** All fleet repositories, agents, automation scripts, workers, installers, and customer-facing hosts (local, on-prem, and cloud).

## Rule

Every write path that creates or appends files, logs, processed queues, scratch artifacts, telemetry, temporary cloud/SSM documents, database rows, or backups **MUST define an explicit retention window and safe purge mechanism up front**.

Unbounded write paths are a defect.

## Required Properties for Every Write Path

1. **Named retention window:** State how long artifacts are kept (e.g., 90 days for `Processed\` queues, 14–30 days for diagnostic/application logs, immediate deletion for ephemeral staging artifacts).
2. **Concrete purge mechanism:** Implement automated cleanup (scheduled job, in-process periodic sweep, cloud lifecycle rule, or `try`/`finally` cleanup) rather than relying on manual deletion.
3. **Fail-closed safety checks:**
   - Never delete active, in-flight, or unprocessed records.
   - Verify the cutoff timestamp/age (and target directory/prefix scope) before deleting.
   - Never delete after a failed archive/copy step when archival is required first.
4. **Dry-run / observability:** Log purged counts, cutoff used, and errors (without leaking secrets or raw customer payloads). Where practical, support a dry-run mode or explicit test proving newer files are preserved.
5. **Bounded size where time alone is insufficient:** Apply log rotation or size caps for high-frequency logs and caches so bursts cannot exhaust disk between scheduled sweeps.

## Recommended Baseline Defaults

| Artifact Class | Default Retention | Purge Mechanism |
|---|---|---|
| Ephemeral scratch dirs, staging folders, temp cloud/SSM documents | Immediate (end of run) | `try` / `finally` cleanup |
| Processed integration queues (`Inbound\Processed\`, `Outbound\Processed\`) | 90 days | Weekly/scheduled sweep by UTC age |
| Application / worker / automation logs | 14–30 days + size cap | Rolling log files + age sweep |
| Diagnostic bundles & local evidence caches | 30 days (unless pinned for an active incident) | Scheduled sweep or explicit lifecycle rule |
| Quarantine / `Errors\` payloads | Retain until triaged + resolved, then apply archive/retention | Explicit operator closeout or post-resolution window |
| Database telemetry / high-churn audit tables | Documented policy per table (e.g., 90–180 days) | Batched purge job avoiding long locks |
| Backups / snapshots | Defined count or day-based policy | Automated rotation / lifecycle policy |

## Checklist for Reviews & PRs

When reviewing any change that introduces or modifies a write path, verify:
- [ ] Where does it write, and what bounds its growth?
- [ ] What is the retention window?
- [ ] What mechanism actually deletes expired data?
- [ ] Can the purge ever remove active, unprocessed, or unarchived data?
- [ ] Is the purge behavior covered by a test or verification receipt?

## Reference Examples

- **TopBuilder Sage 300 / Sage 100 Producers (`C3389` / `C3390`):** Weekly 90-day purge of `Processed\` folders with unit-test verification that files newer than 90 days are preserved.
- **AWS SSM temporary documents:** Delete session-created temporary documents in a `finally` block so account document quotas are never exhausted.
- **Adobe Document Cloud Ingester (`adobe-document-cloud-ingester`, PR #164 @ `94d64b1`):**
  - Full inventory documented in `docs/DATA-RETENTION.md` covering both `%LOCALAPPDATA%` and `%APPDATA%`.
  - Best-effort `AcquireNextReceipts.PruneRunArtifacts` enforces **30 days AND keep newest 200 per pattern** (`run-*.receipt.json`, `run-*.detail.txt`, `alert-*.json`) so clock jumps cannot wipe recent evidence, and never touches `run-*.stub.json`.
  - **Key cross-repo lessons from adversarial review:**
    1. **Prune last:** Run best-effort cleanup *after* receipt, alert, and stub removal so a slow or failing purge never delays alerts or leaves stale stubs behind.
    2. **Inventory companion roots & witnesses:** Ledger compaction/purge rules must account for out-of-tree witnesses (e.g., Roaming `%APPDATA%\...\acquire-next.init`), binding files (`.acquire-next-binding`), and per-profile browser dirs (`Cookies` must be preserved while caches can be swept).
    3. **Document derived-artifact coupling:** If deleting rebuildable sidecars (e.g., `derived-ocr/`), note whether a companion state ledger (`ocr-scan` / `ocr-worker`) must be reset so regeneration actually runs.
    4. **Delete ephemeral diagnostic probes immediately** after root-cause capture so scratch scripts never linger on disk.
