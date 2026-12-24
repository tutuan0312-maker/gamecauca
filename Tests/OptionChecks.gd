extends "res://Tests/Checks.gd"
## Trang Cài đặt: từng mục có tác dụng thật, được lưu, về mặc định được, mở được từ cả hai menu.
## godot --headless --fixed-fps 60 --path . res://Tests/OptionChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://settings.cfg")
	_check("bài kiểm tra dùng kho lưu riêng", "/tests/" in Settings.path and "/tests/" in Progress.save_path and "/tests/" in Worlds.save_file(0) and "/tests/" in Worlds.save_file(1) and "/tests/" in Worlds.path)
	Progress.clear()
	_check("chỗ lưu cũ được giữ nguyên dù game đổi tên", OS.get_user_data_dir().replace("\\", "/").ends_with("Godot/app_userdata/TINY WORLDS"))
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	menu.get_node("%OptionsButton").pressed.emit()
	await _wait(0.1)
	var page: Options = menu.get_node("%Options")
	_check("nút Cài đặt mở trang", page.is_visible_in_tree() and page.back.has_focus())
	var view := get_viewport()
	var air: Environment = game.sky.environment
	_press(page, "Thấp")
	await _wait(0.1)
	_check("mức Thấp: giảm độ nét, tắt khử răng cưa, quầng sáng, bóng khe", is_equal_approx(view.scaling_3d_scale, 0.65) and view.msaa_3d == Viewport.MSAA_DISABLED and not air.glow_enabled and not air.ssao_enabled)
	_press(page, "Rất cao")
	await _wait(0.1)
	_check("mức Rất cao: nét hết cỡ, bật đủ", view.scaling_3d_scale == 1.0 and view.msaa_3d == Viewport.MSAA_4X and air.glow_enabled and air.ssao_enabled)
	var shade := page.find_child("shadows", true, false)
	(shade.get_child(1) as Button).pressed.emit()
	await _wait(0.1)
	_check("tắt bóng đổ: mặt trời và đèn pin hết đổ bóng, mức thành tự chỉnh", not game.orbit.sun.light.shadow_enabled and Settings.preset() == "" and not _lit(page, "Rất cao"))
	_slide(page, "bright", 1.3)
	_slide(page, "vivid", 0.5)
	_check("độ sáng và độ rực màu", is_equal_approx(air.adjustment_brightness, 1.3) and is_equal_approx(air.adjustment_saturation, 0.56))
	_slide(page, "sensitivity", 5.0)
	_check("độ nhạy chuột", is_equal_approx(p.mouse_sensitivity, 0.005))
	_slide(page, "master", 0.0)
	_check("tắt âm lượng tổng thì im hẳn", AudioServer.is_bus_mute(0))
	_slide(page, "master", 0.5)
	_check("bật lại nửa chừng thì nhỏ đi", not AudioServer.is_bus_mute(0) and AudioServer.get_bus_volume_db(0) < -6.0)
	_press(page, "60")
	_check("giới hạn khung hình", Engine.max_fps == 60)
	await _tap(KEY_ESCAPE)
	_check("Esc về lại menu tạm dừng", menu.visible and menu.get_node("%List").visible)
	Settings.bright = 1.0
	Settings.fps = 0
	Settings.master = 1.0
	Settings.load_file()
	_check("đã lưu", is_equal_approx(Settings.bright, 1.3) and Settings.fps == 60 and is_equal_approx(Settings.master, 0.5) and Settings.shadows == 0)
	menu._show_page(page)
	(page.find_child("Reset", true, false) as Button).pressed.emit()
	await _wait(0.1)
	_check("về mặc định", Settings.preset() == "Cao" and Settings.bright == 1.0 and Engine.max_fps == 0 and AudioServer.get_bus_volume_db(0) == 0.0 and game.orbit.sun.light.shadow_enabled and _lit(page, "Cao"))
	menu._set_paused(false)
	game.free()
	var title: Node = load("res://UI/Title.tscn").instantiate()
	add_child(title)
	await _wait(0.3)
	title.find_child("Options", true, false).pressed.emit()
	await _wait(0.2)
	var other: Options = title.find_children("*", "Options", true, false)[0]
	_check("màn hình chính cũng mở được trang này", other.is_visible_in_tree() and not title._panel.visible)
	other.back.pressed.emit()
	await _wait(0.2)
	_check("quay lại màn hình chính", title._panel.visible and title.find_children("*", "Options", true, false).is_empty())
	_check("tên game mới", UiKit.game_name() == "FISHING ANGLER")
	_check("không đụng tuỳ chọn thật", FileAccess.get_file_as_string("user://settings.cfg") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	get_tree().quit(failed)


func _button(page: Node, text: String) -> Button:
	for b: Button in page.find_children("*", "Button", true, false):
		if b.text == text:
			return b
	return null


func _press(page: Node, text: String) -> void:
	_button(page, text).pressed.emit()


func _lit(page: Node, text: String) -> bool:
	return _button(page, text).button_pressed


func _slide(page: Node, id: String, to: float) -> void:
	(page.find_child(id, true, false) as HSlider).value = to


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _wait(0.1)
