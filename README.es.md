# AFK-VI (en español)

Versión personal de [RAZDA4A XEN](https://github.com/crossducking/RAZDA4A-XEN) Wave 15,
ajustada y medida en **un solo PC: Radeon RX 9070 XT 16 GB + Ryzen 7 7800X3D + 32 GB de RAM**.
El objetivo es que los fps sean regulares, no tener picos altos.

> Aquí no hay archivos del juego, claves ni ejecutables. Necesitas tu propia copia.
> Proyecto no oficial, sin relación con Rockstar Games, Take-Two ni Microsoft.

## Estado (1-12-2026)

Fps reales (sin contar los generados), perfil Series S, según cuántos objetos dibuja la escena:

| Objetos por fotograma | Fps reales |
|---|---:|
| 1.000–4.000 | 23,3 |
| 4.000–6.000 | 21,1 |
| 6.000–8.000 | 18,9 |
| más de 8.000 | 17,8 |
| **Media en acción** | **20,2** (unos 40 con generación de fotogramas) |

**No son 30 fps estables.** El procesador prepara cada fotograma (19–27 ms) y después
espera a la gráfica (14–16 ms): se turnan en vez de trabajar a la vez.

## Qué cambia

- Compilado para Zen 4 y optimizado con PGO (medido arriba).
- `VICTORY_PRESENT_LAG=2`: espera menos al mostrar cada fotograma, sin romper la geometría.
- `VICTORY_PACE=1`: limitador que se adapta a cada escena (de VIctory-Neo). **Probado y descartado en este PC**: costaba unos 2 fps y no estabilizaba.
- Luz indirecta corregida en interiores (de VIctory-Neo). Activada; más de 30 min jugados sin fallos.
- Consulta de memoria más rápida (de VIctory-Neo). **Sin mejora medida en este PC**; desactivada en los presets.

Preset recomendado: `presets/afk/AFK_4_Recomendado.bat`.

## Actualización 1-12-2026: ReVIctory va mejor en este PC

Con [ReVIctory](https://github.com/ReTerryDavis/ReVIctory) compilado para Zen 4, con la mejora de
memoria (PR #3 de FeelsGoodMan2) y la luz corregida: 28,3 / 24,3 / 22,4 / 19,5 fps reales según
la carga de la escena, frente a 22,8 / 19,5 / 16,1 / 16,6 con AFK-VI. Scripts e instrucciones en
[revictory/](revictory/README.md).

## Actualización 9-12-2026: ReVIctory v0.10.0 ("v6") — 30 fps casi siempre, con teclado y ratón

El autor sacó cuatro versiones en cinco días (v0.6.0 → v0.10.0): teclado y ratón propios (ratón
directo a la cámara, conducción con teclado, teclas reasignables y avisos en pantalla con las
teclas), arreglo del cuelgue de la gráfica 0x887A0006 y muchas optimizaciones para AMD. Aquí solo
quedan el parche de luz y uno pequeño de conducción. Fps reales, máxima calidad, 4K con FSR 4:

| Versión (tope) | Ligera | Media | Cargada | Muy cargada | Media |
|---|---:|---:|---:|---:|---:|
| v3 = v0.5.0 (30) | 29,8 | 29,7 | 29,6 | 28,3 | 29,3 |
| v5 = v0.7.0 (30), 6 h 20 min | 29,9 | 29,9 | 29,6 | 27,8 | 29,4 |
| **v6 = v0.10.0 (30)** (la que uso) | 30,0 | 30,0 | 29,8 | 28,4 | **29,8** |
| v6 (30), 2 h 52 min, noche del 9-12, sin cuelgues | 30,0 | 30,0 | 29,9 | 28,9 | 29,7 |
| v6 (40) | 39,4 | 38,1 | 33,4 | 30,9 | 38,3 |

- **Se queda el tope de 30.** A 40 el programa llega, pero el ritmo salta entre 26 y 40 y se
  nota menos fluido que 30 fijos; además el PC se reinició tres veces en una hora a 40.
- La v0.10.0 apaga el suavizado propio del juego y salía una neblina punteada en las aberturas
  de interiores. `VICTORY_KEEP_GAME_TAA=1` lo vuelve a encender y la neblina desaparece.
- **Teclado y ratón:** el ratón directo del autor va fluido. `bindings-ejemplo.txt` adapta las
  teclas al reparto de GTA VI (Shift correr, Espacio saltar, Ctrl agacharse, R golpear, Q modo
  foco, M mapa, flecha arriba teléfono). `afk-conduccion-v6.patch`: en vehículo, Espacio y Shift
  conservan su botón (freno de mano / repostar, claxon), y **AvPág** devuelve los controles de a
  pie estando sentado (escena de la silla de ruedas, donde hay que disparar).
- **Reinicios del PC:** 11 desde el 2-12, con cualquier tope y versión (errores `0x154` y `0x7A`,
  y Windows nunca pudo guardar el informe). Apunta al SSD o a la RAM, no al juego. El lanzador 43
  quita el ahorro de energía del disco como primera prueba.
- **Otros repos revisados (9-12):** LarpCity, VIctory-Fast y RAZDA4A Wave 11. Ninguno mejora esta
  configuración en 4K. Detalles en [README.md](README.md) y [revictory/](revictory/README.md).

## Actualización 4-12-2026: ReVIctory v0.5.0 — 29,3 fps de media e interiores arreglados

El autor publicó las versiones 0.3.0 a 0.5.0 (interiores rehechos con la máscara de interior del
propio juego, audio en hilos propios, más optimizaciones) y fusionó las PR #3, #9 y #24. Fps reales
por carga de escena (ligera / media / cargada / muy cargada), máxima calidad, tope de 30:

| Versión | Ligera | Media | Cargada | Muy cargada | Media |
|---|---:|---:|---:|---:|---:|
| v2 (3/4-12) | 29,8 | 29,8 | 28,3 | 24,7 | 28,2 |
| **v3 = v0.5.0** (la que uso) | 29,8 | 29,7 | 29,6 | 28,3 | **29,3** |
| v3 + PR #42 | 29,0 | 24,6 | 21,8 | 17,6 | 24,1 |

La niebla, los puntos blancos y los ojos brillantes en interiores han desaparecido. Queda un
parpadeo ocasional del fondo lejano; la PR #42 lo quita pero cuesta demasiado en este procesador,
así que va apagada. Detalles en [README.md](README.md) y [revictory/](revictory/README.md).

## Actualización 3-12-2026: ReVIctory v0.2.0+ — 28 fps de media, 30 la mayor parte del tiempo

El autor de ReVIctory publicó la v0.2.0 el 2-12-2026 con una "recompilación quirúrgica" de 29
funciones del juego, recortes de RAM y VRAM y el preajuste `nort`. En este PC el tiempo de
procesador por fotograma bajó a la mitad (unos 20 ms → 9–10 ms). Fps reales según la carga
de la escena (ligera / media / cargada / muy cargada), tope de 30, FSR 4 calidad + generación
de fotogramas FSR 4, perfil Series X:

| Versión | Ligera | Media | Cargada | Muy cargada |
|---|---:|---:|---:|---:|
| v1 (2-12, con PR #9) | 29,1 | 27,4 | 24,0 | 20,4 |
| **v2 "PC High"** | 30,0 | 29,9 | 28,7 | 25,8 |
| **v2 máxima calidad** (la que uso) | 30,0 | 29,3 | 27,4 | 24,2 |

Tres partidas de 43, 83 y 37 minutos con la v2 en máxima calidad, mismas cifras y ningún cierre.
La PR #9 (prioridad de hilos) se queda (+1–2 fps); la PR #10 no aportó nada y se descartó. Queda
pendiente la niebla y los puntos blancos en interiores con mucha luz exterior (reportado al autor).
Scripts, parches y detalles: [revictory/](revictory/README.md).

Detalles, problemas conocidos e instrucciones: [README.md](README.md).
