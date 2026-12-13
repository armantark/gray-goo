class_name GameHUD
extends CanvasLayer

signal scene_requested(index: int, tier: int)
signal tour_requested
signal pause_requested(paused: bool)
signal music_changed(enabled: bool)

# The HUD reads as labels on a microscope slide: paper cards with ink text over the dark scene.
const INK := Color("1b2a2c")
const INK_SOFT := Color("5c6f70")
const PAPER := Color("f6f3e8")
const PAPER_EDGE := Color("cfc7ad")
const TEAL := Color("277a68")
const RULE := Color("8a9a92")
const LIGHT_YEAR := 9.4607e15
var title_label: Label
var tier_label: Label
var target_label: Label
var gauge: SizeGauge
var ladder: HBoxContainer
var completion: PanelContainer
var menu: ColorRect
var tour_cover: ColorRect
var tour_caption: Label
var _slides: Array[Dictionary] = []
var _tabs: Array[Button] = []
var _start_tier := 0
var clean_view := false:
	set(enabled):
		clean_view = enabled
		_root.visible = not enabled and not menu.visible
var next_button: Button
var hint_label: Label
var pointer: FoodPointer
var movement_speed := 1.0
var music_enabled := true
var _root: Control
var _scene_index := 0
var _hint_time := 0.0
var _config: Dictionary
var _meters_per_unit := 1.0
var _tier := -1
var _rungs: Array[Label] = []
var _settings := ConfigFile.new()
var _last_meal: PanelContainer
var _meal_label: Label
var _meal_view: SubViewport
var _meal_camera: Camera3D
var _meal_model: Node3D
var _meal_kind := ""
var _mono := SystemFont.new()
var _jump_card: PanelContainer
var _jump_label: Label
var _jump_age := INF

# The arrow grows with its target's reward, so a big meal nearby is worth the detour.
class FoodPointer extends Control:
	const SMALLEST := 1.0
	const LARGEST := 2.4
	var position_on_screen := Vector2.ZERO
	var direction := Vector2.RIGHT
	var target_visible := false
	var scale_factor := SMALLEST
	func _draw() -> void:
		if not target_visible:
			return
		var points := PackedVector2Array()
		for point in [Vector2(17, 0), Vector2(-10, -9), Vector2(-5, 0), Vector2(-10, 9)]:
			points.append(position_on_screen + (point * scale_factor).rotated(direction.angle()))
		draw_colored_polygon(points, Color("fff2a6"))
		points.append(points[0])
		draw_polyline(points, Color("172729"), 2.5, true)

# A round dial on a log scale from the starting diameter to the goal diameter.
# The dial flashes a ring when a size jump changes the unit calibration.
class SizeGauge extends Control:
	const SWEEP := TAU * 0.75
	const START := PI * 0.75
	var fraction := 0.0
	var reading := ""
	var goal := ""
	var flash := 0.0
	var font: Font
	func _draw() -> void:
		var center := size * 0.5
		var outer := minf(center.x, center.y) - 4.0
		draw_arc(center, outer, START, START + SWEEP, 72, PAPER_EDGE, 7.0, true)
		if fraction > 0.0:
			draw_arc(center, outer, START, START + SWEEP * fraction, 72, TEAL, 7.0, true)
		for tick in 5:
			var angle := START + SWEEP * float(tick) / 4.0
			draw_line(center + Vector2.from_angle(angle) * (outer - 12.0), center + Vector2.from_angle(angle) * (outer - 5.0), INK_SOFT, 2.0, true)
		if flash > 0.0:
			draw_arc(center, outer + 6.0 + (1.0 - flash) * 18.0, 0.0, TAU, 96, Color(TEAL, flash), 3.0, true)
		draw_string(font, Vector2(0, center.y + 8.0), reading, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, INK)
		draw_string(font, Vector2(0, center.y + 30.0), goal, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, INK_SOFT)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mono.font_names = PackedStringArray(["JetBrains Mono", "Menlo", "Monaco"])
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.add_theme_color_override("font_color", INK)
	_root.add_theme_font_size_override("font_size", 22)
	_build_slide_label()
	var scene_button := _button(_root, "Scenes · Esc")
	scene_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	scene_button.offset_left = -220
	scene_button.offset_top = 26
	scene_button.offset_right = -28
	scene_button.offset_bottom = 76
	scene_button.pressed.connect(toggle_menu)
	pointer = FoodPointer.new()
	pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(pointer)
	var hint := PanelContainer.new()
	hint.add_theme_stylebox_override("panel", _style(Color(INK, 0.72), 20))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -508
	hint.offset_right = 508
	hint.offset_top = -66
	hint.offset_bottom = -22
	_root.add_child(hint)
	hint_label = _label(hint, "WASD / arrows  ·  Hold left mouse to steer  ·  Right-drag to rotate  ·  Scroll to zoom  ·  H to hide HUD", 19)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_color_override("font_color", PAPER)
	_build_tour_caption()
	_build_completion()
	_build_menu()
	_build_last_meal()
	_build_jump_card()

func _build_tour_caption() -> void:
	tour_cover = ColorRect.new()
	tour_cover.color = Color("08161d")
	tour_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tour_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tour_cover)
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	holder.offset_top = -110
	holder.offset_bottom = -30
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tour_cover.add_child(holder)
	var caption := PanelContainer.new()
	caption.add_theme_stylebox_override("panel", _style(Color(INK, 0.81), 18))
	holder.add_child(caption)
	tour_caption = _label(caption, "", 30)
	tour_caption.add_theme_color_override("font_color", PAPER)
	tour_cover.hide()

func _build_slide_label() -> void:
	var card := _panel(_root)
	card.position = Vector2(28, 26)
	card.custom_minimum_size = Vector2(436, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	gauge = SizeGauge.new()
	gauge.font = _mono
	gauge.custom_minimum_size = Vector2(144, 144)
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.tooltip_text = "Goo body diameter on a log scale from the starting size to the goal."
	row.add_child(gauge)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	row.add_child(column)
	title_label = _label(column, "", 28)
	tier_label = _label(column, "", 16)
	tier_label.add_theme_color_override("font_color", INK_SOFT)
	ladder = HBoxContainer.new()
	ladder.add_theme_constant_override("separation", 4)
	column.add_child(ladder)
	target_label = _label(column, "", 19)

func _build_ladder(tiers: Array) -> void:
	for rung in _rungs:
		rung.free()
	_rungs.clear()
	for index in tiers.size():
		var rung := _label(ladder, str(index + 1), 13)
		rung.add_theme_font_override("font", _mono)
		rung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rung.custom_minimum_size = Vector2(44, 24)
		rung.tooltip_text = tiers[index]
		rung.mouse_filter = Control.MOUSE_FILTER_STOP
		_rungs.append(rung)

func _paint_ladder() -> void:
	for index in _rungs.size():
		var rung := _rungs[index]
		var lit := index <= _tier
		var style := _style(TEAL if lit else Color(PAPER_EDGE, 0.5), 4)
		style.content_margin_left = 0
		style.content_margin_right = 0
		style.content_margin_top = 3
		style.content_margin_bottom = 3
		if index == _tier:
			style.set_border_width_all(2)
			style.border_color = INK
		rung.add_theme_stylebox_override("normal", style)
		rung.add_theme_color_override("font_color", PAPER if lit else INK_SOFT)

func _build_last_meal() -> void:
	_last_meal = _panel(_root)
	_last_meal.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_last_meal.offset_left = 28
	_last_meal.offset_right = 420
	_last_meal.offset_top = -208
	_last_meal.offset_bottom = -82
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_last_meal.add_child(row)
	_meal_view = SubViewport.new()
	_meal_view.size = Vector2i(192, 192)
	_meal_view.own_world_3d = true
	_meal_view.transparent_bg = true
	_meal_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_meal_view)
	var portrait := TextureRect.new()
	portrait.texture = _meal_view.get_texture()
	portrait.custom_minimum_size = Vector2(96, 96)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(portrait)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text)
	_meal_label = _label(text, "", 22)
	_meal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meal_camera = Camera3D.new()
	_meal_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_meal_view.add_child(_meal_camera)
	_meal_camera.position = Vector3(0, 1.5, 3)
	_meal_camera.look_at(Vector3.ZERO)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, -25, 0)
	_meal_view.add_child(light)
	_last_meal.hide()

func _build_jump_card() -> void:
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	holder.offset_top = 190
	holder.offset_bottom = 290
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(holder)
	_jump_card = _panel(holder)
	_jump_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jump_label = _label(_jump_card, "", 44)
	_jump_card.hide()

func show_meal(title: String, kind: String, color: Color, composite: Food = null) -> void:
	if _last_meal.visible and _meal_label.text == title and _meal_kind == kind:
		return
	_meal_label.text = title
	_meal_kind = kind
	if is_instance_valid(_meal_model):
		_meal_model.free()
	var height := 0.3
	if composite != null:
		var fit := 0.8 / composite.radius
		_meal_model = composite.portrait()
		_meal_model.scale = Vector3.ONE * fit
		height = composite.height * fit
	elif kind.is_empty():
		var liquid := SphereMesh.new()
		liquid.radius = 0.8
		liquid.height = height
		_meal_model = Art.mesh_node(liquid, color, 0.25)
	else:
		_meal_model = Art.model(kind, 0.8)
		height = Art.model_height(kind, 0.8)
	_meal_view.add_child(_meal_model)
	_meal_model.position.y = -height * 0.5
	_meal_model.rotation.y = 0.35
	_meal_camera.size = maxf(2.6, height * 1.2)
	_meal_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_last_meal.show()

func _panel(parent: Node) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := _style(Color(PAPER, 0.96), 6)
	style.set_border_width_all(2)
	style.border_color = PAPER_EDGE
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _column(parent: Node) -> VBoxContainer:
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	parent.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	return column

func _label(parent: Node, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _button(parent: Node, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 50
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", PAPER)
	button.add_theme_color_override("font_hover_color", PAPER)
	button.add_theme_color_override("font_pressed_color", PAPER)
	button.add_theme_color_override("font_focus_color", PAPER)
	button.add_theme_stylebox_override("normal", _style(TEAL, 6))
	button.add_theme_stylebox_override("hover", _style(TEAL.lightened(0.14), 6))
	button.add_theme_stylebox_override("pressed", _style(TEAL.darkened(0.15), 6))
	var focus := _style(Color(0, 0, 0, 0), 6)
	focus.set_border_width_all(2)
	focus.border_color = INK
	button.add_theme_stylebox_override("focus", focus)
	parent.add_child(button)
	return button

func _build_completion() -> void:
	completion = _panel(_root)
	completion.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	completion.offset_left = -200
	completion.offset_right = 200
	completion.offset_top = -215
	completion.offset_bottom = -105
	var column := _column(completion)
	var label := _label(column, "Goal reached", 30)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_button = _button(column, "Next level")
	next_button.pressed.connect(func(): scene_requested.emit((_scene_index + 1) % GameWorld.LAYOUTS.size(), 0))
	completion.hide()

func _build_menu() -> void:
	var error := _settings.load("user://settings.cfg")
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Could not load movement settings: %s" % error_string(error))
	movement_speed = clampf(float(_settings.get_value("controls", "movement_speed", 1.0)), 0.1, 2.0)
	music_enabled = bool(_settings.get_value("audio", "music", true))
	menu = ColorRect.new()
	menu.color = Color("08161ddf")
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var center := CenterContainer.new()
	menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := _column(_panel(center))
	column.add_theme_constant_override("separation", 30)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	var heading := _label(header, "Gray Goo", 46)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(header, "Start at tier", 24)
	var group := ButtonGroup.new()
	for tier in 5:
		var tab := _button(header, str(tier + 1))
		tab.custom_minimum_size = Vector2(66, 56)
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_color_override("font_color", INK)
		tab.add_theme_stylebox_override("normal", _style(Color("dfdfcf"), 9))
		tab.add_theme_stylebox_override("pressed", _style(TEAL, 9))
		tab.add_theme_stylebox_override("hover_pressed", _style(TEAL, 9))
		tab.pressed.connect(_select_tier.bind(tier))
		_tabs.append(tab)
	var gallery := HBoxContainer.new()
	gallery.add_theme_constant_override("separation", 18)
	column.add_child(gallery)
	for index in GameWorld.LAYOUTS.size():
		var config: Dictionary = GameWorld.LAYOUTS[index].new().definition()
		var slide := _button(gallery, "")
		slide.custom_minimum_size = Vector2(374, 456)
		slide.tooltip_text = "Choose a scene to start a new run."
		slide.add_theme_stylebox_override("normal", _style(Color("e8e5d8"), 12))
		slide.add_theme_stylebox_override("hover", _style(Color.WHITE, 12))
		slide.add_theme_stylebox_override("pressed", _style(Color("b5e2cf"), 12))
		var image := TextureRect.new()
		slide.add_child(image)
		image.position = Vector2(12, 12)
		image.size = Vector2(350, 350)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var name_label := _label(slide, config.title, 26)
		name_label.position = Vector2(18, 370)
		var scale_label := _label(slide, "", 21)
		scale_label.position = Vector2(18, 410)
		scale_label.add_theme_color_override("font_color", TEAL)
		_slides.append({"image": image, "label": scale_label, "tiers": config.tiers})
		slide.pressed.connect(func(): scene_requested.emit(index, _start_tier))
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 28)
	column.add_child(controls)
	var speed_label := _label(controls, "Movement speed · %d%%" % roundi(movement_speed * 100.0), 22)
	speed_label.custom_minimum_size.x = 295
	var speed_slider := HSlider.new()
	speed_slider.min_value = 10.0
	speed_slider.max_value = 200.0
	speed_slider.step = 5.0
	speed_slider.value = movement_speed * 100.0
	speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speed_slider.tooltip_text = "Adjust movement speed for both keyboard and mouse steering."
	controls.add_child(speed_slider)
	speed_slider.value_changed.connect(func(value: float):
		movement_speed = value / 100.0
		speed_label.text = "Movement speed · %d%%" % roundi(value)
		_settings.set_value("controls", "movement_speed", movement_speed)
		var save_error := _settings.save("user://settings.cfg")
		if save_error != OK:
			push_error("Could not save movement settings: %s" % error_string(save_error)))
	_build_music_control(controls)
	var tour := _button(controls, "Play tour")
	tour.tooltip_text = "Start a new run through all four scenes."
	tour.custom_minimum_size = Vector2(192, 64)
	tour.pressed.connect(tour_requested.emit)
	var resume := _button(controls, "Resume")
	resume.custom_minimum_size = Vector2(200, 64)
	resume.add_theme_font_size_override("font_size", 26)
	resume.pressed.connect(toggle_menu)
	menu.hide()

func _select_tier(tier: int) -> void:
	_start_tier = tier
	_tabs[tier].button_pressed = true
	for index in _slides.size():
		var slide := _slides[index]
		slide.image.texture = load("res://assets/scales/%d-%d.webp" % [index, tier])
		slide.label.text = slide.tiers[tier]

func _build_music_control(column: HBoxContainer) -> void:
	var music := _button(column, "Music · On" if music_enabled else "Music · Off")
	music.toggle_mode = true
	music.button_pressed = music_enabled
	music.toggled.connect(func(enabled: bool):
		music_enabled = enabled
		music.text = "Music · On" if enabled else "Music · Off"
		_settings.set_value("audio", "music", enabled)
		var error := _settings.save("user://settings.cfg")
		if error != OK:
			push_error("Could not save music setting: %s" % error_string(error))
		music_changed.emit(enabled))

func configure(index: int, config: Dictionary) -> void:
	_scene_index = index
	_config = config
	_meters_per_unit = float(config.meters_per_unit)
	_tier = -1
	_jump_age = INF
	title_label.text = config.title
	_build_ladder(config.tiers)
	gauge.flash = 0.0
	_last_meal.hide()
	completion.hide()
	menu.hide()
	clean_view = false
	hint_label.get_parent().modulate.a = 1.0
	_hint_time = 0.0

func update_game(radius: float, initial: float, goal: float, tier: int, camera: Camera3D,
		goo_position: Vector3, target_position: Vector3, target_name: String, target_reward: float) -> void:
	var meters_per_unit := float(_config.meters_per_unit)
	if meters_per_unit != _meters_per_unit:
		_meters_per_unit = meters_per_unit
		gauge.flash = 1.0
	if tier != _tier:
		if _tier >= 0:
			_jump_label.text = _config.tiers[tier]
			_jump_age = 0.0
		_tier = tier
		tier_label.text = "Tier %d of %d · %s" % [tier + 1, _rungs.size(), _config.tiers[tier]]
		_paint_ladder()
		tour_caption.text = "%s   ·   %s   ·   Move to take over" % [_config.title, _config.tiers[tier]]
	gauge.fraction = clampf(log(radius / initial) / log(goal / initial), 0.0, 1.0)
	gauge.reading = format_size(radius * 2.0 * meters_per_unit)
	gauge.goal = "goal " + format_size(goal * 2.0 * meters_per_unit)
	gauge.queue_redraw()
	target_label.text = "Nearest · " + (target_name if not target_name.is_empty() else "—")
	pointer.target_visible = not target_name.is_empty() and not menu.visible
	if pointer.target_visible:
		var center := camera.unproject_position(goo_position)
		var destination := camera.unproject_position(target_position)
		pointer.direction = (destination - center).normalized()
		var screen_radius := radius / camera.size * get_viewport().get_visible_rect().size.y
		var size := lerpf(FoodPointer.SMALLEST, FoodPointer.LARGEST, target_reward)
		pointer.scale_factor = lerpf(pointer.scale_factor, size, 1.0 - exp(-8.0 * get_process_delta_time()))
		var distance := center.distance_to(destination)
		# The outline takes over at contact. A full arrow here would hide the next bite.
		pointer.target_visible = distance > screen_radius * 1.65 + 20.0
		pointer.position_on_screen = center + pointer.direction * minf(distance * 0.57, screen_radius + 16.0 + 17.0 * pointer.scale_factor)
	pointer.queue_redraw()

# Sizes from a tenth of a light year upward read in light years, as astronomy does.
static func format_size(meters: float) -> String:
	for unit in [[LIGHT_YEAR * 1e9, "Gly"], [LIGHT_YEAR * 1e6, "Mly"], [LIGHT_YEAR * 1e3, "kly"], [LIGHT_YEAR * 0.1, "ly"],
			[1e12, "Tm"], [1e9, "Gm"], [1e6, "Mm"], [1e3, "km"], [1.0, "m"],
			[1e-2, "cm"], [1e-3, "mm"], [1e-6, "µm"], [1e-9, "nm"],
			[1e-12, "pm"], [1e-15, "fm"]]:
		if meters >= unit[0]:
			var divisor: float = LIGHT_YEAR if unit[1] == "ly" else float(unit[0])
			var size: float = meters / divisor
			var precision := 2 if size < 10.0 else (1 if size < 100.0 else 0)
			return ("%.*f %s" % [precision, size, unit[1]])
	return "%.2f fm" % (meters / 1e-15)

func show_completion() -> void:
	clean_view = false
	completion.show()
	next_button.text = "Back to the first slide" if _scene_index == GameWorld.LAYOUTS.size() - 1 else "Next level"

func toggle_menu() -> void:
	menu.visible = not menu.visible
	if menu.visible:
		_select_tier(0)
	_root.visible = not menu.visible and not clean_view
	pause_requested.emit(menu.visible)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if not menu.visible and event.physical_keycode == KEY_H:
			clean_view = not clean_view
		elif menu.visible and event.keycode >= KEY_1 and event.keycode <= KEY_5:
			_select_tier(event.keycode - KEY_1)
	if event.is_action_pressed("ui_cancel"):
		toggle_menu()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	# The card keeps real time, because it appears during the size jump's slow moment.
	_jump_age += delta / Engine.time_scale
	_jump_card.visible = _jump_age < 2.6 and not menu.visible
	if _jump_card.visible:
		var entry := smoothstep(0.0, 0.25, _jump_age)
		_jump_card.modulate.a = entry * (1.0 - smoothstep(2.0, 2.6, _jump_age))
		_jump_card.pivot_offset = _jump_card.size * 0.5
		_jump_card.scale = Vector2.ONE * lerpf(0.85, 1.0, entry)
	if gauge.flash > 0.0:
		gauge.flash = maxf(gauge.flash - delta * 1.2, 0.0)
		gauge.queue_redraw()
	if not menu.visible:
		_hint_time += delta
		hint_label.get_parent().modulate.a = 1.0 - smoothstep(9.0, 11.0, _hint_time)
