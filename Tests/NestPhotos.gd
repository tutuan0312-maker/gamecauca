extends "res://Tests/Photos.gd"
## Chụp ổ nhện: godot --path . --resolution 1280x720 res://Tests/NestPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.vitals.god = true
	game.hud._help_time = 0.0
	game.enter(Planet.create("bun"))
	var p := game.player
	var nest := game.nest
	game.calm_beasts = false
	p.place_at(game.planet.spawn_dir, 0.5)
	await get_tree().create_timer(1.0).timeout
	while nest._looking:
		await get_tree().process_frame
	var up := nest.at.normalized()
	game.orbit.set_local_time(up, 20.0)
	var side := nest._nest.basis.x
	p.put(nest.at + side * 15.0 + up)
	p.look_toward(nest.at, 0.05)
	await _shot("nest_0", 1.2)
	p.put(nest.bags[0].at + up * 0.4 + (nest.at - nest.bags[0].at).normalized() * -1.6)
	p.look_toward(nest.at, 0.12)
	await _shot("nest_1", 0.8)
	nest.state = SpiderNest.State.LISTEN
	nest._timer = 1.0
	await _shot("nest_2", 0.5)
	nest._catch()
	await _shot("nest_3", 0.5)
	nest.stuck = 0
	for bag in nest.bags:
		bag.left = 0
		bag.node.visible = false
	nest._befriend()
	p.put(nest.at + side * 6.5 + nest._nest.basis.z * 1.5 + up * 0.5)
	p.look_toward(nest.at, -0.05)
	await _shot("nest_4", 3.6)
	print("ổ nhện: ", Engine.get_frames_per_second(), " hình/giây")
	game.quit_game()
