class_name FirstTree
extends Secret
## Verdant: cây cổ thụ khổng lồ. Mang Ngọc Trăng tới bát đá dưới gốc lúc nửa đêm, gom đủ bảy hạt ánh trăng
## đang bay quanh gốc thì cây nở hoa phát sáng và đàn cá bơi trên trời.

const MOTES := 7
const LIMIT := 40.0
const FLOWERS := 620

var phase := 0        ## 0 đang ngủ, 1 gom ánh trăng, 2 đã nở
var left := 0.0
var bowl := Vector3.ZERO
var motes: Array[Dictionary] = []   ## {node, a, r, spin, got}

var _bloom := 0.0
var _shown := -1.0
var _flowers := MultiMeshInstance3D.new()
var _places: Array[Transform3D] = []
var _fish: Array[Dictionary] = []
var _gem: MeshInstance3D
var _leaves: MeshInstance3D
var _told := 0.0


func pips() -> int:
	return MOTES


func locked() -> bool:
	return phase == 1


func midnight() -> bool:
	return center.dot(planet.sun_dir) < -0.45


func make() -> void:
	var lp := LowPoly.new(31)
	lp.grad = 0.18
	var trunk: Array = [Vector3(0, -1.5, 0), Vector3(0.2, 1.5, 0.1), Vector3(-0.5, 5.0, 0.4), Vector3(0.4, 9.0, -0.3), Vector3(0, 13.0, 0.3)]
	lp.tube(trunk, 3.1, 1.5, 11, "6d4c36")
	for i in 9:
		var a := TAU * i / 9.0 + lp.rng.randf_range(-0.2, 0.2)
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([d * 1.6 + Vector3.UP * 2.6, d * 3.6 + Vector3.UP * 0.9, d * lp.rng.randf_range(6.0, 8.5) - Vector3.UP * 0.7], 0.95, 0.20, 7, "634430")
	var crowns: Array[Vector3] = [Vector3(0, 18.5, 0)]
	for i in 8:
		var a := TAU * i / 8.0 + 0.3
		var top := Vector3(cos(a) * 7.6, 13.5 + (i % 3) * 2.2, sin(a) * 7.6)
		lp.tube([Vector3(0, 9.0 + (i % 2) * 2.0, 0), top * Vector3(0.55, 0.85, 0.55), top], 0.85, 0.30, 7, "6d4c36")
		crowns.append(top)
	solid(lp, frame())
	var leaves := LowPoly.new(32)
	leaves.grad = 0.22
	for i in crowns.size():
		var size := Vector3(5.6, 4.2, 5.6) if i == 0 else Vector3(4.3, 3.1, 4.3) * leaves.rng.randf_range(0.9, 1.15)
		leaves.blob(crowns[i], size, ["3f7d4a", "4b8c50", "356f45"][i % 3], 0.13, 10, 6)
		for k in FLOWERS / crowns.size():
			var d := TerrainShape.random_dir(leaves.rng)
			_places.append(frame() * Transform3D(Basis(TerrainShape.random_dir(leaves.rng), leaves.rng.randf() * TAU), crowns[i] + d * size * 1.02))
	_leaves = _mesh(leaves, self, true)
	_leaves.transform = frame()
	_leaves.material_override.set_shader_parameter("glow_color", Color("d98cff"))
	_make_flowers()
	bowl = frame() * Vector3(10.5, 0, 0)
	var stone := LowPoly.new(33)
	stone.cone(Vector3(0, -0.5, 0), 0.85, 0.55, 1.2, 8, "857c74", 0.05)
	stone.cone(Vector3(0, 0.7, 0), 0.45, 1.0, 0.42, 10, "9a9188")
	solid(stone, upright(bowl))
	_gem = PearlModel.create(FishCatalog.fish("ca_trang"))
	_gem.scale = Vector3.ONE * 1.6
	_gem.transform = upright(bowl + center * 1.55) * Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3.ZERO)
	_gem.visible = false
	add_child(_gem)
	for i in MOTES:
		var ball := LowPoly.new(i + 1)
		ball.blob(Vector3.ZERO, Vector3.ONE * 0.26, "ffffff", 0.0, 8, 6)
		var node := glowing(ball, Transform3D(), Color("dfe6ff"), 2.4)
		node.visible = false
		lamp(Vector3.ZERO, Color("c8d4ff"), 1.4, 6.0, node)
		motes.append({node = node, a = 0.0, r = 10.0, spin = 1.0, got = false})
	for i in 30:
		var kinds := FishCatalog.fish_of("goc")
		var one := FishModel.create(kinds[i % kinds.size()])
		one.scale = Vector3.ONE * rng.randf_range(1.6, 2.6)
		one.visible = false
		add_child(one)
		_fish.append({node = one, lag = i * 0.022 + rng.randf() * 0.01, off = Vector2(rng.randf_range(-7.0, 7.0), rng.randf_range(-3.0, 3.0)), near = i % 2 == 0})
	var glow := lamp(frame() * Vector3(9.0, 6.0, 0), Color("ffb4e0"), 0.0, 34.0)
	glow.name = "Glow"
	if done():
		phase = 2
		_bloom = 1.0


func _make_flowers() -> void:
	var lp := LowPoly.new(4)
	lp.glow = 0.42
	for i in 5:
		var a := TAU * i / 5.0
		lp.blob(Vector3(cos(a) * 0.17, 0, sin(a) * 0.17), Vector3(0.15, 0.05, 0.12), "ffffff", 0.0, 5, 3)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = lp.mesh()
	mm.instance_count = _places.size()
	for i in _places.size():
		mm.set_instance_color(i, [Color("ff9fd6"), Color("9fe8ff"), Color("ffe39a"), Color("d6a6ff")][i % 4])
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), _places[i].origin))
	_flowers.multimesh = mm
	_flowers.material_override = AnimalForms.material()
	_flowers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flowers)


func tick(delta: float) -> void:
	_told -= delta
	match phase:
		0: _wait_gem()
		1: _gather(delta)
	_bloom = move_toward(_bloom, 1.0 if phase == 2 else 0.12 if phase == 1 else 0.0, delta / 4.0)
	if _bloom != _shown:
		_shown = _bloom
		for i in _places.size():
			var k := clampf(_bloom * 2.0 - float(i % 40) / 40.0, 0.001, 1.0)
			_flowers.multimesh.set_instance_transform(i, _places[i] * Transform3D(Basis.from_scale(Vector3.ONE * k * 1.9), Vector3.ZERO))
	_leaves.material_override.set_shader_parameter("glow_energy", 0.10 * _bloom * (1.0 - 0.8 * game.sky.day))
	_leaves.material_override.set_shader_parameter("tint", Color.WHITE.lerp(Color("e8a8e0"), _bloom * 0.8))
	($Glow as OmniLight3D).light_energy = 2.2 * _bloom * (1.0 - 0.7 * game.sky.day)
	_swim()


func restart() -> void:
	phase = 0
	if Progress.stock("ca_trang") == 0:
		Progress.give("ca_trang", 1)


func _wait_gem() -> void:
	if not by(bowl, 3.0):
		return
	var gems := Progress.stock("ca_trang")
	if gems == 0:
		_hint("Bát đá trống", "Lòng bát khắc hình mặt trăng khuyết. Hình như thiếu một viên ngọc")
	elif not midnight():
		_hint("Viên ngọc trăng sáng lên yếu ớt", "Chưa phải lúc. Trở lại khi mặt trăng lên cao nhất (giữ T cho nhanh tới nửa đêm)")
	else:
		prompt = "F: đặt Ngọc Trăng vào bát đá"


func _hint(title: String, text: String) -> void:
	if _told <= 0.0:
		_told = 9.0
		say(title, text, 5.0)


func use() -> void:
	phase = 1
	active = true
	lit = 0
	left = LIMIT * ease_time()
	Sound.play("bowl")
	_gem.visible = true
	for i in motes.size():
		motes[i].merge({a = TAU * i / MOTES, r = rng.randf_range(8.5, 21.0), spin = 1.0 if i % 2 == 0 else -1.0, got = false}, true)
		motes[i].node.visible = true
	say("CÂY ĐANG MƠ", "Chạy theo và chạm vào bảy hạt ánh trăng trước khi chúng tan", 6.0)


func _gather(delta: float) -> void:
	left -= delta
	p.no_fly = inside  # đuổi bằng chân, bay thì dễ quá
	alarm = "Còn %d giây" % ceili(left)
	for m in motes:
		if m.got:
			continue
		var node: MeshInstance3D = m.node
		var near := node.global_position.distance_to(p.global_position)
		m.a += m.spin * delta * (8.0 if near < 6.0 else 3.0) / m.r
		node.position = spot(m.a, m.r) + center * (1.2 + 0.4 * sin(time * 2.0 + m.r))
		if near < 1.9:
			m.got = true
			Sound.play("mote", 0.0, Fishing.SCALE[lit])
			node.visible = false
			lit += 1
	if lit == MOTES:
		phase = 2
		Progress.take("ca_trang", 1)
		_shake = 0.4
		Sound.play("bloom")
		finish()
	elif left <= 0.0 or not inside:
		phase = 0
		active = false
		_gem.visible = false
		for m in motes:
			m.node.visible = false
		Sound.play("tree_off")
		say("Giấc mơ tan mất rồi", "Viên ngọc vẫn còn nguyên. Thử lại nhé", 4.0)


## Đàn cá phát sáng: nửa đàn lượn quanh tán cây, nửa đàn bơi một vòng quanh hành tinh.
func _swim() -> void:
	var night := phase == 2 and center.dot(planet.sun_dir) < 0.1
	var side := center.cross(gate).normalized()
	for f in _fish:
		var node: MeshInstance3D = f.node
		node.visible = night
		if not night:
			continue
		var a := _fish_at(f, time, side)
		var b := _fish_at(f, time + 0.05, side)
		node.global_transform = Transform3D(Basis.looking_at((b - a).normalized(), a.normalized()).scaled(node.scale), a)


func _fish_at(f: Dictionary, t: float, side: Vector3) -> Vector3:
	if f.near:
		var a: float = t * 0.32 + f.lag * 14.0
		return spot(a, 15.0 + f.off.x * 0.5, 17.0 + f.off.y + 2.0 * sin(a * 3.0))
	var d := center.rotated(side, fposmod(t * 0.05 - f.lag, TAU))
	return (d + side * f.off.x / ball()).normalized() * (ball() + 34.0 + f.off.y + 3.0 * sin(t * 0.7 + f.lag * 60.0))


func weather(sky: SkyController) -> void:
	if phase == 1:
		sky.mist = 0.004
		sky.mist_color = Color("7f8fd0")
