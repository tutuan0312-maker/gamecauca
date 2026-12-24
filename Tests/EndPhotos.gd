extends "res://Tests/Photos.gd"
## Chụp hành tinh thứ Tám, trang phục, lời nhắc phím và thang nhảy:
## godot --path . --resolution 1920x1080 res://Tests/EndPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Progress.save_path = "user://test_endp.json"
	Progress.clear()
	for id: String in Secret.INFO:
		Progress.secrets[id] = {done = true}
	Progress.badges = FishCatalog.PLANETS.map(func(d: Dictionary) -> String: return d.id)
	Progress.won = true
	Progress.leaps = {goc = 11.6}
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	var p := game.player
	await get_tree().create_timer(0.5).timeout
	# Áo và mũ ở Verdant, đứng cạnh cửa hàng.
	Looks.wear("goc")
	Looks.wear("bang")
	Progress.changed.emit()
	var shop := game.planet.shop
	var front := shop.global_transform * Vector3(0, 0.4, -3.0)
	p.put(front)
	p.look_toward(shop.global_position, 0.05)
	await _shot("e_cua_hang", 0.8)
	Looks.wear("lua")
	Looks.wear("bun")
	Looks.wear("cat")
	Looks.wear("cuoi")
	Progress.changed.emit()
	p.spawn(game.planet)
	game.ship.call_here()
	await get_tree().create_timer(7.0).timeout
	var near := game.ship.global_position
	var side := near.cross(game.ship.global_basis.z).normalized()
	p.put((near + side * 6.5).normalized() * (game.planet.floor_radius(near + side * 6.5) + 0.3))
	p.look_toward(near, -0.05)
	await _shot("e_tau", 0.6)
	# Ngoài không gian: hành tinh thứ Tám nhìn từ xa.
	game.enter(Planet.create("cuoi"))
	p.spawn(game.planet)
	var pl := game.planet
	var d := pl.shape.pool
	p.set_physics_process(false)
	game.orbit.set_local_time(d, -40.0)
	p.global_position = (d + pl.spawn_dir.cross(d) * 0.9).normalized() * 330.0
	p.look_toward(Vector3.ZERO, -1.2)
	await _shot("e_xa", 0.8)
	var across := d.cross(pl.spawn_dir).cross(d).normalized()
	for shot: Array in [["e_ho_ngay", -50.0], ["e_ho_toi", 84.0], ["e_ho_dem", 180.0]]:
		game.orbit.set_local_time(d, shot[1])
		var shore := (d + across * (TerrainShape.POOL + 3.5) / pl.radius).normalized()
		p.set_physics_process(true)
		p.put(shore * (pl.floor_radius(shore) + 0.3))
		p.look_toward(d * pl.radius, -0.06)
		await _shot(shot[0], 1.0)
	p.spawn(pl)
	game.orbit.set_local_time(pl.spawn_dir, -30.0)
	await _shot("e_dong_hoa", 0.8)
	DirAccess.remove_absolute("user://test_endp.json")
	get_tree().quit()
