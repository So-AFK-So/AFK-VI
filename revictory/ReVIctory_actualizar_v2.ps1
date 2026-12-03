# ============================================================================
#  ReVIctory v2 = la version nueva del autor (v0.2.0 + commit 631b2ed del 3 dic)
#  con nuestras mejoras encima, compilada para tu 7800X3D.
#
#  Lo nuevo del autor que mas te afecta:
#   - Recompilacion "quirurgica" (VICTORY_RECOMP=2): 29 funciones del juego
#     reescritas; el "copiar de vuelta" de 8.8 ms pasa a 0.5 ms por fotograma.
#   - Menos RAM y VRAM (bloques de 16 MB, listas bajo demanda).
#   - Preajuste "nort": no gasta tiempo en el trazado de rayos cuando esta apagado.
#   - 3 dic: arreglos AMD (quita una reserva fantasma de 2,56 GB de memoria,
#     menos bloqueos en la memoria de la grafica), menu F1 nuevo, vineta/desenfoque.
#  Nuestras mejoras (rehechas sobre la version nueva):
#   - afk-luz-interiores-v2.patch   luz de interiores
#   - revictory-memoria-pr3.patch   memoria en trozos de 64 MB
#   - revictory-pr9-prioridad.patch prioridad de hilos en el 7800X3D
#   - revictory-pr24-cierres.patch  arregla 2 cierres vistos en una RX 9070 XT
#
#  Despues de compilar hay que RETRADUCIR LOS SHADERS (el traductor cambio):
#  lo hace ReVIctory_17_Preparar_Shaders.bat. Sin eso, el juego va a tirones.
#  La version anterior se guarda en target\release-v1\ por si hay que volver.
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$commit = '631b2ed'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo

# Guarda el ejecutable actual por si hay que volver atras.
$old = Join-Path $repo 'target\release\victory.exe'
if (Test-Path $old) {
    New-Item -ItemType Directory -Force (Join-Path $repo 'target\release-v1') | Out-Null
    Copy-Item $old (Join-Path $repo 'target\release-v1\victory.exe') -Force
    Write-Host 'Copia de seguridad: target\release-v1\victory.exe' -ForegroundColor Cyan
}

Write-Host '== Descargando la version nueva del autor ==' -ForegroundColor Cyan
git fetch origin
if ($LASTEXITCODE -ne 0) { Write-Host 'No se pudo descargar. Comprueba internet y pasale esto a Claude.' -ForegroundColor Red; exit 1 }
git reset --hard $commit
if ($LASTEXITCODE -ne 0) { Write-Host "No existe el commit $commit. Pasale esto a Claude." -ForegroundColor Red; exit 1 }

foreach ($p in 'afk-luz-interiores-v2.patch', 'revictory-memoria-pr3.patch', 'revictory-pr9-prioridad.patch', 'revictory-pr24-cierres.patch') {
    $patch = Join-Path $base $p
    git apply --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { git apply $patch; Write-Host "Aplicado: $p" -ForegroundColor Cyan; continue }
    git apply --reverse --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host "Ya estaba: $p" -ForegroundColor Cyan; continue }
    Write-Host "No se pudo aplicar $p. Pasale esto a Claude." -ForegroundColor Red; exit 1
}

$env:RUSTFLAGS = '-C target-cpu=znver4'
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'
Write-Host '== Compilando (15-30 min) ==' -ForegroundColor Cyan
cargo build --locked --release -p victory
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado la compilacion. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host ''
Write-Host 'Compilado. Si es la PRIMERA vez con la v2: ReVIctory_17_Preparar_Shaders.bat. Si no, a jugar: ReVIctory_11_Jugar_Final.bat' -ForegroundColor Green
