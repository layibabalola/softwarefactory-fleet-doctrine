# Minis: Wi-Fi associated but no traffic (RZ616 / MediaTek stall)

This runbook covers PC-MINI1..4 (Minisforum MS-A2). Their Wi-Fi card is the AMD RZ616, which is a MediaTek
MT7922; its service is `mtkwlex` and its driver file `mtkwl6ex.sys`. Wi-Fi is their only network path, so
Tailscale and ssh ride it too.

**Symptom.** A mini that is powered on drops off the tailnet and ssh for hours. At its console the Wi-Fi shows as
connected but with "No internet" or "Unidentified network". It comes back by itself only when the access point
disassociates it, or when someone restarts the adapter.

The fix is the watchdog in `tools\machine\mini-wifi-watchdog\`. Its `README.md` has the commands, the design, the alternatives
weighed and the test plan. This runbook covers how to confirm the stall, how to read the watchdog, and what not
to do.

## 0. Confirm the signature (read-only, on the mini)

Run these in pwsh 7 on the mini, at its console or over ssh once it is back. The event messages contain the
network name, the BSSID and addresses. **Never print `Message`; the commands below print only times, IDs and
numbers.**

    $since = (Get-Date).AddDays(-3)
    Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Dhcp-Client/Admin'; Id = 1001, 1003; StartTime = $since } -EA 0 | Select-Object TimeCreated, Id
    Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-NetworkProfile/Operational'; Id = 10000; StartTime = $since } -EA 0 |
        ForEach-Object { [pscustomobject]@{ Time = $_.TimeCreated; State = [regex]::Match($_.Message, 'State:\s*(\d+)').Groups[1].Value; Category = [regex]::Match($_.Message, 'Category:\s*(\d+)').Groups[1].Value } }
    Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'mtkwlex'; StartTime = $since } -EA 0 | Select-Object TimeCreated, Id

What the events mean:
- **The stall:**
  - DHCP-Client 1003, then 1001, with error 0x79 (a timeout);
  - NetworkProfile 10000 with State 25 and Category 0 ("Unidentified network"). State is a bit field: compare it
    with the value from a normal connect on the same mini rather than reading one number alone;
  - sometimes WLAN-AutoConfig 8003.
- **mtkwlex event IDs:** 1030 connect info, 1031 auth timeout, 1032 assoc timeout, 1033 disassociated, 8000 driver
  init, 8001 driver unload.
- **Telling it apart from other faults:**
  - If the access point itself is down, other clients drop too, and `netsh wlan show interfaces` shows the card
    disconnected rather than connected.
  - If 1033 (disassociated) arrives first and the mini then reconnects on its own within a minute or two, that
    is an ordinary roam or blip, not this stall.
- **When it hits several minis on the same days**, at the same second, the trigger is on the access point's side
  (a re-key or a disturbance). It is not one mini's hardware.

## 1. With the watchdog installed

From ULTRA-MAGNUS, read the installed watchdog's state and its last lines; this changes nothing:

    pwsh -NoProfile -File "<bus>\tools\machine\mini-wifi-watchdog\Deploy-WifiWatchdog.ps1" -Target pc-mini1 -Action Status

On the mini, the log is `C:\ProgramData\WifiWatchdog\logs\watchdog.jsonl`. Authenticated Users can read
`logs\`; `bin\` and `state\` are for Administrators only. Each failed check writes one `unhealthy` line carrying
its `decision`:

| decision | meaning |
|---|---|
| `counting` | Fewer than `failThreshold` failed checks in a row. Nothing done yet. |
| `restart-adapter` | Followed by `recovery-start` and `recovery-result` (`ok`, `seconds`, `steps`). |
| `held:spacing` | Waiting for `nextAllowed`: 10 min after a recovery that worked (it resets the spacing), and 20, 40, then 60 min after one, two, three or more in a row that did not. |
| `held:daily-cap` | 30 recoveries that did not bring the link back, within 24 h. Restarts that worked are not counted. Logged when the hold begins, then hourly. |
| `held:boot-grace` | The first 5 min after boot. |
| `disabled-waiting` / `enable-disabled-adapter` | Someone disabled the adapter while Wi-Fi is the only path. It is enabled again after 10 min. |
| `disabled-respected` | Disabled while another path is up. Left alone. Logged when it begins, then hourly. |
| `adapter-missing` | The adapter is gone from Windows (driver or hardware). The watchdog cannot help; check Device Manager. Logged when it begins, then hourly. |
| `held:probe-mismatch` | Windows shows the adapter `Up`, but the probe found no interface to test, so it cannot judge the link, never restarts for it and counts no outage time through it. Logged when it begins, then hourly. Compare `Get-NetAdapter` with `[Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()` (names, status, `Supports('IPv4')`) on the mini; `adapterAlias` in `bin\config.json` may need the adapter's current name. |

Other lines worth knowing:
- **`interruptedRecovery`** on an `unhealthy` line: a recovery was cut off between the disable and the enable.
  The next run enables the adapter, found by the name saved before the disable, and logs
  `resumed-interrupted-recovery`. If the adapter was already enabled it logs `interrupted-recovery-cleared`.
- **`backoff-reset` with `"why":"reassociated"`:** the card re-associated after an access-point outage, then
  stalled. The spacing is cleared so the first restart of the new stall is not held back. This happens at most
  once in 30 min. A `backoff-reset` without `why` follows 30 healthy minutes.
- **`clock-repaired`:** the clock moved back, and stored times that lay in the future were pulled back to now.
- **`busy`:** another run still held `state\run.lock`. Once is harmless; if it repeats, a run is stuck.
- **`state-save-deferred`:** another process held `state\state.json` open, so Windows refused the rename that
  saves it. The newest state is in `state.json.tmp`, which is read first, and the next save renames it. If it
  repeats every minute, find what keeps the file open (a backup or scanning tool, say).

How to read the results:
- **Healthy:** `link-ok` with `recoveredBy` `watchdog` means the fix worked. `itself` means the link came back
  without a restart; that is normal for blips under 3 minutes.
- **The fix is not working:** `recovery-result` keeps saying `"ok":false` and spacing reaches 60 min. That is not
  the known stall, or the access point or upstream is down. Check another device on the same Wi-Fi before
  anything else. Reboot escalation is available but off; see `rebootAfterFailedRecoveries` in the README.
- **The task itself:** `-Action Status` prints `lastResult`:
  - 0x0: healthy, counting or recovered;
  - 0x2: unhealthy and held, or `busy`;
  - 0x3: an error, which is also written as an `error` line in the log.

## 2. Without the watchdog, or to recover by hand

- **At the console:** run `Restart-NetAdapter -Name 'Wi-Fi 2'` in an elevated pwsh, or disable and enable the
  adapter in Device Manager. Measured: about 11 s from driver unload to connected. `Wi-Fi 2` is the name on
  PC-MINI1..3; `adapterAlias` in `C:\ProgramData\WifiWatchdog\bin\config.json` holds each mini's own.
- **Remotely:** you can't reach a stalled mini over its own Wi-Fi. Once it is back, install the watchdog with the
  commands in `tools\machine\mini-wifi-watchdog\README.md`. To test a recovery remotely, use the watchdog's own
  `-Action TestRecovery -Apply`. It arms a guard task that enables the adapter again, and if needed reboots,
  should anything go wrong.

## 3. Do not

- **Never disable or restart the Wi-Fi adapter from an ssh session.** The session rides that adapter. If it dies
  between the disable and the enable, the adapter stays disabled and the mini stays offline until someone is at
  it. Only the SYSTEM task, or the console, restarts it.
- **Never print network names, BSSIDs, MAC or IP addresses** from these events or from `netsh wlan show
  interfaces` into notes, reports or chats.
- **Do not change Power Saving or Roaming Aggressiveness on every mini at once.** The README has the A/B plan,
  with the watchdog log as the measurement.
- **Do not set `RunOnlyIfNetworkAvailable` on the task.** A stall looks like no network, and the task must run
  exactly then.
- **Do not install, remove or live-test from an agent session.** Those are the owner's. Deploy asks for the
  mini's name to be typed back on `-Apply`, and refuses `-Apply` when its input is redirected.

## 4. Ending it

The watchdog's registry entry names when to retire it:
- a wired path that carries the mini's default route;
- 60 days of logs with no `recovery-start`;
- a replaced card.

To measure whether a driver update or a Power Saving change helped, compare the recoveries per day before and
after it. `-Action Status` prints them for the last 14 days, leaving out forced test recoveries; the README has a
one-liner that counts the whole log.

Pointers:
- the bundle and README: `tools\machine\mini-wifi-watchdog\`;
- the registry entry on each mini: `C:\Users\layib\.claude\machine\SCHEDULED-TASK-REGISTRY.md`;
- the mini-side history of the driver and the stall: on PC-MINI3,
  `C:\!Layi Wkspc\MLV-App\.claude-state\machine-notes\WIFI-RZ616-DRIVER.md`.
