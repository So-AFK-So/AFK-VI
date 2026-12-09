# ============================================================================
#  ReVIctory v4 = v0.6.0 del autor (commit 6e276ac, 5 dic 2026) + nuestros 2 parches,
#  compilada para tu 7800X3D.
#
#  Lo nuevo del autor que mas te afecta (v0.5.0 -> v0.6.0):
#   - Mas funciones del juego recompiladas (menos trabajo de procesador por fotograma).
#   - Menos tirones al circular: esperas de 50 ms bajadas a 5 ms, refrescos en paralelo.
#   - "Thin split" (apagado por defecto): reparte entre varios nucleos el paso que mas
#     pesa en zonas muy cargadas. Se prueba con ReVIctory_30_Prueba_ThinSplit.bat.
#   - Arreglos: carrocerias negras, fugas de memoria, cielo negro un instante, etc.
#  Nuestros parches: afk-luz-interiores-v4.patch y afk-teclado-raton-v6.patch.
#
#  DESPUES hay que repetir ReVIctory_17_Preparar_Shaders.bat (el traductor cambio).
#  Copia de seguridad del ejecutable v3: target\release-v3\victory.exe
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$commit = '6e276ac'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo

$old = Join-Path $repo 'target\release\victory.exe'
if ((Test-Path $old) -and -not (Test-Path (Join-Path $repo 'target\release-v3\victory.exe'))) {
    New-Item -ItemType Directory -Force (Join-Path $repo 'target\release-v3') | Out-Null
    Copy-Item $old (Join-Path $repo 'target\release-v3\victory.exe') -Force
    Write-Host 'Copia del ejecutable: target\release-v3\victory.exe' -ForegroundColor Cyan
}
$data = Join-Path $datos 'data'
$copia = Join-Path $datos 'data-copia-v3'
# (el ejecutable de release-v3 solo se guarda la primera vez, para no pisarlo con la v3)
if ((Test-Path $data) -and -not (Test-Path $copia)) {
    Copy-Item $data $copia -Recurse -Force
    Write-Host 'Copia de las partidas guardadas: ReVIctory-datos\data-copia-v3' -ForegroundColor Cyan
}

Write-Host '== Descargando la version nueva del autor ==' -ForegroundColor Cyan
git fetch origin
if ($LASTEXITCODE -ne 0) { Write-Host 'No se pudo descargar. Comprueba internet y pasale esto a Claude.' -ForegroundColor Red; exit 1 }
git reset --hard $commit
if ($LASTEXITCODE -ne 0) { Write-Host "No existe el commit $commit. Pasale esto a Claude." -ForegroundColor Red; exit 1 }

# revictory-pr42-parpadeo.patch = PR #42 (staticman256): con las "listas finas" una fila de
# arboles desaparecia un fotograma cada pocos segundos en una RX 9070 XT; lo ordena.
foreach ($p in @('afk-luz-interiores-v4.patch', 'afk-teclado-raton-v6.patch')) {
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
Write-Host 'Compilado. Si ya preparaste los shaders para la v4 (launcher 17), NO hace falta repetirlo.' -ForegroundColor Green
