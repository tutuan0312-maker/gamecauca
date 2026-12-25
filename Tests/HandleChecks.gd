extends "res://Tests/Checks.gd"
## Cửa, thang, giường, ghế và những trò nhỏ trong làng: làm thử từng cái bằng phím thật, rồi thử mọi cách bị cắt ngang.
## godot --headless --fixed-fps 60 --path . res://Tests/HandleChecks.tscn -- goc   (không thêm mã hành tinh thì thử cả bảy làng, "ngat" chỉ thử phần bị cắt ngang)

var v: Village


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	var args := OS.get_cmdline_user_args()
	var towns: Array = VillageData.TOWNS.keys().filter(func(id: String) -> bool: return args.is_empty() or id in args)
	for id: String in towns:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
			await _wait(0.5)
		await _town(id)
	if args.is_empty() or "ngat" in args:
		await _cut_short()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d LỖI" % failed)
	game.quit_game(failed)


func _folk(on: bool) -> void:
	for one in v.folk:
		one.set_process(on)
		one.visible = on


func _town(id: String) -> void:
	v = game.planet.village
	_folk(false)
	game.orbit.set_local_time(game.planet.shape.village, -20.0)
	var h := v.handles
	var kinds := {}
	for a in h.list:
		kinds[a.kind] = int(kinds.get(a.kind, 0)) + 1
	print("%s: %s" % [id, kinds])
	_check("%s: đủ cửa, thang, giường, ghế và trò nhỏ" % id, kinds.get("door", 0) >= 3 and kinds.get("climb", 0) >= 0 and kinds.get("bed", 0) >= 3 and kinds.get("seat", 0) >= 6 and kinds.get("use", 0) >= 7)
	for d in h.doors:
		await _through(id, d)
	for d in h.doors:  # những bài sau cần vào được trong nhà
		h.turn(d, true, p.global_position)
	var bad := {}
	for a in h.list:
		if a.kind == "door":
			continue
		var why := ""
		if a.kind == "climb":
			why = await _up_and_down(a)
		else:
			why = await _try(a)
		if why != "":
			bad.get_or_add(a.kind, []).append("%s %s: %s" % [a.get("words", "thang"), VillagePlan.into(game.planet, VillagePlan.frame(game.planet), h._spot(a, p.global_position).normalized()).snappedf(0.1), why])
	for kind: String in ["climb", "bed", "seat", "scope", "use"]:
		if kinds.has(kind):
			_check("%s: %s: %d cái đều dùng được %s" % [id, kind, kinds[kind], "\n        ".join(bad.get(kind, []))], not bad.has(kind))
	_folk(true)


## Đặt người ở một điểm quanh `at`, nhìn vào nó, tới khi lời nhắc đúng là của việc ấy.
func _beside(a: Dictionary) -> bool:
	var h := v.handles
	var at := h._spot(a, p.global_position)
	var up := at.normalized()
	var side := up.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var space := p.get_world_3d().direct_space_state
	var man := CapsuleShape3D.new()
	man.radius = 0.40
	man.height = 1.5
	for far: float in [1.0, 1.35, 1.7, 2.2]:
		if far > a.get("reach", Handles.REACH):
			break
		for i in 16:
			var from := at + side.rotated(up, TAU * i / 16.0) * far
			var ray := PhysicsRayQueryParameters3D.create(from + up * 0.9, from - up * 2.6, 1, [p.get_rid()])
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or hit.normal.dot(up) < 0.8 or game.planet.shape.liquid_depth(from.normalized()) > 0.1 and hit.position.length() < game.planet.radius:
				continue
			var body := PhysicsShapeQueryParameters3D.new()
			body.shape = man
			body.transform = Transform3D(Basis(Quaternion(Vector3.UP, up)), hit.position + up * 0.95)
			body.collision_mask = 1
			body.exclude = [p.get_rid()]
			if not space.intersect_shape(body, 1).is_empty():
				continue
			# Khe hẹp không có đường đi ra thì người chơi cũng chẳng vào tới.
			p.put(hit.position + up * 0.06)
			var ways := 0
			for k in 12:
				ways += int(not p.test_move(p.global_transform.translated(up * 0.1), side.rotated(up, TAU * k / 12.0) * 0.6))
			if ways < 2:
				continue
			if ways < 6 and not await _free():
				await _climb_out(hit.position)
				continue
			p.put(hit.position + up * 0.06)
			p.look_toward(at)
			await _wait(0.45)
			h._scan = 0.0
			await _wait(0.06)
			if p.is_on_floor() and p.mode == Player.Mode.WALK and h.nearest(p) == a:
				return true
	return false


## Hốc hẹp mà bước chân không ra được thì phải bay lên được, nếu không là bẫy nhốt người.
func _climb_out(at: Vector3) -> void:
	p.put(at + at.normalized() * 0.06)
	await _wait(0.2)
	await _tap(KEY_SPACE)
	await _wait(0.15)
	_key(KEY_SPACE, true)
	await _wait(1.2)
	_key(KEY_SPACE, false)
	var high := p.global_position.length() - at.length()
	if high < 1.5:
		_check("hốc ở %s: bay lên không thoát (%.1f m)" % [VillagePlan.into(game.planet, VillagePlan.frame(game.planet), at.normalized()), high], false)


## Đứng dậy, bước đi được chứ không kẹt.
func _free() -> bool:
	var from := p.global_position
	var far := 0.0
	for turn in 12:  # bốn hướng đi nhanh, rồi tám hướng đi lâu hơn cho chỗ hẹp và lầy
		p.look_toward(p.global_position + p._forward.rotated(p.up_direction, PI * 0.5 if turn < 4 else PI * 0.25) * 5.0)
		_key(KEY_W, true)
		await _wait(0.35 if turn < 4 else 1.0)
		_key(KEY_W, false)
		await _wait(0.1)
		far = maxf(far, from.distance_to(p.global_position))
		if far > 1.0:
			return true
	return false


func _try(a: Dictionary) -> String:
	if not await _beside(a):
		return "không tìm được chỗ đứng để bấm F"
	if game.touch.prompt != "F: " + v.handles.words(a):
		return "lời nhắc sai: " + game.touch.prompt
	var stood := p.global_position
	await _tap(KEY_F)
	if a.kind == "use":
		if a.has("lamp"):
			if not a.house.get("off", false):
				return "đèn không tắt"
			await _tap(KEY_F)
			return "đèn không thắp lại" if a.house.get("off", false) else ""
		return "" if a.get("turn", 0) > 0 or a.has("own") else "không có gì xảy ra"
	await _wait(0.9)
	if not p.perch.used:
		return "không ngồi, nằm được"
	var want: Vector3 = p.perch._place()
	if p.global_position.distance_to(want) > 0.12:
		return "chưa vào đúng chỗ, lệch %.2f m" % p.global_position.distance_to(want)
	if a.has("play"):
		await _tap(KEY_F)
		if a.get("turn", 0) == 0:
			return "trò của ghế không chạy"
	var eye := p.camera.global_position
	if p.camera.global_position.distance_to(p.global_position) > 9.0 or eye.length() < game.planet.radius - 1.0 and a.kind != "scope":
		return "máy quay lạc"
	if a.kind == "scope":
		if p.camera.fov > 20.0:
			return "ống nhòm không phóng to"
		await _tap(KEY_F)
	else:
		await _tap(KEY_SPACE)
	await _wait(0.9)
	if p.perch.used or not p.is_on_floor():
		return "không đứng dậy được"
	if p.global_position.distance_to(stood) > 0.5:
		return "đứng dậy lệch %.1f m" % p.global_position.distance_to(stood)
	stood = p.global_position
	return "" if await _free() else "đứng dậy thì kẹt ở %s, cao %.2f, sâu %.2f, %s" % [VillagePlan.into(game.planet, VillagePlan.frame(game.planet), stood.normalized()), stood.length() - game.planet.radius, game.planet.shape.liquid_depth(stood.normalized()), p.mode]


func _up_and_down(a: Dictionary) -> String:
	var up: Vector3 = (a.foot as Vector3).normalized()
	if a.has("wet"):  # thang xuống nước: chỉ vào từ trên bè
		p.put(a.top + up * 0.05)
		p.look_toward(a.head)
		await _wait(0.6)
	else:
		p.put(a.foot + a.out * 1.0 + up * 0.1)
		p.look_toward(a.head)
		await _wait(0.6)
		if v.handles.nearest(p) != a:
			return "đứng dưới chân không thấy lời nhắc"
		await _tap(KEY_F)
		_key(KEY_W, true)
		var t := await _until(func() -> bool: return not p.perch.used, 8.0)
		_key(KEY_W, false)
		await _wait(0.5)
		if t >= 8.0 or not p.is_on_floor() or p.global_position.distance_to(a.top) > 0.7:
			return "leo lên không tới nơi (%.1f giây, cách đỉnh %.1f m)" % [t, p.global_position.distance_to(a.top)]
	v.handles._scan = 0.0
	p.look_toward(a.head)
	await _wait(0.1)
	if v.handles.nearest(p) != a:
		return "ở trên không thấy lời nhắc xuống: " + game.touch.prompt
	await _tap(KEY_F)
	await _wait(0.4)
	_key(KEY_S, true)
	var t := await _until(func() -> bool: return not p.perch.used, 7.0 if not a.has("wet") else 1.5)
	_key(KEY_S, false)
	if a.has("wet"):
		if not p.perch.used or not p.perch._dipped:
			return "không nhúng được chân"
		_key(KEY_W, true)
		await _until(func() -> bool: return not p.perch.used, 4.0)
		_key(KEY_W, false)
	await _wait(0.4)
	if p.perch.used or not p.is_on_floor() or p.mode != Player.Mode.WALK:
		return "leo xuống không chạm đất (%.1f giây)" % t
	# Buông tay giữa chừng thì rơi, không dính lại.
	if not a.has("wet"):
		p.look_toward(a.head)
		v.handles._scan = 0.0
		await _wait(0.1)
		await _tap(KEY_F)
		_key(KEY_W, true)
		await _wait(1.0)
		_key(KEY_W, false)
		await _tap(KEY_SPACE)
		if p.perch.used:
			return "Space không buông tay"
		t = await _until(func() -> bool: return p.is_on_floor() and p.mode == Player.Mode.WALK, 12.0)
		if t >= 12.0:
			return "buông tay thì treo lơ lửng"
	else:  # buông tay phía trên mặt nước thì cũng phải lên lại bè được
		p.look_toward(a.head)
		v.handles._scan = 0.0
		await _wait(0.1)
		await _tap(KEY_F)
		await _wait(0.6)
		await _tap(KEY_SPACE)
		await _wait(1.0)
		p.look_toward(p.global_position - a.out * 5.0)
		_key(KEY_W, true)
		t = await _until(func() -> bool: return p.is_on_floor() and p.global_position.length() > (a.top as Vector3).length() - 0.3 and (p.global_position - a.top).dot(a.out) < 0.2, 6.0)
		_key(KEY_W, false)
		if t >= 6.0:
			return "buông tay ngoài mép bè thì không về lại được (cách %.1f m)" % p.global_position.distance_to(a.top)
	return ""


## Cửa: đóng thì chặn, F thì mở về phía bên kia, đi qua được, đứng giữa ngưỡng thì không khép.
func _through(id: String, d: Dictionary) -> void:
	var frame: Transform3D = d.frame
	var up := frame.basis.y
	var h := v.handles
	var why := ""
	for way: float in [-1.0, 1.0]:  # từ ngoài vào, rồi từ trong ra
		if d.want:
			h.turn(d, false, p.global_position)
			await _wait(0.6)
		var from := frame * Vector3(0, 0.1, way * 1.35)
		var to := frame * Vector3(0, 0.1, -way * 1.3)
		p.put(from)
		p.look_toward(to)
		await _wait(0.5)
		_key(KEY_W, true)
		await _wait(0.8)
		_key(KEY_W, false)
		if (frame.affine_inverse() * p.global_position).z * way < 0.1:
			why = "cửa đóng mà đi xuyên qua được"
		await _wait(0.2)
		if h.nearest(p) != d:
			why = "không có lời nhắc mở cửa: " + game.touch.prompt
		await _tap(KEY_F)
		await _wait(0.6)
		if d.open < 0.99 or d.style in ["hinge", "iron"] and d.side != (1.0 if way > 0.0 else -1.0):
			why = "cửa không mở hoặc mở vào người"
		_key(KEY_W, true)
		var t := await _until(func() -> bool: return (frame.affine_inverse() * p.global_position).z * way < -0.6, 2.5)
		_key(KEY_W, false)
		if t >= 2.5:
			why = "mở rồi mà không qua được"
	p.put(frame * Vector3(0, 0.1, 0))
	await _wait(0.3)
	h.turn(d, false, p.global_position)
	await _wait(1.0)
	if d.open < 0.9 or not (d.col as CollisionShape3D).disabled:
		why = "khép vào người đang đứng giữa cửa"
	p.put(frame * Vector3(0, 0.1, 2.2))
	await _wait(1.0)
	if d.open > 0.0:
		h.turn(d, false, p.global_position)
		await _wait(0.8)
	if d.open > 0.0:
		why = "tránh ra rồi mà cửa không khép"
	h.turn(d, true, p.global_position)
	p.put(frame * Vector3(0, 0.1, 16.0) + up * 4.0)
	await _wait(1.2)
	if d.want:
		why = "đi xa mà cửa không tự đóng (cách %.0f m, khách %s)" % [p.global_position.distance_to(d.at), d.get("guest", false)]
	_check("%s: cửa %s: chặn, mở, qua lại, không kẹp người %s" % [id, d.style, why], why == "")


func _bed() -> Dictionary:
	return v.handles.list.filter(func(a: Dictionary) -> bool: return a.kind == "bed")[0]


## Đang nằm, ngồi hay leo mà bị đánh, choáng, chết, dời đi, gọi tàu, đổi hành tinh.
func _cut_short() -> void:
	if game.planet.planet_id != "goc":
		game.enter(Planet.create("goc"))
		await _wait(0.5)
	v = game.planet.village
	_folk(false)
	var h := v.handles
	for d in h.doors:
		h.turn(d, true, p.global_position)
	var bed := _bed()
	var ladder: Dictionary = h.list.filter(func(a: Dictionary) -> bool: return a.kind == "climb")[0]
	game.vitals.god = false
	game.calm_beasts = true

	# Ngủ tới tối rồi ngủ tới sáng.
	game.orbit.set_local_time(game.planet.shape.village, -20.0)
	_check("tới được cạnh giường", await _beside(bed))
	Progress.hp = 40.0
	Progress.warmth = 35.0
	await _tap(KEY_F)
	await _wait(0.8)
	_check("nằm xuống: %s" % game.touch.prompt, p.body.lie > 0.95 and "ngủ tới tối" in game.touch.prompt)
	var angle := game.orbit._angle
	await _tap(KEY_F)
	await _wait(2.0)
	_check("ngủ thì trời chạy nhanh, màn hình tối", game.orbit.rush and p.perch.dark > 0.9 and absf(angle_difference(angle, game.orbit._angle)) > 0.3)
	var t := await _until(func() -> bool: return p.perch.sleep == 0, 30.0)
	_check("ngủ tới tối mất %.0f giây, máu 40 lên %.0f, thân nhiệt %.1f" % [t + 2.0, Progress.hp, Progress.warmth], not p.perch.is_day() and Progress.hp >= 79.0 and absf(Progress.warmth - Rules.NORMAL) < 0.4 and not game.orbit.rush and p.perch.used)
	Progress.hp = 40.0
	await _tap(KEY_F)
	t = await _until(func() -> bool: return p.perch.sleep == 0, 30.0)
	_check("ngủ tới sáng mất %.0f giây, chưa đủ 5 phút nên không hồi thêm máu (%.0f)" % [t, Progress.hp], p.perch.is_day() and Progress.hp < 45.0)
	await _tap(KEY_E)
	await _wait(1.0)
	_check("E: ngủ một mạch qua ngày hôm sau", p.perch.sleep == 1)
	_key(KEY_W, true)
	await _wait(0.8)
	_key(KEY_W, false)
	_check("bấm phím đi thì tỉnh và đứng dậy", p.perch.sleep == 0 and not p.perch.used and not game.orbit.rush)

	# Bị cắt ngang.
	Progress.hp = 100.0
	for part: String in ["đòn", "choáng", "dời đi", "chết"]:
		for a: Dictionary in [bed, ladder]:
			if a == ladder:
				p.put(a.foot + a.out * 1.0 + (a.foot as Vector3).normalized() * 0.1)
				p.look_toward(a.head)
				await _wait(0.6)
			else:
				await _beside(a)
			var stood := p.global_position
			await _tap(KEY_F)
			if a == ladder:
				_key(KEY_W, true)
			await _wait(1.0)
			_key(KEY_W, false)
			var was := p.perch.used
			match part:
				"đòn": game.vitals.hurt(12.0, "bài kiểm tra")
				"choáng": p.stun = 1.0
				"dời đi": p.place_at(game.planet.spawn_dir, 0.5)
				"chết": game.vitals.hurt(500.0, "bài kiểm tra")
			await _wait(0.1)
			var out := not p.perch.used
			t = await _until(func() -> bool: return p.is_on_floor() and p.mode == Player.Mode.WALK and p.stun <= 0.0 and not game.vitals.dead, 20.0)
			_check("%s lúc đang %s: rời ra ngay, đứng vững sau %.1f giây" % [part, "nằm" if a == bed else "leo", t], was and out and t < 20.0 and not game.orbit.rush and (part != "đòn" or a == ladder or p.global_position.distance_to(stood) < 0.5))
			_check("   và lại đi được", await _free())
			await _wait(1.0)
			Progress.hp = 100.0

	# Gọi tàu lúc đang ngồi, đổi hành tinh lúc đang nằm.
	var seat: Dictionary = h.list.filter(func(a: Dictionary) -> bool: return a.kind == "seat" and a.has("ride"))[0]
	_check("tới được xích đu", await _beside(seat))
	await _tap(KEY_F)
	await _wait(1.0)
	var a0 := p.global_position
	var swung := await _until(func() -> bool: return a0.distance_to(p.global_position) > 0.05, 30.0)  # nhịp đưa theo đồng hồ thật, bài kiểm tra thì chạy nhanh hơn
	_check("ngồi xích đu thì đung đưa theo", p.perch.used and swung < 30.0)
	p.carried = true
	await _wait(0.2)
	_check("bị luồng sáng của tàu nâng lên thì rời ghế", not p.perch.used)
	p.carried = false
	await _wait(1.0)
	await _beside(bed)
	await _tap(KEY_F)
	await _wait(0.6)
	await _tap(KEY_F)
	await _wait(0.6)
	game.enter(Planet.create("bang"))
	await _wait(1.0)
	_check("đổi hành tinh lúc đang ngủ: tỉnh dậy, rời giường", not p.perch.used and not game.orbit.rush and p.body.lie < 0.05 and p.perch.dark < 0.05)

	# Trong lều băng ở điểm nghỉ xa, thú dữ lại gần thì không ngủ.
	v = game.planet.village
	_folk(false)
	var far := v.handles.list.filter(func(a: Dictionary) -> bool: return a.kind == "bed" and (a.at as Vector3).normalized().distance_to(game.planet.shape.village) * game.planet.radius > 60.0)
	_check("có chỗ ngủ ngoài làng", not far.is_empty())
	if not far.is_empty():
		_check("tới được chỗ ngủ ngoài làng", await _beside(far[0]))
		await _tap(KEY_F)
		await _wait(0.5)
		game.hud.threat.set_process(false)
		game.hud.threat.level = 1
		await _tap(KEY_F)
		_check("có thú dữ rình thì không ngủ được", p.perch.used and p.perch.sleep == 0)
		game.hud.threat.set_process(true)
	game.vitals.god = true

	# Dân làng: chuông thì ngoái nhìn, có việc thì được nhắc trước cửa.
	_folk(true)
	game.enter(Planet.create("goc"))
	await _wait(0.6)
	v = game.planet.village
	var one := v.folk[0]
	one.hear(p.global_position)
	await _wait(0.1)
	_check("nghe tiếng động thì dừng lại nhìn", one._heed > 1.0)
