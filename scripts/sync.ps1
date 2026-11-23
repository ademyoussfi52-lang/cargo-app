# Récupère le travail des autres (à lancer avant chaque tâche et après chaque merge)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

if (git status --porcelain) {
  Write-Host "Modifications locales non commitées : commit ou 'git stash' d'abord." -ForegroundColor Red; exit 1
}
$branche = git rev-parse --abbrev-ref HEAD
git fetch origin
git switch main; git pull --rebase origin main
if ($branche -ne "main") {
  git switch $branche
  git rebase origin/main
}
Push-Location app; flutter pub get | Out-Null; Pop-Location
Push-Location functions; npm ci --silent; Pop-Location
if (Get-Command graphify -ErrorAction SilentlyContinue) { graphify update . | Out-Null }
Write-Host "Synchronisé sur origin/main (branche : $branche)" -ForegroundColor Green
