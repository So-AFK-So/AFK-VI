# ============================================================================
#  ReVIctory "optimizado" para tu PC (opciones 1 y 2 de Claude):
#   1. Version release (sin los contadores de la version diag), compilada para
#      tu Ryzen 7800X3D (Zen 4) y con LTO completo.
#   2. Memoria del juego en trozos de 64 MB (propuesta #3 de FeelsGoodMan2 en
#      el GitHub de ReVIctory): contra los tirones largos en PCs de 32 GB.
#      Se apaga sin recompilar con VICTORY_SECTION_MB=0.
#  Incluye tambien el arreglo de luz de interiores.
#  No toca la version diag: ReVIctory_2_Jugar.bat sigue igual.
# ============================================================================
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo
foreach ($p in 'afk-luz-interiores.patch', 'revictory-memoria-pr3.patch') {
    $patch = Join-Path $base $p
    git apply --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { git apply $patch; Write-Host "Aplicado: $p" -ForegroundColor Cyan; continue }
    git apply --reverse --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host "Ya estaba: $p" -ForegroundColor Cyan; continue }
    Write-Host "No se pudo aplicar $p. Pasale esto a Claude." -ForegroundColor Red; exit 1
}
$env:RUSTFLAGS = '-C target-cpu=znver4'
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'
Write-Host '== Compilando la version optimizada (15-30 min) ==' -ForegroundColor Cyan
cargo build --locked --release -p victory
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado la compilacion. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host ''
Write-Host 'Listo. Para jugar: ReVIctory_5_Jugar_Optimizado.bat' -ForegroundColor Green
