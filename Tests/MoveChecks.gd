extends "res://Tests/Checks.gd"
## Shift, đèn pin và độ dài ngày đêm: godot --headless --fixed-fps 60 --path . res://Tests/MoveChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	var island := game.planet.nearest_island(p.global_position)
	p.place_at(island.global_position, 0.0)
	p.global_position = island.to_global(Vector3(0, 1.0, 2.4))
	p.mode = Player.Mode.WALK
	await _wait(0.8)
	p.look_toward(island.to_global(Vector3(0, 0, -20)))
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	await _wait(0.25)
	var early := p.velocity.length()
	await _wait(0.9)
	var full := p.velocity.length()
	_check("chạy thẳng từ cỏ lên cầu, không vấp", island.to_local(p.global_position).z < -5.0)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check("chạy tăng tốc từ từ (%.1f rồi %.1f m/s)" % [early, full], early < 7.6 and full > 8.0 and full < 8.8)
	_check("Shift khi bay: x%.2f gần đất, x%.2f ngoài không gian" % [p.boost_at(20.0), p.boost_at(900.0)], is_equal_approx(p.boost_at(20.0), 1.3) and is_equal_approx(p.boost_at(900.0), 1.8))

	_check("đèn pin lúc đầu tắt", not p._torch.visible)
	_tap2(KEY_V)
	await _wait(0.4)
	var off := p._torch.global_position - p.global_position
	_check("V: bật đèn, đèn ở đầu và chiếu theo hướng nhìn", p._torch.visible and off.dot(p.up_direction) > 1.2 and (-p._torch.global_basis.z).dot(p.look_direction()) > 0.99)
	_tap2(KEY_V)
	await _wait(0.4)
	_check("V lần nữa: tắt đèn", not p._torch.visible)

	var lengths := {}
	for d in PlanetData.ALL:
		if d.id != game.planet.planet_id:
			game.enter(Planet.create(d.id))
		p.place_at(game.planet.spawn_dir, 0.3)
		game.orbit.set_angle_deg(0.0)
		await _wait(0.2)
		var a := game.orbit._angle
		await _wait(2.0)
		var day := 2.0 * TAU / absf(wrapf(game.orbit._angle - a, -PI, PI)) / 60.0
		_check("%s: một ngày đêm %.1f phút" % [d.name, day], absf(day / d.day - 1.0) < 0.05)
		lengths[d.day] = true
	_check("bảy hành tinh bảy độ dài ngày khác nhau", lengths.size() == 7)
	game.orbit.set_angle_deg(0.0)
	_key(KEY_T, true)
	var b := game.orbit._angle
	await _wait(2.0)
	_key(KEY_T, false)
	var quick := 2.0 * TAU / absf(wrapf(game.orbit._angle - b, -PI, PI))
	_check("giữ T: một ngày đêm trôi trong %.0f giây" % quick, absf(quick - 24.0) < 1.5)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _tap2(code: Key) -> void:
	_key(code, true)
	_key(code, false)
