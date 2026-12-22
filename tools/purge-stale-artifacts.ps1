<#
.SYNOPSIS
    Fleet reference dry-run-by-default data-purge & retention script.
.DESCRIPTION
    Pairs generated-data roots with a fail-closed pinned allowlist and rolling version
    retention. Defaults to DRY-RUN; pass -Execute to delete matched stale artifacts.
    See doctrine/pattern-data-purge-strategy-2026-12.md.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Root,
    [int]$CurrentVersion = 1,
    [int]$KeepRenderVersions = 3,
    [int]$KeepCacheVersions = 2,
    [double]$MinFreeGiB = 150.0,
    [string[]]$PinnedExact = @(),
    [string[]]$ProtectedNameRegex = @(
        "final_champ",
        "HANDOFF",
        "w4_audit",
        "distill_report",
        "error_decomposition",
        "sheets_summary",
        "before_after_showcase",
        "manifest"
    ),
    [string]$DriveLetter = "C",
    [switch]$Execute
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Root)) {
    throw "Root path does not exist: $Root"
}

$PinnedSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$PinnedExact, [System.StringComparer]::OrdinalIgnoreCase)
$ProtectedPattern = ($ProtectedNameRegex -join "|")
$minCacheVer = $CurrentVersion - $KeepCacheVersions
$minRenderVer = $CurrentVersion - $KeepRenderVersions
$candidates = New-Object System.Collections.Generic.List[object]

function Add-Candidate([System.IO.FileSystemInfo]$item, [string]$reason) {
    if ($item.PSIsContainer) {
        $bytes = (Get-ChildItem -LiteralPath $item.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    } else {
        $bytes = $item.Length
    }
    if ($null -eq $bytes) { $bytes = 0 }
    $candidates.Add([pscustomobject]@{
        Path   = $item.FullName
        Name   = $item.Name
        IsDir  = $item.PSIsContainer
        MB     = [math]::Round($bytes / 1MB, 2)
        Bytes  = [int64]$bytes
        Reason = $reason
    })
}

# 1. Stale scratch/temp/dev directories and old render directories
Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    if ($PinnedSet.Contains($_.Name)) { return }
    if ($_.Name -match "^_v(\d+)_.*(w2_dev|tmp)" -and ([int]$matches[1] -lt $CurrentVersion)) {
        Add-Candidate $_ "stale dev/tmp scratch dir (v$($matches[1]) < v$CurrentVersion)"
    }
    elseif ($_.Name -match "^v(\d+)_full_jpg$" -and ([int]$matches[1] -lt $minRenderVer)) {
        Add-Candidate $_ "old render dir (v$($matches[1]) < v$minRenderVer)"
    }
}

# 2. Stale intermediate caches / extra dumps / old surrogates
Get-ChildItem -LiteralPath $Root -File -ErrorAction SilentlyContinue | ForEach-Object {
    if ($PinnedSet.Contains($_.Name)) { return }
    if ($ProtectedPattern -and ($_.Name -match $ProtectedPattern)) { return }

    if ($_.Name -match "^_v(\d+)_(cache|w1_state|p2_cache|stage1_cache)\.npz$" -and ([int]$matches[1] -lt $minCacheVer)) {
        Add-Candidate $_ "old intermediate cache (v$($matches[1]) < v$minCacheVer)"
    }
    elseif ($_.Name -match "^v(\d+)_chall_.*_(extra|w2_out)\.npz$" -and ([int]$matches[1] -lt $minCacheVer)) {
        Add-Candidate $_ "old challenger dump (v$($matches[1]) < v$minCacheVer)"
    }
    elseif ($_.Name -match "^_v(\d+)_acr_surrogate\.pkl$" -and ([int]$matches[1] -lt $minCacheVer)) {
        Add-Candidate $_ "old surrogate pkl (v$($matches[1]) < v$minCacheVer)"
    }
    elseif ($_.Name -match "^v(\d+)_wave3_synth_state\.npz$" -and ([int]$matches[1] -lt $minCacheVer)) {
        Add-Candidate $_ "old wave3 synth state (v$($matches[1]) < v$minCacheVer)"
    }
}

$totalBytes = ($candidates | Measure-Object Bytes -Sum).Sum
if ($null -eq $totalBytes) { $totalBytes = 0 }
$totalGB = [math]::Round($totalBytes / 1GB, 2)
$freeBefore = [math]::Round((Get-PSDrive -Name $DriveLetter).Free / 1GB, 2)

Write-Host "=== Fleet Data Purge Audit (mode=$(if ($Execute) { 'EXECUTE' } else { 'DRY-RUN' })) ==="
Write-Host "Root=$Root | Current=v$CurrentVersion | KeepRender>=v$minRenderVer | KeepCache>=v$minCacheVer | MinFree=${MinFreeGiB}GiB"
Write-Host "Candidates: $($candidates.Count) items | Reclaimable: $totalGB GiB | ${DriveLetter}: Free before: $freeBefore GiB"
$candidates | Sort-Object Bytes -Descending | Select-Object -First 25 Name, MB, Reason | Format-Table -AutoSize

if ($Execute -and $candidates.Count -gt 0) {
    $removed = 0
    foreach ($c in $candidates) {
        try {
            if ($c.IsDir) {
                Remove-Item -LiteralPath $c.Path -Recurse -Force -ErrorAction Stop
            } else {
                Remove-Item -LiteralPath $c.Path -Force -ErrorAction Stop
            }
            $removed++
        } catch {
            Write-Warning "Skipped locked/unremovable item $($c.Path): $_"
        }
    }
    $freeAfter = [math]::Round((Get-PSDrive -Name $DriveLetter).Free / 1GB, 2)
    Write-Host "EXECUTED: Removed $removed/$($candidates.Count) items | ${DriveLetter}: Free after: $freeAfter GiB (delta +$([math]::Round($freeAfter - $freeBefore, 2)) GiB)"
    if ($freeAfter -lt $MinFreeGiB) {
        Write-Warning "FREE SPACE BELOW FLOOR: ${freeAfter} GiB < ${MinFreeGiB} GiB"
        exit 2
    }
} elseif (-not $Execute) {
    Write-Host "DRY-RUN complete. Pass -Execute to reclaim $totalGB GiB."
}
