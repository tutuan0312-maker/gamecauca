class_name Bag
extends VBoxContainer
## Túi đồ (phím Tab): gemi, vật phẩm, vòng điều nhiệt và ngọc khảm, trang phục, từng loại ngọc cá.

signal closed

const TILE := Vector2(116, 78)

var game: SolarSystem
var back: Button

var _say: Label  ## lời nhắc của phần khảm ngọc


func _ready() -> void:
	add_theme_constant_override("separation", 11)
	visibility_changed.connect(func() -> void:
		if visible:
			refresh())


func refresh() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 40)
	top.add_child(UiKit.label("TÚI ĐỒ", 30, Color.WHITE, true))
	top.add_child(UiKit.gemi("%d gemi" % Progress.gemi, 24))
	add_child(top)
	var tools := HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGNMENT_CENTER
	tools.add_theme_constant_override("separation", 16)
	add_child(tools)
	for id: String in Rules.ITEMS:
		var item: Dictionary = Rules.ITEMS[id]
		var b := UiKit.button("%s  ×%d\n%s (phím %s)" % [item.name, Progress.item_count(id), item.note, item.key], "", "", 66)
		b.icon = Icons.line(ShopPanel.ICONS[id], Color(item.color).lightened(0.2).to_html(false), 32)
		UiKit.plain_icon(b)
		b.add_theme_constant_override("icon_max_width", 32)
		b.add_theme_font_size_override("font_size", 15)
		b.custom_minimum_size.x = 384
		b.disabled = Progress.item_count(id) == 0
		UiKit.noisy(b, "").pressed.connect(func() -> void:
			game.vitals.use(id)
			refresh()
			back.grab_focus())
		tools.add_child(b)
	var middle := HBoxContainer.new()
	middle.add_theme_constant_override("separation", 28)
	add_child(middle)
	var facts := VBoxContainer.new()
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	facts.alignment = BoxContainer.ALIGNMENT_CENTER
	facts.add_theme_constant_override("separation", 9)
	middle.add_child(facts)
	middle.add_child(_wardrobe())
	facts.add_child(UiKit.line("ring", "Vòng điều nhiệt cấp %d, đang chặn %d%% nóng lạnh" % [Progress.ring_level, roundi(Rules.block() * 100.0)], Color("ffd98a")))
	facts.add_child(_sockets())
	_say = UiKit.label("Bấm một ô ngọc bên dưới để khảm vào vòng, bấm viên đang khảm để tháo", 14, UiKit.SOFT)
	facts.add_child(_say)
	var counts := HBoxContainer.new()
	counts.alignment = BoxContainer.ALIGNMENT_CENTER
	counts.add_theme_constant_override("separation", 34)
	add_child(counts)
	counts.add_child(UiKit.line("rod", "Đã câu %d con cá" % Progress.fish_total(), Color("9fe0ff")))
	counts.add_child(UiKit.line("flag", "Khu khó đã vượt: %d / %d" % [Progress.zones.size(), HardZone.INFO.size()], Color("ff9a86")))
	counts.add_child(UiKit.line("eye", "Bí mật đã khám phá: %d / %d" % [Progress.secrets_done(), Secret.INFO.size()], Color("c9a4ff")))
	var total := 0
	for f in FishCatalog.shelf():
		total += Progress.gem_count(f.id)
	counts.add_child(UiKit.line("best", "Ngọc cá: %d viên" % total, UiKit.MINT))
	# Lưới ngọc của mọi loài, xếp theo hành tinh.
	var grid := GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	for p in FishCatalog.PLANETS:
		for f in FishCatalog.fish_of(p.id):
			grid.add_child(_tile(f))
	if Progress.catches.has(FishCatalog.LAST.id):
		grid.add_child(_tile(FishCatalog.LAST))
	back = UiKit.back_button()
	back.pressed.connect(closed.emit)
	add_child(back)


## Trang phục thưởng từ các kịch bản ẩn: bấm để mặc hoặc cởi.
func _wardrobe() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.add_child(UiKit.label("Trang phục   ·   tủ đồ trên đảo mây Verdant có thêm đồ để thay", 16, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for id: String in Looks.PRIZES:
		var item: Dictionary = Looks.PRIZES[id]
		var owned := Looks.owned(id)
		var b := UiKit.button(item.name if owned else "? ? ?", "", "Chosen", 50)
		b.custom_minimum_size.x = 176
		b.icon = Icons.line(item.slot if owned else "lock", item.main if owned else "7a869c", 28)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_constant_override("h_separation", 7)
		b.disabled = not owned
		b.toggle_mode = true
		b.set_pressed_no_signal(Looks.worn(item.slot) == item)
		b.tooltip_text = "%s: bấm để mặc hoặc cởi" % Looks.SLOTS[item.slot] if owned else "Phần thưởng của một bí mật chưa khám phá"
		if owned:
			UiKit.plain_icon(b)
			UiKit.noisy(b, "ui_wear").pressed.connect(func() -> void:
				Looks.toggle(id)
				refresh()
				back.grab_focus())
		grid.add_child(b)
	return box


## Ba ổ khảm trên vòng điều nhiệt.
func _sockets() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	for i in Perks.OPENS.size():
		var id: String = Progress.inlay[i] if i < Progress.inlay.size() else ""
		var open := i < Perks.sockets()
		var b := UiKit.button("" if id != "" else "Ổ trống" if open else "Cần %d huy hiệu" % Perks.OPENS[i], "", "Chosen", 78)
		b.custom_minimum_size.x = 214
		b.add_theme_font_size_override("font_size", 14)
		b.disabled = id == ""
		if id != "":
			var f := FishCatalog.fish(id)
			var box := HBoxContainer.new()
			box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(PearlModel.picture(f, true, Vector2(58, 58)))
			var words := UiKit.label(Perks.about(f), 14)
			words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			words.size_flags_vertical = Control.SIZE_FILL
			box.add_child(words)
			b.add_child(box)
			b.tooltip_text = "%s. Bấm để tháo, ngọc về lại túi" % f.gem.name
			UiKit.noisy(b, "ui_wear").pressed.connect(_change.bind(f, false))
		row.add_child(b)
	return row


## Khảm vào hoặc tháo ra. Trong khu khó thì không đổi được.
func _change(f: Dictionary, on: bool) -> void:
	var wrong := "Đang ở khu khó, ra ngoài rồi hãy đổi ngọc" if game.planet.zone.inside else ""
	if wrong == "":
		if on:
			wrong = Perks.put(f)
		else:
			Perks.take(f.id)
	refresh()
	back.grab_focus()
	if wrong != "":
		Sound.ui("ui_deny")
		_say.text = wrong
		_say.add_theme_color_override("font_color", Color("ff9a86"))
	elif on:
		Sound.ui("ui_wear")
		_say.text = "Đã khảm %s: %s" % [f.gem.name, Perks.about(f).to_lower()]


func _tile(f: Dictionary) -> Control:
	var known := Progress.catches.has(f.id)
	var count := Progress.gem_count(f.id)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.card(6, Color(Color(f.gem.color), 0.55) if count > 0 else Color(1, 1, 1, 0.05)))
	var box := VBoxContainer.new()
	card.add_child(box)
	var picture := PearlModel.picture(f, known, TILE)
	box.add_child(picture)
	var amount := UiKit.label("x%d" % count, 19, Color.WHITE if count > 0 else Color(0.5, 0.57, 0.68))
	amount.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	amount.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	amount.grow_vertical = Control.GROW_DIRECTION_BEGIN
	picture.add_child(amount)
	box.add_child(UiKit.label(f.gem.name if known else "? ? ?", 14, Color.WHITE, true))
	box.add_child(UiKit.label(FishCatalog.planet(f.planet).name, 12, UiKit.SOFT, true))
	if not known:
		card.tooltip_text = "Chưa câu được loài này"
		return card
	var hit := Button.new()
	hit.flat = true
	hit.focus_mode = Control.FOCUS_NONE
	hit.tooltip_text = "%s, lấy từ %s. Bán được %d gemi\nKhảm %d viên vào vòng: %s" % [f.gem.name, f.name, Rules.gem_price(f), Perks.cost(f), Perks.about(f).to_lower()]
	hit.pressed.connect(_change.bind(f, true))
	card.add_child(hit)
	return card
