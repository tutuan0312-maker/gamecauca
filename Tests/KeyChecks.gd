extends "res://Tests/Checks.gd"
## Menu chỉ hiện khi bấm Esc, dừng khi mất tiêu điểm, phím Q, chuột trái, tàu tự cất.
## godot --headless --fixed-fps 60 --path . res://Tests/KeyChecks.tscn

var menu: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	menu = game.get_node("PauseMenu")
	await _wait(1.0)
	await _menus()
	await _focus()
	await _marks()
	await _mouse()
	await _tidy()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _playing() -> bool:
	return not menu.visible and not get_tree().paused


func _menus() -> void:
	var pages := {KEY_M: menu.map, KEY_J: menu.get_node("%Journal"), KEY_TAB: menu.get_node("%Bag")}
	for key: Key in pages:
		var page: Control = pages[key]
		for way: String in ["Esc", "Quay lại", "phím tắt"]:
			await _tap(key)
			var shown := menu.visible and page.visible and get_tree().paused
			match way:
				"Esc": await _tap(KEY_ESCAPE)
				"Quay lại": page.back.pressed.emit()
				_: await _tap(key)
			await _wait(0.05)
			_check("%s mở trang, %s là chơi tiếp luôn" % [OS.get_keycode_string(key), way], shown and _playing())
		await _tap(KEY_ESCAPE)
		menu._show_page(page)
		page.back.pressed.emit()
		_check("mở %s từ trong menu thì quay lại menu" % page.name, menu.visible and menu.get_node("%List").visible)
		await _tap(key)
		await _tap(KEY_ESCAPE)
		_check("đang ở menu mà bấm phím tắt thì vẫn về menu", menu.visible and menu.get_node("%List").visible)
		await _tap(KEY_ESCAPE)
	menu.open_page("bag")
	await _tap(KEY_J)
	_check("đang xem túi mà bấm J thì sang sổ tay", menu.get_node("%Journal").visible)
	await _tap(KEY_ESCAPE)
	_check("mở từ vòng G: Esc là chơi tiếp", _playing())


func _focus() -> void:
	menu.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _wait(0.1)
	_check("mất tiêu điểm: game dừng, không hiện menu", get_tree().paused and not menu.visible)
	menu.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await _wait(0.4)
	_check("quay lại cửa sổ: tự chạy tiếp", _playing())
	await _tap(KEY_M)
	menu.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	menu.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await _wait(0.4)
	_check("đang mở bản đồ mà mất tiêu điểm thì giữ nguyên", menu.map.visible and get_tree().paused)
	await _tap(KEY_M)


func _marks() -> void:
	await _tap(KEY_Q)
	var pins: Array = Progress.pins.get("goc", [])
	_check("Q: đánh dấu chỗ đang đứng", pins.size() == 1 and BigMap._dir_of(pins[0]).angle_to(p.global_position.normalized()) < 0.01)
	await _tap(KEY_Q)
	_check("bấm lại cùng chỗ thì không thêm dấu", pins.size() == 1)
	p.fishing.state = Fishing.State.SHOW
	p.place_at(p.global_position.normalized().rotated(p.global_basis.x, 0.1), 0.3)
	await _tap(KEY_Q)
	p.fishing.cancel()
	_check("đang câu thì Q không đánh dấu", pins.size() == 1)


## Chuột trái chỉ để câu, F chỉ để tương tác.
func _mouse() -> void:
	var island := game.planet.nearest_island(p.global_position)
	p.place_at(island.to_global(Vector3(0, 0, -11.5)), 0.0)
	p.global_position = island.to_global(Vector3(0, 0.6, -11.5))
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(0, 0, -40)))
	p.reset_physics_interpolation()
	await _wait(1.0)
	var f := p.fishing
	await _tap(KEY_F)
	_check("F không quăng câu nữa", not f.busy())
	_click(true)
	await _wait(0.4)
	_check("giữ chuột trái: lấy đà", f.state == Fishing.State.CHARGE)
	_click(false)
	await _until(func() -> bool: return f.state == Fishing.State.WAIT, 6.0)
	_check("thả chuột: phao nổi", f.state == Fishing.State.WAIT)
	_click(true)
	_click(false)
	await _wait(0.1)
	_check("bấm lần nữa: thu dây", not f.busy())
	f.fish = FishCatalog.fish("ca_bong")
	f._land()
	await _wait(0.3)
	_click(true)
	_click(false)
	await _wait(0.1)
	_check("vừa bắt xong thì bấm thừa không mất thẻ cá", f.state == Fishing.State.SHOW)
	await _wait(1.0)
	_click(true)
	await _wait(0.05)
	_click(false)
	await _wait(0.1)
	_check("bấm rồi thả ngay: chỉ cất cá", not f.busy())
	f.fish = FishCatalog.fish("ca_bong")
	f._land()
	await _wait(1.3)
	_click(true)
	await _wait(0.5)
	_click(false)
	await _wait(0.1)
	_check("giữ rồi thả: câu tiếp luôn", f.state in [Fishing.State.CAST, Fishing.State.WAIT])
	f.cancel()


func _tidy() -> void:
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(0.8)
	var ship := game.ship
	for far: float in [50.0, 80.0, 220.0]:
		if ship.state == Ship.State.STOWED:
			await _tap(KEY_G)
			await _until(func() -> bool: return ship.state == Ship.State.HOVER, 5.0)
		var at := ship.global_position.normalized()
		p.place_at(at.rotated(at.cross(Vector3.UP).normalized(), far / game.planet.radius), 0.3)
		await _wait(0.05)
		await get_tree().physics_frame
		var now := ship.state
		_check("cách tàu %.0f m: %s" % [p.global_position.distance_to(ship.global_position), Ship.State.keys()[now]], now == {50.0: Ship.State.HOVER, 80.0: Ship.State.SHRINKING, 220.0: Ship.State.STOWED}[far])
		await _wait(1.6)
	_check("tàu nằm trong nhẫn", ship.state == Ship.State.STOWED)
	await _tap(KEY_G)
	await _until(func() -> bool: return ship.state == Ship.State.HOVER, 5.0)
	_check("G gọi lại được", ship.state == Ship.State.HOVER)
