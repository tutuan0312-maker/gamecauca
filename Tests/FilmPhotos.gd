extends "res://Tests/Photos.gd"
## Chụp các đoạn phim theo từng mốc giờ: godot --path . --resolution 1280x720 res://Tests/FilmPhotos.tscn -- intro | snap | home | wake | again | gang | lesson | <id cá>


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Progress.save_path = "user://test_film_photo.json"
	Progress.clear()
	Progress.mode = "cheat"
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	for what in OS.get_cmdline_user_args():
		await get_tree().create_timer(0.8).timeout
		match what:
			"intro": await _film(Intro.new(), [8.5, 11.0, 18.0, 27.0, 28.3, 29.4, 30.3, 31.0, 32.3])
			"home": await _film(Homecoming.new(), [2.5, 5.4, 6.8, 9.5, 13.0, 16.5])
			"snap": await _film(Snap.new(), [13.2, 18.2, 19.0, 19.6, 20.1, 20.6, 21.1, 21.6])
			"lesson": await _lesson()
			_: await _clip(what)
	DirAccess.remove_absolute(Progress.save_path)
	get_tree().quit()


func _film(film: Film, times: Array) -> void:
	if "sky" in film:
		film.set("sky", game.far_planets.values())
	add_child(film)
	var label: String = film.get_script().get_global_name().to_lower()
	for i in times.size():
		while film.t < times[i] and not film.waiting:
			await get_tree().process_frame
		await _snap_shot("p_%s_%02d" % [label, i + 1])
		if film.waiting:
			await get_tree().create_timer(0.6).timeout
			await _snap_shot("p_%s_cho" % label)
			(film as Snap)._snap()
	film.close()


func _lesson() -> void:
	Progress.taught = false
	game.teach()
	var lesson: Lesson = game.get_node("Lesson")
	lesson.set_process(false)
	for i in Lesson.STEPS.size():
		lesson._go(i)
		await get_tree().create_timer(0.3).timeout
		await _snap_shot("p_lesson_%d" % i)
	lesson.queue_free()


func _clip(what: String) -> void:
	var p: Player = game.player
	Film.on = true
	if what == "wake":
		game.clips.wake()
	else:
		var fish := FishCatalog.fish("ca_bong" if what in ["again", "gang"] else what)
		if game.planet.planet_id != fish.planet:
			await game.jump_to(fish.planet)
			await get_tree().create_timer(0.5).timeout
		game.orbit.set_local_time(game.planet.spawn_dir, 20.0)
		if fish.get("zone", "") == "pool":
			var d := game.planet.shape.pool
			var side := d.cross(game.planet.spawn_dir).cross(d).normalized()
			var shore := (d + side * (TerrainShape.POOL + 3.0) / game.planet.radius).normalized()
			p.put(shore * (game.planet.floor_radius(shore) + 0.3))
			p.look_toward(d * game.planet.radius)
		else:
			var spot := game.planet.fishing_spot(p.global_position)
			p.put(spot.at.normalized() * (spot.at.length() + 0.5))
			for i in 24:
				var way := p.up_direction.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(p.up_direction, TAU * i / 24.0)
				if game.planet.can_fish(p.global_position + way * 11.0, spot.get("zone", "")):
					p.look_toward(p.global_position + way * 11.0)
					break
		await get_tree().create_timer(1.0).timeout
		var f := p.fishing
		f._begin()
		f.power = 0.55
		f._throw()
		await get_tree().create_timer(1.8).timeout
		f.fish = fish if what != "gang" else FishCatalog.GLOVE
		if what == "again":
			Progress.catches[fish.id] = {count = 1, best = 1.0}
		f._land()
	var clip := game.clips
	var times: Array = {"wake": [0.9, 1.6, 2.4, 3.2, 3.8, 4.5], "again": [0.3, 1.0], "new": [0.3, 1.0, 1.7, 2.3, 3.2, 4.8], "legend": [1.0, 1.9, 2.5, 3.2, 4.2, 5.2, 6.2, 7.5]}[clip.kind]
	for i in times.size():
		while clip.on and clip.t < times[i]:
			await get_tree().process_frame
		await _snap_shot("p_%s_%02d" % [what, i + 1])
	clip.stop()
	Film.on = false
	p.fishing.cancel()


func _snap_shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://Tests/out/%s.jpg" % label, 0.9)
