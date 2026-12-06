#Requires -Version 7.0
<#
.SYNOPSIS
    Removes the Wi-Fi watchdog from THIS mini. Without -Apply it is a dry run that changes nothing.

.DESCRIPTION
    1. Takes the watchdog's own run lock (state\run.lock), waiting up to 3 minutes for a run in progress to end. It
       never stops a running instance, because that run may be between disabling and enabling the adapter. While the
       lock is held, a run that starts logs 'busy' and touches nothing. The task is never disabled, so if this script
       is stopped or fails (an ssh drop, a timeout), the lock is released and the watchdog carries on as before.
    2. If the Wi-Fi adapter is disabled, enables it when no other network path is up, and always when the watchdog's
       state shows that its own recovery was interrupted, so that removal never leaves the mini offline. The adapter
       is found again after the wait: by the name the watchdog saved before disabling it, then the configured name,
       then a single description match. If it cannot be enabled, or an interrupted recovery's adapter cannot be
       found, the watchdog is left installed and nothing else changes.
    3. Unregisters the watchdog task and any leftover \Fleet\WifiWatchdog-TestGuard, then releases the lock.
    4. Deletes bin\ and state\. Logs are kept unless -RemoveLogs is given, which deletes the whole folder. A folder
       that is, or holds, a link or junction, or that another account owns or can write to, is refused.
    5. Removes the marked block from ~\.claude\machine\SCHEDULED-TASK-REGISTRY.md (a backup goes beside it).
    Removal does not touch the network unless step 2 applies; the ssh session that runs it stays up.
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$RemoveLogs,
    [string]$InstallRoot = 'C:\ProgramData\WifiWatchdog'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Inv = [Globalization.CultureInfo]::InvariantCulture
$TaskPath = '\Fleet\'
$TaskName = 'WifiWatchdog'
$GuardName = 'WifiWatchdog-TestGuard'
$SidSystem = 'S-1-5-18'; $SidAdmins = 'S-1-5-32-544'
$mode = if ($Apply) { 'APPLY' } else { 'DRY-RUN' }
Write-Output "WIFI-WATCHDOG-UNINSTALL-BEGIN $env:COMPUTERNAME mode=$mode"
function Stop-Uninstall([string]$Result, [int]$Code) { Write-Output "WIFI-WATCHDOG-UNINSTALL-END $env:COMPUTERNAME mode=$mode result=$Result"; exit $Code }

# Adds or replaces (Block given) or removes (Block empty) the marked wifi-watchdog block. Keeps the file's BOM, or its
# absence, and its newline style; every existing copy of the block goes first, so duplicates collapse into one. Only a
# marker alone on its line counts: a line that quotes one in prose is left as it is. A file whose markers do not pair
# up is refused rather than guessed at. The result goes through a temporary file and one rename, so a crash leaves the
# old file or the new one; a file that is a link is refused, because the rename would replace the link instead of
# editing what it points to. (Same function in Install-WifiWatchdog.ps1; the tests check the two are identical.)
function Set-RegistryBlock([string]$Path, [string]$Block) {
    $begin = [regex]::Escape('<!-- wifi-watchdog:begin -->')
    $end = [regex]::Escape('<!-- wifi-watchdog:end -->')
    if ((Get-Item -LiteralPath $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "$Path is a link; the file it points to is not edited here (change the block there by hand)" }
    $bytes = [IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 2 -and (($bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) -or ($bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF))) { throw "$Path is UTF-16; only UTF-8 is edited" }
    $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $skip = if ($bom) { 3 } else { 0 }
    $text = [Text.UTF8Encoding]::new($false, $true).GetString($bytes, $skip, $bytes.Length - $skip)
    if ($text.Contains([char]0)) { throw "$Path is not a text file" }
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $marks = @([regex]::Matches($text, '(?m)^(?:' + $begin + '|' + $end + ')[ \t]*\r?$') | ForEach-Object { $_.Value.Contains('begin') })
    for ($i = 0; $i -lt $marks.Count; $i++) {
        if ($marks[$i] -ne ($i % 2 -eq 0)) { throw "unpaired wifi-watchdog markers in $Path" }
    }
    if ($marks.Count % 2 -ne 0) { throw "unpaired wifi-watchdog markers in $Path" }
    # Each run of blocks (with the blank lines around it) goes; where text follows, one blank line stays.
    $pattern = '(?ms)(?:(?:\r?\n)*^' + $begin + '[ \t]*\r?\n.*?^' + $end + '[ \t]*(?=\r?$))+(?:\r?\n)*'
    $sb = [Text.StringBuilder]::new()
    $pos = 0
    foreach ($m in [regex]::Matches($text, $pattern)) {
        [void]$sb.Append($text, $pos, $m.Index - $pos)
        if ($m.Index -gt 0 -and $m.Index + $m.Length -lt $text.Length) { [void]$sb.Append($nl + $nl) }
        $pos = $m.Index + $m.Length
    }
    [void]$sb.Append($text, $pos, $text.Length - $pos)
    $text = $sb.ToString().TrimEnd("`r", "`n")
    if ($Block) {
        $b = (($Block -replace "`r`n", "`n").Trim("`n")) -replace "`n", $nl
        $text = if ($text) { $text + $nl + $nl + $b + $nl } else { $b + $nl }
    } elseif ($text) { $text += $nl }
    $tmp = "$Path.wifi-watchdog.tmp"
    [IO.File]::WriteAllText($tmp, $text, [Text.UTF8Encoding]::new($bom))
    for ($i = 1; ; $i++) {
        try { [IO.File]::Move($tmp, $Path, $true); break }
        catch { if ($i -ge 5) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; throw }; Start-Sleep -Milliseconds 300 }
    }
}

# Ownership and writers, as the installer checks them. (Same functions in Install-WifiWatchdog.ps1; the tests check
# the copies are identical.)
function ConvertTo-AccountName([string]$Sid) {
    try { ([Security.Principal.SecurityIdentifier]$Sid).Translate([Security.Principal.NTAccount]).Value } catch { $Sid }
}
function Get-AceSid($Rule) {
    try { $Rule.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value } catch { [string]$Rule.IdentityReference }
}
function Get-OwnerSid([string]$Path) { (Get-Acl -LiteralPath $Path).GetOwner([Security.Principal.SecurityIdentifier]).Value }

# Any allow-ACE that lets an account other than SYSTEM or Administrators write, delete or re-permission. Generic
# rights count too: an inherit-only ACE can carry GENERIC_ALL (0x10000000) or GENERIC_WRITE (0x40000000).
function Get-ForeignWriters([string]$Path) {
    $mask = 0x500D0156   # WriteData AppendData WriteEA DeleteChild WriteAttributes Delete WriteDAC WriteOwner + generic
    $found = @()
    foreach ($r in (Get-Acl -LiteralPath $Path).Access) {
        if ([string]$r.AccessControlType -ne 'Allow') { continue }
        $sid = Get-AceSid $r
        if ($sid -in $SidSystem, $SidAdmins) { continue }
        if (([int]$r.FileSystemRights -band $mask) -ne 0) { $found += $sid }
    }
    return @($found | Select-Object -Unique)
}

function Test-IsLink([string]$Path) { (Get-Item -LiteralPath $Path -Force).Attributes.HasFlag([IO.FileAttributes]::ReparsePoint) }

# The folder and its three subfolders must not be links, must be owned by SYSTEM or Administrators, and must be
# writable by no one else: another account could swap such a folder for a junction between a check and a delete, and
# the delete would then run, as administrator, somewhere else. The installer refuses such a folder too.
function Get-TreeProblems([string]$Root) {
    $problems = @()
    $paths = @($Root) + @(foreach ($d in 'bin', 'state', 'logs') { $p = Join-Path $Root $d; if (Test-Path -LiteralPath $p) { $p } })
    foreach ($p in $paths) {
        try {
            if (Test-IsLink $p) { $problems += "$p is a link or junction"; continue }
            $owner = Get-OwnerSid $p
            if ($owner -notin $SidSystem, $SidAdmins) { $problems += "$p is owned by $(ConvertTo-AccountName $owner)" }
            $w = @(Get-ForeignWriters $p)
            if ($w) { $problems += "$p can be written by $(($w | ForEach-Object { ConvertTo-AccountName $_ }) -join ', ')" }
        } catch { $problems += "${p}: cannot read its owner or permissions ($($_.Exception.Message))" }
    }
    return $problems
}

function Test-OtherPathUp([string]$WifiName) {
    foreach ($a in @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $WifiName -and $_.Status -eq 'Up' })) {
        if (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue) { return $true }
    }
    return $false
}

# Exact name only: the NetAdapter cmdlets read -Name as a wildcard pattern.
function Get-AdapterStatus([string]$Name) {
    $hit = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq $Name })
    if ($hit.Count -eq 1) { return [string]$hit[0].Status }
    return 'missing'
}

# The adapter: the first of the names that exactly one adapter has, else the single non-virtual card whose
# description matches (the watchdog finds it the same way).
function Find-WifiAdapter([string[]]$Names, [string]$Pattern) {
    $all = @(Get-NetAdapter -ErrorAction SilentlyContinue)
    foreach ($n in $Names) {
        if ([string]::IsNullOrWhiteSpace($n)) { continue }
        $hit = @($all | Where-Object { $_.Name -eq $n })
        if ($hit.Count -eq 1) { return $hit[0] }
    }
    $c = @($all | Where-Object { $_.Virtual -ne $true -and $_.InterfaceDescription -match $Pattern -and ($_.NdisPhysicalMedium -eq 9 -or [string]$_.Status -eq 'Disabled') })
    if ($c.Count -eq 1) { return $c[0] }
    return $null
}

# What the watchdog recorded: an interrupted recovery, the adapter name saved before its disable, the last name seen.
# The watchdog's own rule: a state.json.tmp that parses is its newest save (see Read-WdState), else state.json.
function Read-WatchdogState {
    $r = @{ Interrupted = $false; Saved = ''; Last = ''; Note = '' }
    $path = Join-Path $InstallRoot 'state\state.json'
    $s = $null
    foreach ($p in "$path.tmp", $path) {
        if ($null -ne $s -or -not (Test-Path -LiteralPath $p -PathType Leaf)) { continue }
        try {
            $j = Get-Content -LiteralPath $p -Raw -ErrorAction Stop | ConvertFrom-Json -AsHashtable
            if ($j -is [Collections.IDictionary]) { $s = $j } elseif ($p -eq $path) { $r.Note = 'state.json holds no state object' }
        } catch { if ($p -eq $path) { $r.Note = "state.json unreadable ($($_.Exception.Message))" } }
    }
    if ($null -ne $s) {
        if ($s.recoveryInProgress) { $r.Interrupted = $true; try { $r.Saved = [string]$s.recoveryInProgress.adapter } catch { } }
        $r.Last = [string]$s.lastAdapterName
    }
    return $r
}

# This folder is deleted recursively: it must be a full local path whose last folder is WifiWatchdog.
$full = $null
try { if ([IO.Path]::IsPathFullyQualified($InstallRoot)) { $full = [IO.Path]::GetFullPath($InstallRoot).TrimEnd('\') } } catch { }
if (-not $full -or $full -notmatch '^[A-Za-z]:\\(.+\\)?WifiWatchdog$') {
    Write-Output "FAIL: -InstallRoot must be a full local path whose last folder is WifiWatchdog (got '$InstallRoot')"
    Stop-Uninstall 'FAIL' 1
}
$InstallRoot = $full
# -Apply removes only the standard folder (other roots are for dry runs and tests).
$defaultRoot = Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'WifiWatchdog'

$me = [Security.Principal.WindowsIdentity]::GetCurrent()
$elevated = ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
# "Not registered" is also what a Task Scheduler that cannot be asked answers; one that lists no task at all cannot be
# trusted to say the watchdog is gone.
$schedOk = $null -ne (Get-ScheduledTask -ErrorAction SilentlyContinue | Select-Object -First 1)
$task = Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName -ErrorAction SilentlyContinue
$guard = Get-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -ErrorAction SilentlyContinue
$alias = 'Wi-Fi 2'; $pattern = 'RZ616|MediaTek|MT79'
try {
    $c = Get-Content -LiteralPath (Join-Path $InstallRoot 'bin\config.json') -Raw | ConvertFrom-Json
    if ($c.adapterAlias -and [string]$c.adapterAlias -notmatch '[\*\?\[\]]') { $alias = [string]$c.adapterAlias }
    if ($c.adapterDescriptionPattern) { try { [void][regex]::new([string]$c.adapterDescriptionPattern); $pattern = [string]$c.adapterDescriptionPattern } catch { } }
} catch { }
$ws = Read-WatchdogState
$ad = Find-WifiAdapter @($ws.Saved, $alias, $ws.Last) $pattern
$links = @()
$treeProblems = @()
if (Test-Path -LiteralPath $InstallRoot) {
    try {
        if (Test-IsLink $InstallRoot) { $links += $InstallRoot }
        else { $links += @(Get-ChildItem -LiteralPath $InstallRoot -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint) } | ForEach-Object FullName) }
    } catch { $links += "$InstallRoot (cannot be read: $($_.Exception.Message))" }
    if (-not $links) { $treeProblems = @(Get-TreeProblems $InstallRoot) }
}
$reg = Join-Path $env:USERPROFILE '.claude\machine\SCHEDULED-TASK-REGISTRY.md'
$hasBlock = $false
$regNote = ''
try { $hasBlock = (Test-Path -LiteralPath $reg) -and [regex]::IsMatch([IO.File]::ReadAllText($reg), '(?m)^<!-- wifi-watchdog:begin -->[ \t]*\r?$') }
catch { $hasBlock = $true; $regNote = " (cannot be read now: $($_.Exception.Message); step 5 tries again)" }
$bundleHash = $null
try { $bundleHash = [string](Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw | ConvertFrom-Json).bundleHash } catch { }

Write-Output "elevated: $elevated ($($me.Name))"
Write-Output "task scheduler: $(if ($schedOk) { 'answering' } else { 'lists no tasks, so what is registered cannot be confirmed' })"
Write-Output "task $TaskPath${TaskName}: $(if ($task) { "registered, state=$($task.State)" } else { 'not registered' })"
Write-Output "task $TaskPath${GuardName}: $(if ($guard) { "registered, state=$($guard.State)" } else { 'not registered' })"
Write-Output "folder ${InstallRoot}: $(if (Test-Path -LiteralPath $InstallRoot) { 'present' } else { 'absent' })$(if ($links) { "; holds links or junctions: $($links -join ', ')" })$(if ($treeProblems) { "; $($treeProblems -join '; ')" })"
Write-Output "wifi adapter: $(if ($ad) { "alias=$($ad.Name) status=$($ad.Status)" } else { 'not found' })"
Write-Output "watchdog state: $(if ($ws.Note) { $ws.Note } elseif ($ws.Interrupted) { 'a recovery was interrupted (its adapter is enabled first in step 2)' } else { 'no interrupted recovery' })"
Write-Output "owner registry block: $(if ($hasBlock) { "present in $reg$regNote" } else { 'absent' })"
Write-Output ''
Write-Output 'PLAN (uninstall):'
Write-Output "  1. take the watchdog's run lock, waiting up to 3 min for a run in progress (never stop one; the task stays enabled, so an interrupted removal leaves the watchdog working)"
Write-Output "  2. enable the Wi-Fi adapter if it is disabled and no other network path is up, or the watchdog's own recovery was interrupted (if that fails, keep the watchdog)"
Write-Output "  3. unregister $TaskPath$TaskName and $TaskPath$GuardName, then release the lock"
Write-Output "  4. delete $(if ($RemoveLogs) { "$InstallRoot entirely" } else { "$InstallRoot\bin and \state, keep \logs" })"
Write-Output "  5. remove the wifi-watchdog block from $reg (backup beside it)"
if ($links) { Write-Output "FAIL: $InstallRoot is, or holds, a link or junction; deleting through it could delete elsewhere. Remove those links by hand first. Nothing changed."; Stop-Uninstall 'FAIL' 1 }
if ($treeProblems) {
    Write-Output "FAIL: $($treeProblems -join '; '). The installer did not make this folder this way, and another account could swap part of it for a junction while it is deleted. Nothing changed. Delete it by hand at an elevated prompt: Remove-Item -LiteralPath '$InstallRoot' -Recurse -Force"
    Stop-Uninstall 'FAIL' 1
}
if (-not $schedOk) { Write-Output 'FAIL: Task Scheduler lists no tasks, so the watchdog could look removed while its task remains. Nothing changed.'; Stop-Uninstall 'FAIL' 1 }
if (-not $Apply) { Write-Output 'DRY-RUN: nothing changed. Add -Apply to remove.'; Stop-Uninstall 'DRY-RUN-OK' 0 }
if ($InstallRoot -ne $defaultRoot) { Write-Output "FAIL: -Apply removes only $defaultRoot (got $InstallRoot); other roots are for dry runs and tests. Nothing changed."; Stop-Uninstall 'FAIL' 1 }
if (-not $elevated) { Write-Output 'FAIL: -Apply needs an elevated shell. Nothing changed.'; Stop-Uninstall 'FAIL' 1 }

$lock = $null
$done = [System.Collections.Generic.List[string]]::new()
try {
    # 1. The watchdog's own lock: a run in progress finishes first, and no run can start a recovery while it is held.
    $stateDir = Join-Path $InstallRoot 'state'
    if (Test-Path -LiteralPath $stateDir -PathType Container) {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        while (-not $lock) {
            try { $lock = [IO.File]::Open((Join-Path $stateDir 'run.lock'), [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None) }
            catch [IO.IOException] {
                if ($sw.Elapsed.TotalSeconds -ge 180) { break }
                Start-Sleep -Seconds 3
            }
        }
        if (-not $lock) {
            Write-Output 'A watchdog run is still in progress after 3 minutes (possibly a recovery). Nothing changed: the watchdog is still installed and enabled. Re-run in a few minutes.'
            Stop-Uninstall 'FAIL-BUSY' 1
        }
        $done.Add('lock-taken')
    }

    # 2. Never leave the mini offline: the adapter comes back before the watchdog goes. Read again now, after any run in
    #    progress has ended, with the name that run saved before a disable.
    $ws = Read-WatchdogState
    $ad = Find-WifiAdapter @($ws.Saved, $alias, $ws.Last) $pattern
    $st = if ($ad) { Get-AdapterStatus $ad.Name } else { 'missing' }
    # Not Present, or no status, can be the recovery's enable that has not taken yet: nothing can enable the card now,
    # and the watchdog must stay to finish that recovery when it shows again.
    if ($ws.Interrupted -and $st -in 'missing', 'Not Present', '') {
        Write-Output "The watchdog's last recovery was interrupted and its Wi-Fi adapter $(if ($st -eq 'missing') { 'cannot be found' } else { "shows status '$st'" }) now. $(if ($task) { 'The watchdog is left installed and enabled to finish that recovery' } else { 'No watchdog task is registered to finish it: check the adapter at the console' }); nothing else changed. Re-run in a few minutes."
        Stop-Uninstall 'FAIL-ADAPTER-MISSING' 1
    }
    if ($st -eq 'Disabled') {
        if (-not $ws.Interrupted -and (Test-OtherPathUp $ad.Name)) { Write-Output 'Wi-Fi adapter is disabled but another path is up: left as it is' }
        else {
            $name = [string]$ad.Name
            # A driver restart can hide the adapter for a moment: 'missing' after an enable is not success.
            for ($i = 1; $i -le 4 -and $st -in 'Disabled', 'missing'; $i++) {
                $cur = Find-WifiAdapter @($name) $pattern
                if ($cur -and [string]$cur.Status -eq 'Disabled') {
                    try { Enable-NetAdapter -InputObject $cur -Confirm:$false -ErrorAction Stop } catch { Write-Output "enable try ${i}: $($_.Exception.Message)" }
                }
                Start-Sleep -Seconds (2 * $i)
                $st = Get-AdapterStatus $name
            }
            if ($st -in 'Disabled', 'missing') {
                $why = if ($ws.Interrupted) { "the watchdog's own recovery left it disabled" } else { 'it is the only network path' }
                Write-Output "The Wi-Fi adapter could not be enabled (status: $st), and $why. $(if ($task) { 'The watchdog is left installed and enabled.' } else { 'No watchdog task is registered to retry: enable the adapter at the console.' }) Nothing else changed."
                Stop-Uninstall 'FAIL-ADAPTER-DISABLED' 1
            }
            $done.Add('adapter-enabled')
            Write-Output "enabled the Wi-Fi adapter: status now $st"
        }
    }

    # 3. Tasks, while the lock still keeps every run away from the adapter.
    if ($task) { Unregister-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName -Confirm:$false; $done.Add('task-unregistered'); Write-Output "unregistered $TaskPath$TaskName" }
    if ($guard) { Unregister-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -Confirm:$false; $done.Add('guard-unregistered'); Write-Output "unregistered $TaskPath$GuardName" }
    foreach ($n in $TaskName, $GuardName) {
        if (Get-ScheduledTask -TaskPath $TaskPath -TaskName $n -ErrorAction SilentlyContinue) { throw "$TaskPath$n is still registered after unregistering it" }
    }
    if ($lock) { $lock.Dispose(); $lock = $null }

    # 4. Files. Each folder is checked again just before it goes: nothing is deleted through a link.
    if (Test-Path -LiteralPath $InstallRoot) {
        if (Test-IsLink $InstallRoot) { throw "$InstallRoot became a link or junction; not deleting through it" }
        if ($RemoveLogs) { Remove-Item -LiteralPath $InstallRoot -Recurse -Force; $done.Add('folder-deleted'); Write-Output "deleted $InstallRoot" }
        else {
            foreach ($d in 'bin', 'state') {
                $p = Join-Path $InstallRoot $d
                if (Test-Path -LiteralPath $p) {
                    if (Test-IsLink $p) { throw "$p became a link or junction; not deleting through it" }
                    Remove-Item -LiteralPath $p -Recurse -Force
                    $done.Add("$d-deleted")
                }
            }
            $logDir = Join-Path $InstallRoot 'logs'
            if (Test-Path -LiteralPath $logDir) {
                # A reader holding the file, or a full disk, costs the receipt, not the removal.
                $rec = [ordered]@{ t = [DateTime]::UtcNow.ToString('s', $Inv) + 'Z'; local = [DateTime]::Now.ToString('s', $Inv); host = $env:COMPUTERNAME; by = $me.Name; action = 'uninstall'; bundleHash = $bundleHash }
                $bytes = [Text.UTF8Encoding]::new($false).GetBytes(($rec | ConvertTo-Json -Compress) + [Environment]::NewLine)
                $written = $false
                for ($try = 1; $try -le 3 -and -not $written; $try++) {
                    try {
                        $fs = [IO.FileStream]::new((Join-Path $logDir 'install.jsonl'), [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]'ReadWrite, Delete')
                        try { $fs.Write($bytes, 0, $bytes.Length); $written = $true } finally { $fs.Dispose() }
                    } catch { if ($try -lt 3) { Start-Sleep -Milliseconds 500 } else { Write-Output "note: receipt not written: $($_.Exception.Message)" } }
                }
                Write-Output "deleted $InstallRoot\bin and \state; kept $InstallRoot\logs"
            } else { Write-Output "deleted $InstallRoot\bin and \state (there was no logs folder to keep)" }
        }
    }

    # 5. Registry, under the same lock file the installer honours.
    $regOk = $true
    if ($hasBlock) {
        $rl = $null
        try {
            $rlPath = "$reg.sbp.lock"
            if (Test-Path -LiteralPath $rlPath) {
                for ($i = 0; $i -lt 10 -and -not $rl; $i++) {
                    try { $rl = [IO.File]::Open($rlPath, 'Open', 'ReadWrite', 'None') } catch { Start-Sleep -Seconds 1 }
                }
                if (-not $rl) { throw "$rlPath is held by another writer for 10 s" }
            }
            Copy-Item -LiteralPath $reg -Destination "$reg.before-wifi-watchdog-removal.bak" -Force
            Set-RegistryBlock $reg ''
            $done.Add('registry-updated')
            Write-Output "removed the wifi-watchdog block from $reg (backup beside it)"
        } catch { $regOk = $false; Write-Output "registry: not updated ($($_.Exception.Message)); remove the wifi-watchdog block by hand" }
        finally { if ($rl) { $rl.Dispose() } }
    }
    Stop-Uninstall $(if ($regOk) { 'REMOVED' } else { 'REMOVED-REGISTRY-NOT-UPDATED' }) $(if ($regOk) { 0 } else { 1 })
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    if ($lock) { $lock.Dispose(); $lock = $null }
    $t = Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName -ErrorAction SilentlyContinue
    $g = Get-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -ErrorAction SilentlyContinue
    $adNow = if ($ad) { Get-AdapterStatus $ad.Name } else { 'not found' }
    Write-Output "after the error: task $TaskPath$TaskName $(if ($t) { "state=$($t.State)" } else { 'not registered' }); task $TaskPath$GuardName $(if ($g) { "state=$($g.State)" } else { 'not registered' }); wifi adapter $adNow"
    Write-Output "completed before the error: $(if ($done.Count) { $done -join ', ' } else { 'nothing' })"
    Stop-Uninstall 'FAIL' 1
} finally {
    if ($lock) { $lock.Dispose() }
}
