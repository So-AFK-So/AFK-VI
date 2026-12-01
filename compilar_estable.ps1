# ============================================================================
#  Version "estable" de RAZDA4A XEN Wave 15 para Salah (rama salah)
#
#  Uso:  powershell -ExecutionPolicy Bypass -File .\compilar_estable.ps1
#
#  Compila con las mismas opciones que la version PGO (Zen 4 + LTO completo)
#  y reutiliza las notas PGO que ya tienes (pgo-notas\perfil.profdata) si
#  existen. Deja el resultado como RAZDA4A_XEN_estable.exe, SIN tocar
#  RAZDA4A_XEN_pgo.exe (que sigue siendo tu version de respaldo).
#  Para jugar: presets\afk\AFK_3_Estable.bat
# ============================================================================
param([string]$Destino)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not $Destino) { $Destino = $env:AFK_GAME_FOLDER }
if (-not $Destino) { Write-Host 'Indica la carpeta de RAZDA4A con -Destino "C:\..." (o la variable AFK_GAME_FOLDER).' -ForegroundColor Red; exit 1 }
$destino = $Destino
$notas = Join-Path $PSScriptRoot 'pgo-notas'
if (Get-Process -Name 'RAZDA4A_XEN*', 'victory' -ErrorAction SilentlyContinue) {
    Write-Host 'Cierra el juego antes de compilar.' -ForegroundColor Red
    exit 1
}

$env:CARGO_TARGET_DIR = Join-Path $PSScriptRoot 'target-pgo'
$env:RUSTFLAGS = '-C target-cpu=znver4'
$merged = Join-Path $notas 'perfil.profdata'
if (Test-Path $merged) {
    # Las partes nuevas del codigo no tienen notas: el compilador avisa
    # ("hash mismatch") y las compila normal. Es esperado, no es un error.
    $env:RUSTFLAGS = "-C target-cpu=znver4 -C profile-use=$merged"
    Write-Host 'Usando tus notas PGO de antes.' -ForegroundColor Cyan
}
else {
    Write-Host 'No hay notas PGO: compilo sin ellas (Zen 4 + LTO).' -ForegroundColor Yellow
}
$env:CARGO_PROFILE_RELEASE_LTO = 'fat'

# build.rs solo exporta D3D12SDKVersion si encuentra D3D12Core.dll aqui
$d3d = Join-Path $env:CARGO_TARGET_DIR 'release\D3D12'
New-Item -ItemType Directory -Force $d3d | Out-Null
Copy-Item (Join-Path $destino 'D3D12\D3D12Core.dll') $d3d -Force
(Get-Item 'apps\victory\build.rs').LastWriteTime = Get-Date

Write-Host '== Compilando la version estable (10-20 min) ==' -ForegroundColor Cyan
cargo build --release --locked -p victory
if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
Copy-Item (Join-Path $env:CARGO_TARGET_DIR 'release\victory.exe') (Join-Path $destino 'RAZDA4A_XEN_estable.exe') -Force
Write-Host ''
Write-Host 'Listo. Para jugar: presets\afk\AFK_3_Estable.bat' -ForegroundColor Green
