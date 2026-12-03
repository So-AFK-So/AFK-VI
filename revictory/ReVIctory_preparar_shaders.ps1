# Traduce todos los shaders y prepara los "pipelines" para la version release
# nueva. Obligatorio una vez despues de ReVIctory_16_Actualizar_v2.bat (el
# traductor de shaders cambio). Tarda bastante (10-40 min segun el paso).
# Usa los mismos ajustes con los que luego se juega (los de play.ps1 por defecto).
$ErrorActionPreference = 'Continue'
$repo = Join-Path $PSScriptRoot 'ReVIctory'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo
Write-Host '== Paso 1/2: traducir shaders ==' -ForegroundColor Cyan
.\scripts\play.ps1 -Build release -Shaders
if ($LASTEXITCODE -ne 0) { Write-Host 'Fallo al traducir. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host '== Paso 2/2: preparar pipelines usados ==' -ForegroundColor Cyan
.\scripts\play.ps1 -Build release -Warm
if ($LASTEXITCODE -ne 0) { Write-Host 'Fallo al preparar. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host ''
Write-Host 'Listo. Para jugar: ReVIctory_18_Jugar_v2.bat' -ForegroundColor Green
