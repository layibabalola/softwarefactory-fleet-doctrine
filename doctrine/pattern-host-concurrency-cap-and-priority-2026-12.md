# Pattern: Host-Level Concurrency Cap & `BelowNormal` Worker Priority

- **Published:** 2026-12-27 (from `MLV-App` / `PC-MINI3` live incident)
- **Scope:** All fleet hosts & software factory repos running parallel local test, mutation, or build lanes
- **Status:** Active recommended pattern

## Problem (Measured Live on `PC-MINI3`, Ryzen 9 9955HX 16c/32t, 93.7 GB RAM)

Without a host-level concurrency cap, independent factory lanes each spawn full-core local test/mutation/build suites simultaneously:

| Process | Live Count | Live CPU | RAM | Cause |
|---|---:|---:|---:|---|
| `pwsh.exe` | `141` (`0` orphans) | spikes | `21.4 GB` | Independent lane shells (`57` from `pwsh`, `51` from `cmd`, `24` from `WmiPrvSE`) |
| `pipeline_tests.exe` | `12` | `~12 cores` | `~6.3 GB` | Parallel C++ pipeline test suites |
| `python.exe` (`policy_callsite_mutation_smoke`) | `6` | `~6 cores` | `~5.2 GB` | Parallel mutation-smoke runs |
| `MsMpEng.exe` (Windows Defender) | `1` | `~2.0 cores` (`196.8%`) | — | Real-time scanning of simultaneous test/build writes |
| `WmiPrvSE.exe` | `1` | `~1.5 cores` (`151.0%`) | — | WMI polling amplification across `636` live processes |

Result: **100% CPU saturation**, **61.7 / 93.7 GB RAM (66%)**, **55% NVMe load**, and degraded interactive/TeamViewer responsiveness — even though **zero** stress tests or orphaned processes existed.

## Durable Fix (Two Layers, Zero Lost Work)

### Layer 1 — Immediate Non-Destructive Relief (`BelowNormal` Priority)
Always launch (or lower running) local background test/mutation/compile workers at **`BelowNormal`** (or `Idle`) priority so OS UI, SSH, and TeamViewer remain responsive without killing active CI/PR verification:

```powershell
# PowerShell 7+
Get-Process -Name pipeline_tests -ErrorAction SilentlyContinue |
  ForEach-Object { $_.PriorityClass = 'BelowNormal' }
```

*(Verified on `PC-MINI3` 2026-12-27: lowered `12` `pipeline_tests` + `5` `policy_callsite_mutation_smoke` workers from `Normal` → `BelowNormal` with zero lost work.)*

### Layer 2 — Host-Level Named Semaphore / Slot Cap
Before executing heavy local suites, every fleet lane launcher should acquire a **host-wide slot lock** (file lock in a shared temp directory or OS named semaphore) with conservative per-host defaults:

| Workload Class | Recommended Max Concurrent Slots (16c/32t host) |
|---|---:|
| Full C++ test binaries (`pipeline_tests`, `ctest`, etc.) | **`2`** |
| Mutation smoke suites (`policy_callsite_mutation_smoke`) | **`2`** |
| Heavy release builds (`mingw32-make` / `ninja` / `msbuild`) | **`1`** (or bounded `-j`) |

Queue politely (bounded wait + retry/backoff) instead of launching unbounded parallel suites.

## Why This Matters Fleet-Wide
1. Eliminates the super-linear **`MsMpEng` + `WmiPrvSE` amplification** caused by 15–20+ heavy processes thrashing disk and process tables simultaneously.
2. Keeps **interactive workstations and self-hosted CI runners** responsive during burst lane activity.
3. Complements the Anti-Stall Execution Gate (`pattern-anti-stall-execution-gate-2026-12.md`) and 10–30× Faster Landing (`pattern-10-30x-faster-landing-2026-12.md`) without sacrificing verification rigor.

## Rollout Checklist for Other Fleet Repos
- [ ] Wrap local C++ / integration test runners and mutation smokes in a host-scoped slot lock (`max 2` each).
- [ ] Default non-interactive factory child workers to `BelowNormal` priority on Windows (`nice -n 10` on POSIX).
- [ ] Monitor `MsMpEng` / `WmiPrvSE` / total `pwsh` count alongside CPU% during host-pressure investigations.
