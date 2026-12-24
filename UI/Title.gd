extends Node3D
## Màn hình mở đầu: chọn toàn màn hình / cửa sổ, chơi tiếp, tạo hoặc chọn thế giới.

const GAME := "res://SolarSystem/SolarSystem.tscn"

var _far: Array[FarPlanet] = []
var _camera := Camera3D.new()
var _box := VBoxContainer.new()
var _panel := PanelContainer.new()
var _loading := UiKit.label("", 24, Color.WHITE, true)
var _full: Button
var _window: Button
var _starting := false
var _mode := "normal"
var _hello: Tween              ## màn hình chào đang chạy
static var _greeted := false   ## màn hình chào chỉ hiện một lần mỗi khi mở game


func _ready() -> void:
	get_tree().auto_accept_quit = true
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DisplayServer.get_name() != "headless" and Settings.fullscreen:
		Settings.set_fullscreen(true)
	Worlds.open(Settings.world)
	Sound.music("menu", 4.0)
	_build_space()
	_build_menu()
	show_main()
	if not _greeted and not Progress.testing:
		greet()
	_greeted = true


func _build_space() -> void:
	RenderingServer.global_shader_parameter_set("cloud_noise", CloudShell.noise_texture())
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("04060f")
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.5
	env.glow_intensity = 0.7
	env.glow_hdr_threshold = 1.1
	var world := WorldEnvironment.new()
	world.environment = env
	Settings.dress_air(env)
	Settings.changed.connect(Settings.dress_air.bind(env))
	add_child(world)
	var stars := MultiMeshInstance3D.new()
	stars.set_script(preload("res://SolarSystem/Stars.gd"))
	add_child(stars)
	stars.set_brightness(1.0)
	_camera.fov = 50.0
	_camera.far = 20000.0
	add_child(_camera)
	# Hành tinh gốc ở gần, sáu hành tinh kia lùi dần ra sau.
	var spots := {"goc": Vector3(250, -60, -860), "cat": Vector3(1050, 420, -2500), "lua": Vector3(620, 700, -3400), "bun": Vector3(-150, 620, -3300),
		"tau": Vector3(1500, -380, -2700), "nuoc": Vector3(-1500, 760, -3700), "bang": Vector3(-900, -820, -3000)}
	for p in PlanetData.ALL:
		var far := FarPlanet.new()
		# Hành tinh ở gần dựng kỹ hơn, mây thưa hơn để thấy núi và biển.
		if p.id == "goc":
			far.setup(p, 64, 0.42)
		else:
			far.setup(p)
		far.position = spots[p.id]
		far.rotation = Vector3(0.3, p.phase, 0.1)
		add_child(far)
		far.set_light(Vector3(-2600, 1700, 1500), 0.0)
		_far.append(far)


func _process(delta: float) -> void:
	for i in _far.size():
		_far[i].rotate_object_local(Vector3.UP, delta * (0.035 + i * 0.004))
	var t := Time.get_ticks_msec() * 0.0001
	_camera.rotation = Vector3(sin(t * 1.3) * 0.012, sin(t) * 0.02, 0)


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_panel.add_theme_stylebox_override("panel", UiKit.panel(0.80, 18, 34))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	_panel.offset_left = 90
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.custom_minimum_size.x = 470
	layer.add_child(_panel)
	_box.add_theme_constant_override("separation", 13)
	_panel.add_child(_box)
	var mark := UiKit.picture(Icons.maker(), 64)
	mark.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	mark.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	mark.grow_vertical = Control.GROW_DIRECTION_BEGIN
	mark.offset_right = -26
	mark.offset_bottom = -22
	layer.add_child(mark)
	_loading.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_loading.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_loading.hide()
	layer.add_child(_loading)


## Màn hình chào: dấu TT hiện lên trên nền đen rồi mờ đi. Bấm phím hay chuột là qua luôn.
func greet() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var black := ColorRect.new()
	black.color = Color("08080a")
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(black)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.add_child(middle)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	middle.add_child(box)
	var logo := UiKit.picture(Icons.maker(), 240)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(logo)
	box.add_child(UiKit.label("Một trò chơi của TT", 22, Color(0.92, 0.92, 0.94), true))
	box.modulate.a = 0.0
	var show := create_tween()
	show.tween_property(box, "modulate:a", 1.0, 0.6)
	show.tween_interval(1.3)
	show.tween_property(box, "modulate:a", 0.0, 0.4)
	show.tween_property(black, "color:a", 0.0, 0.6)
	show.tween_callback(layer.queue_free)
	black.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			show.set_speed_scale(8.0))
	_hello = show


func _input(event: InputEvent) -> void:
	if _hello and _hello.is_running() and event is InputEventKey and event.pressed:
		_hello.set_speed_scale(8.0)
		get_viewport().set_input_as_handled()


func _clear(title: String, note: String) -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	if title == UiKit.game_name():
		var logo := UiKit.picture(preload("res://UI/logo.svg"), 168)
		logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_box.add_child(logo)
	_box.add_child(UiKit.label(title, 40 if title == UiKit.game_name() else 28, Color.WHITE, true))
	var small := UiKit.label(note, 16, UiKit.SOFT, true)
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(small)


func _button(text: String, action: Callable, icon: String, kind := "", tall := 50) -> Button:
	var b := UiKit.button(text, icon, kind, tall)
	b.add_theme_font_size_override("font_size", 21 if kind == "Primary" else 18)
	b.pressed.connect(action)
	_box.add_child(b)
	return b


func show_main() -> void:
	var w := Worlds.find(Settings.world)
	_clear(UiKit.game_name(), "%s\n%s" % [w.name, Worlds.summary(int(w.id))])
	var play := _button("Chơi", play_world.bind(int(w.id)), "play", "Primary", 64)
	play.name = "Play"
	_button("Tạo thế giới mới", show_new, "plus").name = "New"
	_button("Đổi hoặc xoá thế giới", show_list, "list").name = "Pick"

	_box.add_child(UiKit.label("Màn hình", 16, UiKit.SOFT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_box.add_child(row)
	var group := ButtonGroup.new()
	_full = _choice(row, "Toàn màn hình", group, true)
	_full.icon = Icons.line("full")
	_window = _choice(row, "Cửa sổ", group, false)
	_window.icon = Icons.line("window")
	_mark_screen()

	_button("Cài đặt", show_options, "gear").name = "Options"
	var more := HBoxContainer.new()
	more.add_theme_constant_override("separation", 10)
	_box.add_child(more)
	for one: Array in [["Phim mở đầu", "play", show_intro], ["Ghi công", "book", show_credits]]:
		var b := UiKit.button(one[0], one[1], "Quiet")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(one[2])
		more.add_child(b)
	_button("Thoát", get_tree().quit, "exit", "Quiet")
	play.grab_focus()


## Xem lại phim mở đầu ngay ở đây.
func show_intro() -> void:
	_panel.hide()
	var film := Intro.new()
	await Film.show_on(self, film).over
	_panel.show()
	Sound.music("menu")


## Trang Cài đặt rộng hơn khung menu nên có tấm riêng ở giữa màn hình.
func show_options() -> void:
	_panel.hide()
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.get_parent().add_child(middle)
	var sheet := PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", UiKit.panel(0.92, 20, 30))
	middle.add_child(sheet)
	var page := Options.new()
	sheet.add_child(page)
	page.back.grab_focus()
	page.closed.connect(func() -> void:
		middle.queue_free()
		_panel.show()
		show_main())


func show_credits() -> void:
	_clear("GHI CÔNG", "Cảm ơn những người đã chia sẻ nhạc và tiếng động miễn phí.")
	_box.add_child(Credits.page())
	_button("Quay lại", show_main, "back", "Quiet").grab_focus()


func _choice(row: HBoxContainer, text: String, group: ButtonGroup, full: bool) -> Button:
	return _toggle(row, text, group, Settings.set_fullscreen.bind(full))


func _toggle(row: HBoxContainer, text: String, group: ButtonGroup, action: Callable) -> Button:
	var b := UiKit.button(text, "", "Chosen")
	b.toggle_mode = true
	b.button_group = group
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	row.add_child(b)
	return b


func _mark_screen() -> void:
	(_full if Settings.fullscreen else _window).set_pressed_no_signal(true)
	Settings.screen_changed.connect(func() -> void:
		if is_instance_valid(_full):
			_full.set_pressed_no_signal(Settings.fullscreen)
			_window.set_pressed_no_signal(not Settings.fullscreen), CONNECT_ONE_SHOT | CONNECT_DEFERRED)


func show_new() -> void:
	_clear("THẾ GIỚI MỚI", "Núi, sông, biển của các hành tinh sẽ được tạo ngẫu nhiên. Vị trí hành tinh trong hệ sao giữ nguyên. Lượt chơi cũ vẫn còn.")
	var edit := LineEdit.new()
	edit.name = "NameEdit"
	edit.text = "Thế giới %d" % (Worlds.all().size() + 1)
	edit.max_length = 24
	edit.custom_minimum_size.y = 46
	edit.add_theme_font_size_override("font_size", 18)
	_box.add_child(edit)
	_box.add_child(UiKit.label("Chế độ chơi", 16, UiKit.SOFT))
	var row := HBoxContainer.new()
	row.name = "Modes"
	row.add_theme_constant_override("separation", 8)
	_box.add_child(row)
	var note := UiKit.label("", 15, UiKit.SOFT, true)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.y = 44
	var keep := CheckButton.new()
	keep.text = "Gục vẫn giữ đồ"
	keep.button_pressed = true
	_mode = "normal"
	var pick := func(id: String) -> void:
		_mode = id
		note.text = Rules.MODES[id].note
		keep.visible = id == "normal"
	var group := ButtonGroup.new()
	for id: String in Rules.MODES:
		var b := _toggle(row, Rules.MODES[id].name, group, pick.bind(id))
		b.name = id
		b.size_flags_stretch_ratio = Rules.MODES[id].name.length() + 5.0  # chữ dài thì nút rộng hơn
		b.set_pressed_no_signal(id == _mode)
	pick.call(_mode)
	_box.add_child(note)
	_box.add_child(keep)
	var make := func() -> void: play_world(int(Worlds.create(edit.text, _mode, keep.button_pressed).id))
	edit.text_changed.connect(func(_t: String) -> void: Sound.ui("ui_type"))
	edit.text_submitted.connect(func(_t: String) -> void: make.call())
	_button("Tạo và chơi", make, "play", "Primary", 64).name = "Make"
	_button("Quay lại", show_main, "back", "Quiet")
	edit.grab_focus()
	edit.select_all()


func show_list() -> void:
	_clear("CHỌN THẾ GIỚI", "Mỗi thế giới có địa hình, sổ tay và túi ngọc riêng.")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = minf(Worlds.all().size() * 76.0, 380.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	for w: Dictionary in Worlds.all():
		var b := UiKit.button("%s\n%s" % [w.name, Worlds.summary(int(w.id))], "planet", "", 68)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(play_world.bind(int(w.id)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		list.add_child(row)
		row.add_child(b)
		var bin := UiKit.button("", "trash", "Quiet", 68)
		bin.name = "Bin"
		bin.custom_minimum_size.x = 60
		bin.tooltip_text = "Xoá %s" % w.name
		bin.pressed.connect(ask_remove.bind(int(w.id)))
		row.add_child(bin)
	_button("Quay lại", show_main, "back", "Quiet")


func ask_remove(id: int) -> void:
	_clear("XOÁ THẾ GIỚI?", "%s\n%s" % [Worlds.find(id).name, Worlds.summary(id)])
	_box.add_child(UiKit.label("File lưu sẽ nằm trong Thùng rác của máy, lỡ tay thì vẫn lấy lại được.", 16, UiKit.SOFT, true))
	var keep := _button("Giữ lại", show_list, "back", "Primary", 58)
	_button("Xoá thế giới này", func() -> void:
		if Worlds.remove(id):
			if Settings.world == id:
				Settings.world = int(Worlds.all()[0].id)
				Settings.save()
				Worlds.open(Settings.world)
			show_list()
		else:
			_clear("CHƯA XOÁ ĐƯỢC", "File lưu đang bị khoá. Thế giới vẫn còn nguyên.")
			_button("Quay lại", show_list, "back", "Quiet"), "trash", "Quiet").name = "Remove"
	keep.grab_focus()


func play_world(id: int) -> void:
	if _starting:
		return
	_starting = true
	Sound.ui("ui_join")
	Settings.world = id
	Settings.save()
	Worlds.open(id)
	_panel.hide()
	_loading.text = "Đang dựng %s…" % Worlds.find(id).name
	_loading.show()
	# Cho dòng chữ kịp hiện trước khi dựng hành tinh.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(GAME)
