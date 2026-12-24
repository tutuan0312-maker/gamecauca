class_name ScreenFx
extends CanvasLayer
## Lớp phủ trên mặt kính mũ (thấy ở cả hai góc nhìn) và dòng báo sự kiện.

const KEYS := ["drops", "frost", "dust", "blur", "tear", "heat", "edge", "hurt", "dim", "shades"]

var levels := {}   ## mức mong muốn của từng hiệu ứng, 0..1
var shown := {}    ## mức đang hiện, đuổi theo dần

var _glass := ColorRect.new()
var _mat := ShaderMaterial.new()
var _title := UiKit.label("", 34, Color.WHITE, true)
var _hint := UiKit.label("", 18, UiKit.SOFT, true)
var _bar := ProgressBar.new()
var _title_time := 0.0
var words := VBoxContainer.new()  ## các dòng chữ, ảnh chụp thì bỏ ra


func _ready() -> void:
	layer = 0
	_mat.shader = preload("res://Shaders/ScreenFxShader.gdshader")
	_glass.material = _mat
	_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glass)
	for key: String in KEYS:
		levels[key] = 0.0
		shown[key] = 0.0
	var box := words
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	box.offset_top = 112
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	for l: Label in [_title, _hint]:
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.12, 0.85))
		l.add_theme_constant_override("outline_size", 9)
		box.add_child(l)
	_bar.custom_minimum_size = Vector2(320, 16)
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_bar)
	_bar.hide()


func say(title: String, hint: String, time := 5.0) -> void:
	_title.text = title
	_hint.text = hint
	_title_time = time


## Thanh tiến độ khi bấm Space liên tục; số âm thì ẩn.
func progress(value: float) -> void:
	_bar.visible = value >= 0.0
	_bar.value = maxf(value, 0.0)


func _process(delta: float) -> void:
	_title_time -= delta
	for l: Label in [_title, _hint]:
		l.modulate.a = move_toward(l.modulate.a, 1.0 if _title_time > 0.0 else 0.0, delta * 2.5)
	var most := 0.0
	for key: String in KEYS:
		var want: float = levels[key]
		if key == "tear" and Settings.calm:
			want *= 0.25
		shown[key] = lerpf(shown[key], want, 1.0 - exp((-14.0 if key == "hurt" else -9.0 if key == "shades" else -2.2) * delta))
		most = maxf(most, shown[key])
		_mat.set_shader_parameter(key, shown[key])
	_glass.visible = most > 0.012
	if _glass.visible:
		var view := get_viewport().get_visible_rect().size
		_mat.set_shader_parameter("aspect", view.x / view.y)


func set_look(dust_color: Color, bright: float) -> void:
	_mat.set_shader_parameter("dust_color", dust_color)
	_mat.set_shader_parameter("bright", bright)
