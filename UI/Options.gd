class_name Options
extends VBoxContainer
## Trang Cài đặt: đồ hoạ, ánh sáng, âm thanh, điều khiển. Dùng chung cho màn hình chính và menu tạm dừng.
## Đổi mục nào thấy ngay mục đó, tự lưu khi rời trang.

signal closed

var back: Button

var _dirty := false
var _syncs: Array[Callable] = []   ## đưa các nút về đúng giá trị đang có


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	add_child(UiKit.label("CÀI ĐẶT", 32, Color.WHITE, true))
	var level := _choice(self, "Mức đồ họa", Settings.PRESETS.keys(), func() -> int: return Settings.PRESETS.keys().find(Settings.preset()),
		func(i: int) -> void: Settings.use_preset(Settings.PRESETS.keys()[i]))
	level.name = "Preset"
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 44)
	add_child(columns)
	var left := _column(columns)
	_head(left, "Hình ảnh")
	_slide(left, "sharp", "Độ nét", 0.5, 1.0)
	_levels(left, "edges", "Khử răng cưa", ["Tắt", "Vừa", "Cao"])
	_levels(left, "shadows", "Bóng đổ", ["Tắt", "Thấp", "Vừa", "Cao"])
	_choice(left, "Khung hình mỗi giây", ["30", "60", "120", "Tối đa"], func() -> int: return [30, 60, 120, 0].find(Settings.fps),
		func(i: int) -> void:
			Settings.fps = [30, 60, 120, 0][i]
			Settings.apply())
	_switch(left, "vsync", "Chống xé hình (khớp với màn hình)")
	_switch(left, "fullscreen", "Toàn màn hình (F11)")
	Settings.screen_changed.connect(_sync)
	_head(left, "Điều khiển")
	_slide(left, "sensitivity", "Độ nhạy chuột", 0.5, 8.0, 0.1)
	_switch(left, "calm", "Giảm rung lắc và chớp sáng")
	_switch(left, "hold_mash", "Giữ Space thay cho bấm liên tục")
	var right := _column(columns)
	_head(right, "Ánh sáng và màu")
	_slide(right, "bright", "Độ sáng", 0.6, 1.6)
	_slide(right, "vivid", "Độ rực màu", 0.0, 1.6)
	_switch(right, "glow", "Quầng sáng quanh đồ phát sáng")
	_switch(right, "depth", "Bóng tối trong khe và góc")
	_head(right, "Âm thanh")
	_slide(right, "master", "Tất cả", 0.0, 1.0)
	_slide(right, "music", "Nhạc", 0.0, 1.0)
	_slide(right, "sfx", "Tiếng động", 0.0, 1.0)
	_slide(right, "air", "Thiên nhiên", 0.0, 1.0)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	add_child(foot)
	var reset := UiKit.button("Về mặc định", "", "Quiet", 48)
	reset.name = "Reset"
	reset.pressed.connect(_reset)
	foot.add_child(reset)
	back = UiKit.back_button()
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func() -> void: closed.emit())
	foot.add_child(back)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_sync()
		else:
			_keep())
	tree_exiting.connect(_keep)
	_sync()


func _keep() -> void:
	if _dirty:
		_dirty = false
		Settings.save()


func _sync() -> void:
	for one in _syncs:
		one.call()


## Trả mọi mục trên trang về như lúc mới cài game, trừ toàn màn hình.
func _reset() -> void:
	var fresh: Node = Settings.get_script().new()
	for part: String in ["screen", "comfort", "audio"]:
		for key: String in Settings.SAVED[part]:
			if key != "fullscreen":
				Settings.set(key, fresh.get(key))
	fresh.free()
	_apply()


func _apply() -> void:
	_dirty = true
	Settings.apply()
	Sound.mix()
	_sync()


func _column(home: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 470
	box.add_theme_constant_override("separation", 9)
	home.add_child(box)
	return box


func _head(home: Control, text: String) -> void:
	home.add_child(UiKit.label(text, 19, UiKit.GOLD))


func _row(home: Control, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	home.add_child(row)
	var name_at := UiKit.label(text, 17)
	name_at.custom_minimum_size.x = 172
	name_at.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(name_at)
	return row


func _slide(home: Control, key: String, text: String, low: float, high: float, step := 0.05) -> void:
	var row := _row(home, text)
	var bar := HSlider.new()
	bar.name = key
	bar.min_value = low
	bar.max_value = high
	bar.step = step
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size = Vector2(180, 24)
	row.add_child(bar)
	var number := UiKit.label("", 16, UiKit.SOFT)
	number.custom_minimum_size.x = 56
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(number)
	var write := func() -> void: number.text = "%.1f" % Settings.get(key) if key == "sensitivity" else "%d%%" % roundi(Settings.get(key) * 100.0)
	_syncs.append(func() -> void:
		bar.set_value_no_signal(Settings.get(key))
		write.call())
	bar.value_changed.connect(func(v: float) -> void:
		Settings.set(key, v)
		_apply())
	# Thả tay ra thì nghe thử một tiếng thuộc đúng nhóm vừa chỉnh.
	var sample: String = {"master": "ui_click", "music": "ui_move", "sfx": "ui_click", "air": "gull"}.get(key, "")
	if sample != "":
		bar.drag_ended.connect(func(_moved: bool) -> void: Sound.ui(sample))


func _switch(home: Control, key: String, text: String) -> CheckButton:
	var b := CheckButton.new()
	b.name = key
	b.text = text
	UiKit.lively(b)
	home.add_child(b)
	_syncs.append(func() -> void: b.set_pressed_no_signal(Settings.get(key)))
	b.toggled.connect(func(on: bool) -> void:
		if key == "fullscreen":
			Settings.set_fullscreen(on)
			return
		Settings.set(key, on)
		_apply())
	return b


func _levels(home: Control, key: String, text: String, names: Array) -> void:
	_choice(home, text, names, func() -> int: return Settings.get(key), func(i: int) -> void:
		Settings.set(key, i)
		Settings.apply()).name = key


## Một hàng nút, chọn đúng một. read trả về nút đang chọn, -1 là không nút nào.
func _choice(home: Control, text: String, names: Array, read: Callable, pick: Callable) -> HBoxContainer:
	var row := _row(home, text)
	var all: Array[Button] = []
	for i in names.size():
		var b := UiKit.button(names[i], "", "Chosen", 38)
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			pick.call(i)
			_dirty = true
			_sync())
		row.add_child(b)
		all.append(b)
	_syncs.append(func() -> void:
		var now: int = read.call()
		for i in all.size():
			all[i].set_pressed_no_signal(i == now))
	return row
