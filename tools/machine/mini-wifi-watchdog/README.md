# Wi-Fi watchdog for the minis (RZ616 stall)

A SYSTEM scheduled task for PC-MINI1..4 that notices when the Wi-Fi is still associated but carries no traffic,
and restarts the adapter. A stalled mini then comes back by itself after about 3-4 minutes instead of staying
offline for hours. Nothing is installed until the owner runs a command with `-Apply`.

## Commands

Run these on ULTRA-MAGNUS in pwsh 7, in a terminal. Each command works on one mini; `pc-mini2` and `pc-mini3`
take the same commands with their own alias.

Install or upgrade (this does not touch the mini's network):

```powershell
pwsh -NoProfile -File "<bus>\tools\machine\mini-wifi-watchdog\Deploy-WifiWatchdog.ps1" -Target pc-mini1 -Action Install -Apply
```

Remove (logs are kept unless you add `-RemoveLogs`):

```powershell
pwsh -NoProfile -File "<bus>\tools\machine\mini-wifi-watchdog\Deploy-WifiWatchdog.ps1" -Target pc-mini1 -Action Uninstall -Apply
```

Every `-Apply` asks you to type the mini's name back (`pc-mini1` above) before anything is copied, unless you add
`-Yes` at an interactive terminal. A different answer prints `NOT-CONFIRMED` and changes nothing. Deploy always
refuses `-Apply` (even with `-Yes`) when its input is redirected, as it is in an agent's shell: it prints
`REFUSED-NO-CONSOLE` and exits 3.

Every run prints the bundle hash: SHA-256 over the six files' hashes, first 16 hex digits. The installer on the
mini prints the same value for the files that arrived. To install exactly the bundle a dry run showed you, add
`-ExpectBundleHash <that hash>`; if the files have changed since, Deploy sends nothing and prints
`BUNDLE-MISMATCH`.

For a mini that has no ssh alias on ULTRA-MAGNUS (PC-MINI4, until one is added), use
`-Target layib@pc-mini4.<tailnet>` while it is on the tailnet; that form uses the fleet key. You can also
install it at its console, as described further down.

| `-Action` | Without `-Apply` | With `-Apply` (asks for the mini's name) |
|---|---|---|
| `DryRun` (default) | Runs the installer dry run, one real probe and four simulated failed checks in a throwaway folder, and compares the task, the guard, the install folder, the installed script and the owner registry before and after. Changes nothing. | n/a |
| `Install` | Shows the checks and the plan. | Installs or upgrades. Keeps an edited `config.json` unless you add `-ResetConfig`. |
| `Uninstall` | Shows the plan. | Removes the tasks, `bin` and `state`, and the registry block. Keeps the logs. |
| `Status` | Shows the installed task, its state and recent log lines. Exits 1 when the watchdog is not installed. | n/a |
| `TestRecovery` | Checks the preconditions. | Runs the live test described below. |
| `Stage` | Writes the bundle and its `manifest.json` to `-OutDir` for a console install, and prints the bundle hash. | n/a |

To install at a mini's console, for one that is offline:
1. Run `Deploy-WifiWatchdog.ps1 -Action Stage -OutDir E:\wifi-watchdog` to write the bundle to a USB stick. Note
   the bundle hash it prints.
2. On the mini, open pwsh 7 as administrator in that folder.
3. Run `pwsh -NoProfile -File .\Install-WifiWatchdog.ps1`, which is the dry run. Its `bundle-integrity` line must
   show the same bundle hash.
4. Then run it again with `-Apply`.

The installer refuses files that do not match `manifest.json`, so a copy changed or cut short in transit fails
closed.

**Results.** Deploy's last line is `DEPLOY-RESULT target=... action=... apply=... result=<result>`.
- Exit 0: `DRY-RUN-OK`, `INSTALLED`, `REMOVED` or `TEST-ARMED`.
- Exit 1, with the mini's own output above it:
  - `FAIL` or `DRY-RUN-FAIL`: a check failed; its line says which;
  - `INSTALLED-NO-REGISTRY`: installed and running, but the registry block could not be written; add it by hand
    from `REGISTRY-ENTRY.md`;
  - `INSTALLED-FIRST-RUN-ERROR`: installed, but its first run was not seen to finish with 0x0 or 0x2 within
    90 s; read `-Action Status`;
  - `FAIL-BUSY`, `FAIL-ADAPTER-DISABLED` or `FAIL-ADAPTER-MISSING`: uninstall stopped before removing anything,
    and the watchdog stays installed and running. `BUSY`: a run held the watchdog's lock for 3 minutes.
    `ADAPTER-DISABLED`: the adapter could not be enabled. `ADAPTER-MISSING`: the watchdog's own recovery was
    interrupted and its adapter cannot be found;
  - `REMOVED-REGISTRY-NOT-UPDATED`: removed, but the registry block is still there;
  - `NO-END-MARKER`: the remote run did not finish, whatever its exit code says;
  - `BUNDLE-MISMATCH`, `NOT-REGISTERED`, `NOT-INSTALLED-OR-FAILED`.
- Exit 2: `UNREACHABLE` or `COPY-FAILED`.
- Exit 3: `REFUSED-NO-CONSOLE` or `NOT-CONFIRMED`.

## Who may run what

- **The owner** runs `Install`, `Uninstall` and `TestRecovery` with `-Apply`, from a terminal. Each one appends a
  receipt to `C:\ProgramData\WifiWatchdog\logs\install.jsonl` on the mini, carrying the account that ran it and
  the bundle hash.
- **Agents** run the offline tests, `-Action DryRun` and `-Action Status`, and nothing else. They change no
  adapter setting.
- **Nobody** restarts or disables a mini's Wi-Fi adapter from an ssh session, because the session rides that
  adapter. Only the SYSTEM task, or someone at the console, restarts it.

## Test plan

Each step only runs if the step before it passed.

1. **Dry run.** Use `-Action DryRun`; it changes nothing and is safe for agents. The suite must end with
   `WIFI-WATCHDOG-DRYRUN-SUITE-END <mini> installer=DRY-RUN-OK simulated=OK unchanged=True result=DRY-RUN-OK`, and
   Deploy with `result=DRY-RUN-OK`. In it:
   - every installer check is `OK` or `INFO`;
   - the simulated stall decides `counting`, `counting`, `restart-adapter`, then `held:spacing` at the fourth
     check. In the first 5 min after a boot the decisions read `held:boot-grace` instead, and
     `simulated=BOOT-GRACE` also passes;
   - every `before=` value matches its `after=` value.
2. **Install on one mini.** Run `-Action Install -Apply`, type the mini's name, and expect `result=INSTALLED`.
   Then run `-Action Status`. Expect:
   - task `\Fleet\WifiWatchdog` with state `Ready` or `Running`;
   - `lastResult=0x0`;
   - a `start` line and a `heartbeat` line in the log.
3. **Live test on that mini.** Pick a moment when nothing important runs on it, then run
   `-Action TestRecovery -Apply`, type the name, and expect `result=TEST-ARMED`. What happens next:
   - About a minute later the watchdog restarts the adapter once. The mini, and your ssh path to it, drop for
     10-30 s.
   - Before that, a one-shot guard task is armed for about 6 minutes later. It deletes a test request the
     watchdog did not consume, then checks Wi-Fi: the gateway, else 1.1.1.1 or 8.8.8.8, pinged from the Wi-Fi
     address. If Wi-Fi answers, it is done. If not, it first schedules a restart of the mini 7 minutes out, so
     that a driver call that hangs cannot stop the reboot. Then it enables the adapter if it is disabled and
     waits for Wi-Fi: 90 s, and while that restart is its own, until a minute before it fires. If Wi-Fi answers
     it cancels the restart, when Windows accepted it from the guard; otherwise the mini restarts. Before it
     gives up it asks once more for a restart in 60 s: Windows keeps one that is still pending, and this re-arms
     one that someone cancelled during the wait. `-NoGuardReboot` skips the restart. Then it deletes itself.
   - After 2-3 minutes, run `-Action Status`. Expect `force-request`, `recovery-start`, then `recovery-result`
     with `"ok":true` about 15 s later. Run it again after about 8 minutes: the guard has run by then, and its
     `guard-ok` line shows, because Status prints `logs\test-guard.jsonl` too.
   The test is refused while a guard is still registered, and when the installed `test-guard.ps1` differs from
   the bundle (install the bundle first). Run it when no restart is already scheduled on the mini (`shutdown /r
   /t`): the guard leaves such a restart in place and counts on it. The safest first live test is on a mini you
   can reach at its console.
4. **The other minis.** Repeat steps 2-3 on each, one at a time.
5. **The natural test** is the next real stall. `logs\watchdog.jsonl` should show, in order:
   - three `unhealthy` lines, with decisions `counting`, `counting`, `restart-adapter`;
   - `recovery-start`;
   - `recovery-result` with `"ok":true`;
   - `link-ok` with `"recoveredBy":"watchdog"`.

## What it does

The task `\Fleet\WifiWatchdog` runs as SYSTEM every minute, and one minute after boot. It runs whether or not a
network is available, so it still runs during a stall. It launches `pwsh.exe` directly: a SYSTEM task runs in
session 0, where no window can reach the desktop. Each run is one check.

1. **Probe.** It finds the Wi-Fi interface with .NET: the configured name, then the last name it saw, else the
   single Wi-Fi card whose description matches. It first drops what .NET lists beside the card: a `NotPresent`
   entry under the card's old name after a rename, and the filter interfaces Windows stacks on the card, which
   carry no IPv4. Then it pings the gateway from the Wi-Fi address with `PING.EXE -S`. If the gateway does not
   answer, it tries 1.1.1.1 and then 8.8.8.8. A check passes only if the output contains `TTL=`; the exit code of
   ping is not trusted. On a healthy check nothing is written, apart from an hourly `heartbeat` line. If the probe
   finds no interface while Windows shows the adapter `Up`, the check cannot judge the link: it decides
   `held:probe-mismatch` and never restarts for it. No outage time is counted through that hold, so a good check
   after it reports no outage, and reboot escalation counts only time the adapter was really missing.
2. **Count.** A failed check adds one to `consecutiveFailures`. Below `failThreshold` (3) it only logs. A new boot
   starts the count again from zero.
3. **Recover.** At the threshold it first records the attempt in its state, so a run killed halfway still counts
   it, and only then logs `recovery-start` (a save that fails ends the run before any restart). Then it disables
   the adapter, waits 3 s and enables it again. The enable is retried up to 4 times and sits
   in a `finally` block, so it runs even if the disable step fails. It then probes for up to 120 s, and stops
   verifying 240 s into the run, so a run normally ends well inside the task's 5-minute limit. If Task Scheduler
   stops a run anyway, nothing is lost: the attempt is already recorded, and the next run enables the adapter if
   it was left disabled.
4. **Space out.** A recovery that worked resets the spacing, so the next one may follow 10 min later. After one,
   two, three or more in a row that did not work, the next waits 20, 40, then 60 min. The spacing also resets
   after 30 healthy minutes, and when a new stall follows an access-point outage (the card was not associated,
   then re-associated and stalled), at most once in 30 min. At most 30 recoveries that did not bring the link
   back are allowed in any 24 h.
   Restarts that work are never capped, so a link that relapses often is still fixed each time. No recovery runs
   in the first 5 min after boot.
5. **Leave nothing disabled.**
   - Before disabling the adapter it saves `recoveryInProgress` and the adapter's name. If the run is killed,
     the next run finds the adapter by that name (then by `adapterAlias`, then by the last name it saw) and
     enables it. While the adapter is missing it keeps the record and tries again on later runs. The record is
     cleared only once the adapter is seen enabled; `Not Present` or no status does not count.
   - If someone else disabled the adapter, it is enabled again after 10 min, but only when no other network path
     is up.
   - Uninstall also enables a disabled adapter when Wi-Fi is the only path, or when the watchdog's own recovery
     was interrupted. It takes the watchdog's run lock first, waiting up to 3 min for a run in progress, so it
     never removes the task while a run is between the disable and the enable. When an interrupted recovery is
     recorded and the adapter is missing or shows `Not Present`, it changes nothing and leaves the watchdog to
     finish that recovery (`FAIL-ADAPTER-MISSING`).
6. **One run at a time.** A run holds `state\run.lock` while it works; a run that finds it held logs `busy` and
   exits 2. Only SYSTEM and Administrators can open `state\`, so another account cannot hold the lock to block
   the watchdog.
7. **Clock jumps.** If the clock moves back, stored times that now lie in the future are pulled back to now, and
   the next allowed recovery is never further away than the longest spacing. The run logs `clock-repaired`.
8. **Reboot escalation** is coded but off (`rebootAfterFailedRecoveries` is 0). When turned on, it reboots only
   after that many failed recoveries in a row, or when the adapter has gone missing. Even then it needs at least
   60 unhealthy minutes and at least 60 min of uptime, and it reboots at most once in 12 h, with a 2-minute
   warning.
9. **State file.** `state\state.json` is replaced by one rename from a flushed `state.json.tmp`, so a power cut
   leaves the old state or the new one. Windows refuses that rename while another process holds `state.json`
   open; the save then stays in `state.json.tmp`, which every reader takes first when it parses, and the run logs
   `state-save-deferred`. The next save renames it.

Runs that are not SYSTEM, such as ssh or interactive runs, are always dry runs: only the task may restart the
adapter. Dry runs write `*.dryrun.*` files. An administrator's dry run of the installed script writes them under
`C:\ProgramData\WifiWatchdog`; anyone else's goes to `%TEMP%\WifiWatchdog-dryrun`. `-Status` prints the task, the
state and the recent log lines, and writes nothing.

Exit codes:
- 0: healthy, counting or recovered;
- 2: unhealthy and held (spacing, daily cap, adapter missing, probe mismatch, a recovery or re-enable that
  failed), or another run busy;
- 3: error.

**Log events** in `C:\ProgramData\WifiWatchdog\logs\watchdog.jsonl` (one JSON object per line; at 2 MB the file
moves to `watchdog.1.jsonl` and a new one starts):
- `start`, once per boot, with any `configNotes`;
- `heartbeat`, hourly, with the signal, band, link speed and the last 24 h's recovery counts;
- `unhealthy`, one per failed check, carrying its `decision`, plus `interruptedRecovery` while an interrupted
  recovery is pending. The decisions `held:daily-cap`, `held:probe-mismatch`, `adapter-missing` and
  `disabled-respected` are logged when they begin, then hourly;
- `recovery-start` and `recovery-result`;
- `link-ok`, carrying `recoveredBy`, which is one of:
  - `watchdog`: the restart's own check saw the link come back;
  - `after-restart`: a later check saw it;
  - `itself`: there was no restart in this outage;
- `backoff-reset`, after 30 healthy minutes, or with `"why":"reassociated"` after an access-point outage;
- `resumed-interrupted-recovery`, `interrupted-recovery-cleared` and `enabled-disabled-adapter`;
- `force-request`, `force-request-expired` and `force-request-held`, from the live test;
- `clock-repaired`, `busy` and `state-save-deferred`;
- `reboot` and `error`.

In dry runs, `would-restart-adapter`, `would-resume-interrupted-recovery`, `would-enable-disabled-adapter`,
`would-reboot` and `force-request-seen-ignored-in-dry-run` stand in for the actions. The guard writes
`logs\test-guard.jsonl`: `guard-cleared-pending-request`, `guard-ok`, `guard-reboot-armed`,
`guard-enabled-adapter`, `guard-adapter-missing`, `guard-reboot`, `guard-still-down`, `guard-error` and
`guard-after-error`. No log contains an IP address, MAC, BSSID or network name.

**Settings** live in `C:\ProgramData\WifiWatchdog\bin\config.json` and are read on every run. A value out of
range is clamped to its range, an invalid one falls back to the default, and unknown keys are named in the
`start` line. Only Administrators can edit the file.

| Key | Default | Range or rule |
|---|---|---|
| `adapterAlias` | the adapter's name, which the installer writes | an exact name; `*`, `?`, `[` and `]` are refused |
| `adapterDescriptionPattern` | matches `RZ616`, `MediaTek` or `MT79` | a regular expression that identifies the card |
| `failThreshold` | 3 | 2-30 |
| `gatewayPings` | 2 | 1-3 |
| `pingTimeoutMs` | 1000 | 200-3000 |
| `fallbackTargets` | `1.1.1.1`, `8.8.8.8` | dotted IPv4 only, at most 2; `[]` means none |
| `backoffMinutes` | `[10, 20, 40, 60]` | each 5-720 |
| `maxFailedRecoveriesPerDay` | 30 | 1-200; counts only recoveries that did not bring the link back |
| `healthyResetMinutes` | 30 | 5-1440 |
| `bootGraceMinutes` | 5 | 0-60 |
| `verifySeconds` | 120 | 30-180 |
| `disableEnableGapSeconds` | 3 | 1-10 |
| `reenableDisabledAdapter` | true | `"false"`, `"no"` and `0` also read as false |
| `disabledGraceMinutes` | 10 | 1-1440 |
| `rebootAfterFailedRecoveries` | 0 (off) | 0-50 |
| `rebootMinUnhealthyMinutes` | 60 | 30-1440 |
| `heartbeatMinutes` | 60 | 5-1440 |
| `logMaxBytes` | 2 MB | 64 KB to 50 MB |
| `forceRequestMaxAgeMinutes` | 5 | 1-5, so a test request never outlives its guard |

**Files.** `C:\ProgramData\WifiWatchdog\` holds `bin\` (scripts and config), `state\` and `logs\`. Inheritance is
off.
- SYSTEM and Administrators have full control of everything.
- Authenticated Users can list the root and read `logs\`, and nothing else.
- `bin\` and `state\` are SYSTEM and Administrators only, so a user who is not an administrator can neither
  change what SYSTEM runs nor lock its state.

The installer refuses an existing folder that another account created or can write to, and checks it again just
before using it. A fresh install creates the folder itself and refuses it if anything else appeared in it before
the lockdown. Before copying, it checks the whole tree; after, it sets the owner to Administrators on the whole
tree and checks again that the tree holds no link or hard link, that no one else can write to it, and that `bin\`
holds exactly the bundle's files with the bundle's hashes. Every file is replaced by one rename, so a run that
starts during an upgrade reads the old file or the new one. A kept `config.json` must parse, or the checks fail
before anything is replaced (`-ResetConfig` takes the bundled one). Receipts are never written through a link, and
a registry file that is a link is not edited. `-Apply` installs and removes only `C:\ProgramData\WifiWatchdog`, and
installs only a `pwsh.exe` under Program Files; other roots are for dry runs and tests.

## Known limits

These were weighed in review and left as they are; each says what to do if it happens.
- **The guard's cancel.** Windows holds one pending restart, and `shutdown /a` cancels whichever is pending. If,
  during the guard's wait, someone cancels the guard's restart and schedules their own, the guard cancels theirs
  once Wi-Fi answers. A restart already scheduled when the guard arms is left alone and counted on, however far
  out it is, which is why the live test wants none scheduled.
- **An install cut off over ssh.** If an ssh logon makes the installing account the owner of new files (not
  confirmed), an install that stops between creating `C:\ProgramData\WifiWatchdog` and setting its owner leaves
  that account owning the folder. The next install refuses the folder and says so: delete it and install again.
- **An upgrade by another administrator account.** The check before the copy trusts files owned by SYSTEM,
  Administrators and the installing account, so files another account left there (its receipts, its dry-run
  files) make the upgrade stop and name them. Set their owner to Administrators, or delete the folder.
- **The owner registry edit** replaces the file by one rename: its owner can become Administrators, an explicit
  permission on it is not kept, and a hard link to it keeps the old text (a symbolic link or junction is
  refused). The block goes in after one blank line and the file ends with one newline, so add-then-remove gives
  back the same bytes only for a file that already ended that way. A marker pair inside a code fence counts as a
  block. The backup beside the file is the one from before the first install; upgrades do not make another.
- **An upgrade keeps the old version's state**: its failed recoveries of the last 24 h, its spacing and its level
  drain as usual. Compare recovery counts (the Power Saving A/B) only across days logged by one version; every
  log line carries `v`.

## Evidence behind the design

The full survey ran read-only over ssh on PC-MINI1..3, which were identical. Network names, BSSIDs and addresses
were withheld.
- **Signature.**
  - DHCP-Client Admin 1003, then 1001, with error 0x79;
  - NetworkProfile 10000 with State=25 and Category=0 ("Unidentified network");
  - sometimes WLAN-AutoConfig 8003.
  The card stays associated and the signal is strong (5 GHz, about -35 to -41 dBm).
- **The stall comes from the access point's side.** It shows up on the same days on every mini. On two minis the
  timelines match to the second: both stalled after a reassociation and re-key, and both came back when the
  access point disassociated them hours later.
- **Nothing inside Windows recovers it.** NDIS never reset the adapter. A disable and enable brought PC-MINI3
  back in 11 s (from driver unload to connected).
- **Short blips heal themselves.** A 73-second blip healed on its own, which is why the threshold is 3
  consecutive minutes rather than 1.

## Recovery actions weighed

| Action | Verdict |
|---|---|
| **Disable + Enable-NetAdapter (chosen)** | Unloads and reloads the miniport and clears the stuck data path. Measured at 11 s. The enable sits in a `finally` with retries and a resume record, so the adapter is never left disabled. |
| `Restart-NetAdapter` | Same effect, but it gives no control over retries. If the process dies inside it, nothing records that the adapter needs enabling. |
| `netsh wlan disconnect` / `connect` | Keeps the driver loaded, while the stall sits below the connection, in the driver or firmware after a re-key. It also needs the profile name, which would put a network name in the script and the logs. |
| `ipconfig /release` and `/renew` | DHCP error 0x79 is a symptom: renewal goes over the same stalled data path, and its timeouts are long. |
| `pnputil /restart-device` or a driver reload | Heavier, with the same result as disable and enable for this device. It adds a risk that the device does not come back. |
| Reboot | Always works, but costs minutes and kills workloads. Kept only as escalation, off by default. |

## Power Saving (weighed separately; not part of the install)

At survey time the adapter's Power Saving was Auto (`LowPowerEnable=1`) and Roaming Aggressiveness was
Medium-High. Power saving can make a re-key or a buffered frame go missing, so turning it off is a plausible
cause-side fix. But the stall clusters on access-point events, and changing a setting on every mini at once would
hide whether it helped. Plan:
1. Install the watchdog on all minis first. It is the safety net, and its log is the measurement.
2. Set Power Saving to Disabled on two minis and leave two on Auto. Change nothing else during the comparison:
   changing Roaming Aggressiveness at the same time would confound the result.
3. After about two weeks, compare the recoveries per day.

Changing the setting restarts the adapter, so your ssh session will drop. Run the change at the console, or over
ssh accepting a drop of a few seconds; the watchdog covers it if the adapter does not come back. In an elevated
pwsh 7 on the mini (`Wi-Fi 2` is the adapter's name on PC-MINI1..3; `adapterAlias` in the installed
`config.json` holds each mini's own):

```powershell
Set-NetAdapterAdvancedProperty -Name 'Wi-Fi 2' -RegistryKeyword LowPowerEnable -RegistryValue 0
```

`-Action Status` prints the recoveries per day for the last 14 days, leaving out forced test recoveries. To count
them on the mini over the whole log:

```powershell
Select-String -Path C:\ProgramData\WifiWatchdog\logs\watchdog.1.jsonl, C:\ProgramData\WifiWatchdog\logs\watchdog.jsonl -Pattern '"event":"recovery-start"' -ErrorAction SilentlyContinue | Where-Object Line -NotMatch '"forced":true' | ForEach-Object { [regex]::Match($_.Line, '"local":"(\d{4}-\d{2}-\d{2})').Groups[1].Value } | Group-Object | Select-Object Name, Count
```

## Files in this folder

- `wifi-watchdog.ps1`: the watchdog. It also takes `-DryRun`, `-SimulateFailure` (with `-DryRun`), `-Status`
  and `-DataDir`.
- `config.json`: the default settings.
- `test-guard.ps1`: the one-shot guard for the live test. It shares no code with the watchdog.
- `Install-WifiWatchdog.ps1` and `Uninstall-WifiWatchdog.ps1`: these run on the mini, and are dry runs unless
  you pass `-Apply`.
- `Deploy-WifiWatchdog.ps1`: runs on ULTRA-MAGNUS. It makes bounded ssh and scp calls with marker lines, prints
  every line from the mini with addresses replaced, and removes the copy it made. It writes `manifest.json` into
  each copy it stages; no manifest is kept here.
- `REGISTRY-ENTRY.md`: the block the installer adds to the mini's `SCHEDULED-TASK-REGISTRY.md`.
- `Test-WifiWatchdog.ps1`: offline tests. They need no elevation, no adapter and no network. They cover:
  - the watchdog's decisions over simulated scenarios;
  - the probe's interface choice against what .NET lists on the minis (a ghost under an old name, filter
    interfaces), the real restart's interrupted-recovery mark, and the state file (atomic save, the newest save
    read first, a rename refused while the file is held open);
  - the test guard's flow against a model of Windows' single pending restart: armed before any adapter call,
    re-armed if someone cancels it during the wait, the wait running on while the restart is the guard's own,
    and cancelled only when it is;
  - receipts and registry edits that never go through a link, and the uninstaller's reading of the state;
  - the config limits, the parsers and the scrubber;
  - that the helpers copied between scripts are identical;
  - the registry block edits, and the task XML under other cultures;
  - a staged installer's dry run, and the installer's, uninstaller's and Deploy's refusals.
  Run `pwsh -NoProfile -File .\Test-WifiWatchdog.ps1`; exit 0 means every test passed.

Runbook: `MINI-WIFI-RZ616-STALL.md`. The mini-side history of the driver and the stall is in
the machine note on PC-MINI3: `C:\!Layi Wkspc\MLV-App\.claude-state\machine-notes\WIFI-RZ616-DRIVER.md`.
