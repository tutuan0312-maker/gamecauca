class_name PharaohTomb
extends Secret
## Hành tinh Cát: kim tự tháp bị vùi. Bão cát thổi lộ cửa. Bên trong xoay ba tấm gương dẫn tia nắng tới viên ngọc
## trên quan tài; giải xong thì lăng sập, phải chạy ra trước khi hết giờ.

const HALF := 9.0       ## nửa cạnh phòng mộ
const HIGH := 7.5       ## cao tới trần
const BASE := 17.0      ## nửa cạnh đáy kim tự tháp
const DOOR := 1.7       ## nửa bề rộng hành lang
const EYE := 1.45       ## độ cao tia nắng
const LIMIT := 14.0
const SUN := Vector2(8.6, -6.5)      ## chỗ tia nắng lọt vào, chiếu về -x
const JEWEL := Vector2(3.0, 0.2)
const MIRRORS: Array[Vector2] = [Vector2(-6.0, -6.5), Vector2(-6.0, 5.5), Vector2(3.0, 5.5)]
const RIGHT: Array[int] = [1, 7, 5]  ## hướng đúng của từng gương, mỗi nấc 45 độ

var phase := 0        ## 0 bị vùi hoặc chưa giải, 1 đang sập, 2 xong
var faces: Array[int] = []
var left := 0.0
var hit := false      ## tia nắng đang chạm viên ngọc

var _nodes: Array[Node3D] = []
var _rays: Array[MeshInstance3D] = []
var _sand: MeshInstance3D
var _lid: Node3D
var _sky: OmniLight3D
var _daylight := StandardMaterial3D.new()  ## màn sáng ở cửa, chỉ thấy từ bên trong
var _jewel: MeshInstance3D
var _near := -1
var _held := 0.0
var _told := false
var _drop := 0.0      ## 0 cửa bị vùi, 1 cửa lộ hẳn


func pips() -> int:
	return 3


func dangerous() -> bool:
	return phase == 1 and indoors()


func locked() -> bool:
	return indoors()


## Vị trí người chơi trong khung của lăng.
func local() -> Vector3:
	return frame().affine_inverse() * p.global_position


func indoors() -> bool:
	var at := local()
	return at.y > -1.0 and at.y < HIGH + 1.0 and absf(at.z) < HALF and absf(at.x) < HALF or at.x >= HALF and at.x < BASE and absf(at.z) < DOOR + 0.2 and at.y < 6.0 and at.y > -1.0


func make() -> void:
	var lp := LowPoly.new(51)
	lp.grad = 0.12
	var tones := ["c99f5e", "d2a968", "c0935a", "d8b074"]
	var deep := -3.0
	for i in 8:
		var y0 := deep if i == 0 else i * 2.5
		var y1 := (i + 1) * 2.5
		var o := BASE - i * 2.1
		var c: String = tones[i % 4]
		var mid := (y0 + y1) * 0.5
		var tall := y1 - y0
		if i >= 3:
			lp.box(Vector3(0, mid, 0), Vector3(o * 2.0, tall, o * 2.0), c)
			continue
		lp.box(Vector3(-(o + HALF) * 0.5, mid, 0), Vector3(o - HALF, tall, o * 2.0), c)
		for s: float in [-1.0, 1.0]:
			lp.box(Vector3(0, mid, s * (o + HALF) * 0.5), Vector3(HALF * 2.0, tall, o - HALF), c)
			if i < 2:
				lp.box(Vector3((o + HALF) * 0.5, mid, s * (o + DOOR) * 0.5), Vector3(o - HALF, tall, o - DOOR), c)
		if i == 2:
			lp.box(Vector3((o + HALF) * 0.5, mid, 0), Vector3(o - HALF, tall, o * 2.0), c)
	# Khung cửa và hai cột.
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(BASE + 0.4, 2.2, s * (DOOR + 0.6)), Vector3(1.4, 5.6, 1.2), "b5854a")
	lp.box(Vector3(BASE + 0.4, 5.4, 0), Vector3(1.8, 1.0, 5.6), "a8763f")
	lp.box(Vector3(4.0, -0.35, 0), Vector3(27.0, 0.75, HALF * 2.0), "b48a52")
	for x: float in [-5.0, 5.0]:
		for z: float in [-2.6, 2.6] if x < 0.0 else [-3.6]:
			lp.cone(Vector3(x, 0.0, z), 0.62, 0.52, HIGH, 8, "cfa766")
	lp.box(Vector3(JEWEL.x, 0.55, JEWEL.y - 1.6), Vector3(2.0, 1.1, 4.2), "8a5a34")
	solid(lp, frame())
	var gold := LowPoly.new(52)
	gold.box(Vector3.ZERO, Vector3(1.8, 0.22, 3.9), "ffcf5a")
	gold.blob(Vector3(0, 0.16, -1.2), Vector3(0.42, 0.24, 0.5), "ffcf5a", 0.05, 8, 5)
	gold.box(Vector3(0, 0.16, 0.3), Vector3(0.7, 0.16, 2.0), "4a7fd0")
	_lid = Node3D.new()
	_lid.transform = frame() * Transform3D(Basis(), Vector3(JEWEL.x, 1.2, JEWEL.y - 1.9))
	add_child(_lid)
	_mesh(gold, _lid)
	var stone := LowPoly.new(53)
	stone.cone(Vector3(0, -0.34, 0), 0.0, 0.26, 0.34, 6, "ffffff")
	stone.cone(Vector3.ZERO, 0.26, 0.0, 0.22, 6, "ffffff")
	_jewel = glowing(stone, frame() * Transform3D(Basis(), Vector3(JEWEL.x, EYE + 0.05, JEWEL.y)), Color("ff5a4a"), 0.5)
	var hole := LowPoly.new(54)
	hole.box(Vector3(HALF - 0.05, EYE, SUN.y), Vector3(0.2, 0.7, 0.7), "ffffff")
	glowing(hole, frame(), Color("ffe08a"), 2.0)
	for i in MIRRORS.size():
		faces.append((RIGHT[i] + 2 + rng.randi() % 5) % 8)
		_nodes.append(_mirror(MIRRORS[i]))
	for i in 4:
		var box := BoxMesh.new()
		var mi := MeshInstance3D.new()
		mi.mesh = box
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(2.6, 2.0, 0.9, 0.75)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_rays.append(mi)
	for at: Vector3 in [Vector3(-7.5, 3.4, 0), Vector3(6.5, 3.4, 6.5), Vector3(12.0, 3.2, 0)]:
		lamp(frame() * at, Color("ffb05a"), 1.7, 12.0)
	# Ánh trời hắt vào cuối hành lang, đứng trong phòng mộ nhìn ra là biết cửa ở đâu.
	_sky = lamp(frame() * Vector3(BASE - 1.0, 2.6, 0), Color.WHITE, 1.0, 9.0)
	var pane := QuadMesh.new()
	pane.size = Vector2(DOOR * 2.0, 5.0)
	_daylight.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_daylight.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.material = _daylight
	var glow := MeshInstance3D.new()
	glow.mesh = pane
	glow.transform = frame() * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(BASE + 0.2, 2.5, 0))
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	# Ụ cát lấp cửa.
	var heap := LowPoly.new(55)
	heap.blob(Vector3(BASE + 1.4, 0.4, 0), Vector3(4.6, 6.2, 5.4), "dcb574", 0.10, 11, 7)
	_sand = solid(heap, frame())
	cry = "rock_fall"
	crash = "rock_hit"
	var rock := LowPoly.new(56)
	rock.box(Vector3.ZERO, Vector3(1.5, 1.2, 1.7), "c0935a")
	_shot.mesh = rock.mesh(AnimalForms.material())
	if memo().get("open", false):
		_drop = 1.0
	if done():
		phase = 2
		for i in 3:
			faces[i] = RIGHT[i]


func _mirror(at: Vector2) -> Node3D:
	var root := Node3D.new()
	root.transform = frame() * Transform3D(Basis(), Vector3(at.x, 0, at.y))
	add_child(root)
	var foot := LowPoly.new(57)
	foot.cone(Vector3.ZERO, 0.55, 0.30, 0.45, 8, "8a5a34")
	foot.cone(Vector3(0, 0.4, 0), 0.10, 0.10, 0.7, 6, "a8763f")
	_mesh(foot, root)
	var head := Node3D.new()
	head.name = "Head"
	root.add_child(head)
	var disc_lp := LowPoly.new(58)
	disc_lp.tube([Vector3(-0.09, EYE, 0), Vector3(0.0, EYE, 0)], 0.62, 0.62, 14, "a8763f")
	_mesh(disc_lp, head)
	var glass := LowPoly.new(59)
	glass.tube([Vector3(0.0, EYE, 0), Vector3(0.03, EYE, 0)], 0.54, 0.02, 14, "ffffff")
	glowing(glass, Transform3D(), Color("bfe8ff"), 0.35, head)
	return root


func restart() -> void:
	phase = 0
	memo().open = true
	for i in 3:
		faces[i] = (RIGHT[i] + 3) % 8


func use() -> void:
	faces[_near] = (faces[_near] + 1) % 8
	Sound.at("mirror", _nodes[_near].global_position)
	p.say("Gương xoay một nấc")


func tick(delta: float) -> void:
	_uncover(delta)
	_near = -1
	var at := local()
	if inside and not _told and indoors():
		_told = true
		if phase == 0:
			say("LĂNG PHARAOH", "Đứng cạnh gương bấm F để xoay, dẫn tia nắng tới viên ngọc trên quan tài", 7.0)
	active = phase == 1 or phase == 0 and indoors()
	if indoors() and not game.vitals.dead:
		p.no_fly = true
		p.boxed = true
	_sky.light_color = Color("8fa6ff").lerp(Color("fff0c4"), game.sky.day)
	_sky.light_energy = lerpf(0.7, 2.6, game.sky.day)
	_daylight.albedo_color = Color(_sky.light_color, lerpf(0.10, 0.55, game.sky.day) * _drop)
	for i in 3:
		_nodes[i].get_node("Head").rotation.y = lerp_angle(_nodes[i].get_node("Head").rotation.y, -faces[i] * PI / 4.0, minf(delta * 12.0, 1.0))
		if phase == 0 and Vector2(at.x, at.z).distance_to(MIRRORS[i]) < 2.1 and at.y < 2.0 and at.y > -1.0:
			_near = i
			prompt = "F: xoay gương"
	_trace()
	if hit and _held <= 0.0 and phase == 0:
		Sound.play("ray_hit")
	_held = _held + delta if hit else 0.0
	_jewel.material_override.set_shader_parameter("glow_energy", 3.0 if hit else 0.5)
	if phase == 0 and _held > 0.8:
		phase = 1
		left = LIMIT * ease_time()
		_shake = 1.0
		Sound.play("danger")
		game.ears.threat = left
		say("LĂNG ĐANG SẬP!", "Chạy ra ngoài ngay, tránh các vòng đỏ", 5.0)
	if phase == 1:
		_collapse(delta)
	_lid.position = _lid.position.lerp(frame() * Vector3(JEWEL.x + (1.5 if phase > 0 else 0.0), 1.2, JEWEL.y - 1.9), minf(delta * 2.0, 1.0))


## Bão cát đang thổi thì ụ cát trước cửa bay dần đi, và lộ mãi từ đó.
func _uncover(delta: float) -> void:
	var events := game.events
	if not memo().get("open", false) and events.kind == "sandstorm" and events.state == EventDirector.State.ACTIVE:
		memo().open = true
		Progress.save_game()
		say("Gió cuốn cát đi", "Đâu đó, một cánh cửa đá vừa lộ ra", 6.0)
	if memo().get("open", false) and _drop < 1.0 or _sand.position != frame().origin - center * 9.0 * _drop:
		Sound.keep("grind", 1.0, 1.0, frame() * Vector3(BASE, 2.0, 0))
		_drop = move_toward(_drop, 1.0 if memo().get("open", false) else 0.0, delta / 6.0)
		_sand.position = frame().origin - center * 9.0 * _drop


## Lần theo tia nắng qua các gương, trong mặt phẳng ngang của phòng mộ.
func _trace() -> void:
	var at := SUN
	var way := Vector2(-1, 0)
	var last := -1
	hit = false
	lit = 0
	for i in _rays.size():
		_rays[i].visible = false
		if way == Vector2.ZERO or _drop < 0.9:
			continue
		var stop := _wall(at, way)
		var next := -1
		var gap := at.distance_to(stop)
		for k in 3:
			var along := (MIRRORS[k] - at).dot(way)
			if k != last and along > 0.3 and along < gap and absf((MIRRORS[k] - at).cross(way)) < 0.4:
				gap = along
				next = k
		var to_gem := (JEWEL - at).dot(way)
		if to_gem > 0.3 and to_gem < gap and absf((JEWEL - at).cross(way)) < 0.4:
			gap = to_gem
			next = -2
		var end := at + way * gap
		_draw_ray(_rays[i], at, end)
		way = Vector2.ZERO if next < 0 else way
		if next == -2:
			hit = true
		elif next >= 0:
			var n := Vector2.from_angle(faces[next] * PI / 4.0)
			var dot := way.dot(n)
			way = (way - n * 2.0 * dot).normalized() if dot < -0.1 else Vector2.ZERO
			if faces[next] == RIGHT[next] and next == i:
				lit = i + 1
		at = end
		last = next


func _wall(at: Vector2, way: Vector2) -> Vector2:
	var t := 99.0
	for axis in 2:
		if absf(way[axis]) > 0.001:
			t = minf(t, (signf(way[axis]) * HALF - at[axis]) / way[axis])
	return at + way * t


func _draw_ray(mi: MeshInstance3D, a: Vector2, b: Vector2) -> void:
	var long := a.distance_to(b)
	if long < 0.05:
		return
	mi.visible = true
	(mi.mesh as BoxMesh).size = Vector3(0.10, 0.10, long)
	var mid := (a + b) * 0.5
	mi.transform = frame() * Transform3D(Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y)), Vector3(mid.x, EYE, mid.y))


func _collapse(delta: float) -> void:
	left -= delta
	alarm = "Lăng sập sau %d giây" % ceili(left)
	_shake = maxf(_shake, 0.35)
	Sound.keep("grind", 0.8, 0.8, middle(), " sập")
	Sound.keep("quake", 1.0)
	bombard(delta, 1.9, 2.0)
	var at := local()
	if at.x > BASE + 1.2 or not indoors() and inside:
		phase = 2
		game.ears.threat = 0.0
		finish()
	elif left <= 0.0:
		phase = 0
		_held = 0.0
		faces[0] = (faces[0] + 3) % 8
		Sound.play("buried")
		p.put(frame() * Vector3(BASE + 5.0, 1.0, 0))
		harm(40.0, "bị lăng mộ vùi")
		say("Bạn được cát đẩy ra ngoài", "Tấm gương đầu tiên đã lệch đi. Thử lại nhé", 5.0)
	elif game.vitals.dead:
		phase = 0
		faces[0] = (faces[0] + 3) % 8


func landed(was_hit: bool, out: Vector3) -> void:
	_shot.visible = false
	_shake = maxf(_shake, 0.7)
	if was_hit:
		harm(16.0, "bị đá rơi trúng", out * 5.0)
