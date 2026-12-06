#Requires -Version 7.0
<#
.SYNOPSIS
    Wi-Fi self-recovery for the fleet minis. Restarts the Wi-Fi adapter when the MediaTek/AMD RZ616 card
    stays associated with the access point but passes no traffic (the stall measured 2026-12-03 and -04).

.DESCRIPTION
    The scheduled task \Fleet\WifiWatchdog runs this every minute as SYSTEM. Each run is one check.

    Healthy: the Wi-Fi default gateway, or failing that one fallback target, answers a ping sent FROM the
    Wi-Fi address. The run exits 0 and writes nothing, except one heartbeat line an hour.

    Unhealthy: the run counts consecutive failed checks. At failThreshold it disables and re-enables the
    Wi-Fi adapter, which unloads and initialises the driver (measured on PC-MINI3: 11 s from unload to
    connected), then verifies for up to verifySeconds. The attempt is recorded before the adapter is touched,
    so a run killed mid-recovery still counts. Recoveries are spaced by backoffMinutes (the spacing grows
    after each recovery that did not bring the link back, and resets after healthyResetMinutes of health or
    when the card re-associates after an access-point outage), at most maxFailedRecoveriesPerDay failed ones
    in any 24 h, and none for bootGraceMinutes after boot.

    Before disabling the adapter it records the adapter's name; the next run re-enables that adapter if a
    recovery was interrupted, and keeps trying while it is missing. An adapter disabled by someone else is
    re-enabled only when no other network path is up, after disabledGraceMinutes. Reboot escalation exists
    but is off unless rebootAfterFailedRecoveries > 0.

    It acts only when it runs as SYSTEM (the scheduled task). Run any other way it forces -DryRun, because
    a restart run inside an ssh session over this same Wi-Fi can be killed between disable and enable.

    Log: <DataDir>\logs\watchdog.jsonl (JSON Lines, rotated at logMaxBytes). State: <DataDir>\state\state.json.
    It never logs network names, BSSIDs, MAC addresses or IP addresses.

.PARAMETER DryRun
    Decide everything, change nothing. Uses state.dryrun.json and watchdog.dryrun.jsonl.
.PARAMETER SimulateFailure
    With -DryRun only: treat every probe as failed, to exercise counting, spacing and backoff.
.PARAMETER Status
    Print the task, the state and the recent log lines. Changes nothing.
.PARAMETER DataDir
    Root of state\ and logs\. Default: the parent of bin\ when installed (C:\ProgramData\WifiWatchdog);
    otherwise %TEMP%\WifiWatchdog-dryrun.
.PARAMETER ConfigPath
    Default: config.json beside this script.

.NOTES
    Exit codes: 0 healthy, counting or recovered (in a dry run also "would restart"); 2 unhealthy and held
    (spacing, daily cap, adapter missing, a recovery or re-enable that failed) or another run busy; 3 internal error.
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$SimulateFailure,
    [switch]$Status,
    [string]$DataDir,
    [string]$ConfigPath
)

Set-StrictMode -Version 1
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $false   # ping.exe exits 1 on no reply; that is data, not an error

$script:WdVersion = '1.2.0'
$script:Sys32 = Join-Path $env:SystemRoot 'System32'
$script:IsDry = $true
$script:Cfg = $null
$script:TaskPath = '\Fleet\'
$script:TaskName = 'WifiWatchdog'
$script:Inv = [Globalization.CultureInfo]::InvariantCulture
# The task's execution limit is 5 minutes; a run stops verifying after this many seconds so it always ends cleanly.
$script:RunBudgetSeconds = 240
$script:RunClock = [Diagnostics.Stopwatch]::StartNew()
$script:Root = $null

# ---------------------------------------------------------------------------------------------------
# Time, config, paths, state, log
# ---------------------------------------------------------------------------------------------------

function Get-WdNowUnix { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

function Get-WdUptimeSeconds { [long]([Environment]::TickCount64 / 1000) }

# Invariant 'yyyy-MM-ddTHH:mm:ss' whatever the culture (a custom format's ':' follows the culture's separator).
function Format-WdTime([datetime]$Time) { $Time.ToString('s', $script:Inv) }

function ConvertTo-WdLocal([long]$Unix) {
    if ($Unix -le 0 -or $Unix -gt 253402300799) { return $null }
    Format-WdTime ([DateTimeOffset]::FromUnixTimeSeconds($Unix).LocalDateTime)
}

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

function Get-WdDefaults {
    [ordered]@{
        adapterAlias                = 'Wi-Fi 2'
        adapterDescriptionPattern   = 'RZ616|MediaTek|MT79'
        failThreshold               = 3
        gatewayPings                = 2
        pingTimeoutMs               = 1000
        fallbackTargets             = @('1.1.1.1', '8.8.8.8')
        backoffMinutes              = @(10, 20, 40, 60)
        maxFailedRecoveriesPerDay   = 30
        healthyResetMinutes         = 30
        bootGraceMinutes            = 5
        verifySeconds               = 120
        disableEnableGapSeconds     = 3
        reenableDisabledAdapter     = $true
        disabledGraceMinutes        = 10
        rebootAfterFailedRecoveries = 0
        rebootMinUnhealthyMinutes   = 60
        heartbeatMinutes            = 60
        logMaxBytes                 = 2097152
        forceRequestMaxAgeMinutes   = 5
    }
}

function ConvertTo-WdBool($Value, [bool]$Default) {
    if ($Value -is [bool]) { return $Value }
    if ($Value -is [string]) {
        if ($Value -match '^\s*(true|yes|1)\s*$') { return $true }
        if ($Value -match '^\s*(false|no|0)\s*$') { return $false }
        return $Default
    }
    if ($null -ne $Value -and ($Value -is [int] -or $Value -is [long] -or $Value -is [double])) { return ($Value -ne 0) }
    return $Default
}

function Get-WdClamped($Value, [double]$Lo, [double]$Hi, $Default) {
    $n = 0.0
    if ($null -eq $Value -or -not [double]::TryParse([string]$Value, [Globalization.NumberStyles]::Float,
            [Globalization.CultureInfo]::InvariantCulture, [ref]$n) -or [double]::IsNaN($n)) { return $Default }
    return [Math]::Min($Hi, [Math]::Max($Lo, $n))
}

function Get-WdConfig([string]$Path) {
    $c = Get-WdDefaults
    $notes = [System.Collections.Generic.List[string]]::new()
    if ($Path -and (Test-Path -LiteralPath $Path)) {
        try {
            $j = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -AsHashtable
            foreach ($k in @($j.Keys)) {
                if ($c.Contains($k)) { $c[$k] = $j[$k] }
                elseif (-not ([string]$k).StartsWith('_')) { $notes.Add("unknown-key:$k") }
            }
        } catch { $notes.Add('config-unreadable-defaults-used') }
    } elseif ($Path) { $notes.Add('config-missing-defaults-used') }

    $d = Get-WdDefaults
    $c.failThreshold = [int](Get-WdClamped $c.failThreshold 2 30 $d.failThreshold)
    # Probe and recovery limits keep a worst-case run (probe <= 15 s, gap, 4 enable tries, verify) inside the
    # task's 5-minute limit; the verify loop also stops at RunBudgetSeconds.
    $c.gatewayPings = [int](Get-WdClamped $c.gatewayPings 1 3 $d.gatewayPings)
    $c.pingTimeoutMs = [int](Get-WdClamped $c.pingTimeoutMs 200 3000 $d.pingTimeoutMs)
    $c.maxFailedRecoveriesPerDay = [int](Get-WdClamped $c.maxFailedRecoveriesPerDay 1 200 $d.maxFailedRecoveriesPerDay)
    $c.healthyResetMinutes = [int](Get-WdClamped $c.healthyResetMinutes 5 1440 $d.healthyResetMinutes)
    $c.bootGraceMinutes = [int](Get-WdClamped $c.bootGraceMinutes 0 60 $d.bootGraceMinutes)
    $c.verifySeconds = [int](Get-WdClamped $c.verifySeconds 30 180 $d.verifySeconds)
    $c.disableEnableGapSeconds = [int](Get-WdClamped $c.disableEnableGapSeconds 1 10 $d.disableEnableGapSeconds)
    $c.disabledGraceMinutes = [int](Get-WdClamped $c.disabledGraceMinutes 1 1440 $d.disabledGraceMinutes)
    $c.rebootAfterFailedRecoveries = [int](Get-WdClamped $c.rebootAfterFailedRecoveries 0 50 $d.rebootAfterFailedRecoveries)
    $c.rebootMinUnhealthyMinutes = [int](Get-WdClamped $c.rebootMinUnhealthyMinutes 30 1440 $d.rebootMinUnhealthyMinutes)
    $c.heartbeatMinutes = [int](Get-WdClamped $c.heartbeatMinutes 5 1440 $d.heartbeatMinutes)
    $c.logMaxBytes = [long](Get-WdClamped $c.logMaxBytes 65536 52428800 $d.logMaxBytes)
    # The guard task runs about 6 minutes after a test request; a request older than that must not act unguarded.
    $c.forceRequestMaxAgeMinutes = [int](Get-WdClamped $c.forceRequestMaxAgeMinutes 1 5 $d.forceRequestMaxAgeMinutes)
    $c.reenableDisabledAdapter = ConvertTo-WdBool $c.reenableDisabledAdapter $d.reenableDisabledAdapter

    $backoff = @(@($c.backoffMinutes) | ForEach-Object { [int](Get-WdClamped $_ 5 720 10) })
    $c.backoffMinutes = if ($backoff.Count -gt 0) { $backoff } else { @($d.backoffMinutes) }

    # Dotted-quad IPv4 only ([IPAddress]::TryParse also accepts shorthand such as "1" or "10.1").
    $octet = '(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)'
    $targets = @(@($c.fallbackTargets) | Where-Object { [string]$_ -match "^$octet(\.$octet){3}$" -and [string]$_ -ne '0.0.0.0' } |
            Select-Object -First 2 | ForEach-Object { [string]$_ })
    $c.fallbackTargets = $targets

    # An exact name only: the NetAdapter cmdlets treat * ? [ ] as wildcards and would act on every match.
    $alias = [string]$c.adapterAlias
    if ([string]::IsNullOrWhiteSpace($alias) -or $alias.Length -gt 64 -or $alias -match '[\*\?\[\]]') { $c.adapterAlias = $d.adapterAlias; $notes.Add('adapterAlias-invalid') }
    try { [void][regex]::new([string]$c.adapterDescriptionPattern) } catch {
        $c.adapterDescriptionPattern = $d.adapterDescriptionPattern; $notes.Add('adapterDescriptionPattern-invalid')
    }
    if ([string]::IsNullOrWhiteSpace([string]$c.adapterDescriptionPattern)) { $c.adapterDescriptionPattern = $d.adapterDescriptionPattern }
    return @{ Config = $c; Notes = @($notes) }
}

function Get-WdPaths([string]$Root, [bool]$Dry) {
    $suffix = if ($Dry) { '.dryrun' } else { '' }
    @{
        Root  = $Root
        State = Join-Path $Root "state\state$suffix.json"
        Log   = Join-Path $Root "logs\watchdog$suffix.jsonl"
        Force = Join-Path $Root 'state\force-recovery.request'
    }
}

function New-WdState {
    [ordered]@{
        schema                  = 1
        bootUnix                = 0
        consecutiveFailures     = 0
        unhealthySinceUnix      = 0
        healthySinceUnix        = 0
        lastHeartbeatUnix       = 0
        lastRecoveryUnix        = 0
        nextRecoveryAllowedUnix = 0
        backoffLevel            = 0
        failedRecoveriesInRow   = 0
        recoveries              = @()
        failedRecoveries        = @()
        recoveryInProgress      = $null
        disabledSinceUnix       = 0
        lastRecoveryOk          = $false
        lastQuietDecision       = ''
        lastQuietLogUnix        = 0
        lastRebootUnix          = 0
        lastAdapterName         = ''
        lastKind                = ''
        lastEpisodeResetUnix    = 0
    }
}

$script:WdTimeKeys = @('unhealthySinceUnix', 'healthySinceUnix', 'lastHeartbeatUnix', 'lastRecoveryUnix', 'disabledSinceUnix',
    'lastQuietLogUnix', 'lastRebootUnix', 'lastEpisodeResetUnix')

# A clock that jumped back (a CMOS reset, or NTP correcting a clock that ran ahead) must not hold recoveries for the
# size of the jump: future times are pulled back to now, and the spacing to at most the longest backoff.
function Repair-WdStateClock($Cfg, $State, [long]$NowUnix) {
    $changed = $false
    foreach ($k in $script:WdTimeKeys) { if ($State[$k] -gt $NowUnix) { $State[$k] = $NowUnix; $changed = $true } }
    $maxNext = $NowUnix + 60 * [long](@($Cfg.backoffMinutes) | Measure-Object -Maximum).Maximum
    if ($State.nextRecoveryAllowedUnix -gt $maxNext) { $State.nextRecoveryAllowedUnix = $maxNext; $changed = $true }
    foreach ($k in 'recoveries', 'failedRecoveries') {
        $keep = @(@($State[$k]) | Where-Object { $_ -le $NowUnix + 60 })
        if ($keep.Count -ne @($State[$k]).Count) { $State[$k] = $keep; $changed = $true }
    }
    return $changed
}

# The parsed object, or $null when the file is absent, empty, all NUL (what a power cut can leave) or not a JSON object.
function Read-WdStateFile([string]$Path) {
    try {
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
        $t = [IO.File]::ReadAllText($Path)
        if ([string]::IsNullOrWhiteSpace($t.Replace([char]0, ' '))) { return $null }
        $j = $t | ConvertFrom-Json -AsHashtable
        if ($j -is [Collections.IDictionary]) { return $j }
    } catch { }
    return $null
}

function Read-WdState([string]$Path) {
    $s = New-WdState
    $corrupt = $false
    # A .tmp that exists is the newest save: one cut off between its flush and its rename, or one whose rename Windows
    # refused because another process held state.json open (see Save-WdState). Every later save that renames removes
    # it. One that does not parse (a save cut off while it was being written) is ignored.
    $j = Read-WdStateFile "$Path.tmp"
    if ($null -eq $j -and (Test-Path -LiteralPath $Path)) {
        $j = Read-WdStateFile $Path
        if ($null -eq $j) { $corrupt = $true }
    }
    if ($null -ne $j) { foreach ($k in @($j.Keys)) { if ($s.Contains($k)) { $s[$k] = $j[$k] } } }
    foreach ($k in @('bootUnix', 'consecutiveFailures', 'nextRecoveryAllowedUnix', 'backoffLevel', 'failedRecoveriesInRow') + $script:WdTimeKeys) {
        $v = 0L; if (-not [long]::TryParse([string]$s[$k], [ref]$v) -or $v -lt 0) { $v = 0L }; $s[$k] = $v
    }
    $s.backoffLevel = [Math]::Min($s.backoffLevel, 100L)
    foreach ($k in 'recoveries', 'failedRecoveries') {
        $s[$k] = @(@($s[$k]) | ForEach-Object { $v = 0L; if ([long]::TryParse([string]$_, [ref]$v) -and $v -gt 0) { $v } })
    }
    $s.lastRecoveryOk = ConvertTo-WdBool $s.lastRecoveryOk $false
    foreach ($k in 'lastQuietDecision', 'lastAdapterName', 'lastKind') { $s[$k] = [string]$s[$k] }
    $s['_corrupt'] = $corrupt
    return $s
}

# Written to a temporary file, flushed to the disk, then swapped in by one rename that replaces the old file, so a
# power cut leaves the old state or the new one, never an empty or half-written file. Windows refuses that rename
# while any other process has state.json open, whatever it shares; after 1 s of tries the save stays in the flushed
# .tmp, which Read-WdState reads first, and the next save renames it. The run logs state-save-deferred.
function Save-WdState([string]$Path, $State) {
    $dir = Split-Path $Path -Parent
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $copy = [ordered]@{}
    foreach ($k in $State.Keys) { if (-not ([string]$k).StartsWith('_')) { $copy[$k] = $State[$k] } }
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes(($copy | ConvertTo-Json -Depth 6))
    $tmp = "$Path.tmp"
    $fs = [IO.FileStream]::new($tmp, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try { $fs.Write($bytes, 0, $bytes.Length); $fs.Flush($true) } finally { $fs.Dispose() }
    for ($i = 1; ; $i++) {
        try { [IO.File]::Move($tmp, $Path, $true); return }
        catch { if ($i -ge 5) { $script:WdStateDeferred = $true; return }; Start-Sleep -Milliseconds 200 }
    }
}

function Write-WdLog([hashtable]$Paths, [string]$Event, $Data = @{}) {
    $rec = [ordered]@{
        t      = (Format-WdTime ([DateTime]::UtcNow)) + 'Z'
        local  = Format-WdTime ([DateTime]::Now)
        host   = $env:COMPUTERNAME
        v      = $script:WdVersion
        event  = $Event
        dryRun = $script:IsDry
    }
    foreach ($k in $Data.Keys) { $rec[$k] = $Data[$k] }
    $line = $rec | ConvertTo-Json -Compress -Depth 6
    try {
        $dir = Split-Path $Paths.Log -Parent
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        # Rotation failing (a reader holding the file) must not cost the line itself.
        try {
            $fi = Get-Item -LiteralPath $Paths.Log -ErrorAction SilentlyContinue
            if ($fi -and $fi.Length -gt $script:Cfg.logMaxBytes) {
                [IO.File]::Move($Paths.Log, ($Paths.Log -replace '\.jsonl$', '.1.jsonl'), $true)
            }
        } catch { }
        $bytes = [Text.UTF8Encoding]::new($false).GetBytes($line + [Environment]::NewLine)
        for ($try = 1; $try -le 3; $try++) {
            try {
                $fs = [IO.FileStream]::new($Paths.Log, [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]'ReadWrite, Delete')
                try { $fs.Write($bytes, 0, $bytes.Length) } finally { $fs.Dispose() }
                break
            } catch { Start-Sleep -Milliseconds 100 }
        }
    } catch { }
    Write-Host $line
}

# Reads a log without blocking the task's appends or rotation.
function Read-WdLines([string]$Path) {
    $fs = [IO.FileStream]::new($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite, Delete')
    try {
        $sr = [IO.StreamReader]::new($fs, [Text.UTF8Encoding]::new($false))
        $lines = [System.Collections.Generic.List[string]]::new()
        while ($null -ne ($l = $sr.ReadLine())) { $lines.Add($l) }
        return $lines.ToArray()
    } finally { $fs.Dispose() }
}

# ---------------------------------------------------------------------------------------------------
# Probing (fast path: .NET + ping.exe, no module loads) and diagnostics (slow path: CIM, failures only)
# ---------------------------------------------------------------------------------------------------

# .NET lists more than the adapter: a NotPresent ghost under the card's old name after a rename, and the NDIS filter
# interfaces Windows stacks on each Wi-Fi card (same type, a matching description, Up, but no IPv4). Both are dropped
# first. Then the interface named exactly (the configured alias, then the given names, in order), else the single
# Wireless80211 interface whose description matches; $null when none or several do. Pure, so the tests can feed it.
function Select-WdWifiInterface($Interfaces, $Cfg, [string[]]$Names = @()) {
    $usable = @(@($Interfaces) | Where-Object {
            $ip4 = $false
            try { $ip4 = [bool]$_.Supports([Net.NetworkInformation.NetworkInterfaceComponent]::IPv4) } catch { }
            [string]$_.OperationalStatus -ne 'NotPresent' -and $ip4 })
    foreach ($n in @(@($Cfg.adapterAlias) + @($Names))) {
        if ([string]::IsNullOrWhiteSpace($n)) { continue }
        $hit = @($usable | Where-Object { $_.Name -eq $n })
        if ($hit.Count -eq 1) { return $hit[0] }
    }
    $cands = @($usable | Where-Object { [string]$_.NetworkInterfaceType -eq 'Wireless80211' -and $_.Description -match $Cfg.adapterDescriptionPattern })
    if ($cands.Count -eq 1) { return $cands[0] }
    return $null
}

function Get-WdWifiFast($Cfg, [string[]]$Names = @()) {
    $ni = Select-WdWifiInterface ([Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) $Cfg $Names
    if (-not $ni) { return $null }
    $ipp = $ni.GetIPProperties()
    $v4 = @($ipp.UnicastAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' })
    $src = $v4 | Where-Object { -not $_.Address.ToString().StartsWith('169.254.') } | Select-Object -First 1
    $gw = @($ipp.GatewayAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' -and $_.Address.ToString() -ne '0.0.0.0' }) | Select-Object -First 1
    [pscustomobject]@{
        Name       = $ni.Name
        Up         = ($ni.OperationalStatus -eq 'Up')
        Source     = if ($src) { $src.Address.ToString() } else { $null }
        Apipa      = [bool]($v4 | Where-Object { $_.Address.ToString().StartsWith('169.254.') })
        Gateway    = if ($gw) { $gw.Address.ToString() } else { $null }
        SpeedMbps  = [long]($ni.Speed / 1000000)
        AliasDrift = ($ni.Name -ne $Cfg.adapterAlias)
    }
}

# Returns the reply's round trip in ms, or -1. ping.exe's exit code is not trusted: a "Destination host
# unreachable" reply from the local stack also exits 0. Only a reply line with TTL= counts.
function Get-WdPingRtt([string]$Output) {
    $m = [regex]::Match($Output, 'time[=<](\d+)ms\s+TTL=', 'IgnoreCase')
    if ($m.Success) { return [int]$m.Groups[1].Value }
    if ($Output -match 'TTL=\d') { return 0 }
    return -1
}

function Test-WdPing([string]$Source, [string]$Target, [int]$TimeoutMs) {
    $ping = Join-Path $script:Sys32 'PING.EXE'
    $out = (& $ping -n 1 -w $TimeoutMs -S $Source $Target 2>&1) -join "`n"
    return (Get-WdPingRtt $out)
}

# Runs a console tool with a hard timeout; returns its stdout, or $null if it did not finish in time.
function Invoke-WdNative([string]$Exe, [string[]]$ArgList, [int]$TimeoutMs) {
    $psi = [Diagnostics.ProcessStartInfo]::new($Exe)
    foreach ($a in $ArgList) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($psi)
    try {
        $so = $p.StandardOutput.ReadToEndAsync()
        $se = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($TimeoutMs)) { try { $p.Kill($true) } catch { }; return $null }
        $p.WaitForExit()
        [void]$se.Result
        return $so.Result
    } finally { $p.Dispose() }
}

function Invoke-WdProbe($Cfg, $Fast) {
    if (-not $Fast) { return @{ Healthy = $false; Reason = 'interface-not-found' } }
    if (-not $Fast.Up) { return @{ Healthy = $false; Reason = 'interface-down' } }
    if (-not $Fast.Source) { return @{ Healthy = $false; Reason = $(if ($Fast.Apipa) { 'apipa-only' } else { 'no-ipv4' }) } }
    if ($Fast.Gateway) {
        for ($i = 0; $i -lt $Cfg.gatewayPings; $i++) {
            $rtt = Test-WdPing $Fast.Source $Fast.Gateway $Cfg.pingTimeoutMs
            if ($rtt -ge 0) { return @{ Healthy = $true; Reason = 'gateway'; RttMs = $rtt } }
        }
    }
    foreach ($t in $Cfg.fallbackTargets) {
        $rtt = Test-WdPing $Fast.Source $t $Cfg.pingTimeoutMs
        if ($rtt -ge 0) { return @{ Healthy = $true; Reason = 'fallback'; RttMs = $rtt; GatewaySilent = [bool]$Fast.Gateway } }
    }
    return @{ Healthy = $false; Reason = $(if ($Fast.Gateway) { 'no-reply' } else { 'no-gateway-no-reply' }) }
}

# Exactly one adapter, matched by exact name (the given names in order, then the configured alias), else the single
# non-virtual adapter whose description matches. Never a wildcard match, never more than one adapter.
function Get-WdAdapter($Cfg, [string[]]$Names = @()) {
    $all = @(Get-NetAdapter -ErrorAction SilentlyContinue)
    foreach ($n in @(@($Names) + $Cfg.adapterAlias)) {
        if ([string]::IsNullOrWhiteSpace($n)) { continue }
        $hit = @($all | Where-Object { $_.Name -eq $n })
        if ($hit.Count -eq 1) { return $hit[0] }
    }
    $c = @($all | Where-Object { $_.Virtual -ne $true -and $_.InterfaceDescription -match $Cfg.adapterDescriptionPattern -and
            ($_.NdisPhysicalMedium -eq 9 -or [string]$_.Status -eq 'Disabled') })
    if ($c.Count -eq 1) { return $c[0] }
    return $null
}

# Only allowlisted fields of the named adapter's block, each checked against a strict shape or a fixed list: never
# the network name, BSSID or MAC. The first value of a field wins: netsh prints State before SSID, so a network name
# containing a line break that imitates "State : ..." cannot replace it, and nothing free-form is ever kept.
function ConvertFrom-WdNetsh([string[]]$Lines, [string]$AdapterName) {
    $d = [ordered]@{}
    $inBlock = $false
    $states = 'connected|disconnected|connecting|associating|authenticating|discovering|disconnecting|ad hoc network formed|not ready'
    foreach ($l in $Lines) {
        if ($l -match '^\s*Name\s*:\s*(.+?)\s*$') { $inBlock = ($Matches[1] -eq $AdapterName); continue }
        if (-not $inBlock) { continue }
        if ($l -match "^\s*State\s*:\s*($states)\s*$") { if (-not $d.Contains('wlanState')) { $d.wlanState = $Matches[1].ToLowerInvariant() } }
        elseif ($l -match '^\s*Signal\s*:\s*(\d{1,3})%\s*$' -and [int]$Matches[1] -le 100) { if (-not $d.Contains('signalPct')) { $d.signalPct = [int]$Matches[1] } }
        elseif ($l -match '^\s*Band\s*:\s*(\d{1,2}(?:\.\d)? GHz)\s*$') { if (-not $d.Contains('band')) { $d.band = $Matches[1] } }
        elseif ($l -match '^\s*Radio type\s*:\s*(802\.11[a-z]{1,3})\s*$') { if (-not $d.Contains('radio')) { $d.radio = $Matches[1] } }
    }
    return $d
}

function Get-WdWlanInfo([string]$AdapterName) {
    try {
        $out = Invoke-WdNative (Join-Path $script:Sys32 'netsh.exe') @('wlan', 'show', 'interfaces') 5000
        if ($null -eq $out) { return [ordered]@{ wlanError = 'netsh-timeout' } }
        return (ConvertFrom-WdNetsh ($out -split "`r?`n") $AdapterName)
    } catch { return [ordered]@{ wlanError = 'netsh-failed' } }
}

# Diagnostics only feed the log. Each query is bounded, so a wedged driver cannot stall the run before the restart.
function Get-WdDiagnostics($Adapter, $Fast) {
    $d = Get-WdWlanInfo $Adapter.Name
    $d.adapterStatus = [string]$Adapter.Status
    $d.driver = [string]$Adapter.DriverVersionString
    $idx = [int]$Adapter.ifIndex
    try {
        $p = Get-CimInstance -Namespace root/StandardCimv2 -ClassName MSFT_NetConnectionProfile -Filter "InterfaceIndex=$idx" -OperationTimeoutSec 5 -ErrorAction Stop | Select-Object -First 1
        if ($p) {
            $d.ipv4Connectivity = @{ 0 = 'Disconnected'; 1 = 'NoTraffic'; 2 = 'Subnet'; 3 = 'LocalNetwork'; 4 = 'Internet' }[[int]$p.IPv4Connectivity]
            $d.category = @{ 0 = 'Public'; 1 = 'Private'; 2 = 'DomainAuthenticated' }[[int]$p.NetworkCategory]
        } else { $d.ipv4Connectivity = 'no-profile' }
    } catch { $d.ipv4Connectivity = 'query-failed' }
    if ($Fast -and $Fast.Gateway) {
        try {
            $n = Get-CimInstance -Namespace root/StandardCimv2 -ClassName MSFT_NetNeighbor -Filter "InterfaceIndex=$idx AND IPAddress='$($Fast.Gateway)'" -OperationTimeoutSec 5 -ErrorAction Stop | Select-Object -First 1
            $d.gatewayNeighbor = if ($n) { @{ 0 = 'Unreachable'; 1 = 'Incomplete'; 2 = 'Probe'; 3 = 'Delay'; 4 = 'Stale'; 5 = 'Reachable'; 6 = 'Permanent' }[[int]$n.State] } else { 'none' }
        } catch { $d.gatewayNeighbor = 'query-failed' }
    }
    $d.hasIpv4 = [bool]($Fast -and $Fast.Source)
    $d.apipa = [bool]($Fast -and $Fast.Apipa)
    $d.hasGateway = [bool]($Fast -and $Fast.Gateway)
    return $d
}

# The RZ616 stall is "associated-no-traffic": the card reports connected and nothing answers.
function Get-WdKind([hashtable]$Probe, $Diag) {
    if ($Probe.Healthy) { return 'healthy' }
    if ($Probe.Reason -eq 'simulated') { return 'simulated' }
    if ($Diag -and $Diag.adapterStatus -eq 'Disabled') { return 'adapter-disabled' }
    if ($Probe.Reason -eq 'interface-not-found' -and $Diag -and $Diag.adapterStatus -eq 'Up') { return 'probe-mismatch' }
    if ($Probe.Reason -eq 'interface-not-found') { return 'adapter-missing-or-disabled' }
    if ($Diag -and $Diag.wlanState -and $Diag.wlanState -ne 'connected') { return 'not-associated' }
    if ($Probe.Reason -in 'no-ipv4', 'apipa-only') { return 'associated-no-lease' }
    if ($Probe.Reason -eq 'interface-down') { return 'not-associated' }
    return 'associated-no-traffic'
}

function Test-WdOtherPathUp([string]$WifiName) {
    foreach ($a in @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $WifiName -and $_.Status -eq 'Up' })) {
        if (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue) { return $true }
    }
    return $false
}

# ---------------------------------------------------------------------------------------------------
# Decisions (pure functions over config, state and time; covered by Test-WifiWatchdog.ps1)
# ---------------------------------------------------------------------------------------------------

function Get-WdBackoffMinutes($Cfg, [long]$Level) {
    $b = @($Cfg.backoffMinutes)
    return [int]$b[[int][Math]::Min($Level, $b.Count - 1)]
}

function Get-WdRecentRecoveries($State, [long]$NowUnix) {
    @(@($State.recoveries) | Where-Object { $_ -gt ($NowUnix - 86400) })
}

function Get-WdRecentFailed($State, [long]$NowUnix) {
    @(@($State.failedRecoveries) | Where-Object { $_ -gt ($NowUnix - 86400) })
}

# The daily cap counts only recoveries that did not bring the link back. Restarts that work are never capped, so a
# link that relapses often is still fixed each time, at most once per spacing interval.
function Test-WdMayRecover($Cfg, $State, [long]$NowUnix, [double]$UptimeMinutes, [bool]$Forced) {
    if (-not $Forced -and $UptimeMinutes -lt $Cfg.bootGraceMinutes) { return @{ May = $false; Why = 'boot-grace' } }
    if ((Get-WdRecentFailed $State $NowUnix).Count -ge $Cfg.maxFailedRecoveriesPerDay) { return @{ May = $false; Why = 'daily-cap' } }
    if ($State.nextRecoveryAllowedUnix -gt 0 -and $NowUnix -lt $State.nextRecoveryAllowedUnix) {
        return @{ May = $false; Why = 'spacing'; NextAllowed = (ConvertTo-WdLocal $State.nextRecoveryAllowedUnix) }
    }
    return @{ May = $true; Why = 'ok' }
}

# A healthy check. Returns the events to log; mutates State. Writes nothing on a steady healthy link.
function Update-WdAfterHealthy($Cfg, $State, [long]$NowUnix) {
    $events = [System.Collections.Generic.List[object]]::new()
    $changed = $false
    if ($State.consecutiveFailures -gt 0 -or $State.unhealthySinceUnix -gt 0) {
        $since = $State.unhealthySinceUnix
        $restarts = if ($since -gt 0) { @(@($State.recoveries) | Where-Object { $_ -ge $since }).Count } else { 0 }
        # watchdog: a restart in this outage saw the link come back. after-restart: a restart in this outage did not
        # see it within verifySeconds and a later check did. itself: no restart in this outage.
        $by = if ($restarts -gt 0 -and $State.lastRecoveryOk -and $State.lastRecoveryUnix -ge $since) { 'watchdog' }
        elseif ($restarts -gt 0) { 'after-restart' } else { 'itself' }
        $events.Add(@{ Event = 'link-ok'; Data = [ordered]@{ downSeconds = $(if ($since -gt 0) { $NowUnix - $since } else { 0 }); failedChecks = $State.consecutiveFailures; restarts = $restarts; recoveredBy = $by } })
        $State.consecutiveFailures = 0
        $State.unhealthySinceUnix = 0
        $State.failedRecoveriesInRow = 0
        $State.healthySinceUnix = $NowUnix
        $State.lastKind = ''
        $changed = $true
    }
    if ($State.healthySinceUnix -le 0) { $State.healthySinceUnix = $NowUnix; $changed = $true }
    if ($State.backoffLevel -gt 0 -and ($NowUnix - $State.healthySinceUnix) -ge 60 * $Cfg.healthyResetMinutes) {
        $events.Add(@{ Event = 'backoff-reset'; Data = [ordered]@{ fromLevel = $State.backoffLevel } })
        $State.backoffLevel = 0
        $changed = $true
    }
    if ($State.disabledSinceUnix -gt 0 -or $State.lastQuietDecision) {
        $State.disabledSinceUnix = 0; $State.lastQuietDecision = ''; $changed = $true
    }
    return @{ Events = @($events); Changed = $changed }
}

function Update-WdAfterFailure($State, [long]$NowUnix) {
    $State.consecutiveFailures = [long]$State.consecutiveFailures + 1
    if ($State.unhealthySinceUnix -le 0) { $State.unhealthySinceUnix = $NowUnix }
    $State.healthySinceUnix = 0
}

# Recorded before the adapter is touched, as if the attempt fails, so a run killed mid-recovery (time limit, power,
# reboot) still counts toward spacing and the cap. Complete-WdRecoveryAttempt corrects it once the result is known.
function Register-WdRecoveryAttempt($Cfg, $State, [long]$NowUnix) {
    $State.recoveries = @(@(Get-WdRecentRecoveries $State $NowUnix) + $NowUnix)
    $State.failedRecoveries = @(@(Get-WdRecentFailed $State $NowUnix) + $NowUnix)
    $State.lastRecoveryUnix = $NowUnix
    $State.lastRecoveryOk = $false
    $State.backoffLevel = [Math]::Min([long]$State.backoffLevel + 1, 100)
    $State.failedRecoveriesInRow = [long]$State.failedRecoveriesInRow + 1
    $State.nextRecoveryAllowedUnix = $NowUnix + 60 * (Get-WdBackoffMinutes $Cfg $State.backoffLevel)
}

# Spacing counts from the end of the attempt. A recovery that worked resets the level, so the next one may follow
# after the first interval (backoffMinutes[0]); a dry run completes as not recovered.
function Complete-WdRecoveryAttempt($Cfg, $State, [bool]$Ok, [long]$EndUnix) {
    if ($Ok) {
        $State.lastRecoveryOk = $true
        $State.backoffLevel = 0
        $State.failedRecoveriesInRow = 0
        $last = $State.lastRecoveryUnix
        $State.failedRecoveries = @(@($State.failedRecoveries) | Where-Object { $_ -ne $last })
    }
    $State.nextRecoveryAllowedUnix = $EndUnix + 60 * (Get-WdBackoffMinutes $Cfg $State.backoffLevel)
}

function Test-WdShouldReboot($Cfg, $State, [long]$NowUnix, [double]$UptimeMinutes, [bool]$AdapterMissing = $false) {
    if ($Cfg.rebootAfterFailedRecoveries -le 0) { return $false }
    if (-not $AdapterMissing -and $State.failedRecoveriesInRow -lt $Cfg.rebootAfterFailedRecoveries) { return $false }
    if ($State.unhealthySinceUnix -le 0 -or ($NowUnix - $State.unhealthySinceUnix) -lt 60 * $Cfg.rebootMinUnhealthyMinutes) { return $false }
    if ($UptimeMinutes -lt 60) { return $false }
    if ($State.lastRebootUnix -gt 0 -and ($NowUnix - $State.lastRebootUnix) -lt 12 * 3600) { return $false }
    return $true
}

# ---------------------------------------------------------------------------------------------------
# Actions (SYSTEM only)
# ---------------------------------------------------------------------------------------------------

function Invoke-WdReboot([string]$Comment) { & (Join-Path $script:Sys32 'shutdown.exe') /r /t 120 /c $Comment | Out-Null }

# Opt-in (rebootAfterFailedRecoveries > 0): after that many failed recoveries in a row, or with the adapter gone from
# Windows, once the link has been down rebootMinUnhealthyMinutes. At most once in 12 h; a dry run only logs it.
function Invoke-WdRebootIfDue([hashtable]$Paths, $Cfg, $State, [long]$NowUnix, [double]$UptimeMinutes, [bool]$AdapterMissing) {
    if (-not (Test-WdShouldReboot $Cfg $State $NowUnix $UptimeMinutes $AdapterMissing)) { return $false }
    $data = [ordered]@{ why = $(if ($AdapterMissing) { 'adapter-missing' } else { 'failed-recoveries' }); failedRecoveriesInRow = $State.failedRecoveriesInRow; downMinutes = [Math]::Round(($NowUnix - $State.unhealthySinceUnix) / 60.0, 1) }
    $State.lastRebootUnix = $NowUnix
    Save-WdState $Paths.State $State
    if ($script:IsDry) { Write-WdLog $Paths 'would-reboot' $data; return $false }
    Write-WdLog $Paths 'reboot' $data
    Invoke-WdReboot $(if ($AdapterMissing) { 'WifiWatchdog: the Wi-Fi adapter is missing from Windows' } else { "WifiWatchdog: Wi-Fi did not recover after $($State.failedRecoveriesInRow) adapter restarts" })
    return $true
}

function Get-WdAdapterStatus([string]$Name) {
    $hit = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $Name })
    if ($hit.Count -eq 1) { return [string]$hit[0].Status }
    return 'missing'
}

# A status that shows the adapter enabled: anything but Disabled, Not Present, an empty status or not found.
function Test-WdEnabledStatus([string]$Status) { $Status -notin 'Disabled', 'Not Present', 'missing', '' }

# The adapter object, never a name pattern, goes to the cmdlet, so exactly this adapter is enabled.
function Enable-WdAdapter($Adapter, $Steps, $Clock) {
    for ($i = 1; $i -le 4; $i++) {
        try {
            Enable-NetAdapter -InputObject $Adapter -Confirm:$false -ErrorAction Stop
            $st = Get-WdAdapterStatus $Adapter.Name
            if (Test-WdEnabledStatus $st) { $Steps.Add("enabled@$([int]$Clock.Elapsed.TotalSeconds)s:$st"); return $true }
            $Steps.Add("enable-try$i-$st")
        } catch { $Steps.Add("enable-try$i-failed:" + (ConvertTo-WdScrubbed ($_.Exception.Message -replace '\s+', ' '))) }
        Start-Sleep -Seconds (2 * $i)
    }
    return $false
}

function Invoke-WdRestart($Cfg, $Adapter, [hashtable]$Paths, $State) {
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $steps = [System.Collections.Generic.List[string]]::new()
    $State.recoveryInProgress = [ordered]@{ startedUnix = (Get-WdNowUnix); action = 'disable-enable'; adapter = [string]$Adapter.Name }
    Save-WdState $Paths.State $State
    $enabled = $false
    try {
        Disable-NetAdapter -InputObject $Adapter -Confirm:$false -ErrorAction Stop
        $steps.Add("disabled@$([int]$clock.Elapsed.TotalSeconds)s")
        Start-Sleep -Seconds $Cfg.disableEnableGapSeconds
    } catch {
        $steps.Add('disable-failed:' + (ConvertTo-WdScrubbed ($_.Exception.Message -replace '\s+', ' ')))
    } finally {
        $enabled = Enable-WdAdapter $Adapter $steps $clock
    }
    $ok = $false
    $last = 'not-verified'
    if ($enabled) {
        $deadline = $clock.Elapsed.TotalSeconds + $Cfg.verifySeconds
        while ($clock.Elapsed.TotalSeconds -lt $deadline -and $script:RunClock.Elapsed.TotalSeconds -lt $script:RunBudgetSeconds) {
            Start-Sleep -Seconds 3
            $probe = Invoke-WdProbe $Cfg (Get-WdWifiFast $Cfg @([string]$Adapter.Name))
            $last = $probe.Reason
            if ($probe.Healthy) { $ok = $true; $steps.Add("healthy@$([int]$clock.Elapsed.TotalSeconds)s:$($probe.Reason)"); break }
        }
    }
    # The interrupted-recovery mark stays until a fresh look shows the adapter enabled: a run killed while verifying, or
    # an enable that did not take, leaves it for the next run, which enables the adapter or clears the mark.
    if ($ok -or (Test-WdEnabledStatus (Get-WdAdapterStatus $Adapter.Name))) { $State.recoveryInProgress = $null }
    return @{ Ok = $ok; Enabled = $enabled; Seconds = [Math]::Round($clock.Elapsed.TotalSeconds, 1); Steps = @($steps); LastProbe = $last }
}

# ---------------------------------------------------------------------------------------------------
# Status
# ---------------------------------------------------------------------------------------------------

function Format-WdTaskTime($Time) { if ($Time -and ([datetime]$Time).Year -gt 2000) { Format-WdTime $Time } else { '-' } }

function Show-WdStatus([hashtable]$Paths) {
    Write-Output "WIFI-WATCHDOG-STATUS $env:COMPUTERNAME v$script:WdVersion dataDir=$($Paths.Root)"
    $t = Get-ScheduledTask -TaskPath $script:TaskPath -TaskName $script:TaskName -ErrorAction SilentlyContinue
    if ($t) {
        $i = $t | Get-ScheduledTaskInfo
        Write-Output ("task {0}{1}: state={2} lastRun={3} lastResult=0x{4:X} nextRun={5}" -f $t.TaskPath, $t.TaskName, $t.State,
            (Format-WdTaskTime $i.LastRunTime), $i.LastTaskResult, (Format-WdTaskTime $i.NextRunTime))
    } else { Write-Output "task $($script:TaskPath)$($script:TaskName): not registered" }
    $g = Get-ScheduledTask -TaskPath $script:TaskPath -TaskName "$($script:TaskName)-TestGuard" -ErrorAction SilentlyContinue
    if ($g) { Write-Output "test guard task: registered, state=$($g.State)" }
    $a = Get-WdAdapter $script:Cfg
    if ($a) { Write-Output "adapter: alias=$($a.Name) status=$($a.Status) driver=$($a.DriverVersionString) desc=$($a.InterfaceDescription)" } else { Write-Output 'adapter: not found' }
    # state\ is Administrators and SYSTEM only; logs\ is readable by any signed-in account.
    $readable = $true
    try { [void][IO.Directory]::GetFiles((Split-Path $Paths.State -Parent)) }
    catch { if ($_.Exception -is [UnauthorizedAccessException] -or $_.Exception.InnerException -is [UnauthorizedAccessException]) { $readable = $false } }
    if (-not $readable) { Write-Output 'state: unreadable (Administrators only; run elevated to see it)' }
    elseif (Test-Path -LiteralPath $Paths.State) {
        $s = Read-WdState $Paths.State
        $now = Get-WdNowUnix
        Write-Output ("state: consecutiveFailures={0} unhealthySince={1} backoffLevel={2} recoveriesLast24h={3} failedLast24h={4} lastRecovery={5} lastRecoveryOk={6} nextRecoveryAllowed={7} recoveryInProgress={8}" -f `
                $s.consecutiveFailures, (ConvertTo-WdLocal $s.unhealthySinceUnix), $s.backoffLevel, (Get-WdRecentRecoveries $s $now).Count,
            (Get-WdRecentFailed $s $now).Count, (ConvertTo-WdLocal $s.lastRecoveryUnix), $s.lastRecoveryOk,
            (ConvertTo-WdLocal $s.nextRecoveryAllowedUnix), [bool]$s.recoveryInProgress)
    } else { Write-Output "state: none yet ($($Paths.State))" }
    # Unforced recoveries per day from the current and the rotated log: the measurement for a settings A/B test.
    $days = [ordered]@{}
    $cut = [DateTime]::Now.Date.AddDays(-13).ToString('yyyy-MM-dd', $script:Inv)
    foreach ($f in @(($Paths.Log -replace '\.jsonl$', '.1.jsonl'), $Paths.Log)) {
        if (-not (Test-Path -LiteralPath $f)) { continue }
        foreach ($l in (Read-WdLines $f)) {
            if ($l -notmatch '"event":"recovery-start"' -or $l -match '"forced":true') { continue }
            $m = [regex]::Match($l, '"local":"(\d{4}-\d{2}-\d{2})')
            if ($m.Success -and [string]::CompareOrdinal($m.Groups[1].Value, $cut) -ge 0) { $k = $m.Groups[1].Value; $days[$k] = 1 + [int]$days[$k] }
        }
    }
    Write-Output ('recoveries per day (unforced, last 14 days): ' + $(if ($days.Count) { ($days.Keys | ForEach-Object { "$_=$($days[$_])" }) -join ' ' } else { 'none' }))
    foreach ($log in @($Paths.Log, (Join-Path $Paths.Root 'logs\test-guard.jsonl'))) {
        if (Test-Path -LiteralPath $log) {
            Write-Output "--- last lines of $log"
            Read-WdLines $log | Select-Object -Last 15
        }
    }
    if (Test-Path -LiteralPath $Paths.Force) { Write-Output "force-recovery request pending: $($Paths.Force)" }
}

# ---------------------------------------------------------------------------------------------------
# One check
# ---------------------------------------------------------------------------------------------------

function Invoke-WdCheck([hashtable]$Paths, [string[]]$ConfigNotes, [bool]$ForcedDry, [bool]$IsSystem) {
    $cfg = $script:Cfg
    $now = Get-WdNowUnix
    $uptimeSec = Get-WdUptimeSeconds
    $uptimeMin = $uptimeSec / 60.0
    $state = Read-WdState $Paths.State
    $dirty = [bool]$state._corrupt

    # First run of this boot (or after install / state loss): one 'start' line. Failed checks counted before the boot
    # do not count toward this boot's threshold.
    $bootUnix = $now - $uptimeSec
    if ([Math]::Abs($bootUnix - $state.bootUnix) -gt 300) {
        $state.bootUnix = $bootUnix
        $state.consecutiveFailures = 0
        $dirty = $true
        Write-WdLog $Paths 'start' ([ordered]@{ isSystem = $IsSystem; forcedDryRun = $ForcedDry; uptimeMin = [Math]::Round($uptimeMin, 1); configNotes = $ConfigNotes; stateWasCorrupt = [bool]$state._corrupt })
    }
    if (Repair-WdStateClock $cfg $state $now) {
        $dirty = $true
        Write-WdLog $Paths 'clock-repaired' ([ordered]@{ nextAllowed = (ConvertTo-WdLocal $state.nextRecoveryAllowedUnix) })
    }

    # 1. A recovery that was interrupted (the run killed between disable and enable) is finished first. The adapter is
    # found by the name saved before the disable, so a changed alias cannot leave it disabled. While it is missing the
    # flag is kept and the adapter-missing line says so.
    if ($state.recoveryInProgress) {
        $saved = ''
        try { $saved = [string]$state.recoveryInProgress.adapter } catch { }
        $a = Get-WdAdapter $cfg @($saved, $cfg.adapterAlias, $state.lastAdapterName)
        if ($a -and [string]$a.Status -eq 'Disabled') {
            if ($script:IsDry) { Write-WdLog $Paths 'would-resume-interrupted-recovery' }
            else {
                $steps = [System.Collections.Generic.List[string]]::new()
                $ok = Enable-WdAdapter $a $steps ([Diagnostics.Stopwatch]::StartNew())
                # Logged every time it works; a failure is logged when it begins and then hourly.
                $loud = $ok -or $state.lastQuietDecision -ne 'resume-failed' -or ($now - $state.lastQuietLogUnix) -ge 3600
                if ($loud) { Write-WdLog $Paths 'resumed-interrupted-recovery' ([ordered]@{ enabled = $ok; steps = @($steps) }) }
                if ($ok) {
                    $state.recoveryInProgress = $null
                    $state.consecutiveFailures = 0
                    $state.lastQuietDecision = ''
                    Save-WdState $Paths.State $state
                    return 0
                }
                if ($loud) { $state.lastQuietDecision = 'resume-failed'; $state.lastQuietLogUnix = $now }
                Save-WdState $Paths.State $state
                return 2
            }
        } elseif ($a -and (Test-WdEnabledStatus ([string]$a.Status))) {
            # Cleared only once the adapter shows enabled: 'Not Present' or no status can be an enable that has not
            # taken yet, and the card may come back disabled, to be enabled here and not taken for someone else's.
            Write-WdLog $Paths 'interrupted-recovery-cleared' ([ordered]@{ adapterStatus = [string]$a.Status })
            $state.recoveryInProgress = $null
            $dirty = $true
        }
    }

    # 2. The owner's live test asks for one recovery by creating state\force-recovery.request (admin-only). It is
    # honoured only while the guard task armed with it is still due.
    $forced = $false
    if (Test-Path -LiteralPath $Paths.Force -PathType Leaf) {
        if ($script:IsDry) { Write-WdLog $Paths 'force-request-seen-ignored-in-dry-run' }
        else {
            $age = ([DateTime]::UtcNow - (Get-Item -LiteralPath $Paths.Force).LastWriteTimeUtc).TotalMinutes
            Remove-Item -LiteralPath $Paths.Force -Force -ErrorAction SilentlyContinue
            $ageData = [ordered]@{ ageMinutes = [Math]::Round($age, 1) }
            if ($age -ge -1 -and $age -le $cfg.forceRequestMaxAgeMinutes) { $forced = $true; Write-WdLog $Paths 'force-request' $ageData }
            else { Write-WdLog $Paths 'force-request-expired' $ageData }
        }
    }

    # 3. Probe.
    $fast = Get-WdWifiFast $cfg @($state.lastAdapterName)
    $probe = if ($SimulateFailure) { @{ Healthy = $false; Reason = 'simulated' } } else { Invoke-WdProbe $cfg $fast }

    if ($probe.Healthy) {
        if ($fast.Name -and [string]$fast.Name -ne $state.lastAdapterName) { $state.lastAdapterName = [string]$fast.Name; $dirty = $true }
        $h = Update-WdAfterHealthy $cfg $state $now
        foreach ($e in $h.Events) { Write-WdLog $Paths $e.Event $e.Data }
        if ($h.Changed) { $dirty = $true }
        if (($now - $state.lastHeartbeatUnix) -ge 60 * $cfg.heartbeatMinutes) {
            $hb = Get-WdWlanInfo $fast.Name
            $hb.via = $probe.Reason
            $hb.rttMs = $probe.RttMs
            $hb.linkMbps = $fast.SpeedMbps
            if ($fast.AliasDrift) { $hb.aliasDrift = $fast.Name }
            $hb.recoveriesLast24h = (Get-WdRecentRecoveries $state $now).Count
            $hb.failedLast24h = (Get-WdRecentFailed $state $now).Count
            $hb.backoffLevel = $state.backoffLevel
            Write-WdLog $Paths 'heartbeat' $hb
            $state.lastHeartbeatUnix = $now
            $dirty = $true
        }
        if (-not $forced) {
            if ($dirty) { Save-WdState $Paths.State $state }
            return 0
        }
    } else {
        Update-WdAfterFailure $state $now
        $dirty = $true
    }

    # 4. Unhealthy (or a forced test): diagnose, decide, and write ONE line for this check with the decision.
    $adapter = Get-WdAdapter $cfg @($cfg.adapterAlias, $state.lastAdapterName)
    if ($adapter -and [string]$adapter.Name -ne $state.lastAdapterName) { $state.lastAdapterName = [string]$adapter.Name }
    $diag = if ($adapter) { Get-WdDiagnostics $adapter $fast } else { [ordered]@{ adapterStatus = 'missing' } }
    $kind = Get-WdKind $probe $diag
    if (-not $probe.Healthy) {
        # An access-point outage shows as not-associated, and restarts made during it fail and raise the spacing. When
        # the card associates again and then stalls, that is a new episode: its first restart is not held back.
        if ($state.lastKind -eq 'not-associated' -and $kind -in 'associated-no-traffic', 'associated-no-lease' -and
            $state.backoffLevel -gt 0 -and ($now - $state.lastEpisodeResetUnix) -ge 1800) {
            Write-WdLog $Paths 'backoff-reset' ([ordered]@{ why = 'reassociated'; fromLevel = $state.backoffLevel })
            $state.backoffLevel = 0
            $state.nextRecoveryAllowedUnix = 0
            $state.lastEpisodeResetUnix = $now
        }
        $state.lastKind = $kind
    }
    $disabled = $adapter -and [string]$adapter.Status -eq 'Disabled'
    $otherPath = $false
    $may = $null
    $decision = if (-not $adapter) { 'adapter-missing' }
    elseif ($disabled) {
        $otherPath = Test-WdOtherPathUp $adapter.Name
        if (-not $cfg.reenableDisabledAdapter -or $otherPath) { 'disabled-respected' }
        else {
            if ($state.disabledSinceUnix -le 0) { $state.disabledSinceUnix = $now }
            if (($now - $state.disabledSinceUnix) -ge 60 * $cfg.disabledGraceMinutes) { 'enable-disabled-adapter' } else { 'disabled-waiting' }
        }
    }
    # Windows reports the adapter Up but the probe found no interface to test: the probe cannot judge this link, and a
    # restart would not change that. Held, never restarted (a restart here would repeat at every spacing interval).
    elseif ($probe.Reason -eq 'interface-not-found' -and [string]$adapter.Status -eq 'Up') { 'held:probe-mismatch' }
    elseif (-not $forced -and $state.consecutiveFailures -lt $cfg.failThreshold) { 'counting' }
    else {
        $may = Test-WdMayRecover $cfg $state $now $uptimeMin $forced
        if ($may.May) { 'restart-adapter' } else { "held:$($may.Why)" }
    }
    if (-not $disabled -and $state.disabledSinceUnix -gt 0) { $state.disabledSinceUnix = 0 }
    # While the adapter is missing or disabled, or the probe cannot find it, the failure count stays at zero, so a
    # restart needs failThreshold failed checks after that ends (an adapter just enabled needs some seconds to connect).
    if ($decision -in 'adapter-missing', 'disabled-respected', 'disabled-waiting', 'enable-disabled-adapter', 'held:probe-mismatch') { $state.consecutiveFailures = 0 }

    # Long holds (adapter missing, Wi-Fi disabled on purpose with another path up, the daily cap, a probe that cannot
    # find the adapter) log when they begin and then hourly, not every minute.
    $quiet = $decision -in 'adapter-missing', 'disabled-respected', 'held:daily-cap', 'held:probe-mismatch'
    $logIt = (-not $probe.Healthy) -and ((-not $quiet) -or $state.lastQuietDecision -ne $decision -or ($now - $state.lastQuietLogUnix) -ge 3600)
    if (-not $probe.Healthy) {
        if (-not $quiet) { $state.lastQuietDecision = '' }
        elseif ($logIt) { $state.lastQuietDecision = $decision; $state.lastQuietLogUnix = $now }
    }
    if ($logIt) {
        $logData = [ordered]@{
            consecutive = $state.consecutiveFailures
            threshold   = $cfg.failThreshold
            reason      = $probe.Reason
            kind        = $kind
            decision    = $decision
            downMinutes = [Math]::Round(($now - $state.unhealthySinceUnix) / 60.0, 1)
        }
        if ($may -and $may.NextAllowed) { $logData.nextAllowed = $may.NextAllowed }
        if ($disabled) { $logData.otherPathUp = $otherPath }
        if ($forced) { $logData.forced = $true }
        if ($state.recoveryInProgress) { $logData.interruptedRecovery = $true }
        foreach ($k in $diag.Keys) { $logData[$k] = $diag[$k] }
        Write-WdLog $Paths 'unhealthy' $logData
    } elseif ($forced -and $decision -ne 'restart-adapter') {
        Write-WdLog $Paths 'force-request-held' ([ordered]@{ decision = $decision })
    }

    switch -Wildcard ($decision) {
        'adapter-missing' {
            Save-WdState $Paths.State $state
            [void](Invoke-WdRebootIfDue $Paths $cfg $state $now $uptimeMin $true)
            return 2
        }
        'disabled-respected' { Save-WdState $Paths.State $state; return 0 }
        'disabled-waiting' { Save-WdState $Paths.State $state; return 0 }
        'enable-disabled-adapter' {
            $rc = 0
            if ($script:IsDry) { Write-WdLog $Paths 'would-enable-disabled-adapter' }
            else {
                $steps = [System.Collections.Generic.List[string]]::new()
                $ok = Enable-WdAdapter $adapter $steps ([Diagnostics.Stopwatch]::StartNew())
                Write-WdLog $Paths 'enabled-disabled-adapter' ([ordered]@{ enabled = $ok; disabledMinutes = [Math]::Round(($now - $state.disabledSinceUnix) / 60.0, 1); steps = @($steps) })
                if ($ok) { $state.disabledSinceUnix = 0 } else { $rc = 2 }
            }
            Save-WdState $Paths.State $state
            return $rc
        }
        'counting' { Save-WdState $Paths.State $state; return 0 }
        # A probe that cannot see the adapter judges nothing, so no outage clock runs through the hold: a good check
        # after it reports no outage, and reboot escalation counts only time the adapter was really missing.
        'held:probe-mismatch' { $state.unhealthySinceUnix = 0; Save-WdState $Paths.State $state; return 2 }
        'held:*' { Save-WdState $Paths.State $state; return $(if ($probe.Healthy) { 0 } else { 2 }) }
    }

    if ($script:IsDry) {
        Write-WdLog $Paths 'would-restart-adapter' ([ordered]@{ forced = $forced; kind = $kind; backoffLevel = $state.backoffLevel })
        Register-WdRecoveryAttempt $cfg $state $now
        Complete-WdRecoveryAttempt $cfg $state $false $now
        Save-WdState $Paths.State $state
        return 0
    }

    $startData = [ordered]@{ forced = $forced; kind = $kind; consecutive = $state.consecutiveFailures; backoffLevel = $state.backoffLevel
        recoveriesLast24h = (Get-WdRecentRecoveries $state $now).Count; failedLast24h = (Get-WdRecentFailed $state $now).Count }
    # Saved before the adapter is touched: a run killed from here on still counts toward spacing and the cap. Logged
    # once saved: a save that fails ends the run before any restart, and the log must not show one.
    Register-WdRecoveryAttempt $cfg $state $now
    Save-WdState $Paths.State $state
    Write-WdLog $Paths 'recovery-start' $startData
    $res = Invoke-WdRestart $cfg $adapter $Paths $state
    Complete-WdRecoveryAttempt $cfg $state $res.Ok (Get-WdNowUnix)
    Write-WdLog $Paths 'recovery-result' ([ordered]@{ ok = $res.Ok; enabled = $res.Enabled; seconds = $res.Seconds; lastProbe = $res.LastProbe; steps = $res.Steps; nextAllowed = (ConvertTo-WdLocal $state.nextRecoveryAllowedUnix); backoffLevel = $state.backoffLevel })
    if ($res.Ok) {
        $h = Update-WdAfterHealthy $cfg $state (Get-WdNowUnix)
        foreach ($e in $h.Events) { Write-WdLog $Paths $e.Event $e.Data }
        Save-WdState $Paths.State $state
        return 0
    }
    Save-WdState $Paths.State $state
    [void](Invoke-WdRebootIfDue $Paths $cfg $state $now $uptimeMin $false)
    return 2
}

# ---------------------------------------------------------------------------------------------------
# Entry
# ---------------------------------------------------------------------------------------------------

# The installed root when this copy is installed (bin\) and the caller may use it; otherwise a scratch folder.
function Get-WdRoot {
    if ($DataDir) { return $DataDir }
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $admin = ($id.User.Value -eq 'S-1-5-18') -or ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if ((Split-Path $PSScriptRoot -Leaf) -eq 'bin' -and ($admin -or $Status)) { return (Split-Path $PSScriptRoot -Parent) }
    return (Join-Path ([IO.Path]::GetTempPath()) 'WifiWatchdog-dryrun')
}

function Invoke-WdMain {
    $isSystem = ([Security.Principal.WindowsIdentity]::GetCurrent().User.Value -eq 'S-1-5-18')
    $root = Get-WdRoot
    $script:Root = $root
    $cfgPath = if ($ConfigPath) { $ConfigPath } else { Join-Path $PSScriptRoot 'config.json' }
    $r = Get-WdConfig $cfgPath
    $script:Cfg = $r.Config

    # -Status only reads, and never writes the log, even when it fails.
    if ($Status) {
        try { Show-WdStatus (Get-WdPaths $root ([bool]$DryRun)) | Out-Host; return 0 }
        catch { Write-Host ('status-error: ' + (ConvertTo-WdScrubbed ($_.Exception.Message -replace '\s+', ' '))); return 3 }
    }

    $forcedDry = (-not $DryRun) -and (-not $isSystem)
    $script:IsDry = [bool]$DryRun -or $forcedDry
    $paths = Get-WdPaths $root $script:IsDry
    if ($SimulateFailure -and -not $script:IsDry) { throw '-SimulateFailure needs -DryRun.' }
    if ($forcedDry) { Write-Host 'Not running as SYSTEM: forcing -DryRun (only the scheduled task may restart the adapter).' }
    $script:WdStateDeferred = $false
    if ($script:IsDry) { $rc = Invoke-WdCheck $paths $r.Notes $forcedDry $isSystem; Write-WdDeferredNote $paths; return $rc }

    # One run at a time. The lock file sits in the admin-only state folder, so no other account can hold it (a named
    # Global\ mutex can be created first by any signed-in user, which would stop every run).
    $stateDir = Split-Path $paths.State -Parent
    if (-not (Test-Path -LiteralPath $stateDir)) { New-Item -ItemType Directory -Path $stateDir -Force | Out-Null }
    $lock = $null
    try { $lock = [IO.File]::Open((Join-Path $stateDir 'run.lock'), [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None) }
    catch [IO.IOException] { Write-WdLog $paths 'busy'; return 2 }
    try { $rc = Invoke-WdCheck $paths $r.Notes $false $isSystem; Write-WdDeferredNote $paths; return $rc }
    finally { $lock.Dispose() }
}

# One line per run whose state save stayed in state.json.tmp (another process held state.json open).
function Write-WdDeferredNote([hashtable]$Paths) {
    if ($script:WdStateDeferred) { Write-WdLog $Paths 'state-save-deferred' ([ordered]@{ note = 'state.json was held open by another process; the newest state is in state.json.tmp' }) }
}

if ($MyInvocation.InvocationName -ne '.') {
    $code = 3
    try { $code = [int](Invoke-WdMain) }
    catch {
        $err = $_
        $msg = ConvertTo-WdScrubbed ($err.Exception.Message -replace '\s+', ' ')
        $logged = $false
        if (-not $Status) {
            try {
                if (-not $script:Cfg) { $script:Cfg = (Get-WdConfig $null).Config }
                $root = if ($script:Root) { $script:Root } else { Get-WdRoot }
                Write-WdLog (Get-WdPaths $root $script:IsDry) 'error' ([ordered]@{ message = $msg; at = [string]$err.InvocationInfo.ScriptLineNumber })
                $logged = $true
            } catch { }
        }
        if (-not $logged) { Write-Host "error: $msg" }
        $code = 3
    }
    exit $code
}
