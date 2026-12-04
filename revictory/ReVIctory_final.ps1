param([switch]$MaximaCalidad, [switch]$Teclado, [string]$Sensibilidad = '1.0', [ValidateSet('quality','balanced','performance')][string]$Fsr = 'quality', [switch]$SinFrameGen, [switch]$Ventana, [switch]$AjustesAntiguos, [switch]$SinAntiParpadeo, [switch]$SinParpadeoLento)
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
# v3 (v0.5.0): el autor rehizo los interiores, asi que por defecto van SUS valores.
# -AjustesAntiguos: nuestros valores de la v2 (AMBIENT 1.0, AIR 0.5, ALPHA 0.5, STANDIN_MOST 0.75), para comparar.
$extra = @{}
if ($AjustesAntiguos) {
    $extra = @{ VICTORY_AMBIENT = '1.0'; VICTORY_AMBIENT_AIR = '0.5'; VICTORY_AMBIENT_ALPHA = '0.5'; VICTORY_REFLECT_STANDIN_MOST = '0.75' }
}
# PR #42 (orden de listas) medida el 4-12: sube el tiempo 'thin' de 5,6 a 35 ms y baja a 17 fps
# en zonas muy cargadas. Si el ejecutable la lleva, queda apagada aqui.
# -SinParpadeoLento: la deja encendida (quita el parpadeo del fondo lejano, pero ~24 fps de media).
if (-not $SinParpadeoLento) { $extra.VICTORY_THIN_ORDER = '0' }
$nombre = 'final-v3'
$sw = @()
if (-not $Ventana) { $sw += 'Borderless' }   # pantalla completa sin marco; -Ventana lo quita
if ($MaximaCalidad) { $sw += 'NoPcQuality'; $nombre = 'final-v3-calidad' }
if ($Fsr -ne 'quality') { $nombre += "-$Fsr" }
if ($SinFrameGen) { $nombre += '-sinfg' }
if ($AjustesAntiguos) { $nombre += '-antiguos' }
# -SinAntiParpadeo: apaga los dos cambios 'anti-parpadeo' nuevos de la v0.5.0 (prueba A/B del propio autor).
if ($SinAntiParpadeo) { $extra.VICTORY_OCCLUSION_FAR = '0'; $extra.VICTORY_SNAPSHOT_UAV_TABLES = '0'; $nombre += '-sinap' }
if ($SinParpadeoLento) { $nombre += '-orden' }
if ($Teclado) { $extra.VICTORY_KBM_GTA = '1'; $extra.VICTORY_MOUSE_SENS = $Sensibilidad }
& (Join-Path $PSScriptRoot 'ReVIctory_jugar.ps1') -Build release -Nombre $nombre -FsrVersion 4 -Fsr $Fsr -Extra $extra -Switches $sw -SinFrameGen:$SinFrameGen
