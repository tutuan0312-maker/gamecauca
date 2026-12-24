extends Node
## Đo độ mượt ở từng hành tinh, vừa chạy vừa xoay nhìn: godot --path . --resolution 1920x1080 res://Tests/Speed.tscn

func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	Chronicle.forced = true
	var game: SolarSystem = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(1.0).timeout
	var p := game.player
	for id: String in ["goc", "cat", "nuoc", "bun", "bang", "lua", "tau", "cuoi"]:
		if id != "goc":
			game.enter(Planet.create(id))
			p.place_at(game.planet.spawn_dir, 0.3)
		await get_tree().create_timer(1.5).timeout
		Input.action_press("move_forward")
		var times: Array[float] = []
		var t := 0.0
		while t < 3.5:
			await get_tree().process_frame
			var d := get_process_delta_time()
			p._forward = p._forward.rotated(p.up_direction, d * 1.2)
			times.append(d)
			t += d
		Input.action_release("move_forward")
		times.sort()
		print("%s: %d khung/giây, 1%% chậm nhất %d, khung tệ nhất %.0f ms, %d lệnh vẽ, VRAM %d MB, RAM %d MB" % [game.planet.planet_name, times.size() / t, 1.0 / times[int(times.size() * 0.99)], times[-1] * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, OS.get_static_memory_usage() / 1048576])
	get_tree().quit()
