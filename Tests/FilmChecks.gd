extends "res://Tests/Checks.gd"
## Phim: chiếu hết, bỏ qua, trả lại game nguyên vẹn, cú búng tay, cảnh câu được cá.
## Tham số: intro, end, fish. godot --headless --fixed-fps 60 --path . res://Tests/FilmChecks.tscn -- intro


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := OS.get_cmdline_user_args()
	var real := FileAccess.get_file_as_string("user://save.json")
	Progress.save_path = "user://test_film_%s.json" % "_".join(parts)
	Progress.clear()
	Film.on = parts.has("intro")
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	for part in parts:
		await call("_" + part)
	Film.on = false
	DirAccess.remove_absolute(Progress.save_path)
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _film() -> Film:
	for f in game.find_children("*", "", false, false):
		if f is Film and not f.is_queued_for_deletion():
			return f
	return null


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _wait(0.1)


## Chờ tới khi điều gì đó đúng, tối đa `most` giây.
func _till(what: Callable, most: float) -> bool:
	for i in roundi(most * 60.0):
		if what.call():
			return true
		await get_tree().process_frame
	return what.call()


func _back(what: String) -> void:
	_check(what + ": game chạy tiếp, hình 3D và âm thanh trở lại", not get_tree().paused and not get_viewport().disable_3d and not Sound.film and _film() == null)


func _intro() -> void:
	await _wait(0.5)
	var film := _film()
	_check("thế giới mới: phim mở đầu tự chiếu, game dừng", film is Intro and get_tree().paused)
	_check("đã ghi là xem rồi", Progress.intro)
	_check("phim chiếu hết", await _till(func() -> bool: return _film() == null, 40.0))
	var miss := ["launch", "alarm", "hole_big", "whoosh", "impact", "cat_dizzy"].filter(func(id: String) -> bool: return not Sound.heard.has(id))
	_check("có đủ tiếng tàu, còi, hố đen %s" % [miss], miss.is_empty())
	_check("hết phim là cảnh mở mắt", game.clips.on and game.clips.kind == "wake" and game.clips.lids > 0.9)
	await _wait(5.2)
	_back("mở mắt xong")
	_check("mí mắt mở hẳn, hiện lại bảng thông tin", not game.clips.on and game.clips.lids == 0.0 and game.clips.veil == 0.0 and game.hud.visible and p.stun == 0.0)
	var from := p.global_position
	_key(KEY_W, true)
	await _wait(0.8)
	_key(KEY_W, false)
	_check("đi lại được ngay", p.global_position.distance_to(from) > 1.0)
	# Bỏ qua.
	game._open_film()
	await _wait(0.6)
	_tap(KEY_SPACE)
	await _wait(0.2)
	_check("Space bỏ qua phim", _film() == null and game.clips.on)
	await _wait(0.6)
	await _tap(KEY_SPACE)
	await _wait(0.2)
	_check("Space bỏ qua cảnh mở mắt", not game.clips.on)
	_back("bỏ qua")
	var again: SolarSystem = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	var once := Progress.intro
	again.free()
	Progress.save_game()
	Progress.intro = false
	Progress.load_game()
	_check("mở lại thế giới cũ thì không chiếu nữa", once and Progress.intro)


func _end() -> void:
	Film.on = true
	await _wait(0.5)
	Progress.badges.assign(FishCatalog.PLANETS.map(func(d: Dictionary) -> String: return d.id))
	Progress.changed.emit()
	await _wait(0.5)
	var film := _film() as Snap
	_check("đủ bảy huy hiệu: phim búng tay chiếu lên", film != null and get_tree().paused)
	_check("tới lúc chờ thì dừng lại hỏi", await _till(func() -> bool: return film.waiting, 16.0))
	await _wait(2.0)
	_check("chưa bấm thì cứ chờ", film.waiting and "búng tay" in film._ask.text)
	await _tap(KEY_ESCAPE)
	await _wait(0.4)
	_back("Esc để dành")
	_check("để dành: chưa hiện màn hình chiến thắng, đã ghi thắng", game.finale.kind == "" and Progress.won)
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	await _wait(0.2)
	var button: Button = menu.find_child("Glove", true, false)
	_check("menu tạm dừng có nút đeo găng", button != null and button.is_visible_in_tree())
	button.pressed.emit()
	await _wait(0.6)
	film = _film() as Snap
	_check("bấm nút thì chiếu lại", film != null)
	await _tap(KEY_SPACE)
	_check("Space nhảy tới lúc búng", await _till(func() -> bool: return film.waiting, 1.0))
	var homes := film._worlds.map(func(w: Node3D) -> Vector3: return w.position)
	await _tap(KEY_F)
	_check("F: búng tay", film.snapped and not film.waiting)
	await _wait(8.0)
	_check("hố đen chỉ hút con tàu, bảy hành tinh đứng yên", homes == film._worlds.map(func(w: Node3D) -> Vector3: return w.position) and film._ship.scale.x < 0.1)
	_check("chiếu tới hết rồi hiện màn hình chiến thắng", await _till(func() -> bool: return game.finale.kind == "win" and game.finale.visible, 14.0))
	var miss := ["snap", "snap_dry", "hole_big", "riser", "impact", "crowd", "core_note"].filter(func(id: String) -> bool: return not Sound.heard.has(id))
	_check("đủ tiếng của phim kết %s" % [miss], miss.is_empty())
	await _tap(KEY_ESCAPE)
	await _wait(0.4)
	_back("đóng màn hình chiến thắng")
	_check("hành tinh thứ Tám đã hiện ra", PlanetData.open().size() == 8)
	game.finale._pending = "end"
	await _wait(0.4)
	_check("câu được Lastlight: cảnh treo ảnh", _film() is Homecoming)
	await _wait(7.0)
	_check("ảnh con cá cuối nằm trong khung", (_film() as Homecoming)._room.photo.visible)
	await _tap(KEY_SPACE)
	await _wait(0.3)
	_check("bỏ qua thì tới lời kết", game.finale.kind == "end" and game.finale.visible)
	game.finale.close()
	await _wait(0.3)
	_back("đóng lời kết")


func _catch(id: String) -> void:
	p.fishing.cancel()
	await _wait(0.1)
	p.fishing.fish = FishCatalog.fish(id)
	p.fishing._bobber.global_position = p.global_position + p._facing * 7.0
	p.fishing._land()
	await get_tree().process_frame


func _fish() -> void:
	Film.on = true
	await _wait(1.0)
	var c := game.clips
	await _catch("ca_bong")
	_check("loài mới: có phim, ẩn bảng thông tin", c.on and c.kind == "new" and not game.hud.visible)
	await _wait(3.0)
	_check("giơ cá bằng hai tay thì cất cần câu", not p.fishing._rod.visible and p.body.cheer == 1.0)
	await _wait(2.6)
	_check("phim loài mới tự hết", not c.on and game.hud.visible)
	await _catch("ca_bong")
	_check("loài đã có: chỉ lướt máy quay, vẫn thấy bảng thông tin", c.on and c.kind == "again" and game.hud.visible)
	await _wait(1.4)
	_check("hết sau hơn một giây", not c.on)
	for id: String in Clips.STYLES:
		await _catch(id)
		game.finale._pending = ""  # cảnh sau Lastlight đã kiểm ở phần end
		var ok := c.on and c.kind == "legend"
		await _wait(4.0)
		var flying := c.on and p.fishing._trophy.visible and p.fishing._trophy.global_position.distance_to(p.global_position) > 1.0
		await _wait(2.4)
		var held := absf(p.fishing._trophy.scale.x - c._held) < 0.01 and c._held < 2.5
		await _wait(3.0)
		_check("cá mức 4 %s: cảnh riêng chạy hết" % id, ok and flying and held and not c.on and not Sound.film)
	p.fishing.cancel()
	await _wait(0.2)
	await _catch("ca_dieu")
	await _wait(0.6)
	await _tap(KEY_SPACE)
	_check("Space bỏ qua cảnh câu cá", not c.on and game.hud.visible)
	await _catch("ca_mua")
	if c.on:
		await _wait(0.3)
		p.fishing.cancel()
		await _wait(0.2)
	_check("đang chiếu mà cất cá đi thì cũng dừng", not c.on and game.hud.visible)
	# Vừa câu xong bấm phím đi: đi luôn, cất cá và cần.
	for id: String in ["ca_bong", "ca_trang"]:
		await _catch(id)
		await _wait(Fishing.GAP - 0.3)
		var kind := c.kind
		var from := p.global_position
		_key(KEY_S, true)
		await _wait(0.6)
		_check("bấm S khi đang khoe cá (%s): đi luôn, cá và cần đều cất" % kind, p.global_position.distance_to(from) > 1.0 and not p.fishing.busy() and p.fishing._trophy == null and not p.fishing._rod.visible and not c.on)
		_key(KEY_S, false)
		await _wait(0.3)
	# Phím còn giữ dở từ trận giằng co thì chưa tính, phải thả ra rồi bấm lại.
	_key(KEY_S, true)
	await _wait(0.2)
	await _catch("ca_bong")
	var from := p.global_position
	await _wait(0.6)
	_check("còn giữ phím từ trước: vẫn khoe cá", p.global_position.distance_to(from) < 0.5)
	_key(KEY_S, false)
	await _wait(0.1)
	_key(KEY_S, true)
	await _wait(0.6)
	_check("thả ra bấm lại: đi luôn", p.global_position.distance_to(from) > 1.0 and not p.fishing.busy())
	_key(KEY_S, false)
	await _wait(0.2)
	_check("còn điều khiển được", not get_tree().paused and p.stun == 0.0 and game.hud.visible)
