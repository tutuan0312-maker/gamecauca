class_name AdminPanel
extends VBoxContainer
## Bảng admin (phím B), chỉ có ở thế giới Cheat.

signal closed

var game: SolarSystem
var back: Button
var _list: VBoxContainer
var _scroll: ScrollContainer
var _note := UiKit.label("", 16, Color("8fe0a0"), true)  ## kết quả của nút vừa bấm
var _sure := false  ## đã bấm "Đặt lại từ đầu" một lần


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	visibility_changed.connect(func() -> void:
		if visible:
			_sure = false
			_note.text = ""
			refresh())


func refresh() -> void:
	var at := _scroll.scroll_vertical if _scroll else 0
	for c in get_children():
		remove_child(c)
		if c != _note:
			c.queue_free()
	var v := game.vitals
	add_child(UiKit.label("BẢNG ADMIN", 30, Color.WHITE, true))
	add_child(UiKit.gemi("%d gemi   ·   vòng cấp %d   ·   máu %d" % [Progress.gemi, Progress.ring_level, ceili(Progress.hp)], 16))
	add_child(_note)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	_scroll = Handbook.scroll(_list, 1010.0)
	_scroll.custom_minimum_size.y = minf(get_viewport_rect().size.y - 290.0, 900.0)
	add_child(_scroll)
	var row := _section("Sức mạnh")
	_toggle(row, "Bất tử", v.god, func(on: bool) -> void: v.god = on)
	_toggle(row, "Năng lượng và thân nhiệt giữ nguyên", v.endless, func(on: bool) -> void: v.endless = on)
	_toggle(row, "Miễn mọi hiệu ứng", v.immune, func(on: bool) -> void: v.immune = on)
	_toggle(row, "Thú dữ để yên", game.calm_beasts, func(on: bool) -> void: game.calm_beasts = on)
	_push(row, "Hồi đầy", func() -> void:
		Progress.hp = Rules.max_hp()
		Progress.warmth = Rules.NORMAL
		v.energy = 100.0)
	_push(row, "Thử gục", func() -> void:
		closed.emit()
		v.god = false
		v.hurt(9999.0, "bảng admin"))
	row = _section("Đồ đạc")
	_push(row, "+1000 gemi", func() -> void: Progress.gemi += 1000)
	_push(row, "+5 mỗi vật phẩm", func() -> void:
		for id: String in Rules.ITEMS:
			Progress.items[id] = Progress.item_count(id) + 5)
	_push(row, "+5 mỗi loại ngọc", func() -> void:
		for f in FishCatalog.FISH:
			Progress.gems[f.id] = Progress.gem_count(f.id) + 5)
	_push(row, "Vòng +1 cấp", func() -> void: Progress.ring_level = Progress.ring_level % Rules.RINGS.size() + 1)
	row = _section("Dịch chuyển tới")
	for d in PlanetData.open():
		_push(row, d.name, func() -> void:
			closed.emit()
			game.jump_to(d.id))
	row = _section("Đặt lại")
	_push(row, "Người mới khoẻ", func() -> void:
		game.player.stun = 0.0
		game.player.velocity = Vector3.ZERO
		v.cloak = 0.0
		game.events.stop())
	_push(row, "Đặt lại từ đầu" if not _sure else "Bấm lần nữa để xoá hết tiến độ", func() -> void:
		_sure = not _sure
		if not _sure:
			Progress.reset()
			closed.emit()
			game.restart())
	row = _section("Khu khó, bí mật, huy hiệu")
	if not game.planet.zone.info.is_empty():
		_push(row, "Khu khó ở đây", func() -> void:
			_drop(game.planet.zone.gate_point(), game.planet.zone.middle()))
	if game.ride.at != Vector3.ZERO:
		_push(row, "Cưỡi %s" % game.ride.info.foe, func() -> void:
			game.player.carried = false
			game.player.place_at(game.ride.at, 0.5)
			game.player.fishing.cancel()
			game.ride.test_run())
	if game.nest.at != Vector3.ZERO:
		_push(row, "Tới ổ Granny Silk", func() -> void:
			Progress.chests.erase("nest")
			_drop(game.nest.at + game.nest._nest.basis.x * 13.0, game.nest.at))
	if not game.planet.secret.info.is_empty():
		_push(row, "Tới bia đá ở đây", func() -> void:
			var s := game.planet.secret
			_drop((game.planet.clue_dir + (game.planet.spawn_dir - game.planet.clue_dir).normalized() * 0.02).normalized() * game.planet.radius, s.clue_at))
		_push(row, "%s: chơi lại" % game.planet.secret.info.name, func() -> void:
			var s := game.planet.secret
			s.restart()
			if game.planet.shape.yard != Vector3.ZERO:
				_drop((s.center + s.gate * (s.info.wide + 3.0) / game.planet.radius).normalized() * game.planet.radius, s.middle())
			else:
				closed.emit())
	_push(row, "Xong bảy bí mật", func() -> void:
		for id: String in Secret.INFO:
			Progress.secrets[id] = Progress.secrets.get(id, {}).merged({done = true}, true))
	_push(row, "Đủ bảy huy hiệu", func() -> void:
		Progress.badges = FishCatalog.PLANETS.map(func(d: Dictionary) -> String: return d.id)
		Progress.won = false
		Progress.save_game()
		_note.text = "Đã đủ bảy huy hiệu. Hush là hành tinh số 8." + (" Xuống tàu thì phim búng tay chiếu." if game.player.piloting else " Chơi tiếp thì phim búng tay chiếu."))
	row = _section("Xem phim")
	for one: Array in [["Mở đầu", func() -> void:
			await game.show_film(Intro.new())
			game.clips.wake()], ["Búng tay", game.finale.snap], ["Treo ảnh cuối", func() -> void: game.show_film(Homecoming.new())], ["Người mới, chưa có găng", func() -> void:
			Progress.glove = false
			Progress.taught = false
			game.teach()]]:
		_push(row, one[0], func() -> void:
			closed.emit()
			one[1].call())
	row = _section("Giờ tại chỗ đang đứng")
	for t: Array in [["Sáng", -60.0], ["Trưa", 0.0], ["Chiều", 65.0], ["Đêm", 180.0]]:
		_push(row, t[0], func() -> void: game.orbit.set_local_time(game.player.global_position.normalized(), t[1]))
	row = _section("Sự kiện")
	for kind: String in EventDirector.KINDS.get(game.planet.planet_id, []):
		_push(row, EventDirector.INFO[kind].title.trim_suffix("!").trim_suffix("…").capitalize(), func() -> void:
			closed.emit()
			game.events.start(kind))
	_push(row, "Dừng sự kiện", func() -> void: game.events.stop())
	row = _section("Cá cắn câu tiếp theo")
	var fishing := game.player.fishing
	_toggle(row, "Câu chắc chắn được", fishing.sure, func(on: bool) -> void: fishing.sure = on)
	for f: Dictionary in [{id = "", name = "Ngẫu nhiên"}] + FishCatalog.fish_of(game.planet.planet_id):
		var b := _push(row, f.name, func() -> void: fishing.wish = f.id)
		if fishing.wish == f.id:
			b.theme_type_variation = "Primary"
	back = UiKit.button("Chơi tiếp", "play", "Primary", 50)
	back.pressed.connect(closed.emit)
	add_child(back)
	_scroll.set_deferred("scroll_vertical", at)


## Đóng bảng, đặt người chơi xuống một chỗ và nhìn về phía `toward`.
func _drop(at: Vector3, toward: Vector3) -> void:
	closed.emit()
	game.player.carried = false
	game.player.piloting = false
	game.player.put(at.normalized() * maxf(at.length(), game.planet.floor_radius(at) + 0.3))
	game.player.look_toward(toward)


func _section(title: String) -> HFlowContainer:
	_list.add_child(UiKit.label(title, 16, UiKit.GOLD))
	var row := HFlowContainer.new()
	row.custom_minimum_size.x = 960
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	_list.add_child(row)
	return row


func _push(row: Control, text: String, action: Callable) -> Button:
	var b := UiKit.button(text, "", "", 42)
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size.x = 96
	b.pressed.connect(func() -> void:
		_note.text = "Xong: %s" % text
		action.call()
		Progress.changed.emit()
		if visible:
			refresh()
			back.grab_focus())
	row.add_child(b)
	return b


func _toggle(row: Control, text: String, on: bool, action: Callable) -> void:
	var b := CheckButton.new()
	b.text = text
	UiKit.lively(b)
	b.button_pressed = on
	b.toggled.connect(action)
	row.add_child(b)
