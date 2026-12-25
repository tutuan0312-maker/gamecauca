class_name KeyPrompt
extends Control
## Lời nhắc phím bấm: tên phím nằm trong lời ("F: lên tàu") được vẽ thành một phím nổi, bấm thì lún xuống.
## Tự hiện và mờ dần, đi ngang mép vùng tương tác không bị nhấp nháy.

const CLICK := "chuột\u00a0trái"  ## viết liền bằng dấu cách cứng để cả cụm nằm trong một phím
const KEYS := "^(WASD|F|G|W|S|T|P|Q|E|R|V|C|M|J|H|B|Z|~|chuột\u00a0trái|Space|Ctrl|Shift|Tab|Esc|Enter|[0-9]-[0-9])([:.,…]?)$"
const TALL := 46.0
const SIZE := 19
const LEFT := 520.0  ## từ đây sang trái ở đáy màn hình là bản đồ và các thang đo
const HOLD := 0.12   ## lời nhắc phải trống chừng này giây mới bắt đầu mờ

var text := "":
	set(value):
		if value == text:
			return
		text = value
		if value != "":
			_lay_out(value)
			show()

var _parts: Array[Dictionary] = []  ## {key, text, at, wide}
var _shown := ""
var _level := 0.0
var _empty := 0.0
var _match := RegEx.create_from_string(KEYS)
var _font := FontVariation.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font.base_font = ThemeDB.fallback_font
	_font.variation_embolden = 0.35
	hide()


func _process(delta: float) -> void:
	_empty = 0.0 if text != "" else _empty + delta
	_level = move_toward(_level, 1.0 if _empty < HOLD else 0.0, delta * 7.0)
	modulate.a = _level
	if _level <= 0.0:
		_shown = ""
		hide()
	if visible:
		queue_redraw()


func _wide(what: String, size := SIZE) -> float:
	return _font.get_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _lay_out(value: String) -> void:
	_shown = value
	_parts.clear()
	var x := 20.0
	var run := ""
	for segment in value.split("   ·   "):
		if not _parts.is_empty() or run != "":
			x = _flush(run, x)
			run = ""
			_parts.append({key = false, text = "", at = x + 13.0, wide = 0.0})
			x += 28.0
		for word in segment.split(" ", false):
			var hit := _match.search(word)
			if hit == null:
				run += word + " "
				continue
			x = _flush(run, x)
			run = ""
			var wide := maxf(_wide(hit.get_string(1), 17) + 20.0, 32.0)
			_parts.append({key = true, text = hit.get_string(1), at = x, wide = wide, code = OS.find_keycode_from_string({"Esc": "Escape", "~": "QuoteLeft"}.get(hit.get_string(1), hit.get_string(1)))})
			x += wide + 9.0
	x = _flush(run, x)
	custom_minimum_size = Vector2(x + 11.0, TALL)
	reset_size()


func _flush(run: String, x: float) -> float:
	run = run.strip_edges()
	if run == "":
		return x
	_parts.append({key = false, text = run, at = x, wide = _wide(run)})
	return x + _wide(run) + 9.0


## Lời nhắc dài mà nằm giữa thì đè lên thang trọng lực, nên dịch sang phải vừa đủ.
func _start() -> float:
	var wide := custom_minimum_size.x
	var x := (size.x - wide) * 0.5
	var view := get_viewport_rect().size
	if global_position.y < view.y - 340.0:
		return x
	return x + maxf(minf(LEFT - global_position.x - x, view.x - 16.0 - wide - global_position.x - x), 0.0)


func _draw() -> void:
	var start := _start()
	var back := UiKit.panel(0.66, 14, 0)
	back.set_border_width_all(1)
	back.border_color = Color(1, 1, 1, 0.12)
	draw_style_box(back, Rect2(Vector2(start, 0), custom_minimum_size))
	draw_set_transform(Vector2(start, 0))
	for p in _parts:
		if not p.key:
			if p.text == "":
				draw_line(Vector2(p.at, 14), Vector2(p.at, TALL - 14), Color(1, 1, 1, 0.25), 1.5)
			else:
				draw_string(_font, Vector2(p.at, 30), p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, Color(0.93, 0.96, 1.0))
			continue
		var down: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) if p.text == CLICK else p.code != KEY_NONE and Input.is_physical_key_pressed(p.code)
		var sink := 3.0 if down else 0.0
		var side := UiKit.panel(1.0, 8, 0)
		side.bg_color = Color("8f5418")
		draw_style_box(side, Rect2(p.at, 8.0 + sink, p.wide, 30.0 - sink))
		var face := UiKit.panel(1.0, 8, 0)
		face.bg_color = Color("ffc873") if not down else Color("e9a04c")
		face.border_width_top = 2
		face.border_color = Color("ffe9bd")
		draw_style_box(face, Rect2(p.at, 8.0 + sink, p.wide, 26.0))
		draw_string(_font, Vector2(p.at, 27.0 + sink), p.text, HORIZONTAL_ALIGNMENT_CENTER, p.wide, 17, Color("3a2106"))
