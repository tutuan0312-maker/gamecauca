extends Node
## Chụp ảnh các góc và đo FPS (ảnh ở Tests/out/):
## godot --path . --resolution 1920x1080 res://Tests/Photos.tscn

var game: SolarSystem


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var t := Time.get_ticks_msec()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	print("GPU: ", RenderingServer.get_video_adapter_name(), " | tải: ", Time.get_ticks_msec() - t, " ms")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	await _shot("00_menu")
	menu._show_page(menu.get_node("%Guide"))
	await _shot("00_huong_dan")
	menu.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	var p := game.player
	var up := game.planet.spawn_dir
	await _shot("01_xuat_phat", 1.2)
	game.hud._help_time = 0.0
	p.first_person = true
	await _shot("01b_goc_nhin_1")
	p.first_person = false

	p.first_person = true
	Input.action_press("zoom")
	p._pitch = 0.05
	await _shot("01c_ong_nhom")
	Input.action_release("zoom")
	p.first_person = false
	await _slopes(p)
	p.set_physics_process(false)
	p.body.position = Vector3.ZERO
	var ship := game.ship
	p.global_position = ship.global_position + ship.global_basis.x * 9.0 - ship.global_basis.z * 5.0 + ship.global_basis.y * 0.5
	p.look_toward(ship.global_position, -0.12)
	await _shot("01d_tau")
	var river := game.planet.shape.river
	if river.size() > 0:
		var mouth := river[int(river.size() * 0.75)]
		p.place_at((mouth + mouth.cross(river[0]).normalized() * 0.07).normalized(), 5.0)
		p.look_toward(river[int(river.size() * 0.3)] * 215.0, -0.05)
		await _shot("02_suoi")
	var woods := _find_forest()
	p.place_at(woods, 0.0)
	await _shot("03_rung")
	p.place_at(woods, 28.0)
	p._pitch = -0.35
	await _shot("04_bay_tren_rung")
	p.place_at(up, 74.0)
	await _shot("05_trong_may")
	p.place_at(up, 125.0)
	p._pitch = -0.35
	await _shot("06_tren_may")
	p.place_at(up, 620.0)
	p._pitch = -1.25
	await _shot("07_vu_tru")
	# Đứng ở ranh giới ngày/đêm, nhìn về hành tinh.
	var axis := game.orbit.sun_dir.cross(Vector3.UP).normalized()
	p.place_at(game.orbit.sun_dir.rotated(axis, 1.35), 560.0)
	p._pitch = -1.2
	await _shot("08_ranh_ngay_dem")
	p.look_toward(game.orbit.sun_dir * 5000.0, -0.05)
	await _shot("09_mat_troi")
	game.orbit.set_angle_deg(-84.0)
	p.place_at(up, 14.0)
	p.look_toward(game.orbit.sun_dir * 3000.0, 0.05)
	await _shot("10_binh_minh")
	game.orbit.set_angle_deg(170.0)
	p.place_at(woods, 0.0)
	p._pitch = 0.1
	await _shot("11_dem")
	get_tree().quit()


## Đứng trên các sườn dốc để xem bàn chân.
func _slopes(p: Player) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var n := 0
	for i in 60000:
		var d := TerrainShape.random_dir(rng)
		var tilt := game.planet.shape.normal(d).dot(d)
		if d.dot(game.orbit.sun_dir) < 0.3 or tilt > 0.80 or tilt < 0.70 or game.planet.shape.height(d) < 6.0:
			continue
		p.place_at(d, 0.4)
		await get_tree().create_timer(0.7).timeout
		if not p.is_on_floor() or p.mode != Player.Mode.WALK:
			continue
		p.camera_distance = 3.6
		var down := game.planet.shape.normal(d)
		p.look_toward(p.global_position + d.rotated(down.cross(d).normalized(), -0.5) * 10.0, -0.35)
		n += 1
		await _shot("02_doc_%d" % n, 0.9)
		if n == 2:
			break
	p.camera_distance = 6.0


func _find_forest() -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var best := game.planet.spawn_dir
	var most := -1.0
	for i in 3000:
		var d := TerrainShape.random_dir(rng)
		var n := game.planet.ecosystem._forest.get_noise_3dv(d)
		var h := game.planet.shape.height(d)
		if n > most and h > 3.0 and h < 9.0 and d.dot(game.orbit.sun_dir) > 0.4:
			most = n
			best = d
	return best


func _shot(label: String, settle := 0.7) -> void:
	var pause := game.get_node_or_null("PauseMenu")
	if pause == null or not pause.visible:
		get_tree().paused = false  # cửa sổ mất tiêu điểm thì game tự tạm dừng
	await get_tree().create_timer(settle).timeout
	var t := Time.get_ticks_usec()
	for i in 40:
		await get_tree().process_frame
	var fps := 40.0e6 / (Time.get_ticks_usec() - t)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
	print("%-18s %4d FPS | %d draw | %.2f M tam giác | VRAM %d MB" % [label, fps, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
