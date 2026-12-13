# Active context

Last staleness sweep: 2026-09-05

## Current state, 2026-12-12

Gray Goo’s four existing levels have a playable tour. Open the Mac app and choose Escape → Play tour, or use Play tour on the desktop web title screen. Move or click to take control in the current shot. In the menu, 1–5 selects a starting scale before a scene click. H hides the HUD and target outline and unlocks closer zoom. The tour can also start with `-- --tour`.

[Play in a desktop browser](https://gray-goo.tarkavor.chatgpt.site) or [get the Mac build and release notes](https://github.com/armantark/gray-goo/releases/tag/release-2026-12-12). The GPT-6.3 Astra tech demo ships from 67e563f on both platforms. All four original scores now have a new rhythm section performance. See [release checks](progress.md), [the tour](status-updates/four-scenes-results-2026-12-12.html) and [the music comparison](status-updates/astra-release-results-2026-12-12.html).

## Previous state, 2026-09-23 13:50

All four levels follow the owner's food mix and momentum rules (systemPatterns "Food mix and momentum"): hand-placed edible scatter supplies 73 to 85% of each view's growth, spawns release out of view, levels last by a per-level growth scale, and small composites draw as one simple shape after late jumps. The procedural body is retired; the shell moves at its full commanded speed with its grips following the body, so it no longer stretches. Final routes on master 14cebcb (`scripts/route.sh`, seeds 0 and 21): Sugar Water 410.5/427.5 s, Tide Pool 406.1/410.5 s, Skatepark Bowl 411.5/431.6 s, Cosmic Web 533.8/536.0 s; zero missed meals, zero stalls over 2 s; longest meal gaps 2.8 to 6.7 s (Tide Pool seed 21 worst). Open: the owner's playtest of all four levels, the unmerged `coral-crown` branch, the license check, and the overdue staleness sweep.

## Previous state, 2026-09-23 01:15

The hand-placed levels and feel spec is complete and moved to `memory-bank/specs/done/hand-placed-levels-and-feel/`; results page `memory-bank/status-updates/hand-placed-levels-results-2026-09-23.html`. All four levels are hand-placed and win in 366 to 532 simulated seconds with both bodies, zero missed edible contacts, no stall over 2 s, and 59.2 to 59.9 fps native. Ticket 12 plateaued at 7.08 (shoe merged). Open for the owner: the unmerged `coral-crown` branch (table coral, Astra 6.05), setting the speed slider to 100% once, the Muse Sounds and Larry Seyer license check before a public release, and the overdue memory-bank staleness sweep. Local Pinchtab screenshots fail with error -32000; browser play ran on the MacBook Pro.

## Current scope

The user approved the four-scene plan with "Go for it" on 2026-09-04. Sugar Water, Coral Colony Tide Pool, Skatepark Bowl, and Cosmic Web are implemented per `docs/design/level-contract.md`, each with five tiers and four jumps in `src/levels/`. The accepted catalogue in `docs/design/selection.json` is inspiration for future scope, not authorization to build the 60-level campaign. Do not reopen the design interview or present another full catalogue.

Godot 4.7.2 standard supplies the native runtime, with the Mobile renderer and a 1920 × 1080 render size. Blender 5.2.1 LTS supplies editable source assets. The live refinement pass uses the isolated project MCP connection with three allowed tools and telemetry disabled. The final shipping scope includes a playable browser export in addition to the Mac app. Everything informs scale and theme diversity, not gameplay or origin story.

## Settled behavior

Use smooth cartoon forms, bright colors, cel shading, and outlines. Original Tasty Planet references contain both irregular scatter and meaningful order: groups, chains, rows, roads, and tracks. Avoid evenly spaced generic rings and lanes. Fields are larger explorable spaces, with irregular scene-specific formations and gaps. The user said the revised art looked better, but has not accepted the scene design as final.

The goo is one continuous rolling, sticky, gooey mass. Its own material circulates and flows into temporary extensions; floor contacts stretch and peel. The user now accepts feet-like reaching when it uses four or five irregular anchors rather than two alternating ones. Preserve the trailing stickiness and add forward reaching and grip. At rest, it should slowly melt into a broad, shallow, irregular puddle with unequal slowly spreading lobes, then gather again when movement resumes. Separate filament meshes and meaty Carrion appendages remain rejected. Keep cartoon pigment and googly eyes. Native motion takes precedence over generated references.

The drive speed is a constant eight body lengths per second at every size, with the drive ramp at 6 per second to match the reach cycle. The user tunes the default by feel. Movement speed in the scene menu adjusts keyboard and mouse steering from 10% to 200%, with 100% as the new baseline. Saved percentages remain valid. Physical travel is approximate because acceleration, traction, and turns affect it.

WASD and arrows move relative to the screen. Hold the left mouse button to steer toward the pointer. Right-button drag rotates only the camera; scrolling changes zoom within the active scale view. Keep the camera tilt fixed. Do not bind rotation to Q/E or use tank controls. Invisible field walls constrain the goo, and the camera stops following near the boundary.

Eye whites spring, lag on turns, and settle after stopping. Pupils follow the arrow’s edible target after keyboard steering and the cursor after mouse steering; the latest steering mode persists at rest and keyboard input takes priority. Pupils are painted on each eye surface to prevent clipping from overlapping pupil geometry. Food creates a localized color patch at contact and blends slowly, leaving a lasting tint. Diffusion is 0.07.

The nearest edible object has both an arrow and a yellow outline, including its surviving parts when the whole is selected. This supersedes the original arrow-only decision. A named portrait of the last consumed object appears at bottom left. Water and spacetime also update that portrait.

Play is untimed and damage is deferred. Each scene starts at its own size. The HUD shows central body diameter and goal diameter in metric units; extended strands do not affect it. Per-scene physical calibrations are illustrative, not empirical object measurements. A scene can have zero or more camera size jumps; the demo levels now target about ten minutes with several jumps. Growth continues within each view.

Food is engulfed and shrinks on contact without pausing movement. Shape-aware thresholds do not require precise approach alignment. Parts and wholes have separate thresholds; removed parts do not lower the whole threshold or count twice. Board snapping is optional presentation. Puddles are consumed locally, leaving a coherent translucent remainder; do not add remote ingestion through strands or whole-pool suction. A sufficiently large goo can consume the final spacetime surface.

Every consumed item contributes to goal size. Completion depends on size, not a separate required-object flag. The final bite uses brief slow motion, squash/stretch, and a color pulse, then permits continued play and Next level. Opaque foreground objects stay opaque; only a subdued goo outline shows through them.

## Settled 2026-09-05 design interview

The interview settled: the root structure rule, five tiers and four jumps per demo level at about ten minutes each, Sugar Water (sucrose in water) as the subatomic level, tide pool, skatepark, and cosmic web ladders, textures on every model, 3D backgrounds, realistic space, a constant body-length speed law with smoothing, and the specimen readout HUD with a ladder strip. The contract for Astra is `docs/design/level-contract.md`. Fable owns speed and HUD. The user dispatched Astra with the plan on 2026-09-05. The speed law landed first so Astra's playthrough timings use it. Astra completed the level rebuild and released the checkout on 2026-09-05; the runtime hand-off is `docs/design/level-runtime-handoff.md` and results are at https://2c8gwk9dw7m5.postplan.dev . Fable rebuilt the HUD and fixed the Sugar Water contact bottleneck on 2026-09-05.

## Goo body

The shell is the only goo body. The procedural second body and its `Body` menu option were retired on 2026-09-23 as a failed experiment (see `systemPatterns.md`).

## Performance after the grid fix

Ordinary Sugar Water movement ran at `10.9985906405953` FPS (`131.81` ms p95) on this machine because every physics substep scanned all 2687 foods for obstacles and for eating, and Godot's physics catch-up multiplied the slow ticks. `GameWorld.nearby()` now answers both queries from a placement grid (cell 8, wander margin 8 plus the widest collider). The same 20-second route runs at `58.6667332703374` FPS (`17.744` ms p95); Cosmic Web runs at `58.727833018453` FPS. Rendering alone in the Sugar Water first view costs about 15 ms per frame (staged `68.0` FPS), so any new per-tick cost above about 2 ms will push it under 60 again. Human pacing at about ten minutes is unverified; the four headless routes took 509, 455, 469, and 670 simulation seconds.

## HUD

The specimen readout HUD is live: paper slide label with a log-scale dial that flashes on calibration jumps, five-rung ladder strip from `config.tiers` and `world.current_tier`, specimen card for the last meal, light-year units from a tenth of a light year up, and a slide-tray menu. `scripts/capture_hud.gd` captures the meal, completion, and menu states; `scripts/inspect_levels.gd` captures the twenty tier views.

## Verification and communication boundaries

The user explicitly requested basic run/error checks during development and one final visual/performance pass, followed by their own play. Do not add a permanent unit/integration/E2E suite or repeated screenshot-polish loops. The final bounded native motion routes, release-start sample, speed-persistence check, and prior completion evidence are recorded with exact measurements in `progress.md`.

Keep `memory-bank/status-updates/prototype-build-plan-2026-09-04.html` unchanged. It is hosted at https://o4ptlfljz57n.postplan.dev . The single results artifact summarizes this build and the remaining scene review. Status artifacts require mechanical checks, one Zen opening, and mobile hosting, but no visual QA; the user explicitly exempted them.

The user approved the file-specific, read-only Kimi review of this game's world, goo, material/shader, and Blender generator source. It completed. Do not repeat the same review or broaden external source transmission without authorization. Root rejected the blanket color conversion because shader uniforms already use `source_color`; remaining non-blocking observations are in `progress.md`.

## Current review

The user reviewed the September 4 ten-second clip and requested slower movement, five irregular forward anchors, control-dependent gaze, and idle melting. This revision is implemented and the native app and comparison clip are ready. The user called the motion/build "Pretty good" and "pretty decent", but rejected the subatomic scene’s lack of structure. The design interview in `plans/subatomic-system-interview.md` now covers all four levels, ends at a whole molecule for the subatomic level, and must produce a contract for Astra with new model requests. Fable owns the speed-scaling and HUD revamp work after the interview settles.

## Final release state, 2026-09-05

The final shipping slice is complete in source. Live Blender refinement covers the hermit crab, skater, and skateboard. Runtime board assemblies now use a uniform 0.5 deck scale with the rider’s feet lowered to match. The eating repair removes the initial miniature molecule, retires tiny targets, gives equal-size particles equal thresholds, and collects depleted sugar structures through their last visible constituent.

Each level now has its own original MIDI/Ogg song: Particle Shuffle (sax-led swing), Tidepool Bossa, Skatepark Samba, and Cosmic Drift (slower sax). The Music switch persists across launches and scene changes. The renderer synthesizes the instruments and uses no third-party soundfont. The Mac app preserves the saved movement speed; fresh browser settings default to 200%. The browser uses Compatibility without sun cast shadows because its additive shadow pass bleached the custom toon materials. Native Mobile keeps shadows. Small landscape canvas and menu were checked after reload; phone controls are not verified.

Publication is complete. Source and Mac download: https://github.com/armantark/gray-goo/releases/latest . Public browser build (no login): https://gray-goo.tarkavor.chatgpt.site . Results: https://hyio886n4pf3.postplan.dev . The user requested public access, which is enabled. Anonymous checks exposed missing compression headers; the web preloader now decodes gzip directly so ordinary static hosting works. The public deployment passed anonymous HTTP checks: game files match the local export, and Sites adds only its Cloudflare script to the application HTML. Local browser play and all native music loops passed. Exact release and deployment evidence is in progress.md. The project is shelved. Do not create a future iteration or automation without a new user request.
