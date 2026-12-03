# ReVIctory, tuned for an RX 9070 XT + Ryzen 7 7800X3D

Scripts and four small patches that set up [ReTerryDavis/ReVIctory](https://github.com/ReTerryDavis/ReVIctory)
next to a RAZDA4A install, without touching it, and build it for this PC. All credit for
ReVIctory goes to its author; the patches here are small and three of them are other
people's pull requests, carried until they are merged.

**Current: v2** = ReVIctory v0.2.0 + commit `631b2ed` (2026-12-03) + the patches below, built
with `-C target-cpu=znver4` and fat LTO. Measured results are in the
[main README](../README.md#update-2026-12-03-revictory-v020-surgical-recomp--28-fps-average-30-held-most-of-the-time).

## Layout the scripts expect

```
<folder>\
  RAZDA4A-XEN-main\config.bat     (GAME_DIR is read from here; saves are copied, not moved)
  ReVIctory\                      (the clone; made by step 1)
  ReVIctory-datos\                (cache, saves copy, logs; made by step 1)
  ReVIctory_*.ps1 / *.bat         (these files)
  *.patch
```

## Steps (v2)

1. `ReVIctory_1_Instalar.bat`, once: clones ReVIctory, writes `victory.toml` (cache and data
   under `ReVIctory-datos`), copies the saves.
2. `ReVIctory_16_Actualizar_v2.bat`: fetches, resets the clone to the pinned commit, applies
   the four patches, builds **release** for Zen 4 (15–30 min). Keeps the previous
   `victory.exe` in `target\release-v1\`.
3. `ReVIctory_17_Preparar_Shaders.bat`, once after the first v2 build: translates all shaders
   and warms the used pipelines (`play.ps1 -Shaders`, then `-Warm`). v0.2.0 changed the
   translator (`VICTORY_PORT_CBV=1`), so without this the first session stutters while up to
   ~900 pipelines compile in the background. Later rebuilds that do not touch the translator
   (such as `631b2ed`) do not need it again.
4. Play: `ReVIctory_11_Jugar_Final.bat` (max quality, pad) — or `18` (author's "PC High"
   preset: shadows one notch lower, LOD 0.85, 1–2 fps more in heavy scenes), `19` (same as 11),
   `20` (max quality + keyboard and mouse, `VICTORY_KBM_GTA=1`; unplug the pad).
   Logs: `ReVIctory-datos\logs\final-v2*.log`.

The launcher (`ReVIctory_final.ps1` → `ReVIctory_jugar.ps1` → ReVIctory's own `scripts\play.ps1`)
runs the Series X profile, FSR 4 quality + FSR 4 frame generation, 30 fps cap, skip intro, and
sets these indoor values (all live in F1 → Lighting):

| Setting | Default | Here | Why |
|---|---|---|---|
| `VICTORY_AMBIENT` | 0.8 | 1.0 | interiors less dark |
| `VICTORY_AMBIENT_AIR` | 0 | 0.5 | less white/brown fog veil |
| `VICTORY_AMBIENT_ALPHA` | 2 | 0.5 | dimmer glowing dust |
| `VICTORY_REFLECT_STANDIN_MOST` | 2 | 0.75 | fewer white speckles on floors |

## The patches (applied in this order)

- `afk-luz-interiores-v2.patch`: the three `PS_IntegrateEnvBRDF` programs may loop 4,096 times
  instead of 128 so the environment BRDF table is written (`VICTORY_LONG_LOOPS`; from
  VIctory-Neo, found by gtport646). Rebased on v0.2.0 (`afk-luz-interiores.patch` is the
  pre-v0.2.0 version).
- `revictory-memoria-pr3.patch`: [PR #3](https://github.com/ReTerryDavis/ReVIctory/pull/3)
  (FeelsGoodMan2): title memory in 64 MB sections, against long hitches on 32 GB PCs.
- `revictory-pr9-prioridad.patch`: [PR #9](https://github.com/ReTerryDavis/ReVIctory/pull/9)
  (luannzin): the lane-priority fix also applies on CPUs whose cores are all alike, such as
  the 7800X3D. Measured here: +1–2 fps in the 4–8k-draw buckets.
- `revictory-pr24-cierres.patch`: [PR #24](https://github.com/ReTerryDavis/ReVIctory/pull/24)
  (staticman256): two crash fixes found in an RX 9070 XT crash dump (a floor under the batch
  culling programs' stores, and descriptor views kept alive). Includes the merge with the
  light patch in `shader_cache.rs`.

Tried and dropped: [PR #10](https://github.com/ReTerryDavis/ReVIctory/pull/10)
(`VICTORY_ALLOC_WATCHED_KB`): no change on this CPU in a 30 vs 68 minute A/B.

## Other files

- `ReVIctory_13_Diagnostico.bat` / `ReVIctory_diagnostico.ps1`: read-only Windows diagnostics
  after a crash or reboot (Kernel-Power 41 details with the bugcheck code, WHEA, app crashes,
  low-memory events, disk health, RAM speed, BIOS and driver versions, memory-diagnostic
  results) into `ReVIctory-datos\diagnostico.txt`. Written when this PC rebooted four times
  with bugcheck `0x154 UNEXPECTED_STORE_EXCEPTION` (three with RAM EXPO on, one at stock with
  RAM at 30.5 of 31 GB); RAM test pending.
- `reporte/`: the upstream report on fog, white specks and glowing eyes in bright or semi-open
  interiors, where ReVIctory's indoor stand-ins do not engage. Lowering the reflection limit to
  0 live changed nothing there.
- `ReVIctory_2..6`, `ReVIctory_luz.ps1`, `ReVIctory_optimizado.ps1`: the v1 flow (commit
  `925ac0a`), kept for reference.

## Hardware notes from this PC

- RAM EXPO at 6000 and 5600 MT/s rebooted the PC within minutes of play; stock 5200 is stable.
- ReVIctory's author now lists 64 GB RAM as recommended; with 32 GB this title sits at the limit.
- Lower render resolution or faster RAM gave no fps on v1 (CPU-bound); v2 moved the limit.
