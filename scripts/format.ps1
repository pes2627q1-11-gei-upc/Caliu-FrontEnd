# Formata lib/ i test/ com la CI (dart format --set-exit-if-changed).
# Ús: .\scripts\format.ps1
# Opcional: .\scripts\format.ps1 -Check  (falla si caldria formatar)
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
