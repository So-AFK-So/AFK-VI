# ============================================================================
#  Compilacion guiada por perfil (PGO) de RAZDA4A XEN Wave 15 para Salah
#
#  Paso 1:  powershell -ExecutionPolicy Bypass -File .\compilar_pgo.ps1 -Paso 1
#           Compila una version que "toma notas" (mas lenta) y la copia como
#           RAZDA4A_XEN_pgo_notas.exe. Despues juega 15-20 min con
#           presets\afk\AFK_1_Tomar_Notas_PGO.bat. Las notas se guardan solas cada minuto.
#
#  Paso 2:  powershell -ExecutionPolicy Bypass -File .\compilar_pgo.ps1 -Paso 2
#           Junta las notas y compila la version final optimizada como
#           RAZDA4A_XEN_pgo.exe. Para jugar: presets\afk\AFK_2_Optimizado.bat
#
#  Ambas usan tambien target-cpu=znver4 (Zen 4). El codigo fuente no cambia.
# ============================================================================
param([Parameter(Mandatory = $true)][ValidateSet(1, 2)][int]$Paso, [string]$Destino)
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

function Preparar-D3D12([string]$target) {
    # build.rs solo exporta D3D12SDKVersion si encuentra D3D12Core.dll aqui
    $d3d = Join-Path $target 'release\D3D12'
    New-Item -ItemType Directory -Force $d3d | Out-Null
    Copy-Item (Join-Path $destino 'D3D12\D3D12Core.dll') $d3d -Force
    (Get-Item 'apps\victory\build.rs').LastWriteTime = Get-Date
}

if ($Paso -eq 1) {
    if (Test-Path $notas) { Remove-Item -Recurse -Force $notas }
    New-Item -ItemType Directory -Force $notas | Out-Null
    $env:CARGO_TARGET_DIR = Join-Path $PSScriptRoot 'target-pgo-notas'
    $env:RUSTFLAGS = "-C target-cpu=znver4 -C profile-generate=$notas --cfg salah_pgo"
    $env:CARGO_PROFILE_RELEASE_LTO = 'thin'
    Preparar-D3D12 $env:CARGO_TARGET_DIR
    Write-Host '== Paso 1: compilando la version que toma notas (10-20 min) ==' -ForegroundColor Cyan
    cargo build --release --locked -p victory
    if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
    Copy-Item (Join-Path $env:CARGO_TARGET_DIR 'release\victory.exe') (Join-Path $destino 'RAZDA4A_XEN_pgo_notas.exe') -Force
    # Las herramientas de compilacion tambien dejan notas: se borran para que solo cuenten las del juego
    Remove-Item (Join-Path $notas '*.profraw') -ErrorAction SilentlyContinue
    Write-Host ''
    Write-Host 'Listo. Ahora juega 15-20 min con presets\afk\AFK_1_Tomar_Notas_PGO.bat (las notas se guardan cada minuto).' -ForegroundColor Green
    Write-Host "Las notas apareceran en $notas (archivos .profraw)."
}
else {
    $raw = Get-ChildItem $notas -Filter *.profraw -ErrorAction SilentlyContinue
    if (-not $raw) {
        Write-Host "No hay notas en $notas. Juega con presets\afk\AFK_1_Tomar_Notas_PGO.bat y sal desde el menu del juego." -ForegroundColor Red
        exit 1
    }
    Write-Host "Notas encontradas: $($raw.Count) archivo(s)" -ForegroundColor Cyan
    rustup component add llvm-tools | Out-Null
    $sysroot = (rustc --print sysroot).Trim()
    $profdata = Get-ChildItem -Recurse (Join-Path $sysroot 'lib\rustlib') -Filter llvm-profdata.exe | Select-Object -First 1
    if (-not $profdata) { Write-Host 'No encuentro llvm-profdata.exe. Pasale este mensaje a Claude.' -ForegroundColor Red; exit 1 }
    $merged = Join-Path $notas 'perfil.profdata'
    & $profdata.FullName merge -o $merged ($raw | ForEach-Object FullName)
    if ($LASTEXITCODE -ne 0) { Write-Host 'Fallo al juntar las notas. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }

    $env:CARGO_TARGET_DIR = Join-Path $PSScriptRoot 'target-pgo'
    $env:RUSTFLAGS = "-C target-cpu=znver4 -C profile-use=$merged"
    $env:CARGO_PROFILE_RELEASE_LTO = 'fat'
    Preparar-D3D12 $env:CARGO_TARGET_DIR
    Write-Host '== Paso 2: compilando la version final optimizada (10-20 min) ==' -ForegroundColor Cyan
    cargo build --release --locked -p victory
    if ($LASTEXITCODE -ne 0) { Write-Host 'Ha fallado. Pasale el error a Claude.' -ForegroundColor Red; exit 1 }
    Copy-Item (Join-Path $env:CARGO_TARGET_DIR 'release\victory.exe') (Join-Path $destino 'RAZDA4A_XEN_pgo.exe') -Force
    Write-Host ''
    Write-Host 'Listo. Para jugar: presets\afk\AFK_2_Optimizado.bat' -ForegroundColor Green
}
