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

Detalles, problemas conocidos e instrucciones: [README.md](README.md).
