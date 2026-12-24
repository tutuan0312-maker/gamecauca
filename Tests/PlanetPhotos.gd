extends "res://Tests/Photos.gd"
## Chụp cả 7 hành tinh: từ vũ trụ và trên mặt đất.
## godot --path . --resolution 1920x1080 res://Tests/PlanetPhotos.tscn


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.get_node("PauseMenu").queue_free()
	get_tree().paused = false
	game.hud._help_time = 0.0
	var p := game.player
	p.set_physics_process(false)
	for d in PlanetData.ALL:
		if OS.get_cmdline_user_args().size() > 0 and not d.id in OS.get_cmdline_user_args():
			continue
		if d.id != game.planet.planet_id:
			game.enter(Planet.create(d.id))
		game.orbit.set_angle_deg(-35.0)
		var up := game.planet.spawn_dir
		p.place_at(up, 520.0)
		p._pitch = -1.15
		await _shot("p_%s_1_vu_tru" % d.id, 0.8)
		p.place_at(up, 0.1)
		p.look_toward(p.global_position + up.cross(Vector3(0.2, 0.5, 0.8)) * 10.0, -0.06)
		await _shot("p_%s_2_mat_dat" % d.id, 0.8)
		p.place_at(up, 24.0)
		p._pitch = -0.28
		await _shot("p_%s_3_tren_cao" % d.id, 0.6)
	get_tree().quit()
