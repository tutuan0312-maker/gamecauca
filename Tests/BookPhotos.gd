extends "res://Tests/Photos.gd"
## Chụp sổ tay, hướng dẫn, thẻ thành tựu: godot --path . --resolution 1600x900 res://Tests/BookPhotos.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Chronicle.forced = true
	Progress.catches = {ca_bong = {count = 42, best = 30.0}, ca_dieu = {count = 1, best = 80.0}, ca_mua = {count = 1, best = 50.0}, ca_trang = {count = 1, best = 100.0}, ca_sau = {count = 2, best = 455.0}}
	Progress.badges = ["goc", "bun"]
	Progress.glove = true
	Progress.tally = {photo_goc = 2, photo_cat = 1}
	Progress.zones = {goc = 1}
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	await _shot("s_the", 1.6)
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	var book: Journal = menu.get_node("%Journal")
	menu._show_page(book)
	for id: Array in Journal.PARTS:
		book.open_part(id[0])
		await _shot("s_%s" % id[0], 0.4)
	Progress.friends = {goc = 6, cat = 6, bang = 6, nuoc = 6, bun = 6, lua = 6, tau = 6}
	book.open_part("diary")
	for b: Button in book.find_children("*", "Button", true, false):
		if b.text == "Nồi cá kho":
			b.pressed.emit()
	await _shot("s_cong_thuc", 0.4)
	menu._show_page(menu.get_node("%Guide"))
	await _shot("s_huong_dan", 0.3)
	menu.get_node("%Guide")._open(1)
	await _shot("s_cau_ca", 0.3)
	menu.get_node("%Guide")._open(10)
	await _shot("s_lang", 0.3)
	menu._set_paused(false)
	game.enter(Planet.create("bun"))
	game.player.place_at(game.planet.spawn_dir, 0.3)
	await _shot("s_toi_noi", 3.4)
	get_tree().quit()
