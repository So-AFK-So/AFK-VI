# AFK-VI

A personal build of [RAZDA4A XEN](https://github.com/crossducking/RAZDA4A-XEN) Wave 15
(itself a fork of [Marvisak/VIctory](https://github.com/Marvisak/VIctory)), tuned and
measured on **one PC: Radeon RX 9070 XT 16 GB + Ryzen 7 7800X3D + 32 GB RAM, Windows**.
The goal is a frame rate that stays even, not a high peak.

> **No game files, keys, executables or assets are here, and none will be.** You need
> your own dump of the game. Not affiliated with or endorsed by Rockstar Games,
> Take-Two or Microsoft. Source only, GPL-3.0-or-later like the code it comes from.

[Leer en español](README.es.md)

## Status (2026-12-01, superseded by the 2026-12-03 update below)

Measured on the PC above, Series S profile, FSR 3.1 frame generation (HUD kept out),
release build compiled for Zen 4 (`target-cpu=znver4`, fat LTO) with profile-guided
optimisation (PGO). Rendered (real) frame rate, grouped by draws per frame from the
runtime's own log, about 9 minutes of on-foot and driving play:

| Draws per frame | Rendered fps |
|---|---:|
| 1,000–4,000 | 23.3 |
| 4,000–6,000 | 21.1 |
| 6,000–8,000 | 18.9 |
| 8,000+ | 17.8 |
| **All action** | **20.2** (about 40 shown with frame generation) |

**This is not a steady 30 fps.** Why, from the same logs: per frame the CPU prepares
the frame's work for the card (19–27 ms, rising with draws), then waits for the card
(14–16 ms); the card sits idle while the CPU prepares. The two take turns instead of
working at the same time. Letting the title move on before the frame's results are back
gave exploded geometry for one frame here, so that is off.

For comparison, another build measured on the same CPU and GPU
([IHLAMUR123/victory-rdna4-9070xt](https://github.com/IHLAMUR123/victory-rdna4-9070xt))
reports 19–20 fps at 5,800–6,200 draws, 18.5 at 6–9k and 16.8 at 8–12k (Series X).

## What this build changes

Each change names where it comes from. Ones marked *untested here* compile and pass the
shader tests, but have not been played on this PC yet; figures for them are their
authors'.

| Change | Switch | Source | State |
|---|---|---|---|
| Zen 4 build, fat LTO, PGO (counters written every 60 s so a killed process still leaves a profile) | `compilar_pgo.ps1`, `--cfg salah_pgo` | this build | measured above |
| Present lag: the present waits only for what was queued before it (mode 2) | `VICTORY_PRESENT_LAG=2` | this build | played: no broken geometry; small gain. Mode 1 broke geometry and is not used |
| Adaptive pace: holds a whole frame rate the scene keeps and tells the title that rate | `VICTORY_PACE=1` (needs `VICTORY_FRAME_INTERVAL_MS=16.667`) | VIctory-Neo (`play --smooth`) | **tried and dropped here**: 18 min of play, it changed rate 151 times (13–28 fps) chasing this PC's uneven frames, cost about 2 fps and half the frames still took over 55 ms. Off in the presets |
| Indirect light: the three `PS_IntegrateEnvBRDF` programs may loop 4,096 times instead of 128, so the environment BRDF table gets written | `VICTORY_LONG_LOOPS` (on; `0` turns it off) | VIctory-Neo, found by gtport646 | on; played 30+ min, no device lost, no frame cost seen. Picture check still to do |
| Write faults ask about one page, not a whole region of memory | `VICTORY_PAGE_ASK` (on; `0` turns it off) | VIctory-Neo | **no gain measured here**: the write watch's own time was the same with it on (0.99 ms a frame) and off (0.85 ms). Off in the presets |

## Update 2026-12-01: ReVIctory is faster on this PC

Same PC, same route, rendered fps by draws per frame. ReVIctory ran the Series X profile
(2560×1440 rendered, FSR quality, FSR 4 frame generation, capped at 30), which is more work
for the card than this build's Series S profile.

| Draws per frame | AFK-VI (AFK_4) | ReVIctory `diag` | ReVIctory release, Zen 4 + PR #3 + light fix |
|---|---:|---:|---:|
| 1,000–4,000 | 22.8 | 27.3 | **28.3** |
| 4,000–6,000 | 19.5 | 22.2 | **24.3** |
| 6,000–8,000 | 16.1 | 18.4–20.6 | **22.4** |
| 8,000+ | 16.6 | 17.4–18.0 | **19.5** |

27 minutes for the last column, no crash; few long hitches felt (some on the road; the
release build has no counters to measure them). FSR *balanced* (2258×1270) instead of
*quality* gave the same rates within noise (CPU-bound), so quality stays.

**This is now the recommended setup:** see [revictory/](revictory/README.md). Known there:
faces sometimes lose their skin for a while; bright dust specks indoors; interiors lit by
lamps are dark (ReVIctory's F7 raises its fill light).

## Update 2026-12-09: ReVIctory v0.10.0 ("v6") — 30 fps held almost everywhere, keyboard and mouse

Four upstream releases in five days (v0.6.0 → v0.10.0) did most of the work: the author's own
keyboard and mouse (direct 1:1 mouse camera, keyboard driving, rebindable keys, on-screen key
prompts), a fix for the 0x887A0006 GPU hang, and a long list of AMD-side optimizations
(lighter ambient light, reclaimed VRAM copies, draw-thread work). Carried here now: the light
patch and a small driving patch. Same PC, max quality, FSR 4 quality + frame generation,
borderless 4K, fps by scene load:

| Version (cap) | Light | Medium | Heavy | Very heavy | Average |
|---|---:|---:|---:|---:|---:|
| v3 = v0.5.0 (30) | 29.8 | 29.7 | 29.6 | 28.3 | 29.3 |
| v4 = v0.6.0 + thin split (30) | 29.7 | 29.7 | 28.8 | 26.6 | 28.7 |
| v5 = v0.7.0 + `663aedc` (30), 6 h 20 min | 29.9 | 29.9 | 29.6 | 27.8 | 29.4 |
| **v6 = v0.10.0 (30)**, 43 min | 30.0 | 30.0 | 29.8 | 28.4 | **29.8** |
| v6 (30), 2 h 39 min, busier route | 29.9 | 29.6 | 27.7 | 25.8 | 29.4 |
| v6 (30), 2 h 52 min, evening of 12-09, no crash | 30.0 | 30.0 | 29.9 | 28.9 | 29.7 |
| v6 (40), 28 min | 39.4 | 38.1 | 33.4 | 30.9 | 38.3 |
| v4 uncapped | 40.0 | 34.4 | 31.3 | 28.6 | 34.0 |

- **The 30 cap stays.** At 40 the program keeps up (87 % of the time at 35 or more), but the
  frame pace swings between 26 and 40 and it feels less smooth than a flat 30; and this PC
  rebooted three times in an hour at 40 (see below). The dense city is CPU-bound: lower
  render resolution or FSR balanced gives nothing.
- **v0.10.0 turns the title's own TAA off when FSR is on.** Here that left a dotted haze in
  bright openings of interiors and trails behind people. `VICTORY_KEEP_GAME_TAA=1` brings it
  back (fixed, confirmed by eye); it may cost about 2 fps in the heaviest scenes.
- **Keyboard and mouse** (`-Teclado`): the author's direct mouse camera feels right; our own
  stick-based mouse patches (`afk-teclado-raton-*`) are no longer needed. The author's default
  keys follow GTA V's button layout, which GTA VI changed, so `bindings-ejemplo.txt` remaps
  them (Shift run, Space jump, Ctrl crouch, R melee, Q focus mode, M map, Up phone).
  `afk-conduccion-v6.patch`: at the wheel, Space and Shift keep their buttons (handbrake /
  "hold to refuel", horn) instead of leaning the bike (`VICTORY_DRIVING_LEAN=0`); and
  **Page Down** hands the on-foot controls back while seated, for scripted scenes the title
  counts as driving (the wheelchair outside the hospital, where the left button must shoot).
- **Reboots.** This PC has rebooted itself 11 times since 12-02 while playing, at any cap and
  on every version: bugcheck `0x154` at first, `0x7A` (kernel data in-page error) once Windows
  memory compression was turned off, and every time Windows could not write the crash dump.
  The game cannot cause that on its own; it points at the SSD (Kingston Fury Renegade 2 TB) or
  the RAM. Launcher 43 turns off the SSD/PCIe power saving as a cheap test; firmware update
  and a one-module RAM test are next. Long sessions (6 h on 12-08) do pass.
- **Other forks checked for this card (12-09):** LarpCity (`gamingwithhomie/larp`, the
  former VIctory-AMD-UM) has an AMD channel with fixes for an RX 9070 shader-compiler crash
  (not this PC's failure); VIctory-Fast publishes 36.5 fps on the same CPU and card at 1440p
  without ray tracing but has not moved since 11-30; RAZDA4A Wave 11's 48–52 fps on a 9070 XT
  is Series S, 1080p, a static scene. None beats this setup at 4K, so it stays on ReVIctory.

## Update 2026-12-04: ReVIctory v0.5.0 — 29.3 fps average, interiors fixed

ReVIctory v0.3.0–v0.5.0 landed overnight (about 60 commits): the no-RT stand-in was rebuilt
around the title's own per-pixel interior stencil bit, audio decoding and reverb moved to their
own threads, plus barrier / card-pool / EcoQoS work. PRs #3, #9 and #24 were merged upstream,
so the only patch still carried here is the light one. Same PC, max quality, FSR 4 quality +
frame generation, 30 fps cap, borderless 4K:

| Draws per frame | v2 (12-03/04) | **v3 = v0.5.0 (`249f2aa`)** | v3 + PR #42 |
|---|---:|---:|---:|
| 1,000–4,000 | 29.8 | 29.8 | 29.0 |
| 4,000–6,000 | 29.8 | 29.7 | 24.6 |
| 6,000–8,000 | 28.3 | 29.6 | 21.8 |
| 8,000+ | 24.7 | **28.3** | 17.6 |
| Worst 5 % | 20.3 | 22.9 | 15.3 |
| Time at the 30 cap | 58 % | 75 % | 27 % |
| Average | 28.2 | **29.3** | 24.1 |

- **Interiors**: the fog, white specks and glowing eyes in bright or semi-open interiors
  (reported from this PC on 12-02) are gone with the author's default values; the v2 overrides
  (`VICTORY_AMBIENT*`, `VICTORY_REFLECT_STANDIN_MOST`) are no longer set.
- **Distant scenery blinks now and then** on v0.5.0 with thin lists.
  [PR #42](https://github.com/ReTerryDavis/ReVIctory/pull/42) (`VICTORY_THIN_ORDER`,
  staticman256) removes the blinking here too, but on this 8-core CPU the "thin" part of the
  frame goes from 5.6 ms to 35.4 ms at 8,000+ draws (2.2 → 28.6 ms at 6–8k), hence the last
  column. Kept off (`VICTORY_THIN_ORDER=0`); launcher 26 turns it on.
- FSR balanced instead of quality on v2: no change in any bucket (35 min), so the GPU is not
  the limit; quality stays.
- Borderless full screen (`-Borderless`) costs nothing.
- `VICTORY_OCCLUSION_FAR=0` + `VICTORY_SNAPSHOT_UAV_TABLES=0` (launcher 25): nearby trees fine either way, no clear fps difference in a short test.

## Update 2026-12-03: ReVIctory v0.2.0+ (surgical recomp) — 28 fps average, 30 held most of the time

Same PC, same kind of route. ReVIctory's author shipped v0.2.0 on 2026-12-02: a "surgical
recompilation" of 29 title functions (`VICTORY_RECOMP=2`), RAM/VRAM cuts, and the `nort`
preset. On this PC that halved the CPU time per frame (about 20 ms → 9–10 ms of preparing,
and the GPU→CPU readback from 7–13 ms to 0.4 ms). Rendered fps by draws per frame, 30 fps
cap, FSR 4 quality + FSR 4 frame generation, Series X profile:

| Draws per frame | v1 (12-02, + PR #9) | **v2 "PC High"** | **v2 max quality** |
|---|---:|---:|---:|
| 1,000–4,000 | 29.1 | 30.0 | 30.0 |
| 4,000–6,000 | 27.4 | 29.9 | 29.3 |
| 6,000–8,000 | 24.0 | 28.7 | 27.4 |
| 8,000+ | 20.4 | 25.8 | 24.2 |
| Worst 5 % of samples | 18.1 | 22.1 | 19.0–20.2 |
| Time at the 30 cap | — | 70 % | 53–63 % |

"PC High" is the author's `-PcQuality` preset (shadows one notch down, LOD 0.85); "max
quality" leaves the title's console levels (`-NoPcQuality`). Max quality costs 1–2 fps in the
heavy buckets and is the setup kept here. Three max-quality sessions on 12-03 (43, 83 and 37
minutes) gave the same numbers within 1 fps and no crash.

Also measured on 12-02, on top of v1:
- [PR #9](https://github.com/ReTerryDavis/ReVIctory/pull/9) (lane priority on uniform-core
  CPUs, luannzin): +1–2 fps in the 4–8k buckets, worst-5 % from 15–17 to 18 fps. **Kept.**
- [PR #10](https://github.com/ReTerryDavis/ReVIctory/pull/10) (`VICTORY_ALLOC_WATCHED_KB`,
  luannzin): no change on this CPU (A/B, 30 vs 68 minutes, all buckets within 1 fps). Dropped.
- Fat LTO + `target-cpu=znver4` are still on; PGO gave nothing on v1 and was not retried.
- Keyboard + mouse (`VICTORY_KBM_GTA=1`) costs nothing but mouse look drives a virtual stick,
  so it is not PC-smooth; the pad stays.

Still open: fog, white specks and glowing eyes in bright or semi-open interiors (hangars,
rooms with big windows). ReVIctory's indoor stand-ins do not engage there (the view is gated
as out of doors); lowering `VICTORY_REFLECT_STANDIN_MOST` to 0 live changed nothing. Reported
upstream with screenshots. Scripts, patches and details: [revictory/](revictory/README.md).

## Test log

**2026-12-01**, same PC, same day, back to back (rendered fps by draws per frame):

| Draws per frame | Old exe (AFK_2) | New exe, light fix only (AFK_4) |
|---|---:|---:|
| 1,000–4,000 | 25.8 | 24.8 |
| 4,000–6,000 | 14.1 | 20.3 |
| 6,000–8,000 | 13.1 | 16.9 |
| 8,000+ | (15 s only) | 15.6 |

Both ran slower than the day before (table above): RAM was at 27–29 of 31 GB in use.

**2026-12-01, after a clean restart**, AFK_4 (new exe, light fix only), 20 minutes of
street, city driving, quiet area and an interior; no crash, no broken geometry:

| Draws per frame | Rendered fps |
|---|---:|
| 1,000–4,000 | 22.8 |
| 4,000–6,000 | 19.5 |
| 6,000–8,000 | 16.1 |
| 8,000+ | 16.6 |
| **All action** | **20.0** |

Frame preparation took 24.1 ms a frame, the same as the old exe's best run (24.3). Of
the frames, 20 % took over 55 ms and 8 % over 70 ms. The light fix shows no frame cost;
neither does it make the build faster. Comparisons are only made between runs of the
same day.

## Known issues

(These are for the RAZDA4A build. For ReVIctory, see the 2026-12-09 update above and
[revictory/README.md](revictory/README.md); that is the version in use.)

- Not 30 fps everywhere; dense city streets sit at 17–19 rendered fps.
- Faces sometimes stretch for a moment while their pipelines are still being made.
- One compute pipeline is never made: AMD's shader compiler crashes on it every run
  (caught, the work is skipped).
- AMD Fluid Motion Frames (AFMF) must be **off**, globally and in the game's profile:
  with it on, presents blocked 63–85 ms a frame here.
- With 32 GB of RAM the game runs close to the limit: close browsers and Discord first.

## Use

**ReVIctory (in use):** follow the steps in [revictory/README.md](revictory/README.md).

**RAZDA4A build (older):**

1. Install RAZDA4A XEN Wave 15 as its own instructions say ([docs/README-RAZDA4A.md](docs/README-RAZDA4A.md)).
2. Install Rust and the MSVC build tools, then from this folder:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\compilar_estable.ps1 -Destino "C:\path\to\RAZDA4A-XEN"
   ```

   It builds `RAZDA4A_XEN_estable.exe` into that folder (`compilar_pgo.ps1 -Paso 1|2`
   makes the PGO build).
3. Copy `presets\afk\AFK_4_Recomendado.bat` into the same folder and run it. Its log goes to
   `logs\afk.log`. (`AFK_3_Estable.bat` is the adaptive-pace test, kept for comparison.)

## Credits

- **crossducking** and contributors: RAZDA4A XEN, the base of everything here.
- **Marvisak** and contributors: VIctory.
- **[VIctory-Neo](https://github.com/KyleS98/VIctory-Neo)** and **gtport646**: adaptive pace, long loops, one-page fault questions.
- **Frutiger2**, **mavis-9070xt**, **Vice-Tay**: their published measurements guided what
  was and was not tried.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
