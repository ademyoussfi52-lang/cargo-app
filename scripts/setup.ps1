# Installation du poste de dev CarGo (à lancer une fois après le clone)
# Usage : powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

function Test-Cmd($n) { [bool](Get-Command $n -ErrorAction SilentlyContinue) }
foreach ($c in "git","flutter","node","npm") {
  if (-not (Test-Cmd $c)) { Write-Host "MANQUANT : $c — installe-le puis relance." -ForegroundColor Red; exit 1 }
}

Write-Host "== Outils globaux (Firebase CLI, FlutterFire CLI) ==" -ForegroundColor Green
if (-not (Test-Cmd "firebase")) { npm install -g firebase-tools }
dart pub global activate flutterfire_cli

Write-Host "== graphify (graphe du code pour Claude Code) ==" -ForegroundColor Green
python -m pip install --user --quiet graphifyy anyio
$scripts = python -c "import sysconfig;print(sysconfig.get_path('scripts','nt_user'))"
$userPath = [Environment]::GetEnvironmentVariable("Path","User")
if ($userPath -notlike "*$scripts*") { [Environment]::SetEnvironmentVariable("Path", "$userPath;$scripts", "User") }
$env:Path += ";$scripts"
Push-Location $root; graphify update . | Out-Null; Pop-Location

Write-Host "== App Flutter ==" -ForegroundColor Green
Push-Location "$root\app"; flutter pub get; flutter analyze; flutter test; Pop-Location

Write-Host "== Cloud Functions ==" -ForegroundColor Green
Push-Location "$root\functions"
npm ci; npm run build
if (-not (Test-Path .secret.local)) { Copy-Item .secret.local.example .secret.local }  # MongoDB local par défaut
Pop-Location

Write-Host ""
Write-Host "Étapes manuelles :" -ForegroundColor Yellow
Write-Host " 1. firebase login  (seulement pour déployer ; le dev local n'en a pas besoin)"
Write-Host " 2. (MCP MongoDB) setx MDB_MCP_CONNECTION_STRING ""<lien Atlas en lecture seule>"" puis redémarrer le terminal"
Write-Host " 3. Ouvrir le dossier dans VS Code, lancer Claude Code et accepter les serveurs MCP du projet (/mcp)"
Write-Host "OK - poste prêt." -ForegroundColor Green
