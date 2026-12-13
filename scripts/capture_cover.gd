extends SceneTree

# Pose the cast from the tide pool around the space reserved for the browser's Play buttons.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	seed(439)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.start_level(1, 1)
	game.set_physics_process(false)
	game.set_process(false)
	game.world.set_physics_process(false)
	game.hud.hide()
	var subject: Vector3 = game.goo.global_position
	var marks := {
		"Great coral crown": [Vector2(3.35, -2.88)],
		"Pearl oyster": [Vector2(-2.20, 0.66)],
		"Coral head": [Vector2(3.14, 2.59), Vector2(-6.95, -2.9)],
	}
	for food in game.world.placed:
		if not marks.has(food.title) or marks[food.title].is_empty():
			food.hide()
			continue
		var offset: Vector2 = marks[food.title].pop_front()
		food.position = subject + Vector3(offset.x, 0, offset.y)
		food.position.y = game.world.get_ground_height(food.position)
		if food.title == "Pearl oyster":
			food.rotation.y = 0.5
	game.world.player_position = subject
	game.world._layout.step(0.54)
	game.goo.gaze_screen_position = Vector2(240, 760)
	game.rig._tilt = deg_to_rad(46.0)
	game.rig.zoom = 0.31
	await create_timer(0.88).timeout
	game.rig.set_process(false)
	var camera: Camera3D = game.rig.camera
	camera.position -= Vector3(1.92, -0.64, 0)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var result := frame.save_webp("res://web/cover.webp", true, 0.94)
	if result != OK:
		push_error("Cannot save the cover: " + error_string(result))
	game._shutdown(result)
