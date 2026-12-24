extends "res://Tests/Checks.gd"
## Đi khắp đảo mây và cầu gỗ: chân không hụt, bước hướng dẫn không nhảy qua lại.
## godot --headless --fixed-fps 60 --path . res://Tests/IsleChecks.tscn

var isle: CloudIsland


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(0.6)
	var all := Vector2i.ZERO
	for act: String in ["move_forward", "move_back", "move_right", "move_left"]:
		p.place_at(game.planet.spawn_dir, 0.3)
		all += await _walk(act, 1.2)
	_check("đi trên đất dốc không hụt chân (%d/%d khung)" % [all.x, all.y], all.x <= 3)
	isle = game.planet.islands[0]
	all = Vector2i.ZERO
	for at: Vector3 in [Vector3(0, 1, 2.5), Vector3(-3, 1, 0), Vector3(3, 1, -2), Vector3(0, 1, -3), Vector3(0, 1, -7)]:
		for act: String in ["move_forward", "move_back", "move_right", "move_left"]:
			if at.z < -6.0 and act in ["move_right", "move_left"]:
				continue
			_place(at)
			all += await _walk(act, 0.5)
	_check("đi khắp đảo mây và cầu gỗ không hụt chân (%d/%d khung)" % [all.x, all.y], all.x <= 5)

	Progress.taught = false
	game.teach()
	var lesson: Lesson = game.get_node("Lesson")
	lesson.step = 2
	_place(Vector3(0, 1, 2.5))
	await _wait(0.5)
	var steps: Array[int] = [lesson.step]
	Input.action_press("move_forward")
	for i in 80:
		await get_tree().physics_frame
		if i == 30:
			await _tap(KEY_SPACE)
		if lesson.step != steps[-1]:
			steps.append(lesson.step)
	Input.action_release("move_forward")
	_check("đi lại và nhảy trên đảo: hướng dẫn giữ nguyên bước quăng câu %s" % [steps], steps == [3])
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _place(at: Vector3) -> void:
	p.put(isle.to_global(at))
	p.look_toward(isle.to_global(at + Vector3(0, 0, -20)))


func _walk(act: String, time: float) -> Vector2i:
	await _wait(0.7)
	Input.action_press(act)
	var off := 0
	var n := 0
	for i in int(time * 60):
		await get_tree().physics_frame
		n += 1
		off += int(not p.is_on_floor())
	Input.action_release(act)
	return Vector2i(off, n)
