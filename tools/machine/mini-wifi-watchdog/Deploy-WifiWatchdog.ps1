#Requires -Version 7.1
<#
.SYNOPSIS
    From ULTRA-MAGNUS (or any fleet machine with the bundle): installs, removes, dry-runs, tests or reads the
    Wi-Fi watchdog on ONE mini over ssh.

.DESCRIPTION
    Copies the bundle into a fresh folder in the mini's home over scp. It writes a new manifest.json first, and
    the installer refuses files that do not match it, so a truncated copy fails closed. It then runs the right
    script there with pwsh 7, prints the output, and deletes the copy. Every ssh and scp call is bounded by a
    timeout. The remote scripts print BEGIN and END marker lines; a missing END marker means the run did not
    finish, whatever the exit code says. Every line from the mini is printed with IP and MAC addresses replaced by
    <ip> and <mac>.

    It prints the bundle hash (SHA-256 over the sorted file hashes, 16 hex digits); the installer on the mini prints
    the same value for what arrived, and -ExpectBundleHash refuses to send anything else.

    -Apply is for the owner at a console: it asks for the target name to be typed back (or add -Yes at an interactive
    console to skip typing the name), and it always refuses when input is redirected, as it is in an agent's shell.
    Agents run -Action DryRun and -Action Status only.

    Actions:
      DryRun        (default) the installer's dry run; the watchdog in dry-run mode, once with a real probe, then
                    four simulated failed checks in a fresh data folder (the third must decide restart-adapter); and a
                    snapshot of the task, the installed script and the owner registry before and after. The verdict
                    is DRY-RUN-OK only if the installer dry run passed, the simulated stall was handled and nothing
                    on the mini changed.
      Install       installer dry run; with -Apply, installs or upgrades. Does not touch the network.
      Uninstall     uninstaller dry run; with -Apply, removes the watchdog (logs kept unless -RemoveLogs).
      Status        the installed watchdog's -Status: task, state, recent log lines. Changes nothing. Exit 1 when the
                    watchdog is not installed.
      TestRecovery  live-test dry run; with -Apply, arms the one-shot guard and asks for one forced recovery.
                    The mini's network, and this ssh path, drop for 10-30 s about a minute later. Run
                    -Action Status after 2-3 minutes.
      Stage         no ssh: writes the bundle and its manifest.json to -OutDir (a USB stick, say) for an install
                    at the mini's own console: elevated pwsh 7, <folder>\Install-WifiWatchdog.ps1 [-Apply].

.EXAMPLE
    pwsh -NoProfile -File .\Deploy-WifiWatchdog.ps1 -Target pc-mini1 -Action Install -Apply
.EXAMPLE
    pwsh -NoProfile -File .\Deploy-WifiWatchdog.ps1 -Target layib@pc-mini4.<tailnet> -Action Status
    (a user@host target uses the fleet key ~\.ssh\id_ed25519_fleet; an alias uses ~\.ssh\config)
.EXAMPLE
    pwsh -NoProfile -File .\Deploy-WifiWatchdog.ps1 -Action Stage -OutDir E:\wifi-watchdog
#>
[CmdletBinding()]
param(
    [string]$Target,
    [ValidateSet('DryRun', 'Install', 'Uninstall', 'Status', 'TestRecovery', 'Stage')][string]$Action = 'DryRun',
    [switch]$Apply,
    [switch]$Yes,
    [switch]$RemoveLogs,
    [switch]$NoGuardReboot,
    [switch]$ResetConfig,
    [string]$OutDir,
    [string]$ExpectBundleHash,
    [int]$TimeoutSec = 420
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$BundleFiles = @('wifi-watchdog.ps1', 'test-guard.ps1', 'config.json', 'Install-WifiWatchdog.ps1', 'Uninstall-WifiWatchdog.ps1', 'REGISTRY-ENTRY.md')

# Free text that may hold an address (exception messages, step notes) is scrubbed before it is logged.
function ConvertTo-WdScrubbed([string]$Text) {
    if (-not $Text) { return $Text }
    $t = [regex]::Replace($Text, '(?<!\d|\d\.)(?:(?:25[0-5]|2[0-4]\d|[01]?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|[01]?\d?\d)(?!\d|\.\d)', '<ip>')
    $t = [regex]::Replace($t, '(?i)(?<![0-9a-f:-])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f:-])', '<mac>')
    $t = [regex]::Replace($t, '(?i)(?<![0-9a-f])(?:[0-9a-f]{2}-){5}[0-9a-f]{2}(?![0-9a-f])', '<mac>')
    $t = [regex]::Replace($t, '(?i)(?<![0-9a-f:])(?:[0-9a-f]{0,4}:){2,7}[0-9a-f]{0,4}(?![0-9a-f:])', {
            param($m)
            $hex = ($m.Value -replace '[^0-9a-fA-F]', '').Length
            if ($hex -ge 2 -and ($m.Value.Contains('::') -or $m.Value.Split(':').Count -ge 4)) { '<ip>' } else { $m.Value } })
    return $t
}

# One short fingerprint of the whole bundle: SHA-256 over the sorted "name=SHA256" lines, first 16 hex digits.
# Deploy-WifiWatchdog.ps1 prints the same value for the copy it sends, so both ends can be compared.
function Get-BundleHash([System.Collections.IDictionary]$FileHashes) {
    $names = [string[]]@($FileHashes.Keys)
    [Array]::Sort($names, [StringComparer]::Ordinal)
    $text = ($names | ForEach-Object { "$_=$(([string]$FileHashes[$_]).ToUpperInvariant())" }) -join "`n"
    return ([Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($text)))).Substring(0, 16)
}

# Copies the bundle into $Dir and writes manifest.json (SHA-256 of every file); the installer refuses a mismatch.
function New-WdwStage([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir)) { New-Item -ItemType Directory -Path $Dir -Force | Out-Null }
    $hashes = [ordered]@{}
    foreach ($f in $BundleFiles) {
        $src = Join-Path $PSScriptRoot $f
        if (-not (Test-Path -LiteralPath $src)) { throw "bundle file missing: $src" }
        Copy-Item -LiteralPath $src -Destination (Join-Path $Dir $f) -Force
        $hashes[$f] = (Get-FileHash -LiteralPath (Join-Path $Dir $f) -Algorithm SHA256).Hash
        if ($hashes[$f] -ne (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash) { throw "bundle file changed while staging: $f" }
    }
    $version = ((Select-String -LiteralPath (Join-Path $PSScriptRoot 'wifi-watchdog.ps1') -Pattern "WdVersion = '([^']+)'" | Select-Object -First 1).Matches[0].Groups[1].Value)
    $bundleHash = Get-BundleHash $hashes
    [ordered]@{ version = $version; bundleHash = $bundleHash; builtOn = $env:COMPUTERNAME; built = [DateTime]::Now.ToString('s', [Globalization.CultureInfo]::InvariantCulture); files = $hashes } |
        ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $Dir 'manifest.json') -Encoding utf8NoBOM
    return @{ Version = $version; BundleHash = $bundleHash }
}

if ($Action -eq 'Stage') {
    if (-not $OutDir) { throw '-Action Stage needs -OutDir <folder>, for example a folder on a USB stick.' }
    $st = New-WdwStage $OutDir
    Write-Output "Staged Wi-Fi watchdog $($st.Version) with manifest.json in $OutDir; bundle hash $($st.BundleHash)"
    Write-Output 'At the mini''s console, in an elevated pwsh 7 (Run as administrator), from that folder:'
    Write-Output '  pwsh -NoProfile -File .\Install-WifiWatchdog.ps1           (dry run: checks and plan, changes nothing)'
    Write-Output '  pwsh -NoProfile -File .\Install-WifiWatchdog.ps1 -Apply    (install; it prints the same bundle hash)'
    Write-Output '  pwsh -NoProfile -File .\Uninstall-WifiWatchdog.ps1 -Apply  (remove)'
    Write-Output "DEPLOY-RESULT target=- action=Stage apply=False result=STAGED bundle=$($st.BundleHash)"
    exit 0
}
if (-not $Target) { throw "-Target is required for -Action $Action (an ssh alias such as pc-mini1, or user@host)." }
# No leading '-': ssh would read it as an option.
if ($Target -notmatch '^[A-Za-z0-9][A-Za-z0-9._@-]*$') { throw "Target '$Target' has characters this script does not pass to ssh." }
$SshOpts = @('-o', 'BatchMode=yes', '-o', 'ConnectTimeout=10', '-o', 'ServerAliveInterval=15', '-o', 'ServerAliveCountMax=4')
if ($Target.Contains('@')) {
    $SshOpts += @('-o', 'IdentitiesOnly=yes', '-o', 'StrictHostKeyChecking=accept-new', '-i', (Join-Path $HOME '.ssh\id_ed25519_fleet'))
}
$Noise = 'post-quantum|store now, decrypt later|openssh\.com/pq\.html'

function Write-Result([string]$Result) { Write-Output "DEPLOY-RESULT target=$Target action=$Action apply=$([bool]$Apply) result=$Result" }

# The owner's go-ahead, at an interactive console. An agent's shell has redirected input and is always refused.
if ($Apply -and $Action -ne 'Status' -and $Action -ne 'DryRun') {
    if ([Console]::IsInputRedirected) {
        Write-Output "REFUSED: -Apply changes $Target and requires an interactive console, but input is redirected here. Agents run -Action DryRun or -Action Status; the owner runs -Apply in a terminal."
        Write-Result 'REFUSED-NO-CONSOLE'
        exit 3
    }
    if (-not $Yes) {
        $typed = Read-Host "-Action $Action -Apply changes $Target. Type '$Target' to go ahead"
        if ($typed.Trim() -ne $Target) { Write-Output 'Not confirmed: nothing changed.'; Write-Result 'NOT-CONFIRMED'; exit 3 }
    }
}

function Invoke-Bounded([string]$Exe, [string[]]$ArgList, [int]$Timeout) {
    $psi = [Diagnostics.ProcessStartInfo]::new($Exe)
    foreach ($a in $ArgList) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($psi)
    $so = $p.StandardOutput.ReadToEndAsync()
    $se = $p.StandardError.ReadToEndAsync()
    $timedOut = -not $p.WaitForExit($Timeout * 1000)
    if ($timedOut) { try { $p.Kill($true) } catch { } }
    $p.WaitForExit()
    $err = ($se.Result -split "`r?`n" | Where-Object { $_ -and $_ -notmatch $Noise }) -join "`n"
    return @{ Code = $(if ($timedOut) { -1 } else { $p.ExitCode }); Out = (ConvertTo-WdScrubbed $so.Result); Err = (ConvertTo-WdScrubbed $err); TimedOut = $timedOut }
}

function Invoke-Remote([string[]]$Command, [int]$Timeout = $TimeoutSec) {
    $r = Invoke-Bounded 'ssh' (@('-n') + $SshOpts + @($Target) + $Command) $Timeout
    # Write-Host, not Write-Output: the caller captures this function's return value, which must stay one hashtable.
    if ($r.Out) { $r.Out.TrimEnd() -split "`r?`n" | ForEach-Object { Write-Host $_ } }
    if ($r.Err) { Write-Host "[stderr] $($r.Err)" }
    if ($r.TimedOut) { Write-Host "[timeout after $Timeout s: the remote run may still be going; it is bounded on its side too]" }
    return $r
}

function Remove-RemoteCopy([string]$Dir) {
    $cl = Invoke-Bounded 'ssh' (@('-n') + $SshOpts + @($Target, 'Remove-Item', '-LiteralPath', $Dir, '-Recurse', '-Force', '-ErrorAction', 'SilentlyContinue;', 'Write-Output', 'WDW-CLEANED')) 40
    if ($cl.Out -notmatch 'WDW-CLEANED') { Write-Output "note: remote copy not removed; later run: ssh $Target Remove-Item -LiteralPath $Dir -Recurse -Force" }
}

# 0. Reachability, by marker (the remote shell turns any failure into exit 1, so the exit code proves little).
$probe = Invoke-Bounded 'ssh' (@('-n') + $SshOpts + @($Target, 'Write-Output', 'WDW-MARKER-OK')) 40
if ($probe.Out -notmatch 'WDW-MARKER-OK') { Write-Output "Cannot reach $Target over ssh: $($probe.Err)"; Write-Result 'UNREACHABLE'; exit 2 }

if ($Action -eq 'Status') {
    $r = Invoke-Remote @('pwsh', '-NoProfile', '-NonInteractive', '-File', 'C:/ProgramData/WifiWatchdog/bin/wifi-watchdog.ps1', '-Status') 90
    $res = if ([string]$r.Out -notmatch 'WIFI-WATCHDOG-STATUS') { 'NOT-INSTALLED-OR-FAILED' } elseif ([string]$r.Out -match 'task \\Fleet\\WifiWatchdog: not registered') { 'NOT-REGISTERED' } else { 'OK' }
    Write-Result $res
    exit $(if ($res -eq 'OK') { 0 } else { 1 })
}

# 1. Stage the bundle with a fresh manifest.
$stage = Join-Path ([IO.Path]::GetTempPath()) ('wdw-stage-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$remoteDir = 'wdw-bundle-' + [Guid]::NewGuid().ToString('N').Substring(0, 8)
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    $st = New-WdwStage $stage
    Write-Output "bundle: version $($st.Version), hash $($st.BundleHash)"
    if ($ExpectBundleHash -and $ExpectBundleHash -ne $st.BundleHash) {
        Write-Output "REFUSED: the bundle here hashes to $($st.BundleHash), not the expected $ExpectBundleHash. Nothing was sent."
        Write-Result 'BUNDLE-MISMATCH'
        exit 1
    }
    if ($Action -eq 'DryRun') {
        @'
$ErrorActionPreference = 'Continue'
$b = Split-Path -Parent $MyInvocation.MyCommand.Path
$pw = (Get-Process -Id $PID).Path
function Get-WdwSnapshot {
    $t = Get-ScheduledTask -TaskPath '\Fleet\' -TaskName 'WifiWatchdog' -ErrorAction SilentlyContinue
    $g = Get-ScheduledTask -TaskPath '\Fleet\' -TaskName 'WifiWatchdog-TestGuard' -ErrorAction SilentlyContinue
    $h = { param($p) if (Test-Path -LiteralPath $p) { try { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.Substring(0, 16) } catch { 'unreadable' } } else { 'absent' } }
    [ordered]@{
        task      = $(if ($t) { "present,enabled=$($t.Settings.Enabled)" } else { 'absent' })
        guard     = $(if ($g) { 'present' } else { 'absent' })
        folder    = $(if (Test-Path -LiteralPath 'C:\ProgramData\WifiWatchdog') { 'present' } else { 'absent' })
        binScript = (& $h 'C:\ProgramData\WifiWatchdog\bin\wifi-watchdog.ps1')
        registry  = (& $h (Join-Path $env:USERPROFILE '.claude\machine\SCHEDULED-TASK-REGISTRY.md'))
    }
}
$before = Get-WdwSnapshot
Write-Output "WIFI-WATCHDOG-DRYRUN-SUITE-BEGIN $env:COMPUTERNAME"
$inst = @(& $pw -NoProfile -NonInteractive -File (Join-Path $b 'Install-WifiWatchdog.ps1') 2>&1 | ForEach-Object { [string]$_ })
$inst | ForEach-Object { Write-Output $_ }
$m = [regex]::Match(($inst -join "`n"), 'WIFI-WATCHDOG-INSTALL-END \S+ action=\S+ mode=\S+ result=(\S+)')
$installer = if ($m.Success) { $m.Groups[1].Value } else { 'NO-END-MARKER' }
Write-Output ''
Write-Output '--- watchdog -DryRun, real probe (a run that is not SYSTEM is always a dry run)'
& $pw -NoProfile -NonInteractive -File (Join-Path $b 'wifi-watchdog.ps1') -DryRun -DataDir (Join-Path $b 'dryrun-real')
Write-Output "exit=$LASTEXITCODE"
$sim = Join-Path $b 'dryrun-sim'
for ($i = 1; $i -le 4; $i++) {
    Write-Output "--- watchdog -DryRun -SimulateFailure, check $i"
    & $pw -NoProfile -NonInteractive -File (Join-Path $b 'wifi-watchdog.ps1') -DryRun -SimulateFailure -DataDir $sim
    Write-Output "exit=$LASTEXITCODE"
}
$simLog = Join-Path $sim 'logs\watchdog.dryrun.jsonl'
$dec = @(if (Test-Path -LiteralPath $simLog) { Get-Content -LiteralPath $simLog | ForEach-Object { try { $_ | ConvertFrom-Json } catch { } } | Where-Object { $_.event -eq 'unhealthy' } | ForEach-Object { [string]$_.decision } })
$simulated = if ($dec.Count -ge 3 -and $dec[0] -eq 'counting' -and $dec[1] -eq 'counting' -and $dec[2] -eq 'restart-adapter') { 'OK' } elseif ($dec -contains 'held:boot-grace') { 'BOOT-GRACE' } else { 'FAIL:' + ($dec -join ',') }
Write-Output "--- simulated stall, decision per check: $($dec -join ', ')"
$after = Get-WdwSnapshot
Write-Output '--- this mini before and after the suite (task, guard, folder, installed script hash, owner registry hash)'
$changed = @()
foreach ($k in $before.Keys) {
    Write-Output ('{0}: before={1} after={2}' -f $k, $before[$k], $after[$k])
    if ([string]$before[$k] -ne [string]$after[$k]) { $changed += $k }
}
$unchanged = ($changed.Count -eq 0)
$ok = ($installer -eq 'DRY-RUN-OK') -and ($simulated -in 'OK', 'BOOT-GRACE') -and $unchanged
Write-Output "WIFI-WATCHDOG-DRYRUN-SUITE-END $env:COMPUTERNAME installer=$installer simulated=$simulated unchanged=$unchanged result=$(if ($ok) { 'DRY-RUN-OK' } else { 'DRY-RUN-FAIL' })"
'@ | Set-Content -LiteralPath (Join-Path $stage 'dryrun-suite.ps1') -Encoding utf8NoBOM
    }

    # 2. Copy. A failed copy may leave part of the folder behind; it is removed too.
    $cp = Invoke-Bounded 'scp' (@('-q', '-r') + $SshOpts + @($stage, "${Target}:$remoteDir")) 120
    if ($cp.Code -ne 0) { Write-Output "scp failed (code $($cp.Code)): $($cp.Err)"; Remove-RemoteCopy $remoteDir; Write-Result 'COPY-FAILED'; exit 2 }

    # 3. Run.
    $pwsh = @('pwsh', '-NoProfile', '-NonInteractive', '-File')
    switch ($Action) {
        'DryRun' { $r = Invoke-Remote ($pwsh + @("$remoteDir/dryrun-suite.ps1")); $end = 'WIFI-WATCHDOG-DRYRUN-SUITE-END' }
        'Install' {
            $a = @("$remoteDir/Install-WifiWatchdog.ps1"); if ($Apply) { $a += '-Apply' }; if ($ResetConfig) { $a += '-ResetConfig' }
            $r = Invoke-Remote ($pwsh + $a); $end = 'WIFI-WATCHDOG-INSTALL-END'
        }
        'Uninstall' {
            $a = @("$remoteDir/Uninstall-WifiWatchdog.ps1"); if ($Apply) { $a += '-Apply' }; if ($RemoveLogs) { $a += '-RemoveLogs' }
            $r = Invoke-Remote ($pwsh + $a); $end = 'WIFI-WATCHDOG-UNINSTALL-END'
        }
        'TestRecovery' {
            $a = @("$remoteDir/Install-WifiWatchdog.ps1", '-TestRecovery'); if ($Apply) { $a += '-Apply' }; if ($NoGuardReboot) { $a += '-NoGuardReboot' }
            $r = Invoke-Remote ($pwsh + $a); $end = 'WIFI-WATCHDOG-INSTALL-END'
        }
    }
    $m = [regex]::Match([string]$r.Out, "$end \S+(?: \S+=\S+)* result=(\S+)")
    $result = if ($m.Success) { $m.Groups[1].Value } elseif ([string]$r.Out -match $end) { 'DONE' } else { 'NO-END-MARKER' }

    # 4. Clean up the remote copy (tolerant: after -TestRecovery -Apply the network may already be dropping).
    Remove-RemoteCopy $remoteDir
    if ($Action -eq 'TestRecovery' -and $Apply -and $result -eq 'TEST-ARMED') {
        Write-Output "Next: wait 2-3 minutes, then: pwsh -NoProfile -File `"$PSCommandPath`" -Target $Target -Action Status"
    }
    Write-Result $result
    exit $(if ($result -match '^(DRY-RUN-OK|INSTALLED|REMOVED|TEST-ARMED|DONE)$') { 0 } else { 1 })
} finally {
    Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
}
