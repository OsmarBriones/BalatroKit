<#
.SYNOPSIS
  Prints the body of one version's section from a mod's CHANGELOG.md (used for release notes).
#>
param(
  [string]$ModPath = '.',
  [Parameter(Mandatory)][string]$Version
)
$base = $Version -replace '-rc\.\d+$', ''
$lines = Get-Content (Join-Path $ModPath 'CHANGELOG.md') -Encoding UTF8
$inside = $false
$out = foreach ($line in $lines) {
  if ($line -match '^## \[(.+?)\]') {
    if ($inside) { break }
    $inside = ($Matches[1] -eq $base) -or ($Matches[1] -eq 'Unreleased' -and $Version -match '-rc\.')
    continue
  }
  if ($inside) { $line }
}
($out -join "`n").Trim()
