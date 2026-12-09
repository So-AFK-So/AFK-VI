param([switch]$MaximaCalidad, [switch]$Teclado, [string]$Sensibilidad = '1.0', [switch]$RatonStick, [ValidateSet('quality','balanced','performance')][string]$Fsr = 'quality', [switch]$SinFrameGen, [switch]$Ventana, [switch]$SinThinSplit, [switch]$SinTaaJuego, [ValidateSet('30','40','50','60','0')][string]$Fps = '30')
# ReVIctory final de Salah, v6 (v0.10.0 del autor + nuestro parche de luz).
# FSR 4 (calidad) + generacion de fotogramas FSR 4, limite 30 fps reales, pantalla completa sin marco.
# -MaximaCalidad: sin el preajuste "PC High" (sombras y detalle como en la consola).
# -Fps 40|50|60|0: tope de fotogramas reales (0 = sin tope).
# -SinThinSplit: apaga el reparto de la lista de dibujo (en la v0.7.0 viene encendido de serie).
# -Teclado: teclado y raton DEL AUTOR (ya no hace falta nuestro parche):
#     raton directo 1:1 a la camara, conduccion detectada sola (W/S aceleran/frenan en vehiculo),
#     avisos del juego con teclas. Las teclas se cambian dentro del juego: F1 -> Keyboard & Mouse.
#     F2 (o la tecla `) activa/desactiva la vista con raton. Solo funciona SIN mando conectado.
#   -Sensibilidad 1.5 = raton mas rapido; 0.7 = mas lento.
#   -RatonStick: raton por el stick falso (el modo antiguo), por si el directo diera problemas.
$extra = @{}
$nombre = 'final-v6'
$sw = @()
# La v0.10.0 apaga de serie el suavizado propio del juego (TAA) cuando hay FSR. El 9-12 eso dejo una
# neblina punteada en las aberturas de interiores y estelas en la gente. Lo volvemos a encender.
# -SinTaaJuego: lo deja apagado, como trae el autor.
if (-not $SinTaaJuego) { $extra.VICTORY_KEEP_GAME_TAA = '1' } else { $nombre += '-sintaa' }
if (-not $Ventana) { $sw += 'Borderless' }
if ($MaximaCalidad) { $sw += 'NoPcQuality'; $nombre += '-calidad' }
if ($Fsr -ne 'quality') { $nombre += "-$Fsr" }
if ($SinFrameGen) { $nombre += '-sinfg' }
if ($SinThinSplit) { $extra.VICTORY_THIN_SPLIT = '0'; $nombre += '-sinsplit' }
if ($Fps -ne '30') { $extra.VICTORY_FRAME_INTERVAL_MS = @{ '40' = '25'; '50' = '20'; '60' = '16.667'; '0' = '0' }[$Fps]; $nombre += "-fps$Fps" }
if ($Teclado) {
    $extra.VICTORY_KBM_GTA = '1'; $extra.VICTORY_MOUSE_SENS = $Sensibilidad
    $extra.VICTORY_KEYBOARD_DRIVING = '1'
    $extra.VICTORY_DRIVING_LEAN = '0'   # (parche afk) en vehiculo Espacio = boton A (freno de mano, repostar) y Shift = claxon, sin inclinar
    $extra.VICTORY_VEHICLE_AUTO_CENTER = 'auto'   # en vehiculo la camara espera 1,5 s tras mover el raton y luego se centra (como GTA V PC)
    $extra.VICTORY_PROMPTS = 'keyboard'
    $nombre += '-teclado'
    # 0.0007 rad por paso de raton = los 0,04 grados que usabamos con el raton medido (el autor trae 0.0015, el doble).
    if (-not $RatonStick) { $extra.VICTORY_MOUSE_CAMERA = 'direct'; $extra.VICTORY_MOUSE_CAMERA_SENS = '0.0007' } else { $nombre += '-stick' }
}
& (Join-Path $PSScriptRoot 'ReVIctory_jugar.ps1') -Build release -Nombre $nombre -FsrVersion 4 -Fsr $Fsr -Extra $extra -Switches $sw -SinFrameGen:$SinFrameGen
