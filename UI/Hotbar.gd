class_name Hotbar
extends Control
## Chín ô mang theo ở giữa cạnh dưới màn hình và ba ổ khảm ngay bên phải.
## Số 1-9 chọn ô, gặp ô thuốc thì uống luôn; lăn chuột chỉ chọn; E khảm hoặc tháo viên ngọc đang chọn.
## Vừa câu được cá mà túi đầy thì số chỉ chọn ô, E bỏ ô đang chọn để lấy viên mới.

const CELL := 56.0
const GAP := 4.0
const LOW := 14.0      ## cách mép dưới màn hình
const APART := 22.0    ## khoảng giữa chín ô và ba ổ khảm
const TELL := 2.6      ## tên và công dụng hiện bao lâu
const SHORT := {health = "heart", thermo = "drop", cloak = "ghost"}

static var _faces := {}   ## id -> hình đã vẽ xong, dùng lại cho mọi chỗ

var pick := 0
var _game: SolarSystem
var _slots: Array[Dictionary] = []
var _tell := 0.0
var _text := ""
var _tone := Color.WHITE


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -(CELL * 9.0 + GAP * 8.0) * 0.5
	offset_right = -offset_left + APART + (CELL + GAP) * 3.0
	offset_top = -CELL - LOW - 30.0
	offset_bottom = -LOW
	Progress.changed.connect(_reload)
	_reload()


static func name_of(id: String) -> String:
	if id == VillageData.PARCEL:
		return "Gói hàng"
	return Rules.ITEMS[id].name if Rules.ITEMS.has(id) else FishCatalog.fish(id).gem.name


## Đặt hình của một món lên nút; ngọc phải vẽ một lần rồi mới có hình.
static func dress(b: Button, id: String) -> void:
	_face(id, func(face: Texture2D) -> void:
		if is_instance_valid(b):
			b.icon = face)


## Hình của một món. Chưa có thì trả về null, vẽ xong sẽ gọi `ready`.
static func _face(id: String, ready: Callable) -> Texture2D:
	if not _faces.has(id):
		if id == VillageData.PARCEL:
			_faces[id] = Icons.line("parcel", "ffcf8a", 84)
		elif Rules.ITEMS.has(id):
			_faces[id] = Icons.flask(SHORT[id], Rules.ITEMS[id].color)
		else:
			PearlModel.icon(FishCatalog.fish(id), func(face: Texture2D) -> void:
				_faces[id] = face
				if ready.is_valid():
					ready.call(face))
			return null
	ready.call(_faces[id])
	return _faces[id]


func _reload() -> void:
	_slots = Progress.slots()
	for id: String in Progress.bar + Progress.inlay:
		if id != "" and not _faces.has(id):
			_face(id, func(_face: Texture2D) -> void:
				if is_instance_valid(self):
					queue_redraw())
	queue_redraw()


func _process(delta: float) -> void:
	if _game == null:
		return
	var p := _game.player
	visible = not (p.piloting or p.carried or p.riding or p.zoom > 0.4 or _game.vitals.dead or _game.clips.on or p.fishing.state in [Fishing.State.BITE, Fishing.State.REEL])
	if _tell > 0.0:
		_tell -= delta
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _game == null or not visible or not event.is_pressed() or event.is_echo():
		return
	var f := _game.player.fishing
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_choose(posmod(pick + (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), Progress.SLOTS))
	elif event is InputEventKey and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9:
		_choose(event.physical_keycode - KEY_1)
		var one: Dictionary = _slots[pick]
		if not one.is_empty() and Rules.ITEMS.has(one.id) and f.spare == 0:
			_game.vitals.use(one.id)
	elif event.is_action_pressed("inlay"):
		if f.spare > 0:
			_swap()
		elif _game.vitals.free_hands():
			_inlay()


func _choose(i: int) -> void:
	if i != pick:
		Sound.ui("ui_move")
	pick = i
	var one: Dictionary = _slots[pick]
	if one.is_empty():
		_tell = 0.0
	elif one.id == VillageData.PARCEL:
		tell("Gói hàng   ·   %s" % _game.errands.line(), Color("ffcf8a"))
	elif Rules.ITEMS.has(one.id):
		tell("%s   ·   bấm %d để uống. %s" % [name_of(one.id), pick + 1, Rules.ITEMS[one.id].note], Color(Rules.ITEMS[one.id].color).lightened(0.35))
	else:
		var f := FishCatalog.fish(one.id)
		tell("%s   ·   %s" % [f.gem.name, "đang khảm, E để tháo" if f.id in Progress.inlay else "E để khảm %d viên: %s" % [Perks.cost(f), Perks.about(f).to_lower()]], Color(f.gem.color).lightened(0.35))
	queue_redraw()


func tell(text: String, tone := Color.WHITE) -> void:
	_text = text
	_tone = tone
	_tell = TELL
	queue_redraw()


## Khảm viên đang chọn; đang khảm rồi thì tháo ra.
func _inlay() -> void:
	var one: Dictionary = _slots[pick]
	if one.is_empty():
		_refuse("Ô này trống. Lăn chuột hoặc bấm số để chọn một viên ngọc")
		return
	if one.id == VillageData.PARCEL:
		_refuse("Gói hàng không khảm được, có người đang đợi nó")
		return
	if Rules.ITEMS.has(one.id):
		_refuse("Thuốc không khảm được. Bấm %d để uống" % (pick + 1))
		return
	var f := FishCatalog.fish(one.id)
	var on: bool = f.id not in Progress.inlay
	var wrong := Perks.change(_game, f, on)
	if wrong != "":
		_refuse(wrong)
		return
	Sound.ui("ui_wear")
	tell("Đã khảm %s: %s" % [f.gem.name, Perks.about(f).to_lower()] if on else "Đã tháo %s" % f.gem.name, UiKit.GOLD)


## Túi đầy: bỏ hẳn ô đang chọn để lấy viên ngọc của con cá vừa câu.
func _swap() -> void:
	var wrong := _game.player.fishing.swap(pick)
	if wrong != "":
		_refuse(wrong)
	else:
		Sound.ui("ui_wear")


func _refuse(text: String) -> void:
	Sound.ui("ui_deny")
	tell(text, Color("ff9a86"))


func _cell(i: int) -> Rect2:
	return Rect2(i * (CELL + GAP), size.y - CELL, CELL, CELL)


func _draw() -> void:
	for i in Progress.SLOTS:
		var one: Dictionary = _slots[i]
		_box(_cell(i), i == pick, Color(1, 1, 1, 0.22))
		_label(_cell(i).position + Vector2(5, 14), str(i + 1), 12, Color(1, 1, 1, 0.55 if i != pick else 0.95))
		if not one.is_empty():
			_item(_cell(i), one.id)
			var text := "%d" % one.n
			var wide := get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			_label(_cell(i).end - Vector2(wide + 5.0, 6.0), text, 17, Color.WHITE)
	var from := (CELL + GAP) * 9.0 - GAP + APART
	for i in Perks.OPENS.size():
		var box := Rect2(from + i * (CELL + GAP), size.y - CELL, CELL, CELL)
		var id: String = Progress.inlay[i] if i < Progress.inlay.size() else ""
		var open := i < Perks.sockets()
		_box(box, false, Color(UiKit.GOLD, 0.75 if open else 0.25), 28)
		if id != "":
			_item(box, id)
		elif not open:
			draw_texture_rect(Icons.line("lock", "7a869c", 48), Rect2(box.get_center() - Vector2(12, 17), Vector2(24, 24)), false)
			_label(box.get_center() + Vector2(-12, 20), "%d hh" % Perks.OPENS[i], 11, Color(0.62, 0.70, 0.82))
	if _tell > 0.0:
		var font := get_theme_default_font()
		var wide := font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		_label(Vector2(_cell(4).get_center().x - wide * 0.5, 16.0), _text, 17, Color(_tone, clampf(_tell * 2.0, 0.0, 1.0)))


func _box(box: Rect2, chosen: bool, edge: Color, radius := 9) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.05, 0.08, 0.15, 0.80 if chosen else 0.62)
	s.set_corner_radius_all(radius)
	s.set_border_width_all(4 if chosen else 2)
	s.border_color = UiKit.GOLD if chosen else edge
	draw_style_box(s, box.grow(3.0) if chosen else box)


func _item(box: Rect2, id: String) -> void:
	if _faces.has(id):
		draw_texture_rect(_faces[id], Rect2(box.get_center() - Vector2(21, 23), Vector2(42, 42)), false)


func _label(at: Vector2, text: String, fs: int, color: Color) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.03, 0.06, 0.12, 0.9 * color.a))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
