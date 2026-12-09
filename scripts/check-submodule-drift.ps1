<#
.SYNOPSIS
  Lists which BalatroKit revision each mod in the workspace pins, and which ones are behind origin.
.EXAMPLE
  pwsh -File BalatroKit/scripts/check-submodule-drift.ps1 -Workspace ..
#>
param([string]$Workspace = (Join-Path $PSScriptRoot '../..'))

$kit = Join-Path $Workspace 'BalatroKit'
git -C $kit fetch origin --quiet 2>$null
$latest = (git -C $kit rev-parse origin/main 2>$null)
if (-not $latest) { $latest = git -C $kit rev-parse HEAD }

foreach ($mod in Get-ChildItem -Path $Workspace -Directory -Filter 'Balatro-*') {
  $line = git -C $mod.FullName submodule status external/BalatroKit 2>$null
  if (-not $line) { Write-Host "$($mod.Name): no BalatroKit submodule" -ForegroundColor Yellow; continue }
  $pinned = ($line.Trim() -replace '^[-+U ]', '').Split(' ')[0]
  if ($pinned -eq $latest) { Write-Host "$($mod.Name): up to date" -ForegroundColor Green }
  else { Write-Host "$($mod.Name): pins $($pinned.Substring(0, 7)), latest is $($latest.Substring(0, 7))" -ForegroundColor Yellow }
}
