extends "res://Tests/Checks.gd"
## Gọi tàu ở nhiều nơi trên từng hành tinh, đếm số chỗ quá chật:
## godot --headless --fixed-fps 60 --path . res://Tests/HoverChecks.tscn -- lua cat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await _wait(0.3)
		var pl := game.planet
		var spots: Array[Vector3] = [pl.spawn_dir]
		while spots.size() < 41:
			var d := TerrainShape.random_dir(rng)
			if pl.shape.liquid_depth(d) <= 0.0 and pl.shape.normal(d).dot(d) > 0.8:
				spots.append(d)
		var tight := 0
		for i in spots.size():
			p.place_at(spots[i], 0.3)
			await get_tree().physics_frame
			await get_tree().physics_frame
			var ahead := p._forward.rotated(p.up_direction, rng.randf() * TAU)
			var none := game.ship._hover_spot(p.global_position, p.up_direction, ahead) == Transform3D()
			if i == 0:
				_check("%s: gọi được tàu ngay chỗ xuất phát" % id, not none)
			else:
				tight += int(none)
		_check("%s: gọi được tàu ở hầu hết mọi nơi (chật %d/40)" % [id, tight], tight <= 4)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
