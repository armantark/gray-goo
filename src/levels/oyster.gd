extends RefCounted

const HINGE := Vector3(0, 0.33, -0.74)
const OPEN_SECONDS := 0.27
const FLIGHT_SECONDS := 0.52

var _shell: Food
var _pearl: Food
var _lid := Node3D.new()
var _age := -1.0
var _launch: Vector3
var _landing: Vector3

func _init(world: GameWorld, shell: Food) -> void:
	_shell = shell
	var size := shell.radius
	shell.pigment = Color("ae8bed")
	shell.collider_radius = size * 0.79
	shell.height = size * 0.92
	var valve := SphereMesh.new()
	valve.is_hemisphere = true
	valve.radius = 1.0
	valve.height = 1.0
	valve.radial_segments = 96
	valve.rings = 16
	var enamel := ShaderMaterial.new()
	enamel.shader = preload("res://shaders/oyster.gdshader")
	shell.visual.add_child(_lid)
	_lid.position = HINGE * size
	for top in [false, true]:
		var cup := MeshInstance3D.new()
		cup.mesh = valve
		cup.material_override = enamel
		cup.scale = Vector3(0.94, 0.34, 0.78) * size
		if top:
			_lid.add_child(cup)
			cup.position.z = -HINGE.z * size
		else:
			shell.visual.add_child(cup)
			cup.rotation.x = PI
			cup.position.y = HINGE.y * size
	_lid.rotation.x = -0.23
	_pearl = world._add_food("", Vector2.ZERO, 0.29, 0.003, "Pearl", false, 0, shell, 0.33 * size)
	_pearl.pigment = Color("ffdfed")
	_pearl.height = _pearl.radius * 2.0
	_pearl.rotation.y = 0.0
	var gem := Art.sphere(_pearl.radius, _pearl.pigment)
	var nacre := ShaderMaterial.new()
	nacre.shader = preload("res://shaders/pearl.gdshader")
	var outline := ShaderMaterial.new()
	outline.shader = Art.OUTLINE
	nacre.next_pass = outline
	gem.material_override = nacre
	_pearl.visual.add_child(gem)
	_pearl.visual.hide()

func step(world: GameWorld, delta: float) -> void:
	if not _pearl.active or _pearl.detail_hidden or _age >= OPEN_SECONDS + FLIGHT_SECONDS:
		return
	if _age < 0.0:
		if world.player_position.distance_to(_shell.global_position) > _shell.radius * 3.5 + world.player_radius:
			return
		_age = 0.0
	_age += delta
	if _age < OPEN_SECONDS:
		_lid.rotation.x = -0.23 - smoothstep(0.0, OPEN_SECONDS, _age) * 1.04
		return
	if _pearl.parent_food != null:
		_lid.rotation.x = -1.27
		# The pearl is now a separate meal. Swallowing the shell must not collect it at a distance.
		_shell.parts.erase(_pearl)
		_pearl.parent_food = null
		_pearl.context_whole = _shell
		_pearl.reparent(world)
		_pearl.visual.show()
		_launch = _pearl.global_position
		var direction := world.player_position - _launch
		direction.y = 0.0
		_landing = _launch + direction.normalized() * _shell.radius * 1.9
		_landing.y = world.get_ground_height(_landing)
	var t := clampf((_age - OPEN_SECONDS) / FLIGHT_SECONDS, 0.0, 1.0)
	_pearl.global_position = _launch.lerp(_landing, t) + Vector3.UP * (4.0 * t * (1.0 - t) * _shell.radius)
