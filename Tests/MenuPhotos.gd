extends "res://Tests/Photos.gd"
## Chụp mọi trang menu, màn hình chiến thắng và lời kết:
## godot --path . --resolution 1920x1080 res://Tests/MenuPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Progress.save_path = "user://test_menu.json"
	Progress.clear()
	Progress.gemi = 1240
	for i in FishCatalog.FISH.size():
		if i % 3 != 1:
			for k in 1 + i % 4:
				Progress.add_catch(FishCatalog.FISH[i], 20.0 + i)
	for id: String in ["goc", "bang", "lua", "nuoc"]:
		Progress.secrets[id] = {done = true}
	Progress.badges.assign(FishCatalog.PLANETS.map(func(d: Dictionary) -> String: return d.id))
	Progress.won = true
	Looks.wear("bang")
	Progress.items.cloak = 0
	Progress.mode = "cheat"
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	await get_tree().create_timer(0.8).timeout
	await _shot("n_choi", 0.3)
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	for page: String in ["List", "Guide", "Journal", "Bag", "Shop", "Admin", "Options"]:
		menu._show_page(menu.get_node("%" + page))
		await _shot("n_%s" % page.to_lower(), 0.5)
	menu._set_paused(false)
	game.finale.open("win")
	await _shot("n_win", 2.6)
	game.finale.open("end")
	await _shot("n_end", 9.0)
	game.finale.close()
	DirAccess.remove_absolute("user://test_menu.json")
	get_tree().quit()
