<#
.SYNOPSIS
  Applies the BalatroKit mod template to a folder (normally a PAWS project just created by paws-setup)
  and links BalatroKit as the submodule external/BalatroKit.
.DESCRIPTION
  Does not create the GitHub repository and does not push: paws-setup does that after the person's explicit yes.
  Existing files are never overwritten. When the r2modman test profile (-TestProfile, default
  Debug) exists for Balatro, the new mod is linked into it through install-mod.
.EXAMPLE
  pwsh -File BalatroKit/skills/create-mod/scripts/create-mod.ps1 -ModPath Balatro_Mods/Balatro-LuckyCat `
    -ModName LuckyCat -Prefix lcat -Description "A joker that ..."
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$ModPath,
  [Parameter(Mandatory)][ValidatePattern('^[A-Z][A-Za-z0-9]+$')][string]$ModName,
  [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]{1,11}$')][string]$Prefix,
  [Parameter(Mandatory)][ValidateLength(1, 250)][string]$Description,
  [string]$DisplayName,
  [string]$KitUrl = 'https://github.com/OsmarBriones/BalatroKit.git',
  [string]$TestProfile = 'Debug'
)

$ErrorActionPreference = 'Stop'
$templateRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../../template')).Path
if (-not (Test-Path $ModPath)) { New-Item -ItemType Directory -Path $ModPath | Out-Null }
$mod = (Resolve-Path $ModPath).Path

# LuckyCat -> lucky_cat ; display name defaults to "Lucky Cat".
$id = ($ModName -creplace '(?<=[a-z0-9])([A-Z])', '_$1').ToLowerInvariant()
if (-not $DisplayName) { $DisplayName = $ModName -creplace '(?<=[a-z0-9])([A-Z])', ' $1' }
$repoName = "Balatro-$ModName"

$tokens = @{
  '__MOD_ID__'      = $id
  '__MOD_NAME__'    = $DisplayName
  '__PREFIX__'      = $Prefix
  '__DESCRIPTION__' = $Description.Replace('"', '\"')
  '__REPO_NAME__'   = $repoName
}
function Expand-Tokens([string]$text) {
  foreach ($key in $tokens.Keys) { $text = $text.Replace($key, $tokens[$key]) }
  return $text
}

# UTF-8 without BOM on every PowerShell: Windows PowerShell 5.1's Set-Content writes the ANSI code page.
function Write-Utf8NoBom([string]$Path, [string]$Text) {
  [System.IO.File]::WriteAllText($Path, $Text, [System.Text.UTF8Encoding]::new($false))
}

$binary = @('.png', '.jpg', '.ogg', '.wav', '.ttf')
foreach ($file in Get-ChildItem -Path $templateRoot -File -Recurse -Force) {
  # Substring, not [IO.Path]::GetRelativePath: Windows PowerShell 5.1 (.NET Framework) lacks it.
  $relative = $file.FullName.Substring($templateRoot.Length).TrimStart('\', '/')
  $target = Join-Path $mod (Expand-Tokens $relative)
  if (Test-Path $target) {
    if ($file.Name -eq '.gitignore') {
      # PAWS creates its own .gitignore first: add the template's entries it lacks instead of skipping them.
      $existing = @(Get-Content $target -Encoding UTF8)
      $missing = @(Get-Content $file.FullName -Encoding UTF8 | Where-Object { $_ -and $existing -notcontains $_ })
      if ($missing.Count -gt 0) {
        $text = (Get-Content $target -Raw -Encoding UTF8).TrimEnd() + "`n" + ($missing -join "`n") + "`n"
        Write-Utf8NoBom $target $text
        Write-Host "Added to existing .gitignore: $($missing -join ', ')"
      }
      continue
    }
    Write-Host "Kept existing $relative"; continue
  }
  New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force | Out-Null
  if ($binary -contains $file.Extension.ToLowerInvariant()) {
    Copy-Item $file.FullName $target
  } else {
    Write-Utf8NoBom $target (Expand-Tokens (Get-Content $file.FullName -Raw -Encoding UTF8))
  }
}

Push-Location $mod
try {
  if (-not (Test-Path '.git')) { git init -b main | Out-Null }
  if (-not (Test-Path 'external/BalatroKit')) {
    git submodule add $KitUrl external/BalatroKit
  }
  if ($TestProfile) {
    # Like RepoKit's PostBuild: only when the profile exists; a missing one is a warning, not a failure.
    & (Join-Path $PSScriptRoot '../../install-mod/scripts/install-mod.ps1') -ModPath $mod -Profile $TestProfile
  }
  Write-Host "Mod '$DisplayName' ($id, prefix $Prefix) is ready in $mod." -ForegroundColor Green
  Write-Host 'Next: luacheck . && busted, then the PAWS definition phase.'
} finally {
  Pop-Location
}
