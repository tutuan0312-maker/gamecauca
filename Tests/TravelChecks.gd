extends "res://Tests/Checks.gd"
## Bay bằng đai tên lửa sang hành tinh khác, và ranh giới hệ sao:
## godot --headless --fixed-fps 60 --path . res://Tests/TravelChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	var id := ""
	var best := INF
	for d in PlanetData.ALL:
		var far := game.orbit.world_of(d.id).length()
		if d.id != "goc" and far < best:
			best = far
			id = d.id
	game.prepare(id)
	while game.is_loading():
		await get_tree().process_frame
		OS.delay_msec(10)
	var way := game.orbit.world_of(id).normalized()
	p.place_at(way, 500.0)
	await _wait(0.5)
	_check("ngoài không gian xoay nhìn tự do", p.free)
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	var t := 0.0
	var jump := 0.0
	var last := p.camera.global_basis
	var landed := false
	while t < 300.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		var to := game.orbit.world_of(id) - p.global_position
		if p.free:
			p._look = Basis.looking_at(to.normalized(), p._look.y)
		if t > 2.0:
			jump = maxf(jump, last.get_rotation_quaternion().angle_to(p.camera.global_basis.get_rotation_quaternion()))
		last = p.camera.global_basis
		if game.planet.planet_id == id and p.altitude < 60.0:
			landed = true
			break
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check("bay bằng đai tới %s (%.1f km, %.0f giây)" % [PlanetData.find(id).name, best / 1000.0, t], landed)
	_check("hướng nhìn không bị giật khi đổi hành tinh (%.3f rad)" % jump, jump < 0.12)
	await _until(func() -> bool: return p.mode == Player.Mode.WALK or p.clearance < 1.7, 40.0)
	_check("chạm đất hành tinh mới", p.clearance < 2.0 and not p.free)

	# Lao ra ngoài hệ sao.
	var sun := game.orbit.sun_position
	for speed: float in [209.0, 2090.0]:
		var out := (Vector3(0.3, 0.8, 0.2)).normalized()
		p.place_at(Vector3.UP, 2000.0)
		p.global_position = sun + out * (SolarSystem.EDGE - 2500.0)
		p.mode = Player.Mode.FLY
		p.free = true
		p._look = Basis.looking_at(out, Vector3.RIGHT)
		p.fly_speed_space = speed / 2.2
		_key(KEY_W, true)
		_key(KEY_SHIFT, true)
		var farthest := 0.0
		for i in 1500:
			await get_tree().physics_frame
			farthest = maxf(farthest, p.global_position.distance_to(game.orbit.sun_position))
		_key(KEY_W, false)
		_key(KEY_SHIFT, false)
		_check("không ra khỏi hệ sao ở %.0f m/s (xa nhất %.2f km)" % [speed, farthest / 1000.0], farthest > SolarSystem.EDGE - 1000.0 and farthest < SolarSystem.EDGE + 60.0)
	p.fly_speed_space = 95.0
	p.global_position = sun + Vector3.RIGHT * 4000.0
	p._look = Basis.looking_at(Vector3.LEFT, Vector3.UP)
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	var closest := INF
	for i in 1500:
		await get_tree().physics_frame
		closest = minf(closest, p.global_position.distance_to(game.orbit.sun_position) - game.orbit.sun.size)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check("không lao vào mặt trời (gần nhất %.0f m)" % closest, closest > 800.0)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
