class_name Whale
extends Node3D
## Cá voi bơi vòng ngoài khơi: nổi lên phun nước, thỉnh thoảng nhảy khỏi mặt biển. Không câu được.

const STEPS := 90
const LAP := 260.0   ## bơi một vòng hết bao nhiêu giây
const TURN := 38.0   ## mỗi lượt lặn rồi nổi

var fauna: Fauna
var spouting := false

var _center := Vector3.UP
var _side := Vector3.RIGHT
var _wide := 100.0
var _open := PackedByteArray()  ## 1 = đoạn này trống, nổi lên được
var _parts := {}
var _t := 0.0
var _blow := -1.0
var _leap := -1.0
var _wet := Puffs.new()
var _depth := -7.0
var _rng := RandomNumberGenerator.new()


func setup(p_fauna: Fauna, center: Vector3, wide: float, index: int) -> void:
	fauna = p_fauna
	_center = center
	_wide = wide
	_side = center.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	_t = index * 71.0
	_rng.seed = index + 5
	process_priority = 5
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_parts = AnimalForms.create("whale", self)
	var shape := fauna.planet.shape
	for i in STEPS:
		var free := 1
		for k in 3:
			for w: float in [-7.0, 0.0, 7.0]:
				var d := _path(TAU * (i + k * 0.7) / STEPS, w)
				if shape.height(d) > -3.0 or shape.reserved(d, 4.0):
					free = 0
		_open.append(free)
	add_child(_wet)
	_wet.setup(70, Color(0.92, 0.97, 1.0, 0.8))
	_wet.drag = 0.7
	_wet.grow = 2.4


func _path(a: float, out := 0.0) -> Vector3:
	return (_center + _side.rotated(_center, a) * (_wide + out) / fauna.planet.radius).normalized()


func _process(delta: float) -> void:
	if fauna.game == null:
		return
	_t += delta
	var a := _t / LAP * TAU
	var d := _path(a)
	var r := fauna.planet.radius
	visible = (d * r).distance_to(fauna.eye) < 420.0
	if not visible:
		return
	var free := _open[posmod(int(a / TAU * STEPS), STEPS)] == 1
	var beat := fmod(_t, TURN)
	var up := free and beat < 20.0
	if up and _leap < 0.0 and beat < 1.0 and int(_t / TURN) % 3 == 1:
		_leap = 0.0
		Sound.at("whale", d * r)
	var want := -0.55 + 0.35 * sin(_t * 0.8) if up else -7.0
	var pitch := clampf((want - _depth) * 0.10, -0.5, 0.5)
	_depth = lerpf(_depth, want, 1.0 - exp(-0.7 * delta))
	var high := _depth
	if _leap >= 0.0:
		var before := _leap
		_leap += delta / 3.4
		high = -7.0 + sin(minf(_leap, 1.0) * PI) * 14.0
		pitch = cos(minf(_leap, 1.0) * PI) * 0.95
		# Bọt tung lên lúc vọt ra và lúc rơi xuống.
		for k: float in [0.17, 0.83]:
			if before < k and _leap >= k:
				_splash(d, r)
		if _leap >= 1.0:
			_leap = -1.0
			_depth = -7.0
	var ahead := (_path(a + 0.02) - d).normalized()
	transform = Transform3D(Basis.looking_at(ahead, d) * Basis(Vector3.RIGHT, pitch), d * (r + high))
	_parts.tail.rotation.x = sin(_t * 1.3) * 0.35
	for i in 2:
		_parts["wing%d" % i].rotation.z = (1.0 if i == 0 else -1.0) * (0.35 + sin(_t * 0.9) * 0.2 + (0.7 if _leap >= 0.0 else 0.0))
	# Phun nước vài lần mỗi khi nổi.
	var was := spouting
	spouting = up and _depth > -1.4 and _leap < 0.0 and fmod(beat, 6.0) < 1.3
	if spouting and not was:
		Sound.at("spout", d * r)
		if _rng.randf() < 0.3:
			Sound.at("whale", d * r)
	if spouting and _rng.randf() < delta * 38.0:
		var hole := transform * Vector3(0, 1.9, -3.6)
		_wet.emit(hole, d * _rng.randf_range(6.0, 9.5) + TerrainShape.random_dir(_rng) * 1.0, _rng.randf_range(0.5, 0.9), _rng.randf_range(1.2, 2.0))
	_wet.step(delta, lerpf(0.25, 1.0, fauna.game.sky.day))


## Đang ở trên mặt nước, nhìn thấy được.
func shown() -> bool:
	return visible and (_depth > -1.6 and _leap < 0.0 or _leap > 0.2 and _leap < 0.8)


func _splash(d: Vector3, r: float) -> void:
	Sound.at("splash_big", d * r, 5.0, 0.6)
	for i in 26:
		var out := TerrainShape.random_dir(_rng)
		out -= d * out.dot(d)
		_wet.emit(d * (r + 0.3) + out * 3.0, out * 6.0 + d * _rng.randf_range(4.0, 11.0), _rng.randf_range(1.0, 2.0), _rng.randf_range(1.2, 2.2))
