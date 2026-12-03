param([switch]$MaximaCalidad, [switch]$Teclado, [string]$Sensibilidad = '1.0')
# ReVIctory final de Salah, v2 (version nueva del autor + nuestras mejoras),
# FSR 4 (calidad) + generacion de fotogramas FSR 4, limite 30.
# Ajustes de interiores (se retocan en directo en F1 -> INDIRECT LIGHT e INDOOR REFLECTIONS):
#   VICTORY_AMBIENT              0.8 -> 1.0  interiores menos oscuros
#   VICTORY_AMBIENT_AIR          0   -> 0.5  menos niebla blanca/marron
#   VICTORY_AMBIENT_ALPHA        2   -> 0.5  polvo menos brillante
#   VICTORY_REFLECT_STANDIN_MOST 2   -> 0.75 menos manchas blancas en suelos
# Por defecto va con el preajuste "PC High" del autor (-PcQuality): sombras un
# punto mas bajas, detalle lejano al 85 %, mas rapido.
# -MaximaCalidad: sin ese preajuste (sombras y detalle como en la consola), algo mas lento.
# -Teclado: teclado y raton estilo GTA V PC (VICTORY_KBM_GTA). F2 o la tecla ` activa/desactiva
#   la vista con raton. Solo funciona SIN mando conectado. -Sensibilidad 1.5 = raton mas rapido.
$extra = @{
    VICTORY_AMBIENT = '1.0'
    VICTORY_AMBIENT_AIR = '0.5'
    VICTORY_AMBIENT_ALPHA = '0.5'
    VICTORY_REFLECT_STANDIN_MOST = '0.75'
}
$nombre = 'final-v2'
$sw = @()
if ($MaximaCalidad) { $sw = @('NoPcQuality'); $nombre = 'final-v2-calidad' }
if ($Teclado) { $extra.VICTORY_KBM_GTA = '1'; $extra.VICTORY_MOUSE_SENS = $Sensibilidad }
& (Join-Path $PSScriptRoot 'ReVIctory_jugar.ps1') -Build release -Nombre $nombre -FsrVersion 4 -Extra $extra -Switches $sw
