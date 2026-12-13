# Gray Goo · 2026-12-12

The tour steers the actual goo. A player taking over keeps the current food, size and camera position. The menu starts a fresh world for the selected tier, including its correct obstacle sizes and growth target. The tide pool’s striped oysters release edible pearls on approach.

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
