param([switch]$Restaurar)
# Quita (o restaura) el ahorro de energia del SSD y de su conexion (PCIe) en el plan de energia activo.
# Motivo: 9 reinicios del PC con errores 0x154 / 0x7A ("no pude leer del disco") y, todas las veces, Windows
# sin poder escribir el informe del fallo en el disco. Los SSD con este controlador (Phison E18, como el
# Kingston Fury Renegade) tienen fama de "dormirse" y no despertar a tiempo; quitar el ahorro es la prueba
# barata. No borra nada y se deshace con el lanzador 44.
$ajustes = @(
    @('501a4d13-42af-4429-9fd1-a8218c268e20', 'ee12f906-d277-404b-b6da-e5fa1a576df5', 'Ahorro de energia de la conexion PCIe (ASPM)', 1),
    @('0012ee47-9041-4b5d-9b77-535fba8b1442', '6738e2c4-e8a5-4a42-b16a-e040e769756e', 'Apagar el disco tras un tiempo', 1200),
    @('0012ee47-9041-4b5d-9b77-535fba8b1442', 'd639518a-e56d-4345-8af2-b9f32fb26109', 'Reposo del SSD NVMe (primario)', 200),
    @('0012ee47-9041-4b5d-9b77-535fba8b1442', 'd3d55efd-c1ff-424e-9dc3-441be7833010', 'Reposo del SSD NVMe (secundario)', 2000)
)
foreach ($a in $ajustes) {
    $valor = if ($Restaurar) { $a[3] } else { 0 }
    powercfg /setacvalueindex SCHEME_CURRENT $a[0] $a[1] $valor 2>&1 | Out-Null
    $ok = $LASTEXITCODE -eq 0
    Write-Host ("{0}: {1} -> {2}" -f $a[2], $valor, $(if ($ok) { 'hecho' } else { 'NO se pudo (codigo ' + $LASTEXITCODE + ')' })) -ForegroundColor $(if ($ok) { 'Green' } else { 'Yellow' })
}
powercfg /setactive SCHEME_CURRENT | Out-Null
Write-Host ''
Write-Host $(if ($Restaurar) { 'Ahorro de energia del disco restaurado.' } else { 'Ahorro de energia del disco quitado. Se aplica ya; no hace falta reiniciar.' }) -ForegroundColor Cyan
