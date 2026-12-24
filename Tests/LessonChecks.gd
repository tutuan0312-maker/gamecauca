extends "res://Tests/Checks.gd"
## Người mới: hướng dẫn từng bước đi theo việc người chơi làm, lần câu đầu luôn được chiếc găng bảy ổ.
## godot --headless --fixed-fps 60 --path . res://Tests/LessonChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.save_path = "user://test_lesson.json"
	Progress.clear()
	Progress.glove = false
	Progress.taught = false
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	var f := p.fishing
	var got: Array = []
	f.caught.connect(func(fish: Dictionary, _size: float, result: Dictionary) -> void: got.append([fish.id, result]))
	await _wait(1.0)
	var lesson: Lesson = game.get_node("Lesson")
	_check("thế giới mới có hướng dẫn, bảng phím không chồng lên", lesson.visible and lesson.step == 0 and game.hud._help.modulate.a < 0.05)
	_key(KEY_W, true)
	await _until(func() -> bool: return lesson.step == 1, 6.0)
	_key(KEY_W, false)
	_check("đi được một đoạn thì sang bước bay", lesson.step == 1)
	_key(KEY_SPACE, true)
	await _wait(0.1)
	_key(KEY_SPACE, false)
	await _wait(0.1)
	_key(KEY_SPACE, true)
	await _until(func() -> bool: return lesson.step == 2, 6.0)
	_key(KEY_SPACE, false)
	_check("bay lên được thì chỉ tới chỗ câu", lesson.step == 2 and "%s" not in lesson._keys.text)
	var island := game.planet.nearest_island(p.global_position)
	p.place_at(island.to_global(Vector3(0, 0, -11.5)), 0.0)
	p.global_position = island.to_global(Vector3(0, 0.6, -11.5))
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(0, 0, -40)))
	p.reset_physics_interpolation()
	await _wait(1.0)
	_check("đứng ở chỗ câu thì chỉ cách quăng", lesson.step == 3)
	_key(KEY_F, true)
	await _wait(0.5)
	_key(KEY_F, false)
	await _until(func() -> bool: return f.state == Fishing.State.WAIT, 6.0)
	await _wait(0.1)
	_check("phao nổi thì chỉ cách chờ", lesson.step == 4)
	var waited := await _until(func() -> bool: return f.state == Fishing.State.REEL, 12.0)
	await _wait(0.1)
	_check("lần đầu chờ không lâu (%.1f giây), rồi chỉ cách giằng co" % waited, waited < 6.5 and lesson.step == 5)
	await _until(func() -> bool: return f.state != Fishing.State.REEL, 14.0)
	_check("bấm trượt hết vẫn kéo lên được chiếc găng", f.state == Fishing.State.SHOW and got.size() == 1 and got[0][0] == "gang_tay" and Progress.glove)
	_check("găng không tính là cá", Progress.catches.is_empty() and Progress.gems.is_empty() and Progress.fish_total() == 0)
	await _wait(0.2)
	_check("thẻ găng hiện, hướng dẫn nhường chỗ", game.fishing_hud._card.visible and not lesson.visible)
	f.cancel()
	await _wait(0.2)
	_check("cất găng thì dặn về bảy huy hiệu", lesson.visible and lesson.step == 6)
	await _until(func() -> bool: return not game.has_node("Lesson"), 20.0)
	_check("dặn xong thì hướng dẫn tự ẩn và nhớ là đã học", not game.has_node("Lesson") and Progress.taught)
	Progress.glove = false
	Progress.taught = false
	Progress.load_game()
	_check("đã lưu", Progress.glove and Progress.taught)
	f._bite()
	_check("lần sau là cá thật", f.fish.id != "gang_tay")
	f.cancel()
	Progress.taught = false
	game.teach()
	await _wait(0.2)
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _wait(0.2)
	_check("Enter bỏ qua hướng dẫn", not game.has_node("Lesson") and Progress.taught)
	# Lượt chơi có từ trước: đã câu được cá thì coi như có găng rồi.
	for old: bool in [true, false]:
		var file := FileAccess.open(Progress.save_path, FileAccess.WRITE)
		file.store_string(JSON.stringify({version = 3, catches = {ca_bong = {count = 2, best = 20.0}} if old else {}}))
		file.close()
		Progress.load_game()
		_check("lượt chơi cũ %s" % ("đã có cá thì có sẵn găng, không học lại" if old else "chưa câu gì thì bắt đầu từ chiếc găng"), Progress.glove == old and Progress.taught == old)
	DirAccess.remove_absolute(Progress.save_path)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
