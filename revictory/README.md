# ReVIctory, tuned for an RX 9070 XT + Ryzen 7 7800X3D

Scripts and four small patches that set up [ReTerryDavis/ReVIctory](https://github.com/ReTerryDavis/ReVIctory)
next to a RAZDA4A install, without touching it, and build it for this PC. All credit for
ReVIctory goes to its author; the patches here are small and three of them are other
people's pull requests, carried until they are merged.

**Current: v6** = ReVIctory v0.10.0 (commit `dd307da3`, 2026-12-09) + `afk-luz-interiores-v6.patch`
+ `afk-conduccion-v6.patch`, built with `-C target-cpu=znver4` and fat LTO. Measured results are
in the [main README](../README.md).

## Layout the scripts expect

```
<folder>\
  RAZDA4A-XEN-main\config.bat     (GAME_DIR is read from here; saves are copied, not moved)
  ReVIctory\                      (the clone; made by step 1)
  ReVIctory-datos\                (cache, saves copy, logs; made by step 1)
  ReVIctory_*.ps1 / *.bat         (these files)
  *.patch
```

## Steps (v6)

1. `ReVIctory_1_Instalar.bat`, once: clones ReVIctory, writes `victory.toml` (cache and data
   under `ReVIctory-datos`), copies the saves.
2. `ReVIctory_39_Actualizar_v6.bat`: fetches, resets the clone to the pinned commit, applies the
   two patches, builds **release** for Zen 4. Keeps the previous `victory.exe` in
   `target\release-v5\` and a copy of the saves in `ReVIctory-datos\data-copia-v5`.
3. `ReVIctory_17_Preparar_Shaders.bat`, after every upstream version that changes the shader
   translator (v0.10.0 does): `play.ps1 -Shaders`, then `-Warm`.
4. Play: **`ReVIctory_40_v6_Teclado_Tope30.bat`** (keyboard and mouse) or
   `ReVIctory_41_v6_Mando_Tope30.bat` (pad). Max quality (`-NoPcQuality`), borderless 4K, FSR 4
   quality + frame generation, 30 fps cap, the title's own TAA kept (`VICTORY_KEEP_GAME_TAA=1`).
   Logs: `ReVIctory-datos\logs\final-v6*.log`.

`ReVIctory_final_v6.ps1` switches: `-Teclado`, `-Fps 30|40|50|60|0`, `-Fsr quality|balanced|performance`,
`-SinFrameGen`, `-Ventana`, `-SinThinSplit`, `-SinTaaJuego`, `-RatonStick` (the author's
stick-based mouse instead of the direct one), `-Sensibilidad 1.0`.

### Keyboard and mouse (v0.7.0 and later)

- The author's implementation: direct 1:1 mouse camera (`VICTORY_MOUSE_CAMERA=direct`; our
  sensitivity `0.0007`), keyboard driving with automatic seat detection
  (`VICTORY_KEYBOARD_DRIVING=1`), key prompts drawn as keys (`VICTORY_PROMPTS=keyboard`),
  rebindable keys in F1 → Keyboard & Mouse (saved in `%LOCALAPPDATA%\revictory\bindings.txt`).
- `bindings-ejemplo.txt`: the default keys follow GTA V's pad layout; GTA VI moved jump, run,
  crouch and melee, so this file remaps them: Shift run, Space jump, Ctrl crouch, R melee,
  Q focus mode (both sticks), X cover, M pause/map, Up phone. Copy it over `bindings.txt` with
  the game closed.
- `afk-conduccion-v6.patch`: `VICTORY_DRIVING_LEAN=0` keeps Space (A: handbrake, "hold to
  refuel") and Shift (L3: horn) on their buttons at the wheel instead of leaning the bike; and
  **Page Down** hands the on-foot controls back while seated, toggled, for scripted scenes the
  title counts as driving (left mouse button must be the right trigger to shoot). F6–F9 are the
  author's ambient-light keys in v0.10.0, so not those.

## The patches

- `afk-luz-interiores-v6.patch` (applied): the three `PS_IntegrateEnvBRDF` programs may loop
  4,096 times instead of 128 so the environment BRDF table is written (`VICTORY_LONG_LOOPS`;
  from VIctory-Neo, found by gtport646). `-v5` is for v0.7.0, `-v4` for v0.6.0, `-v3` for
  v0.5.0, `-v2` for v0.2.0, the unnumbered one for `925ac0a`.
- `afk-conduccion-v6.patch` (applied): see above.
- `afk-teclado-raton-v6.patch` and earlier (v0.6.0 only, retired): our own `VICTORY_KBM_GTA=2`
  mouse (angle-true look from stick speeds measured in game with F5), driving layer on F3, GTA VI
  key table, key prompts, and a port of PR #210 (direct mouse). Superseded by the author's KBM.
- `revictory-pr42-parpadeo.patch` (not applied): [PR #42](https://github.com/ReTerryDavis/ReVIctory/pull/42)
  (staticman256). Removes the distant blinking but raised the frame's "thin" time from 5.6 to
  35.4 ms at 8,000+ draws on a 7800X3D.
- `revictory-memoria-pr3.patch`, `revictory-pr9-prioridad.patch`, `revictory-pr24-cierres.patch`:
  only for the v2 flow; upstream since v0.3.0.

## Other files

- `ReVIctory_13_Diagnostico.bat` / `ReVIctory_diagnostico.ps1`: read-only Windows diagnostics
  after a crash or reboot (Kernel-Power 41 with the bugcheck code, WHEA, app crashes,
  low-memory events, disk health, RAM speed, BIOS and driver versions) into
  `ReVIctory-datos\diagnostico.txt`.
- `ReVIctory_14/15`: turn Windows memory compression off / back on (admin).
- `ReVIctory_43/44` / `ReVIctory_disco_energia.ps1`: turn the SSD and PCIe link power saving
  off / back to defaults in the active power plan (no reboot needed).
- Older launchers, kept for reference: `11`/`20` (v4 flow through `ReVIctory_final.ps1`),
  `27`/`28` 40 fps and uncapped, `29` update to v4, `30`–`34` thin split, uncapped and mouse
  tests, `35`–`37` v5, `42` v6 at 40 fps; `2`–`10`, `16`, `23` for v1–v3.
- `reporte/`: the 12-02 report on fog, white specks and glowing eyes in interiors on v0.1/v0.2
  (fixed upstream in v0.5.0).

## Hardware notes from this PC

- RAM EXPO at 6000 and 5600 MT/s rebooted the PC within minutes of play; stock 5200 is better,
  but it still reboots: 11 times from 12-02 to 12-09 at every cap and version, bugcheck `0x154`
  and, after memory compression was turned off, `0x7A`; Windows never managed to write the
  dump. Suspects: the SSD (Kingston Fury Renegade 2 TB, 89 % full) or the RAM. Next: SSD
  firmware, one-module RAM test.
- ReVIctory's author lists 64 GB RAM as recommended; with 32 GB this title sits at the limit.
- Lower render resolution gives no fps: the limit in the dense city is the CPU side (title
  logic plus translation), not the GPU.
- Monitor: 4K, 144 Hz. A 40 fps cap (80 shown with frame generation) works but swings with the
  scene; a flat 30 feels smoother here.
