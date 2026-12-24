class_name ThermoBar
extends Control
## Nhiệt kế đứng cạnh mini map. Số liệu lấy từ SolarSystem.temperature_at().

const HEIGHT := 184.0
const WIDTH := 14.0
const BULB := 13.0

var value := 20.0

var _game: SolarSystem
var _label := UiKit.label("", 17, Color.WHITE)
var _colors := Gradient.new()


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 26 + MiniMap.SIZE + 16
	offset_right = offset_left + 90
	offset_top = -MiniMap.SIZE - 40
	offset_bottom = -44
	_colors.offsets = PackedFloat32Array([0.0, 0.30, 0.46, 0.60, 0.78, 1.0])
	_colors.colors = PackedColorArray([Color("6a7dff"), Color("5cc8ff"), Color("7fe3a0"), Color("ffd257"), Color("ff7a35"), Color("ff2f2a")])
	UiKit.rim(_label)
	add_child(_label)
	value = _game.temperature_at(_game.player.global_position)


## Đổi độ C thành mức cột 0..1. Giãn rộng quanh 0 độ vì phần lớn hành tinh nằm ở đó.
static func level(celsius: float) -> float:
	return clampf(inverse_lerp(asinh(-160.0 / 40.0), asinh(500.0 / 40.0), asinh(celsius / 40.0)), 0.0, 1.0)


func _process(delta: float) -> void:
	if _game == null:
		return
	modulate.a = 1.0 - _game.player.zoom
	var body: Node3D = _game.ship if _game.player.piloting else _game.player
	value = lerpf(value, _game.temperature_at(body.global_position), 1.0 - exp(-2.0 * delta))
	_label.text = "%d°C" % roundi(value)
	queue_redraw()


func _draw() -> void:
	var x := BULB + 1.0
	var bottom := HEIGHT + 6.0
	var dark := Color(0.05, 0.08, 0.15, 0.82)
	var white := Color(0.93, 0.96, 1.0, 0.95)
	var fill := level(value)
	var color := _colors.sample(fill)
	# Vỏ thuỷ tinh.
	for layer: Array in [[2.5, white], [0.0, dark]]:
		var grow: float = layer[0]
		draw_circle(Vector2(x, 8.0), WIDTH * 0.5 + grow, layer[1], true, -1.0, true)
		draw_rect(Rect2(x - WIDTH * 0.5 - grow, 8.0, WIDTH + grow * 2.0, bottom - 8.0), layer[1])
		draw_circle(Vector2(x, bottom), BULB + grow, layer[1], true, -1.0, true)
	var top := lerpf(bottom - BULB, 9.0, fill)
	draw_circle(Vector2(x, bottom), BULB - 3.0, color, true, -1.0, true)
	draw_rect(Rect2(x - 4.0, top, 8.0, bottom - top), color)
	draw_circle(Vector2(x, top), 4.0, color, true, -1.0, true)
	# Vạch 0 độ.
	var zero := lerpf(bottom - BULB, 9.0, level(0.0))
	draw_line(Vector2(x + 10.0, zero), Vector2(x + 17.0, zero), white, 2.0)
	draw_string_outline(get_theme_default_font(), Vector2(x + 20.0, zero + 4.0), "0°", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 5, Color(0.03, 0.06, 0.12, 0.85))
	draw_string(get_theme_default_font(), Vector2(x + 20.0, zero + 4.0), "0°", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.75))
	var y := clampf(top - 12.0, 0.0, bottom - 34.0)
	if absf(y + 12.0 - zero) < 18.0:
		y = zero - 32.0 if top < zero else zero + 8.0
	_label.position = Vector2(x + 14.0, y)
