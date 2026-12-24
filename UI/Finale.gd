class_name Finale
extends CanvasLayer
## Ba khoảnh khắc lớn của game:
## đủ bảy huy hiệu -> phim búng tay, màn hình chiến thắng, rồi hành tinh thứ Tám hiện ra;
## câu được Cá Cuối Cùng -> lời kết.

const STORY := [
	"Ngày xưa hệ sao này chỉ là một vốc bụi, và một con cá.",
	"Nó bơi vòng quanh, mỗi vòng rơi lại một hạt sáng. Bảy hạt lớn lên thành bảy thế giới.",
	"Rồi nó mệt, và đi tìm một cái hồ đủ yên để ngủ.",
	"Bạn đã đi hết những nơi nó từng bơi qua. Nó thức dậy chỉ để chào bạn một lần.",
]

var kind := ""            ## "win", "end", hoặc trống khi không hiện
var _game: SolarSystem
var _pending := ""
var _knew := false        ## đã biết có hành tinh thứ Tám
var _root := Control.new()
var _first: Button


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 6
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	_knew = Progress.eighth_open()
	game.player.fishing.caught.connect(func(fish: Dictionary, _size: float, _result: Dictionary) -> void:
		if fish.id == FishCatalog.LAST.id:
			_pending = "end")
	Progress.changed.connect(_check)
	_check()


func _check() -> void:
	if not Progress.won and Progress.badges.size() >= FishCatalog.PLANETS.size() and _pending == "":
		_pending = "win"
	if Progress.eighth_open() and not _knew:
		_knew = true
		# Giờ này không trôi khi game dừng, nên lời báo hiện ra sau phim và màn hình chiến thắng.
		get_tree().create_timer(6.0, false).timeout.connect(func() -> void:
			Sound.play("eighth")
			_game.events.fx.say("MỘT ĐỐM SÁNG Ở RÌA HỆ SAO", "Hành tinh thứ Tám, Hush, vừa hiện ra. Lên tàu và chọn số 8", 10.0))


func _process(_delta: float) -> void:
	if _pending == "" or kind != "" or get_tree().paused:
		return
	var p := _game.player
	if p.fishing.busy() or p.piloting or p.carried or _game.vitals.dead or _game.planet.secret.active or _game.planet.zone.showing():
		return
	if Film.on:
		_show(_pending)
	else:
		open(_pending)


## Phim trước, bảng thành tích sau. Người chơi có thể để dành cú búng tay cho lúc khác.
func _show(what: String) -> void:
	kind = what
	_pending = ""
	if what == "end":
		await _game.show_film(Homecoming.new())
		open("end")
		return
	Progress.won = true
	Progress.save_game()
	var film: Snap = await _game.show_film(Snap.new())
	if film.snapped:
		open("win")
	else:
		kind = ""
		_game.player.say("Găng bảy huy hiệu nằm trong menu tạm dừng, muốn búng lúc nào cũng được")


## Đeo găng và búng tay lại từ menu tạm dừng.
func snap() -> void:
	if kind == "":
		_show("win")


func open(what: String) -> void:
	kind = what
	_pending = ""
	if what == "win":
		Progress.won = true
		Progress.save_game()
	for c in _root.get_children():
		c.queue_free()
	_root.modulate.a = 0.0
	_build_back(what)
	if what == "win":
		_build_win()
	else:
		_build_end()
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.8)
	_first.grab_focus()


func close() -> void:
	if kind == "win" and Film.on:
		_game.player.say("Hố đen nhả bạn về đúng chỗ cũ. Hệ sao vẫn còn chuyện chưa kể")
	kind = ""
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Khi đang hiện thì Esc là chơi tiếp, các phím mở menu khác không có tác dụng.
func _input(event: InputEvent) -> void:
	if kind == "" or event is not InputEventKey:
		return
	if event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
		return
	for action: String in ["bag", "journal", "admin", "interact"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- dựng màn hình

func _build_back(what: String) -> void:
	var back := TextureRect.new()
	var tones := Gradient.new()
	tones.colors = PackedColorArray([Color("1b2f63f0"), Color("0a1230f5"), Color("04060ffa")] if what == "win" else [Color("3b2f7af4"), Color("141441f8"), Color("05061afd")])
	tones.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var fill := GradientTexture2D.new()
	fill.gradient = tones
	fill.fill = GradientTexture2D.FILL_RADIAL
	fill.fill_from = Vector2(0.5, 0.32)
	fill.fill_to = Vector2(0.5, 1.15)
	back.texture = fill
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(back)
	# Giấy màu rơi khi thắng; đốm sao bay lên ở lời kết.
	var bits := CPUParticles2D.new()
	bits.amount = 130 if what == "win" else 90
	bits.lifetime = 7.0 if what == "win" else 9.0
	bits.preprocess = bits.lifetime
	bits.position = Vector2(800, -30 if what == "win" else 930)
	bits.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	bits.emission_rect_extents = Vector2(960, 10)
	bits.direction = Vector2.DOWN if what == "win" else Vector2.UP
	bits.spread = 25.0
	bits.gravity = Vector2.ZERO
	bits.initial_velocity_min = 90.0
	bits.initial_velocity_max = 170.0
	bits.angular_velocity_min = -220.0
	bits.angular_velocity_max = 220.0
	bits.scale_amount_min = 4.0 if what == "win" else 1.5
	bits.scale_amount_max = 9.0 if what == "win" else 4.5
	var colors := Gradient.new()
	colors.colors = PackedColorArray(FishCatalog.PLANETS.map(func(p: Dictionary) -> Color: return Color(p.color)) if what == "win" else [Color.WHITE, Color("c8b4ff"), Color("8fe6ff")])
	colors.offsets = PackedFloat32Array(range(colors.colors.size()).map(func(i: int) -> float: return i / float(colors.colors.size() - 1)))
	bits.color_initial_ramp = colors
	_root.add_child(bits)


func _column(gap: int) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", gap)
	center.add_child(box)
	return box


func _build_win() -> void:
	var box := _column(20)
	box.add_child(UiKit.label("BẢY HUY HIỆU ĐÃ VỀ TAY", 54, UiKit.GOLD, true))
	box.add_child(UiKit.label("Bạn đã câu đủ mọi loài cá của cả bảy hành tinh.", 20, UiKit.SOFT, true))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	box.add_child(row)
	for i in FishCatalog.PLANETS.size():
		var p := FishCatalog.PLANETS[i]
		var item := VBoxContainer.new()
		item.custom_minimum_size.x = 150
		var medal := UiKit.picture(Icons.medal(p.id, true), 124)
		medal.pivot_offset = Vector2(75, 62)
		medal.scale = Vector2.ZERO
		item.add_child(medal)
		item.add_child(UiKit.label(p.badge, 16, Color.WHITE, true))
		item.add_child(UiKit.label(p.name, 14, UiKit.SOFT, true))
		row.add_child(item)
		create_tween().tween_property(medal, "scale", Vector2.ONE, 0.55).set_delay(0.5 + i * 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	box.add_child(_stats())
	box.add_child(UiKit.label("Ở rìa hệ sao vừa hiện ra Hush, hành tinh thứ Tám. Lastlight đang ngủ ở đó.", 20, Color("d9c8ff"), true))
	var left := Secret.INFO.size() - Progress.secrets_done()
	if left > 0:
		box.add_child(UiKit.label("Thích khám phá thêm thì vẫn còn %d bí mật trên những tấm bia đá cổ." % left, 16, UiKit.SOFT, true))
	_buttons(box)


func _build_end() -> void:
	var box := _column(22)
	var fish := _show_fish()
	box.add_child(fish)
	box.add_child(UiKit.label("LASTLIGHT", 50, Color("d9c8ff"), true))
	for i in STORY.size():
		var l := UiKit.label(STORY[i], 20, Color(0.9, 0.93, 1.0), true)
		l.modulate.a = 0.0
		box.add_child(l)
		create_tween().tween_property(l, "modulate:a", 1.0, 1.4).set_delay(1.2 + i * 2.2)
	box.add_child(UiKit.label("Bạn thả nó về hồ và giữ lại Ngọc Thế Giới cùng Vương miện Biển Sao.", 17, UiKit.GOLD, true))
	box.add_child(_stats())
	_buttons(box)


## Con cá xoay chậm trong khung hình nhỏ.
func _show_fish() -> Control:
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = Vector2(620, 250)
	holder.stretch = true
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var fish := FishModel.create(FishCatalog.LAST)
	fish.rotation = Vector3(0.15, 1.2, 0)
	view.add_child(fish)
	fish.ready.connect(func() -> void:
		var turn := fish.create_tween().set_loops()
		turn.tween_property(fish, "rotation:y", TAU, 14.0).as_relative())
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.05, 2.7)
	cam.fov = 32.0
	view.add_child(cam)
	holder.add_child(view)
	return holder


func _stats() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	var kinds := 0
	for p in FishCatalog.PLANETS:
		kinds += Progress.caught_kinds(p.id)
	for item: Array in [["%d con" % Progress.fish_total(), "cá đã câu"], ["%d / %d" % [kinds, FishCatalog.FISH.size()], "loài"], ["%d" % Progress.gemi, "gemi"],
			["%d / %d" % [Progress.zones.size(), HardZone.INFO.size()], "khu khó"], ["%d / %d" % [Progress.secrets_done(), Secret.INFO.size()], "bí mật"], [Rules.now().name, "chế độ"]]:
		var plate := PanelContainer.new()
		plate.add_theme_stylebox_override("panel", UiKit.card(14))
		var text := VBoxContainer.new()
		text.custom_minimum_size.x = 130
		text.add_child(UiKit.label(item[0], 24, Color.WHITE, true))
		text.add_child(UiKit.label(item[1], 15, UiKit.SOFT, true))
		plate.add_child(text)
		row.add_child(plate)
	return row


func _buttons(box: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	_first = UiKit.button("Chơi tiếp", "play", "Primary", 58)
	_first.custom_minimum_size.x = 260
	_first.pressed.connect(close)
	row.add_child(_first)
	var home := UiKit.button("Màn hình chính", "planet", "Quiet", 58)
	home.custom_minimum_size.x = 260
	home.pressed.connect(func() -> void:
		kind = ""
		_game.back_to_title())
	row.add_child(home)
