# Formats lib/ and test/ like CI (dart format --set-exit-if-changed).
# Usage: .\scripts\format.ps1
# Optional: .\scripts\format.ps1 -Check  (fails if formatting would be needed)
param(
  [switch]$Check
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

if ($Check) {
  dart format --output=none --set-exit-if-changed lib test
} else {
  dart format lib test
}
