extends "res://Tests/Photos.gd"
## Chụp lúc cưỡi sâu cát và trượt tuyết, kèm số khung hình mỗi giây:
## godot --path . --resolution 1280x720 res://Tests/RidePhotos.tscn -- cat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.vitals.god = true
	game.hud._help_time = 0.0
	for id in OS.get_cmdline_user_args():
		game.enter(Planet.create(id))
		game.orbit.set_angle_deg(20.0)
		var p := game.player
		p.place_at(game.planet.spawn_dir, 0.5)
		await get_tree().create_timer(2.0).timeout
		while game.ride._looking:
			await get_tree().process_frame
		var at := game.ride.at
		game.orbit.set_local_time(at.normalized(), 25.0)
		p.put(at + at.normalized() * 0.3 + p._forward * -2.4)
		p.look_toward(at)
		print("đường ", game.ride._road.size(), " điểm")
		await _shot("ride_%s_0" % id, 1.0)
		var calm := Engine.get_frames_per_second()
		game.ride.call_beast()
		await _shot("ride_%s_1" % id, 3.0)
		p.fishing._end_duel(true) if p.fishing.duel > 0.0 else game.ride.test_run()
		await _shot("ride_%s_2" % id, 2.5)
		game.ride.key = 4
		game.ride.key_age = 0.4
		await _shot("ride_%s_3" % id, 0.2)
		game.ride.key = 0
		game.ride._slide = 6.0
		await _shot("ride_%s_4" % id, 1.5)
		await get_tree().create_timer(2.0).timeout
		print("ride ", id, ": ", Engine.get_frames_per_second(), " hình/giây, lúc đứng yên ", calm)
		game.ride.stop()
	game.quit_game()
