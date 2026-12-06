#Requires -Version 7.0
<#
.SYNOPSIS
    One-shot safety net for the owner's live recovery test (Install-WifiWatchdog.ps1 -TestRecovery).
.DESCRIPTION
    Runs once as SYSTEM, about six minutes after the test was armed, from the one-shot task
    \Fleet\WifiWatchdog-TestGuard. It shares no code with wifi-watchdog.ps1 on purpose: it must still work
    if the watchdog itself has a bug.
      1. Delete a test request the watchdog has not consumed, so it cannot act later without this guard.
      2. Check the link: the Wi-Fi gateway, or a fallback target, must answer a ping sent from the Wi-Fi address.
         If it answers, stop here.
      3. With -Reboot: schedule a restart of the machine in 7 minutes BEFORE touching the adapter. A driver call
         that hangs cannot then stop the reboot (the task's own 10-minute limit would otherwise kill the guard
         with nothing armed; a pending restart belongs to Windows and outlives the guard). If a restart is already
         pending, Windows keeps that one (exit code 1190) and the guard leaves it in place.
      4. If the Wi-Fi adapter is disabled, enable it (4 tries, then through Plug and Play).
      5. Wait for the link: 90 s, and while the pending restart is the guard's own, on until 60 s before it fires,
         so a link that answers late is still spared the restart. When it answers, cancel the restart if it was
         this guard's request that Windows accepted; one that was already pending when the guard armed is left
         alone. When it does not: with -Reboot, ask once more for a restart in 60 s. Windows keeps one that is
         still pending (1190), and this re-arms one if someone cancelled it during the wait: a mini whose only
         path is Wi-Fi is otherwise unreachable until someone is at it. Without -Reboot, log and stop.
      6. Unregister its own task.
    An error anywhere is logged; with -Reboot the link is then checked once more and, if it is still down, a
    restart in 60 s is asked for in the same way. Log: <root>\logs\test-guard.jsonl. Never logs network names,
    BSSIDs, MAC or IP addresses.
#>
[CmdletBinding()]
param([switch]$Reboot)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $false   # ping.exe exits 1 on no reply; that is data, not an error
$script:GuardRoot = Split-Path $PSScriptRoot -Parent
$script:GuardLog = Join-Path $script:GuardRoot 'logs\test-guard.jsonl'
$script:GuardConfigPath = Join-Path $PSScriptRoot 'config.json'
$script:GuardSys32 = Join-Path $env:SystemRoot 'System32'
$script:GuardInv = [Globalization.CultureInfo]::InvariantCulture
$script:GuardRebootSeconds = 420       # the dead-man's switch: well past the guard's own work, before its task limit
$script:GuardWindowSeconds = 90        # how long the link may take to answer after the adapter is enabled
$script:GuardRebootMarginSeconds = 60  # while the pending restart is ours, the wait runs on until this long before it
$script:GuardPollSeconds = 5
$script:GuardEnableWaitSeconds = 2     # times the try number, between enable tries
$script:GuardPnpWaitSeconds = 5
$script:GuardClock = [Diagnostics.Stopwatch]::StartNew()   # restarted when the guard runs
$script:GuardRebootArmed = $false      # a restart is pending (ours or someone else's), as far as the guard knows
$script:GuardRebootOurs = $false       # ... and Windows accepted this guard's request for it, so this guard may cancel it
$script:GuardRebootDue = 0.0           # when our restart fires, in seconds on GuardClock

function Write-GuardLog([string]$Event, $Data = @{}) {
    $rec = [ordered]@{ t = [DateTime]::UtcNow.ToString('s', $script:GuardInv) + 'Z'; local = [DateTime]::Now.ToString('s', $script:GuardInv); host = $env:COMPUTERNAME; event = $Event }
    foreach ($k in $Data.Keys) { $rec[$k] = $Data[$k] }
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes(($rec | ConvertTo-Json -Compress) + [Environment]::NewLine)
    for ($try = 1; $try -le 3; $try++) {
        try {
            $fs = [IO.FileStream]::new($script:GuardLog, [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]'ReadWrite, Delete')
            try { $fs.Write($bytes, 0, $bytes.Length) } finally { $fs.Dispose() }
            return
        } catch { Start-Sleep -Milliseconds 200 }
    }
}

# Exception text can carry addresses; they are removed before logging. (The body is the watchdog's
# ConvertTo-WdScrubbed; the tests check the two are identical.)
function ConvertTo-GuardScrubbed([string]$Text) {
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

function Get-GuardConfig {
    $c = @{ Alias = 'Wi-Fi 2'; Pattern = 'RZ616|MediaTek|MT79'; Targets = @('1.1.1.1', '8.8.8.8'); TimeoutMs = 1000 }
    try {
        $j = Get-Content -LiteralPath $script:GuardConfigPath -Raw -ErrorAction Stop | ConvertFrom-Json
        if ($j.adapterAlias -and [string]$j.adapterAlias -notmatch '[\*\?\[\]]') { $c.Alias = [string]$j.adapterAlias }
        if ($j.adapterDescriptionPattern) { try { [void][regex]::new([string]$j.adapterDescriptionPattern); $c.Pattern = [string]$j.adapterDescriptionPattern } catch { } }
        # The watchdog's rule for pingTimeoutMs (a number, clamped to 200-3000), so both judge a slow gateway alike.
        $n = 0.0
        if ($null -ne $j.pingTimeoutMs -and [double]::TryParse([string]$j.pingTimeoutMs, [Globalization.NumberStyles]::Float, $script:GuardInv, [ref]$n) -and -not [double]::IsNaN($n)) {
            $c.TimeoutMs = [int][Math]::Min(3000, [Math]::Max(200, $n))
        }
        if ($null -ne $j.fallbackTargets) {
            $octet = '(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)'
            $c.Targets = @(@($j.fallbackTargets) | Where-Object { [string]$_ -match "^$octet(\.$octet){3}$" -and [string]$_ -ne '0.0.0.0' } |
                    Select-Object -First 2 | ForEach-Object { [string]$_ })
        }
    } catch { }
    return $c
}

# Exact name only: the NetAdapter cmdlets read -Name as a wildcard pattern.
function Get-GuardAdapterStatus([string]$Name) {
    $hit = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $Name })
    if ($hit.Count -eq 1) { return [string]$hit[0].Status }
    return 'missing'
}

function Get-GuardNetInterfaces {
    try { return @([Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) } catch { return @() }
}

function Test-GuardIpv4($Interface) {
    try { return [bool]$Interface.Supports([Net.NetworkInformation.NetworkInterfaceComponent]::IPv4) } catch { return $false }
}

function Invoke-GuardPing([string]$Source, [string]$Target, [int]$TimeoutMs = 1000) {
    if ($TimeoutMs -lt 200 -or $TimeoutMs -gt 3000) { $TimeoutMs = 1000 }
    $out = (& (Join-Path $script:GuardSys32 'PING.EXE') -n 1 -w $TimeoutMs -S $Source $Target 2>&1) -join "`n"
    return ($out -match 'TTL=\d')
}

# 'gateway' or 'fallback' when the Wi-Fi link answers, else ''. .NET also lists a NotPresent ghost under the card's
# old name and the NDIS filter interfaces stacked on the card (no IPv4); both are dropped first. Then the interface
# with the configured name, else every Wi-Fi interface whose description matches. Never throws.
function Test-GuardLink($Cfg) {
    try {
        $nis = @(Get-GuardNetInterfaces | Where-Object { [string]$_.OperationalStatus -ne 'NotPresent' -and (Test-GuardIpv4 $_) })
        $cands = @($nis | Where-Object { $_.Name -eq $Cfg.Alias })
        if (-not $cands) { $cands = @($nis | Where-Object { [string]$_.NetworkInterfaceType -eq 'Wireless80211' -and $_.Description -match $Cfg.Pattern }) }
        foreach ($ni in $cands) {
            if ([string]$ni.OperationalStatus -ne 'Up') { continue }
            $ipp = $ni.GetIPProperties()
            $src = @($ipp.UnicastAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' -and -not $_.Address.ToString().StartsWith('169.254.') }) | Select-Object -First 1
            if (-not $src) { continue }
            $from = $src.Address.ToString()
            $gw = @($ipp.GatewayAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' -and $_.Address.ToString() -ne '0.0.0.0' }) | Select-Object -First 1
            if ($gw -and (Invoke-GuardPing $from $gw.Address.ToString() $Cfg.TimeoutMs)) { return 'gateway' }
            foreach ($t in @($Cfg.Targets)) { if (Invoke-GuardPing $from $t $Cfg.TimeoutMs) { return 'fallback' } }
        }
    } catch { }
    return ''
}

function Invoke-GuardShutdown([string[]]$ShutdownArgs) {
    & (Join-Path $script:GuardSys32 'shutdown.exe') @ShutdownArgs 2>&1 | Out-Null
    return [int]$LASTEXITCODE
}

# Exit code 0: our restart is pending. 1190: a restart was already pending, and Windows keeps it (ours from earlier, or
# someone else's, which is not ours to cancel). Windows holds one pending restart at a time.
function Set-GuardReboot([int]$Seconds) {
    $rc = Invoke-GuardShutdown @('/r', '/t', [string]$Seconds, '/c', 'WifiWatchdog test guard: Wi-Fi still down after the recovery test')
    if ($rc -eq 0) { $script:GuardRebootArmed = $true; $script:GuardRebootOurs = $true; $script:GuardRebootDue = $script:GuardClock.Elapsed.TotalSeconds + $Seconds }
    elseif ($rc -eq 1190) { $script:GuardRebootArmed = $true }
    return $rc
}

# Called only when Windows accepted this guard's request (shutdown /a cancels whatever is pending, whoever scheduled
# it). 1116: none was pending any more.
function Clear-GuardReboot {
    if (-not $script:GuardRebootOurs) { return $null }
    $rc = Invoke-GuardShutdown @('/a')
    if ($rc -eq 0 -or $rc -eq 1116) { $script:GuardRebootArmed = $false; $script:GuardRebootOurs = $false }
    return $rc
}

# The adapter: exact alias, else the single non-virtual adapter whose description matches.
function Find-GuardAdapter($Cfg) {
    $all = @(Get-NetAdapter -ErrorAction SilentlyContinue)
    $hit = @($all | Where-Object { $_.Name -eq $Cfg.Alias })
    if ($hit.Count -eq 1) { return $hit[0] }
    $c = @($all | Where-Object { $_.Virtual -ne $true -and $_.InterfaceDescription -match $Cfg.Pattern -and ($_.NdisPhysicalMedium -eq 9 -or [string]$_.Status -eq 'Disabled') })
    if ($c.Count -eq 1) { return $c[0] }
    return $null
}

function Enable-GuardAdapter($Adapter) {
    $status = [string]$Adapter.Status
    $tries = [System.Collections.Generic.List[string]]::new()
    for ($i = 1; $i -le 4 -and $status -eq 'Disabled'; $i++) {
        try { Enable-NetAdapter -InputObject $Adapter -Confirm:$false -ErrorAction Stop } catch { $tries.Add("try$i-failed") }
        Start-Sleep -Milliseconds ([int](1000 * $script:GuardEnableWaitSeconds * $i))
        $status = Get-GuardAdapterStatus $Adapter.Name
    }
    if ($status -eq 'Disabled' -and $Adapter.PnPDeviceID) {
        try { Enable-PnpDevice -InstanceId $Adapter.PnPDeviceID -Confirm:$false -ErrorAction Stop; $tries.Add('pnp-enabled') } catch { $tries.Add('pnp-failed') }
        Start-Sleep -Milliseconds ([int](1000 * $script:GuardPnpWaitSeconds))
        $status = Get-GuardAdapterStatus $Adapter.Name
    }
    return @{ Status = $status; Tries = @($tries) }
}

function Invoke-Guard([bool]$RebootWanted) {
    $script:GuardClock.Restart()
    try { $d = Split-Path $script:GuardLog -Parent; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d | Out-Null } } catch { }
    $cfg = Get-GuardConfig
    $ok = ''
    try {
        # 1. A request the watchdog never consumed must not act after this guard is gone.
        $req = Join-Path $script:GuardRoot 'state\force-recovery.request'
        if (Test-Path -LiteralPath $req) {
            Remove-Item -LiteralPath $req -Force -ErrorAction SilentlyContinue
            Write-GuardLog 'guard-cleared-pending-request' @{ removed = -not (Test-Path -LiteralPath $req) }
        }

        # 2. A link that answers needs nothing more.
        $ok = Test-GuardLink $cfg
        if ($ok) { Write-GuardLog 'guard-ok' @{ via = $ok; atStart = $true }; return }

        # 3. The dead-man's switch, armed before any adapter call.
        if ($RebootWanted) {
            $rc = Set-GuardReboot $script:GuardRebootSeconds
            Write-GuardLog 'guard-reboot-armed' @{ seconds = $script:GuardRebootSeconds; exitCode = $rc; armed = $script:GuardRebootArmed; ours = $script:GuardRebootOurs }
        }

        # 4. A disabled adapter is enabled.
        $a = Find-GuardAdapter $cfg
        if (-not $a) { Write-GuardLog 'guard-adapter-missing' }
        elseif ([string]$a.Status -eq 'Disabled') {
            $r = Enable-GuardAdapter $a
            Write-GuardLog 'guard-enabled-adapter' @{ statusAfter = $r.Status; tries = @($r.Tries) }
        }

        # 5. Wait for the link: the window, and while the pending restart is ours, on until the margin before it fires.
        $clock = [Diagnostics.Stopwatch]::StartNew()
        while (-not $ok) {
            $left = $script:GuardWindowSeconds - $clock.Elapsed.TotalSeconds
            if ($script:GuardRebootOurs) { $left = [Math]::Max($left, $script:GuardRebootDue - $script:GuardRebootMarginSeconds - $script:GuardClock.Elapsed.TotalSeconds) }
            if ($left -le 0) { break }
            Start-Sleep -Milliseconds ([int][Math]::Ceiling(1000 * [Math]::Min($script:GuardPollSeconds, $left)))
            $ok = Test-GuardLink $cfg
        }
        if ($ok) {
            $wasOurs = $script:GuardRebootOurs
            $rc = Clear-GuardReboot
            Write-GuardLog 'guard-ok' @{ via = $ok; afterSeconds = [Math]::Round($clock.Elapsed.TotalSeconds, 1); rebootCancelled = ($wasOurs -and -not $script:GuardRebootOurs); cancelExitCode = $rc; otherRebootPending = ($script:GuardRebootArmed -and -not $script:GuardRebootOurs) }
        } elseif ($RebootWanted) {
            # Asked every time: a restart armed earlier may have been cancelled by someone during the wait. One still
            # pending makes Windows refuse this (1190) and keep the earlier one.
            $rc = Set-GuardReboot 60
            Write-GuardLog 'guard-reboot' @{ reason = 'Wi-Fi still silent after the wait'; waitedSeconds = [Math]::Round($clock.Elapsed.TotalSeconds, 1); exitCode = $rc; armed = $script:GuardRebootArmed; ours = $script:GuardRebootOurs }
        } else { Write-GuardLog 'guard-still-down' @{ note = 'no reboot (-NoGuardReboot)'; waitedSeconds = [Math]::Round($clock.Elapsed.TotalSeconds, 1) } }
    } catch {
        Write-GuardLog 'guard-error' @{ message = (ConvertTo-GuardScrubbed ($_.Exception.Message -replace '\s+', ' ')) }
        if ($RebootWanted -and -not $ok) {
            $ok = Test-GuardLink $cfg
            $rc = if ($ok) { Clear-GuardReboot } else { Set-GuardReboot 60 }
            Write-GuardLog 'guard-after-error' @{ via = $ok; exitCode = $rc; armed = $script:GuardRebootArmed; ours = $script:GuardRebootOurs }
        }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try { Invoke-Guard ([bool]$Reboot) }
    finally {
        # 6. One shot.
        Unregister-ScheduledTask -TaskPath '\Fleet\' -TaskName 'WifiWatchdog-TestGuard' -Confirm:$false -ErrorAction SilentlyContinue
    }
    exit 0
}
