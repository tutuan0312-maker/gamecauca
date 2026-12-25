extends Node
## Kiểm tra logic, không cần màn hình:
## godot --headless --fixed-fps 60 --path . res://Tests/Checks.tscn

var game: SolarSystem
var p: Player
var failed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	var up := game.planet.spawn_dir
	print("cây: ", game.planet.ecosystem.tree_count, " | điểm suối: ", game.planet.shape.river.size())
	await _wait(1.5)
	_check("đứng trên mặt đất lúc bắt đầu", p.is_on_floor())

	# Phím thật, đi qua đúng đường nhập liệu của game.
	await _tap(KEY_SPACE)
	await _wait(0.15)
	_check("Space: nhảy", p.mode == Player.Mode.WALK and not p.is_on_floor())
	await _tap(KEY_SPACE)
	_check("Space lần hai: bay", p.mode == Player.Mode.FLY)
	await _tap(KEY_F)
	_check("F không còn tắt bay", p.mode == Player.Mode.FLY)
	_key(KEY_CTRL, true)
	await _until(func() -> bool: return p.mode == Player.Mode.WALK, 8.0)
	_key(KEY_CTRL, false)
	_check("Ctrl: hạ xuống rồi tự đáp", p.mode == Player.Mode.WALK)
	await _wait(2.0)
	_key(KEY_W, true)
	var from := p.global_position
	await _wait(2.0)
	_key(KEY_W, false)
	_check("W: đi bộ", from.distance_to(p.global_position) > 5.0)
	await _tap(KEY_ESCAPE)
	_check("Esc: tạm dừng", get_tree().paused and game.get_node("PauseMenu").visible)
	var menu := game.get_node("PauseMenu")
	menu.get_node("%GuideButton").pressed.emit()
	_check("nút Hướng dẫn mở bảng", menu.get_node("%Guide").visible and not menu.get_node("%List").visible)
	await _tap(KEY_ESCAPE)
	_check("Esc trong hướng dẫn: về menu", get_tree().paused and menu.get_node("%List").visible)
	await _tap(KEY_ESCAPE)
	_check("Esc lần nữa: chơi tiếp", not get_tree().paused)

	await _tap(KEY_C)
	await _wait(1.0)
	var eye := p.camera.global_position.distance_to(p.global_position)
	_check("C: góc nhìn thứ nhất", p.first_person and eye < 2.0)
	await _tap(KEY_C)
	await _wait(1.0)
	var ahead := p.camera.global_position - p.global_position
	_check("C lần nữa: góc nhìn thứ hai, camera trước mặt và nhìn vào mèo", p.front and not p.first_person and ahead.dot(p._forward) > 2.0 and ahead.dot(-p.body.global_basis.z) > 2.0 and -p.camera.global_basis.z.dot(p._forward) < -0.8)
	await _tap(KEY_C)
	await _wait(2.0)
	_check("C lần ba: góc nhìn thứ ba", not p.front and not p.first_person and p.camera.global_position.distance_to(p.global_position) > 3.0)

	await _jet()

	# Bay từ mặt đất ra không gian rồi hạ xuống.
	p.place_at(up, 1.0)
	await _wait(0.5)
	p._set_fly(true)
	_key(KEY_SPACE, true)
	var t := await _until(func() -> bool: return p.altitude > 420.0, 40.0)
	_key(KEY_SPACE, false)
	_check("ra không gian (%.1f giây)" % t, p.altitude > 420.0)
	await _wait(4.0)
	var drift := p.altitude
	await _wait(2.0)
	_check("ngoài không gian thả tay thì trôi, không rơi", p.free and absf(p.altitude - drift) < 3.0)
	_key(KEY_CTRL, true)
	t = await _until(func() -> bool: return p.mode != Player.Mode.FLY, 40.0)
	_key(KEY_CTRL, false)
	await _wait(1.0)
	_check("hạ cánh (%.1f giây)" % t, p.mode != Player.Mode.FLY and absf(p.clearance) < 2.5)

	# Lao thẳng xuống đất ở tốc độ tối đa, không được xuyên qua.
	p.place_at(up, 500.0)
	p._pitch = -1.45
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	var deepest := INF
	for i in 900:
		await get_tree().physics_frame
		deepest = minf(deepest, p.clearance)
	_check("lao xuống không xuyên đất (thấp nhất %.2f m)" % deepest, deepest > -1.0)

	_key(KEY_W, false)
	_key(KEY_SHIFT, false)

	await _feet()
	await _dry()
	await _scope()

	# Chạy lung tung khắp hành tinh, gồm núi, rừng, bờ biển.
	_key(KEY_SHIFT, true)
	_key(KEY_W, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var worst := 0.0
	var wettest := 0.0
	var stuck := 0
	var poked := 0
	var fell := 0
	var ball := SphereShape3D.new()
	ball.radius = 0.09
	var near := PhysicsShapeQueryParameters3D.new()
	near.shape = ball
	near.collision_mask = 5
	near.exclude = [p.get_rid()]
	p.first_person = true
	for i in 12:
		p.place_at(_land(rng), 1.0)
		p._pitch = 0.0
		var a := p.global_position
		for k in 480:
			await get_tree().physics_frame
			worst = minf(worst, p.clearance)
			# Mặt đất thật (lưới tam giác) phải luôn nằm bên dưới người.
			var here := p.global_position
			var ray := PhysicsRayQueryParameters3D.create(here + p.up_direction * 1.2, here - p.up_direction * 60.0, 1, [p.get_rid()])
			ray.hit_back_faces = false
			if k % 4 == 0 and p.planet.shape.liquid_depth(here.normalized()) <= 0.0 and p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				fell += 1
			near.transform.origin = p.camera.global_position
			if k > 20 and not p.get_world_3d().direct_space_state.intersect_shape(near, 1).is_empty():
				poked += 1
			if p.clearance < 0.3:
				wettest = maxf(wettest, p.planet.shape.liquid_depth(p.global_position.normalized()))
		if a.distance_to(p.global_position) < 3.0:
			stuck += 1
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	p.first_person = false
	_check("góc nhìn thứ nhất: mắt không chui vào vật thể (%d lần)" % poked, poked == 0)
	print("chạy 12 nơi: thấp nhất %.2f m, nước sâu nhất từng đứng %.2f m, bị kẹt %d" % [worst, wettest, stuck])
	_check("không lọt xuống đất ở đâu cả (%d lần)" % fell, fell == 0 and worst > -5.0)
	_check("không bao giờ xuống nước sâu", wettest < 0.8)
	_check("ít khi bị kẹt", stuck <= 2)

	# Mini map: vật ở trước mặt nằm phía trên, bên phải nằm bên phải.
	p.place_at(p.planet.spawn_dir, 0.5)
	await _wait(0.5)
	up = p.up_direction
	var map := game.hud.minimap
	var north := map.locate(p.global_position + p._forward * 30.0)
	var east := map.locate(p.global_position + p._forward.cross(up) * 30.0)
	var rim := map.locate(-p.global_position + p._forward * 40.0)
	_check("mini map đúng hướng", north.y < -0.1 and absf(north.x) < 0.02 and east.x > 0.1 and absf(east.y) < 0.02 and rim.length() <= MiniMap.RIM + 0.001)
	await _tap(KEY_M)
	_check("M: mở bản đồ lớn", menu.map.visible and get_tree().paused)
	await _tap(KEY_M)
	_check("M lần nữa: đóng lại", not menu.visible and not get_tree().paused)
	_check("mini map nằm góc dưới bên trái", map.global_position.x < 60.0 and map.global_position.y + map.size.y > get_viewport().get_visible_rect().size.y - 80.0)

	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	get_tree().quit(failed)


func _land(rng: RandomNumberGenerator) -> Vector3:
	for i in 5000:
		var d := TerrainShape.random_dir(rng)
		if p.planet.shape.height(d) > 1.0 and p.planet.shape.liquid_depth(d) <= 0.0:
			return d
	return p.planet.spawn_dir


## Giữ Space bay lên, thả ra thì luôn rơi chậm; rơi từ trên cao thì đai tên lửa tự bật.
func _jet() -> void:
	p.place_at(p.planet.spawn_dir, 0.5)
	await _wait(0.5)
	await _tap(KEY_SPACE)
	await _wait(0.1)
	_key(KEY_SPACE, true)
	await _wait(2.5)
	var high := p.clearance
	_check("giữ Space: mức 2, bay lên (%.0f m)" % high, p.jet == 2 and high > 12.0)
	_key(KEY_SPACE, false)
	await _wait(2.0)
	_check("thả Space: mức 1, đang rơi chậm (%.1f m/s)" % p.velocity.dot(p.up_direction), p.jet == 1 and p.velocity.dot(p.up_direction) < -0.8 and p.velocity.dot(p.up_direction) > -9.5)
	_key(KEY_W, true)
	var before := p.clearance
	await _wait(1.5)
	_key(KEY_W, false)
	_check("bay ngang mà không giữ Space vẫn rơi", p.altitude < before + p.planet.radius and p.velocity.dot(p.up_direction) < -0.5 or p.mode == Player.Mode.WALK)
	# Trên biển thì lơ lửng sát mặt nước thay vì chạm đất.
	var t := await _until(func() -> bool: return p.mode == Player.Mode.WALK or p.clearance < 1.7, 25.0)
	_check("tự hạ tới nơi (%.1f giây)" % t, t < 25.0)
	p.place_at(p.planet.spawn_dir, 45.0)
	p.mode = Player.Mode.WALK
	var fastest := 0.0
	var lit := false
	t = 0.0
	while t < 30.0 and not (p.is_on_floor() and p.mode == Player.Mode.WALK):
		await get_tree().physics_frame
		t += 1.0 / 60.0
		fastest = minf(fastest, p.velocity.dot(p.up_direction))
		lit = lit or p.jet == 1
	_check("rơi từ 45 m: đai tự bật, chậm lại (nhanh nhất %.1f m/s, %.1f giây)" % [fastest, t], lit and fastest > -12.0 and t > 4.0 and t < 25.0)


## Đo khe hở giữa đế giày và mặt đất trên sườn dốc.
func _feet() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var gaps: Array[float] = []
	var old := 0.0
	var n := 0
	for i in 20000:
		if n >= 12:
			break
		var d := TerrainShape.random_dir(rng)
		var tilt := p.planet.shape.normal(d).dot(d)
		if tilt > 0.85 or tilt < 0.68 or p.planet.shape.height(d) < 5.0:
			continue
		p.place_at(d, 0.3)
		await _wait(0.9)
		if not p.is_on_floor():
			continue
		n += 1
		var up := p.up_direction
		for sole in p.body.sole_points():
			var hit := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(sole + up * 0.6, sole - up * 1.5, 1, [p.get_rid()]))
			if hit:
				gaps.append((sole - hit.position).dot(up))
		var under := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.global_position + up * 0.6, p.global_position - up * 1.5, 1, [p.get_rid()]))
		if under:
			old = maxf(old, (p.global_position - under.position).dot(up))
	print("%d chỗ dốc: khe hở đế giày %.3f..%.3f m (nếu không co chân: tới %.3f m)" % [n, gaps.min(), gaps.max(), old])
	_check("bàn chân chạm đất trên sườn dốc", n >= 6 and gaps.max() < 0.06 and gaps.min() > -0.08)


## Đi bộ, nhảy, bay và rơi vào nước đều không xuống được.
func _dry() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var shape := p.planet.shape
	var worst := 0.0
	var tried := 0
	for i in 60000:
		if tried >= 6:
			break
		var d := TerrainShape.random_dir(rng)
		var h := shape.height(d)
		if h < 0.4 or h > 1.2:
			continue
		var side := d.cross(TerrainShape.random_dir(rng)).normalized()
		var sea := d.rotated(side, 14.0 / p.planet.radius)
		if shape.height(sea) > -2.0:
			continue
		tried += 1
		p.place_at(d, 0.3)
		p.look_toward(sea * p.planet.radius)
		await _wait(0.4)
		_key(KEY_SHIFT, true)
		_key(KEY_W, true)
		for k in 200:
			if k == 60:
				_key(KEY_SPACE, true)
			if k == 64:
				_key(KEY_SPACE, false)
			await get_tree().physics_frame
			if p.mode == Player.Mode.WALK:
				worst = maxf(worst, shape.liquid_depth(p.global_position.normalized()) if p.clearance < 0.3 else 0.0)
		_key(KEY_W, false)
		_key(KEY_SHIFT, false)
	print("chạy ra biển %d lần: lội sâu nhất %.2f m" % [tried, worst])
	_check("đi bộ không xuống được nước", tried == 6 and worst < 0.6)
	for i in 3000:
		var d := TerrainShape.random_dir(rng)
		if shape.height(d) < -5.0:
			p.place_at(d, 12.0)
			break
	_key(KEY_CTRL, true)
	var low := INF
	for k in 300:
		await get_tree().physics_frame
		low = minf(low, p.clearance)
	_key(KEY_CTRL, false)
	_check("bay hạ xuống biển thì lơ lửng bên trên (%.2f m)" % low, low > -0.1 and p.mode == Player.Mode.FLY)
	p.mode = Player.Mode.WALK
	await _wait(2.0)
	_check("rơi xuống biển thì balo tự đỡ", p.mode == Player.Mode.FLY and p.clearance > -0.1)


func _scope() -> void:
	p.place_at(p.planet.spawn_dir, 0.5)
	_key(KEY_R, true)
	await _wait(0.6)
	_check("giữ R ở góc nhìn thứ ba: mượn mắt mèo để soi (%.0f độ)" % p.camera.fov, p.camera.fov < 15.0 and p._cam_dist < 0.3 and not p.first_person)
	_key(KEY_R, false)
	await _wait(1.5)
	_check("thả R: về lại sau lưng", p.camera.fov > 60.0 and p._cam_dist > 4.0)
	await _tap(KEY_C)
	_key(KEY_R, true)
	await _wait(0.8)
	_check("giữ R ở góc nhìn thứ nhất: zoom (%.0f độ)" % p.camera.fov, p.camera.fov < 15.0 and game.hud._scope.visible)
	_key(KEY_R, false)
	await _wait(0.8)
	_check("thả R: về bình thường", p.camera.fov > 60.0 and not game.hud._scope.visible)
	await _tap(KEY_C)
	await _tap(KEY_C)


## Bấm hoặc thả chuột trái ở giữa màn hình, đi qua đúng đường nhập liệu của game.
func _click(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = get_viewport().get_visible_rect().size * 0.5
	e.global_position = e.position
	Input.parse_input_event(e)


func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)


func _tap(code: Key) -> void:
	_key(code, true)
	await _wait(0.06)
	_key(code, false)
	await _wait(0.06)


## Vào khu khó qua cửa rồi đứng ở một chỗ bên trong; đặt thẳng vào giữa thì khu đuổi về cửa.
func _into_zone(z: HardZone, at: Vector3) -> void:
	if not z.inside:
		var gate := z.gate_point()
		p.put(gate)
		await _wait(0.1)
		p.put(z.spot(z.polar(gate).x, z.info.wide - 0.4, z.high(gate)))
		await get_tree().process_frame
		await get_tree().process_frame
	p.put(at)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _until(done: Callable, limit: float) -> float:
	var t := 0.0
	while t < limit and not done.call():
		await get_tree().physics_frame
		t += 1.0 / 60.0
	return t


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "LỖI", what])
	if not ok:
		failed += 1
