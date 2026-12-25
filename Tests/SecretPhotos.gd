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
	_hush()
	_stand(s.frame() * Vector3(2.0, 0.3, 2.5), s.frame() * Vector3(12.0, 1.0, 0.0), 0.0)
	await _shot("s_cat_cua_ra", 0.8)
	_stand(s.frame() * Vector3(10.0, 0.3, 0.0), s.frame() * Vector3(18.0, 1.0, 0.0), 0.0)
	await _shot("s_cat_hanh_lang", 0.6)
	_stand(s.frame() * Vector3(-8.2, 0.3, -8.2), s.frame() * Vector3(-8.6, 1.0, -9.0), 0.0)
	await _shot("s_cat_goc_tuong", 0.6)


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
	# Từ trên cao và từ trong nhìn lên, ban ngày rồi ban đêm: ở trên không được thấy lối đi, ở trong phải thấy trời.
	for i in 2:
		var when: String = ["ngay", "dem"][i]
		game.orbit.set_local_time(s.center, 40.0 + 140.0 * i)
		for one: Array in [["doc", s.spot(0.0, 2.0, 46.0), -1.45], ["cheo", s.spot(0.4, 46.0, 24.0), -0.45], ["sat", s.spot(0.4, 24.0, 7.0), -0.25], ["cua", s.spot(0.05, 27.0, 5.5), -0.2]]:
			_float(one[1], s.middle(), one[2])
			await _shot("s_bun_%s_%s" % [one[0], when], 1.0)
		p.first_person = true
		_float(s.spot(0.4, 60.0, 34.0), s.middle(), -0.5)
		Input.action_press("zoom")
		await _shot("s_bun_ong_nhom_%s" % when, 1.0)
		Input.action_release("zoom")
		p.first_person = false
		_stand(t.place(Vector3(PumpkinMaze.EDGE + 6.0, 0.0, 1.0)), t.place(Vector3(PumpkinMaze.EDGE, 0, 0)), 0.0)
		await _shot("s_bun_loi_vao_%s" % when, 1.0)
		await _in_maze(Vector2i(6, 3), t.place(t.cell_at(Vector2i(5, 3))), -0.02)
		await _shot("s_bun_trong_%s" % when, 1.0)
		p._pitch = 0.75
		await _shot("s_bun_troi_%s" % when, 0.6)
		_stand(t.place(Vector3(PumpkinMaze.EDGE + 6.0, 0.0, 1.0)), s.middle())
		await get_tree().create_timer(0.3).timeout
	await _in_maze(Vector2i(6, 3), t.place(t.cell_at(Vector2i(5, 3))), -0.05)
	p._torch.on = true
	_hush()
	t.ghosts[0].at = p.global_position + p._forward * 6.0
	t.ghosts[0].wait = 0.0
	await _shot("s_bun_ma", 0.6)
	var k: int = t.order[0]
	_stand(t.pumpkins[k].at + (s.middle() - t.pumpkins[k].at).normalized() * 3.6, t.pumpkins[k].at, -0.06)
	t._set_on(k, true)
	p._torch.on = false
	await _shot("s_bun_bi_ngo", 0.8)
	# Ngồi trong tàu bay ngang qua.
	_float(s.spot(0.4, 40.0, 20.0), s.middle(), -0.4)
	p.piloting = true
	game.ship.state = Ship.State.FLYING
	game.ship.show()
	game.ship.model.scale = Vector3.ONE
	game.ship.global_transform = Transform3D(Basis.looking_at((s.middle() - p.global_position).normalized(), s.center), p.global_position)
	game.ship._look = game.ship.global_basis
	game.ship._cam = game.ship._look
	await _shot("s_bun_tau", 0.6)
	game.ship.stow()


## Đi vào mê cung qua cửa rồi đứng ở ô c.
func _in_maze(c: Vector2i, to: Vector3, pitch: float) -> void:
	var t: PumpkinMaze = s
	_stand(t.place(Vector3(PumpkinMaze.EDGE - 0.8, 0.0, 0)), s.middle())
	await get_tree().create_timer(0.2).timeout
	_stand(t.place(t.cell_at(c)), to, pitch)
	await get_tree().create_timer(1.0).timeout
	_hush()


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
