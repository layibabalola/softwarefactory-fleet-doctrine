#Requires -Version 7.0
<#
.SYNOPSIS
    Offline tests for wifi-watchdog.ps1 and the installer's pure helpers. No Pester, no elevation, no adapter,
    no network: every function that touches the adapter, the network, the clock or a reboot is replaced by a
    recording stand-in.
    Run: pwsh -NoProfile -File Test-WifiWatchdog.ps1   (exit 0 = all pass)
#>
$ErrorActionPreference = 'Stop'
$script:Pass = 0; $script:Fail = 0
function Assert([bool]$Cond, [string]$Name) {
    if ($Cond) { $script:Pass++; Write-Output "PASS $Name" } else { $script:Fail++; Write-Output "FAIL $Name" }
}

. (Join-Path $PSScriptRoot 'wifi-watchdog.ps1')   # defines the functions; the main block does not run when dot-sourced
$ErrorActionPreference = 'Stop'
$SimulateFailure = $false
# The real adapter functions, kept for the unit tests below before the stand-ins replace them.
$script:RealGetWdAdapter = ${function:Get-WdAdapter}
$script:RealEnableWdAdapter = ${function:Enable-WdAdapter}
$script:RealInvokeWdRestart = ${function:Invoke-WdRestart}
$script:RealSaveWdState = ${function:Save-WdState}

# ---------- stand-ins ----------
$global:T = $null
$global:BadReturns = 0
function Reset-T([hashtable]$Over = @{}) {
    $global:T = @{
        Now = 1765000000; Uptime = 86400; Probe = @(); ProbeDefault = $true; AdapterStatus = 'Up'; AdapterPresent = $true
        AdapterName = 'Wi-Fi 2'; DescFallback = $true; WlanState = 'connected'; FastMissing = $false
        OtherPath = $false; RestartOk = $true; RestartThrows = $false; EnableOk = $true
        Restarts = 0; Enables = 0; EnabledNames = @(); Reboots = 0; DryRestartCalls = 0
    }
    foreach ($k in $Over.Keys) { $global:T[$k] = $Over[$k] }
}
function Get-WdNowUnix { [long]$global:T.Now }
function Get-WdUptimeSeconds { [long]$global:T.Uptime }
# FastMissing: .NET finds no interface to probe while Get-NetAdapter still shows the adapter.
function Get-WdWifiFast($Cfg, [string[]]$Names = @()) {
    if ($global:T.FastMissing -or -not $global:T.AdapterPresent -or $global:T.AdapterStatus -eq 'Disabled') { return $null }
    [pscustomobject]@{ Name = $global:T.AdapterName; Up = $true; Source = '192.0.2.10'; Apipa = $false; Gateway = '192.0.2.1'; SpeedMbps = 1201; AliasDrift = $false }
}
function Invoke-WdProbe($Cfg, $Fast) {
    $ok = $global:T.ProbeDefault
    if (@($global:T.Probe).Count -gt 0) { $ok = $global:T.Probe[0]; $global:T.Probe = @($global:T.Probe | Select-Object -Skip 1) }
    if (-not $Fast) { return @{ Healthy = $false; Reason = 'interface-not-found' } }
    if ($ok) { @{ Healthy = $true; Reason = 'gateway'; RttMs = 4 } } else { @{ Healthy = $false; Reason = 'no-reply' } }
}
# Found when one of the names asked for (or the alias) is the adapter's name, or by description unless DescFallback is off.
function Get-WdAdapter($Cfg, [string[]]$Names = @()) {
    if (-not $global:T.AdapterPresent) { return $null }
    $named = @(@($Names) + $Cfg.adapterAlias) -contains $global:T.AdapterName
    if (-not $named -and -not $global:T.DescFallback) { return $null }
    [pscustomobject]@{ Name = $global:T.AdapterName; Status = $global:T.AdapterStatus; ifIndex = 21; DriverVersionString = '3.7.0.1476'; InterfaceDescription = 'RZ616 Wi-Fi 6E 160MHz #2' }
}
function Get-WdWlanInfo([string]$AdapterName) { [ordered]@{ wlanState = $global:T.WlanState; signalPct = 90; band = '5 GHz' } }
function Get-WdDiagnostics($Adapter, $Fast) { $d = Get-WdWlanInfo 'x'; $d.adapterStatus = [string]$Adapter.Status; $d.driver = [string]$Adapter.DriverVersionString; $d.gatewayNeighbor = 'Unreachable'; $d }
function Test-WdOtherPathUp([string]$WifiName) { [bool]$global:T.OtherPath }
function Invoke-WdRestart($Cfg, $Adapter, [hashtable]$Paths, $State) {
    if ($script:IsDry) { $global:T.DryRestartCalls++ }
    $global:T.Restarts++
    if ($global:T.RestartThrows) { throw 'stand-in: run killed mid-restart' }
    @{ Ok = [bool]$global:T.RestartOk; Enabled = $true; Seconds = 11; Steps = @('stand-in'); LastProbe = 'gateway' }
}
function Enable-WdAdapter($Adapter, $Steps, $Clock) {
    $global:T.Enables++
    $global:T.EnabledNames += [string]$Adapter.Name
    if ($global:T.EnableOk) { $global:T.AdapterStatus = 'Up'; $Steps.Add('stand-in-enabled'); return $true }
    $Steps.Add('stand-in-enable-failed'); return $false
}
function Invoke-WdReboot([string]$Comment) { $global:T.Reboots++ }

$root = Join-Path ([IO.Path]::GetTempPath()) ('wdw-test-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$global:AllLogs = [System.Collections.Generic.List[string]]::new()
function Save-Logs { if (Test-Path $root) { Get-ChildItem $root -Recurse -Filter *.jsonl | ForEach-Object { $global:AllLogs.Add((Get-Content $_.FullName -Raw)) } } }
function New-Run([bool]$Dry = $false, [hashtable]$CfgOver = @{}) {
    Save-Logs
    if (Test-Path $root) { Remove-Item $root -Recurse -Force }
    New-Item -ItemType Directory -Path $root | Out-Null
    $script:IsDry = $Dry
    $c = (Get-WdConfig $null).Config
    foreach ($k in $CfgOver.Keys) { $c[$k] = $CfgOver[$k] }
    $script:Cfg = $c
    return (Get-WdPaths $root $Dry)
}
# One check, one minute later. A check must return exactly one [int]; anything else means stray pipeline output.
function Step([hashtable]$P, [int]$Minutes = 1) {
    $global:T.Now += 60 * $Minutes
    $global:T.Uptime += 60 * $Minutes
    $out = @(Invoke-WdCheck $P @() $false $true 6>$null)
    if ($out.Count -ne 1 -or $out[0] -isnot [int]) { $global:BadReturns++ }
    return $out[0]
}
function Get-Events([hashtable]$P) { if (Test-Path $P.Log) { @(Get-Content $P.Log | ForEach-Object { ($_ | ConvertFrom-Json).event }) } else { @() } }
function Get-Lines([hashtable]$P) { if (Test-Path $P.Log) { @(Get-Content $P.Log | ForEach-Object { $_ | ConvertFrom-Json }) } else { @() } }
function New-Interrupted([hashtable]$P, [string]$Name = 'Wi-Fi 2') {
    $s = New-WdState
    $s.recoveryInProgress = [ordered]@{ startedUnix = $global:T.Now; action = 'disable-enable'; adapter = $Name }
    Save-WdState $P.State $s
}

try {
    # ---- config ----
    $r = Get-WdConfig $null
    Assert ($r.Config.failThreshold -eq 3 -and $r.Config.backoffMinutes.Count -eq 4 -and $r.Config.maxFailedRecoveriesPerDay -eq 30) 'config: defaults without a file'
    Assert ((Get-WdConfig (Join-Path $PSScriptRoot 'config.json')).Notes.Count -eq 0) 'config: the shipped config.json has no unknown or invalid keys'
    $cf = Join-Path ([IO.Path]::GetTempPath()) "wdw-cfg-$PID.json"
    '{"_about":"x","failThreshold":0,"pingTimeoutMs":99999,"fallbackTargets":["10.1","0.0.0.0","::1","nonsense","1.1.1.1","8.8.8.8","9.9.9.9"],"adapterDescriptionPattern":"([","bogus":1,"backoffMinutes":[1,1000],"adapterAlias":"Wi-Fi*","reenableDisabledAdapter":"false","verifySeconds":900}' | Set-Content $cf
    $r = Get-WdConfig $cf
    Assert ($r.Config.failThreshold -eq 2) 'config: failThreshold clamped up to 2'
    Assert ($r.Config.pingTimeoutMs -eq 3000) 'config: pingTimeoutMs clamped down to 3000'
    Assert ($r.Config.verifySeconds -eq 180) 'config: verifySeconds clamped down to 180 (a run must end inside the task limit)'
    Assert (($r.Config.fallbackTargets -join ',') -eq '1.1.1.1,8.8.8.8') 'config: fallbackTargets keep dotted-quad IPv4 only, at most 2'
    Assert ($r.Config.adapterDescriptionPattern -eq 'RZ616|MediaTek|MT79') 'config: invalid regex falls back to default'
    Assert (($r.Notes -contains 'unknown-key:bogus') -and -not ($r.Notes -match '_about')) 'config: unknown key noted, _about ignored'
    Assert (($r.Config.backoffMinutes -join ',') -eq '5,720') 'config: backoff values clamped to 5..720'
    Assert ($r.Config.adapterAlias -eq 'Wi-Fi 2' -and ($r.Notes -contains 'adapterAlias-invalid')) 'config: a wildcard adapterAlias is refused (the cmdlets would act on every match)'
    Assert ($r.Config.reenableDisabledAdapter -eq $false) 'config: "false" written as a string reads as false'
    'not json' | Set-Content $cf
    Assert ((Get-WdConfig $cf).Notes -contains 'config-unreadable-defaults-used') 'config: unreadable file uses defaults'
    Remove-Item $cf -Force
    $c = (Get-WdConfig $null).Config
    Assert (((0..5 | ForEach-Object { Get-WdBackoffMinutes $c $_ }) -join ',') -eq '10,20,40,60,60,60') 'backoff: 10,20,40,60 then stays 60'

    # ---- parsers and scrubber ----
    Assert ((Get-WdPingRtt 'Reply from 192.0.2.1: bytes=32 time=4ms TTL=64') -eq 4) 'ping: reply time parsed'
    Assert ((Get-WdPingRtt 'Reply from 192.0.2.1: bytes=32 time<1ms TTL=64') -eq 1) 'ping: a sub-millisecond reply counts'
    Assert ((Get-WdPingRtt 'Reply from 192.0.2.10: Destination host unreachable.') -eq -1) 'ping: a local "unreachable" reply is not a reply'
    Assert ((Get-WdPingRtt 'Request timed out.') -eq -1) 'ping: a timeout is not a reply'
    $netsh = @(
        'There are 2 interfaces on the system:', '',
        '    Name                   : Wi-Fi',
        '    Description            : Intel(R) Wi-Fi 6 AX201 160MHz',
        '    Physical address       : aa:bb:cc:dd:ee:01',
        '    State                  : disconnected', '',
        '    Name                   : Wi-Fi 2',
        '    Description            : RZ616 Wi-Fi 6E 160MHz',
        '    Physical address       : aa:bb:cc:dd:ee:02',
        '    State                  : connected',
        '    SSID                   : HomeNet',
        '    State                  : disconnected',
        '    State                  : HomeNet Secret',
        '    AP BSSID               : aa:bb:cc:dd:ee:03',
        '    Band                   : 5 GHz',
        '    Radio type             : 802.11ax',
        '    Signal                 : 91%',
        '    Profile                : HomeNet')
    $n = ConvertFrom-WdNetsh $netsh 'Wi-Fi 2'
    Assert ($n.wlanState -eq 'connected' -and $n.band -eq '5 GHz' -and $n.radio -eq '802.11ax' -and $n.signalPct -eq 91) 'netsh: the named interface''s fields; a name imitating a later State line cannot replace it'
    Assert (-not (($n | ConvertTo-Json -Compress) -match 'HomeNet|Secret|aa:bb')) 'netsh: no network name, BSSID or MAC is kept'
    Assert ((ConvertFrom-WdNetsh $netsh 'Wi-Fi').wlanState -eq 'disconnected') 'netsh: another interface''s block is read on its own'
    $sc = ConvertTo-WdScrubbed 'gw 192.168.1.1 and 10.0.0.255, mac AA-BB-CC-DD-EE-FF, v6 fe80::1c2d:3e4f:5a6b:7c8d%12 and 2001:db8:0:0:1:0:0:1; at 2026-12-05T10:00:00 driver 3.7.0.1476'
    Assert (-not ($sc -match '192\.168|10\.0\.0|AA-BB|fe80|2001:db8')) 'scrubber: IPv4, IPv6 and MAC addresses removed'
    Assert ($sc -match '2026-12-05T10:00:00' -and $sc -match '3\.7\.0\.1476') 'scrubber: times and driver versions kept'
    $sc = ConvertTo-WdScrubbed 'no reply from 192.168.1.1. Next try at 10.0.0.2, then 172.16.0.9; version 1.2.3.4.5 kept'
    Assert (-not ($sc -match '192\.168|10\.0\.0\.2|172\.16') -and $sc -match '1\.2\.3\.4\.5') 'scrubber: an address that ends a sentence is removed; a five-part version is not an address'
    $sc = ConvertTo-WdScrubbed 'MAC:AA-BB-CC-DD-EE-FF x-11-22-33-44-55-66 aa-bb-cc-dd-ee-0f-0000 from 192.168.001.010; build 10.0.19045.5131 on 2026-12-05'
    Assert (-not ($sc -match 'AA-BB|11-22|aa-bb|192\.168|001\.010') -and $sc -match '10\.0\.19045\.5131' -and $sc -match '2026-12-05' -and $sc -match '^MAC:<mac> x-<mac> <mac>-0000') "scrubber: dash MACs next to a colon or a dash and zero-padded IPv4 are removed; a build number and a date are kept ($sc)"

    # ---- the probe's interface choice: what .NET lists on the minis (a ghost under the old name, 5 filter interfaces) ----
    function New-Ni([string]$Name, [string]$Desc, [string]$Type = 'Wireless80211', [string]$Status = 'Up', [bool]$Ip4 = $true, [switch]$NoSupports) {
        $o = [pscustomobject]@{ Name = $Name; Description = $Desc; NetworkInterfaceType = $Type; OperationalStatus = $Status; Ip4 = $Ip4 }
        if (-not $NoSupports) { $o | Add-Member -MemberType ScriptMethod -Name Supports -Value { param($c) $this.Ip4 } }
        $o
    }
    $card = 'MediaTek Wi-Fi 6E MT7922 (RZ616) 160MHz Wireless LAN Card'
    $nis = @(
        (New-Ni 'Wi-Fi' $card -Status 'NotPresent')
        (New-Ni 'Wi-Fi 2' $card)
        @('WFP Native MAC Layer LightWeight Filter', 'QoS Packet Scheduler', 'WFP 802.3 MAC Layer LightWeight Filter', 'Virtual WiFi Filter Driver', 'Native WiFi Filter Driver') |
            ForEach-Object { New-Ni "Wi-Fi 2-$_-0000" "$card-$_-0000" -Ip4 $false }
        (New-Ni 'Ethernet' 'Realtek PCIe 2.5GbE Family Controller' -Type 'Ethernet' -Status 'Down')
        (New-Ni 'Loopback Pseudo-Interface 1' 'Software Loopback Interface 1' -Type 'Loopback'))
    $cs = (Get-WdConfig $null).Config
    Assert ((Select-WdWifiInterface $nis $cs).Name -eq 'Wi-Fi 2') 'probe: the configured name, exactly'
    $cs.adapterAlias = 'Wi-Fi'
    Assert ((Select-WdWifiInterface $nis $cs).Name -eq 'Wi-Fi 2') 'probe: the NotPresent ghost under the old name is skipped; the single card, not its filter interfaces, is found'
    $cs.adapterAlias = 'Wi-Fi 3'
    Assert ((Select-WdWifiInterface $nis $cs).Name -eq 'Wi-Fi 2') 'probe: a renamed card is found by its description; the 5 filter interfaces do not count as cards'
    Assert ((Select-WdWifiInterface $nis $cs @('', 'Wi-Fi 2')).Name -eq 'Wi-Fi 2') 'probe: the last name seen is tried after the configured one'
    Assert ($null -eq (Select-WdWifiInterface ($nis + (New-Ni 'Wi-Fi 4' $card)) $cs)) 'probe: two cards that match give none, never one at random'
    Assert ($null -eq (Select-WdWifiInterface @((New-Ni 'Wi-Fi 2' $card -NoSupports)) $cs)) 'probe: an interface that cannot say it carries IPv4 is skipped'
    Assert ((Test-WdEnabledStatus 'Up') -and (Test-WdEnabledStatus 'Disconnected') -and -not (Test-WdEnabledStatus 'Disabled') -and -not (Test-WdEnabledStatus 'Not Present') -and
        -not (Test-WdEnabledStatus '') -and -not (Test-WdEnabledStatus 'missing')) 'enable: only a status that shows the adapter enabled counts as enabled'

    # ---- state file: saved through a flushed temporary file and one rename; a power-cut leftover reads as corrupt ----
    $sd = Join-Path ([IO.Path]::GetTempPath()) ('wdw-state-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    try {
        $sp = Join-Path $sd 'state\state.json'
        $s0 = New-WdState; $s0.consecutiveFailures = 2; $s0['_corrupt'] = $true
        Save-WdState $sp $s0
        $r0 = Read-WdState $sp
        Assert ($r0.consecutiveFailures -eq 2 -and -not $r0._corrupt -and -not (Test-Path "$sp.tmp") -and -not ([IO.File]::ReadAllText($sp)).Contains('_corrupt')) 'state: saved and read back; no temporary file left; internal keys not written'
        [IO.File]::WriteAllBytes($sp, [byte[]]::new(300))
        $r1 = Read-WdState $sp
        Assert ($r1._corrupt -and $r1.consecutiveFailures -eq 0) 'state: a file of NUL bytes (power cut) reads as corrupt, with defaults'
        $s0.consecutiveFailures = 4; Save-WdState "$sp.x" $s0; Move-Item "$sp.x" "$sp.tmp" -Force
        $r2 = Read-WdState $sp
        Assert (-not $r2._corrupt -and $r2.consecutiveFailures -eq 4) 'state: a complete .tmp (a save cut off before its rename) is read first, as the newest save'
        [IO.File]::WriteAllText($sp, '')
        Remove-Item "$sp.tmp" -Force
        Assert ((Read-WdState $sp)._corrupt) 'state: an empty file reads as corrupt'
        $s0.consecutiveFailures = 1; Save-WdState $sp $s0
        [IO.File]::WriteAllText("$sp.tmp", '{"consecutiveFai')
        Assert ((Read-WdState $sp).consecutiveFailures -eq 1) 'state: a .tmp cut off while it was written is ignored; state.json is read'
        Remove-Item "$sp.tmp" -Force
        # Windows refuses the rename while any other process holds state.json open: the save stays in .tmp and is read.
        $hold = [IO.File]::Open($sp, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite, Delete')
        try {
            $script:WdStateDeferred = $false
            $s0.consecutiveFailures = 7; $threw = $false
            try { Save-WdState $sp $s0 } catch { $threw = $true }
            $rh = Read-WdState $sp
        } finally { $hold.Dispose() }
        $deferred = $script:WdStateDeferred
        $tmpLeft = Test-Path "$sp.tmp"
        $s0.consecutiveFailures = 8; Save-WdState $sp $s0
        Assert (-not $threw -and $deferred -and $tmpLeft -and $rh.consecutiveFailures -eq 7 -and -not (Test-Path "$sp.tmp") -and (Read-WdState $sp).consecutiveFailures -eq 8) 'state: a rename refused because state.json is held open stays in .tmp, is read from there, and the next save renames it'
        Assert (-not (Select-String -LiteralPath (Join-Path $PSScriptRoot 'wifi-watchdog.ps1'), (Join-Path $PSScriptRoot 'Install-WifiWatchdog.ps1') -Pattern '\bMove-Item\b' -Quiet)) 'static: the watchdog and the installer replace files by an atomic rename, never Move-Item (delete, then rename)'
    } finally { Remove-Item $sd -Recurse -Force -ErrorAction SilentlyContinue }

    # ---- the real adapter functions against stand-in NetAdapter cmdlets ----
    & {
        $global:T = @{ EnableCalls = [System.Collections.Generic.List[object]]::new() }
        $global:T.NetAdapters = @(
            [pscustomobject]@{ Name = 'Wi-Fi 2'; Status = 'Disabled'; Virtual = $false; InterfaceDescription = 'RZ616 Wi-Fi 6E 160MHz'; NdisPhysicalMedium = 9 }
            [pscustomobject]@{ Name = 'Wi-Fi 20'; Status = 'Up'; Virtual = $false; InterfaceDescription = 'Intel(R) Wi-Fi 6 AX201'; NdisPhysicalMedium = 9 }
            [pscustomobject]@{ Name = 'Ethernet'; Status = 'Up'; Virtual = $false; InterfaceDescription = 'Realtek PCIe 2.5GbE'; NdisPhysicalMedium = 14 })
        function Get-NetAdapter { [CmdletBinding()] param([switch]$Physical) $global:T.NetAdapters }
        function Enable-NetAdapter { [CmdletBinding()] param($InputObject, [string]$Name, [switch]$Confirm)
            $global:T.EnableCalls.Add(@{ Input = $InputObject; Name = $Name }); if ($InputObject) { $InputObject.Status = 'Up' } }
        $ca = (Get-WdConfig $null).Config
        Assert ((& $script:RealGetWdAdapter $ca).Name -eq 'Wi-Fi 2') 'adapter: exact alias match, not the wildcard-like "Wi-Fi 20"'
        $ca.adapterAlias = 'Wi-Fi'
        Assert ((& $script:RealGetWdAdapter $ca).Name -eq 'Wi-Fi 2') 'adapter: no exact name, so the single description match'
        Assert ((& $script:RealGetWdAdapter $ca @('Wi-Fi 20')).Name -eq 'Wi-Fi 20') 'adapter: names asked for come first'
        $steps = [System.Collections.Generic.List[string]]::new()
        $ok = & $script:RealEnableWdAdapter $global:T.NetAdapters[0] $steps ([Diagnostics.Stopwatch]::StartNew())
        Assert ($ok -and $global:T.EnableCalls.Count -eq 1 -and $global:T.EnableCalls[0].Input.Name -eq 'Wi-Fi 2' -and -not $global:T.EnableCalls[0].Name) 'enable: by the adapter object, never by a name pattern'
        $global:T.NetAdapters += [pscustomobject]@{ Name = 'Wi-Fi 3'; Status = 'Up'; Virtual = $false; InterfaceDescription = 'MediaTek Wi-Fi 6E MT7922'; NdisPhysicalMedium = 9 }
        Assert ($null -eq (& $script:RealGetWdAdapter $ca)) 'adapter: two description matches give none, never both'
    }

    # ---- the real restart: the interrupted-recovery mark stays until the adapter is seen enabled ----
    & {
        # A function statement shadows the stand-in in this block only (assigning ${function:...} would replace it
        # in the script scope, for every later test).
        function Enable-WdAdapter($Adapter, $Steps, $Clock) { & $script:RealEnableWdAdapter $Adapter $Steps $Clock }
        $script:RunClock = [Diagnostics.Stopwatch]::StartNew()
        function Start-Sleep { param($Seconds, $Milliseconds) }
        function Disable-NetAdapter { [CmdletBinding()] param($InputObject, [switch]$Confirm) $global:R.Status = 'Disabled' }
        function Enable-NetAdapter { [CmdletBinding()] param($InputObject, [switch]$Confirm) $global:R.Status = $global:R.AfterEnable }
        function Get-NetAdapter { [CmdletBinding()] param([switch]$Physical) [pscustomobject]@{ Name = 'Wi-Fi 2'; Status = $global:R.Status } }
        function Get-WdWifiFast { [pscustomobject]@{ Name = 'Wi-Fi 2'; Up = $true; Source = 'x'; Gateway = 'y' } }
        function Invoke-WdProbe { @{ Healthy = [bool]$global:R.Healthy; Reason = $(if ($global:R.Healthy) { 'gateway' } else { 'no-reply' }) } }
        $rp = @{ State = Join-Path ([IO.Path]::GetTempPath()) ('wdw-restart-' + [Guid]::NewGuid().ToString('N').Substring(0, 8) + '\state.json') }
        $rc = (Get-WdConfig $null).Config
        $ad = [pscustomobject]@{ Name = 'Wi-Fi 2'; Status = 'Up' }
        try {
            foreach ($case in @(
                    @{ AfterEnable = 'Up'; Healthy = $true; Verify = 30; Ok = $true; Kept = $false; Name = 'restart: verified, the mark is cleared' }
                    @{ AfterEnable = 'Up'; Healthy = $false; Verify = 0; Ok = $false; Kept = $false; Name = 'restart: enabled but not verified, the mark is cleared (the adapter is seen enabled)' }
                    @{ AfterEnable = 'Disabled'; Healthy = $false; Verify = 30; Ok = $false; Kept = $true; Name = 'restart: an enable that did not take keeps the mark for the next run' }
                    @{ AfterEnable = 'Not Present'; Healthy = $false; Verify = 30; Ok = $false; Kept = $true; Name = 'restart: "Not Present" after the enable is not enabled; the mark is kept' })) {
                $global:R = @{ Status = 'Up'; AfterEnable = $case.AfterEnable; Healthy = $case.Healthy }
                $rc.verifySeconds = $case.Verify
                $st = New-WdState
                $res = & $script:RealInvokeWdRestart $rc $ad $rp $st
                $onDisk = (Read-WdState $rp.State).recoveryInProgress
                Assert ($res.Ok -eq $case.Ok -and ([bool]$st.recoveryInProgress -eq $case.Kept) -and $onDisk) "$($case.Name) (saved before the disable: $([bool]$onDisk))"
            }
        } finally { Remove-Item (Split-Path $rp.State) -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $bad = @(Select-String -Path (Join-Path $PSScriptRoot '*.ps1') -Pattern '(Enable|Disable|Restart)-NetAdapter\s+-Name' | Where-Object { $_.Path -notlike '*Test-WifiWatchdog.ps1' })
    Assert ($bad.Count -eq 0) "static: no script passes a name (a wildcard pattern) to a NetAdapter cmdlet $(@($bad | ForEach-Object { "$(Split-Path $_.Path -Leaf):$($_.LineNumber)" }) -join ' ')"

    # ---- A. steady healthy link: no action, writes only start + heartbeat ----
    Reset-T; $P = New-Run
    $codes = 1..10 | ForEach-Object { Step $P }
    Assert (($codes | Where-Object { $_ -ne 0 }).Count -eq 0) 'healthy: every run exits 0'
    Assert ($global:T.Restarts -eq 0 -and $global:T.Enables -eq 0) 'healthy: no adapter action'
    Assert (((Get-Events $P) -join ',') -eq 'start,heartbeat') 'healthy: only start and one heartbeat logged in 10 min'
    $w1 = (Get-Item $P.State).LastWriteTimeUtc; Start-Sleep -Milliseconds 30; [void](Step $P)
    Assert ((Get-Item $P.State).LastWriteTimeUtc -eq $w1) 'healthy: state file not rewritten on a steady healthy check'
    # Raw text: ConvertFrom-Json would turn the time strings into DateTime values.
    $hbRaw = @(Get-Content $P.Log | Where-Object { $_ -match '"event":"heartbeat"' })[0]
    Assert ($hbRaw -match '"failedLast24h":0' -and $hbRaw -match '"t":"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z"' -and $hbRaw -match '"local":"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}"') 'healthy: heartbeat carries failedLast24h; times are invariant ISO'

    # ---- B. stall recovered by the first restart ----
    Reset-T @{ Probe = @($false, $false, $false); RestartOk = $true }; $P = New-Run
    $c1 = Step $P; $c2 = Step $P
    Assert ($global:T.Restarts -eq 0 -and $c1 -eq 0 -and $c2 -eq 0) 'stall: counting below threshold, exit 0'
    $c3 = Step $P
    Assert ($global:T.Restarts -eq 1 -and $c3 -eq 0) 'stall: restart at the 3rd failed check, exit 0 when it worked'
    $ev = Get-Events $P
    Assert (($ev -contains 'recovery-start') -and ($ev -contains 'recovery-result') -and ($ev -contains 'link-ok')) 'stall: recovery-start, recovery-result, link-ok logged'
    $lk = Get-Lines $P | Where-Object event -eq 'link-ok' | Select-Object -Last 1
    Assert ($lk.recoveredBy -eq 'watchdog' -and $lk.downSeconds -eq 120) 'stall: link-ok says watchdog, down 120 s'
    $s = Read-WdState $P.State
    Assert ($s.consecutiveFailures -eq 0 -and $s.backoffLevel -eq 0 -and $s.nextRecoveryAllowedUnix -eq $global:T.Now + 600 -and $s.lastRecoveryOk) 'stall: counters reset, next recovery allowed 10 min after the restart'
    Assert (@($s.recoveries).Count -eq 1 -and @($s.failedRecoveries).Count -eq 0) 'stall: a restart that worked is not counted as failed'
    Assert ($lk.restarts -eq 1) 'stall: link-ok counts 1 restart in the outage'
    $un = Get-Lines $P | Where-Object event -eq 'unhealthy'
    Assert ((($un | ForEach-Object decision) -join ',') -eq 'counting,counting,restart-adapter') 'stall: one unhealthy line per failed check, with its decision'

    # ---- C. stall that restarts do not fix: spacing 20, 40, 60, 60 ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false }; $P = New-Run
    $times = @(); $prev = 0
    for ($m = 1; $m -le 260; $m++) { $code = Step $P; if ($global:T.Restarts -ne $prev) { $times += $m; $prev = $global:T.Restarts } }
    $gaps = @(); for ($i = 1; $i -lt $times.Count; $i++) { $gaps += $times[$i] - $times[$i - 1] }
    Assert ($times[0] -eq 3) 'persistent: first restart at minute 3'
    Assert ((($gaps | Select-Object -First 4) -join ',') -eq '20,40,60,60') "persistent: gaps between restarts 20,40,60,60 (got $($gaps -join ','))"
    Assert ($code -eq 2) 'persistent: held runs exit 2'
    Assert ($global:T.Reboots -eq 0) 'persistent: no reboot while rebootAfterFailedRecoveries is 0'
    $held = @(Get-Lines $P | Where-Object { $_.event -eq 'unhealthy' -and $_.decision -eq 'held:spacing' })
    Assert ($held.Count -gt 100 -and $held[0].nextAllowed) 'persistent: held minutes logged with nextAllowed'

    # ---- D. daily cap on failed recoveries ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false }; $P = New-Run -CfgOver @{ maxFailedRecoveriesPerDay = 2; backoffMinutes = @(5) }
    for ($m = 1; $m -le 60; $m++) { [void](Step $P) }
    Assert ($global:T.Restarts -eq 2) 'daily cap: stops after maxFailedRecoveriesPerDay failed recoveries'
    $capLines = @(Get-Lines $P | Where-Object { $_.decision -eq 'held:daily-cap' })
    Assert ($capLines.Count -eq 1) "daily cap: logged when the hold begins, then not again within the hour (got $($capLines.Count) in ~50 min)"
    $global:T.Now += 86400; $global:T.Uptime += 86400; [void](Step $P)
    Assert ($global:T.Restarts -eq 3) 'daily cap: acts again once the 24 h window rolls'

    # ---- R. a link that relapses after every working restart is fixed every time: restarts that work are not capped ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $true }; $P = New-Run
    for ($m = 1; $m -le 600; $m++) { [void](Step $P) }
    $capped = @(Get-Lines $P | Where-Object { $_.decision -eq 'held:daily-cap' })
    Assert ($global:T.Restarts -ge 55 -and $capped.Count -eq 0) "relapse: working restarts are never capped (got $($global:T.Restarts) in 10 h)"

    # ---- S. the attempt is recorded before the adapter is touched ----
    Reset-T @{ ProbeDefault = $false; RestartThrows = $true }; $P = New-Run
    [void](Step $P); [void](Step $P)
    $threw = $false; try { [void](Step $P) } catch { $threw = $true }
    $s = Read-WdState $P.State
    Assert ($threw -and @($s.recoveries).Count -eq 1 -and @($s.failedRecoveries).Count -eq 1 -and $s.backoffLevel -eq 1 -and $s.nextRecoveryAllowedUnix -gt $global:T.Now) 'pre-record: a run killed mid-restart has already counted the attempt'
    $global:T.RestartThrows = $false
    [void](Step $P)
    $last = Get-Lines $P | Where-Object event -eq 'unhealthy' | Select-Object -Last 1
    Assert ($global:T.Restarts -eq 1 -and $last.decision -eq 'held:spacing') 'pre-record: the next check is held by spacing'

    # ---- E. boot grace ----
    Reset-T @{ ProbeDefault = $false; Uptime = 0 }; $P = New-Run
    for ($m = 1; $m -le 4; $m++) { [void](Step $P) }
    Assert ($global:T.Restarts -eq 0 -and ((Get-Lines $P | Where-Object decision -eq 'held:boot-grace').Count -ge 1)) 'boot grace: no restart in the first 5 min after boot'
    [void](Step $P); [void](Step $P)
    Assert ($global:T.Restarts -eq 1) 'boot grace: restarts once uptime passes 5 min'

    # ---- X. failed checks from before a reboot do not count ----
    Reset-T @{ ProbeDefault = $false }; $P = New-Run -CfgOver @{ bootGraceMinutes = 0 }
    [void](Step $P); [void](Step $P)
    $global:T.Uptime = 0
    [void](Step $P)
    Assert ($global:T.Restarts -eq 0 -and (Read-WdState $P.State).consecutiveFailures -eq 1) 'boot: the count starts again after a reboot'
    [void](Step $P); [void](Step $P)
    Assert ($global:T.Restarts -eq 1) 'boot: restart at the 3rd failed check of the new boot'

    # ---- W. a clock that jumps back does not hold recoveries for the size of the jump ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false }; $P = New-Run
    1..3 | ForEach-Object { [void](Step $P) }
    $global:T.Now -= 86400
    $k = 0; while ($global:T.Restarts -lt 2 -and $k -lt 61) { [void](Step $P); $k++ }
    Assert ($global:T.Restarts -eq 2 -and ((Get-Events $P) -contains 'clock-repaired')) "clock: back 24 h, the next restart comes within the longest spacing (after $k checks)"

    # ---- F. interrupted recovery is finished on the next run ----
    Reset-T @{ AdapterStatus = 'Disabled' }; $P = New-Run
    New-Interrupted $P
    $code = Step $P
    Assert ($code -eq 0 -and $global:T.Enables -eq 1 -and ((Get-Events $P) -contains 'resumed-interrupted-recovery')) 'interrupted: adapter re-enabled on the next run, exit 0'
    Assert (-not (Read-WdState $P.State).recoveryInProgress) 'interrupted: recoveryInProgress cleared'

    # ---- T. ... found by the name saved before the disable, whatever the alias says ----
    Reset-T @{ AdapterName = 'Wi-Fi 3'; AdapterStatus = 'Disabled'; DescFallback = $false }; $P = New-Run
    New-Interrupted $P 'Wi-Fi 3'
    $code = Step $P
    Assert ($code -eq 0 -and ($global:T.EnabledNames -join ',') -eq 'Wi-Fi 3' -and -not (Read-WdState $P.State).recoveryInProgress) 'interrupted: the saved adapter name is used when the alias no longer matches'
    Reset-T @{ AdapterName = 'Wi-Fi 3'; AdapterStatus = 'Disabled'; DescFallback = $false }; $P = New-Run
    $s = New-WdState; $s.lastAdapterName = 'Wi-Fi 3'; $s.recoveryInProgress = [ordered]@{ startedUnix = $global:T.Now; action = 'disable-enable' }; Save-WdState $P.State $s
    [void](Step $P)
    Assert (($global:T.EnabledNames -join ',') -eq 'Wi-Fi 3') 'interrupted: with no saved name, the last adapter name seen is used'

    # ---- U. ... kept while the adapter is missing ----
    Reset-T @{ AdapterPresent = $false }; $P = New-Run
    New-Interrupted $P
    $code = Step $P
    $un = Get-Lines $P | Where-Object event -eq 'unhealthy' | Select-Object -Last 1
    Assert ($code -eq 2 -and (Read-WdState $P.State).recoveryInProgress -and $un.interruptedRecovery -eq $true) 'interrupted: the flag is kept while the adapter is missing, and logged'
    $global:T.AdapterPresent = $true; $global:T.AdapterStatus = 'Disabled'
    $code = Step $P
    Assert ($code -eq 0 -and $global:T.Enables -eq 1 -and -not (Read-WdState $P.State).recoveryInProgress) 'interrupted: re-enabled once the adapter is back'
    # ... and while the card shows Not Present (an enable that has not taken yet), then comes back disabled.
    Reset-T @{ AdapterStatus = 'Not Present' }; $P = New-Run
    New-Interrupted $P
    [void](Step $P)
    $kept = [bool](Read-WdState $P.State).recoveryInProgress
    $global:T.AdapterStatus = 'Disabled'
    $code = Step $P
    Assert ($kept -and -not ((Get-Events $P) -contains 'interrupted-recovery-cleared') -and $code -eq 0 -and $global:T.Enables -eq 1 -and -not (Read-WdState $P.State).recoveryInProgress) 'interrupted: the flag is kept while the card shows Not Present; when it shows Disabled it is enabled as the recovery''s own'

    # ---- V. ... and an enable that fails keeps trying ----
    Reset-T @{ AdapterStatus = 'Disabled'; EnableOk = $false }; $P = New-Run
    New-Interrupted $P
    $c1 = Step $P; $c2 = Step $P
    $rs = @(Get-Lines $P | Where-Object event -eq 'resumed-interrupted-recovery')
    Assert ($c1 -eq 2 -and $c2 -eq 2 -and $global:T.Enables -eq 2 -and (Read-WdState $P.State).recoveryInProgress -and $rs.Count -eq 1 -and $rs[0].enabled -eq $false) 'interrupted: a failed enable exits 2, keeps the flag, retries every run, logs hourly'

    # ---- G. adapter disabled by someone else ----
    Reset-T @{ AdapterStatus = 'Disabled'; OtherPath = $false }; $P = New-Run
    for ($m = 1; $m -le 9; $m++) { [void](Step $P) }
    Assert ($global:T.Enables -eq 0) 'disabled, only path: waits for disabledGraceMinutes'
    [void](Step $P); [void](Step $P)
    Assert ($global:T.Enables -eq 1 -and ((Get-Events $P) -contains 'enabled-disabled-adapter')) 'disabled, only path: re-enabled after 10 min'
    Reset-T @{ AdapterStatus = 'Disabled'; OtherPath = $true }; $P = New-Run
    for ($m = 1; $m -le 90; $m++) { [void](Step $P) }
    Assert ($global:T.Enables -eq 0 -and $global:T.Restarts -eq 0) 'disabled, other path up: left disabled'
    $dr = @(Get-Lines $P | Where-Object decision -eq 'disabled-respected')
    Assert ($dr.Count -eq 2) "disabled, other path up: logged at minute 1 and minute 61 only (got $($dr.Count) in 90 min)"

    # ---- H. dry run never acts ----
    Reset-T @{ ProbeDefault = $false }; $P = New-Run -Dry $true
    for ($m = 1; $m -le 30; $m++) { [void](Step $P) }
    Assert ($global:T.Restarts -eq 0 -and $global:T.DryRestartCalls -eq 0 -and $global:T.Enables -eq 0) 'dry run: no restart or enable'
    Assert ((Get-Events $P) -contains 'would-restart-adapter') 'dry run: logs would-restart-adapter'
    Assert ($P.Log -like '*.dryrun.jsonl' -and $P.State -like '*.dryrun.json') 'dry run: separate log and state files'
    Reset-T @{ AdapterStatus = 'Disabled' }; $P = New-Run -Dry $true
    New-Interrupted $P
    New-Item -ItemType File -Path $P.Force -Force | Out-Null
    [void](Step $P)
    $ev = Get-Events $P
    Assert ($global:T.Enables -eq 0 -and $global:T.Restarts -eq 0 -and (Test-Path $P.Force) -and (Read-WdState $P.State).recoveryInProgress -and
        ($ev -contains 'would-resume-interrupted-recovery') -and ($ev -contains 'force-request-seen-ignored-in-dry-run')) 'dry run: no resume, and a force request is left alone'

    # ---- I. backoff resets after 30 healthy minutes ----
    Reset-T @{ Probe = @($false, $false, $false); RestartOk = $false }; $P = New-Run
    1..3 | ForEach-Object { [void](Step $P) }
    Assert ((Read-WdState $P.State).backoffLevel -eq 1) 'backoff: level 1 after a restart that did not help'
    $global:T.ProbeDefault = $true
    1..31 | ForEach-Object { [void](Step $P) }
    Assert ((Read-WdState $P.State).backoffLevel -eq 0 -and ((Get-Events $P) -contains 'backoff-reset')) 'backoff: reset after 30 healthy minutes'
    $lk = Get-Lines $P | Where-Object event -eq 'link-ok' | Select-Object -Last 1
    Assert ($lk.recoveredBy -eq 'after-restart' -and $lk.restarts -eq 1) 'backoff: link back on a later check after a restart that did not see it says after-restart'

    # ---- Z. an access-point outage's spacing does not hold back the stall that follows it ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false; WlanState = 'disconnected' }; $P = New-Run
    for ($m = 1; $m -le 29; $m++) { [void](Step $P) }
    $before = $global:T.Restarts
    $global:T.WlanState = 'connected'
    [void](Step $P)
    $reset = @(Get-Lines $P | Where-Object { $_.event -eq 'backoff-reset' -and $_.why -eq 'reassociated' })
    Assert ($before -eq 2 -and $global:T.Restarts -eq 3 -and $reset.Count -eq 1) "reassociated: the stall after an outage is restarted at once (restarts $before then $($global:T.Restarts))"

    # ---- P. a short blip heals by itself: no restart, credited to itself ----
    Reset-T @{ Probe = @($false, $false) }; $P = New-Run
    1..4 | ForEach-Object { [void](Step $P) }
    $lk = Get-Lines $P | Where-Object event -eq 'link-ok' | Select-Object -Last 1
    Assert ($global:T.Restarts -eq 0 -and $lk.recoveredBy -eq 'itself' -and $lk.restarts -eq 0 -and $lk.failedChecks -eq 2) 'blip: 2 failed checks heal by themselves, no restart'

    # ---- Q. adapter missing: no action, logged once, counting starts again when it is back ----
    Reset-T @{ AdapterPresent = $false }; $P = New-Run
    $codes = 1..5 | ForEach-Object { Step $P }
    $miss = @(Get-Lines $P | Where-Object decision -eq 'adapter-missing')
    Assert ($global:T.Restarts -eq 0 -and $global:T.Enables -eq 0 -and (($codes | Where-Object { $_ -ne 2 }).Count -eq 0) -and $miss.Count -eq 1) "missing: no action, exit 2, one line in 5 min (got $($miss.Count))"
    $global:T.AdapterPresent = $true; $global:T.ProbeDefault = $false
    [void](Step $P); [void](Step $P)
    Assert ($global:T.Restarts -eq 0) 'missing: back but unhealthy, counts from 1 again (no restart on the first 2 checks)'
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1) 'missing: restart at the 3rd failed check after it is back'

    # ---- Y. adapter missing with reboot escalation ----
    Reset-T @{ AdapterPresent = $false }; $P = New-Run -CfgOver @{ rebootAfterFailedRecoveries = 2; rebootMinUnhealthyMinutes = 60 }
    for ($m = 1; $m -le 120; $m++) { [void](Step $P) }
    $rb = @(Get-Lines $P | Where-Object event -eq 'reboot')
    Assert ($global:T.Reboots -eq 1 -and $rb.Count -eq 1 -and $rb[0].why -eq 'adapter-missing' -and $rb[0].downMinutes -ge 60) 'missing: with reboot escalation on, one reboot after 60 min without the adapter'
    Reset-T @{ AdapterPresent = $false }; $P = New-Run
    for ($m = 1; $m -le 120; $m++) { [void](Step $P) }
    Assert ($global:T.Reboots -eq 0) 'missing: never a reboot while rebootAfterFailedRecoveries is 0'

    # ---- J. forced test request ----
    Reset-T; $P = New-Run
    [void](Step $P)
    New-Item -ItemType File -Path $P.Force -Force | Out-Null
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1 -and -not (Test-Path $P.Force)) 'forced: one restart on a healthy link, request consumed'
    Assert ((Get-Lines $P | Where-Object event -eq 'recovery-start' | Select-Object -First 1).kind -eq 'healthy') 'forced: a test on a healthy link is not logged as a stall'
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1) 'forced: no second restart without a new request'
    New-Item -ItemType File -Path $P.Force -Force | Out-Null
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1 -and ((Get-Events $P) -contains 'force-request-held')) 'forced: a second request within 10 min is held, not acted on'
    New-Item -ItemType File -Path $P.Force -Force | Out-Null
    (Get-Item $P.Force).LastWriteTimeUtc = [DateTime]::UtcNow.AddMinutes(-30)
    $global:T.Now += 3600; $global:T.Uptime += 3600
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1 -and ((Get-Events $P) -contains 'force-request-expired')) 'forced: a stale request expires'
    New-Item -ItemType File -Path $P.Force -Force | Out-Null
    (Get-Item $P.Force).LastWriteTimeUtc = [DateTime]::UtcNow.AddMinutes(30)
    [void](Step $P)
    Assert ($global:T.Restarts -eq 1 -and @(Get-Events $P | Where-Object { $_ -eq 'force-request-expired' }).Count -eq 2) 'forced: a request dated in the future expires too'

    # ---- K. reboot escalation, opt-in ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false }; $P = New-Run -CfgOver @{ rebootAfterFailedRecoveries = 2; rebootMinUnhealthyMinutes = 60 }
    for ($m = 1; $m -le 120; $m++) { [void](Step $P) }
    Assert ($global:T.Reboots -eq 1) "reboot opt-in: exactly one reboot within 2 h (got $($global:T.Reboots))"
    $rb = Get-Lines $P | Where-Object event -eq 'reboot' | Select-Object -First 1
    Assert ($rb -and $rb.downMinutes -ge 60 -and $rb.why -eq 'failed-recoveries') 'reboot opt-in: only after 60 unhealthy minutes'

    # ---- L. corrupt state ----
    Reset-T; $P = New-Run
    New-Item -ItemType Directory -Path (Split-Path $P.State) -Force | Out-Null
    'garbage{' | Set-Content $P.State
    $code = Step $P
    $st = Get-Lines $P | Where-Object event -eq 'start' | Select-Object -First 1
    Assert ($code -eq 0 -and $st.stateWasCorrupt -eq $true) 'corrupt state: reset, logged, exit 0'

    # ---- M. threshold from config ----
    Reset-T @{ ProbeDefault = $false }; $P = New-Run -CfgOver @{ failThreshold = 5 }
    1..4 | ForEach-Object { [void](Step $P) }; $before = $global:T.Restarts; [void](Step $P)
    Assert ($before -eq 0 -and $global:T.Restarts -eq 1) 'config: failThreshold 5 restarts at the 5th failed check'

    # ---- AA. the probe finds no interface while Windows shows the adapter Up: held, never restarted ----
    Reset-T @{ FastMissing = $true }; $P = New-Run
    $codes = 1..120 | ForEach-Object { Step $P }
    $pm = @(Get-Lines $P | Where-Object decision -eq 'held:probe-mismatch')
    Assert ($global:T.Restarts -eq 0 -and $global:T.Enables -eq 0 -and (($codes | Where-Object { $_ -ne 2 }).Count -eq 0)) 'probe mismatch: no restart in 2 h, every run exits 2'
    Assert ($pm.Count -eq 2 -and $pm[0].kind -eq 'probe-mismatch' -and $pm[0].consecutive -eq 0) "probe mismatch: logged at minute 1 and minute 61 only, kind probe-mismatch, not counted (got $($pm.Count))"
    $global:T.FastMissing = $false; $global:T.ProbeDefault = $false
    [void](Step $P); [void](Step $P)
    $r2 = $global:T.Restarts
    [void](Step $P)
    Assert ($r2 -eq 0 -and $global:T.Restarts -eq 1) 'probe mismatch: once the probe sees the adapter, a stall needs 3 failed checks as usual'
    Reset-T @{ FastMissing = $true }; $P = New-Run
    1..90 | ForEach-Object { [void](Step $P) }
    $global:T.FastMissing = $false
    [void](Step $P)
    Assert (-not ((Get-Events $P) -contains 'link-ok') -and (Read-WdState $P.State).unhealthySinceUnix -eq 0) 'probe mismatch: no outage clock runs through it; a good check after it reports no outage'
    Reset-T @{ FastMissing = $true }; $P = New-Run -CfgOver @{ rebootAfterFailedRecoveries = 2; rebootMinUnhealthyMinutes = 60 }
    1..90 | ForEach-Object { [void](Step $P) }
    $global:T.AdapterPresent = $false
    1..30 | ForEach-Object { [void](Step $P) }
    $r30 = $global:T.Reboots
    1..31 | ForEach-Object { [void](Step $P) }
    Assert ($r30 -eq 0 -and $global:T.Reboots -eq 1) 'probe mismatch, then the adapter missing: reboot escalation counts only the 60 min the adapter was missing'

    # ---- AD. recovery-start is logged once the attempt is saved: a save that fails shows no restart ----
    & {
        function Save-WdState([string]$Path, $State) {
            if ($State.lastRecoveryUnix -eq $global:T.Now) { throw 'stand-in: the state could not be saved' }
            & $script:RealSaveWdState $Path $State
        }
        Reset-T @{ ProbeDefault = $false }; $P = New-Run
        [void](Step $P); [void](Step $P)
        $threw = $false
        try { [void](Step $P) } catch { $threw = $true }
        Assert ($threw -and $global:T.Restarts -eq 0 -and -not ((Get-Events $P) -contains 'recovery-start')) 'recovery: when the attempt cannot be saved, the run stops before the restart and logs no recovery-start'
    }

    # ---- AB. a restart that works resets the spacing level ----
    Reset-T @{ ProbeDefault = $false; RestartOk = $false }; $P = New-Run
    $k = 0; while ($global:T.Restarts -lt 2 -and $k -lt 100) { [void](Step $P); $k++ }
    $lvl = (Read-WdState $P.State).backoffLevel
    $global:T.RestartOk = $true
    $k = 0; while ($global:T.Restarts -lt 3 -and $k -lt 100) { [void](Step $P); $k++ }
    $s = Read-WdState $P.State
    Assert ($lvl -eq 2 -and $s.backoffLevel -eq 0 -and $s.nextRecoveryAllowedUnix -eq $global:T.Now + 600) "backoff: after 2 restarts that failed (level $lvl), one that works resets the level; the next may follow 10 min later"

    # ---- AC. the test guard: a restart is armed before any adapter call, and only the guard's own is cancelled ----
    & {
        . (Join-Path $PSScriptRoot 'test-guard.ps1')
        $script:GuardWindowSeconds = 0.3; $script:GuardPollSeconds = 0.05; $script:GuardEnableWaitSeconds = 0; $script:GuardPnpWaitSeconds = 0
        $script:GuardConfigPath = Join-Path $PSScriptRoot 'config.json'

        # The real link test against what .NET lists on the minis, pings recorded instead of sent.
        function Get-GuardNetInterfaces { $global:GN }
        function Invoke-GuardPing([string]$Source, [string]$Target, [int]$TimeoutMs) { $global:GP.Add("$Source>$Target"); $global:GT = $TimeoutMs; return ($global:GPOk -contains $Target) }
        function New-GuardNi([string]$Name, [string]$Status = 'Up', [bool]$Ip4 = $true, [string]$Src = '', [string]$Gw = '') {
            $o = [pscustomobject]@{ Name = $Name; Description = "MediaTek Wi-Fi 6E MT7922 (RZ616) 160MHz Wireless LAN Card$(if ($Name -like '*-*') { '-filter' })"; NetworkInterfaceType = 'Wireless80211'; OperationalStatus = $Status; Ip4 = $Ip4; Src = $Src; Gw = $Gw }
            $o | Add-Member -MemberType ScriptMethod -Name Supports -Value { param($c) $this.Ip4 }
            $o | Add-Member -MemberType ScriptMethod -Name GetIPProperties -Value {
                [pscustomobject]@{ UnicastAddresses = @(if ($this.Src) { [pscustomobject]@{ Address = [IPAddress]$this.Src } }); GatewayAddresses = @(if ($this.Gw) { [pscustomobject]@{ Address = [IPAddress]$this.Gw } }) } }
            $o
        }
        $global:GN = @((New-GuardNi 'Wi-Fi' -Status 'NotPresent'), (New-GuardNi 'Wi-Fi 2' -Src '192.0.2.10' -Gw '192.0.2.1')) + @(1..5 | ForEach-Object { New-GuardNi "Wi-Fi 2-Filter-$_" -Ip4 $false -Src '169.254.9.9' })
        # The alias still names the ghost (the card's old name), as config.json does after a rename it did not follow.
        $gc = @{ Alias = 'Wi-Fi'; Pattern = 'RZ616|MediaTek|MT79'; Targets = @('198.51.100.1'); TimeoutMs = 2500 }
        $global:GP = [System.Collections.Generic.List[string]]::new(); $global:GPOk = @('192.0.2.1'); $global:GT = 0
        $v1 = Test-GuardLink $gc
        $p1 = @($global:GP); $t1 = $global:GT
        $global:GP.Clear(); $global:GPOk = @('198.51.100.1')
        $v2 = Test-GuardLink $gc
        $global:GP.Clear(); $global:GPOk = @()
        $v3 = Test-GuardLink $gc
        Assert ($v1 -eq 'gateway' -and ($p1 -join ',') -eq '192.0.2.10>192.0.2.1' -and $t1 -eq 2500 -and $v2 -eq 'fallback' -and $v3 -eq '' -and ($global:GP -join ',') -eq '192.0.2.10>192.0.2.1,192.0.2.10>198.51.100.1') 'guard link: with the alias naming the NotPresent ghost, the renamed card is probed from its own address with the configured timeout; the filter interfaces are skipped; gateway, then fallback'
        $bad = New-GuardNi 'Wi-Fi 3' -Src '192.0.2.10' -Gw '192.0.2.1'
        $bad | Add-Member -Force -MemberType ScriptMethod -Name GetIPProperties -Value { throw 'stand-in: interface vanished' }
        $global:GN = @($bad)
        Assert ((Test-GuardLink $gc) -eq '') 'guard link: an interface that fails while it is read means down, never an exception'
        $tmpCfg = Join-Path $root 'guard-config.json'
        $tv = foreach ($v in '2500', '99999', '"abc"', '50', 'null') { Set-Content -LiteralPath $tmpCfg -Value "{ `"pingTimeoutMs`": $v }"; $script:GuardConfigPath = $tmpCfg; (Get-GuardConfig).TimeoutMs }
        $script:GuardConfigPath = Join-Path $PSScriptRoot 'config.json'
        Assert (($tv -join ',') -eq '2500,3000,1000,200,1000' -and (Get-GuardConfig).TimeoutMs -eq 1000) "guard config: pingTimeoutMs follows the watchdog's rule (clamped to 200-3000, else 1000) ($($tv -join ','))"

        # The flow, with the link, the adapter cmdlets and shutdown.exe replaced by recorders. Errors are raised in
        # functions the guard calls directly (a throw inside a call made with -ErrorAction SilentlyContinue is not one).
        # shutdown.exe behaves as on Windows: one pending restart at a time; /r while one is pending returns 1190 and
        # keeps it; /a cancels whatever is pending, whoever scheduled it, and returns 1116 when none is. G.Pending says
        # what is pending at the end. The restart stays 420 s; this margin makes the wait for it end 1 s after arming.
        $script:GuardRebootMarginSeconds = 419
        $realFind = ${function:Find-GuardAdapter}
        function Test-GuardLink($Cfg) {
            $global:G.Calls.Add('probe'); $global:G.Probes++
            if ($global:G.AbortAt -eq $global:G.Probes) { $global:G.Pending = '' }   # someone else cancels the pending restart
            if ($global:G.Throw -eq 'probe') { $global:G.Throw = ''; throw 'stand-in: probe failed at 192.0.2.1' }
            if ($global:G.Link.Count -gt 0) { return $global:G.Link.Dequeue() }
            if ($global:G.UpAfter -gt 0 -and $global:G.Sw.Elapsed.TotalSeconds -ge $global:G.UpAfter) { return 'gateway' }
            return ''
        }
        function Find-GuardAdapter($Cfg) {
            if ($global:G.Throw -eq 'adapter') { $global:G.Throw = ''; $global:G.Calls.Add('adapter-list'); throw 'stand-in: adapter query failed' }
            & $realFind $Cfg
        }
        function Get-NetAdapter { [CmdletBinding()] param([switch]$Physical) $global:G.Calls.Add('adapter-list'); $global:G.Adapters }
        function Enable-NetAdapter { [CmdletBinding()] param($InputObject, [switch]$Confirm) $global:G.Calls.Add('enable'); if ($global:G.EnableFails) { throw 'stand-in: enable failed' }; $InputObject.Status = 'Up' }
        function Enable-PnpDevice { [CmdletBinding()] param($InstanceId, [switch]$Confirm) $global:G.Calls.Add('pnp'); $global:G.Adapters[0].Status = 'Up' }
        function Invoke-GuardShutdown([string[]]$ShutdownArgs) {
            $global:G.Calls.Add(('shutdown ' + (@($ShutdownArgs | Select-Object -First 3) -join ' ')).Trim())
            if ($ShutdownArgs[0] -eq '/r') {
                if ($global:G.Pending) { return 1190 }
                if ($global:G.Rc) { $r = $global:G.Rc; $global:G.Rc = 0; return $r }   # the first request fails with this code
                $global:G.Pending = "guard:$($ShutdownArgs[2])"; return 0
            }
            if (-not $global:G.Pending) { return 1116 }
            $global:G.Pending = ''; return 0
        }
        function Invoke-GuardCase([string[]]$Link = @(), [bool]$Reboot = $true, [string]$Status = 'Up', [int]$Rc = 0, [string]$Throw = '', [switch]$Request,
            [string]$Pending = '', [int]$AbortAt = 0, [double]$UpAfter = 0, [switch]$EnableFails) {
            $script:GuardRoot = Join-Path $root "guard-$((++$script:GuardCaseNo))"
            $script:GuardLog = Join-Path $script:GuardRoot 'logs\test-guard.jsonl'
            if ($Request) { New-Item -ItemType File -Path (Join-Path $script:GuardRoot 'state\force-recovery.request') -Force | Out-Null }
            $q = [System.Collections.Generic.Queue[string]]::new(); foreach ($l in $Link) { $q.Enqueue($l) }
            $global:G = @{ Link = $q; Calls = [System.Collections.Generic.List[string]]::new(); Rc = $Rc; Throw = $Throw; Pending = $Pending; AbortAt = $AbortAt
                Probes = 0; UpAfter = $UpAfter; Sw = [Diagnostics.Stopwatch]::StartNew(); EnableFails = [bool]$EnableFails
                Adapters = @([pscustomobject]@{ Name = 'Wi-Fi 2'; Status = $Status; Virtual = $false; InterfaceDescription = 'RZ616 Wi-Fi 6E 160MHz'; NdisPhysicalMedium = 9; PnPDeviceID = 'PCI\X' }) }
            $script:GuardRebootArmed = $false; $script:GuardRebootOurs = $false
            Invoke-Guard $Reboot
            $lines = @(if (Test-Path $script:GuardLog) { Get-Content $script:GuardLog | ForEach-Object { $_ | ConvertFrom-Json } })
            return @{ Calls = @($global:G.Calls); Shutdowns = (@($global:G.Calls | Where-Object { $_ -like 'shutdown*' }) -join ','); Pending = $global:G.Pending
                Events = @($lines | ForEach-Object event); Lines = $lines; RequestLeft = (Test-Path (Join-Path $script:GuardRoot 'state\force-recovery.request')) }
        }
        $script:GuardCaseNo = 0
        $c = Invoke-GuardCase -Link @('gateway') -Request
        Assert (($c.Calls -join ',') -eq 'probe' -and ($c.Events -join ',') -eq 'guard-cleared-pending-request,guard-ok' -and -not $c.RequestLeft) 'guard: Wi-Fi fine at the start: an unconsumed request is deleted, no adapter call, no restart'
        $c = Invoke-GuardCase -Link @('', '', 'gateway') -Status 'Disabled'
        $arm = [array]::IndexOf($c.Calls, 'shutdown /r /t 420'); $firstAd = [array]::IndexOf($c.Calls, 'adapter-list')
        Assert ($arm -ge 0 -and $firstAd -gt $arm -and ($c.Calls -contains 'enable') -and $c.Calls[-1] -eq 'shutdown /a' -and $c.Pending -eq '' -and ($c.Events -join ',') -eq 'guard-reboot-armed,guard-enabled-adapter,guard-ok') "guard: Wi-Fi down, then back: the restart is armed (7 min) before any adapter call and cancelled once Wi-Fi answers ($($c.Calls -join ','))"
        $c = Invoke-GuardCase
        $last = $c.Lines[-1]
        Assert ($c.Shutdowns -eq 'shutdown /r /t 420,shutdown /r /t 60' -and $c.Pending -eq 'guard:420' -and $last.event -eq 'guard-reboot' -and $last.exitCode -eq 1190 -and $last.ours -and $last.waitedSeconds -ge 0.8) "guard: Wi-Fi down throughout: the wait runs on until shortly before its restart, which goes ahead; asked again, Windows keeps it, never cancelled ($($c.Shutdowns); waited $($last.waitedSeconds) s)"
        $c = Invoke-GuardCase -Reboot $false
        Assert ($c.Shutdowns -eq '' -and $c.Events[-1] -eq 'guard-still-down' -and $c.Lines[-1].waitedSeconds -lt 0.8) 'guard: -NoGuardReboot: never a shutdown call, waits only the window, logs guard-still-down'
        $c = Invoke-GuardCase -Throw 'adapter'
        Assert ($c.Shutdowns -eq 'shutdown /r /t 420,shutdown /r /t 60' -and $c.Pending -eq 'guard:420' -and ($c.Events -contains 'guard-error') -and $c.Events[-1] -eq 'guard-after-error' -and $c.Lines[-1].exitCode -eq 1190) 'guard: an error after arming, Wi-Fi still down: the armed restart stays (asked again, Windows keeps it)'
        $c = Invoke-GuardCase -Link @('', 'gateway') -Throw 'adapter'
        Assert ($c.Calls[-1] -eq 'shutdown /a' -and $c.Pending -eq '' -and ($c.Events -contains 'guard-error')) 'guard: an error after arming, then Wi-Fi answers: the restart is cancelled'
        $c = Invoke-GuardCase -Throw 'probe'
        $ge = @($c.Lines | Where-Object event -eq 'guard-error')[0]
        Assert ($c.Shutdowns -eq 'shutdown /r /t 60' -and $c.Pending -eq 'guard:60' -and $c.Events[-1] -eq 'guard-after-error' -and $ge.message -ceq 'stand-in: probe failed at <ip>') "guard: an error before arming, Wi-Fi still down: a restart is armed in its catch; the error text is logged scrubbed ($($ge.message))"
        $c = Invoke-GuardCase -Link @('', 'gateway') -Pending 'foreign'
        $ok = @($c.Lines | Where-Object event -eq 'guard-ok')[0]
        Assert (-not ($c.Calls -contains 'shutdown /a') -and $c.Pending -eq 'foreign' -and $ok.otherRebootPending -eq $true -and $ok.rebootCancelled -eq $false) 'guard: a restart someone else scheduled (1190) is never cancelled'
        $c = Invoke-GuardCase -Pending 'foreign'
        Assert (-not ($c.Calls -contains 'shutdown /a') -and $c.Pending -eq 'foreign' -and $c.Events[-1] -eq 'guard-reboot' -and $c.Lines[-1].waitedSeconds -lt 0.8) 'guard: Wi-Fi down with a restart someone else scheduled: it is left in place, not replaced, and the wait is the window only'
        $c = Invoke-GuardCase -AbortAt 2
        Assert ($c.Shutdowns -eq 'shutdown /r /t 420,shutdown /r /t 60' -and $c.Pending -eq 'guard:60' -and $c.Lines[-1].exitCode -eq 0) 'guard: its restart cancelled by someone during the wait, Wi-Fi still down: a new one is armed (60 s)'
        $c = Invoke-GuardCase -Pending 'foreign' -AbortAt 2
        Assert ($c.Pending -eq 'guard:60' -and $c.Events[-1] -eq 'guard-reboot' -and $c.Lines[-1].ours) 'guard: someone else''s restart cancelled during the wait, Wi-Fi still down: the guard arms its own (60 s)'
        $c = Invoke-GuardCase -Rc 5
        $armed = @($c.Lines | Where-Object event -eq 'guard-reboot-armed')[0]
        Assert ($armed.exitCode -eq 5 -and -not $armed.armed -and $c.Shutdowns -eq 'shutdown /r /t 420,shutdown /r /t 60' -and $c.Pending -eq 'guard:60') 'guard: the first restart request fails: it is asked for again at the end of the wait'
        $c = Invoke-GuardCase -UpAfter 0.6
        $ok = @($c.Lines | Where-Object event -eq 'guard-ok')[0]
        Assert ($ok -and $ok.afterSeconds -gt 0.3 -and $ok.rebootCancelled -and $c.Pending -eq '' -and $c.Calls[-1] -eq 'shutdown /a') "guard: Wi-Fi answers after the window but before its restart: the wait runs on and the restart is cancelled (after $($ok.afterSeconds) s)"
        $c = Invoke-GuardCase -Link @('', '', 'gateway') -AbortAt 2
        $ok = @($c.Lines | Where-Object event -eq 'guard-ok')[0]
        Assert ($ok.cancelExitCode -eq 1116 -and $ok.rebootCancelled -and $c.Pending -eq '') 'guard: its restart cancelled by someone, then Wi-Fi answers: /a finds none pending (1116), counted as cleared'
        $c = Invoke-GuardCase -Link @('', '', 'gateway') -Status 'Disabled' -EnableFails
        $en = @($c.Lines | Where-Object event -eq 'guard-enabled-adapter')[0]
        Assert (@($c.Calls | Where-Object { $_ -eq 'enable' }).Count -eq 4 -and ($c.Calls -contains 'pnp') -and $en.statusAfter -eq 'Up' -and (@($en.tries) -contains 'pnp-enabled') -and $c.Pending -eq '') "guard: Enable-NetAdapter fails 4 times: the adapter is enabled through Plug and Play ($(@($en.tries) -join ','))"
    }

    # ---- N. logs carry no addresses (every run above) ----
    Save-Logs
    $all = $global:AllLogs -join "`n"
    Assert ($all.Length -gt 20000 -and -not ($all -match '192\.0\.2\.|([0-9a-f]{2}[:-]){5}[0-9a-f]{2}')) "privacy: no IP or MAC address in any log line of any run ($($all.Length) chars checked)"
    Assert ($global:BadReturns -eq 0) "every check returned exactly one exit code ($($global:BadReturns) did not)"

    # ---- installer, uninstaller and deploy: shared helpers, pure functions, and dry runs only ----
    $pw = (Get-Process -Id $PID).Path
    $wdFile = Join-Path $PSScriptRoot 'wifi-watchdog.ps1'
    $insFile = Join-Path $PSScriptRoot 'Install-WifiWatchdog.ps1'
    $uniFile = Join-Path $PSScriptRoot 'Uninstall-WifiWatchdog.ps1'
    $depFile = Join-Path $PSScriptRoot 'Deploy-WifiWatchdog.ps1'
    function Get-FunctionText([string]$File, [string]$Name) {
        $ast = [Management.Automation.Language.Parser]::ParseFile($File, [ref]$null, [ref]$null)
        $f = $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $Name }, $true) | Select-Object -First 1
        if ($f) { $f.Extent.Text } else { $null }
    }
    $pairs = @(@($insFile, $uniFile, 'Set-RegistryBlock'), @($insFile, $depFile, 'Get-BundleHash'), @($wdFile, $depFile, 'ConvertTo-WdScrubbed')) +
        @('ConvertTo-AccountName', 'Get-AceSid', 'Get-OwnerSid', 'Get-ForeignWriters' | ForEach-Object { , @($insFile, $uniFile, $_) })
    foreach ($pair in $pairs) {
        $a1 = Get-FunctionText $pair[0] $pair[2]; $a2 = Get-FunctionText $pair[1] $pair[2]
        Assert ($a1 -and $a1 -ceq $a2) "shared code: $($pair[2]) is identical in $(Split-Path $pair[0] -Leaf) and $(Split-Path $pair[1] -Leaf)"
    }
    $guardFile = Join-Path $PSScriptRoot 'test-guard.ps1'
    function Get-FunctionBody([string]$File, [string]$Name) {
        $ast = [Management.Automation.Language.Parser]::ParseFile($File, [ref]$null, [ref]$null)
        $f = $ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $Name }, $true) | Select-Object -First 1
        if ($f) { "$(@($f.Parameters | ForEach-Object { $_.Extent.Text }) -join ',')|$($f.Body.Extent.Text)" } else { $null }
    }
    $gb = Get-FunctionBody $guardFile 'ConvertTo-GuardScrubbed'
    Assert ($gb -and $gb -ceq (Get-FunctionBody $wdFile 'ConvertTo-WdScrubbed')) 'shared code: the guard''s ConvertTo-GuardScrubbed has the watchdog scrubber''s parameters and body'
    $errCount = 0
    foreach ($f in Get-ChildItem $PSScriptRoot -Filter *.ps1) { $e = $null; [void][Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$e); $errCount += @($e).Count }
    Assert ($errCount -eq 0) "parse: every script in the bundle parses ($errCount errors)"
    foreach ($fn in 'Set-RegistryBlock', 'Get-BundleHash', 'ConvertTo-XmlText', 'Get-WatchdogTaskXml', 'Get-GuardTaskXml') { . ([scriptblock]::Create((Get-FunctionText $insFile $fn))) }

    $h1 = [ordered]@{ 'b.ps1' = 'AB12'; 'a.ps1' = 'CD34' }
    $h2 = [ordered]@{ 'a.ps1' = 'cd34'; 'b.ps1' = 'ab12' }
    Assert ((Get-BundleHash $h1) -eq (Get-BundleHash $h2) -and (Get-BundleHash $h1) -match '^[0-9A-F]{16}$') 'bundle hash: independent of order and hex case, 16 hex digits'

    $Inv = [Globalization.CultureInfo]::InvariantCulture
    $Bin = 'C:\ProgramData\WifiWatchdog\bin'; $LogDir = 'C:\ProgramData\WifiWatchdog\logs'
    $TaskPath = '\Fleet\'; $TaskName = 'WifiWatchdog'; $GuardName = 'WifiWatchdog-TestGuard'; $PwshPath = 'C:\Program Files\PowerShell\7\pwsh.exe'
    $savedCulture = [Globalization.CultureInfo]::CurrentCulture
    foreach ($cul in 'fi-FI', 'th-TH') {
        try {
            [Globalization.CultureInfo]::CurrentCulture = $cul
            $x = [xml](Get-WatchdogTaskXml)
            $g = ([xml](Get-GuardTaskXml ([datetime]::new(2026, 12, 5, 14, 30, 0)) $true)).Task.Triggers.TimeTrigger
        } finally { [Globalization.CultureInfo]::CurrentCulture = $savedCulture }
        $sb = [string]$x.Task.Triggers.TimeTrigger.StartBoundary
        Assert ($sb -match '^\d{4}-\d{2}-\d{2}T00:00:00$' -and [int]$sb.Substring(0, 4) -eq [DateTime]::Now.Year -and $g.StartBoundary -eq '2026-12-05T14:30:00' -and
            $g.EndBoundary -eq '2026-12-05T15:00:00' -and $x.Task.Settings.RunOnlyIfNetworkAvailable -eq 'false' -and $x.Task.Principals.Principal.UserId -eq 'S-1-5-18') "task xml: ISO times on the Gregorian calendar under $cul (start $sb)"
    }
    $gx1 = ([xml](Get-GuardTaskXml ([datetime]::new(2026, 12, 5, 14, 30, 0)) $true)).Task
    $gx0 = ([xml](Get-GuardTaskXml ([datetime]::new(2026, 12, 5, 14, 30, 0)) $false)).Task
    $ga1 = [string]$gx1.Actions.Exec.Arguments; $ga0 = [string]$gx0.Actions.Exec.Arguments
    Assert ($ga1 -match 'test-guard\.ps1" -Reboot$' -and $ga0 -match 'test-guard\.ps1"$' -and $ga0 -notmatch 'Reboot' -and [string]$gx1.Actions.Exec.Command -eq $PwshPath -and
        @($gx1.Triggers.ChildNodes).Count -eq 1 -and $null -eq $gx1.Triggers.TimeTrigger.Repetition -and $null -eq $gx1.Settings.RestartOnFailure -and
        $gx1.Settings.StartWhenAvailable -eq 'true' -and $gx1.Settings.DeleteExpiredTaskAfter -eq 'PT0S' -and $gx1.Settings.ExecutionTimeLimit -eq 'PT10M' -and
        $gx1.Settings.MultipleInstancesPolicy -eq 'IgnoreNew' -and $gx1.Settings.RunOnlyIfNetworkAvailable -eq 'false' -and $gx1.Principals.Principal.UserId -eq 'S-1-5-18') 'guard task xml: -Reboot exactly when asked; one time trigger, no repetition, no restart on failure; starts when available, deleted once expired, 10 min limit, SYSTEM'

    $tmpReg = Join-Path ([IO.Path]::GetTempPath()) ('wdw-reg-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $tmpReg | Out-Null
    try {
        $blk = "<!-- wifi-watchdog:begin -->`n## Wi-Fi watchdog`n- owner: x`n<!-- wifi-watchdog:end -->"
        $rf = Join-Path $tmpReg 'r.md'
        $orig = "# Registry`n`nentry A`n"
        [IO.File]::WriteAllText($rf, $orig, [Text.UTF8Encoding]::new($false))
        Set-RegistryBlock $rf $blk; $t1 = [IO.File]::ReadAllText($rf)
        Set-RegistryBlock $rf $blk; $t2 = [IO.File]::ReadAllText($rf)
        Set-RegistryBlock $rf ''; $t3 = [IO.File]::ReadAllText($rf)
        Assert ($t1 -eq "# Registry`n`nentry A`n`n$blk`n" -and $t2 -eq $t1 -and $t3 -eq $orig) 'registry: LF file, block added once, idempotent, removed back to the original'
        $origC = "# Registry`r`n`r`nentry A`r`n"
        [IO.File]::WriteAllText($rf, $origC, [Text.UTF8Encoding]::new($true))
        Set-RegistryBlock $rf $blk
        $bytes = [IO.File]::ReadAllBytes($rf)
        $tc = [Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
        $bomKept = $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        $crlfOnly = -not ($tc -replace "`r`n", '').Contains("`n")
        Set-RegistryBlock $rf ''
        $origBytes = [byte[]]([Text.UTF8Encoding]::new($true).GetPreamble() + [Text.Encoding]::UTF8.GetBytes($origC))
        Assert ($bomKept -and $crlfOnly -and $tc.Contains('## Wi-Fi watchdog') -and [Convert]::ToBase64String([IO.File]::ReadAllBytes($rf)) -eq [Convert]::ToBase64String($origBytes)) 'registry: a CRLF file with a BOM keeps both, and removal restores it byte for byte'
        [IO.File]::WriteAllText($rf, "# Registry`n`nentry A`n`n$blk`n`nentry B`n`n$blk`n", [Text.UTF8Encoding]::new($false))
        Set-RegistryBlock $rf $blk
        $td = [IO.File]::ReadAllText($rf)
        Assert ($td -eq "# Registry`n`nentry A`n`nentry B`n`n$blk`n") 'registry: duplicate blocks collapse into one; text between them keeps one blank line'
        [IO.File]::WriteAllText($rf, "A`n`n$blk`n`nB`n", [Text.UTF8Encoding]::new($false))
        Set-RegistryBlock $rf ''
        Assert ([IO.File]::ReadAllText($rf) -eq "A`n`nB`n") 'registry: removing a block from the middle leaves one blank line'
        $bad = "x`n<!-- wifi-watchdog:begin -->`nold`n"
        [IO.File]::WriteAllText($rf, $bad, [Text.UTF8Encoding]::new($false))
        $threw = $false; try { Set-RegistryBlock $rf $blk } catch { $threw = $true }
        Assert ($threw -and [IO.File]::ReadAllText($rf) -eq $bad) 'registry: unpaired markers are refused and the file is left alone'
        [IO.File]::WriteAllText($rf, "x`n", [Text.UnicodeEncoding]::new($false, $true))
        $threw = $false; try { Set-RegistryBlock $rf $blk } catch { $threw = $true }
        Assert $threw 'registry: a UTF-16 file is refused'
        $prose = "# Registry`n`nThe wifi-watchdog entry sits between <!-- wifi-watchdog:begin --> and <!-- wifi-watchdog:end --> lines.`n"
        [IO.File]::WriteAllText($rf, "$prose`n$blk`n", [Text.UTF8Encoding]::new($false))
        Set-RegistryBlock $rf ''
        $tp = [IO.File]::ReadAllText($rf)
        Set-RegistryBlock $rf $blk
        Assert ($tp -eq $prose -and [IO.File]::ReadAllText($rf) -eq "$prose`n$blk`n" -and -not (Test-Path "$rf.wifi-watchdog.tmp")) 'registry: a line that quotes the markers in prose is text, not a block; no temporary file is left'

        # Installer helpers: the SYSTEM check by SID, and bin\ holding exactly the bundle's files.
        foreach ($fn in 'Test-IsSystemPrincipal', 'Test-BinContents', 'Get-Sha256') { . ([scriptblock]::Create((Get-FunctionText $insFile $fn))) }
        $SidSystem = 'S-1-5-18'
        Assert ((Test-IsSystemPrincipal 'S-1-5-18') -and (Test-IsSystemPrincipal 'SYSTEM') -and (Test-IsSystemPrincipal 'NT AUTHORITY\SYSTEM') -and -not (Test-IsSystemPrincipal 'NT AUTHORITY\LOCAL SERVICE') -and
            -not (Test-IsSystemPrincipal 'BUILTIN\Administrators') -and -not (Test-IsSystemPrincipal 'nobody-here\none')) 'installer: a task principal is SYSTEM only when its SID is S-1-5-18'
        $Bin = Join-Path $tmpReg 'binx'; New-Item -ItemType Directory -Path $Bin | Out-Null
        $InstallFiles = @('wifi-watchdog.ps1', 'test-guard.ps1', 'config.json')
        $fh = [ordered]@{}
        foreach ($f in $InstallFiles) { Copy-Item (Join-Path $PSScriptRoot $f) (Join-Path $Bin $f); $fh[$f] = Get-Sha256 (Join-Path $PSScriptRoot $f) }
        $b0 = @(Test-BinContents $fh)
        Set-Content (Join-Path $Bin 'config.json') '{"adapterAlias":"Wi-Fi 3"}'
        $b1 = @(Test-BinContents $fh)
        Set-Content (Join-Path $Bin 'extra.ps1') 'x'; Add-Content (Join-Path $Bin 'test-guard.ps1') '#'; Remove-Item (Join-Path $Bin 'wifi-watchdog.ps1')
        $b2 = (Test-BinContents $fh) -join '; '
        Assert ($b0.Count -eq 0 -and $b1.Count -eq 0 -and $b2 -match 'extra\.ps1 is not part' -and $b2 -match 'test-guard\.ps1 does not match' -and $b2 -match 'wifi-watchdog\.ps1 is missing') "installer: bin\ must hold exactly the bundle's files (an edited config.json is fine) ($b2)"
        $Bin = 'C:\ProgramData\WifiWatchdog\bin'

        # Uninstaller: the watchdog's rule for the newest state file.
        . ([scriptblock]::Create((Get-FunctionText $uniFile 'Read-WatchdogState')))
        $InstallRoot = Join-Path $tmpReg 'u\WifiWatchdog'
        $usd = Join-Path $InstallRoot 'state'; New-Item -ItemType Directory -Path $usd -Force | Out-Null
        Set-Content (Join-Path $usd 'state.json') '{"lastAdapterName":"Wi-Fi 2"}'
        Set-Content (Join-Path $usd 'state.json.tmp') '{"lastAdapterName":"Wi-Fi 2","recoveryInProgress":{"adapter":"Wi-Fi 3"}}'
        $w1 = Read-WatchdogState
        Set-Content (Join-Path $usd 'state.json.tmp') '{"lastAdap'
        $w2 = Read-WatchdogState
        Assert ($w1.Interrupted -and $w1.Saved -eq 'Wi-Fi 3' -and -not $w2.Interrupted -and $w2.Last -eq 'Wi-Fi 2' -and -not $w2.Note) 'uninstaller: reads state.json.tmp first when it parses (the watchdog''s newest save), else state.json'

        # Installer: a receipt never goes through a link; the registry file is never replaced when it is a link.
        . ([scriptblock]::Create((Get-FunctionText $insFile 'Write-Receipt')))
        $InstallRoot = Join-Path $tmpReg 'r\WifiWatchdog'; New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null
        $rt = Join-Path $tmpReg 'rtarget'; New-Item -ItemType Directory -Path $rt | Out-Null
        $LogDir = Join-Path $InstallRoot 'logs'
        New-Item -ItemType Junction -Path $LogDir -Target $rt | Out-Null
        $ro = (Write-Receipt @{ action = 'test' }) -join "`n"
        [IO.Directory]::Delete($LogDir)
        New-Item -ItemType Directory -Path $LogDir | Out-Null
        $ro2 = (Write-Receipt @{ action = 'test' }) -join "`n"
        Assert ($ro -match 'is a link' -and $ro -match 'receipt: \{' -and -not (Test-Path (Join-Path $rt 'install.jsonl')) -and -not $ro2 -and (Test-Path (Join-Path $LogDir 'install.jsonl'))) 'installer: a receipt is never written through a link (it is printed instead); into a plain logs\ it is written'
        $LogDir = 'C:\ProgramData\WifiWatchdog\logs'
        $jr = Join-Path $tmpReg 'registry-link.md'
        New-Item -ItemType Junction -Path $jr -Target $rt | Out-Null
        $linkRefused = try { Set-RegistryBlock $jr ''; $false } catch { $_.Exception.Message -match 'is a link' }
        [IO.Directory]::Delete($jr)
        Assert ($linkRefused) 'registry: a registry file that is a link is refused, never replaced'
        $grb = (Get-FunctionText $insFile 'Get-RegistryBlock') -replace [regex]::Escape('$PSScriptRoot'), '$global:RegDir'
        . ([scriptblock]::Create($grb))
        $global:RegDir = $tmpReg
        [IO.File]::WriteAllText((Join-Path $tmpReg 'REGISTRY-ENTRY.md'), "Prose that quotes <!-- wifi-watchdog:begin --> and <!-- wifi-watchdog:end --> inline.`n`n<!-- wifi-watchdog:begin -->`n## Wi-Fi watchdog`n- owner: x`n<!-- wifi-watchdog:end -->`n")
        $gb1 = Get-RegistryBlock
        $global:RegDir = $PSScriptRoot
        $gb2 = Get-RegistryBlock
        Assert ($gb1 -ceq "<!-- wifi-watchdog:begin -->`n## Wi-Fi watchdog`n- owner: x`n<!-- wifi-watchdog:end -->" -and $gb2 -match '^<!-- wifi-watchdog:begin -->\r?\n## Wi-Fi watchdog' -and $gb2 -match '<!-- wifi-watchdog:end -->$') 'registry: the block is taken between markers alone on their lines; prose that quotes them is not the block'

        # Stage, then the staged installer's dry run: same bundle hash at both ends, nothing created.
        $stg = Join-Path $tmpReg 'stage'
        $so = (& $pw -NoProfile -NonInteractive -File $depFile -Action Stage -OutDir $stg 2>&1) -join "`n"
        $sh = [regex]::Match($so, 'result=STAGED bundle=([0-9A-F]{16})').Groups[1].Value
        $man = Get-Content (Join-Path $stg 'manifest.json') -Raw | ConvertFrom-Json -AsHashtable
        Assert ($sh -and $man.bundleHash -eq $sh -and (Get-BundleHash $man.files) -eq $sh) "stage: the manifest and the printed bundle hash agree ($sh)"
        $iroot = Join-Path $tmpReg 'x\WifiWatchdog'
        $io = (& $pw -NoProfile -NonInteractive -File (Join-Path $stg 'Install-WifiWatchdog.ps1') -InstallRoot $iroot 2>&1) -join "`n"
        Assert ($sh -and $io -match "bundle-integrity\s+OK .*bundle hash $sh" -and $io -match 'install-root\s+OK .*absent' -and $io -match 'WIFI-WATCHDOG-INSTALL-END \S+ action=install mode=DRY-RUN result=' -and -not (Test-Path $iroot)) 'stage: the staged installer checks every file, prints the same bundle hash, and its dry run creates nothing'
        Add-Content -LiteralPath (Join-Path $stg 'config.json') -Value ' '
        $io = (& $pw -NoProfile -NonInteractive -File (Join-Path $stg 'Install-WifiWatchdog.ps1') -InstallRoot $iroot 2>&1) -join "`n"
        Assert ($io -match 'bundle-integrity\s+FAIL .*config\.json\(hash\)' -and $io -match 'result=FAIL') 'stage: a file changed after staging fails the integrity check'
        $io = (& $pw -NoProfile -NonInteractive -File $insFile -InstallRoot 'C:\' 2>&1) -join "`n"
        Assert ($io -match 'install-root\s+FAIL' -and $io -match 'result=FAIL') 'installer: an install root that is not a ...\WifiWatchdog folder is refused'
        New-Item -ItemType Directory -Path (Join-Path $iroot 'logs') -Force | Out-Null
        if ((Get-Acl $iroot).GetOwner([Security.Principal.SecurityIdentifier]).Value -notin 'S-1-5-18', 'S-1-5-32-544') {
            $io = (& $pw -NoProfile -NonInteractive -File (Join-Path $stg 'Install-WifiWatchdog.ps1') -InstallRoot $iroot 2>&1) -join "`n"
            Assert ($io -match 'install-root\s+FAIL .*not SYSTEM or Administrators') 'installer: a folder another account created is refused'
        }
        $kroot = Join-Path $tmpReg 'k\WifiWatchdog'
        New-Item -ItemType Directory -Path (Join-Path $kroot 'bin') -Force | Out-Null
        Set-Content (Join-Path $kroot 'bin\config.json') '{"adapterAlias": '
        $io = (& $pw -NoProfile -NonInteractive -File $insFile -InstallRoot $kroot 2>&1) -join "`n"
        $io2 = (& $pw -NoProfile -NonInteractive -File $insFile -InstallRoot $kroot -ResetConfig 2>&1) -join "`n"
        Assert ($io -match 'kept-config\s+FAIL .*does not parse' -and $io -match 'result=FAIL' -and $io2 -notmatch 'kept-config') 'installer: a kept config.json that does not parse fails the checks (not with -ResetConfig), before anything is replaced'
        $jt = Join-Path $tmpReg 'jtarget'; New-Item -ItemType Directory -Path $jt | Out-Null
        $jl = Join-Path $iroot 'logs\link'
        New-Item -ItemType Junction -Path $jl -Target $jt | Out-Null
        $uo = (& $pw -NoProfile -NonInteractive -File $uniFile -InstallRoot $iroot 2>&1) -join "`n"
        [IO.Directory]::Delete($jl)
        Assert ($uo -match 'holds links or junctions' -and $uo -match 'result=FAIL' -and (Test-Path $jt)) 'uninstaller: a folder that holds a junction is refused (dry run)'
        $uo = (& $pw -NoProfile -NonInteractive -File $uniFile -InstallRoot 'C:\Windows' 2>&1) -join "`n"
        Assert ($uo -match 'must be a full local path' -and $uo -match 'result=FAIL') 'uninstaller: an install root that is not a ...\WifiWatchdog folder is refused (dry run)'
        if ((Get-Acl $iroot).GetOwner([Security.Principal.SecurityIdentifier]).Value -notin 'S-1-5-18', 'S-1-5-32-544') {
            $uo = (& $pw -NoProfile -NonInteractive -File $uniFile -InstallRoot $iroot 2>&1) -join "`n"
            Assert ($uo -match 'is owned by' -and $uo -match 'result=FAIL') 'uninstaller: a folder another account owns is refused (dry run)'
        }
        $absent = Join-Path $tmpReg 'none\WifiWatchdog'
        $uo = (& $pw -NoProfile -NonInteractive -File $uniFile -InstallRoot $absent 2>&1) -join "`n"
        Assert ($uo -match 'folder \S+: absent' -and $uo -match 'result=DRY-RUN-OK') 'uninstaller: a dry run with nothing installed plans and changes nothing'
        $uo = (& $pw -NoProfile -NonInteractive -File $uniFile -InstallRoot $absent -Apply 2>&1) -join "`n"
        Assert ($uo -match '-Apply removes only' -and $uo -match 'result=FAIL' -and -not (Test-Path (Split-Path $absent))) 'uninstaller: -Apply refuses any root but the standard one, before it touches anything'
        $io = (& $pw -NoProfile -NonInteractive -File (Join-Path $stg 'Install-WifiWatchdog.ps1') -InstallRoot $absent -Apply 2>&1) -join "`n"
        Assert ($io -match 'install-root\s+FAIL -Apply installs only to' -and $io -match 'result=FAIL' -and -not (Test-Path (Split-Path $absent))) 'installer: -Apply refuses any root but the standard one, before it creates anything'

        # Deploy: -Apply needs the owner at a console; the check runs before any ssh.
        $do = ('' | & $pw -NoProfile -NonInteractive -File $depFile -Target pc-mini1 -Action Install -Apply 2>&1) -join "`n"
        $dc = $LASTEXITCODE
        Assert ($dc -eq 3 -and $do -match 'result=REFUSED-NO-CONSOLE') "deploy: -Apply is refused when input is redirected, as in an agent's shell (exit $dc)"
        $do = ('' | & $pw -NoProfile -NonInteractive -File $depFile -Target pc-mini1 -Action Install -Apply -Yes 2>&1) -join "`n"
        $dc = $LASTEXITCODE
        Assert ($dc -eq 3 -and $do -match 'result=REFUSED-NO-CONSOLE') "deploy: -Apply -Yes is still refused when input is redirected (exit $dc)"
        $liveFile = Join-Path $PSScriptRoot 'Invoke-FleetLiveTests.ps1'
        if (Test-Path -LiteralPath $liveFile) {
            $lo = ('' | & $pw -NoProfile -NonInteractive -File $liveFile 2>&1) -join "`n"
            $lc = $LASTEXITCODE
            Assert ($lc -eq 3 -and $lo -match 'result=REFUSED-NO-CONSOLE') "fleet-live-tests: refused when input is redirected (exit $lc)"
        }
        $do = (& $pw -NoProfile -NonInteractive -File $depFile -Target 'a;b' -Action Status 2>&1) -join "`n"
        Assert ($do -match 'has characters this script does not pass to ssh') 'deploy: a target with shell characters is refused before ssh'
    } finally {
        Remove-Item $tmpReg -Recurse -Force -ErrorAction SilentlyContinue
    }

    # ---- O. the real script, run as a non-SYSTEM user, forces a dry run; -Status writes nothing ----
    $tmpData = Join-Path $root 'nonsystem'
    $out = & $pw -NoProfile -NonInteractive -File (Join-Path $PSScriptRoot 'wifi-watchdog.ps1') -DataDir $tmpData -SimulateFailure 2>&1
    $isSys = ([Security.Principal.WindowsIdentity]::GetCurrent().User.Value -eq 'S-1-5-18')
    if (-not $isSys) {
        Assert ((($out -join "`n") -match 'forcing -DryRun') -and (Test-Path (Join-Path $tmpData 'logs\watchdog.dryrun.jsonl')) -and -not (Test-Path (Join-Path $tmpData 'logs\watchdog.jsonl'))) 'safety: a non-SYSTEM run is forced to dry run'
    }
    $dryLines = (Get-Content (Join-Path $tmpData 'logs\watchdog.dryrun.jsonl')).Count
    $out = & $pw -NoProfile -NonInteractive -File (Join-Path $PSScriptRoot 'wifi-watchdog.ps1') -DataDir $tmpData -Status 2>&1
    $rc = $LASTEXITCODE
    Assert ((($out -join "`n") -match 'WIFI-WATCHDOG-STATUS') -and $rc -eq 0 -and -not (Test-Path (Join-Path $tmpData 'logs\watchdog.jsonl')) -and
        (Get-Content (Join-Path $tmpData 'logs\watchdog.dryrun.jsonl')).Count -eq $dryLines) "status: prints a status block, exits 0, writes no log line (rc=$rc)"
} finally {
    Remove-Item $root -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Output ''
Write-Output "RESULT pass=$($script:Pass) fail=$($script:Fail)"
exit $(if ($script:Fail -eq 0) { 0 } else { 1 })
