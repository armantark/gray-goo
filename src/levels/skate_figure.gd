extends RefCounted

# The skater is one baked mesh. Build two sets of poses on that same atlas so the
# silhouette, shadows, outlines and meal portrait all follow the moving limbs.
static var _riding: ArrayMesh
static var _walking: ArrayMesh

static func prepare(figure: MeshInstance3D, riding: bool) -> void:
	if _riding == null:
		_riding = _poses(figure, true)
		_walking = _poses(figure, false)
	figure.mesh = _riding if riding else _walking

static func carve(figure: MeshInstance3D, phase: float, sway: float) -> void:
	# Load the knees through the low part of the line, then extend up the bank.
	var compression := 0.5 - 0.27 * sin(phase * 2.0 + sway) + 0.23 * cos(phase * 11.0 + sway)
	figure.set_blend_shape_value(0, 1.0 - compression)
	figure.set_blend_shape_value(1, compression)

static func stride(figure: MeshInstance3D, beat: float) -> void:
	for pose in 4:
		var distance := absf(wrapf(beat - pose, -2.0, 2.0))
		figure.set_blend_shape_value(pose, maxf(1.0 - distance, 0.0))

static func _poses(figure: MeshInstance3D, riding: bool) -> ArrayMesh:
	var names := ["Carve", "Pump"] if riding else ["Left", "Lift right", "Right", "Lift left"]
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	var arrays := figure.mesh.surface_get_arrays(0)
	var shapes: Array[Array] = []
	for pose in names.size():
		mesh.add_blend_shape(names[pose])
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL].duplicate()
		# Work in the asset builder's coordinates, with the soles at zero.
		for i in points.size():
			var at := points[i] + figure.position
			var joint := _bend(at, pose) if riding else _step(at, pose)
			points[i] = joint * at - figure.position
			normals[i] = joint.basis * normals[i]
		var shape := []
		shape.resize(Mesh.ARRAY_MAX)
		shape[Mesh.ARRAY_VERTEX] = points
		shape[Mesh.ARRAY_NORMAL] = normals
		shape[Mesh.ARRAY_TANGENT] = arrays[Mesh.ARRAY_TANGENT]
		shapes.append(shape)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes)
	return mesh

static func _bend(at: Vector3, tuck: float) -> Transform3D:
	# Keep both soles planted. As the hips sit back the knees move forward and
	# the shoulders turn into the line. The head looks over the leading shoulder.
	var hips := smoothstep(0.36, 1.40, at.y)
	var arm := smoothstep(1.60, 1.80, at.y) * smoothstep(0.36, 0.89, absf(at.x))
	var head := smoothstep(2.24, 2.46, at.y)
	var waist := Vector3(0.0, 1.42, 0.0)
	var twist := Basis(Vector3.UP, 0.32 * hips + 0.61 * head)
	var bend := Basis(Vector3.RIGHT, (0.30 * tuck - 0.09) * hips) * twist
	var offset := Vector3(0.06, -0.09 - 0.34 * tuck, -0.16 * tuck) * hips
	offset.z += 0.23 * tuck * sin(PI * hips)
	offset.y += (0.25 - 0.54 * tuck) * signf(at.x) * arm
	return Transform3D(bend, waist - bend * waist + offset)

static func _step(at: Vector3, pose: int) -> Transform3D:
	var side := signf(at.x)
	var foot := 1.0 - smoothstep(0.40, 1.44, at.y)
	var hand := smoothstep(1.60, 1.80, at.y) * smoothstep(0.36, 0.89, absf(at.x))
	var swing := cos(pose * PI * 0.5) * side
	var lift := maxf(0.0, sin(pose * PI * 0.5) * side)
	var offset := Vector3(-0.32 * side * foot, 0.18 * lift * foot, 0.33 * swing * foot)
	offset += Vector3(-0.10 * side, -0.35, -0.24 * swing) * hand
	return Transform3D(Basis.IDENTITY, offset)
