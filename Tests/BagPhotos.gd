extends "res://Tests/Photos.gd"
## Chụp thanh đồ chín ô, rương, thẻ cá lúc túi đầy và lời nhắc phím phía trên thanh:
## godot --path . --resolution 1920x1080 res://Tests/BagPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	Progress.clear()
	Progress.gemi = 1240
	Progress.badges = ["goc", "cat"]
	Progress.inlay = ["ca_mua"]
	Progress.items = {health = 7, thermo = 1, cloak = 3}
	Progress.gems = {ca_bong = 6, ca_trang = 12, ca_sao = 4, ca_cuoi = 1}
	Progress.store = {gems = {ca_mua = 37, ca_dieu = 128, ca_kim = 8, luon_rong = 2, ca_cuc_quang = 5, cua_reu = 61}, items = {health = 14}}
	for f in FishCatalog.FISH:
		Progress.catches[f.id] = {count = 3, best = f.size.x + 5.0}
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	var p := game.player
	var hot := game.hud.hotbar
	var menu := game.get_node("PauseMenu")
	await _shot("b0_moi_vao", 1.5)
	game.hud._help_time = 0.0
	hot._choose(4)
	await _shot("b1_chon_ngoc", 0.6)
	hot._choose(0)
	await _shot("b2_chon_thuoc", 0.3)
	game.flasks._held = true
	await _shot("b3_vong_thuoc", 0.7)
	game.flasks._close()
	var chest := game.planet.shop.stash
	var out := (chest.global_position - game.planet.shop.global_position).normalized()
	p.place_at((chest.global_position + out * 2.0 + chest.global_basis.z * -1.0).normalized(), 0.3)
	p.look_toward(game.planet.shop.global_position, -0.1)
	await _shot("b4_ruong", 1.2)
	for page: Control in [menu.stash, menu.get_node("%Shop"), menu.get_node("%Bag"), menu.get_node("%Guide")]:
		menu._open_quick(page)
		await _shot("b5_%s" % (page.name.to_lower() if page != menu.stash else "stash"), 0.6)
	menu.get_node("%Guide")._open(1)
	await _shot("b5_guide_cau", 0.3)
	menu._show_page(menu.get_node("%Journal"))
	menu._set_paused(false)
	# Tới cầu câu trên đảo mây.
	var island := game.planet.nearest_island(p.global_position)
	p.place_at(island.to_global(Vector3(0, 0, -11.5)), 0.0)
	p.global_position = island.to_global(Vector3(0, 0.6, -11.5))
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(3, 0, -40)), -0.22)
	hot._choose(3)
	await _shot("b6_cau", 1.0)
	Progress.gems = {ca_trang = 60}
	Progress.changed.emit()
	p.fishing.fish = FishCatalog.fish("ca_bong")
	p.fishing._land()
	await _shot("b7_tui_day", 1.2)
	p.fishing.cancel()
	get_tree().quit()
