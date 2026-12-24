extends "res://Tests/Photos.gd"
## Chụp vùng câu riêng và chỗ câu chung của các hành tinh, sổ cá, túi đồ:
## godot --path . --resolution 1920x1080 res://Tests/DenPhotos.tscn -- cat bang nuoc lua tau bun


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	var p := game.player
	for id in OS.get_cmdline_user_args():
		if id == "ui":
			await _pages()
			continue
		game.enter(Planet.create(id))
		var pl := game.planet
		var pool := pl.shape.pool
		var way := (pl.spawn_dir - pool * pl.spawn_dir.dot(pool)).normalized()
		var night: bool = FishCatalog.pool_fish(id).night
		game.orbit.set_local_time(pool, 170.0 if night else -40.0)
		p.place_at((pool + way * 46.0 / pl.radius).normalized(), 16.0)
		p.look_toward(pool * pl.radius, -0.28)
		p.set_physics_process(false)
		await _shot("d_%s_1" % id, 1.0)
		p.set_physics_process(true)
		p.place_at((pool + way * (TerrainShape.POOL + 3.4) / pl.radius).normalized(), 0.3)
		p.look_toward(pool * pl.radius, -0.12)
		await _shot("d_%s_2" % id, 1.0)
		if pl.gale:
			var gale := pl.shape.gale
			game.orbit.set_local_time(gale, -40.0)
			var off := (pl.spawn_dir - gale * pl.spawn_dir.dot(gale)).normalized()
			p.place_at((gale + off * 90.0 / pl.radius).normalized(), 9.0)
			p.set_physics_process(false)
			p.look_toward(gale * pl.radius, 0.05)
			await _shot("d_bao_1", 1.5)
			p.set_physics_process(true)
			p.place_at(pl.shape.nearest_pad((gale + off * 16.0 / pl.radius).normalized(), 3.7).dir, 0.4)
			p.look_toward(gale * pl.radius, -0.05)
			await _shot("d_bao_2", 2.0)
			print("vùng bão: ", Engine.get_frames_per_second(), " hình/giây")
		if id == "cuoi":
			p.place_at((pool + way * 30.0 / pl.radius).normalized(), 12.0)
			p.look_toward(pool * pl.radius, -0.5)
			p.set_physics_process(false)
			await _shot("d_cuoi_4", 0.8)
			p.set_physics_process(true)
		var wet := pl.water.nearest(pl.spawn_dir)
		game.orbit.set_local_time(wet, -40.0)
		var back := (pl.spawn_dir - wet * pl.spawn_dir.dot(wet)).normalized()
		p.place_at((wet + back * 11.0 / pl.radius).normalized(), 0.3)
		p.look_toward(wet * pl.radius, -0.15)
		await _shot("d_%s_3" % id, 1.6)
	get_tree().quit()


func _pages() -> void:
	for f in FishCatalog.FISH:
		if f.id not in ["ca_kiem", "phoi", "sua_trang", "luon_rong"]:
			Progress.catches[f.id] = {count = 2, best = f.size.y * 0.8}
			Progress.gems[f.id] = 2
	Progress.badges = ["goc", "cat"]
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	menu._show_page(menu.get_node("%Journal"))
	for id: String in ["cat", "nuoc", "lua"]:
		menu.get_node("%Journal").show_planet(id)
		await _shot3("d_so_%s" % id)
	menu._show_page(menu.get_node("%Bag"))
	await _shot3("d_tui")
	menu._set_paused(false)


func _shot3(label: String) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
