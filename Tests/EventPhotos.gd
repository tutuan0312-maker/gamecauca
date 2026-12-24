extends "res://Tests/PlacePhotos.gd"
## Chụp các sự kiện: godot --path . --resolution 1920x1080 res://Tests/EventPhotos.tscn -- cat bang


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.get_node("PauseMenu").queue_free()
	get_tree().paused = false
	game.hud._help_time = 0.0
	p = game.player
	var ev := game.events
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		for kind: String in EventDirector.KINDS[id]:
			p.first_person = false
			p.place_at(game.planet.spawn_dir, 0.2)
			game.orbit._noon = game.planet.spawn_dir
			game.orbit.set_angle_deg(-32.0)
			await get_tree().create_timer(0.4).timeout
			p._forward = _open_way()
			p._facing = p._forward
			ev.start(kind)
			ev._time = EventDirector.WARN
			await get_tree().process_frame
			ev.level = 1.0
			match kind:
				"tornado", "fire_tornado":
					ev.event.at = ev.event.on_ground((p.global_position + p._forward * 30.0).normalized())
					p.look_toward(ev.event.at, 0.16)
					await _shot("e_%s_1" % kind, 1.5)
				"antlion":
					p.look_toward(p.global_position + p._forward, -0.12)
					await _shot("e_%s_1" % kind, 2.0)
				"avalanche":
					p.look_toward(p.global_position - ev.event._way * 20.0, 0.02)
					await _shot("e_%s_1" % kind, 2.6)
					await _shot("e_%s_2" % kind, 1.4)
					continue
				"eruption":
					p.look_toward(ev.event._crater, 0.12)
					await _shot("e_%s_1" % kind, 5.0)
				"drizzle":
					await _shot("e_%s_1" % kind, 2.0)
					# Tìm chỗ nhìn về phía đối diện mặt trời mà không bị núi che.
					var rng := RandomNumberGenerator.new()
					rng.seed = 4
					var most := 0.0
					var spot := p.global_position.normalized()
					for i in 700:
						var at := TerrainShape.random_dir(rng)
						var high := at.dot(game.orbit.sun_dir)
						if high < 0.35 or high > 0.8 or game.planet.shape.height(at) < 2.0 or game.planet.shape.height(at) > 9.0:
							continue
						var away := -(game.orbit.sun_dir - at * high).normalized()
						var eye := at * (game.planet.floor_radius(at) + 3.0)
						var hit := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + (away + at * 0.12) * 110.0, 7))
						var far := 110.0 if hit.is_empty() else eye.distance_to(hit.position)
						if far > most:
							most = far
							spot = at
					p.place_at(spot, 0.3)
					ev.event.time = WeatherEvent.DRY - 3.0
					await get_tree().create_timer(0.3).timeout
					ev.event.time = WeatherEvent.DRY + 8.0
					p.look_toward(ev.event._bow.global_position + p.up_direction * 60.0, 0.22)
					await _shot("e_cau_vong", 2.0)
					continue
				_:
					await _shot("e_%s_1" % kind, 2.5)
			p.first_person = true
			await _shot("e_%s_2" % kind, 0.8)
		ev.stop()
	get_tree().quit()


## Hướng nhìn thoáng nhất từ chỗ đang đứng.
func _open_way() -> Vector3:
	var up := p.global_position.normalized()
	var best := p._forward
	var far := 0.0
	for i in 24:
		var way := p._forward.rotated(up, i * TAU / 24.0)
		var free := 60.0
		for high: float in [2.0, 5.0]:
			var eye := p.global_position + up * high
			var hit := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + way * 60.0, 7, [p.get_rid()]))
			if hit:
				free = minf(free, eye.distance_to(hit.position))
		if free > far:
			far = free
			best = way
	return best
