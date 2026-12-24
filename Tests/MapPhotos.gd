extends "res://Tests/Photos.gd"
## Chụp bản đồ lớn: godot --path . --resolution 1600x900 res://Tests/MapPhotos.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	var p := game.player
	Progress.catches = {ca_bong = {count = 4, best = 30.0}}
	await get_tree().create_timer(0.8).timeout
	var menu := game.get_node("PauseMenu")
	var map: BigMap = menu.map
	for id: String in ["goc", "nuoc", "bun"]:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
			p.place_at(game.planet.spawn_dir, 0.5)
			await get_tree().create_timer(0.8).timeout
		menu._set_paused(true)
		menu._show_page(map)
		map.add_pin(map.dir_at(Vector2(430, 220)))
		var begin := Time.get_ticks_msec()
		var worst := 0.0
		while map._task >= 0:
			await get_tree().process_frame
			worst = maxf(worst, get_process_delta_time())
		print("ảnh nét %s: %d ms, khung chậm nhất %.0f ms" % [id, Time.get_ticks_msec() - begin, worst * 1000.0])
		if id == "nuoc":
			map._zoom = 0.92
			map._hover = map.marks().filter(func(m: Dictionary) -> bool: return m.kind == "zone")[0]
		await _shot("m_%s" % id, 0.4)
		map._hover = {}
		menu._set_paused(false)
	await _shot("m_mui_chi", 0.6)
	menu._set_paused(true)
	menu._show_page(map)
	map._system = true
	map.refresh()
	await _shot("m_he_sao", 0.4)
	menu._show_page(menu.get_node("%List"))
	await _shot("m_menu", 0.4)
	get_tree().quit()
