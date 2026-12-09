# ReVIctory con ajustes parecidos a tu AFK-VI, para comparar:
# perfil Series X (el de las medidas de ReVIctory; FSR solo funciona en Series X), AMD FSR 3.1 + generacion de fotogramas, limite 30 fps reales.
# Registro: ReVIctory-datos\logs\revictory.log (lo lee Claude).
param([string]$Build = 'diag', [string]$Nombre = 'revictory', [ValidateSet('quality', 'balanced', 'performance')][string]$Fsr = 'quality', [hashtable]$Extra = @{}, [string]$Victory = '', [ValidateSet('3', '4')][string]$FsrVersion = '3', [string[]]$Switches = @(), [switch]$SinFrameGen)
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
$vic = @{}
$fsrArgs = if ($FsrVersion -eq '4') { @{ Fsr4K = $Fsr; FsrVersion = '4' } } else { @{ Fsr3 = $Fsr } }
if ($Victory) { $vic.Victory = Join-Path $repo $Victory }
foreach ($s in $Switches) { $vic[$s] = $true }   # p. ej. 'NoPcQuality'
if (-not $SinFrameGen) { $vic.FrameGen = $true }
# (El vigilante de temperatura del SSD se quito el 8-12: Windows solo da ese dato a un programa con permisos de administrador.)
# play.ps1 (v0.7.0+) lanza 'victory warm --check 2>$null'; con 'Stop' PowerShell 5 lo toma por error y corta.
$ErrorActionPreference = 'Continue'
.\scripts\play.ps1 @vic -Exe $exe -Log @fsrArgs -SkipIntro -Build $Build -More ($Extra + @{ VICTORY_LOG_FILE = $log })
