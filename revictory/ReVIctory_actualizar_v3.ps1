# ============================================================================
#  ReVIctory v3 = v0.5.0 del autor (commit 249f2aa, 4 dic 2026) + luz de interiores,
#  compilada para tu 7800X3D.
#
#  Lo nuevo del autor que mas te afecta:
#   - Interiores rehechos: ahora sabe pixel a pixel que es interior (mascara
#     "stencil" del propio juego) -> deberia arreglar niebla, puntos blancos y
#     ojos brillantes en hangares y salas con ventanas.
#   - Arreglos de parpadeo de arboles/objetos, luces de noche, texturas grises.
#   - Audio en hilos propios (quita trabajo al hilo del juego) y varias
#     optimizaciones de procesador y grafica.
#   - Ya incluye de serie PR #3, PR #9 y PR #24: esos parches nuestros sobran.
#  Nuestro unico parche ahora: afk-luz-interiores-v3.patch.
#
#  DESPUES hay que repetir ReVIctory_17_Preparar_Shaders.bat (el traductor cambio).
#  Copias de seguridad: target\release-v2\victory.exe y ReVIctory-datos\data-copia-v2.
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$datos = Join-Path $base 'ReVIctory-datos'
$commit = '249f2aa'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo

$old = Join-Path $repo 'target\release\victory.exe'
if ((Test-Path $old) -and -not (Test-Path (Join-Path $repo 'target\release-v2\victory.exe'))) {
    New-Item -ItemType Directory -Force (Join-Path $repo 'target\release-v2') | Out-Null
    Copy-Item $old (Join-Path $repo 'target\release-v2\victory.exe') -Force
    Write-Host 'Copia del ejecutable: target\release-v2\victory.exe' -ForegroundColor Cyan
}
$data = Join-Path $datos 'data'
$copia = Join-Path $datos 'data-copia-v2'
# (el ejecutable de release-v2 solo se guarda la primera vez, para no pisarlo con la v3)
if ((Test-Path $data) -and -not (Test-Path $copia)) {
    Copy-Item $data $copia -Recurse -Force
    Write-Host 'Copia de las partidas guardadas: ReVIctory-datos\data-copia-v2' -ForegroundColor Cyan
}

Write-Host '== Descargando la version nueva del autor ==' -ForegroundColor Cyan
git fetch origin
if ($LASTEXITCODE -ne 0) { Write-Host 'No se pudo descargar. Comprueba internet y pasale esto a Claude.' -ForegroundColor Red; exit 1 }
git reset --hard $commit
if ($LASTEXITCODE -ne 0) { Write-Host "No existe el commit $commit. Pasale esto a Claude." -ForegroundColor Red; exit 1 }

# revictory-pr42-parpadeo.patch = PR #42 (staticman256): con las "listas finas" una fila de
# arboles desaparecia un fotograma cada pocos segundos en una RX 9070 XT; lo ordena.
foreach ($p in @('afk-luz-interiores-v3.patch')) {   # PR #42 descartada: -40 % de fps en zonas cargadas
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
Write-Host 'Compilado. Si es la PRIMERA vez con la v3: ReVIctory_17_Preparar_Shaders.bat. Si ya lo hiciste, a jugar: ReVIctory_11_Jugar_Final.bat' -ForegroundColor Green
