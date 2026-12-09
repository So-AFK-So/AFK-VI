param([switch]$MaximaCalidad, [switch]$Teclado, [string]$Sensibilidad = '1.0', [string]$RatonSuavizadoMs = '20', [string]$RatonZonaMuerta = '0.03', [string]$RatonCurva = '1.0', [ValidateSet('quality','balanced','performance')][string]$Fsr = 'quality', [switch]$SinFrameGen, [switch]$Ventana, [switch]$AjustesAntiguos, [switch]$SinAntiParpadeo, [switch]$SinParpadeoLento, [switch]$ThinSplit, [switch]$RatonDirecto, [ValidateSet('30','40','50','60','0')][string]$Fps = '30')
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
# Memoria de la grafica: objetivo 80 % en vez de 85 %. El 6-12 la tarjeta dejo de responder (0x887A0006)
# con la memoria al 88 % y el aviso 'the card has no room for more'. Mas margen antes de llenarse.
$extra.VICTORY_VRAM_TARGET_PERCENT = '80'
$nombre = 'final-v4'
$sw = @()
if (-not $Ventana) { $sw += 'Borderless' }   # pantalla completa sin marco; -Ventana lo quita
if ($MaximaCalidad) { $sw += 'NoPcQuality'; $nombre = 'final-v4-calidad' }
if ($Fsr -ne 'quality') { $nombre += "-$Fsr" }
if ($SinFrameGen) { $nombre += '-sinfg' }
if ($AjustesAntiguos) { $nombre += '-antiguos' }
# -SinAntiParpadeo: apaga los dos cambios 'anti-parpadeo' nuevos de la v0.5.0 (prueba A/B del propio autor).
if ($SinAntiParpadeo) { $extra.VICTORY_OCCLUSION_FAR = '0'; $extra.VICTORY_SNAPSHOT_UAV_TABLES = '0'; $nombre += '-sinap' }
if ($SinParpadeoLento) { $nombre += '-orden' }
# -ThinSplit: reparte la lista grande de dibujo entre varios nucleos (v0.6.0, apagado por defecto).
if ($ThinSplit) { $extra.VICTORY_THIN_SPLIT = '1'; $nombre += '-split' }
# -Fps 40|50|60|0: tope de fotogramas reales (0 = sin tope). Con generacion de fotogramas la pantalla muestra el doble.
if ($Fps -ne '30') { $extra.VICTORY_FRAME_INTERVAL_MS = @{ '40' = '25'; '50' = '20'; '60' = '16.667'; '0' = '0' }[$Fps]; $nombre += "-fps$Fps" }
# -Teclado: VICTORY_KBM_GTA=2 (necesita afk-teclado-raton.patch): F2 raton, F3 cambia entre a pie y conduciendo.
#   Ajustes del raton (sin recompilar): -Sensibilidad, -RatonSuavizadoMs (20), -RatonZonaMuerta (0.03; en el juego la zona muerta del stick derecho esta a 0), -RatonCurva (1.0)
if ($Teclado) {
    $extra.VICTORY_KBM_GTA = '2'; $extra.VICTORY_MOUSE_SENS = $Sensibilidad
    $extra.VICTORY_MOUSE_TAU_MS = $RatonSuavizadoMs; $extra.VICTORY_MOUSE_DEADZONE = $RatonZonaMuerta; $extra.VICTORY_MOUSE_CURVE = $RatonCurva
    $extra.VICTORY_PROMPTS = 'keyboard'   # los botones del juego se dibujan como teclas
    # Raton 'de angulo real': F5 dentro del juego mide como gira la camara y lo guarda aqui.
    $extra.VICTORY_MOUSE_CALIB = (Join-Path $PSScriptRoot 'ReVIctory-datos\raton-medido.txt')
    $nombre += '-teclado'
    # -RatonDirecto: el raton mueve la camara del juego directamente (PR #210 del repo, sin stick falso ni tope de giro).
    #   Si el juego no es la version compatible, se queda solo con el stick medido (F5).
    if ($RatonDirecto) { $extra.VICTORY_MOUSE_CAMERA = 'direct'; $extra.VICTORY_MOUSE_CAMERA_SENS = '0.0007'; $nombre += '-directo' }
}
& (Join-Path $PSScriptRoot 'ReVIctory_jugar.ps1') -Build release -Nombre $nombre -FsrVersion 4 -Fsr $Fsr -Extra $extra -Switches $sw -SinFrameGen:$SinFrameGen
