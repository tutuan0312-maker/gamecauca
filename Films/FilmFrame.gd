class_name FilmFrame
extends CanvasLayer
## Khung hình rạp dùng chung cho mọi đoạn phim: hai dải đen, phụ đề chạy chữ, chữ lớn, chớp sáng, màn che, lời nhắc bỏ qua.

var hint := ""                ## lời nhắc nhỏ ở góc dưới bên phải
var bars := 1.0               ## dải đen: 0 = ẩn, 1 = khép đủ
var title_drop := 0.0         ## chữ lớn nằm thấp hơn giữa màn hình bao nhiêu
var lids := 0.0               ## mí mắt: 1 = nhắm hẳn
var veil := 0.0               ## 0..1, màn che toàn màn hình
var veil_color := Color.BLACK

var _open := 0.0
var _top := ColorRect.new()
var _low := ColorRect.new()
var _veil := ColorRect.new()
var _flash := ColorRect.new()
var _words := UiKit.label("", 27, Color(0.96, 0.97, 1.0), true)
var _title := UiKit.label("", 74, UiKit.GOLD, true)
var _under := UiKit.label("", 24, Color.WHITE, true)
var _ask := KeyPrompt.new()
var _hint := UiKit.label("", 15, Color(1, 1, 1, 0.5))
var _typed := 0.0
var _words_left := 0.0
var _title_left := 0.0
var _flash_time := 1.0
var _light := 0.0


func _init() -> void:
	layer = 20


func _ready() -> void:
	for r: ColorRect in [_veil, _flash]:
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(1, 1, 1, 0)
	_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_low.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	for c: Control in [_veil, _flash, _top, _low, _words, _title, _under, _hint]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	for r: ColorRect in [_top, _low]:
		r.color = Color.BLACK
	for l: Label in [_words, _title, _under]:
		l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08, 0.85))
		l.add_theme_constant_override("outline_size", 8)
		l.grow_horizontal = Control.GROW_DIRECTION_BOTH
		l.grow_vertical = Control.GROW_DIRECTION_BOTH
	# Lời hỏi có phím bấm nằm trên dải đen phía dưới.
	var row := CenterContainer.new()
	row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -84.0
	row.offset_bottom = -10.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	row.add_child(_ask)
	_words.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_title.set_anchors_preset(Control.PRESET_CENTER)
	_under.set_anchors_preset(Control.PRESET_CENTER)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_process(0.0)


## Phụ đề, chữ hiện dần.
func say(text: String, time := 4.0) -> void:
	_words.text = text
	_words.visible_characters = 0
	_typed = 0.0
	_words_left = time


## Hỏi người xem bấm phím nào; "" là thôi hỏi.
func ask(text: String) -> void:
	_ask.text = text


## Chữ lớn giữa màn hình.
func title(text: String, under := "", time := 3.5, color := UiKit.GOLD) -> void:
	_title.text = text
	_title.add_theme_color_override("font_color", color)
	_under.text = under
	_title_left = time


func flash(time := 0.5, color := Color.WHITE) -> void:
	_flash_time = time
	_flash.color = color
	_light = 0.35 if Settings.calm else 1.0


func _process(delta: float) -> void:
	_open = move_toward(_open, bars, delta * 2.2)
	var tall := lerpf(92.0 * smoothstep(0.0, 1.0, _open), get_viewport().get_visible_rect().size.y * 0.5 + 2.0, lids)
	_top.offset_bottom = tall
	_low.offset_top = -tall
	_veil.color = Color(veil_color, veil)
	_light = move_toward(_light, 0.0, delta / _flash_time)
	_flash.color.a = _light * _light
	_words_left -= delta
	_typed += delta * 34.0
	var before := _words.visible_characters
	_words.visible_characters = mini(int(_typed), _words.text.length())
	if _words.visible_characters / 3 != before / 3 and _words.visible_characters > 0:
		Sound.ui("ui_type", -9.0)
	_words.modulate.a = smoothstep(0.0, 0.5, _words_left)
	_words.offset_top = -tall - 56.0
	_words.offset_bottom = -tall - 14.0
	for l: Label in [_words, _title, _under]:
		l.offset_left = 0.0
		l.offset_right = 0.0
	_hint.offset_left = -26.0
	_hint.offset_top = -14.0
	_title_left -= delta
	for l: Label in [_title, _under]:
		l.modulate.a = move_toward(l.modulate.a, float(_title_left > 0.0), delta * 2.0)
	_title.offset_top = title_drop - 40.0
	_title.offset_bottom = title_drop + 40.0
	_under.offset_top = title_drop + 48.0
	_under.offset_bottom = title_drop + 88.0
	_hint.text = hint
	_hint.offset_right = -26.0
	_hint.offset_bottom = -14.0
