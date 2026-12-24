extends "res://Tests/Photos.gd"
## Chụp cửa hàng, thanh máu, bị thương, túi rơi và các bảng mới:
## godot --path . --resolution 1920x1080 res://Tests/SurvivalPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	Progress.gemi = 640
	Progress.gems = {ca_bong = 4, ca_mua = 2, ca_sau = 1}
	Progress.badges = ["goc", "bun"]
	Progress.inlay = ["ca_sau", "ca_mua"]
	Progress.catches = {ca_bong = {count = 4, best = 30.0}, ca_mua = {count = 2, best = 50.0}, ca_sau = {count = 1, best = 192.0}}
	var p := game.player
	var shop := game.planet.shop
	game.vitals.god = false
	await get_tree().create_timer(0.8).timeout
	p.look_toward(shop.global_position, -0.12)
	await _shot("v1_xa", 0.8)
	p.place_at((shop.global_transform * Vector3(-2.2, 0, -8.5)).normalized(), 0.2)
	p.look_toward(shop.global_transform * Vector3(0.6, 0, 0), -0.02)
	await _shot("v2_cua_hang", 0.9)
	p.place_at((shop.global_transform * Vector3(0, 0, -4.2)).normalized(), 0.2)
	p.look_toward(shop.global_position, 0.0)
	game.orbit.set_local_time(game.planet.shop_dir, 170.0)
	await _shot("v3_ban_dem", 0.9)
	game.orbit.set_local_time(game.planet.shop_dir, -35.0)
	Progress.hp = 26.0
	game.vitals.hurt(2.0, "thử")
	await _shot("v4_thap_mau", 0.2)
	Progress.hp = 6.0
	await _shot("v5_sap_guc", 1.2)
	Progress.hp = 70.0
	Progress.drop = {planet = "goc", at = [0, 0, 0], gems = {ca_bong = 1}, gemi = 5}
	var bag := (shop.global_transform * Vector3(-9, 0, -14)).normalized()
	bag *= game.planet.floor_radius(bag)
	Progress.drop.at = [bag.x, bag.y, bag.z]
	p.place_at((shop.global_transform * Vector3(-6, 0, -7)).normalized(), 0.2)
	p.look_toward(bag, -0.1)
	await _shot("v6_tui_roi", 0.9)
	var menu := game.get_node("PauseMenu")
	Progress.drop = {}
	var n := 7
	for page: String in ["%Shop", "%Bag", "%Guide", "%List", "%Admin"]:
		if page == "%Admin":
			Progress.mode = "cheat"
		menu._set_paused(true)
		menu._show_page(menu.get_node(page))
		await _shot2("v%d_%s" % [n, page.trim_prefix("%").to_lower()])
		n += 1
	Progress.hp = 100.0
	menu._set_paused(false)
	game.vitals.hurt(500.0, "đá núi lửa rơi trúng")
	await _shot("v12_guc", 0.3)
	get_tree().quit()


func _shot2(label: String) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
