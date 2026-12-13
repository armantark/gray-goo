extends SceneTree

# The scene picker uses the same landing spots, projection and meshes as the playable starts.
const ScriptArgs := preload("res://scripts/script_args.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args = ScriptArgs.parse(self, {"--output": "res://assets/scales", "--level": -1})
	if args == null:
		return
	if args["--level"] < -1 or args["--level"] >= GameWorld.LAYOUTS.size():
		push_error("Choose a level from 0 to 3")
		quit(2)
		return
	var output: String = args["--output"]
	DirAccess.make_dir_recursive_absolute(output)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.set_physics_process(false)
	seed(439)
	for level in GameWorld.LAYOUTS.size():
		if args["--level"] >= 0 and level != args["--level"]:
			continue
		for tier in GameWorld.LAYOUTS[level].new().definition().jumps.size():
			game.start_level(level, tier)
			game.hud.clean_view = true
			game.world.player_position = game.goo.global_position
			await create_timer(0.45).timeout
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			var square := frame.get_region(Rect2i((frame.get_width() - frame.get_height()) / 2, 0,
				frame.get_height(), frame.get_height()))
			square.resize(512, 512, Image.INTERPOLATE_LANCZOS)
			var file := output.path_join("%d-%d.webp" % [level, tier])
			if square.save_webp(file, true, 0.91) != OK:
				push_error("Failed to save " + file)
				quit(1)
				return
			print("SCALE_VIEW ", file, " ", game.world.config.tiers[tier], " ", game.goo.global_position)
	game._shutdown()
