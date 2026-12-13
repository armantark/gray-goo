extends RefCounted

# Sweep each cross-section from the foot, over the growing lip and down into the cup.
# The mouth darkens inside even when the camera looks straight down its axis.
const PLATE := [
	[0.05, -0.41, "62274b"], [0.25, -0.27, "932f64"], [0.61, -0.16, "c93864"],
	[0.91, 0.01, "f2495a"], [1.0, 0.095, "ff975c"], [1.01, 0.135, "ffe5a4"],
	[0.976, 0.162, "fff1bb"], [0.91, 0.15, "ff9463"], [0.8, 0.1, "ff554e"],
	[0.56, 0.046, "e63564"], [0.31, 0.018, "af235c"], [0.0, 0.0, "852250"],
]
const PIPE := [
	[0.74, -1.0, "922647"], [0.89, -0.77, "e5483b"], [0.85, -0.4, "ff7731"],
	[1.0, -0.10, "ffb831"], [0.97, -0.014, "ffde68"], [0.88, 0.0, "fff4a8"],
	[0.71, -0.04, "ffcb48"], [0.67, -0.14, "c44130"], [0.55, -0.52, "5d1741"],
	[0.0, -0.58, "401333"],
]

var _surface := SurfaceTool.new()
var _index := 0
var _material := ShaderMaterial.new()
var _meshes := {}

func _init() -> void:
	_material.shader = preload("res://shaders/reef.gdshader")

func draw(parent: Node3D, form: String, size: float) -> void:
	if not _meshes.has(form):
		_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_index = 0
		match form:
			"crown":
				_plate(Vector3(-0.41, 0.22, 0.03), 0.52, 0.7)
				_plate(Vector3(0.28, 0.29, -0.36), 0.5, 1.7)
				_plate(Vector3(0.55, 0.35, 0.16), 0.36, 3.4)
				_plate(Vector3(0.06, 0.26, 0.53), 0.4, 2.3)
				_plate(Vector3(-0.17, 0.49, 0.2), 0.48, 4.4)
				_plate(Vector3(0.04, 0.67, -0.08), 0.49, 1.0)
				_pipes(Vector3(-0.48, 0.13, -0.39), 0.88)
				_pipes(Vector3(0.49, 0.21, 0.39), 0.64)
				_pipes(Vector3(-0.08, 0.58, -0.08), 0.71)
			"garden":
				_plate(Vector3(-0.03, 0.25, 0.04), 0.47, 1.3)
				_plate(Vector3(-0.16, 0.33, -0.06), 0.32, -0.75)
				_pipes(Vector3(0.12, 0.16, -0.05), 0.53)
			"vents":
				_pipes(Vector3(-0.09, 0.11, -0.07), 0.85)
				_pipes(Vector3(0.17, 0.09, 0.13), 0.56)
		_surface.generate_normals()
		_meshes[form] = _surface.commit()
	var node := MeshInstance3D.new()
	node.mesh = _meshes[form]
	node.material_override = _material
	node.scale = Vector3.ONE * size
	parent.add_child(node)

func _plate(center: Vector3, radius: float, phase: float) -> void:
	_cup(PLATE, center, radius, radius, Vector2.ZERO, phase, 80)

func _pipes(base: Vector3, size: float) -> void:
	for pipe in [Vector3(-0.16, 0.48, 0.055), Vector3(0.0, 0.7, -0.09),
			Vector3(0.16, 0.54, 0.02), Vector3(0.032, 0.36, 0.14)]:
		var tilt := Vector2(pipe.x, pipe.z)
		_cup(PIPE, base + pipe * size, (pipe.y * 0.09 + 0.052) * size,
			pipe.y * size, tilt * size * 0.47, pipe.y * 11.0, 20)

func _cup(profile: Array, center: Vector3, radius: float, height: float,
		tilt: Vector2, phase: float, sides: int) -> void:
	var plate := tilt == Vector2.ZERO
	for row in profile.size():
		var section: Array = profile[row]
		var pigment := Color(section[2])
		for side in sides:
			var angle := side * TAU / sides
			var fold := sin(5.0 * angle + phase) * 0.08 + cos(9.0 * angle - phase) * 0.045
			var r: float = section[0] * radius * (1.0 + fold * (1.0 if plate else 0.18))
			var radial := Vector2.from_angle(angle)
			var xz: Vector2 = radial * r + tilt * section[1]
			var y: float = section[1] * height + r * (fold + 0.13 * sin(3.0 * angle - phase))
			if plate:
				y += r * 0.25 * sin(angle + phase)
			_surface.set_color(pigment)
			_surface.set_uv(radial * section[0])
			_surface.add_vertex(center + Vector3(xz.x, y, xz.y))
			if row > 0:
				var next := _index + (1 if side + 1 < sides else 1 - sides)
				for corner in [_index - sides, next - sides, _index, _index, next - sides, next]:
					_surface.add_index(corner)
			_index += 1

# Two tufts sit on opposite sides of a crevice. Each blade folds around a raised midrib.
func kelp(parent: Node3D, size: float) -> void:
	if not _meshes.has("kelp"):
		_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_index = 0
		for side: float in [-1.0, 1.0]:
			for blade in 8:
				var twist := 2.4 * blade + side
				var direction := Vector3(cos(twist), 0.0, sin(twist))
				var root := Vector3(0.51 * side, -0.075, -0.54) + direction * 0.096
				var reach := 0.56 + 0.26 * sin(blade * 5.2 + side)
				var pigment := Color("39deac").lerp(Color("bcef55"), sin(twist) * 0.5 + 0.5)
				for row in 11:
					var t := row * 0.1
					var center := root + Vector3.UP * (t * reach) + direction * (0.24 * t * t)
					var width := 0.053 * pow(maxf(0.0, sin(PI * t)), 0.58)
					var across := direction.rotated(Vector3.UP, 1.3 + 0.89 * t)
					for rib: int in [-1, 0, 1]:
						var fold := direction * 0.48 if rib == 0 else across * rib
						_surface.set_color(pigment)
						_surface.set_uv(Vector2(rib, t))
						_surface.add_vertex(center + width * fold)
						if row > 0 and rib > -1:
							for offset in [-4, -3, -1, -1, -3, 0]:
								_surface.add_index(_index + offset)
						_index += 1
		_surface.generate_normals()
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/kelp.gdshader")
		_surface.set_material(material)
		_meshes.kelp = _surface.commit()
	var tuft := MeshInstance3D.new()
	tuft.mesh = _meshes.kelp
	tuft.scale = Vector3.ONE * size / parent.scale.x
	parent.add_child(tuft)
