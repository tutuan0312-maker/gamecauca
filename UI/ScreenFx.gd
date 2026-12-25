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
var _scar := Control.new()        ## vết cào, vết cắn thoáng qua
var _scar_kind := ""
var _scar_time := 0.0
var words := VBoxContainer.new()  ## các dòng chữ, ảnh chụp thì bỏ ra


func _ready() -> void:
	layer = 0
	_mat.shader = preload("res://Shaders/ScreenFxShader.gdshader")
	_glass.material = _mat
	_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glass)
	_scar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scar.draw.connect(_draw_scar)
	_scar.hide()
	add_child(_scar)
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


## Vết trầy trên mặt kính mũ khi trúng đòn: "claw" là ba đường cào, "bite" là hai hàm răng. Mờ đi trong nửa giây.
func scar(kind: String) -> void:
	_scar_kind = kind
	_scar_time = 1.0
	_scar.scale.x = -1.0 if randf() < 0.5 else 1.0
	_scar.pivot_offset = _scar.size * 0.5
	_scar.show()


func _draw_scar() -> void:
	var mid := _scar.size * 0.5
	var fade := smoothstep(0.0, 0.7, _scar_time) * (0.45 if Settings.calm else 0.85)
	var grow := clampf((1.0 - _scar_time) * 7.0, 0.0, 1.0)
	var pale := Color(0.93, 0.97, 1.0, fade)
	var dark := Color(0.04, 0.06, 0.12, fade * 0.6)
	if grow < 0.05:
		return
	if _scar_kind == "claw":
		for i in 3:
			_scratch(mid + Vector2(230.0 - i * 165.0, -240.0 + i * 26.0), grow, 15.0, dark)
			_scratch(mid + Vector2(230.0 - i * 165.0, -240.0 + i * 26.0), grow, 9.0, pale)
		return
	for row: float in [-1.0, 1.0]:
		for i in 9:
			var off := i - 4.0
			var root := mid + Vector2(off * 62.0, row * (235.0 - off * off * 7.0))
			var tip := root - Vector2(off * 5.0, row * (118.0 - absf(off) * 13.0) * grow)
			_scar.draw_colored_polygon(PackedVector2Array([root + Vector2(-27, 0), root + Vector2(27, 0), tip - Vector2(0, row * 9.0)]), dark)
			_scar.draw_colored_polygon(PackedVector2Array([root + Vector2(-20, 0), root + Vector2(20, 0), tip]), pale)


## Một đường cào cong, phình ở giữa, nhọn hai đầu.
func _scratch(from: Vector2, grow: float, thick: float, tone: Color) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for j in 21:
		var k := j / 20.0
		var at := from + Vector2(-200.0, 450.0) * k * grow + Vector2(sin(k * PI) * 36.0, 0)
		var half := Vector2(0.92, 0.38) * (thick * sin(k * PI) + 0.4)
		left.append(at - half)
		right.append(at + half)
	right.reverse()
	_scar.draw_colored_polygon(left + right, tone)


func _process(delta: float) -> void:
	if _scar_time > 0.0:
		_scar_time -= delta * 1.8
		_scar.visible = _scar_time > 0.0
		_scar.queue_redraw()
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
