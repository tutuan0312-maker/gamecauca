class_name Kraken
extends Secret
## Hành tinh Nước: câu được cá trên lưng cả ba con rùa thì giông nổi lên, Kraken trồi lên cạnh con rùa đang đứng.
## Ba chặng: né xúc tu quật xuống, gỡ bốn xúc tu đang siết mai rùa, rồi giằng co 25 giây.

const SLAMS := 7
const GRABS := 4
const PULLS := 5       ## bấm F mấy lần thì gỡ được một xúc tu
const TUG := 25.0
const FOE := {id = "kraken", name = "Kraken", planet = "nuoc", level = 3, size = Vector2(900, 1500)}

var phase := 0         ## 0 chờ, 1 né, 2 cứu rùa, 3 giằng co, 4 lặn đi
var back := -1         ## đang ở trên lưng con rùa thứ mấy
var grabs: Array[Dictionary] = []   ## {a, pulls, free}: xúc tu siết mai rùa

var _limbs: Array[Limb] = []
var _tips: Array[Vector3] = []
var _head := Node3D.new()
var _eyes: ShaderMaterial
var _side := 0.0       ## góc trên mai rùa mà cái đầu trồi lên
var _rise := 0.0
var _wait := -1.0      ## cá vừa câu xong, đợi chừng này giây rồi Kraken mới lên
var _pick := -1
var _rain := WeatherFx.new()
var _spray := Puffs.new()
var _away := 0.0
var _slammed := Vector3.ZERO


func pips() -> int:
	return SLAMS if phase == 1 else GRABS if phase == 2 else 0


func make() -> void:
	center = planet.shape.turtles[1].dir
	gate = planet.shape.turtles[1].ahead
	level = 0.0
	_mark.quiet = true
	var lp := LowPoly.new(81)
	lp.grad = 0.22
	lp.blob(Vector3(0, 8.5, 2.5), Vector3(6.6, 9.5, 7.2), "6a2f63", 0.06, 13, 9)
	lp.blob(Vector3(0, 15.5, 5.5), Vector3(4.2, 5.0, 5.2), "7a3a70", 0.08, 11, 7)
	lp.blob(Vector3(0, 2.2, -1.0), Vector3(7.2, 4.4, 6.4), "54244f", 0.06, 12, 6)
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 3.9, 8.6, -3.2), Vector3(1.9, 1.7, 1.8), "8a4680", 0.03, 9, 6)
		lp.tube([Vector3(s * 1.6, 10.6, -4.8), Vector3(s * 4.0, 10.7, -4.9), Vector3(s * 5.6, 9.4, -3.8)], 0.55, 0.35, 6, "54244f")
	for i in 16:
		var a := i * 2.4
		lp.blob(Vector3(cos(a) * 5.6, 5.0 + i * 0.75, 2.5 + sin(a) * 6.0), Vector3.ONE * lp.rng.randf_range(0.5, 1.0), "a35c92", 0.1, 6, 4)
	_mesh(lp, _head)
	var eye := LowPoly.new(82)
	for s: float in [-1.0, 1.0]:
		eye.blob(Vector3(s * 4.1, 8.7, -4.5), Vector3(1.15, 1.05, 0.7), "ffffff", 0.0, 10, 7)
	_eyes = glowing(eye, Transform3D(), Color("ffd23a"), 2.0, _head).material_override
	var slit := LowPoly.new(83)
	for s: float in [-1.0, 1.0]:
		slit.blob(Vector3(s * 4.15, 8.7, -5.1), Vector3(0.85, 0.20, 0.25), "0a0610", 0.0, 8, 5)
	_mesh(slit, _head)
	_head.visible = false
	add_child(_head)
	for i in GRABS + 3:
		var limb := Limb.new()
		add_child(limb)
		limb.setup(18, 1.35, 0.20, "7a3a70", "d9a3c4")
		_limbs.append(limb)
		_tips.append(Vector3.ZERO)
	for i in GRABS:
		grabs.append({a = 0.0, pulls = 0, free = 0.0})
	add_child(_rain)
	_rain.setup(1600, Color(0.75, 0.88, 1.0, 0.5), 20.0, 0.9, 0.018, false)
	add_child(_spray)
	_spray.setup(110, Color(0.86, 0.95, 1.0, 0.7))


func wake(p_game: SolarSystem) -> void:
	super(p_game)
	p.fishing.caught.connect(_on_caught)
	p.fishing.duel_over.connect(_on_duel)
	_aim_at_next()


func restart() -> void:
	_calm_down()
	memo().turtles = {"0": true, "1": true, "2": true}


## Điểm trên mai rùa: góc a, k = 1 là mép mai. down: thấp hơn mặt biển chừng này mét (chỉ dùng ngoài mép).
func rim(a: float, k: float, down := INF) -> Vector3:
	var t := planet.shape.turtles[maxi(back, 0)]
	var d: Vector3 = (t.dir + (t.side * cos(a) * TerrainShape.SHELL.x + t.ahead * sin(a) * TerrainShape.SHELL.y) * k / planet.radius).normalized()
	return d * (planet.floor_radius(d) if down == INF else planet.radius - down)


## Góc trên mai rùa của một điểm.
func angle_of(pos: Vector3) -> float:
	var t := planet.shape.turtles[maxi(back, 0)]
	var d := pos.normalized()
	return atan2(d.dot(t.ahead) / TerrainShape.SHELL.y, d.dot(t.side) / TerrainShape.SHELL.x)


func turtle_at(pos: Vector3) -> int:
	if planet.shape.on_turtle(pos.normalized()) == Vector2.INF:
		return -1
	for i in 3:
		if pos.normalized().dot(planet.shape.turtles[i].dir) > 0.975:
			return i
	return -1


func _fished() -> Dictionary:
	return memo().get_or_add("turtles", {})


## Chấm tím trên bản đồ chỉ con rùa chưa câu gần người chơi nhất.
func _aim_at_next() -> void:
	var best := -2.0
	for i in 3:
		var d: Vector3 = planet.shape.turtles[i].dir
		if not _fished().has(str(i)) and d.dot(p.global_position.normalized()) > best:
			best = d.dot(p.global_position.normalized())
			center = d


func _on_caught(_fish: Dictionary, _size: float, _result: Dictionary) -> void:
	var i := turtle_at(p.global_position)
	if game.planet != planet or phase != 0 or i < 0:
		return
	var fresh := not _fished().has(str(i))
	_fished()[str(i)] = true
	Progress.save_game()
	if _fished().size() == 3:
		_wait = 3.5
		_pick = i
	elif fresh:
		_aim_at_next()
		say("Con rùa già mở một mắt", "Nó nhìn bạn, rồi nhìn xuống đáy biển thật lâu. Hai con kia cũng đang đợi" if _fished().size() == 1 else "Nước biển sẫm lại. Còn một con rùa nữa", 6.0)


func _begin(i: int) -> void:
	back = i
	var t := planet.shape.turtles[i]
	center = t.dir
	gate = t.ahead
	phase = 1
	active = true
	lit = 0
	meter = -1.0
	_away = 0.0
	_shell_wait = 4.0
	cry = "swing"
	crash = "tentacle"
	Sound.play("danger")
	Sound.at("kraken", center * planet.radius)
	_side = angle_of(p.global_position + p.look_direction() * 20.0)
	for k in GRABS:
		grabs[k] = {a = _side + PI * 0.25 + TAU * k / GRABS, pulls = 0, free = 0.0}
	for k in _limbs.size():
		_tips[k] = rim(_side, 1.5, 6.0)
	p.fishing.cancel()
	_shake = 1.4
	say("KRAKEN", "Kẻ dưới đáy đã lên đòi phần của nó. Xúc tu nào vươn cao trên đầu bạn thì sắp quật xuống", 6.0)


func locked() -> bool:
	return active


func _calm_down() -> void:
	phase = 0
	active = false
	meter = -1.0
	_wait = -1.0
	_shell = {}
	_mark.visible = false
	p.fishing.cancel()


func tick(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_begin(_pick)
	if active:
		p.no_fly = inside
		_guard(delta)
	match phase:
		1:
			alarm = "Né xúc tu"
			bombard(delta, 2.3, 2.7)
			if lit >= SLAMS and _shell.is_empty():
				phase = 2
				lit = 0
				meter = 1.0
				meter_name = "Sức rùa"
				_shake = 1.0
				Sound.play("kraken", 0.0, 1.1)
				say("Nó đang siết con rùa!", "Chạy tới từng xúc tu quấn trên mai và bấm F liên tục để gỡ ra", 6.0)
		2: _save_turtle(delta)
		3: _tug(delta)
	if phase in [1, 2] and inside:
		game.hud.threat.feel(1 if _shell.is_empty() else 2)
	_move(delta)


## Rơi xuống biển, bỏ đi hoặc gục giữa chừng.
func _guard(delta: float) -> void:
	if inside and p.altitude < 0.4 and p.stun <= 0.0 and phase < 3:
		p.put(rim(angle_of(p.global_position), 0.72) + p.up_direction * 0.5)
		harm(10.0, "bị Kraken dìm")
		p.say("Sóng đánh bạn trở lại lưng rùa")
	_away = 0.0 if inside else _away + delta
	if _away > 5.0 or game.vitals.dead:
		_fished().erase(str(back))
		_calm_down()
		say("Kraken lặn xuống", "Câu lại trên lưng con rùa này nếu muốn gọi nó lên", 5.0)


func _save_turtle(delta: float) -> void:
	var left := grabs.filter(func(g: Dictionary) -> bool: return g.free <= 0.0)
	lit = GRABS - left.size()
	alarm = "Gỡ xúc tu khỏi mai rùa"
	meter -= delta * (0.4 + 0.2 * left.size()) / (75.0 * ease_time())
	bombard(delta, 3.6, 2.6)
	_pick = -1
	for i in GRABS:
		if grabs[i].free <= 0.0 and by(rim(grabs[i].a, 0.74), 3.6):
			_pick = i
			prompt = "F: gỡ xúc tu"
	game.events.fx.progress(float(grabs[_pick].pulls) / PULLS if _pick >= 0 else -1.0)
	if left.is_empty():
		phase = 3
		meter = -1.0
		_wait = -1.0
		_rest = 3.0
		_shell = {}
		_mark.visible = false
		game.events.fx.progress(-1.0)
		say("Kraken ngoạm lấy dây câu!", "Đứng vững trên mai rùa. Hai mươi lăm giây nữa là nó kiệt sức", 5.0)
	elif meter <= 0.0:
		_away = 99.0
		game.events.fx.progress(-1.0)


var _rest := 0.0


func _tug(delta: float) -> void:
	alarm = "Giữ chặt cần câu"
	if p.fishing.duel > 0.0:
		return
	_rest -= delta
	if _rest <= 0.0 and inside and p.is_on_floor() and p.stun <= 0.0:
		_side = angle_of(p.global_position)
		p.fishing.start_duel(FOE, rim(_side, 1.45, 0.0), TUG)


func use() -> void:
	if phase != 2 or _pick < 0:
		return
	grabs[_pick].pulls += 1
	Sound.play("pull", 0.0, 0.85 + 0.08 * grabs[_pick].pulls)
	_shake = maxf(_shake, 0.25)
	if grabs[_pick].pulls >= PULLS:
		grabs[_pick].free = 0.01
		Sound.at("tentacle_off", rim(grabs[_pick].a, 0.9))
		p.say("Con rùa thở ra một hơi dài")


func _on_duel(won: bool) -> void:
	if phase != 3:
		return
	if won:
		phase = 4
		memo().turtles = {}
		_shake = 1.2
		Sound.play("kraken", 0.0, 0.75)
		Sound.play("splash_big", 5.0, 0.6)
		finish()
	else:
		_rest = 4.0
		Sound.play("snap_line")
		Sound.play("kraken", 0.0, 1.05)
		harm(15.0, "bị Kraken lôi")
		say("Nó giật tung dây câu!", "Đứng dậy, nó sắp ngoạm lần nữa", 3.5)


## Cái đầu và các xúc tu.
func _move(delta: float) -> void:
	_rise = move_toward(_rise, 1.0 if active else 0.0, delta / 3.5)
	var on := _rise > 0.0
	_head.visible = on
	for l in _limbs:
		l.visible = l.visible and on
	_rain.level = move_toward(_rain.level, 0.9 if active and inside else 0.0, delta * 0.6)
	_rain.way = (gate * 0.35 - p.up_direction).normalized()
	_rain.step(delta, lerpf(0.25, 0.9, game.sky.day))
	_spray.step(delta, lerpf(0.3, 1.0, game.sky.day))
	Sound.keep("rain_hard", _rain.level, 0.95, Vector3.INF, " kraken")
	Sound.keep("wind_hard", _rain.level * 0.7, 1.0, Vector3.INF, " kraken")
	if not on:
		return
	var at := rim(_side, 1.62, 17.0 * (1.0 - _rise) + 1.5 + 0.8 * sin(time * 1.3))
	if phase == 3 and p.fishing.state == Fishing.State.REEL:
		at += at.normalized().cross(center).normalized() * (p.fishing._swim.x * 0.9) + at.normalized() * sin(time * 9.0) * 0.4
	var up := at.normalized()
	var to := p.global_position - at
	var look := Basis.looking_at((to - up * to.dot(up)).normalized(), up)
	_head.global_transform = Transform3D(look if not _head.visible or _head.position == Vector3.ZERO else _head.global_basis.orthonormalized().slerp(look, minf(delta * 3.0, 1.0)), at)
	_eyes.set_shader_parameter("glow_energy", 2.0 + 1.2 * sin(time * 5.0))
	if active and rng.randf() < delta * 14.0:
		var d := TerrainShape.random_dir(rng)
		_spray.emit((at + (d - up * d.dot(up)).normalized() * 7.5).normalized() * planet.radius, up * rng.randf_range(2.0, 5.0), rng.randf_range(0.8, 1.8), 1.2)
	# Xúc tu quật: vươn cao trên đầu người chơi, run lên rồi nện xuống, xem fall_look().
	if _shell.is_empty():
		var root := rim(_beside_face(angle_of(_slammed) if _slammed != Vector3.ZERO else _side + 0.8), 1.42, 4.0)
		_reach(0, root, root + root.normalized() * (15.0 + 2.0 * sin(time * 1.7)) * _rise, delta * 2.2)
	for i in GRABS:
		var g := grabs[i]
		var root := rim(g.a, 1.45, 4.0)
		if g.free > 0.0:
			g.free += delta
			_reach(i + 1, root, root + root.normalized() * (14.0 - 9.0 * g.free), delta * 3.0)
		elif phase == 2:
			_reach(i + 1, root, rim(g.a, 0.74) + center * 0.3, delta * 3.0)
		else:
			_reach(i + 1, root, root + root.normalized() * (3.0 + 7.0 * sin(time * 0.8 + i * 1.9)) * _rise, delta * 2.0)
	for i in 2:
		var root := rim(_side + (0.42 if i == 0 else -0.42), 1.5, 4.0)
		_reach(GRABS + 1 + i, root, root + root.normalized() * (12.0 + 3.0 * sin(time * 1.4 + i * 2.0)) * _rise + root.normalized().cross(center) * 5.0 * sin(time * 0.9 + i), delta * 3.0)


## Xúc tu quật mọc ở một bên, không che mặt Kraken.
func _beside_face(a: float) -> float:
	var off := wrapf(a - _side, -PI, PI)
	return _side + (off if absf(off) > 0.8 else 0.8 if off >= 0.0 else -0.8)


func _reach(i: int, root: Vector3, tip: Vector3, speed: float) -> void:
	_tips[i] = _tips[i].lerp(tip, minf(speed, 1.0))
	_bend(i, root, _tips[i])


func _bend(i: int, root: Vector3, tip: Vector3) -> void:
	var up := root.normalized()
	var high := maxf((tip - root).dot(up), 0.0)
	var out := root - center * root.dot(center)
	_limbs[i].bend(root - up * 3.0, root + up * (high * 0.7 + 6.0), tip + up * 5.0 + out.normalized() * 3.0, tip, -out.normalized())


func fall_look(k: float, up: Vector3) -> void:
	_slammed = _mark.center
	var root := rim(_beside_face(angle_of(_mark.center)), 1.42, 4.0)
	var tip := _mark.center + up * lerpf(10.0, 0.4, k * k)
	if k <= 0.0:
		# Lấy đà: đầu xúc tu treo ngay trên chỗ sắp đánh, run mạnh dần và nhỏ nước xuống đó.
		var ready: float = _shell.t / _shell.warn if not _shell.is_empty() else 0.0
		tip += (gate * sin(time * 31.0) + gate.cross(up) * cos(time * 27.0)) * 0.7 * ready + up * 3.0 * ready
		if rng.randf() < 0.5:
			_spray.emit(_tips[0], -up * 7.0 + TerrainShape.random_dir(rng), 0.45, 1.1)
	_tips[0] = _tips[0].lerp(tip, 0.12 if k <= 0.0 else 0.5)
	_bend(0, root, _tips[0] if k < 0.9 else tip)


func landed(was_hit: bool, out: Vector3) -> void:
	_shake = maxf(_shake, 0.8)
	if phase == 1:
		lit = mini(lit + 1, SLAMS)
	for i in 18:
		_spray.emit(_mark.center + p.up_direction * 0.3, TerrainShape.random_dir(rng) * 6.0 + p.up_direction * 4.0, rng.randf_range(0.5, 1.2), 0.9)
	if was_hit:
		harm(18.0, "bị xúc tu Kraken quật", out * 7.0 + p.up_direction * 3.0)


func weather(sky: SkyController) -> void:
	if active:
		sky.gloom = 0.9
		sky.cover = 0.85
		sky.mist = 0.006
		sky.mist_color = Color("4a5a6a")
