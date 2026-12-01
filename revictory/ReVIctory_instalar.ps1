# ============================================================================
#  ReVIctory (ReTerryDavis/ReVIctory) en una carpeta APARTE, para comparar
#  con tu AFK-VI / RAZDA4A. No toca nada de RAZDA4A.
#
#  Hace: descarga el codigo, lo configura con tu juego, copia tus partidas
#  guardadas (una COPIA), compila la version que mide (diag) y prepara los
#  shaders. Tarda bastante la primera vez (compilar ~10-20 min + shaders).
# ============================================================================
$ErrorActionPreference = 'Stop'
$base  = $PSScriptRoot
$repo  = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$commit = '925ac0a'   # version de ReVIctory del 29-11-2026 que hemos revisado

if (Get-Process -Name 'victory', 'RAZDA4A_XEN*' -ErrorAction SilentlyContinue) {
    Write-Host 'Cierra el juego antes de seguir.' -ForegroundColor Red; exit 1
}
foreach ($t in 'git', 'cargo') {
    if (-not (Get-Command $t -ErrorAction SilentlyContinue)) {
        Write-Host "Falta '$t'. Pasale este mensaje a Claude." -ForegroundColor Red; exit 1
    }
}

# 1. Donde esta el juego: lo mismo que usa RAZDA4A (config.bat)
$cfg = Get-Content (Join-Path $base 'RAZDA4A-XEN-main\config.bat') -Raw
if ($cfg -notmatch 'set "GAME_DIR=([^"]+)"') { Write-Host 'No encuentro GAME_DIR en config.bat' -ForegroundColor Red; exit 1 }
$juego = $Matches[1]
if (-not (Test-Path (Join-Path $juego 'game_scarlett_master.exe'))) {
    Write-Host "No encuentro game_scarlett_master.exe en $juego" -ForegroundColor Red; exit 1
}
Write-Host "Juego: $juego" -ForegroundColor Cyan

# 2. Codigo
if (-not (Test-Path $repo)) {
    Write-Host '== Descargando ReVIctory ==' -ForegroundColor Cyan
    git clone https://github.com/ReTerryDavis/ReVIctory $repo
    if ($LASTEXITCODE -ne 0) { Write-Host 'Fallo la descarga.' -ForegroundColor Red; exit 1 }
}
git -C $repo fetch -q origin
git -C $repo checkout -q $commit
if ($LASTEXITCODE -ne 0) { Write-Host 'No pude fijar la version.' -ForegroundColor Red; exit 1 }

# 3. Carpetas propias (fuera del codigo) y COPIA de tus partidas
New-Item -ItemType Directory -Force (Join-Path $datos 'cache'), (Join-Path $datos 'data'), (Join-Path $datos 'logs') | Out-Null
$saves = Join-Path $base 'RAZDA4A-XEN-main\data\7952987A'
$destSaves = Join-Path $datos 'data\7952987A'
if ((Test-Path $saves) -and -not (Test-Path $destSaves)) {
    Write-Host '== Copiando tus partidas guardadas (copia, el original no se toca) ==' -ForegroundColor Cyan
    Copy-Item $saves $destSaves -Recurse
}

# 4. Configuracion
$toml = @"
[paths]
game_dir = '$juego'
cache_dir = '$(Join-Path $datos 'cache')'
data_dir = '$(Join-Path $datos 'data')'
test_titles = []
"@
# Sin BOM: el lector de configuracion no lo admite
[IO.File]::WriteAllText((Join-Path $repo 'victory.toml'), $toml, (New-Object Text.UTF8Encoding $false))

# 5. Compilar la version que mide (diag)
Set-Location $repo
Write-Host '== Compilando ReVIctory (10-20 min la primera vez) ==' -ForegroundColor Cyan
cargo build --locked --profile diag -p victory --features diagnostics
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado la compilacion. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }

# 6. Shaders: traducir y preparar
Write-Host '== Traduciendo shaders (varios minutos) ==' -ForegroundColor Cyan
.\scripts\play.ps1 -Shaders
Write-Host '== Preparando pipelines ==' -ForegroundColor Cyan
.\scripts\play.ps1 -Warm -Console series-s

Write-Host ''
Write-Host 'Listo. Para jugar: ReVIctory_jugar.bat' -ForegroundColor Green
