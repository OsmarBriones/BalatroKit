<#
.SYNOPSIS
  Prepares a release of a Balatro mod: validates, promotes the changelog, syncs the version, commits and tags.
.DESCRIPTION
  Production (-Version X.Y.Z): moves [Unreleased] to [X.Y.Z] - date in CHANGELOG.md, sets "version" in the
  metadata, commits "Release vX.Y.Z" and creates tag vX.Y.Z.
  Staging (-Candidate N): leaves the changelog and version alone and tags vX.Y.Z-rc.N on the current commit.
  Nothing is pushed unless -Push is given: pushing the tag starts the release workflow, which is outward-facing.
.EXAMPLE
  pwsh -File external/BalatroKit/skills/publish-mod/scripts/publish-mod.ps1 -ModPath . -Version 1.2.0
  pwsh -File ... -ModPath . -Version 1.2.0 -Candidate 1 -Push
#>
[CmdletBinding()]
param(
  [string]$ModPath = '.',
  [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version,
  [int]$Candidate = 0,
  [switch]$Push
)

$ErrorActionPreference = 'Stop'
# UTF-8 without BOM on every PowerShell: Windows PowerShell 5.1's Set-Content writes the ANSI code page.
function Write-Utf8NoBom([string]$Path, [string]$Text) {
  [System.IO.File]::WriteAllText($Path, $Text, [System.Text.UTF8Encoding]::new($false))
}
$mod = (Resolve-Path $ModPath).Path
Push-Location $mod
try {
  if (git status --porcelain) { throw 'The working tree has uncommitted changes. Commit or stash them first.' }

  $tag = if ($Candidate -gt 0) { "v$Version-rc.$Candidate" } else { "v$Version" }
  if (git tag --list $tag) { throw "Tag $tag already exists." }

  if ($Candidate -eq 0) {
    $changelogPath = Join-Path $mod 'CHANGELOG.md'
    $changelog = Get-Content $changelogPath -Raw -Encoding UTF8
    if ($changelog -notmatch '## \[Unreleased\]\s*\r?\n\s*(###|\S)') { throw 'CHANGELOG.md has no entries under [Unreleased].' }
    $date = Get-Date -Format 'yyyy-MM-dd'
    $changelog = $changelog -replace '## \[Unreleased\]', "## [Unreleased]`n`n## [$Version] - $date"
    Write-Utf8NoBom $changelogPath ($changelog.TrimEnd() + "`n")

    $metaFile = Get-ChildItem -Path $mod -Filter '*.json' -File |
      Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).main_file } | Select-Object -First 1
    $raw = Get-Content $metaFile.FullName -Raw -Encoding UTF8
    $raw = $raw -replace '("version"\s*:\s*")[^"]*(")', "`${1}$Version`${2}"
    Write-Utf8NoBom $metaFile.FullName $raw
  }

  & (Join-Path $PSScriptRoot '../../package-mod/scripts/package-mod.ps1') -ModPath $mod -DryRun
  if ($LASTEXITCODE -ne 0) { throw 'Validation failed; nothing was committed or tagged.' }

  if ($Candidate -eq 0) {
    git add -A
    git commit -m "Release v$Version"
  }
  git tag -a $tag -m $tag
  Write-Host "Created tag $tag." -ForegroundColor Green

  if ($Push) {
    git push origin HEAD
    git push origin $tag
    Write-Host "Pushed ${tag}: the release workflow will build the zip and create the GitHub release." -ForegroundColor Green
  } else {
    Write-Host "Not pushed. Run: git push origin HEAD; git push origin $tag"
  }
} finally {
  Pop-Location
}
