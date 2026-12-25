class_name AntlionValley
extends HardZone
## Hành tinh Cát: thung lũng của sâu cát, đầy phễu kiến sư tử. Chạy nhảy trên cát làm thanh tiếng động đầy lên;
## đầy thì sâu cát phóng lên dưới chân. Đứng trên phiến đá thì nó không nghe thấy.
## Ngoài thung lũng, chạy lâu trên cát trống cũng gọi được nó.

const PIT := 4.4    ## bán kính phễu
const PITS: Array[Vector2] = [Vector2(38, 14), Vector2(85, 25), Vector2(140, 9), Vector2(150, 26), Vector2(205, 20), Vector2(258, 9), Vector2(270, 25), Vector2(345, 21), Vector2(320, 14)]
const LAMPS: Array[Vector2] = [Vector2(120, 20), Vector2(240, 22), Vector2(10, 12)]
const SLABS: Array[Vector2] = [Vector2(25, 27), Vector2(60, 20), Vector2(90, 12), Vector2(165, 15), Vector2(185, 26), Vector2(222, 12), Vector2(290, 15), Vector2(315, 24)]
const BITE := 14.0
const STONES := 24        ## số phiến đá rải thêm giữa các phễu
const LISTEN := 11.0      ## cứ chừng này giây thì sâu cát nghe ngóng một lần
const HUSH := 3.4         ## và nghe trong chừng này giây
const HURT := 45.0

var worm := Sandworm.new()
var noise := 0.0
var open_noise := 0.0     ## tiếng động khi chạy ngoài sa mạc

var _ear := 0.0
var _jaws: Array[Node3D] = []
var _snap: Array[float] = []
var _show := 12.0         ## bao lâu nữa sâu cát tự trồi lên ở xa
var _open_rest := 25.0
var _air := 0.0           ## đang ở trên không bao lâu


func make() -> void:
	set_entry(spot(0.0, 37.5))
	for a in LAMPS:
		_slab(at_deg(a), 2.7)
		add_lamp(at_deg(a) + at_deg(a).normalized() * 0.62)
	for a in SLABS:
		_slab(at_deg(a), rng.randf_range(1.9, 2.4))
	_slab(spot(0.0, 0.0), 3.4)
	_scatter()
	add_chest(spot(0.0, 0.0) + center * 0.62)
	for d in planet.shape.pits:
		_jaws.append(_pincers(d * planet.floor_radius(d)))
		_snap.append(0.0)
	worm.name = "Sandworm"
	add_child(worm)
	worm.build(planet)


## Rải thêm đá ở mọi chỗ trống, không lấn vào phễu và không dính vào phiến khác.
func _scatter() -> void:
	var taken: Array[Vector3] = [Vector3(0.0, 0.0, 3.4)]  # x, y: chỗ trên mặt phẳng khu, z: bán kính
	for a in PITS:
		taken.append(Vector3(cos(deg_to_rad(a.x)) * a.y, sin(deg_to_rad(a.x)) * a.y, PIT))
	for a in LAMPS + SLABS:
		taken.append(Vector3(cos(deg_to_rad(a.x)) * a.y, sin(deg_to_rad(a.x)) * a.y, 2.7))
	var left := STONES
	for i in 1500:
		var a := rng.randf() * TAU
		var far := 33.0 * sqrt(rng.randf())
		var one := Vector3(cos(a) * far, sin(a) * far, rng.randf_range(1.2, 2.2))
		if taken.all(func(o: Vector3) -> bool: return Vector2(o.x - one.x, o.y - one.y).length() > o.z + one.z + 0.9):
			taken.append(one)
			_slab(spot(a, far), one.z)
			left -= 1
			if left == 0:
				return


func _slab(at: Vector3, r: float) -> void:
	var lp := LowPoly.new(rng.randi())
	lp.grad = 0.15
	lp.cone(Vector3(0, -1.2, 0), r * 1.12, r, 1.82, 8, "a5603a", 0.07)
	solid(lp, upright(at, rng.randf() * TAU))


## Hai càng nhô lên giữa đáy phễu.
func _pincers(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.transform = upright(at, rng.randf() * TAU)
	add_child(root)
	for s: float in [-1.0, 1.0]:
		var lp := LowPoly.new(5)
		lp.tube([Vector3(0, -0.5, 0), Vector3(s * 0.42, 0.15, 0), Vector3(s * 0.55, 0.65, 0), Vector3(s * 0.30, 1.10, 0), Vector3(0, 1.25, 0)], 0.17, 0.02, 6, "5a3420")
		var jaw := _mesh(lp, root)
		jaw.position.x = s * 0.15
	return root


func dangerous() -> bool:
	return super() and p.fishing.state != Fishing.State.REEL


func on_sand() -> bool:
	return p.is_on_floor() and p.clearance < 0.35 and planet.shape.liquid_depth(p.global_position.normalized()) < 0.1


func tick(delta: float) -> void:
	_drag(delta)
	_listen(delta)


## Phễu cát kéo người vào giữa, tới đáy thì bị kẹp.
func _drag(delta: float) -> void:
	for i in _jaws.size():
		_snap[i] = maxf(_snap[i] - delta, 0.0)
		var open := 0.35 + 0.12 * sin(time * 2.0 + i * 1.7) if _snap[i] <= 0.0 else -0.30
		_jaws[i].get_child(0).rotation.z = lerpf(_jaws[i].get_child(0).rotation.z, open, minf(delta * 14.0, 1.0))
		_jaws[i].get_child(1).rotation.z = -_jaws[i].get_child(0).rotation.z
		if not dangerous():
			continue
		var to := _jaws[i].global_position - p.global_position
		to -= p.up_direction * to.dot(p.up_direction)
		var far := to.length()
		if far > PIT or high(p.global_position) > 2.2:
			continue
		p.push = to.normalized() * (25.0 if p.is_on_floor() else 5.0) / ease_time()
		if far < 1.3 and p.is_on_floor() and _snap[i] <= 0.0:
			_snap[i] = 1.2
			Sound.at("chomp", _jaws[i].global_position)
			harm(BITE, "kiến sư tử kẹp", -to.normalized() * 8.0 + p.up_direction * 7.5)


func _listen(delta: float) -> void:
	var up := p.up_direction
	var pace := (p.velocity - up * p.velocity.dot(up)).length()
	alarm = ""
	meter = noise if dangerous() else -1.0
	if dangerous():
		if _ear < LISTEN - 1.4 and _ear + delta >= LISTEN - 1.4:
			Sound.play("noise_low")
		_ear += delta
		var hush := _ear > LISTEN
		if _ear > LISTEN - 1.4 and _ear <= LISTEN:
			alarm = "Cát bắt đầu rung… leo lên đá hoặc đứng yên"
		elif hush:
			alarm = "Sâu cát đang nghe! Đứng yên"
			game.hud.threat.feel(1)
			_shake = maxf(_shake, 0.12)
		if _ear > LISTEN + HUSH:
			_ear = 0.0
		var sand := on_sand()
		var add := -0.10
		if sand and pace > 1.0:
			add = 0.55 if hush else 0.42 if p.sprinting() else 0.035
		elif sand:
			add = -0.16
		if sand and _air > 0.3:
			noise += 0.16  # vừa nhảy xuống cát
		_air = 0.0 if p.is_on_floor() else _air + delta
		noise = clampf(noise + add * delta / ease_time(), 0.0, 1.0)
		if noise >= 1.0 and sand and not worm.busy:
			noise = 0.0
			_ear = 0.0
			_call_worm()
			game.events.fx.say("SÂU CÁT!", "Cát đang sôi dưới chân. Chạy ngay", 2.5)
			worm.attack(p.global_position, Rules.now().warn)
	else:
		noise = 0.0
		_ear = 0.0


## Sâu cát sống ở khắp hành tinh: lúc thì tự trồi lên ở đằng xa, lúc thì đuổi theo người chạy mãi trên cát.
func roam(delta: float) -> void:
	_bite(worm.step(delta, lerpf(0.22, 1.0, game.sky.day)))
	if worm.warn >= 0.0 and not worm.spectacle:
		# Đất rung càng lúc càng mạnh quanh chỗ nó sắp trồi lên.
		game.hud.threat.feel(2)
		p.shake = maxf(p.shake, (0.12 + 0.35 * worm.warn / Rules.now().warn) * smoothstep(30.0, 8.0, p.global_position.distance_to(worm.zone.center)))
	if p.in_space() or inside or worm.busy:
		return
	_show -= delta
	if _show <= 0.0 and p.altitude < 45.0:
		_show = rng.randf_range(38.0, 65.0)
		_far_show()
	_open_rest = maxf(_open_rest - delta, 0.0)
	var up := p.up_direction
	var running := p.sprinting() and on_sand() and (p.velocity - up * p.velocity.dot(up)).length() > 6.0
	open_noise = clampf(open_noise + (delta / 9.0 if running else -delta / 6.0), 0.0, 1.0)
	if open_noise >= 1.0 and _open_rest <= 0.0 and planet.fauna.prey() and not p.fishing.busy() and not planet.shape.reserved(up, 0.0):
		open_noise = 0.0
		_open_rest = 70.0
		_call_worm()
		game.events.fx.say("SÂU CÁT!", "Tiếng chạy trên cát đã gọi nó tới. Chạy khỏi chỗ cát đang sôi, rồi đi bộ thôi", 5.0)
		worm.attack(p.global_position, Rules.now().warn + 0.4)


func _call_worm() -> void:
	Sound.play("danger")
	game.ears.threat = 8.0


func _bite(burst: bool) -> void:
	if not burst:
		return
	var near := p.global_position.distance_to(worm.zone.center)
	_shake = maxf(_shake, 1.1 * smoothstep(110.0, 10.0, near))
	p.shake = maxf(p.shake, _shake)
	if not worm.zone.covers(p.global_position, 6.0) or worm.spectacle:
		return
	_grace = 0.0
	harm(HURT, "bị sâu cát nuốt hụt", p._facing * 7.0 + p.up_direction * 15.0, 0.5)


## Chọn một chỗ cát trống trước mặt người chơi, cách 70-120 m.
func _far_show() -> void:
	var look := p.look_direction()
	var up := p.up_direction
	look = (look - up * look.dot(up)).normalized()
	for i in 24:
		var way := look.rotated(up, rng.randf_range(-0.6, 0.6))
		var d := (up + way * rng.randf_range(65.0, 115.0) / planet.radius).normalized()
		var h := planet.shape.height(d)
		if h > 0.8 and h < 9.0 and planet.shape.normal(d).dot(d) > 0.93 and not planet.shape.in_pool(d, 20.0) and not planet.shape.reserved(d, 10.0):
			worm.attack(d * planet.floor_radius(d), 1.6, true)
			return


func reset() -> void:
	super()
	noise = 0.0
