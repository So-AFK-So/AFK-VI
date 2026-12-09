# ============================================================================
#  ReVIctory v5 = v0.7.0 del autor + su arreglo del cuelgue de la grafica
#  (commit 663aedc, 6 dic 2026) + nuestro parche de luz, compilada para tu 7800X3D.
#
#  Lo nuevo del autor que mas te afecta (v0.6.0 -> v0.7.0):
#   - Arreglo del cuelgue de la grafica 0x887A0006 con el "thin split" (el fallo del 6-12).
#   - "Thin split" ya viene encendido de serie.
#   - Teclado y raton propios del autor: raton directo 1:1 a la camara, conduccion
#     detectada sola (sin F3), teclas reasignables desde F1 -> Keyboard & Mouse,
#     y avisos del juego con las teclas. Nuestro parche de teclado ya NO hace falta.
#   - Muchas optimizaciones de sombreadores y del paso de dibujo.
#  Nuestro parche: afk-luz-interiores-v5.patch.
#
#  DESPUES hay que repetir ReVIctory_17_Preparar_Shaders.bat (el traductor cambio).
#  Copia de seguridad del ejecutable v4: target\release-v4\victory.exe
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$commit = '663aedc66f82b447c3386ce71e2e6d55a08df379'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo

$old = Join-Path $repo 'target\release\victory.exe'
if ((Test-Path $old) -and -not (Test-Path (Join-Path $repo 'target\release-v4\victory.exe'))) {
    New-Item -ItemType Directory -Force (Join-Path $repo 'target\release-v4') | Out-Null
    Copy-Item $old (Join-Path $repo 'target\release-v4\victory.exe') -Force
    Write-Host 'Copia del ejecutable: target\release-v4\victory.exe' -ForegroundColor Cyan
}
$data = Join-Path $datos 'data'
$copia = Join-Path $datos 'data-copia-v4'
# (solo se guarda la primera vez, para no pisar la copia de la v4 con la v5)
if ((Test-Path $data) -and -not (Test-Path $copia)) {
    Copy-Item $data $copia -Recurse -Force
    Write-Host 'Copia de las partidas guardadas: ReVIctory-datos\data-copia-v4' -ForegroundColor Cyan
}

Write-Host '== Descargando la version nueva del autor ==' -ForegroundColor Cyan
git fetch origin
if ($LASTEXITCODE -ne 0) { Write-Host 'No se pudo descargar. Comprueba internet y pasale esto a Claude.' -ForegroundColor Red; exit 1 }
git reset --hard $commit
if ($LASTEXITCODE -ne 0) { Write-Host "No existe el commit $commit. Pasale esto a Claude." -ForegroundColor Red; exit 1 }

foreach ($p in @('afk-luz-interiores-v5.patch')) {
    $patch = Join-Path $base $p
    git apply --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { git apply $patch; Write-Host "Aplicado: $p" -ForegroundColor Cyan }
    else { Write-Host "No se pudo aplicar $p. Pasale esto a Claude." -ForegroundColor Red; exit 1 }
}

$env:RUSTFLAGS = '-C target-cpu=znver4'
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'
Write-Host '== Compilando (15-30 min) ==' -ForegroundColor Cyan
cargo build --locked --release -p victory
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado la compilacion. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host ''
Write-Host 'Compilado. AHORA: ReVIctory_17_Preparar_Shaders.bat (obligatorio, el traductor cambio). Luego juega con el 36.' -ForegroundColor Green
