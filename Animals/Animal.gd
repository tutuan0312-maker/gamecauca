class_name Animal
extends Node3D
## Con thú đi trên mặt đất: dò đường, tránh nước, đá và vách, gặm cỏ, bỏ chạy khi bị giật mình.
## Lớp này dùng cho thú hiền; Hunter kế thừa cho thú dữ.

var fauna: Fauna
var kind := ""
var info := {}
var dir := Vector3.UP        ## vị trí, là hướng từ tâm hành tinh
var head := Vector3.FORWARD  ## hướng mặt, nằm ngang
var home := Vector3.UP
var herd := {}               ## {at, wait}: điểm cả đàn đang quanh quẩn
var lift := 0.0              ## cao hơn mặt đất
var speed := 0.0
var fear := 0.0              ## còn hoảng sợ bao lâu
var friend := 0.0            ## vừa được vuốt ve: còn đi theo người chơi bao lâu
var parts := {}

var _rng := RandomNumberGenerator.new()
var _phase := 0.0
var _think := 0.0
var _goal := Vector3.ZERO    ## điểm muốn tới; ZERO là đứng yên
var _look := 0.0             ## bao lâu nữa thì dò đường lại
var _bend := 0.0             ## đang rẽ tránh vật cản
var _ground := 0.0
var _up := Vector3.UP
var _size := 1.0
var _far := 0.0              ## cách camera


func setup(p_fauna: Fauna, p_kind: String, at: Vector3, p_herd: Dictionary) -> void:
	fauna = p_fauna
	kind = p_kind
	info = Fauna.KINDS[kind]
	dir = at
	home = at
	herd = p_herd
	_rng.seed = hash(at)
	_size = info.get("size", 1.0) * _rng.randf_range(0.9, 1.12)
	head = at.cross(TerrainShape.random_dir(_rng)).normalized()
	_up = at
	_ground = fauna.planet.floor_radius(at)
	_think = _rng.randf_range(0.0, 3.0)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 5
	parts = AnimalForms.create("butterfly%d" % (_rng.randi() % 4) if kind == "butterfly" else kind, self)
	visible = false
	_stand()


func _process(delta: float) -> void:
	if fauna.game == null:
		return
	_far = (dir * _ground).distance_to(fauna.eye)
	visible = _far < info.get("seen", 170.0)
	if not visible:
		away(delta)
		return
	act(delta)
	if _far < 45.0 and SoundBank.SFX.has(kind) and _rng.randf() < delta * 0.02:
		Sound.at(kind, global_position)
	_find_ground(delta)
	_stand()
	pose(delta)


## Ở quá xa, không vẽ và không cử động.
func away(_delta: float) -> void:
	pass


func act(delta: float) -> void:
	var p := fauna.game.player
	var gap := global_position.distance_to(p.global_position)
	if friend > 0.0:
		_tag_along(p, gap, delta)
		return
	if fear <= 0.0 and info.shy > 0.0 and fauna.noticed() and gap < info.shy * (1.7 if p.sprinting() else 1.0) and p.velocity.length() > 3.0:
		fear = _rng.randf_range(1.8, 3.0)
		if SoundBank.SFX.has(kind):
			Sound.at(kind, global_position, 2.0, 1.15)
	if fear > 0.0:
		fear -= delta
		var flee := global_position - p.global_position
		walk(flee - dir * flee.dot(dir), info.run, delta)
		_think = 0.0
		return
	_think -= delta
	if _think <= 0.0:
		_think = _rng.randf_range(2.5, 7.0)
		_goal = Vector3.ZERO if _rng.randf() < 0.45 else fauna.beside(herd.at, _rng.randf() * TAU, _rng.randf_range(1.5, info.get("wide", 8.0)))
	stroll(info.walk, delta)


## Quý người chơi: lạch bạch đi theo, tới gần thì đứng lại nhìn.
func _tag_along(p: Player, gap: float, delta: float) -> void:
	friend -= delta
	fear = 0.0
	_think = 0.0
	var to := p.global_position - global_position
	to -= dir * to.dot(dir)
	if gap > 3.0:
		walk(to, minf(lerpf(info.walk * 1.6, info.run, smoothstep(4.0, 11.0, gap)), 6.0), delta)
		return
	speed = move_toward(speed, 0.0, delta * 8.0)
	if to.length() > 0.2:
		head = head.slerp(to.normalized(), minf(delta * 4.0, 1.0)).normalized()


## Đi tới _goal rồi dừng.
func stroll(pace: float, delta: float) -> void:
	var to := _goal - dir
	if _goal == Vector3.ZERO or to.length() * fauna.planet.radius < 0.6:
		speed = move_toward(speed, 0.0, delta * 6.0)
		return
	walk(to - dir * to.dot(dir), pace, delta)


## Bước một bước theo hướng way (nằm ngang), tự rẽ khi bị chắn.
func walk(way: Vector3, pace: float, delta: float) -> void:
	if way.length_squared() < 1e-10:
		return
	way = way.normalized()
	_look -= delta
	if _look <= 0.0:
		_look = 0.16
		var side := 1.0 if _bend >= 0.0 else -1.0
		_bend = 0.0
		for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4]:
			if not _blocked(way.rotated(dir, turn * side), 1.4 + pace * 0.22):
				_bend = turn * side
				break
	way = way.rotated(dir, _bend)
	head = (head - dir * head.dot(dir)).normalized()
	var turn := head.signed_angle_to(way, dir)
	head = head.rotated(dir, clampf(turn, -info.turn * delta, info.turn * delta))
	speed = move_toward(speed, pace * maxf(cos(turn), 0.15), delta * 14.0)
	var next := (dir + head * speed * delta / fauna.planet.radius).normalized()
	if allowed(next):
		dir = next
	else:
		speed = 0.0
		_look = 0.0


## Loài này có được đứng ở chỗ đó không.
func allowed(d: Vector3) -> bool:
	return fauna.planet.shape.liquid_depth(d) < 0.25


func _blocked(way: Vector3, far: float) -> bool:
	var shape := fauna.planet.shape
	var r := fauna.planet.radius
	var next := (dir + way * far / r).normalized()
	if not allowed(next):
		return true
	if absf(shape.height(next) - (_ground - r)) > far * 0.95 + 0.6:
		return true
	if _far > 80.0:
		return false
	var from := dir * (_ground + 0.7 * _size)
	return not _ray(from, from + (next * (from.length()) - from)).is_empty()


func _ray(a: Vector3, b: Vector3, mask := 1) -> Dictionary:
	var ray := PhysicsRayQueryParameters3D.create(a, b, mask, [fauna.game.player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray)


## Mặt đất ngay dưới chân: ở gần thì dò bằng tia cho khớp lưới, ở xa thì theo công thức.
func _find_ground(delta: float) -> void:
	var want := fauna.planet.floor_radius(dir)
	var tilt := dir
	if _far < 75.0:
		var hit := _ray(dir * (maxf(_ground, want) + 2.2), dir * (minf(_ground, want) - 3.0))
		if hit:
			want = maxf(hit.position.length(), fauna.planet.radius + fauna.planet.shape.liquid_level(dir))
			tilt = dir.lerp(hit.normal, info.get("lean", 0.6)).normalized()
	_ground = lerpf(_ground, want, 1.0 - exp(-14.0 * delta))
	_up = _up.slerp(tilt, 1.0 - exp(-8.0 * delta)).normalized()


func _stand() -> void:
	var f := head - _up * head.dot(_up)
	transform = Transform3D(Basis.looking_at(f.normalized(), _up).scaled_local(Vector3.ONE * _size), dir * (_ground + lift))


## Cử động các khớp theo tốc độ đang đi.
func pose(delta: float) -> void:
	_phase += speed * delta * info.get("step", 3.0) / _size
	var t := Time.get_ticks_msec() * 0.001 + _think
	var go := clampf(speed / 1.2, 0.0, 1.0)
	swing_legs(clampf(0.28 + speed * 0.07, 0.0, 0.75) * go)
	match kind:
		"sheep":
			# Nhún nhảy nhẹ như bông.
			lift = absf(sin(_phase * 0.5)) * (0.10 if fear <= 0.0 else 0.75) * go
			parts.head.rotation.x = lerpf(parts.head.rotation.x, -0.75 if go < 0.1 and sin(t * 0.7) > -0.2 else 0.0, delta * 3.0)
			parts.body.scale = Vector3.ONE * (1.0 + sin(t * 1.7) * 0.02)
		"camel":
			parts.head.rotation.x = sin(_phase) * 0.06 * go + sin(t * 0.6) * 0.04
			parts.body.rotation.z = sin(_phase * 0.5) * 0.05 * go
		"penguin":
			# Hoảng thì nằm sấp trượt trên băng.
			var slide := float(fear > 0.0 and speed > 2.5)
			parts.body.rotation.x = lerpf(parts.body.rotation.x, -1.35 * slide, delta * 9.0)
			parts.head.position.y = lerpf(parts.head.position.y, lerpf(0.84, 0.30, slide), delta * 9.0)
			parts.head.position.z = lerpf(parts.head.position.z, -0.72 * slide, delta * 9.0)
			rotate_object_local(Vector3.BACK, sin(_phase) * 0.16 * go * (1.0 - slide))
			for i in 2:
				var s := -1.0 if i == 0 else 1.0
				parts["wing%d" % i].rotation.z = s * (0.14 + 0.5 * go + sin(t * 2.0) * 0.06)
				parts["wing%d" % i].position = parts["wing%d" % i].position.lerp(Vector3(s * 0.22, lerpf(0.66, 0.24, slide), lerpf(0.02, -0.45, slide)), delta * 9.0)


func swing_legs(amount: float) -> void:
	for i in 8:
		if not parts.has("leg%d" % i):
			return
		parts["leg%d" % i].rotation.x = sin(_phase + PI * ((i + i / 2) % 2)) * amount
