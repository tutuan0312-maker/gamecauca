class_name ShopPanel
extends VBoxContainer
## Bảng mua bán: mua vật phẩm, nâng vòng điều nhiệt, bán ngọc cá lấy gemi.

signal closed

const ICONS := {health = "heart", thermo = "drop", cloak = "ghost"}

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
	add_child(UiKit.label("CỬA HÀNG", 30, Color.WHITE, true))
	add_child(UiKit.gemi("%d gemi" % Progress.gemi, 24))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 34)
	add_child(columns)
	var left := _column(columns, "MUA", 500)
	for id: String in Rules.ITEMS:
		var item: Dictionary = Rules.ITEMS[id]
		_row(left, Icons.line(ICONS[id], item.color), "%s  (có %d)" % [item.name, Progress.item_count(id)], "%s. Phím %s" % [item.note, item.key], item.price, buy.bind(id))
	var level := Progress.ring_level
	if level < Rules.RINGS.size():
		var price: int = Rules.RINGS[level].price
		_row(left, Icons.line("ring", "ffcf5a"), "Vòng điều nhiệt cấp %d" % (level + 1), "%s (nay %s). Ở lâu được tại: %s" % [Rules.ring_text(level + 1).capitalize().left(1) + Rules.ring_text(level + 1).substr(1), "%d%%" % roundi(Rules.RINGS[level - 1].block * 100.0), Rules.ring_good(level + 1)], price, upgrade)
	else:
		left.add_child(UiKit.label("Vòng điều nhiệt đã đạt cấp cao nhất (%s)" % Rules.ring_text(level), 16, UiKit.SOFT))

	var right := _column(columns, "BÁN NGỌC", 500)
	var stock := FishCatalog.shelf().filter(func(f: Dictionary) -> bool: return Progress.gem_count(f.id) > 0)
	if stock.is_empty():
		right.add_child(UiKit.label("Chưa có ngọc để bán. Mỗi con cá câu được cho một viên.", 16, UiKit.SOFT))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(500, minf(stock.size() * 82.0, 328.0))
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		right.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		var total := 0
		for f: Dictionary in stock:
			total += worth(f)
			_gem_row(list, f)
		var all := UiKit.button("Bán tất cả   ·   +%d gemi" % total, "gemi", "Primary", 52)
		UiKit.noisy(all, "").pressed.connect(sell_all)
		right.add_child(all)
	back = UiKit.back_button("Rời cửa hàng")
	back.pressed.connect(closed.emit)
	add_child(back)


static func worth(f: Dictionary) -> int:
	return Progress.gem_count(f.id) * Rules.gem_price(f)


func buy(id: String) -> void:
	if not _pay(Rules.ITEMS[id].price):
		return
	Progress.items[id] = Progress.item_count(id) + 1
	Sound.ui("ui_buy")
	_done()


func upgrade() -> void:
	if Progress.ring_level >= Rules.RINGS.size() or not _pay(Rules.RINGS[Progress.ring_level].price):
		return
	Progress.ring_level += 1
	Sound.ui("ui_buy")
	Sound.ui("ring_beep")
	_done()


func sell(id: String, count: int) -> void:
	var n := mini(count, Progress.gem_count(id))
	Progress.gems[id] = Progress.gem_count(id) - n
	Progress.gemi += n * Rules.gem_price(FishCatalog.fish(id))
	Sound.ui("ui_sell")
	_done()


func sell_all() -> void:
	for f in FishCatalog.shelf():
		Progress.gemi += worth(f)
		Progress.gems[f.id] = 0
	Sound.ui("ui_sell", 2.0)
	_done()


func _pay(price: int) -> bool:
	if Progress.gemi < price:
		Sound.ui("ui_deny")
		return false
	Progress.gemi -= price
	return true


func _done() -> void:
	Progress.save_game()
	Progress.changed.emit()
	refresh()
	back.grab_focus()


func _column(parent: Control, title: String, width: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = width
	box.add_theme_constant_override("separation", 10)
	box.add_child(UiKit.label(title, 18, UiKit.GOLD))
	parent.add_child(box)
	return box


## Một món đồ: hình, tên, công dụng và nút giá. Không đủ gemi thì nút ghi còn thiếu bao nhiêu.
func _row(parent: Control, picture: Texture2D, title: String, note: String, price: int, call: Callable) -> void:
	var row := _card(parent, UiKit.picture(picture, 40), title, note)
	var short := price - Progress.gemi
	var b := UiKit.button("%d gemi" % price if short <= 0 else "Thiếu %d" % short, "gemi", "", 48)
	b.disabled = short > 0
	b.custom_minimum_size.x = 142
	UiKit.noisy(b, "").pressed.connect(call)
	row.add_child(b)


func _gem_row(parent: Control, f: Dictionary) -> void:
	var count := Progress.gem_count(f.id)
	var row := _card(parent, PearlModel.picture(f, true, Vector2(50, 50)), "%s  ×%d" % [f.gem.name, count], "%d gemi mỗi viên" % Rules.gem_price(f))
	for amount: int in [1] if count == 1 else [1, count]:
		var b := UiKit.button("Bán %d" % amount, "", "", 44)
		b.custom_minimum_size.x = 88
		UiKit.noisy(b, "").pressed.connect(sell.bind(f.id, amount))
		row.add_child(b)


func _card(parent: Control, picture: Control, title: String, note: String) -> HBoxContainer:
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiKit.card(9))
	plate.custom_minimum_size.y = 72
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	plate.add_child(row)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(picture)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override("separation", 1)
	text.add_child(UiKit.label(title, 18))
	var small := UiKit.label(note, 14, UiKit.SOFT)
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(small)
	row.add_child(text)
	parent.add_child(plate)
	return row
