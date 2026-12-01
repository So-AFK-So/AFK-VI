# Aplica a ReVIctory el arreglo de luz de interiores de AFK-VI (de VIctory-Neo)
# y recompila. Se puede volver atras con:  git -C ReVIctory checkout -- .
$ErrorActionPreference = 'Continue'
$base = $PSScriptRoot
$repo = Join-Path $base 'ReVIctory'
$patch = Join-Path $base 'afk-luz-interiores.patch'
if (Get-Process -Name 'victory' -ErrorAction SilentlyContinue) { Write-Host 'Cierra el juego antes.' -ForegroundColor Red; exit 1 }
Set-Location $repo
git apply --check $patch 2>$null
if ($LASTEXITCODE -eq 0) {
    git apply $patch
    Write-Host 'Arreglo de luz aplicado.' -ForegroundColor Cyan
} else {
    git apply --reverse --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Host 'El arreglo ya estaba aplicado.' -ForegroundColor Cyan }
    else { Write-Host 'No se pudo aplicar el arreglo. Pasale esto a Claude.' -ForegroundColor Red; exit 1 }
}
Write-Host '== Recompilando (unos minutos) ==' -ForegroundColor Cyan
cargo build --locked --profile diag -p victory --features diagnostics
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado la compilacion. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Write-Host ''
Write-Host 'Listo. Para jugar: ReVIctory_2_Jugar.bat' -ForegroundColor Green
