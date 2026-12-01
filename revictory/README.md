# ReVIctory, tuned for an RX 9070 XT + Ryzen 7 7800X3D

Scripts and two patches that set up [ReTerryDavis/ReVIctory](https://github.com/ReTerryDavis/ReVIctory)
(commit `925ac0a`, 2026-11-29) next to a RAZDA4A install, without touching it, and build it
for this PC. All credit for ReVIctory goes to its author; the patches here are small.

## Layout the scripts expect

```
<folder>\
  RAZDA4A-XEN-main\config.bat     (GAME_DIR is read from here; saves are copied, not moved)
  ReVIctory_*.ps1 / *.bat         (these files)
  *.patch
```

## Steps

1. `ReVIctory_1_Instalar.bat`: clones ReVIctory at `925ac0a`, writes `victory.toml`, copies
   the saves, builds the `diag` profile, translates and warms shaders.
2. `ReVIctory_3_Luz.bat`: applies `afk-luz-interiores.patch` (indirect light) and rebuilds `diag`.
3. `ReVIctory_4_Compilar_Optimizado.bat`: applies both patches and builds **release** for Zen 4
   (`-C target-cpu=znver4`, fat LTO).
4. Play with `ReVIctory_5_Jugar_Optimizado.bat` (Series X profile, FSR quality + FSR frame
   generation, 30 fps cap). Log: `ReVIctory-datos\logs\optimizado.log`.

## The patches

- `afk-luz-interiores.patch`: the three `PS_IntegrateEnvBRDF` programs may loop 4,096 times
  instead of 128 so the environment BRDF table is written (`VICTORY_LONG_LOOPS`; from
  VIctory-Neo, found by gtport646). ReVIctory cuts pixel loops at 128 like the others.
- `revictory-memoria-pr3.patch`: [ReVIctory PR #3](https://github.com/ReTerryDavis/ReVIctory/pull/3)
  by FeelsGoodMan2, unmerged there: title memory in 64 MB sections, against long hitches on
  32 GB PCs. `VICTORY_SECTION_MB=0` turns it off without rebuilding.
