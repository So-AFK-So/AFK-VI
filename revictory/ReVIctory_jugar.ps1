# ReVIctory con ajustes parecidos a tu AFK-VI, para comparar:
# perfil Series X (el de las medidas de ReVIctory; FSR solo funciona en Series X), AMD FSR 3.1 + generacion de fotogramas, limite 30 fps reales.
# Registro: ReVIctory-datos\logs\revictory.log (lo lee Claude).
param([string]$Build = 'diag', [string]$Nombre = 'revictory', [ValidateSet('quality', 'balanced', 'performance')][string]$Fsr = 'quality', [hashtable]$Extra = @{})
$ErrorActionPreference = 'Stop'
$base  = $PSScriptRoot
$repo  = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$cfg = Get-Content (Join-Path $base 'RAZDA4A-XEN-main\config.bat') -Raw
$null = $cfg -match 'set "GAME_DIR=([^"]+)"'
$exe = Join-Path $Matches[1] 'game_scarlett_master.exe'
if (Get-Process -Name 'victory', 'RAZDA4A_XEN*' -ErrorAction SilentlyContinue) {
    Write-Host 'Ya hay un juego abierto. Cierralo antes.' -ForegroundColor Red; exit 1
}
$log = Join-Path $datos "logs\$Nombre.log"
if (Test-Path $log) { Move-Item $log (Join-Path $datos ("logs\$Nombre-" + (Get-Date -Format 'yyyyMMdd-HHmm') + '.log')) -Force }
Set-Location $repo
.\scripts\play.ps1 -Exe $exe -Log -Fsr3 $Fsr -FrameGen -SkipIntro -Build $Build -More ($Extra + @{ VICTORY_LOG_FILE = $log })
