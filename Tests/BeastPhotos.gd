extends "res://Tests/BeastChecks.gd"
## Chụp dáng lấy đà, ra đòn, vết trên kính, cảnh báo chung và hồ cá sấu:
## godot --path . --resolution 1920x1080 res://Tests/BeastPhotos.tscn -- cat bang nuoc bun lua tau ho


func _moves(id: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	var kind: String = MOVES[id][0]
	one = fauna.animals.filter(func(a: Node3D) -> bool: return a is Hunter and a.kind == kind)[0]
	for a: Node3D in fauna.animals:
		if a is Hunter and a != one:
			a.set_process(false)
	pad = game.planet.shape.nearest_pad(one.dir, 4.0).dir if id == "nuoc" else Vector3.ZERO
	spot = pad if id == "nuoc" else _flat_place()
	game.orbit.set_local_time(spot, -45.0)
	game.hud._help_time = 0.0
	p.first_person = true
	for name: String in MOVES[id][1]:
		await _set_up(name, MOVES[id][1][name])
		game.events.fx._title_time = 0.0
		# Đứng lệch sang bên để thấy dáng con thú.
		await _until(func() -> bool: return one._lead <= (0.7 if id == "nuoc" else 0.0), 3.0)
		if name == "circle":
			p.look_toward(one.global_position, -0.1)
			await _snap("q_shark_circle_0")
			await _until(func() -> bool: return one._lead <= 0.0, 3.0)
		if id != "nuoc":
			var way := p.global_position - one.global_position
			p.place_at(fauna.planet.up_at(one.global_position + way.rotated(spot, 0.9).normalized() * 6.5), 0.15)
		p.look_toward(one.global_position, -0.22)
		await _until(func() -> bool: return one.mood == Hunter.Mood.AIM and one._clock > one._warn * 0.85, 4.0)
		await _snap("q_%s_%s_1" % [kind, name])
		await _until(func() -> bool: return one.mood == Hunter.Mood.STRIKE and one._clock > 0.09, 2.0)
		await _snap("q_%s_%s_2" % [kind, name])
	p.first_person = false
	# Đứng yên chịu đòn: vết trên kính. Rồi quay lưng: chỉ còn cảnh báo chung.
	await _set_up(MOVES[id][1].keys()[0], MOVES[id][1].values()[0])
	p.look_toward(one.global_position)
	await _until(func() -> bool: return Progress.hp < 100.0, 4.0)
	await _wait(0.12)
	await _snap("q_%s_scar" % kind)
	await _set_up(MOVES[id][1].keys()[1], 6.5)
	p.look_toward(p.global_position + (p.global_position - one.global_position).rotated(spot, 0.7))
	await _wait(0.6)
	await _snap("q_%s_sign" % kind)


func _pool() -> void:
	game.hud._help_time = 0.0
	for g in fauna.guards:
		g.set_process(true)
	var bog: CrocPool = game.planet.get_node("CrocPool")
	game.orbit.set_local_time(bog.global_position.normalized(), -45.0)
	p.place_at((bog.global_transform * Vector3(-1.0, 0, 6.5)).normalized(), 0.2)
	p.first_person = true
	p.look_toward(bog.global_transform * Vector3(2.0, 0, 1.6), 0.18)
	await _wait(1.0)
	await _snap("q_pool_sign")
	p.first_person = false
	game.calm_beasts = false
	_stand(0.0)
	await _wait(0.8)
	game.events.fx._title_time = 0.0
	await _cast(0.5)
	for i in 2500:
		await get_tree().process_frame
		if f.state == Fishing.State.WAIT:
			f._clock = 0.0
		if fauna.guards.any(func(g: Hunter) -> bool: return g.mood == Hunter.Mood.AIM and g._clock > 1.0):
			break
	await _snap("q_pool_attack")


func _snap(name: String) -> void:
	get_tree().paused = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % name)
	get_tree().paused = false
