# ReVIctory, tuned for an RX 9070 XT + Ryzen 7 7800X3D

Scripts and four small patches that set up [ReTerryDavis/ReVIctory](https://github.com/ReTerryDavis/ReVIctory)
next to a RAZDA4A install, without touching it, and build it for this PC. All credit for
ReVIctory goes to its author; the patches here are small and three of them are other
people's pull requests, carried until they are merged.

**Current: v3** = ReVIctory v0.5.0 (commit `249f2aa`, 2026-12-04) + the light patch, built with
`-C target-cpu=znver4` and fat LTO. PRs #3, #9 and #24, carried here for v2, are merged upstream.
Measured results are in the [main README](../README.md).

## Layout the scripts expect

```
<folder>\
  RAZDA4A-XEN-main\config.bat     (GAME_DIR is read from here; saves are copied, not moved)
  ReVIctory\                      (the clone; made by step 1)
  ReVIctory-datos\                (cache, saves copy, logs; made by step 1)
  ReVIctory_*.ps1 / *.bat         (these files)
  *.patch
```

## Steps (v3)

1. `ReVIctory_1_Instalar.bat`, once: clones ReVIctory, writes `victory.toml` (cache and data
   under `ReVIctory-datos`), copies the saves.
2. `ReVIctory_23_Actualizar_v3.bat`: fetches, resets the clone to the pinned commit, applies
   `afk-luz-interiores-v3.patch`, builds **release** for Zen 4. Keeps the v2 `victory.exe` in
   `target\release-v2\` and a copy of the saves in `ReVIctory-datos\data-copia-v2`.
3. `ReVIctory_17_Preparar_Shaders.bat`, once per translator change (v0.2.0 and v0.5.0 both
   changed it): `play.ps1 -Shaders`, then `-Warm`.
4. Play: `ReVIctory_11_Jugar_Final.bat` — max quality (`-NoPcQuality`), borderless 4K, FSR 4
   quality + frame generation, 30 fps cap, the author's default lighting values, and
   `VICTORY_THIN_ORDER=0` (only matters if PR #42 is applied). Logs:
   `ReVIctory-datos\logs\final-v3*.log`.

Other launchers, all through `ReVIctory_final.ps1`: `18` "PC High" preset, `20` keyboard and
mouse, `21` FSR balanced, `22` no frame generation, `24` the v2 indoor overrides, `25`
`VICTORY_OCCLUSION_FAR=0` + `VICTORY_SNAPSHOT_UAV_TABLES=0`, `26` PR #42's order on (no distant
blinking, about 24 fps average here).

## The patches

- `afk-luz-interiores-v3.patch` (applied): the three `PS_IntegrateEnvBRDF` programs may loop
  4,096 times instead of 128 so the environment BRDF table is written (`VICTORY_LONG_LOOPS`;
  from VIctory-Neo, found by gtport646). Rebased on v0.5.0; `-v2` is for v0.2.0, the unnumbered
  one for `925ac0a`.
- `revictory-pr42-parpadeo.patch` (not applied): [PR #42](https://github.com/ReTerryDavis/ReVIctory/pull/42)
  (staticman256). Removes the distant blinking but raises the frame's "thin" time from 5.6 to
  35.4 ms at 8,000+ draws on a 7800X3D. To try it, add it to the list in
  `ReVIctory_actualizar_v3.ps1` and play with launcher 26.
- `revictory-memoria-pr3.patch`, `revictory-pr9-prioridad.patch`, `revictory-pr24-cierres.patch`:
  only for the v2 flow (`ReVIctory_16_Actualizar_v2.bat`); upstream since v0.3.0.

Tried and dropped on v1: [PR #10](https://github.com/ReTerryDavis/ReVIctory/pull/10) (no change
on this CPU; also upstream now, off by default).

## Other files

- `ReVIctory_13_Diagnostico.bat` / `ReVIctory_diagnostico.ps1`: read-only Windows diagnostics
  after a crash or reboot (Kernel-Power 41 details with the bugcheck code, WHEA, app crashes,
  low-memory events, disk health, RAM speed, BIOS and driver versions, memory-diagnostic
  results) into `ReVIctory-datos\diagnostico.txt`. Written when this PC rebooted four times
  with bugcheck `0x154 UNEXPECTED_STORE_EXCEPTION` (three with RAM EXPO on, one at stock with
  RAM at 30.5 of 31 GB); RAM test pending.
- `reporte/`: the 12-02 report on fog, white specks and glowing eyes in bright or semi-open
  interiors on v0.1/v0.2. Fixed by v0.5.0's stencil interior mask.
- `ReVIctory_2..6`, `ReVIctory_luz.ps1`, `ReVIctory_optimizado.ps1` (v1, `925ac0a`) and
  `ReVIctory_16_Actualizar_v2.bat` (v2, `631b2ed`): kept for reference.

## Hardware notes from this PC

- RAM EXPO at 6000 and 5600 MT/s rebooted the PC within minutes of play; stock 5200 is stable.
- ReVIctory's author now lists 64 GB RAM as recommended; with 32 GB this title sits at the limit.
- Lower render resolution gave no fps on v1 or v2: the limit is the CPU side (title logic
  plus translation), not the GPU.
