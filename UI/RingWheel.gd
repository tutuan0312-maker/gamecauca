class_name RingWheel
extends CanvasLayer
## Phím G. Bấm nhanh: gọi hoặc cất tàu. Giữ: vòng chọn những thứ cất trong nhẫn, rê chuột chọn rồi thả G.

const HOLD := 0.25     ## giữ G lâu hơn chừng này giây thì mở vòng chọn
const REACH := 168.0   ## các ô cách tâm bao xa
const DEAD := 34.0     ## chuột rê ít hơn mức này thì chưa chọn gì
const ITEMS := [
	["ship", "ship", "Tàu"], ["chair", "chair", "Ghế nghỉ"], ["torch", "lamp", "Đèn pin"], ["bag", "bag", "Túi đồ"],
	["photo", "camera", "Chụp ảnh"], ["journal", "book", "Sổ tay"], ["cloak", "ghost", "Thuốc che giấu"], ["thermo", "drop", "Thuốc điều nhiệt"], ["health", "heart", "Bình máu"],
]

var open := false
var pick := -1         ## ô đang chọn, -1 là không chọn gì
var _game: SolarSystem
var _held := false
var _time := 0.0
var _aim := Vector2.ZERO
var _show := 0.0
var _face := Control.new()


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 3
	_face.set_anchors_preset(Control.PRESET_FULL_RECT)
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.draw.connect(_draw_wheel)
	add_child(_face)


func _input(event: InputEvent) -> void:
	if open and event is InputEventMouseMotion:
		_aim = (_aim + event.relative).limit_length(120.0)
		var was := pick
		pick = -1 if _aim.length() < DEAD else posmod(roundi((_aim.angle() + PI * 0.5) / TAU * ITEMS.size()), ITEMS.size())
		if pick != was and pick >= 0:
			Sound.ui("ui_move")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("call_ship") and not event.is_echo():
		var p := _game.player
		if p.piloting or p.carried or _game.vitals.dead or _game.clips.on:
			return  # trong tàu thì G là rời tàu, xem Ship.gd
		_held = true
		_time = 0.0
		_aim = Vector2.ZERO
		pick = -1
		get_viewport().set_input_as_handled()
	elif event.is_action_released("call_ship") and _held:
		var chosen: String = "ship" if not open else ITEMS[pick][0] if pick >= 0 else ""
		_close()
		get_viewport().set_input_as_handled()
		use(chosen)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_close()


func _close() -> void:
	_held = false
	open = false


func use(id: String) -> void:
	var p := _game.player
	match id:
		"ship": _game.ship.call_here()
		"chair": p.chair.toggle()
		"torch": p.toggle_torch()
		"photo": _game.shots.shoot()
		"bag", "journal": _game.get_node("PauseMenu").open_page(id)
		"health", "thermo", "cloak": _game.vitals.use(id)


func _process(delta: float) -> void:
	if _held:
		_time += delta
		if not open and _time > HOLD:
			open = true
			Sound.ui("ui_page")
		if _game.player.piloting or _game.player.carried or _game.vitals.dead:
			_close()
	_show = move_toward(_show, float(open), delta * 8.0)
	_face.visible = _show > 0.0
	if _face.visible:
		_face.queue_redraw()


## Chữ nhỏ dưới tên món đang chọn.
func _note(id: String) -> String:
	match id:
		"ship": return "Cất tàu vào nhẫn" if _game.ship.state == Ship.State.HOVER else "Gọi tàu ra khỏi nhẫn"
		"chair": return "Đứng dậy, cất ghế" if _game.player.chair.used else "Ngồi nghỉ, đeo kính râm"
		"photo": return "Phím tắt: P"
		"torch": return "Tắt" if _game.player.torch_on() else "Bật"
		"bag": return "Ngọc, vật phẩm, trang phục"
		"journal": return "Cá, hành tinh, thành tựu, nhật ký"
	return "Còn %d  ·  %s" % [Progress.item_count(id), Rules.ITEMS[id].note]


func _draw_wheel() -> void:
	var c := _face
	var k := smoothstep(0.0, 1.0, _show)
	var mid := c.size * 0.5
	var far := REACH * lerpf(0.6, 1.0, k)
	c.draw_circle(mid, far + 74.0, Color(0.03, 0.05, 0.12, 0.55 * k), true, -1.0, true)
	c.draw_arc(mid, far + 74.0, 0, TAU, 72, Color(UiKit.GOLD, 0.8 * k), 3.0, true)
	c.draw_circle(mid, far - 62.0, Color(0.04, 0.02, 0.10, 0.80 * k), true, -1.0, true)
	c.draw_arc(mid, far - 62.0, 0, TAU, 64, Color(0.60, 0.42, 1.0, 0.9 * k), 3.0, true)
	var font := c.get_theme_default_font()
	for i in ITEMS.size():
		var at := mid + Vector2.UP.rotated(TAU * i / ITEMS.size()) * far
		var on := i == pick
		var id: String = ITEMS[i][0]
		var empty: bool = Rules.ITEMS.has(id) and Progress.item_count(id) == 0
		c.draw_circle(at, 45.0 if on else 39.0, Color(UiKit.GOLD, k) if on else Color(0.11, 0.17, 0.32, 0.95 * k), true, -1.0, true)
		c.draw_arc(at, 45.0 if on else 39.0, 0, TAU, 40, Color(1, 1, 1, (0.9 if on else 0.22) * k), 2.0, true)
		var icon := Icons.line(ITEMS[i][1], "3a2106" if on else "ffffff", 40)
		var tone := Color(1, 1, 1, (0.35 if empty else 1.0) * k)
		c.draw_texture_rect(icon, Rect2(at - Vector2.ONE * 21.0, Vector2.ONE * 42.0), false, tone)
		if Rules.ITEMS.has(id):
			_text(font, at + Vector2(24, 34), "%d" % Progress.item_count(id), 17, tone)
	if pick < 0:
		_text(font, mid + Vector2(0, -4), "Rê chuột để chọn", 18, Color(1, 1, 1, k))
		_text(font, mid + Vector2(0, 22), "thả G để lấy ra", 15, Color(UiKit.SOFT, k))
		return
	_text(font, mid + Vector2(0, -8), ITEMS[pick][2], 21, Color(UiKit.GOLD, k))
	var y := 16.0
	for part in _wrap(_note(ITEMS[pick][0]), font):
		_text(font, mid + Vector2(0, y), part, 14, Color(UiKit.SOFT, k))
		y += 18.0


## Ngắt dòng cho vừa vòng tròn ở giữa.
func _wrap(text: String, font: Font) -> Array[String]:
	var lines: Array[String] = [""]
	for word in text.split(" "):
		var longer := (lines[-1] + " " + word).strip_edges()
		if font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 180.0:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines


func _text(font: Font, at: Vector2, text: String, big: int, color: Color) -> void:
	var from := at - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x * 0.5, 0)
	_face.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 5, Color(0.03, 0.05, 0.12, 0.9 * color.a))
	_face.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, big, color)
