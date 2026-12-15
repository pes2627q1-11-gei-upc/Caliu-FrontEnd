# Starts the app on the physical phone over USB.
# Forwards port 3000 from the PC to the phone (no Wi‑Fi IP needed).
#
# Before: backend running (docker compose up -d mongo api-node)
#         and USB debugging enabled (adb devices must list the phone).
#
# Usage (from the FrontEnd root):
#   .\scripts\run-mobil.ps1
#   .\scripts\run-mobil.ps1 -DeviceId emulator-5554

param(
    [string] $DeviceId = ""
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$adb = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adb) {
    Write-Error "No trobo 'adb'. Obre un terminal on flutter/android SDK estigui al PATH (o Android Studio → SDK Platform-Tools)."
}

Write-Host "==> Dispositius adb"
adb devices

if ($DeviceId) {
    adb -s $DeviceId reverse tcp:3000 tcp:3000
} else {
    adb reverse tcp:3000 tcp:3000
}
Write-Host "==> adb reverse tcp:3000 -> tcp:3000 OK"

$flutterArgs = @(
    "run",
    "--dart-define=API_BASE_URL=http://127.0.0.1:3000"
)
if ($DeviceId) {
    $flutterArgs += @("-d", $DeviceId)
}

Write-Host "==> flutter $($flutterArgs -join ' ')"
flutter @flutterArgs
