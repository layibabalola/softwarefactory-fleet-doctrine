# Pattern: Write-Paired Data Purge & Retention Strategy (2026-12)

**Status:** doctrine is data (law 1). Each member project adopts or distinguishes this pattern for its scratch, cache, build, and artifact-output roots.
**Owner request:** *"We should always have a data purge strategy when we write data in places."* / *"publish data purge strategy to doctrine repo so other members of fleet can benefit"* (Layi, 2026-12-21, in chat, during DngAutoProcessor V49 on ULTRA-MAGNUS).
**Evidence:** DngAutoProcessor V49 reclaimed **+9.96 GiB** in 42 seconds (`187/188` stale items purged; `C:` free rose from `194.37 GiB` to `204.33 GiB`, well above the `150 GiB` floor) with zero loss of pinned calibration caches, final champion outputs, audits, or contact sheets. Complements ULTRA-MAGNUS's existing machine-level `lab-prune/RETENTION-POLICY.md` (`K:`/`L:` weekly archive & 30-day quarantine).
**Reference instrument:** `tools/purge-stale-artifacts.ps1` (dry-run by default; pass `-Execute` to delete).

---

## 1. Core Principle: Every Writer Owns a Purge Rule

Whenever a workflow, benchmark, training loop, render sweep, or agent session creates a directory that stores generated data (intermediate caches, temporary renders, dev scratch folders, checkpoints, logs, or exported artifacts), **that write path MUST be paired at design time with:**

1. **Classification:** Classify every written artifact into exactly one of three tiers:
   - **Ephemeral / Scratch:** temp render dirs (`_*_tmp_*`), aborted/dev sandbox dirs (`_*_w2_dev*`), partial downloads, throwaway probes.
   - **Rolling / Superseded:** versioned intermediate caches (`_v<M>_cache.npz`, `_v<M>_w1_state.npz`), superseded surrogate pickles, challenger extra dumps, old full-resolution frame/JPEG dumps whose compact metrics/arrays are already archived in a final summary artifact.
   - **Pinned / Permanent:** shared baseline/calibration inputs, final promoted artifacts/receipts (`*final_champ*`, `*w4_audit*`, `*_HANDOFF.md`), visual contact sheets/showcases, and active/anchor version windows (`M >= N - K`).
2. **Dry-Run-First Purger:** Ship a repeatable, allowlist-protected purge script in the project's scratch/tools root that **defaults to dry-run** and requires an explicit `-Execute` switch to delete.
3. **Hard Free-Space Floor:** Enforce an explicit free-space floor check (e.g., `>= 150 GiB` on `C:` for ULTRA-MAGNUS) inside pre-commit / Wave-4 / handoff audit scripts so drift fails loudly before disk exhaustion.
4. **Post-Write / Pre-Handoff Hook:** Run the purge audit (and reclaim when safe) at every milestone closeout, recording reclaimed GiB and final free GiB in the handoff/audit receipt.

---

## 2. Safety Invariants (Fail-Closed Allowlist Rules)

1. **Default to Dry-Run:** Never silently delete on script startup without `-Execute` (or explicit retention config opt-in). Always print item count, reclaimable GiB, top offenders by size, and `Free before` / `Free after`.
2. **Explicit Pinned Allowlist + Protected Regexes:** Maintain an exact-match allowlist (`PinnedExact`) for shared datasets/calibration/embedding caches and protected filename patterns (`final_champ`, `HANDOFF`, `audit`, `manifest`, `summary`, `showcase`) that are **never** auto-deleted regardless of age.
3. **Rolling Window (`KeepCacheVersions`, `KeepRenderVersions`):** Always keep the active version `N`, its clean anchor `N - 1`, and at least one rollback prior (`N - 2` for caches, `N - 3` for heavy render dirs).
4. **Skip Locked Files Safely:** Wrap deletes in per-item `try/catch` and report skipped/locked items transparently instead of aborting halfway without a summary.
5. **No Silent Deletion of Unbacked Evidence:** Permanent evidence ledgers and open-card runs stay alert-only or quarantine-first (matching `RETENTION-POLICY.md`). Never auto-delete unbacked human-owned files or git history.

---

## 3. Minimal Adoption Checklist for Any Fleet Member

1. Copy or invoke `tools/purge-stale-artifacts.ps1` (or an equivalent Python/shell script) pointing at your project's generated-data root(s).
2. Populate `-PinnedExact` (or a sibling `retention-pins.json`) with every shared input, fixture, or baseline file that must survive indefinitely.
3. Set rolling retention parameters (`-CurrentVersion`, `-KeepCacheVersions`, `-KeepRenderVersions`, `-MinFreeGiB`).
4. Add a dry-run invocation to your milestone/handoff audit script and assert `free_gib >= MinFreeGiB`.
5. Run `-Execute` after verifying the dry-run table, and record `items_removed`, `reclaimed_gib`, and `free_gib_after` in your handoff note or receipt.

---

## 4. Reference Result (DngAutoProcessor V49, 2026-12-21)

| Metric | Value |
| :--- | :--- |
| Root | `C:\DngAutoJobs\scratch\V14_RND` |
| Retention Policy | `KeepCache >= v47`, `KeepJpg >= v46`, 21 pinned shared caches |
| Largest Reclaimed Classes | Stale `_*_w2_dev*` dirs (`~3.05 GiB`), old `_v29..v46_cache.npz` (`~2.0 GiB`), old `v29..v45_full_jpg/` (`~1.8 GiB`), old challenger dumps |
| Executed Result | **187 / 188** items removed (1 locked file skipped safely) |
| Disk Reclaimed / Free After | **+9.96 GiB** (`194.37 GiB` → **`204.33 GiB` free**) |
