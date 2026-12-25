class_name SleepingDragon
extends Secret
## Hành tinh Lửa: con rồng ngủ cuộn tròn. Nó ngáy thì bước, nó nín thở thì đứng im; lấy đủ ba chiếc vảy.
## Lấy xong hoặc làm ồn quá thì nó tỉnh, phải chạy ra xa giữa những cầu lửa.

const FLY := 0.75       ## cầu lửa bay bao nhiêu giây
const FREE := 47.0      ## chạy xa tổ chừng này mét là thoát
const SPOTS: Array[Vector2] = [Vector2(318.0, 11.4), Vector2(25.0, 12.9), Vector2(350.0, 2.4)]  ## [góc độ, cách tâm]: ở chóp đuôi, sát mũi, giữa vòng cuộn
const NECK := Vector3(1.6, 1.6, -6.2)   ## chỗ cổ mọc ra
const REST := Vector3(6.9, 0.9, -5.0)   ## chỗ đặt đầu khi ngủ

var phase := 0          ## 0 đang ngủ, 1 đuổi theo, 2 xong
var snore := true
var scales: Array[Dictionary] = []   ## {node, at, got}

var _t := 0.0
var _long := 4.0
var _neck := Limb.new()
var _head := Node3D.new()
var _jaw := Node3D.new()
var _eyes: ShaderMaterial
var _chest: MeshInstance3D
var _smoke := Puffs.new()
var _fire := Puffs.new()
var _glow: OmniLight3D
var _up := 0.0          ## 0 ngủ, 1 ngẩng cao đầu
var _air := 0.0
var _told := false
var _puff := 0.0        ## bao lâu nữa ngáy tiếng kế tiếp


func pips() -> int:
	return SPOTS.size()


func holds(pos: Vector3) -> bool:
	return pos.normalized().distance_to(center) * ball() < (FREE if phase == 1 else info.wide) and high(pos) < 40.0


func make() -> void:
	var lp := LowPoly.new(91)
	lp.grad = 0.22
	# Thân cuộn từ vai (góc -75 độ) vòng ra sau tới chóp đuôi.
	for i in 46:
		var t := i / 45.0
		var a := deg_to_rad(-75.0 - 238.0 * t)
		var fat := lerpf(1.5, 2.15, smoothstep(0.0, 0.22, t)) * (1.0 - smoothstep(0.35, 1.05, t) * 0.88)
		var at := Vector3(cos(a), 0, sin(a)) * lerpf(6.6, 8.4, t * t) + Vector3(0, fat * 0.9, 0)
		lp.blob(at, Vector3(fat, fat * 1.25, fat) * 1.08, "6a2026" if i % 2 == 0 else "7a2a28", 0.04, 9, 6)
		if i % 2 == 0 and t < 0.94:
			lp.cone(at + Vector3(0, fat * 1.15, 0), fat * 0.30, 0.02, fat * 0.75, 5, "3a1a1c")
	lp.cone(Vector3(cos(deg_to_rad(-318.0)), 0.0, sin(deg_to_rad(-318.0))) * 8.7 + Vector3(0, 0.15, 0), 0.8, 0.05, 1.3, 4, "3a1a1c")
	# Chân trước gập dưới ngực.
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(3.0 + s * 1.6, 1.4, -6.4), Vector3(4.2 + s * 1.7, 0.5, -7.6), Vector3(5.4 + s * 1.2, 0.3, -7.4)], 0.62, 0.34, 7, "58191f")
	solid(lp, frame())
	# Cánh gập phủ trên lưng.
	var wing := LowPoly.new(92)
	wing.grad = 0.25
	for s: float in [-1.0, 1.0]:
		var root := Vector3(-1.8, 4.6, -6.0 + s * 1.2)
		var elbow := root + Vector3(-3.6, 2.2 + s * 0.4, s * 2.6)
		wing.tube([root, elbow], 0.32, 0.20, 6, "5a1a1c")
		var last := elbow
		for i in 4:
			var tip := root + Vector3(-5.2 - i * 0.6, -0.2 + 0.2 * i, s * 3.6 + 1.6 * i)
			wing.tube([elbow, tip], 0.14, 0.05, 4, "5a1a1c")
			for y: float in [0.03, -0.03]:
				wing.tri(root + Vector3(0, y, 0), last + Vector3(0, y, 0), tip + Vector3(0, y, 0), Color("c4562f").srgb_to_linear(), root - Vector3(0, y * 900.0, 0))
			last = tip
	_chest = _mesh(wing, self)
	_chest.transform = frame()
	add_child(_neck)
	_neck.setup(14, 1.15, 0.80, "6a2026")
	_build_head()
	# Tổ: vòng đá nứt lửa, vàng và xương.
	var nest := LowPoly.new(93)
	nest.grad = 0.18
	for i in 26:
		var a := TAU * i / 26.0
		if absf(wrapf(a - 0.0, -PI, PI)) < 0.35 or absf(wrapf(a - PI, -PI, PI)) < 0.25 or absf(wrapf(a + 1.9, -PI, PI)) < 0.25:
			continue
		nest.blob(Vector3(cos(a) * 17.5, 0.4, sin(a) * 17.5), Vector3(1.9, nest.rng.randf_range(0.6, 1.5), 1.6), "2f2529", 0.2, 7, 5)
	for i in 9:
		var a := i * 2.4
		nest.blob(Vector3(cos(a), 0, sin(a)) * (12.5 + i % 3) + Vector3(0, 0.2, 0), Vector3(1.0, 0.8, 1.0) * nest.rng.randf_range(0.7, 1.3), "3a2c30", 0.2, 6, 4)
	solid(nest, frame())
	var gold := LowPoly.new(94)
	for i in 60:
		var a := gold.rng.randf() * TAU
		var r := 3.6 * sqrt(gold.rng.randf())
		gold.cone(Vector3(cos(a) * r, 0.05 + (3.6 - r) * 0.16, sin(a) * r), 0.24, 0.24, 0.07, 7, "ffcf5a")
	gold.blob(Vector3(0, 0.0, 0), Vector3(3.8, 0.55, 3.8), "d9a53a", 0.05, 12, 4)
	glowing(gold, frame(), Color("ffe6a0"), 0.18)
	for i in SPOTS.size():
		var piece := LowPoly.new(i + 95)
		piece.cone(Vector3(0, 0, 0), 0.0, 0.42, 0.75, 6, "ffffff")
		piece.cone(Vector3(0, 0.75, 0), 0.42, 0.0, 0.45, 6, "ffffff")
		var at := at_deg(SPOTS[i], 0.75 if i < 2 else 1.1)
		var node := glowing(piece, upright(at), Color("ff7a3a"), 1.8)
		lamp(Vector3(0, 0.8, 0), Color("ff9a4a"), 1.5, 6.0, node)
		scales.append({node = node, at = at, got = false})
	add_child(_smoke)
	_smoke.setup(60, Color(0.55, 0.50, 0.52, 0.6))
	add_child(_fire)
	_fire.setup(140, Color("ff8a3a"), 1.6)
	_mark.quiet = true
	cry = "fire_fly"
	crash = "fire_hit"
	var ball_lp := LowPoly.new(98)
	ball_lp.glow = 0.95
	ball_lp.blob(Vector3.ZERO, Vector3.ONE * 0.85, "ffb04a", 0.15, 8, 6)
	_shot.mesh = ball_lp.mesh(AnimalForms.material())
	_glow = lamp(frame() * Vector3(0, 5.0, 0), Color("ff8a4a"), 1.2, 20.0)
	if done():
		_end_quiet()


func _build_head() -> void:
	var lp := LowPoly.new(96)
	lp.grad = 0.2
	lp.blob(Vector3(0, 0.25, 0.1), Vector3(1.0, 0.85, 1.25), "7a2a28", 0.04, 9, 6)
	lp.blob(Vector3(0, 0.15, -1.45), Vector3(0.68, 0.45, 1.05), "6a2026", 0.04, 8, 5)
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.55, 0.8, 0.6), Vector3(s * 0.95, 1.4, 1.5), Vector3(s * 0.8, 1.7, 2.4)], 0.24, 0.04, 6, "3a1a1c")
		lp.blob(Vector3(s * 0.32, 0.45, -2.25), Vector3(0.17, 0.13, 0.17), "2a1214", 0.0, 6, 4)
		lp.tube([Vector3(s * 0.45, 0.78, -0.9), Vector3(s * 0.85, 0.72, -0.2)], 0.18, 0.22, 5, "58191f")
	_mesh(lp, _head)
	var jaw := LowPoly.new(97)
	jaw.blob(Vector3(0, -0.12, -1.25), Vector3(0.58, 0.22, 1.05), "58191f", 0.04, 8, 4)
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, -1.5, -2.0]:
			jaw.cone(Vector3(s * 0.38, 0.0, z), 0.08, 0.0, 0.24, 4, "f3e6d0")
	_mesh(jaw, _jaw)
	_jaw.position = Vector3(0, -0.15, 0)
	_head.add_child(_jaw)
	var eye := LowPoly.new(99)
	for s: float in [-1.0, 1.0]:
		eye.blob(Vector3(s * 0.74, 0.55, -0.62), Vector3(0.16, 0.20, 0.22), "ffffff", 0.0, 7, 5)
	_eyes = glowing(eye, Transform3D(), Color("3a1a1c"), 0.0, _head).material_override
	add_child(_head)


func restart() -> void:
	phase = 0
	_reset_nest()


func _reset_nest() -> void:
	lit = 0
	meter = 0.0
	_t = 0.0
	snore = true
	hush()
	for s in scales:
		s.got = false
		s.node.visible = true


func _end_quiet() -> void:
	phase = 2
	meter = -1.0
	for s in scales:
		s.node.visible = false


func tick(delta: float) -> void:
	match phase:
		0: _sneak(delta)
		1: _flee(delta)
		_: active = false
	_breathe(delta)


func locked() -> bool:
	return active


func _sneak(delta: float) -> void:
	active = inside
	meter_name = "Tỉnh giấc"
	if not inside:
		if lit > 0 or meter > 0.0:
			_reset_nest()
		_told = false
		return
	meter = maxf(meter, 0.0)
	p.no_fly = true
	if not _told:
		_told = true
		if high(p.global_position) > 6.0:
			meter = 2.0  # rơi từ trên trời xuống ngay cạnh nó
		say("RỒNG NGỦ", "Lấy ba chiếc vảy sáng. Nó ngáy thì đi khẽ, nó nín thở thì đứng im", 6.0)
	_t += delta
	if _t > _long:
		_t = 0.0
		snore = not snore
		_puff = 0.0
		if not snore:
			Sound.at("gasp", _head.global_position)
		_long = rng.randf_range(3.4, 5.2) if snore else rng.randf_range(1.8, 2.8) / ease_time()
	_puff -= delta
	if snore and _puff <= 0.0:
		_puff = 1.9
		Sound.at("snore", _head.global_position)
	var soon := snore and _long - _t < 0.7 * ease_time()
	alarm = "Sắp nín thở…" if soon else "Khò… khò…" if snore else "NÓ NÍN THỞ, ĐỨNG IM!"
	var up := p.up_direction
	var pace := (p.velocity - up * p.velocity.dot(up)).length()
	var landed_hard := p.is_on_floor() and _air > 0.25
	_air = 0.0 if p.is_on_floor() else _air + delta
	var noise := 0.0
	if snore or _t < 0.25:
		noise = 0.32 if pace > 7.6 else -0.035
	elif pace > 0.7:
		noise = 0.75 if pace < 7.6 else 1.6
	if meter < 0.6 and meter + noise * delta / ease_time() >= 0.6:
		Sound.play("noise_low")
	meter = clampf(meter + noise * delta / ease_time() + (0.16 if landed_hard else 0.0), 0.0, 1.0)
	for i in scales.size():
		var s := scales[i]
		s.node.rotate_object_local(Vector3.UP, delta * 1.5)
		if not s.got and by(s.at, 2.1):
			s.got = true
			Sound.play("scale")
			s.node.visible = false
			lit += 1
			p.say("Vảy rồng %d / 3" % lit)
	if lit == scales.size() or meter >= 1.0:
		phase = 1
		meter = -1.0
		_shake = 1.4
		_shell_wait = 1.6
		Sound.play("danger")
		Sound.at("dragon", _head.global_position)
		say("NÓ TỈNH RỒI!", "Chạy ra khỏi tổ thật xa, tránh những cầu lửa" if lit == scales.size() else "Ồn quá! Bỏ của chạy lấy người, khi nó ngủ lại thì thử tiếp", 5.0)


func _flee(delta: float) -> void:
	active = true
	p.no_fly = inside
	var gone := polar(p.global_position).y
	alarm = "Chạy xa thêm %d m" % maxi(ceili(FREE - gone), 0)
	bombard(delta, 1.15, 2.5)
	if inside:
		game.hud.threat.feel(1 if _shell.is_empty() else 2)
	if game.vitals.dead:
		phase = 0
		active = false
		_reset_nest()
	elif gone >= FREE - 0.5:
		active = false
		if lit == scales.size():
			_end_quiet()
			finish()
		else:
			phase = 0
			_reset_nest()
			Sound.play("relief")
			say("Thoát rồi!", "Con rồng càu nhàu rồi lại cuộn mình ngủ tiếp", 4.0)


## Nhịp thở, cái đầu, khói mũi và ánh lửa.
func _breathe(delta: float) -> void:
	_up = move_toward(_up, 1.0 if phase == 1 else 0.0, delta / (0.9 if phase == 1 else 2.5))
	var calm := phase != 0 or snore
	var beat := sin(time * 1.7) if calm else 0.0
	_chest.scale = Vector3.ONE * (1.0 + 0.012 * beat)
	var f := frame()
	var root := f * NECK
	var k := smoothstep(0.0, 1.0, _up)
	var low := f * (REST + Vector3(0, 0.12 * beat, 0))
	var to := p.global_position - root
	var flat := (to - center * to.dot(center)).normalized()
	var tall := root + center * (7.6 + 0.3 * sin(time * 3.0)) + flat * 3.4
	var at := low.lerp(tall, k)
	_neck.bend(root, root + (f.basis * Vector3(2.2, 0.6, -1.4)).lerp(center * 5.0 - flat * 1.5, k), at - (f.basis * Vector3(1.6, -0.3, 0.6)).lerp(flat * 3.0, k), at, center)
	var aim := (f.basis * Vector3(1.0, 0.0, 0.55)).normalized().lerp((p.global_position + p.up_direction - at).normalized(), k).normalized()
	_head.global_transform = Transform3D(Basis.looking_at(aim, center), at)
	_jaw.rotation.x = -0.55 * k * (0.6 + 0.4 * sin(time * 11.0))
	_eyes.set_shader_parameter("glow_color", Color("ffcf3a"))
	_eyes.set_shader_parameter("tint", Color("3a1a1c").lerp(Color("ffcf3a"), k))
	_eyes.set_shader_parameter("glow_energy", 3.0 * k)
	_glow.light_energy = 1.2 + 1.6 * k
	var nose := _head.global_transform * Vector3(0, 0.6, -2.5)
	if phase != 1 and calm and beat > 0.2 and rng.randf() < delta * 16.0:
		_smoke.emit(nose, center * rng.randf_range(0.8, 1.8) + aim * 1.2, rng.randf_range(0.35, 0.7), 1.8)
	_smoke.step(delta, lerpf(0.35, 1.0, game.sky.day))
	_fire.step(delta, 1.0)


## Lửa gom lại trong miệng rồng, to dần, rồi bay tới chỗ người chơi vừa đứng.
func fall_look(_k: float, up: Vector3) -> void:
	var fly := clampf((_shell.t - _shell.warn + FLY) / FLY, 0.0, 1.0)
	var from := _head.global_transform * Vector3(0, 0, -2.6)
	_shot.visible = true
	_shot.scale = Vector3.ONE * lerpf(0.25, 1.0, clampf(_shell.t / (_shell.warn - FLY), 0.0, 1.0))
	_shot.global_position = from.lerp(_mark.center, fly) + up * sin(fly * PI) * 5.0
	_fire.emit(_shot.global_position, Vector3.ZERO, 0.7, 0.45)


func landed(was_hit: bool, out: Vector3) -> void:
	_shot.visible = false
	_flash.light_color = Color("ff9a4a")
	_flash.light_energy = 7.0
	_shake = maxf(_shake, 0.4)
	for i in 18:
		_fire.emit(_mark.center + p.up_direction * 0.4, TerrainShape.random_dir(rng) * 5.0 + p.up_direction * 3.0, rng.randf_range(0.5, 1.1), 0.7)
	if was_hit:
		harm(18.0, "bị rồng thiêu", out * 3.0 + p.up_direction * 3.0)
