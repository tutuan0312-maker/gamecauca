class_name UiKit
extends RefCounted
## Bộ giao diện dùng chung: màu, chữ, bảng, nút bấm. install() đổi kiểu mặc định của mọi nút, công tắc, thanh trượt.

const GOLD := Color(1, 0.76, 0.42)
const SOFT := Color(0.74, 0.83, 0.95)
const MINT := Color("9ff5d8")  ## màu chữ của số gemi


## Tên game, viết hoa để làm tiêu đề. Đổi tên thì sửa config/name trong project.godot.
static func game_name() -> String:
	return String(ProjectSettings.get_setting("application/config/name")).to_upper()


## Gọi một lần lúc mở game, trước khi có giao diện nào.
static func install() -> void:
	var t := ThemeDB.get_default_theme()
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.45
	var blue := {
		normal = Icons.key("35689f", "1f4270", "0e203a"),
		hover = Icons.key("4a8bcb", "2a5c93", "0e203a", 0.4, 0.0, "ffc26b"),
		pressed = Icons.key("234c7d", "2c5f97", "0e203a", 0.15, 4.0),
		disabled = Icons.key("2a3448", "222b3d", "151c2a", 0.08, 0.0, "", 0.75),
	}
	var gold := {
		normal = Icons.key("ffe09a", "f0a64a", "8f5418", 0.5),
		hover = Icons.key("fff0c0", "ffbd62", "8f5418", 0.8, 0.0, "ffffff"),
		pressed = Icons.key("e09a44", "f2b45e", "8f5418", 0.3, 4.0),
		disabled = blue.disabled,
	}
	var quiet := {
		normal = Icons.key("1b2a44", "16233a", "0b1424", 0.14),
		hover = Icons.key("2f4a74", "233b60", "0b1424", 0.35, 0.0, "ffc26b"),
		pressed = Icons.key("15223a", "1c2d4a", "0b1424", 0.1, 4.0),
		disabled = blue.disabled,
	}
	# "Chosen": nút chọn một trong nhiều, đang chọn thì sáng xanh ngọc và lún xuống.
	var chosen := {normal = quiet.normal, hover = quiet.hover, disabled = blue.disabled, pressed = Icons.key("2fae8c", "1f8a77", "0b3a38", 0.4, 4.0, "9ff5d8")}
	for kind: Array in [["Button", blue, Color.WHITE], ["OptionButton", quiet, Color.WHITE], ["Primary", gold, Color("3a2106")], ["Quiet", quiet, SOFT], ["Chosen", chosen, SOFT]]:
		var type: String = kind[0]
		if type in ["Primary", "Quiet", "Chosen"]:
			t.set_type_variation(type, "Button")
		var looks: Dictionary = kind[1]
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			t.set_stylebox(state, type, _plate(looks[state], state == "pressed"))
		t.set_stylebox("hover_pressed", type, _plate(looks.pressed, true))
		t.set_stylebox("focus", type, StyleBoxEmpty.new())
		var ink: Color = kind[2]
		var lit := Color.WHITE if type != "Primary" else ink
		for state: Array in [["font_color", ink], ["font_hover_color", lit], ["font_focus_color", lit], ["font_pressed_color", lit], ["font_hover_pressed_color", lit], ["font_disabled_color", Color(0.55, 0.61, 0.71)]]:
			t.set_color(state[0], type, state[1])
			t.set_color("icon_normal_color" if state[0] == "font_color" else state[0].replace("font", "icon"), type, state[1])
		t.set_font("font", type, bold)
		t.set_font_size("font_size", type, 17)
		t.set_constant("h_separation", type, 11)
		t.set_constant("icon_max_width", type, 22)
	t.set_icon("arrow", "OptionButton", Icons.line("list", "ffffff", 9))
	for on: bool in [true, false]:
		t.set_icon("checked" if on else "unchecked", "CheckButton", Icons.toggle(on))
		t.set_icon("checked_disabled" if on else "unchecked_disabled", "CheckButton", Icons.toggle(on, true))
	for state: String in ["normal", "pressed", "hover", "hover_pressed", "disabled", "focus"]:
		var s := panel(0.0, 10, 8)
		if state in ["hover", "hover_pressed", "focus"]:
			s.bg_color = Color(1, 1, 1, 0.07)
		t.set_stylebox(state, "CheckButton", s)
	t.set_constant("icon_max_width", "CheckButton", 52)
	t.set_constant("h_separation", "CheckButton", 14)
	t.set_color("font_hover_color", "CheckButton", GOLD)
	t.set_color("font_hover_pressed_color", "CheckButton", GOLD)
	t.set_color("font_pressed_color", "CheckButton", Color.WHITE)
	for k: String in ["slider", "grabber_area", "grabber_area_highlight"]:
		var s := panel(1.0, 5, 0)
		s.bg_color = Color("14213a") if k == "slider" else Color("4a8bcb") if k == "grabber_area" else GOLD
		s.content_margin_top = 5
		s.content_margin_bottom = 5
		t.set_stylebox(k, "HSlider", s)
	t.set_icon("grabber", "HSlider", Icons.knob(false))
	t.set_icon("grabber_highlight", "HSlider", Icons.knob(true))
	var field := panel(1.0, 12, 12)
	field.bg_color = Color("101b30")
	field.set_border_width_all(2)
	field.border_color = Color("35689f")
	t.set_stylebox("normal", "LineEdit", field)
	var live := field.duplicate()
	live.border_color = GOLD
	t.set_stylebox("focus", "LineEdit", live)
	var menu := panel(0.98, 12, 8)
	menu.set_border_width_all(2)
	menu.border_color = Color("35689f")
	t.set_stylebox("panel", "PopupMenu", menu)
	t.set_stylebox("panel", "TooltipPanel", panel(0.96, 10, 10))
	for k: String in ["grabber", "grabber_highlight", "grabber_pressed", "scroll"]:
		var s := panel(1.0, 5, 0)
		s.bg_color = Color("101b30") if k == "scroll" else Color("4a7fb5") if k == "grabber" else GOLD
		s.content_margin_left = 5
		s.content_margin_right = 5
		t.set_stylebox(k, "VScrollBar", s)


static func _plate(face: Texture2D, down: bool) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = face
	s.set_texture_margin_all(20)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 11 if down else 8
	s.content_margin_bottom = 8 if down else 11
	return s


## Nút bấm có biểu tượng. kind: "" (xanh), "Primary" (vàng, việc chính), "Quiet" (chìm), "Chosen" (chọn một trong nhiều).
static func button(text: String, icon := "", kind := "", tall := 46) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = kind
	b.custom_minimum_size.y = tall
	if icon != "":
		b.icon = Icons.gemi() if icon == "gemi" else Icons.line(icon)
	if icon == "gemi":
		plain_icon(b)
		b.add_theme_constant_override("icon_max_width", 30)
		b.add_theme_constant_override("h_separation", 8)
	lively(b)
	return b


## Biểu tượng có màu sẵn: nút không nhuộm lại.
static func plain_icon(b: Button) -> void:
	for state: String in ["normal", "hover", "focus", "pressed", "hover_pressed"]:
		b.add_theme_color_override("icon_%s_color" % state, Color.WHITE)
	b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.45))


## Rê chuột tới đâu nút sáng tới đó, giống hệt khi chọn bằng bàn phím; bấm thì nảy nhẹ.
static func lively(b: BaseButton) -> void:
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			Sound.ui("ui_move")
			b.grab_focus())
	b.focus_entered.connect(func() -> void:
		if ["ui_up", "ui_down", "ui_left", "ui_right", "ui_focus_next", "ui_focus_prev"].any(Input.is_action_pressed):
			Sound.ui("ui_move"))
	b.pressed.connect(func() -> void:
		var id: String = b.get_meta("sound", "ui_toggle" if b is CheckButton else "ui_click")
		if id != "":
			Sound.ui(id))
	if b is not Button or b is CheckButton or b is OptionButton:
		return
	var glow := func(on: bool) -> void:
		if on and not b.disabled:
			b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover"))
		else:
			b.remove_theme_stylebox_override("normal")
	b.focus_entered.connect(glow.bind(true))
	b.focus_exited.connect(glow.bind(false))


## Nút đóng của mỗi trang trong menu.
static func back_button(text := "Quay lại", icon := "back") -> Button:
	return noisy(button(text, icon, "Quiet"), "ui_back")


## Nút kêu tiếng khác thường lệ; "" là để chỗ khác lo tiếng.
static func noisy(b: Button, sound: String) -> Button:
	b.set_meta("sound", sound)
	return b


static func panel(alpha := 0.88, radius := 14, margin := 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.05, 0.08, 0.15, alpha)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


## Đồ trên màn hình lúc đang chơi không được nuốt cú bấm chuột, vì chuột trái là quăng câu.
static func deaf(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in node.get_children():
		deaf(c)


## Nền thẻ nằm trong một bảng lớn.
static func card(margin := 10, border := Color(1, 1, 1, 0.07)) -> StyleBoxFlat:
	var s := panel(1.0, 12, margin)
	s.bg_color = Color("131f35")
	s.set_border_width_all(2)
	s.border_color = border
	return s


static func label(text: String, size := 16, color := Color.WHITE, center := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Viền tối quanh chữ, để đọc được cả trên nền tuyết trắng.
static func rim(l: Label, wide := 6) -> void:
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.12, 0.85))
	l.add_theme_constant_override("outline_size", wide)


static func picture(face: Texture2D, size: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = face
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.custom_minimum_size = Vector2(size, size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## Logo gemi kèm số lượng.
static func gemi(text: String, size := 22) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.add_child(picture(Icons.gemi(), size * 1.6))
	row.add_child(label(text, size, MINT))
	return row


## Một dòng chữ có biểu tượng ở đầu.
static func line(icon: String, text: String, color := SOFT, size := 16) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(picture(Icons.line(icon, color.to_html(false)), size * 1.25))
	var l := label(text, size, color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	return row


static func bar(color: Color, height := 16) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 1.0
	b.step = 0.0
	b.custom_minimum_size = Vector2(320, height)
	b.add_theme_stylebox_override("background", panel(0.75, height / 2, 0))
	var fill := panel(1.0, height / 2, 0)
	fill.bg_color = color
	b.add_theme_stylebox_override("fill", fill)
	return b
