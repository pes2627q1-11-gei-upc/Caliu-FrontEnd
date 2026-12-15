# Starts the app in Chrome (Flutter Web) to test it without an emulator or phone.
#
# - Generates web/maps_config.js with the SAME Google Maps key as the Android app
#   (MAPS_API_KEY from android/local.properties). This file is not committed to the repo.
# - Uses port 5000, which is the origin allowed in the backend CORS_ORIGINS.
# - Reads API_BASE_URL from .env (copy .env.example -> .env). Without .env, it uses Render.
#
# Usage (from the FrontEnd root):
#   .\scripts\run-web.ps1
#   .\scripts\run-web.ps1 -NoWebSecurity   # if the backend does not have CORS yet (dev only!)
#   .\scripts\run-web.ps1 -ChatDemo        # chat with example answers (cards and itinerary), without Gemini
#   .\scripts\run-web.ps1 -EventChatDemo   # mocked event chat: it can be entered without «Hi aniré»

param(
    [switch] $NoWebSecurity,
    [switch] $ChatDemo,
    [switch] $EventChatDemo
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# 1. Google Maps key
$props = Join-Path $root "android\local.properties"
$key = ""
if (Test-Path $props) {
    $line = Get-Content $props | Where-Object { $_ -match '^\s*MAPS_API_KEY\s*=' } | Select-Object -First 1
    if ($line) { $key = ($line -split '=', 2)[1].Trim() }
}
if (-not $key) {
    Write-Warning "No trobo MAPS_API_KEY a android/local.properties: el mapa no es carregarà."
}
Set-Content -Path (Join-Path $root "web\maps_config.js") -Value "window.MAPS_API_KEY = `"$key`";" -Encoding UTF8
Write-Host "==> web/maps_config.js generat"

# 2. flutter arguments
$flutterArgs = @("run", "-d", "chrome", "--web-port", "5000")
if (Test-Path (Join-Path $root ".env")) {
    $flutterArgs += "--dart-define-from-file=.env"
} else {
    Write-Warning "No hi ha .env: s'usa https://caliu-api.onrender.com (copia .env.example -> .env per canviar-ho)."
    $flutterArgs += "--dart-define=API_BASE_URL=https://caliu-api.onrender.com"
}
if ($NoWebSecurity) {
    $flutterArgs += @("--web-browser-flag", "--disable-web-security")
}
if ($ChatDemo) {
    $flutterArgs += "--dart-define=CHAT_DEMO=true"
}
if ($EventChatDemo) {
    $flutterArgs += "--dart-define=EVENT_CHAT_DEMO=true"
}

Write-Host "==> flutter $($flutterArgs -join ' ')"
flutter @flutterArgs
