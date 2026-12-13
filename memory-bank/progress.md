# Gray Goo · 2026-12-12

The tour steers the actual goo. A player taking over keeps the current food, size and camera position. The menu starts a fresh world for the selected tier, including its correct obstacle sizes and growth target. The tide pool’s striped oysters release edible pearls on approach.

## Astra release

The public [Mac ZIP](https://github.com/armantark/gray-goo/releases/tag/release-2026-12-12) and [browser build](https://gray-goo.tarkavor.chatgpt.site) both came from 67e563f. The downloaded ZIP matched the local archive byte for byte (SHA-256 `e66bc109ca6ea499309f96e438998f1fac14f373cb9b2f5a83b171a34d220f2e`). The universal app is ad-hoc signed and unnotarized. Its signature passed verification after extraction. The live game pack, WebAssembly, JavaScript, cover and music credits matched the exported files.

Local evidence is in `builds/astramusic/`. Open the downloaded app with `-- --tour`, wait for nine shots and quit normally as in `check-download.sh` and `normal-tour.log`. The engine flag `--quit-after` bypasses the game's audio shutdown. `starts.log` covers the first meal at every starting size and the tour handoff. The browser checks cover the launcher, tour and gallery. The public page is in `live.png`.

The LilyPond sources match b2770b1. `checked.log` compares the pitches and counts of the rhythm parts, timing of shared bass and kick hits, rendered stems, decoded length and loop offsets. Each track measured −16.2 LUFS. The largest difference between the 50 ms before the loop point and the final 50 ms was 0.16 dB. To check playback in Godot, seek to 200 ms before the end, wait 600 ms of wall time and check the playhead against the imported loop offset. `loops.log` covers all four tracks, mute, resume and playback with the menu open. The comparison video pairs five seconds from each recording at −19 LUFS.

Only mixed performances ship. See [instrument credits](../licenses/Music.txt), [Muse Sounds game music guidance](https://www.musehub.com/learn/musesounds-for-video-game-music) and [Pianobook terms](https://www.pianobook.co.uk/terms-conditions/).

## Reproduction notes

Use the [README](../README.md) for build and test commands. Generated evidence is local under `builds/reef/`. The game uses randomized grip placement in ordinary play. Keep the route seed fixed to reproduce a missed bite. World randomization is a separate test.

- `scripts/route.sh builds/reef/verified-routes` exercises movement and growth on a fixed 60 Hz clock. The verified runs at 292d124 used level arguments `0 2 3` and `1` in separate invocations. Each won with zero missed contacts and no stall over two seconds. Repeats matched the jump times and completion times. The subsequent change at 8b3576e affects tour controls and highlights.
- `scripts/check_worlds.gd` with `-- --trials=8 --seed=9217` passed 32 world trials and 160 tier budgets in `mixture.log`. Body, obstacle and wheel checks passed. `after-starts.log` records a first bite from each of 20 menu starts, plus tour takeover, pause and resume.
- `packaged-tour.log` records all nine shots in the Mac export with dummy audio. The browser check used the packed build in WebGL 2 at 1440×810 and 960×540. Check a physical Shift with code ShiftLeft. The browser driver's generic Shift can send an empty code. See `physical-shift.png` and `takeover-final.png`.
- `motion.json` measured 960 frames of native play at 1920×1080 in 16.00 s with a 17.219 ms p95 frame time. The separate `verified-views/views.json` captures are staged inspection views. No browser frame rate is inferred from the native sample.
- Byte comparison of `shore-before.json` and `shore-after.json` matched all 512 nearest-water samples. The probe took 3,458,364 µs before indexing and 21,149 µs afterward. This measures water queries only. Allow audio to drain in wall time on shutdown, since an accelerated simulation can finish several frames before the mixer processes a stop.

| Scene | Simulated seconds to win | Longest gap between meals in seconds |
| --- | ---: | ---: |
| Sugar Water | 525.69 | 3.60 |
| Coral Colony Tide Pool | 407.09 | 3.10 |
| Skatepark Bowl | 460.66 | 3.55 |
| Cosmic Web | 569.86 | 3.70 |
