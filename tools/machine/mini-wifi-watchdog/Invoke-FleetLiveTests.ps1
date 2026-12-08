#Requires -Version 7.1
<#
.SYNOPSIS
    Owner-run orchestrator: runs the live recovery test (TestRecovery -Apply -Yes) across the fleet minis
    one at a time, waits for recovery-result ok=true and guard-ok on each, and optionally disables Wi-Fi
    adapter Power Saving (LowPowerEnable=0).

.DESCRIPTION
    Must be run by the owner in an interactive pwsh 7 terminal on ULTRA-MAGNUS. Refuses redirected input
    (such as an agent shell) with REFUSED-NO-CONSOLE (exit 3).

    For each target mini, one at a time (stopping immediately if any mini fails):
      1. Confirms -Action Status is OK and no test guard is already registered.
      2. Arms Deploy-WifiWatchdog.ps1 -Action TestRecovery -Apply -Yes.
      3. Polls -Action Status until recovery-result with ok=true is logged for this run.
      4. Polls -Action Status until guard-ok is logged and the one-shot guard task is gone.
      5. With -DisableWifiPowerSave: sets LowPowerEnable=0 on 'Wi-Fi 2', waits for reconnect,
         and verifies LowPowerEnable reads 0.

.EXAMPLE
    pwsh -NoProfile -File .\Invoke-FleetLiveTests.ps1
.EXAMPLE
    pwsh -NoProfile -File .\Invoke-FleetLiveTests.ps1 -DisableWifiPowerSave
#>
[CmdletBinding()]
param(
    [string[]]$Targets = @('pc-mini2', 'pc-mini1', 'pc-mini3', 'pc-mini4'),
    [string]$ExpectBundleHash = '92C698DBC27A6B86',
    [switch]$DisableWifiPowerSave,
    [switch]$SkipRecoveryTest
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

if ([Console]::IsInputRedirected) {
    Write-Output 'REFUSED: Invoke-FleetLiveTests.ps1 changes live minis and requires an interactive owner terminal.'
    Write-Output 'FLEET-TEST-RESULT result=REFUSED-NO-CONSOLE'
    exit 3
}

$deploy = Join-Path $PSScriptRoot 'Deploy-WifiWatchdog.ps1'
if (-not (Test-Path -LiteralPath $deploy)) { throw "Deploy script not found: $deploy" }

function Get-StatusLines([string]$Target) {
    $out = & pwsh -NoProfile -File $deploy -Target $Target -Action Status 2>&1 | ForEach-Object { [string]$_ }
    return @{ Code = $LASTEXITCODE; Lines = @($out); Text = ($out -join "`n") }
}

function Find-EventSince([string[]]$Lines, [string]$EventName, [DateTimeOffset]$SinceUtc) {
    $cutoff = $SinceUtc.AddSeconds(-30)
    foreach ($line in $Lines) {
        if (-not $line.StartsWith('{')) { continue }
        try {
            $obj = $line | ConvertFrom-Json -ErrorAction Stop
            if ($obj.event -ne $EventName) { continue }
            $ts = [DateTimeOffset]::Parse([string]$obj.t, [Globalization.CultureInfo]::InvariantCulture)
            if ($ts -ge $cutoff) { return $obj }
        } catch { }
    }
    return $null
}

$summary = [System.Collections.Generic.List[object]]::new()

foreach ($m in $Targets) {
    Write-Output ''
    Write-Output "=================================================================="
    Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Target: $m"
    Write-Output "=================================================================="

    $row = [ordered]@{
        Target         = $m
        Recovery       = $(if ($SkipRecoveryTest) { 'skipped' } else { 'pending' })
        RecoverySec    = '-'
        Guard          = $(if ($SkipRecoveryTest) { 'skipped' } else { 'pending' })
        LowPowerEnable = 'unchanged'
    }

    if (-not $SkipRecoveryTest) {
        $pre = Get-StatusLines $m
        if ($pre.Code -ne 0 -or $pre.Text -notmatch 'DEPLOY-RESULT .* result=OK') {
            Write-Output "FAIL [$m]: pre-check -Action Status failed (exit $($pre.Code)). Stopping before touching other minis."
            $row.Recovery = 'PRECHECK-FAIL'
            $summary.Add([pscustomobject]$row)
            break
        }
        if ($pre.Text -match 'test guard task: registered') {
            Write-Output "FAIL [$m]: a test guard is already registered. Wait for it to finish, then retry."
            $row.Recovery = 'GUARD-ALREADY-ARMED'
            $summary.Add([pscustomobject]$row)
            break
        }

        $t0 = [DateTimeOffset]::UtcNow
        Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Arming TestRecovery on $m (Wi-Fi/SSH will drop ~10-30 s in ~1 min)..."
        $armArgs = @('-NoProfile', '-File', $deploy, '-Target', $m, '-Action', 'TestRecovery', '-Apply', '-Yes')
        if ($ExpectBundleHash) { $armArgs += @('-ExpectBundleHash', $ExpectBundleHash) }
        $armOut = & pwsh @armArgs 2>&1 | ForEach-Object { [string]$_ }
        $armCode = $LASTEXITCODE
        $armOut | ForEach-Object { Write-Output "  $_" }
        if ($armCode -ne 0 -or ($armOut -join "`n") -notmatch 'DEPLOY-RESULT .* result=TEST-ARMED') {
            Write-Output "FAIL [$m]: TestRecovery did not arm cleanly (exit $armCode). Stopping."
            $row.Recovery = 'ARM-FAIL'
            $summary.Add([pscustomobject]$row)
            break
        }

        Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Waiting 75 s for watchdog tick + adapter recovery on $m..."
        Start-Sleep -Seconds 75

        $recEvent = $null
        $recDeadline = $t0.AddMinutes(4)
        while ([DateTimeOffset]::UtcNow -lt $recDeadline) {
            $st = Get-StatusLines $m
            $ev = Find-EventSince $st.Lines 'recovery-result' $t0
            if ($ev) { $recEvent = $ev; break }
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Polling $m for recovery-result..."
            Start-Sleep -Seconds 15
        }

        if (-not $recEvent -or -not [bool]$recEvent.ok) {
            Write-Output "FAIL [$m]: did not observe recovery-result ok=true within 4 min. Stopping."
            $row.Recovery = $(if ($recEvent) { 'RECOVERY-NOT-OK' } else { 'RECOVERY-TIMEOUT' })
            $summary.Add([pscustomobject]$row)
            break
        }
        $row.Recovery = 'OK'
        $row.RecoverySec = [string]$recEvent.seconds
        Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] PASS recovery on $m (ok=true, seconds=$($recEvent.seconds))."

        $guardDue = $t0.AddSeconds(375)
        $waitSec = [int][Math]::Ceiling(($guardDue - [DateTimeOffset]::UtcNow).TotalSeconds)
        if ($waitSec -gt 0) {
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Waiting $waitSec s for 6-min test guard to run on $m..."
            Start-Sleep -Seconds $waitSec
        }

        $guardOk = $false
        $guardDeadline = $t0.AddMinutes(9.5)
        while ([DateTimeOffset]::UtcNow -lt $guardDeadline) {
            $st = Get-StatusLines $m
            $gev = Find-EventSince $st.Lines 'guard-ok' $t0
            $stillReg = ($st.Text -match 'test guard task: registered')
            if ($gev -and -not $stillReg) { $guardOk = $true; break }
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Polling $m for guard-ok (taskRegistered=$stillReg)..."
            Start-Sleep -Seconds 15
        }

        if (-not $guardOk) {
            Write-Output "FAIL [$m]: did not observe guard-ok and guard cleanup within 9.5 min. Stopping."
            $row.Guard = 'GUARD-TIMEOUT'
            $summary.Add([pscustomobject]$row)
            break
        }
        $row.Guard = 'OK'
        Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] PASS test guard on $m (guard-ok, task removed)."
    }

    if ($DisableWifiPowerSave) {
        $cur = (ssh -n -o BatchMode=yes -o ConnectTimeout=10 $m "Get-NetAdapterAdvancedProperty -Name 'Wi-Fi 2' -RegistryKeyword LowPowerEnable | Select-Object -ExpandProperty RegistryValue" 2>$null | Out-String).Trim()
        if ($cur -eq '0') {
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] $m LowPowerEnable is already 0 (Disabled)."
            $row.LowPowerEnable = '0 (already)'
        } else {
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Setting LowPowerEnable=0 on $m (brief Wi-Fi/SSH drop expected)..."
            $null = ssh -n -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=5 -o ServerAliveCountMax=3 $m "Set-NetAdapterAdvancedProperty -Name 'Wi-Fi 2' -RegistryKeyword LowPowerEnable -RegistryValue 0" 2>&1
            Start-Sleep -Seconds 10
            $verified = $null
            $lpDeadline = [DateTimeOffset]::UtcNow.AddSeconds(180)
            while ([DateTimeOffset]::UtcNow -lt $lpDeadline) {
                $val = (ssh -n -o BatchMode=yes -o ConnectTimeout=8 $m "Get-NetAdapterAdvancedProperty -Name 'Wi-Fi 2' -RegistryKeyword LowPowerEnable | Select-Object -ExpandProperty RegistryValue" 2>$null | Out-String).Trim()
                if ($LASTEXITCODE -eq 0 -and $val -match '^\d+$') { $verified = $val; break }
                Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] Waiting for $m to reconnect..."
                Start-Sleep -Seconds 5
            }
            if ($verified -ne '0') {
                Write-Output "FAIL [$m]: LowPowerEnable verification returned '$verified' (expected 0). Stopping."
                $row.LowPowerEnable = "FAIL($verified)"
                $summary.Add([pscustomobject]$row)
                break
            }
            $row.LowPowerEnable = '0 (Disabled)'
            Write-Output "[$((Get-Date).ToString('HH:mm:ss'))] PASS $m LowPowerEnable=0 verified."
        }
    }

    $summary.Add([pscustomobject]$row)
}

Write-Output ''
Write-Output '=== FLEET LIVE TEST SUMMARY ==='
$summary | Format-Table -AutoSize | Out-String | Write-Output
$allOk = ($summary.Count -eq $Targets.Count) -and (@($summary | Where-Object {
    ($_.Recovery -notin 'OK', 'skipped') -or ($_.Guard -notin 'OK', 'skipped') -or ($_.LowPowerEnable -like 'FAIL*')
}).Count -eq 0)
Write-Output "FLEET-TEST-RESULT result=$(if ($allOk) { 'ALL-OK' } else { 'STOPPED-ON-FAIL' })"
exit $(if ($allOk) { 0 } else { 1 })
