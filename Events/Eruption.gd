class_name Eruption
extends WorldEvent
## Núi lửa phun trào kèm động đất. Đá nóng rơi quanh người chơi, chỗ sắp rơi có vòng đỏ báo trước.

const HURT := 4.2   ## đứng trong vòng này lúc đá rơi thì bị choáng

var landed := 0
var hits := 0

var _crater := Vector3.UP
var _smoke := Puffs.new()
var _fire := Puffs.new()
var _grain := WeatherFx.new()
var _lamp := OmniLight3D.new()
var _bombs: Array[Dictionary] = []
var _wait := 1.0
var _quake := 0.0
var _roar := 0.0     ## bao lâu nữa miệng núi lại gầm


func begin() -> void:
	var up := p.global_position.normalized()
	var best := -2.0
	for v in planet.shape._volcanoes:
		if v.dot(up) > best:
			best = v.dot(up)
			_crater = on_ground(v)
	if best < -1.0:
		_crater = beside(up, 0.0, 90.0)
	add_child(_smoke)
	_smoke.setup(170, Color(0.27, 0.19, 0.18, 0.85), 0.0, false)
	_smoke.drag = 0.35
	_smoke.grow = 3.0
	add_child(_fire)
	_fire.setup(190, Color(1.0, 0.34, 0.07, 0.95), 1.5, false)
	_fire.drag = 0.3
	_fire.grow = 0.7
	add_child(_grain)
	_grain.setup(1100, Color("ff9a3c"), 2.6, 0.0, 0.03, true)
	_lamp.light_color = Color("ff6a22")
	_lamp.omni_range = 95.0
	_lamp.top_level = true
	add_child(_lamp)
	_lamp.global_position = _crater + _crater.normalized() * 12.0
	var rock := LowPoly.new(8)
	rock.blob(Vector3.ZERO, Vector3(1.0, 0.85, 1.05), "3a2a28", 0.25, 7, 5)
	rock.glow = 0.9
	rock.blob(Vector3(0.1, 0.05, 0), Vector3(0.93, 0.92, 0.93), "ff6a1c", 0.30, 7, 5)
	var mesh := rock.mesh(solid(2.0))
	for i in 15:
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.top_level = true
		node.visible = false
		add_child(node)
		var mark := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mark.material_override = mat
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.top_level = true
		mark.visible = false
		add_child(mark)
		_bombs.append({node = node, mark = mark, t = -1.0, time = 1.0, from = Vector3.ZERO, to = Vector3.ZERO, size = 1.0})


func run(delta: float, level: float, active: bool) -> void:
	var up := _crater.normalized()
	if rng.randf() < delta * 26.0 * level:
		_smoke.emit(_crater + up * 3.0, up * rng.randf_range(14.0, 26.0) + TerrainShape.random_dir(rng) * 5.0, rng.randf_range(6.0, 11.0), rng.randf_range(4.5, 6.5))
	if active and rng.randf() < delta * 80.0 * level:
		_fire.emit(_crater, up * rng.randf_range(20.0, 52.0) + TerrainShape.random_dir(rng) * 8.0, rng.randf_range(2.0, 5.0), rng.randf_range(1.0, 2.2))
	_smoke.step(delta, lerpf(0.7, 1.0, game.sky.day))
	_fire.step(delta, 1.6)
	_lamp.light_energy = level * (5.0 + 2.0 * sin(time * 13.0))

	# Động đất: từng đợt mạnh nhẹ. Bay lên thì không bị rung chân.
	_quake = level * (0.35 + 0.65 * pow(maxf(sin(time * 0.9), 0.0), 2.0))
	Sound.keep("quake", _quake * d.near)
	_roar -= delta
	if active and _roar <= 0.0:
		_roar = rng.randf_range(8.0, 12.0)
		Sound.at("erupt", _crater)
	var on_ground_now := p.mode == Player.Mode.WALK and p.clearance < 3.0
	p.shake = maxf(p.shake, _quake * (0.85 if on_ground_now else 0.18) * d.touch)
	if on_ground_now:
		p.slow = 1.0 - 0.35 * _quake * d.touch

	_wait -= delta
	if active and level > 0.4 and _wait <= 0.0 and d.near > 0.5:
		_wait = rng.randf_range(0.7, 1.3)
		_throw(0.0, 20.0)
		for i in Rules.crowd() + rng.randi() % 2:
			_throw(6.0, 28.0)
	for b in _bombs:
		if b.t >= 0.0:
			_fly(b, delta)

	_grain.way = (p.up_direction * 0.7 + up.cross(p.up_direction) * 0.6).normalized()
	_grain.level = level * d.near
	_grain.step(delta, 2.2)
	game.sky.mist = 0.010 * level * d.near
	game.sky.mist_color = Color("7a3a2a")
	game.sky.cover = 0.55 * level * d.near
	game.sky.gloom = 0.40 * level * d.near
	d.fx.set_look(Color("6a4030"), light())
	d.screen("heat", 0.55 * level)
	d.screen("dust", 0.22 * level)


## Ném một viên xuống chỗ cách người chơi từ `from` tới `to` mét.
func _throw(from: float, to: float) -> void:
	for b in _bombs:
		if b.t < 0.0:
			b.from = _crater + _crater.normalized() * 2.0
			b.to = snap(ground_at(rng.randf() * TAU, rng.randf_range(from, to)))
			b.mark.mesh = ring(b.to, HURT - 0.45, HURT)
			b.t = 0.0
			b.cry = false
			b.time = rng.randf_range(2.4, 3.2)
			b.size = rng.randf_range(0.8, 1.6)
			return


func _fly(b: Dictionary, delta: float) -> void:
	b.t += delta / b.time
	var node: MeshInstance3D = b.node
	var mark: MeshInstance3D = b.mark
	if b.t >= 1.0:
		b.t = -1.0
		node.visible = false
		mark.visible = false
		landed += 1
		var to: Vector3 = b.to
		Sound.at("rock_hit", to)
		var up := to.normalized()
		for i in 7:
			_fire.emit(to + up * 0.4, TerrainShape.random_dir(rng) * 6.0 + up * 6.0, rng.randf_range(0.7, 1.4), rng.randf_range(0.4, 0.8))
			_smoke.emit(to + up * 0.5, TerrainShape.random_dir(rng) * 3.0 + up * 3.0, rng.randf_range(0.9, 1.8), rng.randf_range(0.8, 1.6))
		var away := p.global_position - to
		d.jolt(0.8 * smoothstep(26.0, 3.0, away.length()))
		if away.length() < HURT and d.hit(1.0, (away - up * away.dot(up)).limit_length(1.0) * 9.0 + up * 5.0):
			hits += 1
			d.harm(25.0, "đá núi lửa rơi trúng")
		return
	var k: float = b.t
	if k > 0.45 and not b.cry:
		b.cry = true
		Sound.at("fire_fly", b.to)
	var at: Vector3 = b.from.lerp(b.to, k)
	node.visible = true
	node.global_transform = Transform3D(Basis(Vector3(0.5, 0.7, 0.5).normalized(), k * 14.0).scaled(Vector3.ONE * b.size), at + at.normalized() * sin(k * PI) * 38.0)
	if rng.randf() < delta * 30.0:
		_smoke.emit(node.global_position, Vector3.ZERO, b.size * 0.9, 0.9)
	mark.visible = true
	mark.material_override.albedo_color = Color(2.2, 0.25, 0.08, smoothstep(0.0, 0.3, k) * (0.55 + 0.35 * sin(time * lerpf(8.0, 26.0, k))))
