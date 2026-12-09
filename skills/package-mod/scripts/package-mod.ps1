<#
.SYNOPSIS
  Validates a Balatro (Steamodded) mod and packages it as dist/<id>.zip.
.DESCRIPTION
  Checks the metadata file, required docs, localization, 1x/2x asset pairs and
  Lua syntax (when luajit or luac is available). With -DryRun it validates
  without writing the zip. Exit code 1 when a check fails.
.EXAMPLE
  pwsh -File external/BalatroKit/skills/package-mod/scripts/package-mod.ps1 -ModPath .
#>
[CmdletBinding()]
param(
  [string]$ModPath = '.',
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$mod = (Resolve-Path $ModPath).Path
$errors = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Fail([string]$message) { $errors.Add($message) }
function Warn([string]$message) { $warnings.Add($message) }

# --- Metadata --------------------------------------------------------------
$metaFiles = Get-ChildItem -Path $mod -Filter '*.json' -File |
  Where-Object { $_.Name -notin @('package.json', 'package-lock.json') }
$meta = $null
$metaFile = $null
foreach ($file in $metaFiles) {
  try {
    $candidate = Get-Content $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($candidate.PSObject.Properties.Name -contains 'main_file') { $meta = $candidate; $metaFile = $file; break }
  } catch { Fail "Invalid JSON in $($file.Name): $($_.Exception.Message)" }
}

if (-not $meta) {
  Fail 'No Steamodded metadata file (a top-level .json with main_file) was found.'
} else {
  foreach ($field in 'id', 'name', 'author', 'description', 'prefix', 'main_file', 'version') {
    if (-not $meta.$field) { Fail "Metadata field '$field' is missing or empty in $($metaFile.Name)." }
  }
  if ($meta.id -and $meta.id -in @('Steamodded', 'Lovely', 'Balatro')) { Fail "Metadata id '$($meta.id)' is reserved." }
  if ($meta.id -and $metaFile.BaseName -ne $meta.id) { Warn "Metadata file name '$($metaFile.Name)' does not match id '$($meta.id)'." }
  if ($meta.prefix -and $meta.prefix -notmatch '^[a-z][a-z0-9_]{1,11}$') { Fail "Prefix '$($meta.prefix)' must be lowercase letters, digits or _ (2-12 chars)." }
  if ($meta.version -and $meta.version -notmatch '^\d+\.\d+\.\d+[A-Za-z0-9~\-.]*$') { Fail "Version '$($meta.version)' must be major.minor.patch[rev]." }
  if ($meta.author -and $meta.author -isnot [System.Array]) { Fail "Metadata 'author' must be a list." }
  if ($meta.description -and $meta.description.Length -gt 250) { Warn 'Description is longer than 250 characters.' }
  if ($meta.main_file -and -not (Test-Path (Join-Path $mod $meta.main_file))) { Fail "main_file '$($meta.main_file)' does not exist." }
  if (-not ($meta.dependencies | Where-Object { $_ -like 'Steamodded*' })) { Warn "Dependencies do not declare Steamodded." }

  # Prefix must be unique across sibling mods in the workspace.
  $workspace = Split-Path $mod -Parent
  foreach ($sibling in Get-ChildItem -Path $workspace -Directory -ErrorAction SilentlyContinue) {
    if ($sibling.FullName -eq $mod) { continue }
    foreach ($other in Get-ChildItem -Path $sibling.FullName -Filter '*.json' -File -ErrorAction SilentlyContinue) {
      try {
        $otherMeta = Get-Content $other.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($otherMeta.main_file -and $otherMeta.prefix -eq $meta.prefix) { Fail "Prefix '$($meta.prefix)' is already used by $($sibling.Name)." }
      } catch { }
    }
  }
}

# --- Docs --------------------------------------------------------------------
foreach ($doc in 'README.md', 'CHANGELOG.md', 'ARCHITECTURE.md') {
  if (-not (Test-Path (Join-Path $mod $doc))) { Fail "$doc is missing." }
}
$readme = Join-Path $mod 'README.md'
if ((Test-Path $readme) -and -not (Select-String -Path $readme -Pattern '^## Issues & Bug Reports' -Quiet)) {
  Fail "README.md has no '## Issues & Bug Reports' section."
}
$changelog = Join-Path $mod 'CHANGELOG.md'
if ((Test-Path $changelog) -and -not (Select-String -Path $changelog -Pattern '^## \[Unreleased\]' -Quiet)) {
  Warn "CHANGELOG.md has no '## [Unreleased]' section."
}
if (-not (Test-Path (Join-Path $mod 'localization/en-us.lua')) -and -not (Test-Path (Join-Path $mod 'localization/default.lua'))) {
  Warn 'No localization/en-us.lua: every player-visible string should be localized.'
}

# --- Assets: every 1x file needs a 2x twin of exactly double size --------------
$oneX = [System.IO.Path]::GetFullPath((Join-Path $mod 'assets/1x'))
$twoX = Join-Path $mod 'assets/2x'
if (Test-Path $oneX) {
  Add-Type -AssemblyName System.Drawing -ErrorAction SilentlyContinue
  $canMeasure = [bool]('System.Drawing.Image' -as [type])
  foreach ($image in Get-ChildItem -Path $oneX -File -Recurse) {
    # Substring, not [IO.Path]::GetRelativePath: Windows PowerShell 5.1 lacks it.
    $relative = $image.FullName.Substring($oneX.Length).TrimStart('\', '/')
    $twin = Join-Path $twoX $relative
    if (-not (Test-Path $twin)) { Fail "assets/2x/$relative is missing (twin of assets/1x/$relative)."; continue }
    if ($canMeasure -and $image.Extension -eq '.png') {
      try {
        $a = [System.Drawing.Image]::FromFile($image.FullName)
        $b = [System.Drawing.Image]::FromFile($twin)
        if ($b.Width -ne 2 * $a.Width -or $b.Height -ne 2 * $a.Height) {
          Fail "assets/2x/$relative is $($b.Width)x$($b.Height); expected $(2 * $a.Width)x$(2 * $a.Height)."
        }
        $a.Dispose(); $b.Dispose()
      } catch { Warn "Could not measure $relative ($($_.Exception.Message))." }
    }
  }
  if (-not $canMeasure) { Warn 'Image sizes were not checked (System.Drawing unavailable on this platform).' }
}

# --- Lua syntax --------------------------------------------------------------
$luaCompiler = Get-Command luajit, luac -ErrorAction SilentlyContinue | Select-Object -First 1
$luaFiles = Get-ChildItem -Path $mod -Filter '*.lua' -File -Recurse |
  Where-Object { $_.FullName -notmatch '[\\/](external|\.paws|dist|tests)[\\/]' }
if ($luaCompiler) {
  foreach ($file in $luaFiles) {
    $arguments = if ($luaCompiler.Name -like 'luajit*') { @('-bl', $file.FullName) } else { @('-p', $file.FullName) }
    $output = & $luaCompiler.Source @arguments 2>&1
    if ($LASTEXITCODE -ne 0) { Fail "Lua syntax error in $($file.Name): $output" }
  }
} else {
  Warn 'luajit/luac not found: Lua syntax was not checked.'
}

# --- Report -----------------------------------------------------------------
foreach ($w in $warnings) { Write-Warning $w }
if ($errors.Count -gt 0) {
  foreach ($e in $errors) { Write-Host "ERROR: $e" -ForegroundColor Red }
  Write-Host "$($errors.Count) check(s) failed." -ForegroundColor Red
  exit 1
}
Write-Host "All checks passed for $($meta.id) $($meta.version)." -ForegroundColor Green
if ($DryRun) { exit 0 }

# --- Package ----------------------------------------------------------------
$dist = Join-Path $mod 'dist'
$staging = Join-Path $dist $meta.id
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory -Path $staging -Force | Out-Null

$include = @($metaFile.Name, $meta.main_file, 'src', 'localization', 'assets', 'lovely', 'lovely.toml', 'config.lua', 'README.md', 'CHANGELOG.md', 'LICENSE')
foreach ($item in $include) {
  $source = Join-Path $mod $item
  if (Test-Path $source) {
    $target = Join-Path $staging $item
    New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force | Out-Null
    Copy-Item $source $target -Recurse -Force
  }
}

$zip = Join-Path $dist "$($meta.id).zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $staging -DestinationPath $zip
Remove-Item $staging -Recurse -Force
Write-Host "Packaged $zip" -ForegroundColor Green
