extends "res://Tests/Checks.gd"
## Ổ nhện khổng lồ ở hành tinh Bùn: godot --headless --fixed-fps 60 --path . res://Tests/NestChecks.tscn

var nest: SpiderNest


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	nest = game.nest
	game.calm_beasts = false
	game.vitals.god = false
	seed(3)
	nest._rng.seed = 3
	game.enter(Planet.create("bun"))
	p.place_at(game.planet.spawn_dir, 0.5)
	await _wait(0.3)
	var frames := 0
	while nest._looking:
		frames += 1
		await get_tree().process_frame
	var far := nest.at.distance_to(game.planet.spawn_dir * game.planet.radius)
	_check("ổ nhện cách chỗ xuất phát %.0f m, tìm trong %d khung hình, vướng %d cây" % [far, frames, nest._best_hits], nest.at != Vector3.ZERO and far < 130.0 and nest._best_hits <= 2)
	# Gỡ một kén, bay sang hành tinh khác rồi quay lại: kén đó vẫn trống.
	nest.bags[1].left = 1
	await _to(nest.bags[1].at)
	await _tap(KEY_F)
	game.enter(Planet.create("goc"))
	await _wait(0.5)
	game.enter(Planet.create("bun"))
	p.place_at(game.planet.spawn_dir, 0.5)
	await _until(func() -> bool: return nest.at != Vector3.ZERO, 20.0)
	_check("bay đi rồi quay lại: kén đã gỡ vẫn trống, hai kén kia còn nguyên", nest.bags[1].left == 0 and nest.bags[0].left == SpiderNest.PULLS and nest.state == SpiderNest.State.CALM)
	Progress.chests.clear()
	nest._hang_bags()
	await _wait(0.2)
	Progress.gemi = 0
	await _to(nest.bags[0].at)
	_check("tới kén thì nhắc: " + game.touch.prompt, game.touch.prompt.begins_with("F: gỡ kén"))
	nest._timer = 0.1
	for i in 200:
		if nest.state == SpiderNest.State.LISTEN:
			break
		await get_tree().process_frame
	var hp := Progress.hp
	await _wait(SpiderNest.LISTEN + 0.1)
	_check("đứng im thì bà ấy không làm gì", nest.stuck == 0 and Progress.hp == hp and nest.state == SpiderNest.State.CALM)
	nest._timer = 0.0
	for i in 200:
		if nest.state == SpiderNest.State.LISTEN:
			break
		await get_tree().process_frame
	_key(KEY_W, true)
	await _wait(0.5)
	_key(KEY_W, false)
	_check("cựa quậy lúc mắt đỏ thì bị trói, mất %.0f máu" % (hp - Progress.hp), nest.stuck > 0 and p.stun > 0.0 and Progress.hp < hp)
	for i in 20:
		if nest.stuck <= 0:
			break
		await _tap(KEY_SPACE)
	await _wait(0.4)
	_check("bấm Space liên tục thì thoát", nest.stuck == 0 and p.stun <= 0.0)
	for bag in nest.bags:
		await _to(bag.at)
		for i in 900:
			if bag.left <= 0:
				break
			if nest.state == SpiderNest.State.CALM and nest._timer > 0.2 or nest.state == SpiderNest.State.WARY and nest._timer > 0.5:
				await _tap(KEY_F)
			await get_tree().process_frame
	_check("gỡ đủ ba kén: +%d gemi, bà ấy thành bạn" % Progress.gemi, Progress.gemi == SpiderNest.PRIZE * 3 and nest.state == SpiderNest.State.FRIEND and nest.rest() > 170.0)
	await _wait(3.0)
	await _to(nest.at + nest._nest.basis.x * 2.5)
	_check("bà ấy thả mình xuống: " + game.touch.prompt, "chạm chân" in game.touch.prompt)
	var before := Progress.item_count("cloak")
	await _tap(KEY_F)
	await _wait(0.2)
	await _tap(KEY_F)
	_check("chạm chân lần đầu được tặng một thuốc che giấu, lần sau thì không", Progress.item_count("cloak") == before + 1)
	Progress.chests.clear()
	p.place_at(game.planet.spawn_dir, 0.5)
	await _wait(0.5)
	_check("nghỉ đủ rồi thì ba kén lại treo lên", nest.state == SpiderNest.State.CALM and nest.bags.all(func(b: Dictionary) -> bool: return b.left == SpiderNest.PULLS))
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _to(at: Vector3) -> void:
	p.put(at + at.normalized() * 0.4 + (nest.at - at).normalized() * 0.8 if at.distance_to(nest.at) > 3.0 else at + at.normalized() * 0.5)
	await _wait(0.5)
