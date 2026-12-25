extends "res://Tests/Checks.gd"
## Bấm phím loạn xạ khắp các hành tinh để tìm lỗi lạ. Tham số: hạt giống, số phút mỗi hành tinh, các hành tinh.
## godot --headless --fixed-fps 60 --path . res://Tests/Monkey.tscn -- 1 2 goc cat

const KEYS: Array[Key] = [KEY_W, KEY_W, KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_SPACE, KEY_SPACE, KEY_CTRL, KEY_F, KEY_F, KEY_F, KEY_Q, KEY_W, KEY_E, KEY_R, KEY_QUOTELEFT, KEY_C, KEY_Z, KEY_V, KEY_G, KEY_T, KEY_H, KEY_M, KEY_J, KEY_TAB, KEY_ESCAPE, KEY_1, KEY_2, KEY_4]

var rng := RandomNumberGenerator.new()
var seen := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	rng.seed = int(args[0])
	seed(rng.seed)
	Chronicle.forced = true
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	Progress.mode = "hard"
	Progress.glove = true
	p.fishing.wait_time = Vector2(0.3, 1.0)
	var menu := game.get_node("PauseMenu")
	for id in args.slice(2):
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		p.place_at(game.planet.spawn_dir, 0.5)
		game.vitals.god = false
		game.vitals.endless = false
		game.calm_beasts = false
		var nodes := 0
		var held := {}
		var t := 0.0
		var far := 0.0
		var paused := 0.0
		var next := 0.0
		var hop := 0.0
		while t < float(args[1]) * 60.0:
			await get_tree().process_frame
			t += 1.0 / 60.0
			paused = paused + 1.0 / 60.0 if get_tree().paused else 0.0
			if paused > 1.5:
				await _tap(KEY_ESCAPE)
				if paused > 20.0:
					_check("kẹt ở màn hình tạm dừng", false)
					break
			if t > hop:
				hop = t + rng.randf_range(9.0, 16.0)
				if nodes == 0:
					nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
				_jump_somewhere(id)
				if rng.randf() < 0.3 and game.ride.at != Vector3.ZERO and game.planet.planet_id == id and p.mode == Player.Mode.WALK and not p.piloting and not get_tree().paused:
					game.ride.test_run()
			if not p.global_position.is_finite() or not p.velocity.is_finite():
				_check("vị trí hỏng (%s)" % str(seen.keys().slice(-6)), false)
				break
			if t < next:
				continue
			next = t + rng.randf_range(0.03, 0.35)
			for key: Key in held.keys():
				if rng.randf() < 0.4:
					_key(key, false)
					held.erase(key)
			var key := KEYS[rng.randi() % KEYS.size()]
			if get_tree().paused and key == KEY_SPACE:
				continue
			_key(key, true)
			held[key] = true
			if rng.randf() < 0.35 and not get_tree().paused:
				_click(rng.randf() < 0.5)
			if rng.randf() < 0.3 and not get_tree().paused:
				p._forward = p._forward.rotated(p.up_direction, rng.randf_range(-1.5, 1.5))
			seen["%s/%d/%s%s%s" % [game.planet.planet_id, p.fishing.state, "tàu" if p.piloting else "", "cưỡi" if p.riding else "", "ghế" if p.chair.used else ""]] = true
		for key: Key in held:
			_key(key, false)
		await _wait(1.0)
		if menu.visible:
			await _tap(KEY_ESCAPE)
		if menu.visible:
			await _tap(KEY_ESCAPE)
		p.place_at(game.planet.spawn_dir, 0.5)
		await _wait(8.0)
		p.fishing.cancel()
		_check("%s: xong %.0f phút, nút %d thành %d, bộ nhớ %d MB, máu %.0f, đứng được trên đất %s" % [id, t / 60.0, nodes, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), OS.get_static_memory_usage() / 1048576, Progress.hp, p.is_on_floor()], not menu.visible and not get_tree().paused)
	print("đã trải qua: ", " ".join(seen.keys()))
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Dời tới một chỗ dễ sinh chuyện.
func _jump_somewhere(id: String) -> void:
	if get_tree().paused or p.piloting or p.riding or game.vitals.dead or game.planet.planet_id != id:
		if game.planet.planet_id != id and not get_tree().paused and not game.vitals.dead and p.altitude > 900.0:
			p.piloting = p.piloting
		return
	var spots: Array[Vector3] = [game.planet.spawn_dir * game.planet.radius, game.planet.clue_dir * game.planet.radius]
	if game.planet.zone:
		spots.append(game.planet.zone.gate_point())
	if game.ride.at != Vector3.ZERO:
		spots.append(game.ride.at)
	if game.nest.at != Vector3.ZERO:
		spots.append(game.nest.at)
	var spot := game.planet.fishing_spot(p.global_position)
	if not spot.is_empty():
		spots.append(spot.at)
	if not game.planet.fauna.animals.is_empty():
		spots.append(game.planet.fauna.animals[rng.randi() % game.planet.fauna.animals.size()].global_position)
	var at := spots[rng.randi() % spots.size()]
	p.place_at((at.normalized() + TerrainShape.random_dir(rng) * 4.0 / game.planet.radius).normalized(), 0.5)
