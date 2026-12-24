extends "res://Tests/Photos.gd"
## Bay thật một chuyến, chụp ảnh và đo khung hình chậm nhất:
## godot --path . --resolution 1920x1080 res://Tests/ShipPhotos.tscn -- tau

var _worst := 0.0
var _worst_at := 0.0
var _slow := 0
var _last := 0


func _ready() -> void:
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.get_node("PauseMenu").queue_free()
	get_tree().paused = false
	game.hud._help_time = 0.0
	var ship := game.ship
	var p := game.player
	while not p.is_on_floor():
		await get_tree().physics_frame
	await get_tree().create_timer(1.0).timeout
	p._pitch = 0.22
	ship.call_here()
	await _snap("s1_nhan", func() -> bool: return ship._t > 0.42)
	await _snap("s2_phong_to", func() -> bool: return ship._t > 0.72)
	await _shot("s3_lo_lung", 1.2)
	ship.board()
	await _snap("s4_hut_len", func() -> bool: return ship._t > 0.45)
	while not p.piloting:
		await get_tree().process_frame
	await _shot("t1_len_tau", 1.2)
	p.first_person = true
	ship.steer(Vector2(0.9, 0.0))
	await _shot("s5_buong_lai", 0.7)
	p.first_person = false
	Input.action_press("jump")
	while not ship.in_space() or ship.global_position.length() < game.planet.radius + 220.0:
		await get_tree().process_frame
	Input.action_release("jump")
	var id: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "tau"
	ship._look = Basis.looking_at((game.orbit.world_of(id) - ship.global_position).normalized(), ship.global_position.normalized())
	await _shot("t2_ngam_dich", 1.2)
	p.first_person = true
	await _shot("s6_buong_lai_vu_tru", 0.5)
	Input.action_press("zoom")
	await _shot("t2b_ong_nhom", 0.8)
	Input.action_release("zoom")
	p.first_person = false
	var t0 := Time.get_ticks_msec()
	ship.start_trip(id)
	var shots := {0.30: "t3_tang_toc", 0.5: "t4_giua_duong", 0.80: "t5_toi_gan"}
	_last = Time.get_ticks_usec()
	while ship.state == Ship.State.TRIP:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var ms := (now - _last) / 1000.0
		_last = now
		if ms > _worst:
			_worst = ms
			_worst_at = ship._t
		if ms > 25.0:
			_slow += 1
			print("  chậm %.0f ms tại %.0f%% (đang dựng: %s, đang gắn: %s)" % [ms, ship._t * 100.0, game.is_loading(), game.planet.is_filling()])
		for k: float in shots.keys():
			if ship._t > k:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % shots[k])
				shots.erase(k)
				_last = Time.get_ticks_usec()
				break
	print("chuyến bay thật: %.1f giây | khung hình chậm nhất %.0f ms (tại %.0f%%) | số khung hơn 25 ms: %d" % [(Time.get_ticks_msec() - t0) / 1000.0, _worst, _worst_at * 100.0, _slow])
	await _shot("t6_den_noi", 0.8)
	Input.action_press("descend")
	while ship.global_position.length() > game.planet.radius + 45.0:
		await get_tree().process_frame
	Input.action_release("descend")
	await _shot("t7_ha_thap", 0.3)
	for i in 10:
		ship.leave()
		if ship.state != Ship.State.FLYING:
			break
		Input.action_press("move_forward")
		await get_tree().create_timer(1.0).timeout
		Input.action_release("move_forward")
	await _snap("s7_ha_xuong", func() -> bool: return ship.state == Ship.State.LOWERING and ship._t > 0.6)
	await _snap("s8_thu_nho", func() -> bool: return ship.state == Ship.State.SHRINKING and ship._t > 0.45)
	await _shot("t8_da_xuong", 1.5)
	get_tree().quit()


## Chờ tới đúng lúc rồi chụp ngay, dùng cho hoạt ảnh.
func _snap(label: String, ready_now: Callable) -> void:
	var t := 0.0
	while not ready_now.call() and t < 12.0:
		t += get_process_delta_time()
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
