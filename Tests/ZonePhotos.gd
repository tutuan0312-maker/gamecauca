extends "res://Tests/Photos.gd"
## Chụp các khu khó: godot --path . --resolution 1920x1080 res://Tests/ZonePhotos.tscn -- goc cat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	var p := game.player
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await get_tree().process_frame
		var zone := game.planet.zone
		game.orbit.set_local_time(zone.center, -40.0)
		# Nhìn cả khu từ trên cao, phía lối vào.
		p.set_physics_process(false)
		p.global_position = zone.spot(0.0, 50.0, 24.0)
		p.look_toward(zone.middle(), -0.42)
		p.clearance = 30.0
		await _shot("z_%s_1" % id, 1.2)
		# Đứng ở lối vào.
		p.set_physics_process(true)
		p.put(zone.gate_point())
		p.look_toward(zone.middle(), -0.12)
		game.events.fx._title_time = 0.0
		await _shot("z_%s_2" % id, 1.0)
		# Vào qua cửa thì khu mới tính là đang chơi.
		var door := zone.polar(zone.gate_point()).x
		p.put(zone.spot(door, zone.info.wide - 1.0, zone.high(zone.gate_point())))
		await get_tree().create_timer(0.2).timeout
		# Ở cột đèn thứ nhất, nhìn sang đèn thứ hai.
		p.put(zone.lamps[0].at + zone.center * 0.3 + (zone.spot(0.0, 0.0) - zone.lamps[0].at).normalized() * 1.2)
		p.look_toward(zone.lamps[1].at, -0.14)
		if id == "cat":
			await get_tree().create_timer(1.0).timeout
			game.events.fx._title_time = 0.0
			await _shot("z_cat_3", 0.4)
			var worm: Sandworm = zone.worm
			worm.busy = false
			p.look_toward(zone.spot(1.4, 9.0), -0.02)
			worm.attack(zone.spot(1.4, 6.0), 0.5, true)
			await _shot("z_cat_4", 1.35)
			await _shot("z_cat_5", 1.0)
		elif id == "lua":
			await get_tree().create_timer(3.0).timeout
			game.events.fx._title_time = 0.0
			await _shot("z_lua_3", 8.5)
		else:
			await get_tree().create_timer(2.6).timeout
			game.events.fx._title_time = 0.0
			await _shot("z_%s_3" % id, 0.6)
	get_tree().quit()
