class_name VitalsBar
extends Control
## Ba thanh phía trên mini map: máu, năng lượng đai tên lửa, thân nhiệt; bên dưới là vật phẩm và gemi.

const WIDTH := 208.0
const ROW := 23.0

var _game: SolarSystem
var _gemi := Progress.gemi
var _gain := 0.0
var _hp := 100.0  ## đuổi theo máu thật để thấy phần vừa mất


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 28
	offset_right = offset_left + WIDTH + 170
	offset_top = -MiniMap.SIZE - 44 - ROW * 4.0 - 14.0
	offset_bottom = offset_top + ROW * 4.0


func _process(delta: float) -> void:
	if _game == null:
		return
	modulate.a = 1.0 - _game.player.zoom
	_hp = move_toward(_hp, Progress.hp, delta * 40.0) if _hp > Progress.hp else Progress.hp
	queue_redraw()


func _draw() -> void:
	var v := _game.vitals
	var t := Time.get_ticks_msec() * 0.001
	var blink := 0.6 + 0.4 * sin(t * 8.0)
	var hp := Progress.hp
	var red := Color("ff4b52")
	_row(0, hp, red if hp >= 35.0 else red.lerp(Color.WHITE, 0.5 * blink), "%d" % ceili(hp), _hp, Rules.max_hp())
	_heart(Vector2(9, 8), red)
	_row(1, v.energy, Color("49c8ff") if v.can_lift() else Color(0.55, 0.62, 0.7), "%d" % roundi(v.energy))
	_shape([Vector2(11, 0), Vector2(3, 10), Vector2(8, 10), Vector2(6, 17), Vector2(15, 6), Vector2(10, 6)], ROW, Color("8fe3ff"))
	_body_heat(blink)
	draw_arc(Vector2(9, ROW * 2.0 + 8.5), 6.0, 0, TAU, 24, Color("ffcf5a"), 3.0, true)
	var line := ""
	for id: String in Rules.ITEMS:
		line += "%s %s ×%d    " % [Rules.ITEMS[id].key, {health = "máu", thermo = "nhiệt", cloak = "ẩn"}[id], Progress.item_count(id)]
	_text(Vector2(0, ROW * 3.0 + 15.0), line, Color(0.88, 0.93, 1.0))
	_gain = maxf(_gain - get_process_delta_time(), 0.0)
	if Progress.gemi != _gemi:
		_gain = 0.6 if Progress.gemi > _gemi else 0.0
		_gemi = Progress.gemi
	var big := 26.0 + 9.0 * sin(_gain / 0.6 * PI)  # vừa nhận gemi thì logo nảy lên
	draw_texture_rect(Icons.gemi(), Rect2(Vector2(258, ROW * 3.0 + 10.0) - Vector2.ONE * big * 0.5, Vector2.ONE * big), false)
	_text(Vector2(275, ROW * 3.0 + 15.0), "%d gemi" % Progress.gemi, UiKit.MINT)
	if v.cloak > 0.0:
		_text(Vector2(0, -10.0), "TÀNG HÌNH  %d giây" % ceili(v.cloak), Color(Rules.ITEMS.cloak.color).lightened(0.25))
	if v.soothe > 0.0:
		_text(Vector2(0, -10.0 - 20.0 * float(v.cloak > 0.0)), "GIỮ THÂN NHIỆT  %d giây" % ceili(v.soothe), Color(Rules.ITEMS.thermo.color).lightened(0.25))


## Thang 32-44 °C: phần xanh ở giữa là an toàn, kim trắng là thân nhiệt lúc này.
func _body_heat(blink: float) -> void:
	var v := _game.vitals
	var box := Rect2(24, ROW * 2.0 + 2.0, WIDTH - 24.0, 13.0)
	var at := func(c: float) -> float: return box.position.x + box.size.x * clampf((c - 32.0) / 12.0, 0.0, 1.0)
	draw_rect(box.grow(1.5), Color(0.93, 0.96, 1.0, 0.9))
	draw_rect(Rect2(box.position, Vector2(at.call(Rules.COLD) - box.position.x, box.size.y)), Color("4f9fe8"))
	draw_rect(Rect2(at.call(Rules.COLD), box.position.y, at.call(Rules.HOT) - at.call(Rules.COLD), box.size.y), Color("5fcf8a"))
	draw_rect(Rect2(at.call(Rules.HOT), box.position.y, box.end.x - at.call(Rules.HOT), box.size.y), Color("f2603c"))
	var x: float = at.call(Progress.warmth)
	draw_rect(Rect2(x - 3.5, box.position.y - 4.0, 7.0, box.size.y + 8.0), Color(0.05, 0.08, 0.15))
	draw_rect(Rect2(x - 2.0, box.position.y - 2.5, 4.0, box.size.y + 5.0), Color.WHITE)
	var tone := Color.WHITE
	if v.burning or v.feels != 0:
		tone = tone.lerp(Color("ff8a5a") if Progress.warmth > Rules.NORMAL else Color("8fd0ff"), blink)
	_text(Vector2(WIDTH + 8.0, ROW * 2.0 + 14.0), "%.1f°C  ·  vòng %d" % [Progress.warmth, Progress.ring_level], tone)


func _row(i: int, value: float, color: Color, text: String, ghost := 0.0, most := 100.0) -> void:
	var box := Rect2(24, i * ROW + 2.0, WIDTH - 24.0, 13.0)
	draw_rect(box.grow(1.5), Color(0.93, 0.96, 1.0, 0.9))
	draw_rect(box, Color(0.05, 0.08, 0.15, 0.95))
	if ghost > value:
		draw_rect(Rect2(box.position, Vector2(box.size.x * ghost / most, box.size.y)), Color(1, 0.85, 0.8, 0.8))
	draw_rect(Rect2(box.position, Vector2(box.size.x * clampf(value / most, 0.0, 1.0), box.size.y)), color)
	_text(Vector2(WIDTH + 8.0, i * ROW + 14.0), text, Color.WHITE)


func _text(at: Vector2, text: String, color: Color) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 6, Color(0.03, 0.06, 0.12, 0.85))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, color)


func _shape(points: Array, down: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for p: Vector2 in points:
		pts.append(p + Vector2(0, down))
	draw_colored_polygon(pts, color)


func _heart(at: Vector2, color: Color) -> void:
	for s: float in [-1.0, 1.0]:
		draw_circle(at + Vector2(s * 3.6, -2.0), 4.4, color, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-7.6, 0.2), at + Vector2(7.6, 0.2), at + Vector2(0, 8.5)]), color)
