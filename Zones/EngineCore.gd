class_name EngineCore
extends HardZone
## Xác Tàu: lò phản ứng còn chạy. Tia đỏ sát sàn phải nhảy qua, tia tím trên cao quét trúng người đang nhảy.
## Mỗi đèn thắp lên, các tia quay nhanh hơn.

const LONG := 28.5
const LOW_AT := 0.45   ## độ cao tia đỏ
const HIGH_AT := 3.3   ## độ cao tia tím
const PACE: Array[float] = [0.40, 0.50, 0.60, 0.72]   ## radian/giây theo số đèn đã thắp
const HURT := 15.0

var beams: Array[Dictionary] = []   ## {node, high, off, need, on}
var turn := 0.0

var _core: Array[MeshInstance3D] = []


func make() -> void:
	set_entry(spot(0.0, 32.5))
	_reactor()
	for a: Vector2 in [Vector2(75, 23), Vector2(200, 17), Vector2(320, 11)]:
		add_lamp(at_deg(a))
	add_chest(at_deg(Vector2(30, 5.8)), 0.4)
	for b: Array in [[false, 0.0, 0], [false, PI, 0], [false, PI * 0.5, 1], [false, PI * 1.5, 2], [true, 0.7, 0], [true, 0.7 + PI, 0], [true, 0.7 + PI * 0.5, 2], [true, 0.7 + PI * 1.5, 3]]:
		var node := _beam_mesh(HIGH_AT if b[0] else LOW_AT, Color(1.5, 0.5, 3.0) if b[0] else Color(3.2, 0.55, 0.35))
		beams.append({node = node, high = b[0], off = b[1], need = b[2], on = 0.0})


func _reactor() -> void:
	var lp := LowPoly.new(14)
	lp.grad = 0.2
	lp.cone(Vector3(0, -1.0, 0), 3.4, 2.9, 1.9, 12, "5b5560")
	lp.cone(Vector3(0, 0.9, 0), 1.7, 1.7, 5.6, 10, "3f3b46")
	lp.cone(Vector3(0, 6.3, 0), 2.6, 3.1, 1.2, 12, "5b5560")
	lp.cone(Vector3(0, 7.5, 0), 3.1, 0.6, 2.2, 12, "716a76")
	for i in 6:
		var a := TAU * i / 6.0
		lp.tube([Vector3(cos(a) * 2.7, 0.5, sin(a) * 2.7), Vector3(cos(a) * 2.3, 3.6, sin(a) * 2.3), Vector3(cos(a) * 2.7, 6.8, sin(a) * 2.7)], 0.22, 0.22, 6, "8a4a30")
	solid(lp, upright(spot(0.0, 0.0)))
	for i in 3:
		var ring := LowPoly.new(i + 2)
		ring.glow = 0.9
		ring.cone(Vector3(0, -0.22, 0), 1.95, 1.95, 0.44, 12, "ff7a4a" if i == 0 else "a05cff")
		var mi := _mesh(ring, self, true)
		mi.transform = upright(spot(0.0, 0.0, 1.7 + i * 1.7))
		_core.append(mi)


## Tia uốn theo độ cong hành tinh nên luôn cách sàn một khoảng không đổi.
func _beam_mesh(h: float, color: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var lp := LowPoly.new(2)
	var pts: Array = []
	for i in 9:
		pts.append(spot(0.0, lerpf(1.6, LONG, i / 8.0), h))
	lp.tube(pts, 0.15, 0.15, 6, "ffffff")
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func tick(delta: float) -> void:
	turn += PACE[lit] * delta / ease_time()
	var at := polar(p.global_position)
	var tall := high(p.global_position)
	var near := 99.0  # tia gần nhất cách bao xa, để nghe nó quét qua
	for b in beams:
		b.on = move_toward(b.on, 1.0 if not opened and not calm and lit >= b.need else 0.0, delta / 1.6)
		var a: float = b.off + (turn if not b.high else -turn * 0.7)
		b.node.basis = Basis(center, a)
		b.node.visible = b.on > 0.0
		b.node.material_override.albedo_color.a = b.on * (0.85 + 0.15 * sin(time * 30.0))
		if b.on < 1.0 or not inside or at.y > LONG or at.y < 3.0:
			continue
		var off := absf(wrapf(at.x - a, -PI, PI)) * at.y
		near = minf(near, off)
		var touch := tall < LOW_AT + 0.2 if not b.high else tall > HIGH_AT - 1.95 and tall < HIGH_AT + 0.2
		if off < 0.5 and touch:
			var way := center.cross(p.global_position).normalized() * (1.0 if not b.high else -1.0)
			if _grace <= 0.0:
				Sound.play("zap")
			harm(HURT, "trúng tia lõi động cơ", way * 6.0 + p.up_direction * 2.5, 0.35)
	if inside and not opened:
		Sound.keep("rays", smoothstep(14.0, 1.0, near), 1.0 + 0.12 * lit, p.global_position)
		if fposmod(time, 6.0) < delta:
			Sound.play("alarm", -8.0)
	for i in _core.size():
		_core[i].material_override.set_shader_parameter("glow_energy", (0.6 + 0.5 * sin(time * (3.0 + lit * 2.0) - i * 1.3)) if not opened else 0.0)
