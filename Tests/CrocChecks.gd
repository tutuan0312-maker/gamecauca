extends "res://Tests/FishingChecks.gd"
## Câu cá sấu ở vũng riêng: godot --headless --fixed-fps 60 --path . res://Tests/CrocChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	Progress.save_path = "user://test_croc.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	f = p.fishing
	f.rng.seed = 5
	seed(5)
	f.message.connect(func(t: String) -> void: last = t)
	await _wait(0.5)
	game.enter(Planet.create("bun"))
	await _wait(0.5)
	game.vitals.cloak = 9999.0  # không tàng hình thì cá sấu canh hồ ngắt câu, xem BeastChecks
	var pl := game.planet
	var shape := pl.shape
	# Vũng tách biệt: bờ khô bao kín bốn phía.
	var side := shape.pool.cross(Vector3(0.3, 0.8, 0.5)).normalized()
	var lowest := INF
	for i in 72:
		lowest = minf(lowest, shape.height((shape.pool + side.rotated(shape.pool, i * TAU / 72.0) * (TerrainShape.POOL + 4.0) / pl.radius).normalized()))
	_check("bờ bao kín vũng (chỗ thấp nhất %.1f m)" % lowest, lowest > 0.9 and shape.liquid_depth(shape.pool) > 2.0)

	var good := 0
	for i in 8:
		_stand(i * TAU / 8.0)
		await _wait(0.8)
		var ready := p.is_on_floor() and pl.at_spot(p.global_position)
		await _cast(0.5)
		await _until(func() -> bool: return f.state != Fishing.State.CAST, 6.0)
		if ready and f.state == Fishing.State.WAIT and shape.in_pool(f._float_dir, 0.0):
			good += 1
		else:
			print("  hướng %d: đứng %s, trạng thái %d, %s" % [i, ready, f.state, last])
		f.cancel()
	_check("đứng quanh bờ hướng nào cũng câu được (%d/8)" % good, good >= 7)
	_stand(0.0)
	await _wait(0.8)
	var won := 0
	for i in 12:
		if won >= 2:
			break
		won += int(await _catch_one())
	print("bắt được: ", Progress.catches)
	_check("câu được cá sấu, và chỉ có cá sấu", won >= 2 and Progress.catches.keys() == ["ca_sau"])
	_check("có Ngọc Nanh, chưa phát huy hiệu vì còn loài khác", Progress.gem_count("ca_sau") == won and Progress.badges.is_empty())
	var rng := RandomNumberGenerator.new()
	var mixed := 0
	for i in 200:
		mixed += int(FishCatalog.pick("bun", i % 2 == 0, rng, "").get("id", "") == "ca_sau")
	_check("ngoài vũng không bao giờ gặp cá sấu", mixed == 0)
	DirAccess.remove_absolute("user://test_croc.json")
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _stand(turn: float) -> void:
	var pl := game.planet
	var pool := pl.shape.pool
	var gate: Vector3 = pl.get_node("CrocPool").global_position
	var way := (gate - pool * gate.dot(pool)).normalized().rotated(pool, turn)
	p.place_at((pool + way * (TerrainShape.POOL + 2.5) / pl.radius).normalized(), 0.3)
	p.look_toward(pool * pl.radius)
