class_name Journal
extends VBoxContainer
## Sổ tay: mục Cá có huy hiệu của 7 hành tinh, bấm một hành tinh để xem các loài ở đó. Các mục khác nằm trong Handbook.gd.

signal closed

const PARTS: Array = [["fish", "rod", "Cá"], ["planets", "planet", "Hành tinh"], ["survival", "heart", "Sinh tồn"], ["animals", "eye", "Động vật"], ["feats", "best", "Thành tựu"], ["diary", "book", "Nhật ký"]]

var back: Button
var here := "goc"  ## hành tinh người chơi đang đứng, mở sổ ra là thấy trước
var part := "fish"  ## mục đang mở, xem PARTS
var _shown := ""


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	visibility_changed.connect(func() -> void:
		if visible:
			_shown = here
			refresh())


func refresh() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if _shown == "":
		_shown = here
	add_child(UiKit.label("SỔ TAY", 30, Color.WHITE, true))
	add_child(_parts())
	if part == "fish":
		_fish_page()
	else:
		add_child(Callable(Handbook, part).call())
	back = UiKit.back_button()
	back.pressed.connect(closed.emit)
	add_child(back)


func open_part(id: String) -> void:
	part = id
	refresh()
	back.grab_focus()


func _parts() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var group := ButtonGroup.new()
	for p: Array in PARTS:
		var b := UiKit.button(p[2], p[1], "Chosen", 42)
		b.toggle_mode = true
		b.button_group = group
		b.custom_minimum_size.x = 178
		b.set_pressed_no_signal(p[0] == part)
		b.pressed.connect(open_part.bind(p[0]))
		row.add_child(b)
	return row


func _fish_page() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var group := ButtonGroup.new()
	var kinds_all := 0
	if Progress.glove:
		row.add_child(Glove.picture(Progress.badges, Vector2(128, 128)))
	for p in FishCatalog.PLANETS:
		row.add_child(_tab(p, group))
		kinds_all += Progress.caught_kinds(p.id)
	add_child(UiKit.label("%d / %d huy hiệu   ·   %d / %d loài. Đủ bảy huy hiệu thì Hush hiện ra." % [Progress.badges.size(), FishCatalog.PLANETS.size(), kinds_all, FishCatalog.FISH.size()], 16, UiKit.SOFT, true))

	var planet := FishCatalog.planet(_shown)
	var kinds := FishCatalog.fish_of(_shown)
	var where := "Câu trên các đảo mây" if not planet.has("pool") else "Câu ở: %s   ·   vùng riêng: %s" % [planet.water, planet.pool]
	add_child(UiKit.label("%s, %s   ·   %d / %d loài   ·   %s" % [planet.name, planet.kind, Progress.caught_kinds(_shown), kinds.size(), where], 18, UiKit.GOLD, true))
	var cards := HBoxContainer.new()
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	cards.custom_minimum_size.x = 1290  # sáu thẻ, để bảng không co giãn khi đổi hành tinh
	cards.add_theme_constant_override("separation", 12)
	add_child(cards)
	for f in kinds:
		cards.add_child(_card(f))


func show_planet(id: String) -> void:
	part = "fish"
	_shown = id
	refresh()
	back.grab_focus()


## Huy hiệu của một hành tinh, bấm vào để xem cá ở đó.
func _tab(p: Dictionary, group: ButtonGroup) -> Button:
	var owned: bool = p.id in Progress.badges
	var tab := UiKit.button("", "", "Chosen")
	tab.toggle_mode = true
	tab.button_group = group
	tab.button_pressed = p.id == _shown
	tab.custom_minimum_size = Vector2(156, 128)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.add_child(box)
	box.add_child(UiKit.picture(Icons.medal(p.id, owned), 58))
	box.add_child(UiKit.label(p.name, 14, UiKit.GOLD if p.id == _shown else Color.WHITE, true))
	box.add_child(UiKit.label("%d / %d" % [Progress.caught_kinds(p.id), FishCatalog.fish_of(p.id).size()], 14, UiKit.SOFT, true))
	tab.pressed.connect(show_planet.bind(p.id))
	return tab


func _card(f: Dictionary) -> Control:
	var known := Progress.catches.has(f.id)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiKit.card(12, Color(UiKit.GOLD, 0.45) if known and f.level >= 3 else Color(1, 1, 1, 0.07)))
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 196
	card.add_child(box)
	box.add_child(_picture(f, known))
	box.add_child(UiKit.label(f.name if known else "? ? ?", 18, UiKit.GOLD if f.level >= 3 else Color.WHITE, true))
	var info := "%s\n%s" % [FishCatalog.stars(f), f.hint]
	if known:
		info = "%s  ·  đã câu: %d\nNặng nhất: %s\n%s" % [FishCatalog.stars(f), int(Progress.catches[f.id].count), FishCatalog.weight_text(Progress.catches[f.id].best), f.note]
	var l := UiKit.label(info, 14, UiKit.SOFT, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(196, 84)
	box.add_child(l)
	if known:
		var perk := UiKit.label("%s: %s" % [f.gem.name, Perks.about(f).to_lower()], 13, Color("7fe8c4"), true)
		perk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		perk.custom_minimum_size = Vector2(196, 40)
		box.add_child(perk)
	return card


func _picture(f: Dictionary, known: bool) -> Control:
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = Vector2(196, 116)
	holder.stretch = true
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var fish := FishModel.create(f)
	fish.rotation = f.get("pose", Vector3(0.12, 1.15, 0))
	fish.scale = Vector3.ONE * (1.6 if f.form == "croc" else 0.85 if f.level == 4 else 1.0)
	fish.material_override.set_shader_parameter("shadow_only", 0.0 if known else 1.0)
	view.add_child(fish)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.05, 2.25)
	cam.fov = 36.0
	view.add_child(cam)
	holder.add_child(view)
	return holder
