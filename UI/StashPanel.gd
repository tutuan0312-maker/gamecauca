class_name StashPanel
extends VBoxContainer
## Bảng rương đồ: bên trái là chín ô mang theo, bên phải là rương. Bấm một ô để chuyển sang bên kia.

signal closed

const WIDE := 470.0
const TALL := 74.0

var back: Button


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh())


func refresh() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	add_child(UiKit.label("RƯƠNG ĐỒ", 30, Color.WHITE, true))
	add_child(UiKit.label("Bấm một ô để chuyển sang bên kia. Đồ trong rương không bao giờ rơi, chứa bao nhiêu cũng được.", 16, UiKit.SOFT, true))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	add_child(columns)
	var slots := Progress.slots()
	var used := slots.filter(func(s: Dictionary) -> bool: return not s.is_empty()).size()
	var left := _column(columns, "TÚI   ·   %d / %d ô" % [used, Progress.SLOTS])
	var bag := GridContainer.new()
	bag.columns = 3
	bag.add_theme_constant_override("h_separation", 10)
	bag.add_theme_constant_override("v_separation", 10)
	bag.custom_minimum_size.y = TALL * 4.0 + 30.0
	left.add_child(bag)
	for i in slots.size():
		var one := slots[i]
		bag.add_child(_slot(one.get("id", ""), one.get("n", 0), 0, _put.bind(i)))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	left.add_child(foot)
	_all(foot, "Cất hết ngọc", false)
	_all(foot, "Cất hết thuốc", true)

	var things: Array[String] = []
	for id: String in Rules.ITEMS:
		if Progress.stored(id) > 0:
			things.append(id)
	for f in FishCatalog.shelf():
		if Progress.stored(f.id) > 0:
			things.append(f.id)
	var total := 0
	for id in things:
		total += Progress.stored(id)
	var right := _column(columns, "RƯƠNG   ·   %d món" % total)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(WIDE + 14.0, TALL * 4.0 + 30.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	if things.is_empty():
		scroll.add_child(UiKit.label("Rương còn trống", 16, UiKit.SOFT))
	else:
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		scroll.add_child(grid)
		for id in things:
			grid.add_child(_slot(id, Progress.stored(id), Progress.room(id), _fetch.bind(id)))
	right.add_child(UiKit.label("Mỗi lần bấm lấy ra nhiều nhất một ô: %d viên ngọc hoặc %d bình thuốc" % [Progress.GEMS, Progress.FLASKS], 14, UiKit.SOFT))
	back = UiKit.back_button("Đóng rương")
	back.pressed.connect(closed.emit)
	add_child(back)


func _column(home: Control, title: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = WIDE
	box.add_theme_constant_override("separation", 10)
	box.add_child(UiKit.label(title, 18, UiKit.GOLD))
	home.add_child(box)
	return box


## Một ô đồ. `room` chỉ dùng cho bên rương: túi không còn chỗ thì nút mờ đi.
func _slot(id: String, n: int, room: int, call: Callable) -> Control:
	var b := UiKit.button("", "", "Quiet" if id == "" else "", TALL)
	b.custom_minimum_size.x = (WIDE - 20.0) / 3.0
	if id == "":
		b.disabled = true
		b.modulate.a = 0.45
		return b
	b.text = "%s  ×%d" % [Hotbar.name_of(id), n]
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_constant_override("h_separation", 6)
	b.add_theme_constant_override("icon_max_width", 40)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.plain_icon(b)
	Hotbar.dress(b, id)
	b.disabled = call.get_method() == &"_fetch" and room <= 0 or id == VillageData.PARCEL
	b.tooltip_text = "" if not b.disabled else "Gói hàng phải mang theo người" if id == VillageData.PARCEL else "Túi hết chỗ cho món này"
	UiKit.noisy(b, "").pressed.connect(call)
	return b


func _put(i: int) -> void:
	if Progress.bar[i] == VillageData.PARCEL:
		Sound.ui("ui_deny")  # gói hàng phải mang theo người
		return
	Progress.put_away(i)
	_done()


func _fetch(id: String) -> void:
	if Progress.fetch(id) == 0:
		Sound.ui("ui_deny")
		return
	_done()


func _all(home: Control, text: String, flasks: bool) -> void:
	var b := UiKit.button(text, "bag", "Primary", 48)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = not Progress.bar.any(func(id: String) -> bool: return id != "" and id != VillageData.PARCEL and Rules.ITEMS.has(id) == flasks)
	UiKit.noisy(b, "").pressed.connect(func() -> void:
		for i in Progress.SLOTS:
			if Progress.bar[i] not in ["", VillageData.PARCEL] and Rules.ITEMS.has(Progress.bar[i]) == flasks:
				Progress.put_away(i)
		_done())
	home.add_child(b)


func _done() -> void:
	Sound.ui("ui_wear")
	Progress.save_game()
	Progress.changed.emit()
	refresh()
	back.grab_focus()
