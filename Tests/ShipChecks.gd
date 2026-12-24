extends "res://Tests/Checks.gd"
## Kiểm tra tàu và các chuyến bay bằng phím giả lập:
## godot --headless --fixed-fps 60 --path . res://Tests/ShipChecks.tscn -- (trống) | near | far

var ship: Ship
var _warm := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	ship = game.ship
	await _wait(1.0)

	match " ".join(OS.get_cmdline_user_args()):
		"near": await _tour(["cat", "lua"])
		"far": await _tour(["bang", "nuoc", "bun", "tau", "goc"])
		_: await _ways()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Bay qua từng hành tinh, đáp xuống và đo nhiệt độ.
func _tour(list: Array) -> void:
	for id: String in list:
		await _trip(id)
	print("nhiệt độ đo được: ", _warm)
	_check("Lửa nóng hơn Cát 100 độ, Cát nóng hơn Verdant, Băng và Xác Tàu dưới 0 độ", _warm.get("lua", 999.0) > _warm.get("cat", 0.0) + 100.0 and _warm.get("cat", 99.0) > PlanetData.find("goc").temp[1] and _warm.get("bang", -1.0) < 0.0 and _warm.get("tau", -1.0) < 0.0)


## Gọi tàu, lên xuống tàu, lái, dừng giữa chừng.
func _ways() -> void:
	var order: Array = PlanetData.ALL.map(func(d: Dictionary) -> String: return d.id)
	var rising := true
	for i in 6:
		rising = rising and PlanetData.ALL[i].orbit < PlanetData.ALL[i + 1].orbit
	_check("thứ tự từ mặt trời: lửa, cát, nghĩa địa, gốc, xác tàu, nước, băng", order == ["lua", "cat", "bun", "goc", "tau", "nuoc", "bang"] and rising)
	var d0 := game.orbit.world_of("cat").length()
	game.orbit.time += 900.0
	_check("khoảng cách hành tinh thay đổi theo thời gian", absf(game.orbit.world_of("cat").length() - d0) > 500.0)
	game.orbit.time -= 900.0
	_times()

	_check("lúc đầu tàu nằm trong nhẫn", ship.state == Ship.State.STOWED and not ship.visible)
	await _tap(KEY_G)
	await _wait(0.3)
	_check("G: nhẫn chiếu tia, tàu đang phóng to", ship.state == Ship.State.GROWING and ship.fx._ray.visible and p.body.reach > 0.3 and ship.model.scale.x < 0.9)
	await _until(func() -> bool: return ship.state == Ship.State.HOVER, 5.0)
	var off := ship.global_position - p.global_position
	var up := p.up_direction
	var foot := ship.global_position.normalized()
	var gap := ship.global_position.length() - game.planet.floor_radius(foot)
	_check("tàu đứng trên mặt đất (hở %.1f m), cách người %.1f m, cửa quay về phía người" % [gap, off.length()], ship.parked and ship.model.upright == 1.0 and absf(gap) < 1.0 and off.length() > 5.0 and off.length() < 15.0 and (-ship.global_basis.z).dot(-off.normalized()) > 0.8)
	_check("tàu nằm trong tầm nhìn (lệch %.2f rad)" % p._forward.angle_to(off.slide(up)), p._forward.angle_to(off.slide(up)) < 0.75)
	await _tap(KEY_G)
	await _until(func() -> bool: return ship.state == Ship.State.STOWED, 5.0)
	_check("G lần nữa: thu vào nhẫn", not ship.visible)
	await _tap(KEY_G)
	await _until(func() -> bool: return ship.state == Ship.State.HOVER, 5.0)
	await _tap(KEY_F)
	await _wait(0.6)
	_check("F: đang lên thang vào tàu", ship.state == Ship.State.LIFTING and ship.fx._cone.visible != ship.parked and p.carried and not p.piloting)
	await _until(func() -> bool: return p.piloting, 6.0)
	_check("đã ở trong tàu", p.piloting and ship.state == Ship.State.FLYING and not p.body.visible)
	await _tap(KEY_C)
	await _tap(KEY_C)
	await _wait(1.5)
	var ahead: Vector3 = ship.global_basis.inverse() * (p.camera.global_position - ship.global_position)
	_check("góc nhìn thứ hai: camera trước mũi tàu, nhìn lại tàu", p.front and ahead.z < -10.0 and p.camera.global_basis.z.dot(-ship.global_basis.z) > 0.8 and ship.model.visible)
	await _tap(KEY_C)
	await _heavy()

	# Bay thử tốc độ tối đa bằng tay.
	await _leave()
	_check("bay ra không gian", ship.in_space())
	_check("mini map chuyển sang hệ sao", game.hud.minimap.showing_space())
	ship._look = Basis.looking_at(ship.global_position.normalized().cross(game.orbit.sun_dir).normalized(), ship.global_position.normalized())
	_key(KEY_W, true)
	await _wait(14.0)
	var fast := ship.speed
	_key(KEY_W, false)
	_check("nhanh gấp 10 lần bay thường (%.0f so với %.0f m/s)" % [fast, p.fly_speed_space], absf(fast / p.fly_speed_space - 10.0) < 0.6)

	# Dừng giữa chừng.
	await _board()
	await _leave()
	await _tap(KEY_2)
	await _tap(KEY_F)
	await _wait(4.0)
	_check("đang bay tự động", ship.state == Ship.State.TRIP)
	await _tap(KEY_S)
	_check("S: dừng chuyến bay", ship.state == Ship.State.FLYING)
	game.get_node("PauseMenu")._go_home()
	await _wait(1.0)
	_check("về chỗ xuất phát khi đang lái: ra khỏi tàu", not p.piloting and p.body.visible and p.is_on_floor())

	# Gọi tàu ở đảo mây.
	var island := game.planet.nearest_island(p.global_position)
	p.global_position = island.to_global(Vector3(0, 0.6, 3.0))
	p.velocity = Vector3.ZERO
	p.reset_physics_interpolation()
	await _wait(0.5)
	await _board()
	_check("gọi tàu ở đảo mây rồi lên được", p.piloting)
	await _tap(KEY_F)
	await _until(func() -> bool: return ship.state == Ship.State.STOWED, 14.0)
	await _wait(0.4)
	_check("xuống tàu ngay trên đảo mây", p.is_on_floor() and game.planet.island_distance(p.global_position) < 9.0)
	# Ra khỏi tàu giữa không gian.
	await _board()
	await _leave()
	await _tap(KEY_G)
	await _until(func() -> bool: return ship.state == Ship.State.STOWED, 9.0)
	_check("G trong không gian: ra ngoài, tàu vào nhẫn", not p.piloting and p.body.visible and p.mode == Player.Mode.FLY and p.altitude > 100.0)


## Mọi cặp hành tinh, ở nhiều thời điểm, đều bay 15-25 giây.
func _times() -> void:
	var low := INF
	var high := 0.0
	var near := INF
	var far := 0.0
	for t in range(0, 40000, 700):
		for a in PlanetData.ALL:
			for b in PlanetData.ALL:
				if a.id == b.id:
					continue
				var d := PlanetData.orbit_position(a, t).distance_to(PlanetData.orbit_position(b, t))
				near = minf(near, d)
				far = maxf(far, d)
				var s := clampf(remap(d, Ship.TRIP_SPAN.x, Ship.TRIP_SPAN.y, Ship.TRIP_TIME.x, Ship.TRIP_TIME.y), Ship.TRIP_TIME.x, Ship.TRIP_TIME.y)
				low = minf(low, s)
				high = maxf(high, s)
	print("khoảng cách %.1f..%.1f km, thời gian bay %.1f..%.1f giây" % [near / 1000.0, far / 1000.0, low, high])


## Gọi tàu nếu cần, rồi để luồng sáng hút lên.
func _board() -> void:
	if ship.state == Ship.State.STOWED:
		await _tap(KEY_G)
		await _until(func() -> bool: return ship.state == Ship.State.HOVER, 5.0)
	await _tap(KEY_F)
	await _until(func() -> bool: return p.piloting, 6.0)
	await _wait(0.1)


## Tàu nặng: vẩy chuột mạnh thì vẫn xoay từ từ, có giới hạn, không lắc qua lại.
func _heavy() -> void:
	_key(KEY_SPACE, true)
	await _wait(3.0)
	_key(KEY_SPACE, false)
	var before := ship.global_basis
	ship.steer(Vector2(1.6, 0))
	var fastest := 0.0
	var at_once := 0.0
	var last := ship._look
	for i in 360:
		await get_tree().physics_frame
		fastest = maxf(fastest, last.get_rotation_quaternion().angle_to(ship._look.get_rotation_quaternion()) * 60.0)
		last = ship._look
		if i == 11:
			at_once = before.get_rotation_quaternion().angle_to(ship.global_basis.get_rotation_quaternion())
	var turned := before.get_rotation_quaternion().angle_to(ship.global_basis.get_rotation_quaternion())
	_check("tàu xoay nặng: sau 0,2 giây mới %.2f rad, nhanh nhất %.2f rad/s, cuối cùng %.2f rad" % [at_once, fastest, turned], at_once < 0.08 and fastest < Ship.MAX_TURN + 0.05 and turned > 0.55 and turned < 1.0)


func _leave() -> void:
	_key(KEY_SPACE, true)
	await _until(func() -> bool: return ship.global_position.length() > game.planet.radius + Ship.SPACE + 15.0, 30.0)
	_key(KEY_SPACE, false)


func _trip(id: String) -> void:
	if not p.piloting:
		await _board()
		await _leave()
	var n := 0
	for i in PlanetData.ALL.size():
		if PlanetData.ALL[i].id == id:
			n = i
	await _tap((KEY_1 + n) as Key)
	var from := game.planet.planet_id
	# Bài kiểm tra chạy nhanh hơn thời gian thật nên dựng sẵn hành tinh đích trước.
	game.prepare(id)
	while game.is_loading():
		await get_tree().create_timer(0.05).timeout
		OS.delay_msec(20)
	await _tap(KEY_F)
	var gap := INF
	var sun := INF
	var t := 0.0
	var jump := 0.0
	var last_turn := ship.global_basis
	var spin := 0.0
	while ship.state == Ship.State.TRIP and t < 40.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		sun = minf(sun, ship.global_position.distance_to(game.orbit.sun_position) - game.orbit.sun.size)
		for d in PlanetData.ALL:
			gap = minf(gap, ship.global_position.distance_to(game.orbit.world_of(d.id)) - d.radius)
		spin = maxf(spin, last_turn.get_rotation_quaternion().angle_to(ship.global_basis.get_rotation_quaternion()))
		jump = maxf(jump, p.global_position.distance_to(ship.global_position))
		last_turn = ship.global_basis
	_check("%s -> %s: %.1f giây, cách mặt trời %.0f m, cách hành tinh %.0f m, xoay nhiều nhất %.2f rad" % [from, id, t, sun, gap, spin],
		game.planet.planet_id == id and t > 14.5 and t < 25.5 and sun > 500.0 and gap > 60.0 and spin < 0.3 and jump < 100.0)
	# Hạ xuống và đáp.
	_key(KEY_CTRL, true)
	await _until(func() -> bool: return ship.global_position.length() < game.planet.radius + 60.0, 40.0)
	_key(KEY_CTRL, false)
	for tries in 12:
		await _tap(KEY_F)
		if ship.state != Ship.State.FLYING:
			break
		_key(KEY_W, true)
		await _wait(1.5)
		_key(KEY_W, false)
	var beamed := false
	for i in 1200:
		await get_tree().physics_frame
		beamed = beamed or (ship.state == Ship.State.LOWERING and ship.fx._cone.visible != ship.parked)
		if ship.state == Ship.State.STOWED:
			break
	await _wait(1.5)
	_warm[id] = roundf(game.hud.thermo.value)
	_check("%s: xuống đất an toàn, tàu vào nhẫn (nắng %.2f, sáng %s, tàu %d, dáng %d, sàn %s, cách đất %.1f)" % [id, game.orbit.sun_dir.dot(p.up_direction), beamed, ship.state, p.mode, p.is_on_floor(), p.clearance], beamed and not ship.visible and not p.piloting and p.is_on_floor() and p.clearance < 3.0 and p.body.visible)
