class_name ThreatSign
extends Control
## Cảnh báo chung cho mọi con vật, ở giữa phía trên màn hình: mờ là có con đang rình, đỏ và đập nhanh là sắp bị đánh.
## Không cho biết con nào, từ hướng nào hay đánh vào đâu. Con vật gọi feel() ở mỗi khung hình nó còn đe doạ.

const TOP := 34.0
const ASIDE := 250.0  ## đang hiện thanh khu khó thì né sang trái chừng này

var level := 0        ## 0 yên, 1 đang rình, 2 sắp đánh

var _next := 0
var _show := 0.0
var _hot := 0.0
var _pop := 0.0       ## vừa bắt đầu lấy đà thì phồng lên một cái
var _clock := 0.0
var _shift := 0.0
var _zone_bar: ZoneBar


func setup(zone_bar: ZoneBar) -> void:
	_zone_bar = zone_bar
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	process_priority = 20  # sau mọi con vật


func feel(how: int) -> void:
	_next = maxi(_next, how)


func _process(delta: float) -> void:
	if _next == 2 and level < 2:
		Sound.play("seen")
		_pop = 1.0
	level = _next
	_next = 0
	_clock += delta
	_pop = move_toward(_pop, 0.0, delta * 4.0)
	_show = move_toward(_show, 1.0 if level == 2 else 0.5 if level == 1 else 0.0, delta * (8.0 if level == 2 else 1.6))
	_hot = move_toward(_hot, float(level == 2), delta * (12.0 if level == 2 else 2.5))
	_shift = move_toward(_shift, float(_zone_bar.visible), delta * 4.0)
	visible = _show > 0.0
	if visible:
		queue_redraw()


## Đĩa tối có ba vết vuốt. Lúc nguy thì to hơn và có vành đỏ, nên không phân biệt được màu vẫn nhận ra.
func _draw() -> void:
	var at := Vector2(-ASIDE * _shift, TOP)
	var beat := 0.0 if Settings.calm else 0.5 + 0.5 * sin(_clock * 20.0)
	var r := 17.0 + 6.0 * _hot + 2.0 * _hot * beat + 5.0 * _pop
	var tone := Color("e8c9a0").lerp(Color("ff4632"), _hot)
	draw_circle(at, r + 3.0, Color(0.04, 0.05, 0.10, 0.78 * _show), true, -1.0, true)
	draw_arc(at, r + 3.0, 0.0, TAU, 40, Color(tone, _show * (0.6 + 0.4 * _hot)), 2.0 + 2.0 * _hot, true)
	for i in 3:
		var x := (i - 1) * r * 0.42
		var long := r * (0.62 if i == 1 else 0.48)
		var a := at + Vector2(x + long * 0.28, -long)
		var b := at + Vector2(x - long * 0.28, long)
		var side := (b - a).orthogonal().normalized() * r * 0.13
		var mid := a.lerp(b, 0.35)
		draw_colored_polygon(PackedVector2Array([a, mid + side, b, mid - side]), Color(tone.lightened(0.25 * _hot * beat), _show))
