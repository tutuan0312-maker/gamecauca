extends "res://Tests/Photos.gd"
## Chụp ranh giới hệ sao (các trang menu ở MenuPhotos):
## godot --path . --resolution 1920x1080 res://Tests/ScreenPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Progress.save_path = "user://test_screen.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	game.hud._help_time = 0.0
	await get_tree().create_timer(0.8).timeout
	game.get_node("PauseMenu").queue_free()
	var p := game.player
	var out := Vector3(0.3, 0.8, 0.2).normalized()
	p.place_at(Vector3.UP, 2000.0)
	p.global_position = game.orbit.sun_position + out * (SolarSystem.EDGE - 150.0)
	p.mode = Player.Mode.FLY
	p.free = true
	p._look = Basis.looking_at(out, Vector3.RIGHT)
	await _shot("m_ranh_gioi", 2.5)
	DirAccess.remove_absolute("user://test_screen.json")
	get_tree().quit()
