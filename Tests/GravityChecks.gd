extends "res://Tests/Checks.gd"
## Trọng lực từng hành tinh: đo độ cao nhảy, tốc độ rơi, sức đẩy của đai tên lửa.
## godot --headless --fixed-fps 60 --path . res://Tests/GravityChecks.tscn -- lua cat bun


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	var ids := OS.get_cmdline_user_args()
	if ids.is_empty():
		ids = PackedStringArray(PlanetData.ALL.map(func(d: Dictionary) -> String: return d.id))
	for id in ids:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await _wait(0.3)
		var g: float = game.planet.data.gravity
		p.place_at(game.planet.spawn_dir, 0.3)
		await _until(func() -> bool: return p.is_on_floor(), 5.0)
		var ground := p.global_position.length()
		_key(KEY_SPACE, true)
		await _wait(0.05)
		_key(KEY_SPACE, false)
		var top := 0.0
		var t := 0.0
		await _wait(0.1)
		while not p.is_on_floor() and t < 10.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			top = maxf(top, p.global_position.length() - ground)
		var ideal := p.jump_speed * p.jump_speed / (2.0 * 18.0 * g)
		# Bay lên trong 3 giây rồi thả.
		p.place_at(game.planet.spawn_dir, 12.0)
		_key(KEY_SPACE, true)
		await _wait(3.0)
		var rise := p.velocity.dot(p.up_direction)
		_key(KEY_SPACE, false)
		await _wait(3.0)
		var sink := -p.velocity.dot(p.up_direction)
		print("%-15s %.2f g: nhảy cao %.1f m, bay lên %.0f m/s, thả ra rơi %.1f m/s" % [game.planet.planet_name, g, top, rise, sink])
		_check("%s: nhảy đúng theo trọng lực" % id, absf(top - ideal) < 0.35 + ideal * 0.12 and top > 1.2)
		_check("%s: đai tên lửa bay lên được, thả ra thì rơi" % id, rise > 8.0 and sink > 0.8)
		_check("%s: thang đo %.2f g ở mặt đất, 0 g ngoài không gian" % [id, g], absf(game.gravity_at(game.planet.spawn_dir * (game.planet.radius + 1.0)) - g) < 0.01 and game.gravity_at(Vector3.UP * (game.planet.radius + 500.0)) == 0.0)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
