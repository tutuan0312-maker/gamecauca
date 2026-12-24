extends "res://Tests/Checks.gd"
## Âm thanh: tệp nào cũng nạp được, tiếng nào gọi trong mã cũng có thật, âm lượng, nhạc theo nơi, bước chân, tạm dừng.
## Tham số: files, play, places. godot --headless --path . res://Tests/SoundChecks.tscn -- files


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	var parts := OS.get_cmdline_user_args()
	Progress.save_path = "user://test_sound_%s.json" % "_".join(parts)
	Settings.path = "user://test_sound_%s.cfg" % "_".join(parts)
	Progress.clear()
	for part in parts:
		if part != "files" and game == null:
			game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
			add_child(game)
			p = game.player
			await _wait(1.0)
		await call("_" + part)
	DirAccess.remove_absolute(Progress.save_path)
	DirAccess.remove_absolute(Settings.path)
	_see("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	if game:
		game.quit_game(failed)
	else:
		get_tree().quit(failed)


## Như _check, kèm chi tiết khi hỏng.
func _see(what: String, ok: bool, more := "") -> void:
	_check(what + ("" if ok or more == "" else "  [%s]" % more), ok)


func _files() -> void:
	var bad: Array[String] = []
	var want := {}
	for id: String in SoundBank.SFX:
		var info: Dictionary = SoundBank.SFX[id]
		for i in info.n:
			var s := Sound.stream(id, i)
			want[s.resource_path.get_file()] = true
			if s == null or s.get_length() < 0.04 or info.has("loop") != (s.loop_mode == AudioStreamWAV.LOOP_FORWARD):
				bad.append(id)
	_see("%d tệp tiếng động đều nạp được" % want.size(), bad.is_empty(), ", ".join(bad))
	var spare := Array(DirAccess.get_files_at("res://Audio/sfx")).filter(func(f: String) -> bool: return f.ends_with(".wav") and not want.has(f))
	_see("không có tệp thừa", spare.is_empty(), ", ".join(spare))
	bad.clear()
	for id: String in SoundBank.MUSIC:
		var s := Sound.tune(id)
		if s == null or s.get_length() < 10.0:
			bad.append(id)
	_see("%d bài nhạc đều nạp được" % SoundBank.MUSIC.size(), bad.is_empty(), ", ".join(bad))
	# Tìm trong mã: tiếng gọi mà không có, tiếng có mà không ai gọi.
	var code := _code("res://")
	var call := RegEx.create_from_string("Sound\\.(?:play|at|ui|keep)\\(\"([a-z_0-9]+)\"[,)]")
	var missing := {}
	for m in call.search_all(code):
		if not SoundBank.SFX.has(m.get_string(1)):
			missing[m.get_string(1)] = true
	_see("tiếng nào gọi trong mã cũng có thật (%d chỗ gọi)" % call.search_all(code).size(), missing.is_empty(), ", ".join(missing.keys()))
	var idle: Array[String] = []
	for id: String in SoundBank.SFX:
		var built := id.begins_with("step_") or id.ends_with("_warn") or id.ends_with("_hit")
		if not built and not code.contains("\"%s\"" % id):
			idle.append(id)
	_see("tiếng nào cũng có chỗ dùng", idle.is_empty(), ", ".join(idle))


func _code(dir: String) -> String:
	var all := ""
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and d != "Tests":
			all += _code(dir.path_join(d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") and f != "SoundBank.gd":
			all += FileAccess.get_file_as_string(dir.path_join(f))
	return all


func _got(id: String) -> int:
	return int(Sound.heard.get(id, 0))


func _play() -> void:
	# Âm lượng.
	var row := Options.new()
	add_child(row)
	var bar: HSlider = row.find_child("sfx", true, false)
	var bus := AudioServer.get_bus_index("Sfx")
	bar.value = 1.0
	var loud := AudioServer.get_bus_volume_db(bus)
	bar.value = 0.3
	_see("kéo thanh tiếng động thì nhóm đó nhỏ đi", AudioServer.get_bus_volume_db(bus) < loud - 6.0)
	bar.value = 0.0
	_see("kéo về 0 thì tắt hẳn", AudioServer.is_bus_mute(bus))
	bar.value = 0.55
	row.hide()
	Settings.sfx = 0.1
	Settings.load_file()
	_see("âm lượng được lưu lại", is_equal_approx(Settings.sfx, 0.55), str(Settings.sfx))
	row.queue_free()
	# Bước chân, nhảy, đai tên lửa.
	_key(KEY_W, true)
	await _wait(1.5)
	_key(KEY_W, false)
	_see("đi trên cỏ có tiếng bước chân cỏ", _got("step_grass") + _got("step_sand") >= 3, str(Sound.heard))
	p.spawn(game.planet)
	await _wait(1.0)
	_key(KEY_SPACE, true)
	await _wait(0.1)
	_key(KEY_SPACE, false)
	await _wait(1.5)
	_see("nhảy lên và chạm đất đều có tiếng", _got("jump") >= 1 and _got("land") + _got("land_hard") >= 1, "nhảy %d, chạm %d + %d, chế độ %d" % [_got("jump"), _got("land"), _got("land_hard"), p.mode])
	p.place_at(p.up_direction, 25.0)
	_key(KEY_SPACE, true)
	await _wait(0.8)
	_see("đai tên lửa có tiếng bật và tiếng cháy", _got("jet_on") >= 1 and Sound.level("jet_2") > 0.3)
	_key(KEY_SPACE, false)
	p.place_at(p.up_direction, 0.5)
	await _wait(1.2)
	_see("đáp xuống thì tiếng đai tắt dần", Sound.level("jet_1") == 0.0 and Sound.level("jet_2") == 0.0)
	# Trúng đòn, bệnh tật.
	game.vitals.god = false
	game.vitals.hurt(30.0, "thử")
	_see("trúng đòn thì mèo kêu", _got("cat_hurt") >= 1 and _got("hit_big") >= 1)
	Progress.hp = 12.0
	await _wait(2.0)
	_see("máu thấp thì nghe tim đập", _got("heartbeat") >= 2)
	Progress.hp = 100.0
	# Tạm dừng.
	var tone: float = Sound._duck
	get_tree().paused = true
	await _wait(0.6)
	_see("tạm dừng: tiếng trong game dừng, nhạc nhỏ lại", not Sound._world.can_process() and Sound._duck < tone * 0.6, "%.2f" % Sound._duck)
	get_tree().paused = false
	# Nhạc chuyển êm.
	Sound.film = true
	Sound.music("space", 0.5)
	await _wait(0.25)
	_see("đang chuyển nhạc thì hai bài cùng phát", Sound._decks[0].playing and Sound._decks[1].playing)
	await _wait(0.6)
	_see("chuyển xong chỉ còn một bài", Sound._decks[0].playing != Sound._decks[1].playing)
	Sound.film = false
	# Tiếng kéo dài tự tắt khi không ai gọi nữa.
	for i in 30:
		Sound.keep("fire", 1.0, 1.0, p.global_position)
		await get_tree().process_frame
	var on := Sound.level("fire")
	await _wait(0.8)
	_see("tiếng kéo dài tự tắt khi thôi gọi", on > 0.0 and Sound.level("fire") == 0.0)
	for i in 200:
		Sound.at("splash", p.global_position)
		Sound._last.clear()
	_see("gọi dồn dập cũng không quá %d tiếng cùng loại" % Sound.SAME, Sound._round.filter(func(s: Node) -> bool: return s.playing and s.get_meta("id") == "splash").size() <= Sound.SAME)


func _places() -> void:
	var tunes := {}
	for d in PlanetData.ALL:
		await game.jump_to(d.id)
		await _wait(0.4)
		game.orbit.set_local_time(p.global_position.normalized(), 0.0)
		await _wait(0.3)
		var id: String = d.id
		tunes[id] = game.ears.tune()
		_see("%s: nhạc %s, bước chân %s" % [d.name, tunes[id], game.ears.surface()], SoundBank.MUSIC.has(tunes[id]) and SoundBank.SFX.has("step_" + game.ears.surface()))
		var air := 0.0
		for key: String in Sound._loops:
			if key.contains("ngày") or key.contains("đêm"):
				air += Sound._loops[key].want
		_see("%s: có tiếng nền" % d.name, air > 0.4, "%.2f" % air)
		game.planet.zone.inside = true
		_see("%s: khu khó có nhạc riêng" % d.name, SoundBank.MUSIC.has(Soundscape.ZONE_TUNES[id]))
	var kinds := {}
	for t: String in tunes.values():
		kinds[t] = true
	_see("bảy hành tinh bảy bài nhạc", kinds.size() == 7, str(tunes))
	await game.jump_to("goc")
	game.orbit.set_local_time(p.global_position.normalized(), 180.0)
	await _wait(0.6)
	_see("đêm ở Verdant đổi nhạc và có dế kêu", game.ears.tune() == "night" and _got("air_crickets") >= 1, game.ears.tune())
	p.global_position = game.planet.shop.global_position + p.up_direction
	await _wait(0.2)
	_see("gần cửa hàng có nhạc cửa hàng", game.ears.tune() == "shop", game.ears.tune())
	p.place_at(p.up_direction, 500.0)
	await _wait(0.3)
	_see("ngoài không gian có nhạc không gian", game.ears.tune() == "space", game.ears.tune())
