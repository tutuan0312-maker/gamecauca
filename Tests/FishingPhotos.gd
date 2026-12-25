extends Node
## Chụp ảnh phần câu cá: godot --path . --resolution 1920x1080 res://Tests/FishingPhotos.tscn

var game: SolarSystem


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.save_path = "user://test_save_photo.json"
	Progress.clear()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	var menu := game.get_node("PauseMenu")
	menu.set_process_input(false)
	game.hud._help_time = 0.0
	var p := game.player
	var f := p.fishing
	var island := game.planet.nearest_island(p.global_position)
	p.set_physics_process(false)
	p.look_toward(island.global_position, 0.6)
	await _shot("f1_chi_duong", 0.8)
	game.orbit.set_angle_deg(-35.0)
	p.global_position = island.to_global(Vector3(14, 7, 13))
	p.mode = Player.Mode.FLY
	p.look_toward(island.to_global(Vector3(0, 0, -9)), -0.32)
	await _shot("f2_dao_may", 0.8)
	p.set_physics_process(true)
	p.global_position = island.to_global(Vector3(0, 0.6, -10.5))
	p.velocity = Vector3.ZERO
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(3, 0, -40)), -0.22)
	await get_tree().create_timer(1.0).timeout
	f._begin()
	await _shot("f3_lay_da", 0.45)
	f.power = 0.6
	f._throw()
	await get_tree().create_timer(3.0).timeout
	f._turn = 99.0
	await _shot("f4_cho", 0.1)
	f._bite()
	f.bite_time = 9.0
	await _shot("f5_can_cau", 0.1)
	f.fish = FishCatalog.FISH[3]
	f._hook()
	await get_tree().create_timer(0.6).timeout
	Angler.play(f, 0.9)
	for kind: String in ["tap", "hold"]:
		for i in 900:
			if f.state != Fishing.State.REEL or not f.notes.is_empty() and f.notes[0].kind == kind and f.notes[0].age > 0.45:
				break
			await get_tree().process_frame
		await _shot("g_" + kind, 0.35)
	while f.state == Fishing.State.REEL and f.haul < 0.6:
		await get_tree().process_frame
	await _shot("g_space", 0.1)
	f.fish = FishCatalog.LAST
	f._clear_trophy()
	f._hook()
	f.stage = 2
	await _shot("g_nam_sao", 1.6)
	f.fish = FishCatalog.FISH[1]
	f._land()
	await _shot("f7_bat_duoc", 1.0)
	f.cancel()
	game.orbit.set_angle_deg(178.0)
	for i in [0, 2, 3]:
		Progress.add_catch(FishCatalog.FISH[i], 40.0)
	f.fish = FishCatalog.FISH[3]
	Progress.badges = []
	f._land()
	await _shot("f8_dem_huy_hieu", 1.2)
	f.cancel()
	Progress.catches.erase("ca_trang")
	menu._set_paused(true)
	menu._show_page(menu.get_node("%Journal"))
	await _shot("f9_so_ca", 0.6)
	menu._show_page(menu.get_node("%Guide"))
	await _shot("f9b_huong_dan", 0.3)
	menu._show_page(menu.get_node("%Bag"))
	await _shot("f9c_tui_do", 0.6)
	DirAccess.remove_absolute("user://test_save_photo.json")
	get_tree().quit()


func _shot(label: String, settle: float) -> void:
	if settle > 0.0:
		await get_tree().create_timer(settle).timeout
	var t := Time.get_ticks_usec()
	var n := 8
	for i in n:
		await get_tree().process_frame
	var fps := n * 1e6 / (Time.get_ticks_usec() - t)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
	print("%-18s %d FPS" % [label, fps])
