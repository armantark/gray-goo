extends Node3D

const RIM := [
	Vector2(-76.5, -40.5), Vector2(-49.5, -64.5), Vector2(12, -70.5), Vector2(69, -54),
	Vector2(87, -12), Vector2(73.5, 45), Vector2(21, 69), Vector2(-36, 63),
	Vector2(-79.5, 25.5), Vector2(-87, -13.5),
]

var _world: GameWorld
var _depth: ShaderMaterial
var _water := ShaderMaterial.new()
var _bite := Vector4(0, 0, 1, -1)

static func depth_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/sugar_depth.gdshader")
	return material

func build(world: GameWorld, entry: Vector2, tracks: Array) -> void:
	name = "SugarWaterDrop"
	_world = world
	_depth = world.config.ground_material
	_water.shader = preload("res://shaders/sugar_water.gdshader")
	_ribbon(RIM, 4.0, true)
	var vertex: Vector2 = tracks[0][0]
	_ribbon([entry, vertex], 0.36)
	for track in tracks:
		_ribbon(track, 0.27)
	_suspension(vertex)

# A smooth meniscus encloses the drop. The much finer ionization tracks taper out toward
# the nuclei, broad enough to catch the light when seen from the molecular scale.
func _ribbon(points: Array, width: float, closed: bool = false) -> void:
	var curve := Curve2D.new()
	for index in points.size():
		var before: Vector2 = points[index - 1] if closed or index > 0 else points[0]
		var after: Vector2 = points[(index + 1) % points.size()] if closed or index + 1 < points.size() else points[-1]
		var tangent := (after - before) / 6.0
		curve.add_point(points[index], -tangent, tangent)
	if closed:
		curve.add_point(points[0], curve.get_point_in(0), curve.get_point_out(0))
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var length := curve.get_baked_length()
	var segments := ceili(length / (1.2 if closed else 0.35))
	for index in segments + 1:
		var distance := length * index / segments
		var frame := curve.sample_baked_with_rotation(distance)
		var extent := width if closed or points.size() == 2 else width * (1.0 - smoothstep(0.72, 1.0, distance / length))
		for side in [-1.0, 1.0]:
			var point: Vector2 = frame.origin + frame.y * extent * side
			mesh.surface_set_uv(Vector2(distance, side))
			mesh.surface_add_vertex(Vector3(point.x, -0.12, point.y))
	mesh.surface_end()
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/sugar_tracks.gdshader")
	material.set_shader_parameter("rim", closed)
	var ribbon := MeshInstance3D.new()
	ribbon.name = "Meniscus" if closed else "IonizationTrack"
	ribbon.mesh = mesh
	ribbon.material_override = material
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ribbon)

# The water below the focal plane is a single batch of bent H-O-H triples. The closest
# few frame the shower's origin. Their positions never use the food spawn point's stream.
func _suspension(vertex: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 265
	var molecules: Array[Vector4] = [
		Vector4(-47.8, -3.3, 29.9, 0.85), Vector4(-46.6, -5.2, 26.2, 1.08),
		Vector4(-41.5, -4.2, 29.9, 0.56), Vector4(-43.1, -6.9, 25.65, 0.38),
	]
	for index in 265:
		var place := _world.field.position + Vector2(rng.randf(), rng.randf()) * _world.field.size
		if place.distance_squared_to(vertex) > 64.0:
			molecules.append(Vector4(place.x, -rng.randf_range(5.0, 10.5), place.y, rng.randf_range(0.65, 2.3)))
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 20
	sphere.rings = 9
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = sphere
	batch.instance_count = molecules.size() * 3
	var slot := 0
	for row in molecules:
		var orientation := Basis.from_euler(Vector3(rng.randf_range(-0.8, 0.8), rng.randf() * TAU, rng.randf_range(-0.8, 0.8)))
		var center := Vector3(row.x, row.y, row.z)
		var flow := Color(rng.randf() * TAU, row.w * 0.24, rng.randf_range(0.08, 0.20))
		for side in [0, -1, 1]:
			var offset := Vector3(1.05 * side, 0, 0.81 if side else 0.0)
			var size := row.w * (0.62 if side else 1.0)
			batch.set_instance_transform(slot, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size),
				center + orientation * offset * row.w))
			batch.set_instance_custom_data(slot, flow)
			slot += 1
	var cloud := MultiMeshInstance3D.new()
	cloud.name = "WaterBelowFocus"
	cloud.multimesh = batch
	cloud.material_override = _water
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)

func watch(food: Food) -> void:
	food.touched.connect(_on_contact.bind(food))

# Several contacts can belong to one bite. Use the largest to set the wave's origin.
func _on_contact(food: Food) -> void:
	if not _world.is_edible(food, _world.player_radius):
		return
	var radius := maxf(food.radius, _world.player_radius * 0.55)
	if is_equal_approx(_world._time, _bite.w) and radius <= _bite.z:
		return
	var at := food.global_position
	_bite = Vector4(at.x, at.z, radius, _world._time)
	_depth.set_shader_parameter("bite", _bite)
	_water.set_shader_parameter("bite", _bite)

func step() -> void:
	_depth.set_shader_parameter("clock", _world._time)
	_water.set_shader_parameter("clock", _world._time)
