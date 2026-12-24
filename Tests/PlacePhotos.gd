extends "res://Tests/Photos.gd"
## Chụp cận các cảnh đặc biệt: rùa, sen, bia cổ, cây đước, cá sấu.
## godot --path . --resolution 1920x1080 res://Tests/PlacePhotos.tscn -- nuoc bun

var p: Player


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.get_node("PauseMenu").queue_free()
	get_tree().paused = false
	game.hud._help_time = 0.0
	p = game.player
	p.set_physics_process(false)
	for id in OS.get_cmdline_user_args():
		game.enter(Planet.create(id))
		game.orbit.set_angle_deg(-28.0)
		await get_tree().create_timer(0.3).timeout
		if id == "nuoc":
			var t := game.planet.shape.turtles[0]
			await _from("x_nuoc_1_rua", t.dir, t.ahead * 74.0 + t.side * 26.0, 9.0, -0.02)
			await _from("x_nuoc_2_rua_ngang", t.dir, t.side * 62.0 + t.ahead * 14.0, 4.0, 0.06)
			await _from("x_nuoc_3_tren_cao", t.dir, t.side * 34.0 + t.ahead * 42.0, 48.0, -0.66)
			await _from("x_nuoc_5_tren_mai", t.dir, Vector3.ZERO, 0.1, 0.05, game.planet.spawn_dir)
			var pad := game.planet.shape.nearest_pad((t.dir + t.side * 0.30).normalized(), 3.0)
			await _from("x_nuoc_4_la_sen", t.dir, pad.dir * 0.0, 0.1, 0.0, pad.dir)
		else:
			var pool := game.planet.get_node("CrocPool")
			await _from("x_bun_vung_1", pool.global_position.normalized(), Vector3.ZERO, 0.0, -0.10, pool.to_global(Vector3(0, 0, 11.0)).normalized())
			var end := pool.to_global(Vector3(-1.0, 0, 1.0))
			p.place_at(end.normalized(), 0.1)
			p.look_toward(pool.to_global(Vector3(0, 0, -40)), -0.12)
			p.fishing._spot = game.planet.fishing_spot(end)
			p.fishing.fish = FishCatalog.fish("ca_sau")
			p.fishing._aim = -pool.global_basis.z
			p.fishing._float_dir = pool.to_global(Vector3(0, 0, -22)).normalized()
			p.fishing._hook()
			await _shot("x_bun_vung_2", 1.6)
			p.fishing.cancel()
			p.first_person = true
			for kind: String in ["stele_a", "stele_b", "stele_c", "mangrove", "croc", "tomb"]:
				var found := _find(kind)
				if found != Vector3.ZERO:
					var away := {"mangrove": 13.0, "croc": 3.6}.get(kind, 17.0) as float
					var side := _clear_side(found, away, 0.6 if kind == "croc" else 4.0)
					await _from("x_bun_%s" % kind, found, side * away, 0.1, -0.35 if kind == "croc" else 0.22)
	get_tree().quit()


## Hướng đứng khô ráo và không bị che khi nhìn tới mục tiêu.
func _clear_side(target: Vector3, away: float, high: float) -> Vector3:
	var pl := game.planet
	var first := target.cross(Vector3(0.3, 0.8, 0.5)).normalized()
	for i in 24:
		var side := first.rotated(target, i * TAU / 24.0)
		var d := (target * pl.radius + side * away).normalized()
		if pl.shape.liquid_depth(d) > 0.0 or absf(pl.shape.height(d) - pl.shape.height(target)) > 3.0:
			continue
		var ray := PhysicsRayQueryParameters3D.create(d * (pl.floor_radius(d) + 1.7), target * (pl.floor_radius(target) + high), 7)
		var hit := p.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or hit.position.distance_to(target * pl.floor_radius(target)) < high + 3.0:
			return side
	return first


func _find(kind: String) -> Vector3:
	var mesh := Props.create(kind)
	var size := mesh.get_faces().size()
	var best := Vector3.ZERO
	for c in game.planet.ecosystem.get_children():
		if c is MultiMeshInstance3D and c.multimesh.mesh.get_faces().size() == size:
			for i in c.multimesh.instance_count:
				var at: Vector3 = c.position + c.multimesh.get_instance_transform(i).origin
				if best == Vector3.ZERO or at.normalized().dot(game.planet.spawn_dir) > best.normalized().dot(game.planet.spawn_dir):
					best = at
	return best.normalized()


## Đứng lệch khỏi mục tiêu một đoạn `off` rồi nhìn về nó.
func _from(label: String, target: Vector3, off: Vector3, high: float, pitch: float, stand := Vector3.ZERO) -> void:
	var r := game.planet.radius
	var d := (target * r + off).normalized() if stand == Vector3.ZERO else stand
	game.orbit._noon = d
	game.orbit.set_angle_deg(-28.0)
	p.place_at(d, high)
	p.look_toward(target * r, pitch)
	await _shot(label, 0.6)
