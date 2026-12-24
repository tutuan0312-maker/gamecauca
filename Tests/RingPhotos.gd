extends "res://Tests/Photos.gd"
## Chụp vòng chọn của nhẫn, ghế nghỉ và kính râm:
## godot --path . --resolution 1280x720 res://Tests/RingPhotos.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	Progress.items = {health = 3, thermo = 1, cloak = 0}
	var p := game.player
	await _shot("r0_bang_phim", 1.5)
	game.hud._help_time = 0.0
	game.wheel._held = true
	await _shot("r1_vong", 0.6)
	game.wheel.pick = 1
	await _shot("r2_ghe", 0.2)
	game.wheel._close()
	p.chair.toggle()
	await _shot("r3_lay_ghe", 0.35)
	await get_tree().create_timer(1.6).timeout
	var home := p._forward
	for i in 4:
		p._forward = home.rotated(p.up_direction, [0.0, 2.2, 3.4, 4.6][i])
		p._pitch = -0.12
		p.camera_distance = 3.2
		await _shot("r4_ngoi_%d" % i, 0.9)
	p._forward = home
	p._pitch = 0.05
	p.first_person = true
	await _shot("r5_kinh", 1.2)
	p._forward = home.rotated(p.up_direction, 2.0)
	p._pitch = 0.15
	await _shot("r6_kinh", 0.6)
	p.first_person = false
	p._forward = home
	p._pitch = -0.1
	p.camera_distance = 6.0
	p._next_view()
	p._next_view()
	await _shot("r7_truoc_ngoi", 0.6)
	p.chair.leave()
	await get_tree().create_timer(0.8).timeout
	var shots: PhotoCam = game.find_children("*", "PhotoCam", true, false)[0]
	shots.shoot()
	await get_tree().create_timer(1.0).timeout
	await _shot("r8_da_chup", 0.1)
	print("ẢNH: ", shots.last, " ", FileAccess.get_file_as_bytes(shots.last).size())
	DirAccess.copy_absolute(shots.last, "res://Tests/out/r9_anh.jpg")
	game.ship.call_here()
	await _shot("r9b_tau", 3.0)
	get_tree().quit()
