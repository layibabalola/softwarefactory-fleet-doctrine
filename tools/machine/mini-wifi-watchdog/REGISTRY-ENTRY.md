# Draft registry entry for each mini

`Install-WifiWatchdog.ps1 -Apply` puts the block between the markers into the mini's
`~\.claude\machine\SCHEDULED-TASK-REGISTRY.md` (replacing an older copy, with a backup beside the file), and
`Uninstall-WifiWatchdog.ps1 -Apply` removes it. It follows the registry's rule: owner, purpose, cadence rationale
and retirement condition only, with no run counts, dates or "currently".

<!-- wifi-watchdog:begin -->
## Wi-Fi watchdog (ULTRA-MAGNUS `~\.claude\machine\mini-wifi-watchdog`, owner-installed)

### \Fleet\WifiWatchdog
- **owner:** the machine owner (installs it, tunes `config.json`, retires it). Built for the RZ616 Wi-Fi stall.
- **authority:** installed only by the owner running `Install-WifiWatchdog.ps1 -Apply` (or
  `Deploy-WifiWatchdog.ps1 -Apply`, which asks for the mini's name to be typed back). Each install, test and removal
  appends a receipt with the account that ran it and the bundle hash to `C:\ProgramData\WifiWatchdog\logs\install.jsonl`.
  Agents run only dry runs and `-Status`.
- **purpose:** restarts the Wi-Fi adapter when the MediaTek/AMD RZ616 card stays associated but passes no traffic
  after a WPA re-key or access-point disturbance (DHCP-Client 1003 then 1001 with error 0x79, NetworkProfile 10000
  State=25 Category=0, "Unidentified network"). Wi-Fi is the mini's only network path, so without this the mini
  stays offline until someone restarts the adapter or the access point disassociates it.
- **action:** `C:\Program Files\PowerShell\7\pwsh.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass
  -WindowStyle Hidden -File C:\ProgramData\WifiWatchdog\bin\wifi-watchdog.ps1`. A SYSTEM (ServiceAccount) task
  runs in session 0, so no window can reach the desktop. The run-hidden.vbs rule covers Interactive principals, and
  the auditor's WINDOW-FLASH check is limited to them; a VBScript launcher would only add a dependency on a
  Windows feature that is being retired.
- **runs-in:** SYSTEM, highest privileges (it disables and enables the adapter). Files live under
  `C:\ProgramData\WifiWatchdog\` with inheritance off: `bin\` and `state\` are SYSTEM and Administrators only;
  Authenticated Users may read `logs\` and nothing else. The script restarts nothing unless it runs as SYSTEM.
- **mode:** each run is one check: ping the Wi-Fi gateway from the Wi-Fi address (fallback 1.1.1.1, 8.8.8.8).
  Healthy: exit 0, nothing written but an hourly heartbeat. After 3 consecutive failed checks: disable and enable
  the adapter, then verify for up to 120 s; the attempt is recorded before the adapter is touched. After a restart
  that worked the next may follow 10 min later; after one, two, three or more in a row that did not, 20, 40, then
  60 min (also reset after 30 healthy minutes or when the card re-associates after an access-point outage). At most
  30 failed ones in any 24 h (restarts that bring the link back are not capped), none in the first 5 min after
  boot. If the probe finds no interface while Windows shows the adapter Up, it holds (`held:probe-mismatch`),
  never restarts for it and counts no outage time through it. An adapter left disabled by an interrupted recovery
  is re-enabled on the next run, found by the name saved before the disable; one disabled by someone else is
  re-enabled only when no other network path is up, after 10 min. One run at a time (a lock file in `state\`).
  Reboot escalation is off (`rebootAfterFailedRecoveries` 0). Exit 0 healthy, counting or recovered; 2 unhealthy
  and held (spacing, daily cap, adapter missing, probe mismatch, recovery failed, another run busy); 3 error. Log
  `logs\watchdog.jsonl`, state `state\state.json` (a save Windows could not rename in, because another process
  held the file open, stays in `state.json.tmp` and is read first); `-DryRun` uses `*.dryrun.*` files; `-Status`
  prints the task, state and recent lines and writes nothing.
- **cadence-rationale:** every minute, so a stall is acted on about 3 minutes after it starts (a measured stall
  lasted hours; a blip of about a minute that heals itself stays under the threshold). Execution limit 5 min (a
  recovery is about 11 s plus up to 120 s of verification, and the run stops verifying at 240 s), IgnoreNew, starts
  when available, and runs whether or not a network is available (`RunOnlyIfNetworkAvailable` false is essential).
  A healthy run costs one pwsh start and one ping, with no module load.
- **retire-when:** the mini gets a wired path that carries its default route, or 60 days of logs show no
  `recovery-start` (a driver or access-point fix ended the stall), or the RZ616 card is replaced. Remove it with
  `Uninstall-WifiWatchdog.ps1 -Apply` (or `Deploy-WifiWatchdog.ps1 -Action Uninstall -Apply` from ULTRA-MAGNUS).
- **source:** ULTRA-MAGNUS `C:\Users\obabalola\.claude\machine\mini-wifi-watchdog\` (`README.md` has the design,
  the alternatives weighed and the test plan); runbook `MINI-WIFI-RZ616-STALL.md` beside the ULTRA-MAGNUS registry.

### \Fleet\WifiWatchdog-TestGuard
- **owner:** the machine owner. Exists only for minutes during a live recovery test.
- **authority:** registered only by the owner running `Install-WifiWatchdog.ps1 -TestRecovery -Apply` (or
  `Deploy-WifiWatchdog.ps1 -Action TestRecovery -Apply`); the receipt goes to the same `install.jsonl`.
- **purpose:** a one-shot safety net. About six minutes after a test it deletes a test request the watchdog did not
  consume and checks Wi-Fi. If Wi-Fi is silent it first schedules a restart of the mini 7 minutes out (a dead-man's
  switch: a driver call that hangs cannot stop it; not with `-NoGuardReboot`), then re-enables a disabled Wi-Fi
  adapter and waits for Wi-Fi: 90 s, and while that restart is its own, until a minute before it fires. If Wi-Fi
  answers it cancels the restart Windows accepted from it; a restart already scheduled before it armed is left
  alone. If not, it asks once more for a restart in 60 s, which re-arms one someone cancelled meanwhile. Then it
  unregisters itself. It shares no code with the watchdog, so a watchdog bug cannot disable it.
- **action:** the same pwsh command line with `-File C:\ProgramData\WifiWatchdog\bin\test-guard.ps1 [-Reboot]`.
- **runs-in:** SYSTEM, highest privileges, session 0; log `logs\test-guard.jsonl`.
- **cadence-rationale:** one run; the trigger expires 30 min after it is due, and Task Scheduler deletes the
  expired task. Execution limit 10 min, longer than the 7-minute restart it arms, so a guard that hangs is
  rebooted out of rather than killed with nothing armed.
- **retire-when:** it removes itself after its run; an instance left behind is safe to delete.
<!-- wifi-watchdog:end -->
