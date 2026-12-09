<#
.SYNOPSIS
  Links (or copies) a mod into Balatro's Mods folder for local testing, removes it, or shows the newest Lovely log.
.EXAMPLE
  pwsh -File external/BalatroKit/skills/install-mod/scripts/install-mod.ps1 -ModPath .
  pwsh -File ... -ModPath . -Copy
  pwsh -File ... -ModPath . -Remove
  pwsh -File ... -Log
#>
[CmdletBinding()]
param(
  [string]$ModPath = '.',
  [switch]$Copy,
  [switch]$Remove,
  [switch]$Log
)

$ErrorActionPreference = 'Stop'

function Get-ModsDir {
  if ($env:BALATRO_MODS_DIR) { return $env:BALATRO_MODS_DIR }
  if ($IsMacOS) { return Join-Path $HOME 'Library/Application Support/Balatro/Mods' }
  if ($IsLinux) {
    return Join-Path $HOME '.local/share/Steam/steamapps/compatdata/2379780/pfx/drive_c/users/steamuser/AppData/Roaming/Balatro/Mods'
  }
  return Join-Path $env:APPDATA 'Balatro/Mods'
}

$modsDir = Get-ModsDir
if (-not (Test-Path $modsDir)) {
  Write-Warning "Mods folder not found at '$modsDir'. Install Lovely and Steamodded and run the game once, or set BALATRO_MODS_DIR."
  exit 1
}

if ($Log) {
  $logDir = Join-Path $modsDir 'lovely/log'
  $latest = Get-ChildItem -Path $logDir -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $latest) { Write-Warning "No Lovely log found in '$logDir'."; exit 1 }
  Write-Host "== $($latest.FullName)"
  Get-Content $latest.FullName -Tail 200 -Encoding UTF8
  exit 0
}

$mod = (Resolve-Path $ModPath).Path
$metaFile = Get-ChildItem -Path $mod -Filter '*.json' -File |
  Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).main_file } | Select-Object -First 1
if (-not $metaFile) { Write-Error 'No Steamodded metadata file found in the mod folder.' }
$id = (Get-Content $metaFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).id
$target = Join-Path $modsDir $id

if (Test-Path $target) {
  $item = Get-Item $target -Force
  if ($item.LinkType) { $item.Delete() } else { Remove-Item $target -Recurse -Force }
  Write-Host "Removed $target"
}
if ($Remove) { exit 0 }

if ($Copy) {
  & (Join-Path $PSScriptRoot '../../package-mod/scripts/package-mod.ps1') -ModPath $mod
  if ($LASTEXITCODE -ne 0) { exit 1 }
  Expand-Archive -Path (Join-Path $mod "dist/$id.zip") -DestinationPath $modsDir -Force
  Write-Host "Copied packaged $id into $modsDir"
} else {
  try {
    New-Item -ItemType SymbolicLink -Path $target -Target $mod | Out-Null
  } catch {
    if ($IsWindows -or $env:OS -eq 'Windows_NT') {
      # Junctions need no admin rights or Developer Mode.
      New-Item -ItemType Junction -Path $target -Target $mod | Out-Null
    } else { throw }
  }
  Write-Host "Linked $target -> $mod (edits apply on the next game start)."
}
