class_name LastSignal
extends Secret
## Xác Tàu: bốn máy ghi âm rơi quanh tàu, thanh tín hiệu mạnh dần khi tới gần. Đủ bốn thì về lõi tàu,
## phát lại theo đúng thứ tự câu chuyện để lõi chạy lại và biết con tàu từ đâu đến.

const HEAR := 95.0
const COLORS: Array[String] = ["4fd8ff", "ffcf5a", "ff7a5a", "9dff8a"]
const NAMES: Array[String] = ["xanh", "vàng", "đỏ", "lục"]
const LOGS: Array[String] = [
	"“…rời bến lúc bình minh. Bảy trăm người, và một bể cá nhỏ trong phòng sinh hoạt. Nhìn từ đây, nhà mình xanh quá…”",
	"“…năm thứ ba. Bọn trẻ đặt tên cho từng con cá. Đứa nào cũng hỏi bao giờ thì thấy biển thật…”",
	"“…động cơ chính vừa hỏng. Xuồng cứu sinh không đủ chỗ cho bể cá. Không ai chịu bỏ chúng lại…”",
	"“…đã thả cá xuống bảy hành tinh quanh đây. Nếu có ai nghe được, xin hãy chăm chúng giúp chúng tôi…”",
]
const ENDING: Array[Array] = [
	["LÕI TÀU CHẠY LẠI", "Một bản đồ sao hiện ra: con tàu đi từ hành tinh xanh thứ ba, quanh một ngôi sao vàng rất xa"],
	["…còn một điều nữa…", "“Con cá cuối cùng không chịu rời thuyền trưởng. Chúng tôi để nó ở nơi thứ tám, nơi không ai tìm thấy…”"],
]

var phase := 0         ## 0 tìm và ghép, 1 lõi đang chạy, 2 xong
var order: Array[int] = [0, 1, 2, 3]   ## bệ thứ i giữ đoạn nào
var posts: Array[Dictionary] = []      ## bệ ở lõi: {at, mat, light}
var logs: Array[Dictionary] = []       ## máy ghi âm: {at, node, mat}

var _t := 0.0
var _part := 0
var _near := -1
var _core: MeshInstance3D
var _ring: Node3D
var _map := Node3D.new()
var _sky: StandardMaterial3D
var _light: OmniLight3D
var _said := -1


## Bốn chỗ bằng phẳng cách xa nhau quanh lõi tàu, tính trước khi rải đồ vật để không gì mọc đè lên.
static func find_logs(planet: Planet) -> PackedVector3Array:
	var shape := planet.shape
	var look := RandomNumberGenerator.new()
	look.seed = PlanetData.seed_of(planet.data) + 99
	var out := PackedVector3Array()
	for i in 4:
		var best := shape.yard
		var top := -INF
		for k in 250:
			var side := shape.yard.cross(TerrainShape.random_dir(look)).normalized()
			var d := shape.yard.rotated(side, look.randf_range(60.0, 165.0) / planet.radius)
			if shape.liquid_depth(d) > 0.0 or shape.reserved(d, 5.0) or shape.height(d) > 16.0:
				continue
			var apart := 99.0
			for o in out:
				apart = minf(apart, o.angle_to(d) * planet.radius)
			var score := shape.normal(d).dot(d) * 40.0 + minf(apart, 75.0) * 0.6
			if score > top:
				top = score
				best = d
		out.append(best)
	return out


func pips() -> int:
	return 4


func found() -> int:
	return memo().get("logs", {}).size()


func showing() -> bool:
	return active or phase == 0 and known() and meter > 0.02


func make() -> void:
	for i in range(3, 0, -1):
		var k := rng.randi_range(0, i)
		var t := order[i]
		order[i] = order[k]
		order[k] = t
	for i in 4:
		var d := planet.log_dirs[i]
		var at := d * planet.floor_radius(d)
		var box := LowPoly.new(i + 101)
		box.grad = 0.15
		box.box(Vector3(0, 0.35, 0), Vector3(0.95, 0.7, 0.6), "6e747e")
		box.box(Vector3(0, 0.36, -0.3), Vector3(0.7, 0.35, 0.06), "20242c")
		box.tube([Vector3(0.35, 0.7, 0), Vector3(0.45, 2.0, 0.1)], 0.03, 0.02, 4, "9aa0aa")
		var root := Node3D.new()
		root.transform = upright(at, rng.randf() * TAU) * Transform3D(Basis(Vector3.FORWARD, 0.16), Vector3.ZERO)
		add_child(root)
		_mesh(box, root)
		var tip := LowPoly.new(5)
		tip.blob(Vector3(0.45, 2.05, 0.1), Vector3.ONE * 0.11, "ffffff", 0.0, 6, 4)
		tip.box(Vector3(0, 0.36, -0.34), Vector3(0.6, 0.06, 0.03), "ffffff")
		var mi := glowing(tip, Transform3D(), Color(COLORS[i]), 2.0, root)
		var l := lamp(Vector3(0.45, 2.1, 0.1), Color(COLORS[i]), 1.4, 7.0, root)
		logs.append({at = at, node = root, mat = mi.material_override, light = l})
	_build_core()
	if done():
		phase = 2


func _build_core() -> void:
	var lp := LowPoly.new(106)
	lp.grad = 0.16
	lp.cone(Vector3(0, -0.6, 0), 6.2, 5.6, 1.0, 16, "5a555f")
	lp.cone(Vector3(0, 0.4, 0), 2.6, 1.9, 1.1, 10, "7c7684")
	lp.cone(Vector3(0, 7.6, 0), 1.7, 2.4, 0.9, 10, "7c7684")
	for i in 5:
		var a := TAU * (i + 0.5) / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([d * 4.6 + Vector3(0, -0.2, 0), d * 4.9 + Vector3(0, 4.0, 0), d * 2.0 + Vector3(0, 8.1, 0)], 0.42, 0.28, 6, "8f8894")
	for i in 14:
		var a := i * 2.4
		lp.tube([Vector3(cos(a), 0.0, sin(a)) * 6.0, Vector3(cos(a + 0.25), -0.02, sin(a + 0.25)) * (10.0 + i % 4 * 3.0)], 0.16, 0.12, 5, "3a363f")
	solid(lp, frame())
	var gem := LowPoly.new(107)
	gem.cone(Vector3(0, -1.6, 0), 0.05, 0.85, 1.6, 7, "ffffff")
	gem.cone(Vector3.ZERO, 0.85, 0.05, 1.6, 7, "ffffff")
	_core = glowing(gem, frame() * Transform3D(Basis(), Vector3(0, 4.6, 0)), Color("8fd8ff"), 0.15)
	_ring = Node3D.new()
	_ring.transform = frame() * Transform3D(Basis(), Vector3(0, 4.6, 0))
	add_child(_ring)
	var hoop := LowPoly.new(108)
	var pts: Array = []
	for i in 25:
		pts.append(Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0)) * 1.75)
	hoop.tube(pts, 0.10, 0.10, 5, "c9a35a")
	_mesh(hoop, _ring)
	_light = lamp(frame() * Vector3(0, 5.0, 0), Color("8fd8ff"), 0.4, 22.0)
	for i in 4:
		var at := spot(TAU * i / 4.0 + 0.4, 9.0)
		var post := LowPoly.new(i + 109)
		post.cone(Vector3(0, -0.4, 0), 0.62, 0.45, 1.4, 8, "6e6876")
		post.box(Vector3(0, 1.1, 0), Vector3(1.0, 0.16, 0.8), "8f8894")
		solid(post, upright(at))
		var pad := LowPoly.new(6)
		pad.box(Vector3(0, 1.22, 0), Vector3(0.72, 0.08, 0.52), "ffffff")
		var mi := glowing(pad, upright(at), Color(COLORS[order[i]]), 0.1)
		posts.append({at = at, mat = mi.material_override, light = lamp(at + at.normalized() * 1.9, Color(COLORS[order[i]]), 0.0, 6.0)})
	# Bản đồ sao: ngôi sao vàng, tám hành tinh nhỏ, hành tinh thứ ba màu xanh.
	_map.transform = frame() * Transform3D(Basis(), Vector3(0, 12.5, 0))
	_map.visible = false
	add_child(_map)
	var star := LowPoly.new(7)
	star.blob(Vector3.ZERO, Vector3.ONE * 1.1, "ffffff", 0.05, 10, 7)
	glowing(star, Transform3D(), Color("ffd86a"), 2.4, _map)
	for i in 8:
		var orb := LowPoly.new(i + 20)
		orb.blob(Vector3.ZERO, Vector3.ONE * (0.55 if i == 2 else 0.22 + 0.06 * (i % 4)), "ffffff", 0.05, 8, 6)
		var a := i * 2.1
		glowing(orb, Transform3D(Basis(), Vector3(cos(a), 0.06 * (i % 3), sin(a)) * (1.9 + i * 0.75)), Color("4aa8ff") if i == 2 else Color("c9c2d8"), 2.6 if i == 2 else 0.9, _map)
	var root := Node3D.new()
	root.transform = frame() * Transform3D(Basis(), Vector3(0, 8.0, 0))
	add_child(root)
	_sky = _beam(root)
	_sky.albedo_color = Color(0, 0, 0)


func restart() -> void:
	phase = 0
	lit = 0
	_part = 0
	memo().logs = {}
	for l in logs:
		l.node.visible = true


func tick(delta: float) -> void:
	_ring.rotate_object_local(Vector3(1, 0.3, 0).normalized(), delta * (0.15 if phase == 0 else 2.4))
	_core.rotate_object_local(Vector3.UP, delta * (0.1 if phase == 0 else 1.6))
	var k := 1.0 if phase > 0 else 0.15 + 0.12 * lit
	_core.material_override.set_shader_parameter("glow_energy", 2.6 * k)
	_light.light_energy = 2.6 * k
	_map.visible = phase > 0
	_map.rotate_object_local(Vector3.UP, delta * 0.25)
	_sky.albedo_color = Color(0.25, 0.55, 0.75) * (0.8 if phase > 0 else 0.0)
	match phase:
		0:
			if found() < 4:
				_search()
			else:
				_replay()
		1: _tell(delta)
		_: active = false


func _search() -> void:
	active = false
	lit = found()
	meter_name = "Tín hiệu"
	var near := INF
	for i in 4:
		var l := logs[i]
		var taken: bool = memo().get("logs", {}).has(str(i))
		l.node.visible = not taken
		if taken:
			continue
		var far := p.global_position.distance_to(l.at)
		near = minf(near, far)
		if fmod(time, clampf(far / 40.0, 0.25, 1.6)) < get_process_delta_time():
			Sound.at("signal", l.at, 0.0, 1.0 + 0.12 * i)
		var blink := 1.0 if fmod(time, clampf(far / 40.0, 0.25, 1.6)) < 0.16 else 0.12
		l.mat.set_shader_parameter("glow_energy", 3.0 * blink)
		l.light.light_energy = 2.0 * blink
		if far < 2.4 and p.stun <= 0.0:
			memo().get_or_add("logs", {})[str(i)] = true
			Progress.save_game()
			lit = found()
			Sound.play("log")
			Sound.duck(0.4, 6.0)
			say("ĐOẠN GHI ÂM MÀU %s (%d / 4)" % [NAMES[i].to_upper(), lit], LOGS[i] + ("\nĐã đủ bốn đoạn. Mang về lõi tàu, chỗ chấm tím trên bản đồ" if lit == 4 else ""), 10.0)
			lit %= 4
			return
	meter = clampf(1.0 - near / HEAR, 0.0, 1.0)
	alarm = "Rất gần!" if near < 14.0 else ""


func _replay() -> void:
	active = inside
	meter = -1.0
	alarm = "Phát các đoạn theo đúng thứ tự câu chuyện" if inside else ""
	_near = -1
	for i in 4:
		var played := order[i] < lit
		posts[i].mat.set_shader_parameter("glow_energy", 2.6 if played else 0.7)
		posts[i].light.light_energy = 1.6 if played else 0.5
		if by(posts[i].at, 2.4) and not played:
			_near = i
			prompt = "F: phát đoạn màu " + NAMES[order[i]]
	if _near >= 0 and _near != _said:
		Sound.play("log", -3.0, 1.0 + 0.05 * order[_near])
		say("Đoạn màu " + NAMES[order[_near]], LOGS[order[_near]], 8.0)
	_said = _near


func use() -> void:
	if phase != 0 or _near < 0:
		return
	if order[_near] == lit:
		lit += 1
		Sound.play("core_note", 0.0, Fishing.SCALE[lit - 1])
		_shake = 0.2
		p.say("Lõi tàu rung lên (%d / 4)" % lit)
		if lit == 4:
			phase = 1
			_t = 0.0
			_part = 0
			_shake = 1.0
			Sound.play("core_on")
	else:
		lit = 0
		Sound.play("core_bad")
		Sound.play("shock")
		harm(8.0, "bị lõi tàu phóng điện", (p.global_position - middle()).normalized() * 4.0)
		say("Tiếng rè chói tai", "Sai thứ tự rồi. Nghe lại xem chuyện nào xảy ra trước", 4.0)


func _tell(delta: float) -> void:
	active = true
	alarm = ""
	_t -= delta
	if _t > 0.0:
		return
	if _part < ENDING.size():
		say(ENDING[_part][0], ENDING[_part][1], 7.5)
		_part += 1
		Sound.play("radio")
		_t = 7.5
	else:
		phase = 2
		finish()
