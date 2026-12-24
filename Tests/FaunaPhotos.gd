extends "res://Tests/Photos.gd"
## Chụp các loài thú: godot --path . --resolution 1920x1080 res://Tests/FaunaPhotos.tscn -- goc cat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	var p := game.player
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await get_tree().process_frame
		var fauna := game.planet.fauna
		for kind: String in Fauna.KINDS:
			var info: Dictionary = Fauna.KINDS[kind]
			if info.planet != id:
				continue
			var list := fauna.animals.filter(func(a: Node3D) -> bool: return a is Animal and a.kind == kind)
			var one: Animal = list[0]
			game.orbit.set_local_time(one.dir, -45.0)
			p.set_physics_process(true)
			var hunter := one as Hunter
			if hunter and id == "nuoc":
				var pad := game.planet.shape.nearest_pad(one.dir, 3.0)
				for i in 60:
					one.dir = fauna.beside(pad.dir, i * 0.4, 9.0)
					if one.allowed(one.dir):
						break
				one.home = one.dir
				p.place_at(pad.dir, 0.2)
			elif hunter:
				p.place_at(fauna.beside(one.dir, 0.9, 6.5 if info.reach < 9.0 else 9.0), 0.2)
			else:
				p.place_at(fauna.beside(one.herd.at, 0.9, 7.0 if kind != "butterfly" else 4.0), 0.2)
			p.look_toward(one.dir * game.planet.radius, -0.10)
			await get_tree().create_timer(0.6).timeout
			p.look_toward(one.global_position, -0.10)
			if hunter:
				game.calm_beasts = false
				fauna.grace = 0.0
				var left := 6.0
				while hunter.mood != Hunter.Mood.AIM and left > 0.0:
					left -= get_process_delta_time()
					await get_tree().process_frame
				p.look_toward(one.global_position, -0.10)
				await get_tree().create_timer(1.35).timeout
			await _shot("t_%s" % kind, 0.05)
			game.calm_beasts = true
			game.events.fx._title_time = 0.0
		if id == "nuoc":
			var whale: Whale = fauna.animals.filter(func(a: Node3D) -> bool: return a is Whale)[0]
			for shot in 2:
				whale._t = Whale.TURN * (3 + shot) + (0.0 if shot == 1 else 6.2)
				whale._depth = -0.6
				var d := whale._path((whale._t + (2.2 if shot == 1 else 0.8)) / Whale.LAP * TAU, -24.0)
				p.place_at(d, 5.0)
				p.set_physics_process(false)
				game.orbit.set_local_time(d, -45.0)
				p.look_toward(whale._path((whale._t + 1.0) / Whale.LAP * TAU) * game.planet.radius, -0.12)
				await _shot("t_whale_%d" % (shot + 1), 1.75 if shot == 1 else 0.8)
	get_tree().quit()
