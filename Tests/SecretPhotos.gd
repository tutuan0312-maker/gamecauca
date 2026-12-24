extends "res://Tests/Photos.gd"
## Chụp các kịch bản ẩn: godot --path . --resolution 1920x1080 res://Tests/SecretPhotos.tscn -- goc cat

var p: Player
var s: Secret


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	p = game.player
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
			p.spawn(game.planet)
		await get_tree().process_frame
		s = game.planet.secret
		await call("_" + id)
	get_tree().quit()


func _hush() -> void:
	game.events.fx._title_time = 0.0


## Máy ảnh đứng ở một điểm bất kỳ, người chơi đứng yên giữa trời.
func _float(at: Vector3, to: Vector3, pitch: float) -> void:
	p.set_physics_process(false)
	p.global_position = at
	p.clearance = 30.0
	p.look_toward(to, pitch)


func _stand(at: Vector3, to: Vector3, pitch := -0.1) -> void:
	p.set_physics_process(true)
	p.put(at + at.normalized() * 0.3)
	p.look_toward(to, pitch)


func _goc() -> void:
	var t: FirstTree = s
	var clue := s.clue_at.normalized()
	game.orbit.set_local_time(clue, -35.0)
	_stand(s.clue_at + (game.planet.spawn_dir - clue).normalized() * 3.0, s.clue_at)
	await _shot("s_goc_1", 1.0)
	game.orbit.set_local_time(s.center, -35.0)
	_hush()
	_stand(s.spot(0.0, 22.0), s.middle(), 0.12)
	await _shot("s_goc_2", 1.5)
	game.orbit.set_local_time(s.center, 180.0)
	Progress.gems["ca_trang"] = 1
	_stand(t.bowl + s.gate * 2.2, s.middle(), 0.0)
	await get_tree().create_timer(0.5).timeout
	_hush()
	t.use()
	await _shot("s_goc_3", 1.6)
	t.phase = 2
	s.finish()
	_stand(s.spot(0.25, 25.0), s.middle(), 0.22)
	await _shot("s_goc_4", 5.5)


func _cat() -> void:
	game.orbit.set_local_time(s.center, -45.0)
	_float(s.spot(0.25, 44.0, 14.0), s.middle(), -0.2)
	await _shot("s_cat_1", 1.0)
	s.memo().open = true
	_stand(s.spot(0.0, 26.0), s.middle(), 0.1)
	await _shot("s_cat_2", 7.0)
	_stand(s.frame() * Vector3(7.0, 0.3, 3.0), s.frame() * Vector3(-4.0, 1.0, -1.0), -0.08)
	await get_tree().create_timer(0.5).timeout
	_hush()
	await _shot("s_cat_3", 1.0)
	for i in 3:
		s.faces[i] = PharaohTomb.RIGHT[i]
	await _shot("s_cat_4", 0.7)
	await _shot("s_cat_5", 1.2)


func _bang() -> void:
	var t: Christmas = s
	game.orbit.set_local_time(s.center, 180.0)
	_stand(s.spot(0.6, 11.0), s.middle(), 0.1)
	await get_tree().create_timer(0.5).timeout
	_hush()
	for i in 3:
		t._set_tree(t.trees[i], true)
	_float(s.spot(0.4, 34.0, 9.0), s.middle(), -0.12)
	await _shot("s_bang_1", 0.8)
	_stand(s.spot(0.4, 20.0), s.middle(), 0.2)
	await get_tree().create_timer(0.3).timeout
	t.phase = 1
	s.active = true
	for i in 5:
		t._set_tree(t.trees[i], true)
	await _shot("s_bang_2", 5.6)
	_hush()
	_stand(t.gift + s.gate * 5.0, t.gift, -0.05)
	await _shot("s_bang_3", 7.5)


func _nuoc() -> void:
	var t: Kraken = s
	game.orbit.set_local_time(game.planet.shape.turtles[0].dir, -30.0)
	t.back = 0
	_stand(t.rim(0.8, 0.86), t.rim(0.8, 1.6), 0.08)
	await get_tree().create_timer(0.4).timeout
	game.vitals.god = true
	t._begin(0)
	await _shot("s_nuoc_1", 4.0)
	_hush()
	await _shot("s_nuoc_2", 1.4)
	t.lit = 7
	await get_tree().create_timer(2.5).timeout
	_stand(t.rim(t.grabs[0].a - 0.35, 0.68), t.rim(t.grabs[0].a, 0.8), -0.1)
	_hush()
	await _shot("s_nuoc_3", 1.2)
	for g in t.grabs:
		g.free = 0.01
	_stand(t.rim(0.8, 0.86), t.rim(0.8, 1.6), 0.08)
	await _shot("s_nuoc_4", 7.0)


func _bun() -> void:
	var t: PumpkinMaze = s
	game.orbit.set_local_time(s.center, 180.0)
	_float(s.spot(0.0, 42.0, 26.0), s.middle(), -0.5)
	await _shot("s_bun_1", 1.0)
	_stand(t.place(Vector3(3.5 * PumpkinMaze.CELL + 7.0, 0.0, 2.0)), t.place(Vector3(3.5 * PumpkinMaze.CELL, 0, 0)), 0.0)
	await _shot("s_bun_2", 1.0)
	_stand(t.place(t.cell_at(Vector2i(6, 3))), t.place(t.cell_at(Vector2i(5, 3))), -0.05)
	p._torch.on = true
	await get_tree().create_timer(0.4).timeout
	_hush()
	t.ghosts[0].at = p.global_position + p._forward * 6.0
	t.ghosts[0].wait = 0.0
	await _shot("s_bun_3", 0.6)
	var k: int = t.order[0]
	_stand(t.pumpkins[k].at + (s.middle() - t.pumpkins[k].at).normalized() * 3.6, t.pumpkins[k].at, -0.06)
	t._set_on(k, true)
	p._torch.on = false
	await _shot("s_bun_4", 0.8)


func _lua() -> void:
	var t: SleepingDragon = s
	game.orbit.set_local_time(s.center, -50.0)
	_float(s.spot(0.35, 27.0, 11.0), s.middle(), -0.34)
	await _shot("s_lua_1", 1.0)
	_stand(s.spot(0.15, 17.5), s.middle(), -0.04)
	await get_tree().create_timer(0.4).timeout
	_hush()
	await _shot("s_lua_2", 1.0)
	game.vitals.god = true
	t.lit = 3
	t.phase = 1
	await _shot("s_lua_3", 1.6)
	_hush()
	_stand(s.spot(0.1, 27.0), s.middle(), 0.05)
	await _shot("s_lua_4", 1.3)


func _tau() -> void:
	var t: LastSignal = s
	s.memo().read = true
	game.orbit.set_local_time(t.logs[1].at.normalized(), -40.0)
	_stand(t.logs[1].at + t.logs[1].at.normalized().cross(s.gate).normalized() * 3.0, t.logs[1].at, -0.1)
	await _shot("s_tau_1", 1.0)
	s.memo().logs = {"0": true, "1": true, "2": true, "3": true}
	game.orbit.set_local_time(s.center, -60.0)
	_stand(s.spot(0.0, 19.0), s.middle(), 0.08)
	await _shot("s_tau_2", 1.0)
	_stand(t.posts[0].at + (t.posts[0].at - s.middle()).normalized() * 1.6, s.middle(), 0.0)
	await _shot("s_tau_3", 0.8)
	t.lit = 4
	t.phase = 1
	_stand(s.spot(0.3, 21.0), s.middle(), 0.24)
	await _shot("s_tau_4", 1.5)
