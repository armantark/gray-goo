extends RefCounted

# Each shot starts at a real menu landing. Keep one song across cuts, then leave
# the current world and its meals intact when the player takes over.
const SECONDS := 4.2
const FADE := 0.24
const SHOTS := [
	{"level": 1, "tier": 0, "zoom": Vector2(0.56, 0.73), "yaw": Vector2(-0.16, 0.34)},
	{"level": 1, "tier": 1, "zoom": Vector2(0.75, 0.51), "yaw": Vector2(-0.42, 0.56)},
	{"level": 2, "tier": 0, "zoom": Vector2(0.86, 0.56), "yaw": Vector2(-0.38, 0.21)},
	{"level": 2, "tier": 4, "zoom": Vector2(0.48, 0.95), "yaw": Vector2(0.54, -0.09)},
	{"level": 0, "tier": 0, "zoom": Vector2(0.8, 0.42), "yaw": Vector2(-0.2, 0.45)},
	{"level": 0, "tier": 4, "zoom": Vector2(0.51, 0.95), "yaw": Vector2(0.18, -0.42)},
	{"level": 3, "tier": 0, "zoom": Vector2(0.72, 0.52), "yaw": Vector2(-0.37, 0.16)},
	{"level": 3, "tier": 3, "zoom": Vector2(0.46, 0.88), "yaw": Vector2(0.25, -0.32)},
	{"level": 3, "tier": 4, "zoom": Vector2(0.36, 1.11), "yaw": Vector2(-0.76, 0.0)},
]

var _index := -1
var _age := SECONDS
var _course := Vector3.ZERO
var _meal: Food

func advance(game: Node3D, delta: float) -> bool:
	_age += delta
	if _age >= SECONDS:
		_index += 1
		if _index == SHOTS.size():
			return false
		_age = 0.0
		_course = Vector3.ZERO
		_meal = null
		game.start_level(SHOTS[_index].level, SHOTS[_index].tier)
		game.hud.clean_view = true
	var shot: Dictionary = SHOTS[_index]
	var t := smoothstep(0.0, SECONDS, _age)
	game.rig.yaw = lerpf(shot.yaw.x, shot.yaw.y, t)
	game.rig.zoom = lerpf(shot.zoom.x, shot.zoom.y, t)
	var cover := 1.0 - smoothstep(0.0, FADE, _age)
	if _index < SHOTS.size() - 1:
		cover += smoothstep(SECONDS - FADE, SECONDS, _age)
	game.hud.tour_cover.color.a = cover
	return true

func steer(world: GameWorld, goo: GooBody, delta: float) -> Vector3:
	if _age < 0.7:
		return Vector3.ZERO
	if not world.is_edible(_meal, goo.radius):
		_meal = world.nearest_edible(goo.global_position, goo.radius)
	if not is_instance_valid(_meal):
		return Vector3.ZERO
	var offset := _meal.center() - goo.global_position
	offset.y = 0.0
	_course = _course.lerp(offset.normalized(), 1.0 - exp(-8.0 * delta))
	return _course * 0.3
