#Requires -Version 7.1
<#
.SYNOPSIS
    Installs or upgrades the Wi-Fi watchdog on THIS mini as the SYSTEM task \Fleet\WifiWatchdog, or runs the
    owner's live recovery test. Without -Apply it is a dry run: every check runs and the plan is printed, and
    nothing on the machine changes.

.DESCRIPTION
    Install (-Apply):
      1. Checks: elevation, pwsh 7, the bundle against manifest.json (a copy over Wi-Fi can arrive truncated), the
         install folder (absent, or owned by SYSTEM or Administrators with no other writer), the RZ616 adapter
         (its exact name, else the single matching card), the NetAdapter cmdlets, ping, netsh and icacls.
      2. Creates C:\ProgramData\WifiWatchdog with inheritance off: SYSTEM and Administrators full control;
         Authenticated Users may list the folder and read logs\, nothing else. bin\ and state\ are SYSTEM and
         Administrators only, so no other account can write, or hold open, a file the SYSTEM task uses.
      3. Copies wifi-watchdog.ps1, test-guard.ps1 and config.json (an existing config.json is kept unless
         -ResetConfig) through a temporary file, checks the hash and swaps it in, so a run that starts during an
         upgrade reads the old file or the new one, never half of one. When the configured adapter name is not
         found, the adapter's actual name is written into bin\config.json.
      4. Makes Administrators the owner of the whole tree, resets every permission below the root to inherit, and
         verifies the result: no link or junction, no owner or writer but SYSTEM and Administrators.
      5. Registers the task from XML, in place (a run in progress finishes on the old copy): every minute plus at
         boot, SYSTEM, highest, IgnoreNew, 5-minute limit, start when available, RunOnlyIfNetworkAvailable false
         (the network is down exactly when the task is needed).
      6. Runs it once and prints the log lines and the last result.
      7. Puts the entry from REGISTRY-ENTRY.md in ~\.claude\machine\SCHEDULED-TASK-REGISTRY.md (a backup goes
         beside it), replacing older copies of the block, and appends a receipt with the installing account and
         the bundle hash to logs\install.jsonl.
    Installing changes no adapter setting and does not touch the network: the ssh session that runs it stays up.

    Test (-TestRecovery -Apply), for an installed watchdog whose test-guard.ps1 matches this bundle:
      Registers the one-shot SYSTEM task \Fleet\WifiWatchdog-TestGuard for about 6 minutes later, then creates
      state\force-recovery.request. Within a minute the watchdog task restarts the Wi-Fi adapter once. That drops
      the network for about 10-30 seconds, so an ssh session over Wi-Fi drops with it. The restart itself runs in the
      SYSTEM task, not in the ssh session, so it completes. The guard then deletes an unconsumed request and checks
      the link. If Wi-Fi is silent it first schedules a restart of the mini 7 minutes out (unless -NoGuardReboot),
      then re-enables a disabled adapter and waits for Wi-Fi: 90 s, and while that restart is its own, until a minute
      before it fires. If Wi-Fi answers it cancels that restart; otherwise the restart goes ahead. A restart that was
      already scheduled before the guard ran is left alone. It removes itself either way.

.PARAMETER Apply             Make the changes. Needs an elevated shell; an ssh key login of an admin account is
                             already elevated.
.PARAMETER TestRecovery      Run the live test on an installed watchdog instead of installing.
.PARAMETER NoGuardReboot     With -TestRecovery: the guard only re-enables the adapter and never reboots.
.PARAMETER ResetConfig       Replace an existing (possibly edited) config.json with the bundled one.
.PARAMETER SkipRegistryEntry Leave ~\.claude\machine\SCHEDULED-TASK-REGISTRY.md alone.
.PARAMETER InstallRoot       A full local path whose last folder is WifiWatchdog. Default C:\ProgramData\WifiWatchdog,
                             the only root -Apply accepts (other roots are for dry runs and tests).
.PARAMETER PwshPath          The pwsh.exe the SYSTEM task runs; with -Apply it must be under Program Files.
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [switch]$TestRecovery,
    [switch]$NoGuardReboot,
    [switch]$ResetConfig,
    [switch]$SkipRegistryEntry,
    [string]$InstallRoot = 'C:\ProgramData\WifiWatchdog',
    [string]$PwshPath = 'C:\Program Files\PowerShell\7\pwsh.exe'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Inv = [Globalization.CultureInfo]::InvariantCulture
$TaskPath = '\Fleet\'
$TaskName = 'WifiWatchdog'
$GuardName = 'WifiWatchdog-TestGuard'
$InstallFiles = @('wifi-watchdog.ps1', 'test-guard.ps1', 'config.json')
$BundleFiles = $InstallFiles + @('Install-WifiWatchdog.ps1', 'Uninstall-WifiWatchdog.ps1', 'REGISTRY-ENTRY.md')
$Sys32 = Join-Path $env:SystemRoot 'System32'
$SidSystem = 'S-1-5-18'; $SidAdmins = 'S-1-5-32-544'; $SidAuthUsers = 'S-1-5-11'
$script:Fails = 0
$script:Phase = 'checks'     # the step an install is in, printed and receipted if it fails
$script:Copied = @()

$mode = if ($Apply) { 'APPLY' } else { 'DRY-RUN' }
$action = if ($TestRecovery) { 'test-recovery' } else { 'install' }

# ---------------------------------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------------------------------

function Write-Check([string]$Name, [string]$Result, [string]$Detail) {
    Write-Output ('check {0,-20} {1,-4} {2}' -f $Name, $Result, $Detail)
    if ($Result -eq 'FAIL') { $script:Fails++ }
}
function Stop-Install([string]$Result, [int]$Code) {
    Write-Output "WIFI-WATCHDOG-INSTALL-END $env:COMPUTERNAME action=$action mode=$mode result=$Result"
    exit $Code
}
function Get-Sha256([string]$Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function ConvertTo-XmlText([string]$s) { [Security.SecurityElement]::Escape($s) }

# One short fingerprint of the whole bundle: SHA-256 over the sorted "name=SHA256" lines, first 16 hex digits.
# Deploy-WifiWatchdog.ps1 prints the same value for the copy it sends, so both ends can be compared.
function Get-BundleHash([System.Collections.IDictionary]$FileHashes) {
    $names = [string[]]@($FileHashes.Keys)
    [Array]::Sort($names, [StringComparer]::Ordinal)
    $text = ($names | ForEach-Object { "$_=$(([string]$FileHashes[$_]).ToUpperInvariant())" }) -join "`n"
    return ([Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($text)))).Substring(0, 16)
}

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

function Invoke-Icacls([string[]]$IcaclsArgs) {
    $out = & (Join-Path $Sys32 'icacls.exe') @IcaclsArgs 2>&1
    if ($LASTEXITCODE -ne 0) { throw "icacls $($IcaclsArgs -join ' ') failed ($LASTEXITCODE): $(($out | Out-String).Trim())" }
}

# Never written through a link: before the tree is verified (a failed first install), the root, logs\ or the receipt
# file could be a link someone planted, which would point this admin write somewhere else. Printed instead.
function Write-Receipt([hashtable]$Data) {
    try {
        $rec = [ordered]@{ t = [DateTime]::UtcNow.ToString('s', $Inv) + 'Z'; local = [DateTime]::Now.ToString('s', $Inv); host = $env:COMPUTERNAME; by = [Security.Principal.WindowsIdentity]::GetCurrent().Name }
        foreach ($k in $Data.Keys) { $rec[$k] = $Data[$k] }
        $json = $rec | ConvertTo-Json -Compress -Depth 5
        if (-not (Test-Path -LiteralPath $LogDir)) { Write-Output "note: receipt not written: $LogDir does not exist"; Write-Output "receipt: $json"; return }
        $file = Join-Path $LogDir 'install.jsonl'
        foreach ($p in @($InstallRoot, $LogDir, $file)) {
            $it = Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
            if ($it -and ($it.Attributes -band [IO.FileAttributes]::ReparsePoint)) { Write-Output "note: receipt not written: $p is a link"; Write-Output "receipt: $json"; return }
        }
        $bytes = [Text.UTF8Encoding]::new($false).GetBytes($json + [Environment]::NewLine)
        $fs = [IO.FileStream]::new($file, [IO.FileMode]::Append, [IO.FileAccess]::Write, [IO.FileShare]'ReadWrite, Delete')
        try { $fs.Write($bytes, 0, $bytes.Length) } finally { $fs.Dispose() }
    } catch { Write-Output "note: receipt not written: $($_.Exception.Message)" }
}

# Times are written with the invariant culture: a custom format follows the culture's calendar (th-TH counts years
# from 543 BC) and its time separator (fi-FI writes 00.00.00), and Task Scheduler accepts neither.
function Get-WatchdogTaskXml {
    $start = (Get-Date).Date.ToString('s', $Inv)
    $cmdArgs = "-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Bin\wifi-watchdog.ps1`""
    $desc = "Wi-Fi self-recovery for the RZ616 stall (associated, no traffic). Every minute: ping the Wi-Fi gateway; after 3 failed checks, disable and enable the Wi-Fi adapter, rate-limited. Log $LogDir\watchdog.jsonl. Owner entry: ~\.claude\machine\SCHEDULED-TASK-REGISTRY.md."
    @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Author>machine owner (Install-WifiWatchdog.ps1)</Author>
    <Description>$(ConvertTo-XmlText $desc)</Description>
    <URI>$TaskPath$TaskName</URI>
  </RegistrationInfo>
  <Triggers>
    <TimeTrigger>
      <Repetition>
        <Interval>PT1M</Interval>
        <StopAtDurationEnd>false</StopAtDurationEnd>
      </Repetition>
      <StartBoundary>$start</StartBoundary>
      <Enabled>true</Enabled>
    </TimeTrigger>
    <BootTrigger>
      <Delay>PT1M</Delay>
      <Enabled>true</Enabled>
    </BootTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>S-1-5-18</UserId>
      <RunLevel>HighestAvailable</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <DisallowStartOnRemoteAppSession>false</DisallowStartOnRemoteAppSession>
    <UseUnifiedSchedulingEngine>true</UseUnifiedSchedulingEngine>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT5M</ExecutionTimeLimit>
    <Priority>5</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>$(ConvertTo-XmlText $PwshPath)</Command>
      <Arguments>$(ConvertTo-XmlText $cmdArgs)</Arguments>
      <WorkingDirectory>$(ConvertTo-XmlText $Bin)</WorkingDirectory>
    </Exec>
  </Actions>
</Task>
"@
}

function Get-GuardTaskXml([datetime]$At, [bool]$Reboot) {
    $cmdArgs = "-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Bin\test-guard.ps1`"" + $(if ($Reboot) { ' -Reboot' } else { '' })
    @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Author>machine owner (Install-WifiWatchdog.ps1 -TestRecovery)</Author>
    <Description>One-shot safety net for a Wi-Fi watchdog recovery test: deletes an unconsumed test request, re-enables the Wi-Fi adapter, reboots if Wi-Fi is still silent, then removes itself.</Description>
    <URI>$TaskPath$GuardName</URI>
  </RegistrationInfo>
  <Triggers>
    <TimeTrigger>
      <StartBoundary>$($At.ToString('s', $Inv))</StartBoundary>
      <EndBoundary>$($At.AddMinutes(30).ToString('s', $Inv))</EndBoundary>
      <Enabled>true</Enabled>
    </TimeTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>S-1-5-18</UserId>
      <RunLevel>HighestAvailable</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <DeleteExpiredTaskAfter>PT0S</DeleteExpiredTaskAfter>
    <Enabled>true</Enabled>
    <ExecutionTimeLimit>PT10M</ExecutionTimeLimit>
    <Priority>5</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>$(ConvertTo-XmlText $PwshPath)</Command>
      <Arguments>$(ConvertTo-XmlText $cmdArgs)</Arguments>
      <WorkingDirectory>$(ConvertTo-XmlText $Bin)</WorkingDirectory>
    </Exec>
  </Actions>
</Task>
"@
}

# A folder that already exists is used only if SYSTEM or Administrators own it and nobody else can write to it: any
# signed-in account can create a folder under C:\ProgramData and would then control what the SYSTEM task runs.
function Test-RootIsOurs {
    try {
        if (-not (Test-Path -LiteralPath $InstallRoot)) { return @{ Result = 'OK'; Detail = 'absent (fresh install)' } }
        $i = Get-Item -LiteralPath $InstallRoot -Force
        if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { return @{ Result = 'FAIL'; Detail = 'is a link or junction; refusing' } }
        if (-not $i.PSIsContainer) { return @{ Result = 'FAIL'; Detail = 'is a file, not a folder' } }
        $owner = Get-OwnerSid $InstallRoot
        if ($owner -notin $SidSystem, $SidAdmins) { return @{ Result = 'FAIL'; Detail = "owned by $(ConvertTo-AccountName $owner), not SYSTEM or Administrators: another account created it. Delete the folder, then install again." } }
        $w = @(Get-ForeignWriters $InstallRoot)
        if ($w) { return @{ Result = 'FAIL'; Detail = "other accounts can write to it ($(($w | ForEach-Object { ConvertTo-AccountName $_ }) -join ', ')). Delete the folder, then install again." } }
        return @{ Result = 'OK'; Detail = "present, owned by $(ConvertTo-AccountName $owner), no other writer (upgrade)" }
    } catch { return @{ Result = 'FAIL'; Detail = "cannot read its owner or permissions: $($_.Exception.Message)" } }
}

# The root's own permissions, set before anything is created inside it so that children inherit them. A fresh install
# creates the folder itself and fails if it appeared since the checks; until the lockdown, any account may add to a
# new folder under C:\ProgramData, so a fresh folder that holds anything afterwards is refused. An upgrade checks the
# existing folder's owner and writers again, here, just before it is used.
function Set-InstallRoot([bool]$Fresh) {
    if ($Fresh) { New-Item -ItemType Directory -Path $InstallRoot | Out-Null }   # no -Force: a folder that appeared meanwhile fails here
    else {
        $again = Test-RootIsOurs
        if ($again.Result -ne 'OK' -or $again.Detail -like 'absent*') { throw "the install folder changed since the checks: $($again.Detail)" }
    }
    Invoke-Icacls @($InstallRoot, '/inheritance:r', '/grant:r', "*${SidSystem}:(OI)(CI)F", "*${SidAdmins}:(OI)(CI)F", "*${SidAuthUsers}:RX", '/C', '/Q')
    foreach ($ace in (Get-Acl -LiteralPath $InstallRoot).Access) {
        $sid = Get-AceSid $ace
        if ($sid -notin $SidSystem, $SidAdmins, $SidAuthUsers) { Invoke-Icacls @($InstallRoot, '/remove:g', "*$sid", '/C', '/Q') }
    }
    if ($Fresh) {
        $kids = @(Get-ChildItem -LiteralPath $InstallRoot -Force)
        if ($kids) { throw "another account put $($kids.Count) item(s) in the new folder before it was locked down ($(($kids | ForEach-Object Name) -join ', ')). Delete $InstallRoot, then install again." }
    }
    foreach ($d in $Bin, $StateDir, $LogDir) { if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }
}

# Replaces Destination with Source by one rename, so a reader sees the old file or the new one, never neither.
function Move-Replace([string]$Source, [string]$Destination) {
    for ($i = 1; ; $i++) {
        try { [IO.File]::Move($Source, $Destination, $true); return }
        catch { if ($i -ge 5) { throw }; Start-Sleep -Seconds 1 }
    }
}

# Through a temporary file, hash-checked, then swapped in.
function Copy-BundleFile([string]$Source, [string]$Destination, [string]$Sha256) {
    $tmp = "$Destination.new"
    Copy-Item -LiteralPath $Source -Destination $tmp -Force
    if ((Get-Sha256 $tmp) -ne $Sha256) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; throw "hash mismatch after copying $(Split-Path $Source -Leaf)" }
    Move-Replace $tmp $Destination
    if ((Get-Sha256 $Destination) -ne $Sha256) { throw "hash mismatch in place for $(Split-Path $Destination -Leaf)" }
}

# Windows can rename the adapter (a driver reinstall makes "Wi-Fi 3" of "Wi-Fi 2"): the name found goes into the config.
function Set-ConfigAlias([string]$Path, [string]$Name) {
    $c = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -AsHashtable
    $c['adapterAlias'] = $Name
    $tmp = "$Path.new"
    [IO.File]::WriteAllText($tmp, ($c | ConvertTo-Json -Depth 5), [Text.UTF8Encoding]::new($false))
    if ((Get-Content -LiteralPath $tmp -Raw | ConvertFrom-Json).adapterAlias -ne $Name) { throw 'config.json did not take the adapter name' }
    Move-Replace $tmp $Path
}

# bin\ after the copy: exactly the installed files, each matching the bundle (config.json may differ, but must parse).
function Test-BinContents([System.Collections.IDictionary]$FileHashes) {
    $problems = @()
    foreach ($i in @(Get-ChildItem -LiteralPath $Bin -Force)) {
        if ($i.Name -notin $InstallFiles) { $problems += "bin\$($i.Name) is not part of the bundle"; continue }
        if ($i.Name -ne 'config.json' -and (Get-Sha256 $i.FullName) -ne $FileHashes[$i.Name]) { $problems += "bin\$($i.Name) does not match the bundle" }
    }
    foreach ($f in $InstallFiles) { if (-not (Test-Path -LiteralPath (Join-Path $Bin $f) -PathType Leaf)) { $problems += "bin\$f is missing" } }
    try { [void](Get-Content -LiteralPath (Join-Path $Bin 'config.json') -Raw -ErrorAction Stop | ConvertFrom-Json) } catch { $problems += 'bin\config.json does not parse' }
    return @($problems)
}

# A task principal given as a name or a SID; true only for LocalSystem (S-1-5-18), whatever the display language.
function Test-IsSystemPrincipal([string]$UserId) {
    if ($UserId -eq $SidSystem) { return $true }
    try { return ([Security.Principal.NTAccount]$UserId).Translate([Security.Principal.SecurityIdentifier]).Value -eq $SidSystem } catch { return $false }
}

function Set-InstallOwnership {
    Invoke-Icacls @($InstallRoot, '/setowner', "*$SidAdmins", '/T', '/C', '/L', '/Q')
    Invoke-Icacls @((Join-Path $InstallRoot '*'), '/reset', '/T', '/C', '/L', '/Q')
    Invoke-Icacls @($LogDir, '/grant', "*${SidAuthUsers}:(OI)(CI)RX", '/C', '/Q')
}

# The whole tree: no link, junction or second hard link; owner SYSTEM or Administrators; no other writer; bin\ and
# state\ grant nothing to anyone else; inheritance off at the root. Before the copy, the installing account counts as
# trusted too (an elevated administrator's files, such as a receipt, may be owned by that account until the ownership
# step); after it, only SYSTEM and Administrators do.
function Test-InstallTree([string[]]$AlsoTrusted = @()) {
    $trusted = @($SidSystem, $SidAdmins) + @($AlsoTrusted)
    $problems = [System.Collections.Generic.List[string]]::new()
    $items = @(Get-Item -LiteralPath $InstallRoot -Force) + @(Get-ChildItem -LiteralPath $InstallRoot -Recurse -Force)
    foreach ($i in $items) {
        $rel = $i.FullName.Substring($InstallRoot.Length).TrimStart('\'); if (-not $rel) { $rel = '(root)' }
        if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { $problems.Add("$rel is a link or junction"); continue }
        if (-not $i.PSIsContainer -and [string]$i.LinkType -eq 'HardLink') { $problems.Add("$rel has another hard link") }
        $owner = Get-OwnerSid $i.FullName
        if ($owner -notin $trusted) { $problems.Add("$rel owned by $(ConvertTo-AccountName $owner)") }
        $w = @(Get-ForeignWriters $i.FullName | Where-Object { $_ -notin $AlsoTrusted })
        if ($w) { $problems.Add("$rel writable by $(($w | ForEach-Object { ConvertTo-AccountName $_ }) -join ',')") }
        if ($rel -match '^(bin|state)(\\|$)') {
            $others = @((Get-Acl -LiteralPath $i.FullName).Access | ForEach-Object { Get-AceSid $_ } | Where-Object { $_ -notin $trusted } | Select-Object -Unique)
            if ($others) { $problems.Add("$rel grants access to $(($others | ForEach-Object { ConvertTo-AccountName $_ }) -join ',')") }
        }
    }
    if (-not (Get-Acl -LiteralPath $InstallRoot).AreAccessRulesProtected) { $problems.Add('inheritance is on at the root') }
    return @($problems)
}

# Markers alone on their lines, as Set-RegistryBlock reads them: prose that quotes a marker is not the block.
function Get-RegistryBlock {
    $t = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'REGISTRY-ENTRY.md') -Raw
    $m = [regex]::Match($t, '(?ms)^<!-- wifi-watchdog:begin -->[ \t]*\r?\n.*?^<!-- wifi-watchdog:end -->[ \t]*(?=\r?$)')
    if ($m.Success) { return $m.Value } else { return $null }
}

# Adds or replaces (Block given) or removes (Block empty) the marked wifi-watchdog block. Keeps the file's BOM, or its
# absence, and its newline style; every existing copy of the block goes first, so duplicates collapse into one. Only a
# marker alone on its line counts: a line that quotes one in prose is left as it is. A file whose markers do not pair
# up is refused rather than guessed at. The result goes through a temporary file and one rename, so a crash leaves the
# old file or the new one; a file that is a link is refused, because the rename would replace the link instead of
# editing what it points to. (Same function in Uninstall-WifiWatchdog.ps1; the tests check the two are identical.)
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

function Update-OwnerRegistry {
    $reg = Join-Path $env:USERPROFILE '.claude\machine\SCHEDULED-TASK-REGISTRY.md'
    if (-not (Test-Path -LiteralPath $reg)) { return @{ Ok = $false; Text = "skipped: $reg not found; add the block from REGISTRY-ENTRY.md there by hand" } }
    $block = Get-RegistryBlock
    if (-not $block) { return @{ Ok = $false; Text = 'skipped: REGISTRY-ENTRY.md has no marked block' } }
    $lockPath = "$reg.sbp.lock"
    $lock = $null
    if (Test-Path -LiteralPath $lockPath) {
        for ($i = 0; $i -lt 10 -and -not $lock; $i++) {
            try { $lock = [IO.File]::Open($lockPath, 'Open', 'ReadWrite', 'None') } catch { Start-Sleep -Seconds 1 }
        }
        if (-not $lock) { return @{ Ok = $false; Text = "skipped: $lockPath held by another writer for 10 s; add the block by hand" } }
    }
    try {
        $before = Get-Sha256 $reg
        # The backup is the file as it was before the first install; an upgrade keeps it rather than overwrite it.
        $bak = "$reg.before-wifi-watchdog.bak"
        $bakNote = if (Test-Path -LiteralPath $bak) { 'kept' } else { Copy-Item -LiteralPath $reg -Destination $bak; 'made' }
        Set-RegistryBlock $reg $block
        $verb = if ((Get-Sha256 $reg) -eq $before) { 'unchanged' } else { 'updated' }
        return @{ Ok = $true; Text = "$verb in $reg (backup from before the first install, $bakNote`: $(Split-Path $bak -Leaf))" }
    } catch { return @{ Ok = $false; Text = "failed: $($_.Exception.Message)" } }
    finally { if ($lock) { $lock.Dispose() } }
}

# ---------------------------------------------------------------------------------------------------
# Checks (every mode)
# ---------------------------------------------------------------------------------------------------
Write-Output "WIFI-WATCHDOG-INSTALL-BEGIN $env:COMPUTERNAME action=$action mode=$mode"

# The uninstaller deletes this folder and the installer re-permissions everything below it: it must be a full local
# path whose last folder is WifiWatchdog.
$full = $null
try { if ([IO.Path]::IsPathFullyQualified($InstallRoot)) { $full = [IO.Path]::GetFullPath($InstallRoot).TrimEnd('\') } } catch { }
if (-not $full -or $full -notmatch '^[A-Za-z]:\\(.+\\)?WifiWatchdog$') {
    Write-Check 'install-root' 'FAIL' "-InstallRoot must be a full local path whose last folder is WifiWatchdog (got '$InstallRoot')"
    Stop-Install 'FAIL' 1
}
$InstallRoot = $full
$Bin = Join-Path $InstallRoot 'bin'
$StateDir = Join-Path $InstallRoot 'state'
$LogDir = Join-Path $InstallRoot 'logs'

# What -Apply changes is only ever the standard folder, which the watchdog, the uninstaller and -Status all assume, run
# by a pwsh that only administrators can replace.
$defaultRoot = Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'WifiWatchdog'
if ($Apply -and $InstallRoot -ne $defaultRoot) { Write-Check 'install-root' 'FAIL' "-Apply installs only to $defaultRoot (got $InstallRoot); other roots are for dry runs and tests" }

$me = [Security.Principal.WindowsIdentity]::GetCurrent()
$elevated = ([Security.Principal.WindowsPrincipal]$me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Check 'elevated' $(if ($elevated) { 'OK' } elseif ($Apply) { 'FAIL' } else { 'WARN' }) "$($me.Name)$(if (-not $elevated) { ' (needed for -Apply)' })"
$pwshFull = try { [IO.Path]::GetFullPath($PwshPath) } catch { '' }
$pfRoot = [IO.Path]::GetFullPath($env:ProgramFiles).TrimEnd('\') + '\'
$pwshTrusted = $pwshFull.StartsWith($pfRoot, [StringComparison]::OrdinalIgnoreCase)
Write-Check 'pwsh7' $(if (-not (Test-Path -LiteralPath $PwshPath -PathType Leaf)) { 'FAIL' } elseif ($Apply -and -not $pwshTrusted) { 'FAIL' } elseif (-not $pwshTrusted) { 'WARN' } else { 'OK' }) "$PwshPath$(if (-not $pwshTrusted) { " (not under $pfRoot; -Apply refuses it, since the SYSTEM task runs it)" })"

$manifest = $null
$fileHashes = [ordered]@{}
$bundleHash = '-'
try { $manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw | ConvertFrom-Json -AsHashtable } catch { }
if (-not $manifest -or -not $manifest.files) { Write-Check 'bundle-integrity' 'FAIL' 'manifest.json missing or unreadable beside this script' }
else {
    $bad = @()
    foreach ($f in $BundleFiles) {
        $p = Join-Path $PSScriptRoot $f
        if (-not (Test-Path -LiteralPath $p)) { $bad += "$f(missing)"; continue }
        $fileHashes[$f] = Get-Sha256 $p
        if (-not $manifest.files.ContainsKey($f) -or $manifest.files[$f] -ne $fileHashes[$f]) { $bad += "$f(hash)" }
    }
    if (-not $bad) { $bundleHash = Get-BundleHash $fileHashes }
    Write-Check 'bundle-integrity' $(if ($bad) { 'FAIL' } else { 'OK' }) $(if ($bad) { "mismatch: $($bad -join ' ')" } else { "$($BundleFiles.Count) files match manifest.json ($($manifest.version)); bundle hash $bundleHash" })
}

$rootCheck = Test-RootIsOurs
Write-Check 'install-root' $rootCheck.Result "${InstallRoot}: $($rootCheck.Detail)"

# The adapter: the configured name exactly, else the single card whose description matches. Never a wildcard.
$cfgSource = if (-not $ResetConfig -and (Test-Path -LiteralPath (Join-Path $Bin 'config.json'))) { Join-Path $Bin 'config.json' } else { Join-Path $PSScriptRoot 'config.json' }
$alias = 'Wi-Fi 2'; $pattern = 'RZ616|MediaTek|MT79'
try {
    $c = Get-Content -LiteralPath $cfgSource -Raw | ConvertFrom-Json
    if ($c.adapterAlias) { $alias = [string]$c.adapterAlias }
    if ($c.adapterDescriptionPattern) { try { [void][regex]::new([string]$c.adapterDescriptionPattern); $pattern = [string]$c.adapterDescriptionPattern } catch { } }
} catch { }
$aliasFix = $null
$ad = $null
$allAd = @(Get-NetAdapter -ErrorAction SilentlyContinue)
if ($alias -match '[\*\?\[\]]') { Write-Check 'wifi-adapter' 'FAIL' "adapterAlias '$alias' contains a wildcard character; the NetAdapter cmdlets would act on every match. Give the exact name." }
else {
    $named = @($allAd | Where-Object { $_.Name -eq $alias })
    if ($named.Count -eq 1) {
        if ($named[0].InterfaceDescription -match $pattern) { $ad = $named[0] }
        else { Write-Check 'wifi-adapter' 'FAIL' "the adapter named '$alias' is not a card matching '$pattern' ($($named[0].InterfaceDescription))" }
    } else {
        $cands = @($allAd | Where-Object { $_.Virtual -ne $true -and $_.InterfaceDescription -match $pattern -and ($_.NdisPhysicalMedium -eq 9 -or [string]$_.Status -eq 'Disabled') })
        if ($cands.Count -eq 1) { $ad = $cands[0]; $aliasFix = [string]$ad.Name }
        elseif ($cands.Count -gt 1) { Write-Check 'wifi-adapter' 'FAIL' "no adapter named '$alias', and $($cands.Count) cards match '$pattern' ($(($cands | ForEach-Object Name) -join ', ')); set adapterAlias to one exact name" }
        else { Write-Check 'wifi-adapter' 'FAIL' "no adapter named '$alias' or matching '$pattern'" }
    }
    if ($ad) {
        Write-Check 'wifi-adapter' 'OK' ("alias=$($ad.Name) status=$($ad.Status) driver=$($ad.DriverVersionString) desc=$($ad.InterfaceDescription)" +
            $(if ($aliasFix) { "; no adapter is named '$alias', so '$aliasFix' will be written into bin\config.json" } else { '' }))
    }
}
$cmdOk = @(Get-Command Disable-NetAdapter, Enable-NetAdapter, Get-NetConnectionProfile -ErrorAction SilentlyContinue).Count -eq 3
Write-Check 'netadapter-cmdlets' $(if ($cmdOk) { 'OK' } else { 'FAIL' }) 'Disable-NetAdapter, Enable-NetAdapter, Get-NetConnectionProfile'
$toolsOk = (Test-Path (Join-Path $Sys32 'PING.EXE')) -and (Test-Path (Join-Path $Sys32 'netsh.exe')) -and (Test-Path (Join-Path $Sys32 'icacls.exe'))
Write-Check 'system-tools' $(if ($toolsOk) { 'OK' } else { 'FAIL' }) 'PING.EXE, netsh.exe, icacls.exe'
$other = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { (-not $ad -or $_.Name -ne $ad.Name) -and $_.Status -eq 'Up' })
Write-Check 'other-network-path' 'INFO' $(if ($other) { "up: $(($other | ForEach-Object Name) -join ', ')" } else { 'none: Wi-Fi is the only path (expected on the minis)' })
$task = Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName -ErrorAction SilentlyContinue
$installedScript = try { if (Test-Path -LiteralPath (Join-Path $Bin 'wifi-watchdog.ps1')) { Get-Sha256 (Join-Path $Bin 'wifi-watchdog.ps1') } else { $null } } catch { 'unreadable' }
Write-Check 'existing-install' 'INFO' $(if ($task) { "task $TaskPath$TaskName state=$($task.State) user=$($task.Principal.UserId); installed script $(if ($installedScript -eq $fileHashes['wifi-watchdog.ps1']) { 'matches the bundle' } elseif ($installedScript) { 'differs from the bundle (upgrade)' } else { 'missing' })" } else { 'none (fresh install)' })
$xml = Get-WatchdogTaskXml
try {
    $sb0 = ([xml]$xml).Task.Triggers.TimeTrigger.StartBoundary
    if ($sb0 -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$' -or [Math]::Abs([int]$sb0.Substring(0, 4) - [DateTime]::Now.Year) -gt 1) { throw "StartBoundary '$sb0' is not an ISO time this year" }
    Write-Check 'task-xml' 'OK' "well-formed; start $sb0; RunOnlyIfNetworkAvailable=false; SYSTEM; PT1M; IgnoreNew; PT5M limit"
} catch { Write-Check 'task-xml' 'FAIL' $_.Exception.Message }

# ---------------------------------------------------------------------------------------------------
# Live test of an installed watchdog
# ---------------------------------------------------------------------------------------------------
if ($TestRecovery) {
    $pre = @()
    if (-not $task) { $pre += 'the watchdog task is not installed' }
    elseif ([string]$task.State -eq 'Disabled') { $pre += 'the watchdog task is disabled' }
    $installedGuard = Join-Path $Bin 'test-guard.ps1'
    if (-not (Test-Path -LiteralPath $installedGuard)) { $pre += "test-guard.ps1 missing in $Bin" }
    elseif ($fileHashes['test-guard.ps1'] -and (Get-Sha256 $installedGuard) -ne $fileHashes['test-guard.ps1']) { $pre += 'the installed test-guard.ps1 differs from this bundle; install this bundle first, so the guard that runs is the one described here' }
    $g0 = Get-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -ErrorAction SilentlyContinue
    if ($g0) { $pre += "a test guard is already registered ($TaskPath$GuardName, state $($g0.State)): a test is under way, or a guard was left behind. Wait for it to finish, or remove it, then try again" }
    $st = Join-Path $StateDir 'state.json'
    if (Test-Path -LiteralPath $st) {
        try {
            $s = Get-Content -LiteralPath $st -Raw | ConvertFrom-Json
            $next = [long]$s.nextRecoveryAllowedUnix
            if ($next -gt [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) { $pre += "a recovery ran recently; the watchdog holds new ones until $([DateTimeOffset]::FromUnixTimeSeconds($next).LocalDateTime.ToString('HH:mm:ss', $Inv))" }
            if ($s.recoveryInProgress) { $pre += 'a recovery is in progress' }
        } catch { }
    }
    foreach ($p in $pre) { Write-Check 'test-precondition' 'FAIL' $p }
    $guardAt = (Get-Date).AddMinutes(6)
    $guardXml = Get-GuardTaskXml $guardAt (-not $NoGuardReboot)
    Write-Output ''
    Write-Output 'PLAN (test-recovery):'
    Write-Output "  1. register one-shot SYSTEM task $TaskPath$GuardName at $($guardAt.ToString('HH:mm:ss', $Inv)) (expires 30 min later): delete an unconsumed request; if Wi-Fi is silent, $(if ($NoGuardReboot) { 're-enable a disabled Wi-Fi adapter and never reboot' } else { 'schedule a restart 7 min out before touching the adapter, re-enable a disabled Wi-Fi adapter, and cancel that restart if Wi-Fi answers before it is due (a restart already scheduled on this mini is left alone, and counted on)' }); then unregister itself"
    Write-Output "  2. create $StateDir\force-recovery.request; the next watchdog run (within a minute) restarts the Wi-Fi adapter once"
    Write-Output '  3. expect the network, and any ssh session over it, to drop for about 10-30 s; reconnect after 2-3 minutes and read -Status'
    if ($script:Fails -gt 0) { Stop-Install 'FAIL' 1 }
    if (-not $Apply) { Write-Output 'DRY-RUN: nothing changed. Add -Apply to run the test.'; Stop-Install 'DRY-RUN-OK' 0 }
    # The guard first, then the request: a request never exists without its guard. If either step fails, nothing
    # stays armed.
    $requestWritten = $false
    try {
        Register-ScheduledTask -Xml $guardXml -TaskName $GuardName -TaskPath $TaskPath -Force | Out-Null
        [IO.File]::WriteAllText((Join-Path $StateDir 'force-recovery.request'), "requested by $($me.Name) at $([DateTime]::Now.ToString('s', $Inv))", [Text.UTF8Encoding]::new($false))
        $requestWritten = $true
    } catch {
        $err = $_.Exception.Message
        Write-Output "ERROR: $err"
        if (-not $requestWritten) {
            Unregister-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -Confirm:$false -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath (Join-Path $StateDir 'force-recovery.request') -Force -ErrorAction SilentlyContinue
            Write-Output "nothing is armed: the guard task is $(if (Get-ScheduledTask -TaskPath $TaskPath -TaskName $GuardName -ErrorAction SilentlyContinue) { 'STILL registered; remove it by hand' } else { 'not registered' }) and no request is pending"
        }
        Write-Receipt @{ action = 'test-recovery'; error = $err; bundleHash = $bundleHash }
        Stop-Install 'FAIL' 1
    }
    Write-Receipt @{ action = 'test-recovery'; guardAt = $guardAt.ToString('s', $Inv); guardReboot = (-not $NoGuardReboot); bundleHash = $bundleHash }
    Write-Output "TEST ARMED: guard at $($guardAt.ToString('HH:mm:ss', $Inv)); recovery within about a minute. This session may now drop."
    Stop-Install 'TEST-ARMED' 0
}

# ---------------------------------------------------------------------------------------------------
# Install / upgrade
# ---------------------------------------------------------------------------------------------------
$keepConfig = (Test-Path -LiteralPath (Join-Path $Bin 'config.json')) -and -not $ResetConfig
# A kept config.json must parse: the check after the copy refuses one that does not, by then with the scripts replaced.
if ($keepConfig) {
    $keptOk = try { [void](Get-Content -LiteralPath (Join-Path $Bin 'config.json') -Raw -ErrorAction Stop | ConvertFrom-Json); $true } catch { $false }
    Write-Check 'kept-config' $(if ($keptOk) { 'OK' } else { 'FAIL' }) $(if ($keptOk) { "$Bin\config.json is kept and parses" } else { "$Bin\config.json is kept on upgrade but does not parse: fix it, or add -ResetConfig to replace it with the bundled one" })
}
Write-Output ''
Write-Output 'PLAN (install):'
Write-Output "  1. $(if ($rootCheck.Detail -like 'absent*') { 'create' } else { 'keep' }) $InstallRoot with inheritance off: SYSTEM + Administrators full control, Authenticated Users list it and read logs\ only; bin\ and state\ SYSTEM + Administrators only"
Write-Output "  2. copy $($InstallFiles -join ', ') to $Bin through hash-checked temporary files$(if ($keepConfig) { ' (keeping the existing config.json)' })$(if ($aliasFix) { "; write adapterAlias '$aliasFix' into config.json" })"
Write-Output '  3. owner Administrators on the whole tree, every permission below the root reset to inherit; verify no link and no other writer'
Write-Output "  4. register $TaskPath$TaskName in place (a run in progress finishes on the old copy) from this XML:"
$xml -split "`n" | ForEach-Object { Write-Output "       $($_.TrimEnd())" }
Write-Output '  5. run it once and show the log'
Write-Output "  6. $(if ($SkipRegistryEntry) { 'leave the owner registry alone (-SkipRegistryEntry)' } else { "put the REGISTRY-ENTRY.md block in $env:USERPROFILE\.claude\machine\SCHEDULED-TASK-REGISTRY.md (backup beside it)" }); receipt to $LogDir\install.jsonl"
if ($script:Fails -gt 0) { Stop-Install 'FAIL' 1 }
if (-not $Apply) { Write-Output 'DRY-RUN: nothing changed. Add -Apply to install.'; Stop-Install 'DRY-RUN-OK' 0 }

try {
    # A task or guard under these names that does not run as SYSTEM is not ours.
    $script:Phase = 'remove-foreign-tasks'
    foreach ($n in $TaskName, $GuardName) {
        $t0 = Get-ScheduledTask -TaskPath $TaskPath -TaskName $n -ErrorAction SilentlyContinue
        if ($t0 -and -not (Test-IsSystemPrincipal ([string]$t0.Principal.UserId))) {
            Unregister-ScheduledTask -TaskPath $TaskPath -TaskName $n -Confirm:$false
            Write-Output "removed $TaskPath${n}: it ran as '$($t0.Principal.UserId)', not SYSTEM"
        }
    }
    $script:Phase = 'install-folder'
    Set-InstallRoot ($rootCheck.Detail -like 'absent*')
    # The tree as found, before anything is copied into it: an upgrade must not write into a tree someone changed.
    $script:Phase = 'tree-check-before-copy'
    $problems = @(Test-InstallTree @($me.User.Value))
    if ($problems) { throw "the install folder failed its permission check before the copy: $($problems -join '; '). Delete $InstallRoot, then install again." }
    # A copy cut off in an earlier run can leave <file>.new in bin\ (beside a kept config.json, say); the check above
    # vouched for it, and it goes before the check after the copy would refuse it as not part of the bundle.
    foreach ($f in $InstallFiles) { Remove-Item -LiteralPath (Join-Path $Bin "$f.new") -Force -ErrorAction SilentlyContinue }
    $script:Phase = 'copy'
    foreach ($f in $InstallFiles) {
        $dst = Join-Path $Bin $f
        if ($f -eq 'config.json' -and $keepConfig) {
            if ((Get-Sha256 $dst) -ne $fileHashes[$f]) { Write-Output 'note: kept the existing config.json, which differs from the bundled one (-ResetConfig replaces it)' }
            continue
        }
        Copy-BundleFile (Join-Path $PSScriptRoot $f) $dst $fileHashes[$f]
        $script:Copied += $f
    }
    $script:Phase = 'config-alias'
    if ($aliasFix) { Set-ConfigAlias (Join-Path $Bin 'config.json') $aliasFix; Write-Output "config: adapterAlias set to '$aliasFix'" }
    $script:Phase = 'ownership'
    Set-InstallOwnership
    $script:Phase = 'tree-check-after-copy'
    $problems = @(Test-InstallTree) + @(Test-BinContents $fileHashes)
    if ($problems) { throw "the install folder failed its check after the copy: $($problems -join '; ')" }
    Write-Output "acl: $InstallRoot inheritance off; bin\ and state\ SYSTEM + Administrators only; logs\ readable by Authenticated Users; no link, no other owner or writer; bin\ holds exactly the bundle's files"

    $script:Phase = 'register-task'
    Register-ScheduledTask -Xml $xml -TaskName $TaskName -TaskPath $TaskPath -Force | Out-Null
    Enable-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName | Out-Null
    $t = Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName
    Write-Output ("task: {0}{1} state={2} user={3} logon={4} run={5} networkRequired={6}" -f $t.TaskPath, $t.TaskName, $t.State, $t.Principal.UserId, $t.Principal.LogonType, $t.Principal.RunLevel, $t.Settings.RunOnlyIfNetworkAvailable)

    # The first run: a run counts once LastRunTime has moved and the task is neither running nor queued. A minute
    # trigger that fires meanwhile is a run too. A launch Task Scheduler refuses because an instance is running
    # (IgnoreNew) also moves LastRunTime and sets 0x800710E0, so: an instance of the old definition is let finish
    # first, State is read before the run info, and polling goes on while the result says running or refused.
    $script:Phase = 'first-run'
    $log = Join-Path $LogDir 'watchdog.jsonl'
    $before = try { if (Test-Path -LiteralPath $log) { @(Get-Content -LiteralPath $log -ErrorAction Stop).Count } else { 0 } } catch { 0 }
    $idleBy = (Get-Date).AddSeconds(300)
    while ([string](Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName).State -in 'Running', 'Queued' -and (Get-Date) -lt $idleBy) { Start-Sleep -Seconds 3 }
    $run0 = (Get-ScheduledTaskInfo -TaskPath $TaskPath -TaskName $TaskName).LastRunTime
    Start-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName
    $deadline = (Get-Date).AddSeconds(90)
    do {
        Start-Sleep -Seconds 3
        $state = [string](Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName).State
        $info = Get-ScheduledTaskInfo -TaskPath $TaskPath -TaskName $TaskName
        $ran = $info.LastRunTime -and $info.LastRunTime -ne $run0
        # 0x41301: still running; 0x800710E0: a launch refused while an instance ran.
        $busy = $state -in 'Running', 'Queued' -or $info.LastTaskResult -in 0x41301, 0x800710E0u
    } while ((-not $ran -or $busy) -and (Get-Date) -lt $deadline)
    # 0x41303: has not run yet.
    $observed = $ran -and -not $busy -and $info.LastTaskResult -ne 0x41303
    Write-Output ('first run: {0} lastRun={1} lastResult=0x{2:X} nextRun={3}' -f $(if ($observed) { 'finished' } else { 'NOT OBSERVED within 90 s' }), $(if ($info.LastRunTime) { $info.LastRunTime.ToString('s', $Inv) } else { '-' }), $info.LastTaskResult, $(if ($info.NextRunTime) { $info.NextRunTime.ToString('s', $Inv) } else { '-' }))
    # Authenticated Users may read the log, so one of them can hold it open: the log is shown if it can be read.
    try { if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -ErrorAction Stop | Select-Object -Skip $before | ForEach-Object { Write-Output "log: $_" } } }
    catch { Write-Output "log: not readable now ($($_.Exception.Message)); read it with -Status" }

    $script:Phase = 'registry'
    $reg = if ($SkipRegistryEntry) { @{ Ok = $false; Text = 'skipped (-SkipRegistryEntry)' } } else { Update-OwnerRegistry }
    Write-Output "registry: $($reg.Text)"
    $script:Phase = 'receipt'
    Write-Receipt @{ action = 'install'; version = $manifest.version; bundleHash = $bundleHash; scriptSha256 = $fileHashes['wifi-watchdog.ps1']; taskXmlSha256 = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($xml))); copied = $script:Copied; adapterAlias = $(if ($aliasFix) { $aliasFix } else { $alias }); firstRunObserved = $observed; firstRunResult = ('0x{0:X}' -f $info.LastTaskResult); registry = $reg.Text }
    $firstOk = $observed -and ($info.LastTaskResult -in 0, 2)
    $result = if (-not $firstOk) { 'INSTALLED-FIRST-RUN-ERROR' } elseif ($SkipRegistryEntry) { 'INSTALLED-REGISTRY-SKIPPED' } elseif (-not $reg.Ok) { 'INSTALLED-NO-REGISTRY' } else { 'INSTALLED' }
    if ($result -eq 'INSTALLED-FIRST-RUN-ERROR') { Write-Output 'The task is installed, but its first run was not seen to finish with 0x0 or 0x2: read -Status in a few minutes before relying on it.' }
    if ($result -eq 'INSTALLED-NO-REGISTRY') { Write-Output 'The watchdog is installed and running, but its registry entry is missing: add the block from REGISTRY-ENTRY.md by hand.' }
    Stop-Install $result $(if ($result -in 'INSTALLED', 'INSTALLED-REGISTRY-SKIPPED') { 0 } else { 1 })
} catch {
    $err = $_.Exception.Message
    Write-Output "ERROR during $($script:Phase): $err"
    Write-Output "files copied before the error: $(if ($script:Copied) { $script:Copied -join ', ' } else { 'none' })"
    $t = Get-ScheduledTask -TaskPath $TaskPath -TaskName $TaskName -ErrorAction SilentlyContinue
    Write-Output "task after the error: $(if ($t) { "$TaskPath$TaskName state=$($t.State)" } else { "$TaskPath$TaskName not registered" })"
    Write-Receipt @{ action = 'install'; error = $err; phase = $script:Phase; copied = $script:Copied; bundleHash = $bundleHash }
    Stop-Install 'FAIL' 1
}
