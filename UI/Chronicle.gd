class_name Chronicle
extends CanvasLayer
## Tấm thẻ nhỏ ở mép trên bên phải: trao thành tựu, báo có trang nhật ký mới. Nhiều thứ thì hiện lần lượt.
## Lần đầu xuống một hành tinh thì có một câu dẫn.

const STAY := 5.5

static var forced := false  ## bài kiểm tra muốn thử phần này thì bật; bình thường các bài khác chạy không có nó

var _game: SolarSystem
var _queue: Array[Dictionary] = []
var _card := PanelContainer.new()
var _icon := TextureRect.new()
var _head := UiKit.label("", 14, UiKit.SOFT)
var _name := UiKit.label("", 21, UiKit.GOLD)
var _text := UiKit.label("", 15)
var _age := 99.0
var _ground := 0.0
var _pages := 0


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 3
	_card.add_theme_stylebox_override("panel", UiKit.panel(0.9, 14, 14))
	_card.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_card.add_child(row)
	_icon.custom_minimum_size = Vector2.ONE * 46.0
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_icon)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 1)
	row.add_child(words)
	for l: Label in [_head, _name, _text]:
		words.add_child(l)
	_card.hide()
	set_process(not Progress.testing or forced)
	if is_processing():
		_pages = Tales.count()
		Progress.changed.connect(_look)
		_look()


func _look() -> void:
	for f in Feats.fresh():
		Progress.feats.append(f.id)
		Progress.gemi += f.gemi
		_queue.append({icon = f.icon, head = "THÀNH TỰU  ·  +%d gemi" % f.gemi, name = f.name, text = f.text, color = "ffd98a"})
	if not Progress.feats.is_empty() and not _queue.is_empty():
		Progress.save_game()
	var now := Tales.count()
	if now > _pages:
		for page in Tales.PAGES:
			if Tales.has(page.id) and "trang_" + page.id not in Progress.feats:
				Progress.feats.append("trang_" + page.id)
				_queue.append({icon = "book", head = "MỘT TRANG GIẤY RƠI RA TỪ LỚP LÓT GĂNG" if page.id != "kho" else "MẢNH GIẤY DÂN LÀNG GIỮ HỘ", name = page.title, text = "Bấm J, mở mục Nhật ký để đọc", color = "c9e4ff"})
	_pages = now


func _process(delta: float) -> void:
	var quiet := _game.clips.on or _game.finale.kind != "" or _game.vitals.dead or _game.player.fishing.busy()
	visible = not quiet
	if quiet:
		return
	_age += delta
	if _age > STAY + 0.4:
		_card.hide()
		if not _queue.is_empty():
			_show(_queue.pop_front())
	if _card.visible:
		var slide := smoothstep(0.0, 0.35, _age) * (1.0 - smoothstep(STAY, STAY + 0.35, _age))
		_card.modulate.a = slide
		_card.position = Vector2(get_viewport().get_visible_rect().size.x - 26.0 - _card.size.x + 60.0 * (1.0 - slide), 96.0)
	_arrive(delta)


func _show(what: Dictionary) -> void:
	_age = 0.0
	_icon.texture = Icons.line(what.icon, what.color, 46)
	_head.text = what.head
	_name.text = what.name
	_text.text = what.text
	_card.reset_size()
	_card.modulate.a = 0.0
	_card.show()
	Sound.play("feat" if what.icon != "book" else "ui_page")


func _arrive(delta: float) -> void:
	var p := _game.player
	var id := _game.planet.planet_id
	var said := "tham_" + id
	if not Tales.ARRIVALS.has(id) or Progress.tally.has(said) or p.piloting or p.carried or p.altitude > 12.0:
		_ground = 0.0
		return
	_ground += delta
	if _ground > 1.2:
		Progress.note(said)
		Progress.save_game()
		_game.events.fx.say(Tales.ARRIVALS[id][0], Tales.ARRIVALS[id][1], 6.5)
