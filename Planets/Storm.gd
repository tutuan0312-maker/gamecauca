class_name Storm
extends Node3D
## Sấm chớp: thỉnh thoảng có một tia sét gần người chơi, cả vùng loé sáng.
## Nghĩa địa Bùn luôn có; mưa giông và bão điện từ mượn dùng tạm.

signal struck(at: Vector3)  ## chỗ sét đánh xuống

var gap := Vector2(6.0, 16.0)     ## cách nhau bao nhiêu giây
var tint := Color(2.6, 3.0, 2.0)
var near := Vector2(0.35, 0.65)   ## cách người chơi bao xa, tính bằng góc
var over := Vector3.ZERO           ## khác ZERO: chỉ đánh quanh hướng này (vùng bão ở hành tinh Nước)
var power := 1.0                  ## độ sáng của cả vùng khi chớp

var _bolt := MeshInstance3D.new()
var _wait := 3.0
var _age := 9.0
var _lit := false
var _rng := RandomNumberGenerator.new()
var _mat := StandardMaterial3D.new()


func _ready() -> void:
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.albedo_color = tint
	_mat.disable_fog = true
	_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bolt)


func _process(delta: float) -> void:
	var planet: Planet = get_parent()
	_age += delta
	_wait -= delta
	var glow := exp(-_age * 7.0) + 0.7 * exp(-absf(_age - 0.22) * 16.0) if _age < 1.0 else 0.0
	_bolt.visible = glow > 0.12
	var cam := get_viewport().get_camera_3d()
	var far := cam.global_position.distance_to(over * planet.radius) if cam and over != Vector3.ZERO else 0.0
	var close := 1.0 - smoothstep(40.0, 150.0, far)
	if glow > 0.001 or _lit:
		planet.flash = glow * power * close
		_lit = glow > 0.001
	if _wait > 0.0 or cam == null:
		return
	_wait = _rng.randf_range(gap.x, gap.y)
	if far > 380.0 or cam.global_position.length() > planet.clouds.radius:
		return
	_age = 0.0
	var up := cam.global_position.normalized()
	var side := up.cross(TerrainShape.random_dir(_rng)).normalized()
	var ground := up.rotated(up.cross(side).normalized(), _rng.randf_range(near.x, near.y))
	if over != Vector3.ZERO:
		ground = over.rotated(up.cross(side).normalized(), _rng.randf_range(9.0, 26.0) / planet.radius * (1.0 if _rng.randf() < 0.5 else -1.0))
	var lp := LowPoly.new(_rng.randi())
	var low := planet.floor_radius(ground)
	var pts: Array = []
	for i in 9:
		var k := i / 8.0
		var wander := TerrainShape.random_dir(_rng) * 3.5 * float(i > 0)
		pts.append(ground * lerpf(low, planet.clouds.radius if over == Vector3.ZERO else planet.radius + Gale.HIGH, k) + wander)
	lp.tube(pts, 0.18, 0.45, 4, "ffffff")
	for i: int in [4, 6]:
		var from: Vector3 = pts[i]
		var out := (TerrainShape.random_dir(_rng) - ground * 0.8).normalized() * 9.0
		lp.tube([from, from + out, from + out * 1.8 - ground * 4.0], 0.16, 0.04, 3, "ffffff")
	_bolt.mesh = lp.mesh(_mat)
	Sound.at("bolt", ground * low)
	if close > 0.0:
		Sound.play("thunder", (-5.0 if planet.planet_id == "bun" else 0.0) - 18.0 * (1.0 - close))
	struck.emit(ground * low)


func _exit_tree() -> void:
	(get_parent() as Planet).flash = 0.0
