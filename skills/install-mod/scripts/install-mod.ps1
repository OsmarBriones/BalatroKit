<#
.SYNOPSIS
  Links (or copies) a mod for local testing into Balatro's Mods folder or an r2modman
  profile, removes it, or shows the newest Lovely log.
.DESCRIPTION
  Without -Profile the target is the game's own Mods folder (BALATRO_MODS_DIR or the
  platform default). With -Profile it is <r2modman data>/Balatro/profiles/<Profile>/mods,
  the folder r2modman passes to Lovely with --mod-dir. A link keeps the profile in step
  with the working copy: saved edits apply on the next game start, with no deploy step.
.EXAMPLE
  powershell -File external/BalatroKit/skills/install-mod/scripts/install-mod.ps1 -ModPath .
  powershell -File ... -ModPath . -Copy
  powershell -File ... -ModPath . -Profile Debug
  powershell -File ... -ModPath . -Remove [-Profile Debug]
  powershell -File ... -Log [-Profile Debug]
#>
[CmdletBinding()]
param(
  [string]$ModPath = '.',
  [switch]$Copy,
  [switch]$Remove,
  [switch]$Log,
  # r2modman profile to install into instead of the game's own Mods folder (e.g. Debug).
  [string]$Profile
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

function Get-R2ProfileDir([string]$name) {
  $data = if ($env:R2MODMAN_DATA_DIR) { $env:R2MODMAN_DATA_DIR }
          elseif ($IsMacOS) { Join-Path $HOME 'Library/Application Support/r2modmanPlus-local' }
          elseif ($IsLinux) { Join-Path $HOME '.config/r2modmanPlus-local' }
          else { Join-Path $env:APPDATA 'r2modmanPlus-local' }
  return Join-Path $data "Balatro/profiles/$name"
}

function Get-ModId([string]$dir) {
  foreach ($file in Get-ChildItem -Path $dir -Filter '*.json' -File) {
    try { $meta = Get-Content $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { continue }
    if ($meta.main_file) { return $meta.id }
  }
  throw 'No Steamodded metadata file found in the mod folder.'
}

if ($Profile) {
  $profileDir = Get-R2ProfileDir $Profile
  if (-not (Test-Path $profileDir)) {
    Write-Warning "r2modman profile '$Profile' for Balatro not found at '$profileDir'. Create it in r2modman (game Balatro, profile '$Profile', install Steamodded), or set R2MODMAN_DATA_DIR if r2modman uses another data folder."
    exit 1
  }
  $modsDir = Join-Path $profileDir 'mods'
  New-Item -ItemType Directory -Path $modsDir -Force | Out-Null
} else {
  $modsDir = Get-ModsDir
  if (-not (Test-Path $modsDir)) {
    Write-Warning "Mods folder not found at '$modsDir'. Install Lovely and Steamodded and run the game once, or set BALATRO_MODS_DIR."
    exit 1
  }
}

if ($Log) {
  $logDir = Join-Path $modsDir 'lovely/log'
  $latest = Get-ChildItem -Path $logDir -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $latest) { Write-Warning "No Lovely log found in '$logDir'."; exit 1 }
  Write-Host "== $($latest.FullName)"
  Get-Content $latest.FullName -Tail 200
  exit 0
}

$mod = (Resolve-Path $ModPath).Path

$id = Get-ModId $mod
$target = Join-Path $modsDir $id

if (Test-Path $target) {
  $item = Get-Item $target -Force
  # Delete a link itself, never what it points to.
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
