extends SceneTree

# Play the menu and the first meal at every scale without teleporting the goo.
const ACTIONS := ["move_left", "move_right", "move_up", "move_down"]
var _game: Node3D
var _passed := true

func _initialize() -> void:
	call_deferred("_run")

func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event, true)
	await process_frame

func _click(control: Control) -> void:
	var pointer := InputEventMouseMotion.new()
	pointer.position = control.get_global_rect().get_center()
	root.push_input(pointer, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = control.get_global_rect().get_center()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
	await process_frame

func _run() -> void:
	seed(439)
	_game = load("res://main.tscn").instantiate()
	root.add_child(_game)
	current_scene = _game
	_game.hud.movement_speed = 1.0
	for level in GameWorld.LAYOUTS.size():
		for tier in _game.hud._tabs.size():
			await _key(KEY_ESCAPE)
			await _key(KEY_1 + tier)
			var slide: Button = _game.hud._slides[level].image.get_parent()
			await _click(slide)
			if paused or _game._level != level or _game._tier != tier:
				push_error("Menu failed to launch level %d tier %d" % [level, tier])
				print("BUTTON ", slide.get_global_rect(), " paused=", paused, " scene=", _game._level, " tier=", _game._tier)
				await _game._shutdown(1)
				return
			var volume: float = _game._volume
			var ticks := 0
			while ticks < 180 and _game._volume == volume:
				var at: Vector3 = _game.goo.global_position
				var meal: Food = _game.world.nearest_edible(at, _game.goo.radius)
				if not is_instance_valid(meal):
					break
				var offset := meal.center() - at
				var aim := Vector2(offset.x, offset.z).normalized()
				var drive := [-aim.x, aim.x, -aim.y, aim.y]
				for i in ACTIONS.size():
					if drive[i] > 0.0:
						Input.action_press(ACTIONS[i], drive[i])
					else:
						Input.action_release(ACTIONS[i])
				await physics_frame
				ticks += 1
			for action in ACTIONS:
				Input.action_release(action)
			await process_frame
			var ate: bool = _game._volume > volume
			print("FIRST_MEAL level=", level, " tier=", tier, " ticks=", ticks, " ate=", ate,
				" position=", _game.goo.global_position, " volume=", _game._volume)
			_passed = _passed and ate
	await _key(KEY_ESCAPE)
	for button in _game.hud.menu.find_children("*", "Button", true, false):
		if button.text == "Play tour":
			await _click(button)
			break
	await create_timer(5.5).timeout
	var world: GameWorld = _game.world
	var volume: float = _game._volume
	var touring: bool = _game._tour != null and _game._tour._index == 1 and not paused
	await _key(KEY_D)
	var manual: bool = _game._tour == null and not _game.hud.clean_view and _game.world == world and _game._volume >= volume
	await _key(KEY_H)
	await _key(KEY_ESCAPE)
	var suspended: bool = paused and _game.hud.menu.visible
	await _key(KEY_ESCAPE)
	var resumed: bool = not paused and _game.hud.clean_view and not is_instance_valid(_game._highlighted_target)
	print("TOUR playing=", touring, " takeover=", manual, " pause=", suspended, " resume=", resumed)
	_passed = _passed and touring and manual and suspended and resumed
	print("STARTS_OK=", _passed)
	await _game._shutdown(0 if _passed else 1)
