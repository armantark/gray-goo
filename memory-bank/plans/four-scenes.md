# Gray Goo scene work, 2026-12-12

Give each of the four existing scenes a distinct 3D space. Keep the four ladders and physical controls. The owner said "I say focus more on improving the current game and leaving a new one for the end". A new level is outside this pass.

## Interfaces and ownership

Each leaf owns its src/levels/<level>.gd and optional new shaders/<prefix>*.gdshader or src/levels/<prefix>*.gd (and matching .uid). Use preload, no new global classes. Follow the current Godot 4.7.2 GDScript, smooth cel shading, textures, camera yaw and meal silhouettes. GameWorld._terrain will take an optional config.ground_material (a Material) and use it instead of the stock ground when supplied. The driver supplies that hook. The driver owns all shared files, all testing with a screen, all builds, evidence, the tide pool, player, camera and HUD. Each leaf may run headless checks, no editor/import or visible window. Report issues explicitly. One owner per file.

- sugar owns sugar_water, prefix sugar_. Make the opening and each later scale read as matter suspended in a drop, with depth, orbit and reaction to bites. Keep playable silhouettes and scientific assembly rules. CHECK /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --check-only --script src/levels/sugar_water.gd EXPECT exit 0 and no script errors. Driver checks levels 0 to 4 (tiers) visually and verifies budgets.
- park owns skatepark, prefix skate_. Give the bowl a specific identity, painted lines and worn surfaces that lead the eye through the climb. Make moving riders and boards convey weight. Keep the reachable food and hill physics. CHECK /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --check-only --script src/levels/skatepark.gd EXPECT exit 0 and no script errors. Driver checks all views, wheels and budgets.
- space owns cosmic_web, prefix cosmic_, plus shaders/gas.gdshader and shaders/star_halo.gdshader. Show depth and distinct structures from stars up to the cosmic web with coherent light, stellar detail and dust. Preserve near-black space, real-world palette, consumption and foreground contrast. CHECK /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --check-only --script src/levels/cosmic_web.gd EXPECT exit 0 and no script errors. Driver checks all views and budgets.

Integration requires a clean import, randomized world check, ordinary-input route results against unchanged gates, body and obstacle checks, visual and motion evidence, and verified local exports. Verify with commands in README. Keep public releases unchanged.

## Ledger

- 16:16 PST. Driver took the main checkout and reserved the scene files above.
- 16:17 PST. Dispatched sugar, park and space. Root retains the only browser and render session.
- 16:32 PST. Sugar at 54a5a4f, park at 18ecde0 and space at afe9ba0 all passed the driver's three headless script checks. Earlier captures led to new spawn positions, brighter quark groups and separate galaxies in the knot. The driver checked the individual scenes in builds/reef/details, captured all 20 starts in assets/scales and checked WHEEL_AXLE_CHECK and WORLD_CHECK_OK. The final combined route run is pending.
- 17:10 PST. Integrated all three scene contributions with the tide pool, menu and tour. The driver verified the 20 playable starts, completed each route twice under the existing limits, checked randomized worlds, obstacles, wheels and the body, and exercised both exports. See [run notes](../progress.md) for reproduction and [the results](../status-updates/four-scenes-results-2026-12-12.html) for the recorded tour. Work stayed on the existing four levels. Both builds remain local.
