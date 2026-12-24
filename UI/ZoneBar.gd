class_name ZoneBar
extends Control
## Dòng trạng thái ở giữa phía trên khi đang trong khu khó hoặc kịch bản ẩn: tên, các chấm đã xong, thanh đo và cảnh báo.

const WIDE := 420.0

var _game: SolarSystem
var _show := 0.0


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	offset_left = -WIDE * 0.5
	offset_right = WIDE * 0.5
	offset_top = 18
	offset_bottom = 110


func _process(delta: float) -> void:
	if _game == null:
		return
	_show = move_toward(_show, 1.0 if _site().showing() else 0.0, delta * 3.0)
	visible = _show > 0.0
	modulate.a = _show * (1.0 - _game.player.zoom)
	queue_redraw()


func _site() -> Site:
	return _game.planet.secret if _game.planet.secret.showing() else _game.planet.zone


func _draw() -> void:
	var zone := _site()
	if zone.info.is_empty():
		return
	var mid := WIDE * 0.5
	_text(20.0, zone.info.name, 19, Color.WHITE)
	for i in zone.pips():
		var at := Vector2(mid + (i - (zone.pips() - 1) * 0.5) * 30.0, 38.0)
		draw_circle(at, 8.5, Color(0.03, 0.06, 0.12, 0.8), true, -1.0, true)
		var done: bool = i < zone.lit
		draw_circle(at, 6.0, HardZone.DONE if done else HardZone.TODO if i == zone.lit else Color(0.40, 0.42, 0.50), true, -1.0, true)
		if done:
			# Dấu tích để người khó phân biệt xanh đỏ vẫn nhận ra.
			draw_polyline(PackedVector2Array([at + Vector2(-3.2, 0.2), at + Vector2(-0.8, 2.8), at + Vector2(3.4, -2.8)]), Color(0.02, 0.16, 0.08), 2.0, true)
	var down := 70.0
	if zone.meter >= 0.0:
		var box := Rect2(mid - 100.0, 56.0, 200.0, 10.0)
		draw_rect(box.grow(2.0), Color(0.93, 0.96, 1.0, 0.9))
		draw_rect(box, Color(0.05, 0.08, 0.15, 0.95))
		draw_rect(Rect2(box.position, Vector2(box.size.x * zone.meter, box.size.y)), Color("7fd08a").lerp(Color("ff4b3c"), smoothstep(0.3, 0.9, zone.meter)))
		var font := get_theme_default_font()
		draw_string_outline(font, Vector2(mid - 208.0, 66.0), zone.meter_name, HORIZONTAL_ALIGNMENT_RIGHT, 100, 14, 6, Color(0.03, 0.06, 0.12, 0.85))
		draw_string(font, Vector2(mid - 208.0, 66.0), zone.meter_name, HORIZONTAL_ALIGNMENT_RIGHT, 100, 14, UiKit.SOFT)
		down = 90.0
	if zone.alarm != "":
		_text(down, zone.alarm, 17, Color("ff8a6a").lerp(Color.WHITE, 0.4 + 0.4 * sin(Time.get_ticks_msec() * 0.008)))


func _text(y: float, text: String, size: int, color: Color) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, WIDE, size, 7, Color(0.03, 0.06, 0.12, 0.85))
	draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, WIDE, size, color)
