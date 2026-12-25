extends "res://Tests/Photos.gd"
## Chụp mèo từ nhiều phía, tàu đậu và ốc đảo:
## godot --path . --resolution 1920x1080 res://Tests/CatPhotos.tscn -- meo tau cat

var p: Player
var _cam := Camera3D.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Progress.save_path = "user://test_cat.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	add_child(_cam)
	_cam.fov = 40.0
	game.hud._help_time = 0.0
	p = game.player
	await get_tree().create_timer(0.8).timeout
	for part in OS.get_cmdline_user_args():
		await call("_" + part)
	DirAccess.remove_absolute("user://test_cat.json")
	get_tree().quit()


## Máy quay đứng cách người một quãng: x phải, y cao, z sau lưng.
func _watch(from: Vector3, high := 1.1) -> void:
	var up := p.up_direction
	var back := -p._facing
	var side := back.cross(up).normalized() * -1.0
	_cam.global_position = p.global_position + side * from.x + up * from.y + back * from.z
	_cam.look_at(p.global_position + up * high, up)
	_cam.make_current()


func _meo() -> void:
	for v: Array in [["m_truoc", Vector3(0.9, 1.3, -4.2)], ["m_ben", Vector3(4.2, 1.3, -0.6)], ["m_sau", Vector3(-1.4, 1.8, 4.0)]]:
		_watch(v[1])
		await _shot(v[0], 0.5)
	Looks.wear("goc")
	Looks.wear("bang")
	Progress.changed.emit()
	_watch(Vector3(1.6, 1.3, -3.8))
	await _shot("m_noel", 0.4)
	Looks.wear("lua")
	Looks.wear("cuoi")
	Progress.changed.emit()
	await _shot("m_vuong_mien", 0.4)
	Progress.looks = {}
	Progress.changed.emit()
	p.camera.make_current()
	await _shot("m_choi", 0.4)


## Mũ tặng của các ngôi làng.
func _mu() -> void:
	for id: String in Looks.GIFTS:
		Looks.wear(id)
		Progress.changed.emit()
		_watch(Vector3(1.0, 1.7, -2.6), 1.45)
		await _shot("m_" + id, 0.4)
	Progress.looks = {}


func _tau() -> void:
	var ship := game.ship
	p.spawn(game.planet)
	await get_tree().create_timer(0.6).timeout
	ship.call_here()
	await get_tree().create_timer(2.6).timeout
	p.camera.make_current()
	p.look_toward(ship.global_position, 0.1)
	await _shot("t_dau", 0.6)
	game.orbit.set_local_time(p.global_position.normalized(), 100.0)
	await _shot("t_dem", 0.6)
	game.orbit.set_local_time(p.global_position.normalized(), -40.0)
	ship.board()
	await get_tree().create_timer(0.8).timeout
	await _shot("t_len", 0.0)
	while not p.piloting:
		await get_tree().physics_frame
	await _shot("t_cat_canh", 0.9)
	Input.action_press("move_forward")
	Input.action_press("jump")
	await _shot("t_bay", 3.0)
	Input.action_release("move_forward")
	Input.action_release("jump")
	ship.leave()
	while ship.state == Ship.State.GLIDING and ship._t < 0.8:
		await get_tree().physics_frame
	await _shot("t_ha", 0.0)
	while ship.state != Ship.State.STOWED:
		await get_tree().physics_frame


func _cat() -> void:
	game.enter(Planet.create("cat"))
	var pl := game.planet
	var pool := pl.shape.pool
	var way := (pl.spawn_dir - pool * pl.spawn_dir.dot(pool)).normalized()
	p.camera.make_current()
	game.orbit.set_local_time(pool, -40.0)
	p.place_at((pool + way * 44.0 / pl.radius).normalized(), 16.0)
	p.look_toward(pool * pl.radius, -0.28)
	p.set_physics_process(false)
	await _shot("c_oc_dao_1", 1.2)
	p.set_physics_process(true)
	p.place_at((pool + way * (TerrainShape.POOL + 3.4) / pl.radius).normalized(), 0.3)
	p.look_toward(pool * pl.radius, -0.12)
	await _shot("c_oc_dao_2", 1.2)
	var wet := pl.water.nearest(pl.spawn_dir)
	game.orbit.set_local_time(wet, -40.0)
	var back := (pl.spawn_dir - wet * pl.spawn_dir.dot(wet)).normalized()
	p.place_at((wet + back * 11.0 / pl.radius).normalized(), 0.3)
	p.look_toward(wet * pl.radius, -0.15)
	await _shot("c_ho_cat", 1.6)
	p.place_at((wet + back * 45.0 / pl.radius).normalized(), 22.0)
	p.look_toward(wet * pl.radius, -0.3)
	await _shot("c_tren_cao", 1.0)


func _da() -> void:
	game.enter(Planet.create("cat"))
	var zone := game.planet.zone
	p.camera.make_current()
	game.orbit.set_local_time(zone.center, -40.0)
	p.place_at((zone.center + zone.gate * 46.0 / game.planet.radius).normalized(), 20.0)
	p.look_toward(zone.middle(), -0.35)
	p.set_physics_process(false)
	await _shot("d_thung_lung", 1.2)
	p.set_physics_process(true)
	p.spawn(game.planet)
	game.orbit.set_local_time(game.planet.spawn_dir, -40.0)
	game.events.start("tornado")
	p.look_toward(game.events.event.at, 0.15)
	await get_tree().create_timer(8.0).timeout
	p.look_toward(game.events.event.at, 0.15)
	await _shot("d_loc", 0.6)
	game.enter(Planet.create("lua"))
	p.spawn(game.planet)
	await get_tree().create_timer(0.3).timeout
	game.orbit.set_local_time(game.planet.spawn_dir, -40.0)
	game.events.start("eruption")
	await _shot("d_nui_lua", 10.0)
	zone = game.planet.zone
	p.put(zone.spot(zone.polar(zone.gate_point()).x, zone.info.wide - 0.4, zone.high(zone.gate_point())))
	await get_tree().create_timer(0.2).timeout
	p.put(zone.lamps[1].at + zone.center * 0.3)
	p.look_toward(zone.middle(), -0.1)
	game.orbit.set_local_time(zone.center, -40.0)
	await _shot("d_mieng_nui", 3.0)


func _tu() -> void:
	var island := game.planet.islands[0]
	var menu := game.get_node("PauseMenu")
	p.camera.make_current()
	p.put(island.to_global(Vector3(0.6, 0.6, -2.2)))
	game.orbit.set_local_time(p.global_position.normalized(), -40.0)
	p.look_toward(island.to_global(Vector3(0, 1.6, 4.6)), -0.05)
	await _shot("u_tu_do", 1.0)
	Looks.wear("k_rom")
	Looks.wear("k_bien")
	Progress.secrets["bang"] = {done = true}
	Progress.changed.emit()
	menu._set_paused(true)
	menu._show_page(menu.get_node("%Wardrobe"))
	await _shot("u_bang", 0.8)
	menu.get_node("%Wardrobe")._cat.rotation.y = PI
	Looks.choose("hat", "k_len")
	Looks.choose("suit", "k_hong")
	menu.get_node("%Wardrobe").refresh()
	await _shot("u_len", 0.4)
	menu._set_paused(false)
	Progress.looks = {}
	Progress.changed.emit()
