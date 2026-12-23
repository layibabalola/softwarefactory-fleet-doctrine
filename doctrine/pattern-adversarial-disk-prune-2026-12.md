# Pattern: Adversarial Disk Audit & Multi-Layer Prune Strategy (2026-12)

**Status:** doctrine is data (law 1). Zero runtime authority until a member project adopts or distinguishes it. Extends [`pattern-data-purge-strategy-2026-12.md`](pattern-data-purge-strategy-2026-12.md) from single-writer artifact roots to **host-level & multi-repo disk reclaim**.
**Owner request:** *"execute recommended including option 1 and 2. defer option 3. adversarially swarm and investigate additional options and make recommendations"* / *"publish prune strategies to doctrine bus when finalized"* (Layi, 2026-12-23, ULTRA-MAGNUS).
**Evidence:** ULTRA-MAGNUS `C:` reclaimed **+103.5 GB** in a single session (**190.48 GB → 294+ GB free**; **183.35 GB** at initial check, `failed=0`), unblocked the stalled weekly `LabPrune` C-sensor after 2 weeks of silent failures, and uncovered **~100–145 GB** of additional low/medium-risk reclaim plus a **74.65%** backup-index cap risk (`bzfileids.dat`).

---

## 1. Core Principle: Pair Cleanup with Adversarial Disproof

A naive disk-usage scan ("delete the oldest big folders") reliably breaks live automation, corrupts backup state, or stalls on filesystem edge cases. Before any non-trivial reclaim, split discovery and red-teaming across **three independent lenses**:

1. **System & App Caches Lens:** `AppData\Local\*`, profile dot-folders (`.claude`, `.codex`, `.gemini`, `.nuget`), OS caches (`WinSxS`, `SoftwareDistribution`, Delivery Optimization, GPU OTA caches), pagefile/VSS. Always verify running processes, registry mappings (e.g., WSL2 VHDXs), and hardlink inflation (`WinSxS`).
2. **Worktrees, Runners & Temp Lens:** Registered git worktrees (`git worktree list`), dirty tracked edits, detached HEAD pin status, live Windows services/scheduled tasks, ACL-hardened release dirs, and **encoded/obfuscated path references** inside live runner jobs (e.g., base64-encoded payloads).
3. **Automation, Evidence & Backup-Index Lens:** Scheduled pruner receipts (why did the last N runs exit non-zero?), reparse/trailing-dot path bugs in recursive enumerators, append-only backup-index growth (file count vs. bytes), and USB RAID / archive copy bottlenecks.

---

## 2. Measured Prune Strategy Tiers

| Tier | Class | Examples (ULTRA-MAGNUS, 2026-12-23) | Rule |
| :--- | :--- | :--- | :--- |
| **T1: Ephemeral Build & Cache** | Regenerable, zero project history | Rust `target\debug` (43.8 GB), `npm-cache` (9.7 GB), stale CI source zips/dirs in `C:\temp` (~11 GB), `NuGet` caches (9.2 GB), `SoftwareDistribution\Download` (2.0 GB), GPU OTA/Downloader (6.1 GB) | Verify no active process holds files, then delete directly. |
| **T2: Guarded Automated Reclaim** | Idle worktrees & dead scratch trees | `c-reclaim.ps1` manifest (`manifest-20261223-180033Z.csv`): 34 `DELETE` worktrees (32.6 GB) + 61 `ARCHIVE` scratch dirs (5.1 GB) → **38.9 GB reclaimed, 0 failed** | Always dry-run first; generate manifest `< 1 h` before `-Apply`; census + `refs/archive/*` pin before `git worktree remove`; tar dead scratch trees to quarantine (`bsdtar` -> single file on USB RAID) before delete. |
| **T3: Evidence Archival (Offload, Don't Delete)** | Closed/idle evidence ledgers | `C:\DngAutoJobs\evidence` (`101.7 GB`, **667k files = 33.4%** of Backblaze's `C:` filelist): 15.24 GB immediately safe (`Closed/NoCard`, 0 open refs, no `.git`); larger `ENGINE-RENDER-SAMPLER-PARALLEL` (28.3 GB) & `STILLS-SKIP-SURFACE-K2` (12.3 GB) after card/bundle check | Pack into a single verified `bsdtar` archive on local SSD (never per-file copy to USB RAID), move to cold tier (`L:\DngLab\evidence`), leave `MOVED-TO-L.md` stub. |
| **T4: Churn-Cap Prevention (File Count)** | Backup index bloat | Backblaze `bzfileids.dat` at **15.25 GB / 20.43 GB (74.65%)**. Unexcluded high-churn dirs (`C:\ContextUltraWorktrees` 186.8k files, `.claude-worktrees$name\`, `slopbar-worktrees\`, `softwarefactory-fleet-doctrine\.codex-worktrees\`) | Exclusions (`<bzdirfilter whichfiles="none" />`) do **not** shrink append-only `bzdata`, so add exclusions proactively via the elevated helper to stop *new* churn from hitting the hard cap. |
| **T5: Defer / User-Owned Bulk** | Large non-dev data | Game libraries (`Steam` 1.62 TB, `Origin` 439 GB, `Ubisoft` 375 GB, etc.) | Defer to owner; move via each launcher's built-in library mover rather than manual symlinks or robocopy. |

---

## 3. Hard Safety Rules for Any Fleet Pruner

1. **Per-entry `try/catch` + `\\?\` prefix + no-follow reparse handling:** One malformed junction (`jdot`, `jdot2` with `\??\\\?\...dtgt.`) or trailing-dot directory (`dtgt.`) crashed `c-reclaim.ps1`'s `Get-TreeStats` (`RecurseSubdirectories=$true`, no `try/catch`) for **2 consecutive weeks**, silently blocking all `C-APPLY` reclamation. A single bad entry must degrade that subtree to `KEEP` + `ALERT`, never abort the whole sensor.
2. **Never delete junctions recursively:** Remove malformed directory junctions with `cmd /c rmdir "<junction>"` (never `Remove-Item -Recurse` or `rd /s`).
3. **Never trust plain-text grep alone for "is this folder referenced?":** Live automation can store paths base64-encoded inside job scripts (e.g., ULTRA-MAGNUS `C:\temp\MLV` 7.03 GB is referenced by running `MlvGpuProfileAgentV2` via base64 `QzovdGVtcC9NTFYv...`).
4. **Distinguish live daemons from log bloat inside `AppData\Local\*`:** Prune only rotated log/evidence subtrees (e.g., `SBP\1.1\evidence\observations-*.jsonl`), never the parent runtime root.
5. **Respect shell-metacharacter and DOS reserved names:** Worktree/fixture dirs containing literal `$name`, `${sha7}`, trailing dots/spaces (`dtgt.`, `frepo .  `, `att\j `), or DOS names (`nul`, `con`, `COM1`, `lpt1.x`) require `-LiteralPath`, single quotes, and `\\?\` Win32 paths.
6. **Never manually edit or delete append-only backup databases (`bzdata`) or hardlinked OS stores (`WinSxS`).**
7. **Always alert on unpruned `TIERS` ceiling drift:** On ULTRA-MAGNUS, `L:\DngLab\runs\...\offset-gate-c` exceeded the 600s lister timeout and kept the `TIERS` pass exiting `2` across Dec 6, 13, and 20. Time-boxed lower-bound measurements must be surfaced separately from clean passes.

---

## 4. Reference Checklist for Future Disk Incidents

1. Read the latest automated pruner receipt (`LAB-PRUNE/*.jsonl`) **before** scanning disk — check whether automation quietly stopped weeks ago.
2. Measure top-level hotspots with non-reparse-following enumeration (`robocopy /L /S /XJ /MT:16` or manual stack).
3. Run T1 safe cache/build cleanups first (verify no live process locks).
4. Unblock and run the pruner **dry-run** to emit a fresh manifest (`< 1 h`), audit `DELETE`/`ARCHIVE` rows, then `-Apply`.
5. Run an adversarial read-only audit before touching `evidence`, `AppData\Local\*`, `C:\temp\*`, `actions-runners`, or backup exclusions.
6. Record exact before/after free space, failed count, traps caught, and remaining top candidates in `RECEIPTS.md` / `TRAPS.md`.
