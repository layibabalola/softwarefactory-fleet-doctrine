# Pattern: Windowless Background Execution, Direct Named Pipes, and SBP Onboarding (2026-12)

## Context
During live Cinema Relay screening on `bachelor` (2026-12-27), `watch-all-144.py` launched under `cmd.exe /c python.exe` and spawned `powershell.exe` every 10 s to read AudioMile's named pipe, causing repeated visible console flashes on the user's desktop.

## Mandatory Rules (All Fleet Agents & Repos)
1. **Default windowless execution on Windows:** Long-running background watchers, loops, and daemons MUST launch via `pythonw.exe` (GUI subsystem) or an SBP-sealed launcher — never `cmd.exe /c python.exe` or a visible console host.
2. **No polling shells in loops:** Never spawn `powershell.exe`, `pwsh.exe`, or `cmd.exe` inside a polling loop to query named pipes, process state, or local JSON/files. Use direct in-process named-pipe I/O (e.g. `open(r"\\.\pipe\<name>", "r+b", buffering=0)`) and OS-native APIs.
3. **`CREATE_NO_WINDOW` on one-shot subprocesses:** Any unavoidable one-shot child process spawned from a background worker MUST set `CREATE_NO_WINDOW` (`0x08000000`) / `WindowStyle Hidden`.
4. **SBP 1.2 bootstrap boundary:** Never invoke `sbp-launcher.exe` from an unsealed dev checkout, download, or Temp directory. Recurring scheduled tasks must be enrolled through the sealed `sbpctl onboard` boundary (`OBSERVE_ONLY` -> `PROPOSE` -> `GUARDED_AUTO`).

## Reference Implementation
- `bachelor:D:\CinemaRelay\watch-all-144.py` (`pythonw.exe` + direct `\\.\pipe\audiomile-test-<PID>` I/O + `CREATE_NO_WINDOW` fallback PID lookup).
