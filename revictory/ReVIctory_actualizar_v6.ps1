# ============================================================================
#  ReVIctory v6 = v0.10.0 del autor (commit dd307da3, 9 dic 2026) + nuestro
#  parche de luz, compilada para tu 7800X3D.
#
#  Lo nuevo del autor que mas te afecta (v0.7.0 -> v0.10.0, unos 170 cambios):
#   - Memoria de la grafica: recupera copias que ya no se usan (el autor mide -906 MB).
#   - Iluminacion ambiental mas barata (el autor mide -2 ms por fotograma).
#   - Varias optimizaciones del hilo de dibujo y de los sombreadores para tarjetas AMD.
#   - Arreglo de fotogramas negros con la generacion de fotogramas FSR.
#   - Menos riesgo de cuelgue de la grafica (esperas acotadas) y cuenta mejor la memoria libre.
#   - Raton: rueda y botones laterales asignables; el teclado ya no estorba en la rueda de armas.
#   - AMD Anti-Lag 2 (menos retraso del raton): apagado de serie, se enciende en F1.
#  Nuestros parches: afk-luz-interiores-v6.patch y afk-conduccion-v6.patch (9-12: en vehiculo,
#  Espacio y Shift conservan su boton -freno de mano/repostar y claxon- en vez de inclinar la moto).
#
#  DESPUES hay que repetir ReVIctory_17_Preparar_Shaders.bat (el traductor cambio).
#  Copia de seguridad del ejecutable v5: target\release-v5\victory.exe
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$commit = 'dd307da3d8d33d38b29e1eb2dabd3cb9c9ac0967'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo

$old = Join-Path $repo 'target\release\victory.exe'
if ((Test-Path $old) -and -not (Test-Path (Join-Path $repo 'target\release-v5\victory.exe'))) {
    New-Item -ItemType Directory -Force (Join-Path $repo 'target\release-v5') | Out-Null
    Copy-Item $old (Join-Path $repo 'target\release-v5\victory.exe') -Force
    Write-Host 'Copia del ejecutable: target\release-v5\victory.exe' -ForegroundColor Cyan
}
$data = Join-Path $datos 'data'
$copia = Join-Path $datos 'data-copia-v5'
# (solo se guarda la primera vez, para no pisar la copia de la v5 con la v6)
if ((Test-Path $data) -and -not (Test-Path $copia)) {
    Copy-Item $data $copia -Recurse -Force
    Write-Host 'Copia de las partidas guardadas: ReVIctory-datos\data-copia-v5' -ForegroundColor Cyan
}

Write-Host '== Descargando la version nueva del autor ==' -ForegroundColor Cyan
git fetch origin
if ($LASTEXITCODE -ne 0) { Write-Host 'No se pudo descargar. Comprueba internet y pasale esto a Claude.' -ForegroundColor Red; exit 1 }
git reset --hard $commit
if ($LASTEXITCODE -ne 0) { Write-Host "No existe el commit $commit. Pasale esto a Claude." -ForegroundColor Red; exit 1 }

foreach ($p in @('afk-luz-interiores-v6.patch', 'afk-conduccion-v6.patch')) {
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
Write-Host 'Compilado. Si ya preparaste los shaders para la v6 (launcher 17), NO hace falta repetirlo. Juega con el 40.' -ForegroundColor Green
