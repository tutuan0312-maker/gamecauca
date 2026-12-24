class_name Christmas
extends Secret
## Hành tinh Băng: ban đêm, thắp năm cây thông quanh cây lớn. Từng cơn gió thổi tắt cây sáng lâu nhất,
## đứng cạnh thì che được. Cả năm cùng sáng thì ông già Noel bay qua thả quà.

const RING := 17.0
const TREES := 5
const CHARGE := 0.9     ## đứng cạnh bao lâu thì cây sáng
const FLY := 11.0       ## xe trượt tuyết bay qua trong chừng này giây

var phase := 0          ## 0 chờ đêm, 1 đang thắp, 2 ông già Noel bay, 3 hộp quà chờ nhặt, 4 xong
var trees: Array[Dictionary] = []   ## {at, on, charge, since, lights, light}
var gift := Vector3.ZERO

var _big := {}
var _blow := 10.0
var _aimed := -1
var _sleigh := Node3D.new()
var _box := Node3D.new()
var _chute: MeshInstance3D
var _t := 0.0
var _snow := WeatherFx.new()
var _wind := Puffs.new()
var _told := false


func pips() -> int:
	return TREES


func dark() -> bool:
	return center.dot(planet.sun_dir) < -0.05


func make() -> void:
	_big = _tree(spot(0.0, 0.0), 15.0, 26)
	for i in TREES:
		trees.append(_tree(spot(TAU * i / TREES + 0.3, RING), 5.6, 14))
	var star := LowPoly.new(8)
	for i in 5:
		var a := TAU * i / 5.0
		star.tube([Vector3.ZERO, Vector3(sin(a), cos(a), 0) * 1.25], 0.42, 0.02, 5, "ffffff")
	_big.star = glowing(star, upright(center * (ball() + 15.6)), Color("ffe07a"), 0.0)
	gift = spot(0.9, 8.0)
	_build_sleigh()
	_build_gift()
	add_child(_snow)
	_snow.setup(1400, Color(1, 1, 1, 0.9), 2.2, 0.0, 0.035, true)
	add_child(_wind)
	_wind.setup(70, Color(0.92, 0.97, 1.0, 0.5))
	if done():
		phase = 4


## Cây thông với chùm đèn màu; đèn là mesh riêng để bật tắt.
func _tree(at: Vector3, tall: float, balls: int) -> Dictionary:
	var lp := LowPoly.new(rng.randi())
	lp.grad = 0.2
	var wide := tall * 0.30
	lp.cone(Vector3(0, -0.8, 0), tall * 0.055, tall * 0.04, tall * 0.25 + 0.8, 7, "6b4a35")
	for i in 5:
		var y := tall * (0.14 + 0.165 * i)
		var r := wide * (1.0 - 0.18 * i)
		lp.cone(Vector3(0, y, 0), r, r * 0.25, tall * 0.23, 9, "2f6b4a" if i % 2 == 0 else "387a54", 0.06)
		lp.cone(Vector3(0, y + tall * 0.10, 0), r * 0.62, r * 0.22, tall * 0.135, 9, "eef6fb")
	solid(lp, upright(at, rng.randf() * TAU))
	var root := Node3D.new()
	root.transform = upright(at, rng.randf() * TAU)
	add_child(root)
	var lights := LowPoly.new(6)
	lights.glow = 0.92
	for i in balls:
		var k := (i + 0.5) / balls
		var a := i * 2.4
		var r := wide * (1.0 - 0.80 * k) * 0.92
		lights.blob(Vector3(cos(a) * r, tall * (0.17 + 0.72 * k), sin(a) * r), Vector3.ONE * tall * 0.016 + Vector3.ONE * 0.05, ["ff4a4a", "ffd24a", "4ac8ff", "6aff8a", "ff8ae0"][i % 5], 0.0, 6, 4)
	var mi := _mesh(lights, root)
	mi.visible = false
	var light := lamp(Vector3(0, tall * 0.45, 0), Color("ffcf8a"), 2.4, tall * 1.6, root)
	light.visible = false
	return {at = at, on = false, charge = 0.0, since = 0.0, lights = mi, light = light}


func _build_sleigh() -> void:
	var lp := LowPoly.new(71)
	lp.grad = 0.15
	lp.box(Vector3(0, 0.9, 0.6), Vector3(1.7, 0.8, 2.6), "b8232f")
	lp.box(Vector3(0, 1.5, 1.8), Vector3(1.7, 1.0, 0.25), "9a1a26")
	for s: float in [-0.75, 0.75]:
		lp.tube([Vector3(s, 0.5, -1.6), Vector3(s, 0.15, -1.0), Vector3(s, 0.15, 2.2)], 0.08, 0.08, 5, "ffcf5a")
	lp.blob(Vector3(0, 1.75, 1.2), Vector3(0.85, 0.8, 0.7), "8a5a34", 0.1, 8, 5)
	# Ông già Noel.
	lp.blob(Vector3(0, 1.75, 0.2), Vector3(0.52, 0.62, 0.45), "d42c38", 0.05, 9, 6)
	lp.blob(Vector3(0, 2.45, 0.15), Vector3(0.30, 0.32, 0.30), "f2c6a4", 0.0, 8, 6)
	lp.blob(Vector3(0, 2.28, -0.05), Vector3(0.32, 0.30, 0.24), "ffffff", 0.08, 8, 5)
	lp.cone(Vector3(0, 2.62, 0.15), 0.34, 0.05, 0.62, 8, "d42c38")
	lp.cone(Vector3(0, 2.58, 0.15), 0.37, 0.37, 0.12, 8, "ffffff")
	lp.blob(Vector3(0, 3.28, 0.15), Vector3.ONE * 0.12, "ffffff", 0.0, 6, 4)
	for i in 4:
		var x := -0.7 if i % 2 == 0 else 0.7
		var z := -3.4 - (i / 2) * 2.6
		lp.blob(Vector3(x, 1.1, z), Vector3(0.36, 0.42, 0.85), "8a5f3f", 0.05, 8, 5)
		lp.tube([Vector3(x, 1.3, z - 0.6), Vector3(x, 1.95, z - 1.0)], 0.22, 0.16, 6, "8a5f3f")
		lp.blob(Vector3(x, 2.05, z - 1.2), Vector3(0.18, 0.2, 0.36), "7a5236", 0.0, 7, 5)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(x + s * 0.08, 2.2, z - 1.05), Vector3(x + s * 0.35, 2.7, z - 0.95), Vector3(x + s * 0.25, 3.05, z - 1.15)], 0.045, 0.02, 4, "d8b98a")
			for f: float in [-0.5, 0.5]:
				lp.tube([Vector3(x + s * 0.2, 0.9, z + f), Vector3(x + s * 0.22, 0.2, z + f - 0.35)], 0.08, 0.05, 5, "7a5236")
	lp.tube([Vector3(0, 1.0, -0.8), Vector3(0, 1.1, -7.2)], 0.03, 0.03, 4, "5a3420")
	lp.glow = 0.95
	lp.blob(Vector3(-0.7, 2.02, -7.6), Vector3.ONE * 0.13, "ff3a2a", 0.0, 6, 4)
	_mesh(lp, _sleigh)
	lamp(Vector3(0, 2.0, -2.0), Color("ffdf9a"), 3.0, 14.0, _sleigh)
	_sleigh.top_level = true
	_sleigh.scale = Vector3.ONE * 1.5
	_sleigh.visible = false
	add_child(_sleigh)


func _build_gift() -> void:
	var lp := LowPoly.new(72)
	lp.box(Vector3(0, 0.45, 0), Vector3(0.95, 0.9, 0.95), "d42c38")
	lp.box(Vector3(0, 0.46, 0), Vector3(0.99, 0.93, 0.2), "ffd75a")
	lp.box(Vector3(0, 0.46, 0), Vector3(0.2, 0.93, 0.99), "ffd75a")
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.2, 1.02, 0), Vector3(0.22, 0.13, 0.13), "ffd75a", 0.0, 6, 4)
	_mesh(lp, _box)
	var cloth := LowPoly.new(73)
	cloth.cone(Vector3(0, 2.4, 0), 1.6, 0.3, 0.9, 10, "f4f7fa")
	for i in 5:
		var a := TAU * i / 5.0
		cloth.tube([Vector3(0, 0.95, 0), Vector3(cos(a) * 1.5, 2.45, sin(a) * 1.5)], 0.02, 0.02, 3, "e8dcc0")
	_chute = _mesh(cloth, _box)
	lamp(Vector3(0, 1.6, 0), Color("ffd98a"), 1.8, 8.0, _box)
	_box.top_level = true
	_box.visible = false
	add_child(_box)


func restart() -> void:
	phase = 0
	for t in trees:
		_set_tree(t, false)


func _set_tree(t: Dictionary, on: bool) -> void:
	if on != t.on:
		Sound.at("tree_on" if on else "tree_off", t.at)
	t.on = on
	t.charge = 0.0
	t.since = time
	t.lights.visible = on
	t.light.visible = on


func tick(delta: float) -> void:
	match phase:
		0:
			if inside and not dark():
				if not _told:
					_told = true
					say("Sáu cây thông tắt đèn", "Chúng chờ đêm xuống (giữ T cho đêm tới nhanh)", 5.0)
			elif inside:
				phase = 1
				active = true
				_blow = 5.0 * ease_time()
				say("ĐÊM GIÁNG SINH", "Đứng cạnh từng cây thông nhỏ để thắp đèn. Cả năm cây phải cùng sáng, mà gió thì cứ thổi tắt", 7.0)
		1: _light_up(delta)
		2: _fly_over(delta)
		3:
			alarm = "Hộp quà nằm cạnh cây thông lớn"
			if by(gift, 2.3):
				_box.visible = false
				Sound.play("gift")
				Sound.play("cat_happy")
				phase = 4
				finish()
	var all: bool = phase >= 2 and dark()
	if phase == 4:
		for t in trees:
			if t.on != all:
				_set_tree(t, all)
	if _big.on != all:
		_set_tree(_big, all)
		_big.star.material_override.set_shader_parameter("glow_energy", 2.2 if all else 0.0)
	_snow.level = move_toward(_snow.level, 0.8 if inside and (active or all) else 0.0, delta)
	_snow.way = (-p.up_direction + gate * 0.25).normalized()
	_snow.step(delta, lerpf(0.4, 1.0, game.sky.day))
	_wind.step(delta, lerpf(0.4, 1.0, game.sky.day))


func _light_up(delta: float) -> void:
	lit = trees.filter(func(t: Dictionary) -> bool: return t.on).size()
	if not dark() or not inside:
		for t in trees:
			_set_tree(t, false)
		phase = 0
		active = false
		_aimed = -1
		say("Trời sáng mất rồi" if not dark() else "Các cây thông lại tối đi", "Quay lại vào ban đêm nhé", 4.0)
		return
	for t in trees:
		if t.on:
			continue
		t.charge = t.charge + delta if by(t.at, 3.4) else 0.0
		if t.charge > CHARGE:
			_set_tree(t, true)
	if lit == TREES:
		phase = 2
		_t = 0.0
		_aimed = -1
		_shake = 0.3
		Sound.play("hoho")
		say("HÔ HÔ HÔ!", "Nghe thấy tiếng chuông không? Nhìn lên trời đi", 5.0)
		return
	_gust(delta)


## Gió nhắm vào cây sáng lâu nhất: đèn chập chờn một lúc rồi tắt, trừ khi có người đứng che.
func _gust(delta: float) -> void:
	_blow -= delta
	if _aimed < 0:
		if _blow <= 0.0 and lit > 0:
			_aimed = 0
			for i in TREES:
				if trees[i].on and (not trees[_aimed].on or trees[i].since < trees[_aimed].since):
					_aimed = i
			_blow = Rules.now().warn + 0.6
			Sound.play("gust")
		return
	var t := trees[_aimed]
	var up: Vector3 = t.at.normalized()
	var way := up.cross(center.cross(up)).normalized()
	alarm = "Gió đang thổi vào một cây! Chạy tới che"
	t.lights.visible = fmod(time * 9.0, 1.0) > 0.45
	t.light.visible = t.lights.visible
	if rng.randf() < delta * 50.0:
		_wind.emit(t.at - way * 6.0 + up * rng.randf_range(0.5, 5.0) + up.cross(way) * rng.randf_range(-2.0, 2.0), way * 12.0, rng.randf_range(0.3, 0.8), 1.0)
	if _blow <= 0.0:
		var saved := by(t.at, 3.8)
		_set_tree(t, saved)
		if saved:
			Sound.play("relief")
		p.say("Bạn che được gió cho cây này" if saved else "Gió thổi tắt mất một cây rồi")
		_aimed = -1
		_blow = 4.5 * ease_time()


func _fly_over(delta: float) -> void:
	_t += delta
	var k := _t / FLY
	var side := gate.cross(center).normalized()
	var at := func(u: float) -> Vector3:
		return (center + side * lerpf(-95.0, 95.0, u) / ball()).normalized() * (ball() + 17.0 + 3.0 * sin(u * 9.0))
	_sleigh.visible = k < 1.0
	if k < 1.0:
		var a: Vector3 = at.call(k)
		var b: Vector3 = at.call(k + 0.01)
		Sound.keep("sleigh", 1.0, 1.0, a)
		_sleigh.global_transform = Transform3D(Basis.looking_at((b - a).normalized(), a.normalized()).scaled(Vector3.ONE * 1.5), a)
	var fall := clampf((_t - FLY * 0.5) / 6.0, 0.0, 1.0)
	_box.visible = fall > 0.0
	_chute.visible = fall < 1.0
	if fall > 0.0:
		var up := gift.normalized()
		var from := center * (ball() + 17.0)
		_box.global_transform = upright(from.lerp(gift, fall).normalized() * lerpf(from.length(), gift.length(), fall) + up * 0.0, sin(time) * 0.4)
	if fall >= 1.0 and k >= 1.0:
		phase = 3


func weather(sky: SkyController) -> void:
	if active:
		sky.mist = 0.006
		sky.mist_color = Color("9fb4d8")
