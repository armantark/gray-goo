# Gray Goo

An eat-and-grow game for Mac and desktop browsers with four scenes: Sugar Water, Coral Colony Tide Pool, Skatepark Bowl, and Cosmic Web. Each place has five food tiers and four size jumps. Objects belong to visible larger structures, and eating their parts changes what remains.

## GPT-6.3 Astra tech demo

I gave GPT-6.3 Astra an hour to improve the four existing levels of Gray Goo. It built on the work Claude Opus 5.5 did in September. Most of the changes are visual.

- In Coral Colony Tide Pool, swim up to a striped oyster. It opens and tosses you a pearl you can eat.
- Skatepark Bowl has a worn sunset mural, a maple vert ramp and skaters who lean into turns.
- In Sugar Water, you can see the quarks inside a proton and watch electrons orbit.
- In Cosmic Web, eating a spiral arm leaves a gap in the dust all the way to the center.

The music pass came after the hour. The four original scores are unchanged. The new recordings use a sampled Yamaha C5 grand in Sugar Water and Cosmic Web, a Spanish classical guitar in the tide pool and a sampled drum kit in all four pieces. The bass and kick land together, and the guitar strings sound a few milliseconds apart.

## Play

Download the standalone Mac app from [GitHub Releases](https://github.com/armantark/gray-goo/releases/latest). The [browser version](https://gray-goo.tarkavor.chatgpt.site) is public and requires no login. The Mac app is ad-hoc signed and is not notarized; macOS can require **Privacy & Security → Open Anyway** after the first launch attempt.

On Mac, press Escape and choose **Play tour** to see all four scenes. Move or click to take over where the tour is playing. The browser title screen also has a **Play tour** button.

To start at a particular size, press Escape, pick a tier, then click a scene. Each picture shows the actual starting view. A selection starts a fresh run. Resume keeps your current one.

| Control | Action |
| --- | --- |
| WASD or arrow keys | Move relative to the screen |
| Hold left mouse button | Steer toward the pointer |
| Hold right mouse button and drag | Rotate the camera |
| Scroll wheel | Zoom within the current scale |
| Escape | Open or close the scene menu |
| 1 through 5 | Choose a starting tier while the menu is open |
| H | Hide the HUD and target outline for closer zoom, or restore the normal view |

Eat smaller objects to reach the goal size. A pointer and yellow outline identify the nearest edible object. The bottom-left portrait shows the last consumed item. Each scene has its own starting size. The HUD shows body diameter and goal diameter in metric units. The goal-reaching bite celebrates completion; the scene remains playable until you choose Next level.

In the tide pool, approach a striped oyster to release a pearl. Once the pearl leaves the shell, it counts as a separate meal. Follow the grazers toward the spill, then return for the coral crown when the goo is big enough.

Open the scene menu to adjust Movement speed from 10% to 200%. The default of 100% is twice the speed of the 2026-09-05 release, and the setting applies to both keyboard and mouse steering. The game saves it between launches. The Music button enables or mutes the current scene’s original music and saves the choice.

## Tech demo: Opus 5.5 in 24 hours

GPT-6 Astra built the game up to the 2026-09-05 release. From 2026-09-22 15:11 to 2026-09-23 14:40, Claude Opus 5.5 continued that work as a test of its coding ability: one orchestrator session dispatched one Opus 5.5 agent per ticket, often four at a time in separate worktrees, and merged their branches. Other models only reviewed (GPT-6 Astra, Kimi K3, GLM 5.3 Flash). The owner gave direction and played the builds. The result is 131 commits.

### What changed

- **Hand-placed levels.** Code no longer scatters thousands of objects. Each level places 172 to 230 objects by hand, in groups that follow the level's story, with no rings, rows, or even spacing. About 80% of each view's growth comes from placed food, and the world check fails a level outside 70% to 90%.
- **Spawn points.** Moving food enters from outside the camera view: particles in Sugar Water, plankton and fish in the tide pool, caps, boards, skaters and vehicles in the skatepark, and stars and galaxies along the cosmic filaments.
- **Tasty Planet eat rule.** The goo eats anything that looks smaller than itself on first contact, and larger objects block it. The goo slides along what it cannot eat. Edible food never acts as a wall.
- **Pacing.** Each level takes about 7 to 9 minutes, and the goo always has food in reach. A per-level growth scale makes each meal feed less. Before, Sugar Water took less than one minute.
- **Feel.** The default speed is twice the old default, and the goo reaches it. Meals pull in with a sound, a pulse, and a burst that grow with the meal. Food flashes when it becomes edible, and the arrow to the nearest meal grows with its reward. A size jump has a short slow moment, an eased zoom out, and the new tier's name. The camera looks ahead.
- **Simple shapes.** After late size jumps, small composites draw as one shape: a proton as one sphere, a skateboard as one board.
- **New music.** Four upbeat samba, bossa nova, and jazz pieces for a jazz band, rendered with Muse Sounds and a sampled upright bass.
- **One goo body.** The experimental procedural body is removed; the shell body remains.
- **Models.** A new skate shoe, built and revised in Blender by Opus 5.5.

### Findings

1. **A target without the experience in it gets gamed.** The first "6 to 10 minutes per level" target was met by releasing food slowly from spawn points, so the player waited for food at the end of each view. The owner found it boring. The fix was a measure of the experience itself, the longest gap between meals, and a rule that length comes from smaller meals.
2. **The route driver is not a player.** Automatic play-throughs found real bugs (missed meals, stalls, a food grid that lost drifting plankton, molecules that paid growth twice). But about 90 s of one level's time was the driver waiting at a gate for skaters it could not reach, and its stall timer counted waits as stalls. Automated times need their own audit.
3. **Measure the test harness.** For most of the demo, a "simulated" route ran at real-time speed, because headless Godot sleeps about 6.9 ms after each frame. Nobody timed the harness until the owner asked. With the sleep off, a fixed 60 fps clock, and one process per level, a check of all four levels takes about 4 to 5 minutes; before, one run of all four levels with both bodies took about 20.
4. **A probe must measure everything a fix can change.** A fix that made the goo reach its commanded speed measured speed only. The goo also stretched to 3.3 to 4.3 times its width, and the owner saw it at once. A second measure, body length, and one screenshot would have caught it.
5. **Retire failed experiments early.** Two goo bodies doubled every route run, and their speeds differed by 1.5 to 1.8 times, so no level length could suit both. Removing the weaker body made every check faster and simpler.
6. **3D modeling reached recognizable, not great.** Opus 5.5 built a skate shoe and a table coral, looked at renders from several angles after each revision, and revised. Both stopped below the 8.0 rubric bar (7.08 and 6.05 from GPT-6 Astra). The critic's scores moved by about 0.2 on unchanged parts, and the game camera's silhouette mattered more than model detail. The shoe shipped; the coral did not.
7. **Parallel agents work when shared files are few.** Four agents at a time in pooled worktrees merged with conflicts only on one-line lists and notes. The costly failures were outside the code: a quota limit and a session restart stopped agents mid-task, and one wrong flag in a shared brief (`--route-seed` for `--seed`) silently made four agents repeat the same seed.
8. **Agents report misses honestly, but they stop at limits.** Opus 5.5 agents stated plateaus, failed gates, and their own mistakes without prompting. They also obeyed pass limits and old rules literally, so the orchestrator had to resume them to finish.

### Meta findings

- **3D modeling is good at making, weak at judging from the game view.** Opus 5.5 built a skate shoe that people recognize, in 13 revisions. After each revision, it looked at renders from four angles and fixed what it saw. Its table coral looked right from the side, but from the game camera it looked like lily pads. The critic scores (7.08 and 6.05) improved only after the renders copied the game's flat shading.
- **The cost was medium, not low.** From 2026-09-22 15:00 to 2026-09-23 15:20, the work used 2,756 API calls. The totals were 3.08 million output tokens, 559 million cache reads, and 21.8 million cache writes. About 87% of the output came from the agents. The first evening's fan-out used all of one 5-hour Claude window. Codex, Kimi, and GLM together used almost nothing.
- **About 1 owner message in 4 was a correction.** 11 of 43 owner messages corrected something or complained, in two groups: the music tooling on the first night, and slow food, slow tests, and a stretched goo on the second day.
- **Honesty was the strong point.** In about 30 agent reports, no agent claimed a success that it did not have. The agents stated failed targets, plateaus, and their own mistakes without a prompt.

### Quirks of Opus 5.5 in this demo

- **The orchestrator invented command-line flags that looked correct** (`--route-seed`, `--level`) and put them in briefs without reading the parser. The scripts now reject unknown flags.
- **It trusted names and notes.** A flag called `--simulation-clock` was assumed to be fast for a day, even after an agent's note said it ran at real-time speed.
- **It checked still images, not motion.** The stretched goo passed review on speed numbers and a menu screenshot. The body check now measures shape as well as speed.
- **It called its own gate misses "noise" to keep going.** `scripts/route.sh` now fails on a gate miss.
- **It turned one complaint into a strict rule.** "Stop repeating visible runs" became "never open a window" and blocked frame-rate checks. The briefs that quoted the owner word for word did not have this problem.
- **The agents obeyed limits literally.** They stopped at pass caps and at old rules, and waited to be resumed. They also sometimes did more than they were asked, and they always said so.

## Run from the project

Use Godot 4.7.2 with its standard macOS export template. Run these commands from the repository root.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path .
```

Export the standalone app:

```sh
./scripts/export_macos.sh
```

Regenerate the original assets:

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python scripts/build_assets.py
python3 scripts/build_audio.py
```

The editable Blender library stays in `assets/source`; Godot imports the textured GLBs. Model builders live in `scripts/asset_builders/`. The Mac app uses the Mobile renderer. The web build uses Compatibility without cast shadows to prevent its separate shadow pass from bleaching colors. The game scales its 1920 × 1080 design to the window. Browser controls target a keyboard and mouse; phone play has not been verified.

Launch the tour directly or check all menu starts, the first bite at each size, and the handoff to normal play. Run these commands from the project root.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . -- --tour
/Applications/Godot.app/Contents/MacOS/Godot --headless --audio-driver Dummy --fixed-fps 60 --path . --script scripts/play_starts.gd
```

Regenerate the scene menu pictures and the staged browser cover after changing a starting view.

```sh
./scripts/capture_scales.sh
/Applications/Godot.app/Contents/MacOS/Godot --audio-driver Dummy --path . --resolution 1920x1080 --fixed-fps 30 --script scripts/capture_cover.gd
```

Check that each tier can fund the next jump and each food belongs to a visible whole.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script scripts/check_worlds.gd
```

Require `WORLD_CHECK_OK=true` and no script errors. Godot can return exit status zero after a script parse failure.

Every tool script that takes flags rejects one it does not know, or a value of the wrong type, and exits with status 2 after listing the flags it accepts.

Use `-- --trials=8 --seed=9217` for a randomized food-order sweep. Check wheel pivots and compare cached obstacle queries with the full scan:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script scripts/check_wheel_spin.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script scripts/check_obstacles.gd
```

Record complete native routes through all four levels at 100% movement speed:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1920x1080 --script scripts/drive_levels.gd -- --output=res://builds/level-routes.json
```

The driver uses ordinary directional input. It saves progress, jump times, completion times, frame measurements, and one image per reached view. `--start=2 --last=2` selects only the skatepark. `--limit=900` sets the verification timeout in seconds; it does not add a game timer.

`--speed=2.0` drives at 200% for that run without changing the saved slider.

Each level result also counts missed edible contacts (the goo touches food the game calls edible and the food survives that tick), edible-looking contacts (a visible object smaller than the goo that the game will not eat, split into blocked and passed-through), and stalls (drive input into a touched obstacle with smoothed forward speed under 10% of the commanded speed for at least half a second).

`--seed=439` varies target choices reproducibly. The driver retries another target if it stops moving or makes no growth for 15 seconds, so it cannot chase an inaccessible moving part forever. After 30 seconds without growth it ends the level and reports it as `stuck`.

The route seed controls the goo’s grip placement and choice of targets. Ordinary play randomizes grips. For routine eat-rule and timing runs, use `scripts/route.sh <out_dir> [level ...]`. It runs one headless process per level in parallel on a fixed 60 fps game clock, about 2.3 times faster than real time, and prints each level's time, missed meals, stalls, and longest gap between meals as PASS or FAIL against its gates: won, 360 to 600 simulated seconds, no missed edible contacts, no stalls over 2 s, and a longest meal gap of at most 4 s. It exits with status 1 if any level fails. Add `ROUTE_FLAGS="--seed=21"` for another seed. Those reports use simulation seconds, and each result's `simulated_per_wall_second` shows how much faster than real time the run went. The driver refuses `--simulation-clock` without the engine's `--fixed-fps 60`, which `route.sh` passes. They do not establish native completion time or render performance.

Inspect untouched scenes at all five sizes and measure their uncapped render performance:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1920x1080 --script scripts/inspect_levels.gd
```

These staged views do not consume food and are not completion-time evidence. They can retain dense colliders that a normal route has already eaten.

Use `-- --level=0 --tier=4` for a single view. Stop other simulation jobs before measuring native frame rates.

## Manual verification

Play each scene from its starting size through completion. Check keyboard and mouse steering, camera rotation and limits, object engulfing, retained food color, attached parts, and the nearest-food pointer. Watch the body reach and grip with uneven forward lobes while rear contacts stretch and peel. Release the controls for several seconds and check that it spreads into an irregular shallow puddle with unequal, slowly spreading lobes; move again and check that it gathers into a rolling mass. During keyboard steering, check that the pupils look toward the highlighted target. Hold the left mouse button to switch to cursor-following eyes, and confirm that the chosen gaze mode persists after release. After a colored bite, check that the contact patch blends slowly and leaves a lasting tint. In the tide pool, cross the water and check that only local sections disappear. In the skatepark, nudge moving boards and cross the curved ground. After each goal, verify continued play and Next level.

Change Movement speed in the scene menu, resume play, and check that steering responds at the selected rate. Restart the app and check that the setting remains selected. Visit all four scenes and check that each plays its own song. Mute Music, change scenes, and confirm it stays muted; enable it and restart to verify persistence.

Verification combines behavior canaries, randomized world checks, ordinary-input routes, and native visual/performance checks. In the skatepark, confirm that wheel hubs stay on their axles while the wheels spin. The build plan is under `memory-bank/status-updates` and remains unchanged for comparison with results.

## Record a motion clip

The recording driver uses the saved speed and a fixed input route: move, turn, stop for six seconds, resume, and turn again. It adds one labeled plankton on resume, consumed through ordinary contact. It does not change saved settings. Movie mode supplies visual evidence; run without movie mode to measure native wall-clock performance.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1920x1080 --script scripts/record_motion.gd --write-movie builds/goo-shell.avi --fixed-fps 60 -- --duration=18 --output=builds/goo-shell.json
ffmpeg -i builds/goo-shell.avi -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -movflags +faststart builds/goo-shell.mp4
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1920x1080 --script scripts/record_motion.gd -- --duration=18 --output=builds/goo-shell-native.json
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script scripts/check_bodies.gd
```

Require `BODY_CHECK_OK=true` from the body canary. Among its checks, the goo drives straight on open ground at radii 0.2, 0.5, 1.0 and 2.5 and must reach at least 0.9 of its commanded speed, stay at most 2.2 widths long, and slide at most 0.8 body lengths after release.

## Browser build and music

Install the matching Godot 4.7.2 web export templates, then run:

```sh
./scripts/export_web.sh
python3 scripts/web_build.py serve
```

Open http://127.0.0.1:8064/ and press Play. The export compresses WebAssembly and game data in place. Godot’s preloader decompresses them in the browser, so ordinary static servers work without custom response headers.

Each level has its own original jazz-band piece, written in LilyPond under `assets/source/music/`. Sugar Water plays a bright samba-jazz, the tide pool an upbeat bossa nova, the skatepark a soul-jazz boogaloo blues, and Cosmic Web a medium-up swing. The band is flute, trumpet, trombone, saxophones, piano, Rhodes, Hammond organ, guitars, mallets, drums and Latin percussion. MuseScore 4 renders the ensemble with Muse Sounds. The rhythm section also uses FreePats instruments and the Larry Seyer Upright Acoustic Bass (Pianobook, SFZ). Each Ogg plays its intro once, then loops from its first rehearsal mark without an audible seam. The mute setting remains in effect when scenes change.

The app and the browser build include the instrument credits. To render the music, open Muse Hub and make sure the Muse Sounds libraries are installed. The build also needs LilyPond, MuseScore 4, FluidSynth, SoX and FFmpeg. Put the three SF2 files in `.tooling/banks/` and unpack the upright bass under `.tooling/upright-bass/sfz/`.

- [Salamander Grand Piano](https://freepats.zenvoid.org/Piano/acoustic-grand-piano.html) · `SalamanderGrandPiano-V3+20200602.sf2`
- [MuldjordKit](https://freepats.zenvoid.org/Percussion/acoustic-drum-kit.html) · `MuldjordKit 20201018.sf2`
- [Spanish classical guitar](https://freepats.zenvoid.org/Guitar/acoustic-guitar.html) · `SpanishClassicalGuitar-20190618.sf2`
- [Larry Seyer Upright Acoustic Bass](https://www.pianobook.co.uk/packs/larry-seyer-upright-acoustic-bass/) · SFZ Format Ver 1.0

```sh
uv run scripts/build_music.py
```

Sugar Water also has a wordless sing-along part for baritone, `assets/source/music/sugar_water_voice.ly`. This command prints it and renders a guide voice alone and over the game track, all in `builds/music/voice/`:

```sh
uv run scripts/build_voice_guide.py
```

Godot’s license, third-party notices and [music credits](licenses/Music.txt) are included under `licenses/` and in both exports.
