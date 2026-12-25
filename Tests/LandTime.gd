extends Node
## Đo lúc sắp đáp xuống: dựng hành tinh ở luồng phụ mất bao lâu, khung hình tệ nhất lúc dựng và lúc đổi hành tinh. Thêm "tat" để đo khi không có làng.
## godot --path . --resolution 1920x1080 res://Tests/LandTime.tscn

func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Chronicle.forced = true
	VillagePlan.off = "tat" in OS.get_cmdline_user_args()
	var game: SolarSystem = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(2.0).timeout
	for id: String in ["bang", "cat", "bun", "tau", "lua", "nuoc", "goc"]:
		var thread := Thread.new()
		var from := Time.get_ticks_msec()
		thread.start(Planet.create.bind(id, true), Thread.PRIORITY_LOW)
		var worst := 0.0
		while thread.is_alive():
			await get_tree().process_frame
			worst = maxf(worst, get_process_delta_time())
		var took := Time.get_ticks_msec() - from
		var made: Planet = thread.wait_to_finish()
		var before := Time.get_ticks_usec()
		game.enter(made)
		game.player.place_at(game.planet.spawn_dir, 30.0)
		var swap := (Time.get_ticks_usec() - before) / 1000.0
		var after := 0.0
		for i in 120:
			await get_tree().process_frame
			after = maxf(after, get_process_delta_time())
		print("ĐÁP %s %s: dựng %.1f giây, khung tệ nhất lúc dựng %.0f ms, đổi hành tinh %.0f ms, khung tệ nhất sau đó %.0f ms" % [id, "không làng" if VillagePlan.off else "có làng", took / 1000.0, worst * 1000.0, swap, after * 1000.0])
	game.quit_game(0)
