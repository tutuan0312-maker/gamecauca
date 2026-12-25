extends "res://Tests/Photos.gd"
## Chụp làng ngày và đêm: godot --path . --resolution 1920x1080 res://Tests/VillagePhotos.tscn -- goc (hoặc bang, cat, bun, tau, lua, nuoc)
## Thêm "nha" để chụp từng công trình, "dan" chụp dân làng, "diem" chụp các điểm nhỏ, "noi" chụp hộp thoại và bản đồ, "do" chụp cửa, giường, thang, ghế ("mat": qua mắt mèo), "fps" đo có làng và không có làng.

var p: Player
var v: Village
var id := "goc"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	for a in args:
		if VillageData.PLACES.has(a):
			id = a
		if a.is_valid_int():
			PlanetData.world = int(a) * 7919
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	game.get_node("PauseMenu").queue_free() if not "noi" in args else null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if id != "goc":
		game.enter(Planet.create(id))
		p.place_at(game.planet.shape.village, 1.0)  # để lơ lửng ngoài không gian thì game tự đổi sang hành tinh khác
	game.hud._help_time = 0.0
	v = game.planet.village
	Progress.seen[id] = [-1]
	if "tat" in args:  # giữ nguyên mặt đất, chỉ bỏ làng đi
		v.queue_free()
		game.planet.village = null
	if "fps" in args:
		await _measure()
	elif "nha" in args:
		await _houses()
	elif "dan" in args:
		await _people()
	elif "diem" in args:
		await _spots()
	elif "noi" in args:
		await _words()
	elif "do" in args:
		await _things()
	else:
		await _all()
	game.quit_game(0)


func _time(deg: float) -> void:
	game.orbit.set_local_time(game.planet.shape.village, deg)


## Đặt máy ở một điểm trong khung của làng, nhìn tới điểm khác.
func _eye(from: Vector3, to: Vector3, base := VillagePlan.frame(game.planet), level := game.planet.shape.village_level) -> void:
	var at := Village.stand(game.planet, base, Vector2(from.x, from.z), 0.0, level + from.y).origin
	_look(at, Village.stand(game.planet, base, Vector2(to.x, to.z), 0.0, level + to.y).origin)


func _look(at: Vector3, aim: Vector3) -> void:
	p.set_physics_process(false)
	p.set_process(false)
	p.body.visible = false
	game.fishing_hud.visible = false
	game.hud.visible = false
	p.global_position = at - at.normalized() * 1.5
	p.camera.global_transform = Transform3D(Basis.looking_at(aim - at, at.normalized()), at)


func _all() -> void:
	for t: Array in [["ngay", -40.0], ["dem", 175.0]]:
		_time(t[1])
		_eye(Vector3(-6, 17, -46), Vector3(0, 0, 2))
		await _shot("v_%s_%s_1" % [id, t[0]], 2.0)
		_eye(Vector3(1.5, 1.9, -31), Vector3(0, 2.2, 0))
		await _shot("v_%s_%s_2" % [id, t[0]], 1.0)
		_eye(Vector3(3.5, 2.2, 8.5), Vector3(-9, 1.2, -8))
		await _shot("v_%s_%s_3" % [id, t[0]], 1.0)
		_eye(Vector3(-40, 26, -82), Vector3(0, 3, 0))
		await _shot("v_%s_%s_xa" % [id, t[0]], 1.0)


func _houses() -> void:
	_time(-40.0)
	var done := {}
	for w: Dictionary in v.info.works:
		if done.has(w.form):
			continue
		done[w.form] = true
		var to: Vector2 = (w.get("face", Vector2.ZERO) - w.at).normalized() if w.at.length() > 1.0 else Vector2(0.3, -1).normalized()
		var from: Vector2 = w.at + to.rotated(0.55) * (w.r + 6.5)
		_eye(Vector3(from.x, 3.0, from.y), Vector3(w.at.x, 1.8, w.at.y))
		await _shot("w_%s_%s" % [id, w.form], 0.8)
		if v.indoors(Village.stand(game.planet, VillagePlan.frame(game.planet), w.at, 0.0, game.planet.shape.village_level).origin):
			from = w.at + to * (w.r * 0.55)
			_eye(Vector3(from.x, 1.5, from.y), Vector3(w.at.x - to.x * 3.0, 1.0, w.at.y - to.y * 3.0))
			await _shot("w_%s_%s_trong" % [id, w.form], 0.8)


## Từng người dân, chụp gần.
func _people() -> void:
	for one in v.folk:
		game.orbit.set_local_time(one.global_position.normalized(), -40.0)
		one.set_process(false)
		one.set_physics_process(false)
		var up := one.global_position.normalized()
		var ahead := -one.global_basis.z.normalized()
		_look(one.global_position + ahead * 2.6 + ahead.cross(up) * 1.1 + up * 1.5, one.global_position + up * 0.85)
		await _shot("d_%s_%s" % [id, one.id], 0.6)


func _spots() -> void:
	for i in game.planet.shape.spots.size():
		var s := game.planet.shape.spots[i]
		game.orbit.set_local_time(s.dir, -40.0)
		_eye(Vector3(5.5, 3.2, -9.5), Vector3(0, 1.6, 0), VillagePlan.frame(game.planet, i), s.level)
		await _shot("s_%s_%s" % [id, s.kind], 1.0)
	if not game.planet.bridge.is_empty():
		var b := game.planet.bridge
		game.orbit.set_local_time(b.dir, -40.0)
		var at: Vector3 = b.dir * (game.planet.radius + b.a)
		var way := (b.side as Vector3).cross(b.dir)
		var from: Vector3 = at + way * 12.0 + b.side * 5.0 + b.dir * 4.5
		_look(from, at)
		await _shot("s_goc_bridge", 1.0)
	if game.planet.market_dir != Vector3.ZERO:
		var d := game.planet.market_dir
		game.orbit.set_local_time(d, -40.0)
		var at := d * game.planet.floor_radius(d)
		var way := (game.planet.spawn_dir - d * game.planet.spawn_dir.dot(d)).normalized()
		var from := at + way * 10.0 + way.cross(d) * 6.0 + d * 3.5
		_look(from, at + d)
		await _shot("s_goc_market", 1.0)


## Cửa đóng và mở, nằm, ngồi, leo thang: một ảnh nhìn từ ngoài, một ảnh đúng máy quay của người chơi.
func _things() -> void:
	_time(-30.0)
	Progress.hp = 60.0
	game.vitals.god = true
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.far = 900.0
	add_child(cam)
	var outside := func(at: Vector3, aim: Vector3) -> void:
		cam.global_transform = Transform3D(Basis.looking_at(aim - at, at.normalized()), at)
		cam.make_current()
	var h := v.handles
	var done := {}
	for one in v.folk:
		one.set_process(false)
		one.hide()
	for d in h.doors:
		var key := "%s%.1f" % [d.style, d.half]
		if done.has(key):
			continue
		done[key] = true
		for open: bool in [false, true]:
			p.put(d.frame * Vector3(-1.0, 0.1, -2.2))
			p.look_toward(d.at)
			h.turn(d, open, p.global_position)
			outside.call(d.frame * Vector3(1.7, 1.7, -4.4), d.at)
			await _shot("h_%s_cua%d_%s" % [id, done.size(), "mo" if open else "dong"], 1.0)
	for d in h.doors:
		h.turn(d, true, p.global_position)
	var n := 0
	for a in h.list:
		if a.kind in ["door", "use"]:
			continue
		var name_of := "h_%s_%s%d" % [id, a.kind, n]
		n += 1
		p.first_person = "mat" in OS.get_cmdline_user_args()
		if a.kind == "climb":
			if a.has("wet"):
				p.put(a.top)
			else:
				p.put(a.foot + a.out)
			p.look_toward(a.head)
			await get_tree().create_timer(0.3).timeout
			h.use(a)
			_key_w(not a.has("wet"))
			await get_tree().create_timer(1.3).timeout
			var side := (a.out as Vector3).cross((a.head as Vector3).normalized())
			outside.call(p.global_position + a.out * 2.4 + side * 2.6 + p.up_direction * 1.0, p.global_position + p.up_direction * 0.5)
			await _shot(name_of + "_a", 0.02)
			p.camera.make_current()
			await _shot(name_of + "_b", 0.4)
			_key_w(false)
			p.perch.drop()
			await get_tree().create_timer(0.8).timeout
			continue
		p.put(a.at + (a.at as Vector3).normalized() * 0.3)
		h.use(a)
		await get_tree().create_timer(0.8).timeout
		if a.kind != "scope":
			var up := p.global_position.normalized()
			outside.call(p.global_position + p.body.global_basis * Vector3(1.0, 1.35, -1.5), p.global_position + up * 0.35)
			await _shot(name_of + "_a", 0.3)
			p.camera.make_current()
		await _shot(name_of + "_b", 0.5)
		p.perch.leave()
		await get_tree().create_timer(0.7).timeout


func _key_w(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_W
	e.physical_keycode = KEY_W
	e.pressed = down
	Input.parse_input_event(e)


## Hộp thoại mời việc, dòng việc đang làm, bản đồ lớn có làng, quầy hàng và bộ trang phục được tặng.
func _words() -> void:
	_time(-40.0)
	var boss: String = VillageData.FOLK.keys().filter(func(who: String) -> bool: return VillageData.FOLK[who].home == id and VillageData.FOLK[who].get("job", false))[0]
	var one := v.villager(boss)
	var up := one.global_position.normalized()
	p.place_at((up + one.global_basis.z.normalized() * 1.9 / game.planet.radius).normalized(), 0.15)
	p.look_toward(one.global_position, -0.1)
	await _shot("n_%s_gap" % id, 1.5)
	game.talk.open(one)
	while game.talk._page < game.talk._pages.size() - 1:
		game.talk._shown = 999.0
		game.talk.next()
	game.talk._shown = 999.0
	await _shot("n_%s_moi" % id, 0.5)
	game.talk.next()
	p.place_at(game.planet.fauna.beside(game.planet.shape.village, 1.0, 45.0), 0.2)
	p.look_toward(game.planet.shape.village * game.planet.radius, 0.0)
	await _shot("n_%s_viec" % id, 2.5)
	Progress.seen[id] = [-1, 0, 1]
	var menu := game.get_node("PauseMenu")
	menu._open_quick(menu.map)
	await _shot("n_%s_ban_do" % id, 1.0)
	if id == "bang":
		menu.get_node("%Shop").stall = v.info.stall
		menu._open_quick(menu.get_node("%Shop"))
		await _shot("n_bang_quay", 1.0)
	menu._open_quick(menu.get_node("%Guide"))
	await _shot("n_%s_huong_dan" % id, 0.6)
	menu._set_paused(false)
	Progress.friends[id] = 6
	Looks.wear(VillageData.GIFTS[id])
	p.place_at(up, 0.3)
	p.front = true
	await _shot("n_%s_ao" % id, 1.5)


## Khung hình mỗi giây giữa làng ban đêm, so với đúng chỗ đó khi không dựng làng (thêm "tat").
func _measure() -> void:
	_time(175.0)
	await get_tree().create_timer(3.0).timeout
	var worst := INF
	var sum := 0.0
	for i in 8:
		var a := i * TAU / 8.0
		_eye(Vector3(0, 2.2, 0), Vector3(cos(a) * 12.0, 1.6, sin(a) * 12.0))
		await get_tree().create_timer(0.5).timeout
		var from := Time.get_ticks_usec()
		for k in 150:
			await get_tree().process_frame
		var fps := 150.0e6 / (Time.get_ticks_usec() - from)
		worst = minf(worst, fps)
		sum += fps / 8.0
	print("ĐO %s %s: trung bình %.0f, thấp nhất %.0f khung hình mỗi giây" % [id, "không làng" if game.planet.village == null else "có làng", sum, worst])
