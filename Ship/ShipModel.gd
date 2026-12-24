class_name ShipModel
extends Node3D
## Tàu tên lửa bầu, dựng bằng khối. Khi bay nằm ngang, mũi quay về -Z. Khi đậu thì dựng đứng như một căn nhà nhỏ,
## mặt đất ở y = 0 và cửa quay về -Z (xem `upright`).
## Đặt file res://Models/ship.glb để thay bằng model khác.

## Miệng phụt của các động cơ nâng dưới bụng tàu.
const JETS: Array[Vector3] = [Vector3(-0.95, 0.55, -2.4), Vector3(0.95, 0.55, -2.4), Vector3(-2.75, 1.25, 1.6), Vector3(2.75, 1.25, 1.6)]
const AXIS := 2.1  ## độ cao trục thân khi nằm ngang
const TAIL := 4.5  ## từ tâm tới đế chân đáp

var power := 0.0  ## 0..1, độ mạnh của lửa động cơ
var lift := 0.0   ## 0..1, các động cơ phụ phụt thẳng xuống để nâng tàu

var upright := 0.0  ## 0 nằm ngang, 1 dựng đứng trên chân đáp

var _frame := Node3D.new()  ## cả thân tàu, xoay để dựng đứng
var _legs := MeshInstance3D.new()
var _camp := Node3D.new()
var _main := "f3efe6"    ## màu thân, đổi theo sơn tàu trong túi đồ
var _accent := "e8793e"
var _hull: MeshInstance3D
var _flames: Array[MeshInstance3D] = []
var _jets: Array[MeshInstance3D] = []
var _under: OmniLight3D
var _glow: OmniLight3D
var _hot: ShaderMaterial


func _ready() -> void:
	add_child(_frame)
	_build_legs()
	_build_camp()
	if ResourceLoader.exists("res://Models/ship.glb"):
		_frame.add_child(load("res://Models/ship.glb").instantiate())
	else:
		_dress()
		Progress.changed.connect(_dress)
	_hot = ShaderMaterial.new()
	_hot.shader = preload("res://Shaders/FlameShader.gdshader")
	_hot.render_priority = 30
	for x: float in [-2.75, 2.75, 0.0]:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.46 if x != 0.0 else 0.62
		cone.height = 1.0
		cone.radial_segments = 14
		cone.rings = 6
		var mi := MeshInstance3D.new()
		mi.mesh = cone
		mi.material_override = _hot
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.rotation.x = PI * 0.5
		mi.position = Vector3(x, AXIS, 3.6)
		_frame.add_child(mi)
		_flames.append(mi)
	for at: Vector3 in JETS:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.30
		cone.height = 1.0
		cone.radial_segments = 12
		cone.rings = 6
		var mi := MeshInstance3D.new()
		mi.mesh = cone
		mi.material_override = _hot
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.rotation.x = PI
		_frame.add_child(mi)
		_jets.append(mi)
	_under = OmniLight3D.new()
	_under.position = Vector3(0, -0.6, 0)
	_under.light_color = Color("7fd4ff")
	_under.omni_range = 11.0
	add_child(_under)
	_glow = OmniLight3D.new()
	_glow.position = Vector3(0, AXIS, 5.0)
	_glow.light_color = Color("7fd4ff")
	_glow.omni_range = 14.0
	_frame.add_child(_glow)


func _process(_delta: float) -> void:
	var turn := Basis(Vector3.RIGHT, upright * PI * 0.5)
	var heart := Vector3(0, AXIS, 0)
	_frame.transform = Transform3D(turn, heart + Vector3.UP * (TAIL - AXIS) * upright - turn * heart)
	_legs.visible = upright > 0.02
	_legs.scale = Vector3(1, 1, lerpf(0.45, 1.0, upright))
	_camp.visible = upright > 0.9
	_camp.scale = Vector3.ONE * smoothstep(0.9, 1.0, upright)
	var t := Time.get_ticks_msec() * 0.001
	for i in _flames.size():
		var f := _flames[i]
		var length := (0.25 + power * 5.5) * (1.0 + 0.10 * sin(t * 41.0 + i * 2.0))
		f.visible = power > 0.02
		f.scale = Vector3(1, length, 1)
		f.position.z = (3.7 if i < 2 else 3.85) + length * 0.5
	_glow.light_energy = power * 3.0
	for i in _jets.size():
		var length := (0.2 + lift * 2.6) * (1.0 + 0.13 * sin(t * 37.0 + i * 1.7))
		_jets[i].visible = lift > 0.03 and upright < 0.3
		_jets[i].scale = Vector3(1, length, 1)
		_jets[i].position = JETS[i] - Vector3(0, length * 0.5, 0)
	_under.light_energy = lift * 2.2


## Sơn lại tàu theo món đang chọn.
func _dress() -> void:
	var paint := Looks.worn("ship")
	var body: String = paint.get("main", "f3efe6")
	if _hull and body == _main:
		return
	_main = body
	_accent = paint.get("accent", "e8793e")
	_build_hull()


func _build_hull() -> void:
	var lp := LowPoly.new(4)
	lp.grad = 0.14
	# Thân tên lửa bầu, các vòng mặt cắt từ mũi tới đuôi [z, nửa rộng, nửa cao, tâm y].
	_loft(lp, [[-6.1, 0.30, 0.30, AXIS], [-5.0, 0.50, 0.50, AXIS]], 14, "5a4a5c")
	_loft(lp, [[-5.0, 0.58, 0.58, AXIS], [-4.0, 0.86, 0.86, AXIS]], 14, _main)
	_loft(lp, [[-4.0, 1.02, 1.02, AXIS], [-3.2, 1.36, 1.36, AXIS], [-2.3, 1.68, 1.68, AXIS]], 16, _main, _accent)
	_loft(lp, [[-2.3, 1.68, 1.68, AXIS], [-0.8, 1.96, 1.96, AXIS], [1.0, 2.08, 2.08, AXIS], [2.8, 1.96, 1.96, AXIS]], 16, _main)
	_loft(lp, [[2.8, 2.02, 2.02, AXIS], [3.4, 1.66, 1.66, AXIS]], 16, "4a4450")
	lp.tube([Vector3(0, AXIS, 3.3), Vector3(0, AXIS, 3.9)], 0.95, 0.72, 12, "4a4d57")
	_plug(lp, Vector3(0, AXIS, 3.75), Vector3.BACK, 0.78)
	for s: float in [-1.0, 1.0]:
		# Hai quả đẩy bầu bên sườn, gắn vào thân bằng khối nối.
		var x := s * 2.75
		lp.box(Vector3(s * 2.1, AXIS, 1.9), Vector3(0.9, 0.55, 1.7), "5d5666")
		lp.tube([Vector3(x, AXIS, 0.5), Vector3(x, AXIS, 1.8), Vector3(x, AXIS, 3.1)], 0.70, 0.78, 12, _main)
		lp.blob(Vector3(x, AXIS, 0.5), Vector3(0.71, 0.71, 1.0), _accent, 0.0, 12, 7)
		lp.tube([Vector3(x, AXIS, 2.3), Vector3(x, AXIS, 2.6)], 0.80, 0.81, 12, _accent)
		lp.tube([Vector3(x, AXIS, 3.05), Vector3(x, AXIS, 3.75)], 0.80, 0.52, 12, "4a4d57")
		_plug(lp, Vector3(x, AXIS, 3.62), Vector3.BACK, 0.58)
		# Vây đuôi.
		var root := Vector3(s * 0.25, AXIS + 1.9, 0.7)
		lp.tri(root, root + Vector3(s * 0.5, 1.5, 2.6), root + Vector3(0, -0.1, 2.2), Color(_accent).srgb_to_linear(), root + Vector3(s * -9.0, 0, 0))
		lp.tri(root, root + Vector3(s * 0.5, 1.5, 2.6), root + Vector3(0, -0.1, 2.2), Color(_accent).srgb_to_linear() * 0.8, root + Vector3(s * 9.0, 0, 0))
		# Cửa sổ tròn có đèn ấm bên trong.
		_porthole(lp, 0.65 * s, -1.2, 0.34)
		_porthole(lp, 1.15 * s, 0.5, 0.30)
		_porthole(lp, 2.30 * s, -1.35, 0.30)
	# Kính buồng lái ở phía trên khi bay.
	lp.blob(Vector3(0, AXIS + 1.15, -2.9), Vector3(0.62, 0.55, 1.15), "2b5872", 0.0, 12, 7)
	for at: Vector3 in JETS:
		lp.tube([at + Vector3(0, 0.55, 0), at + Vector3(0, 0.15, 0), at], 0.24, 0.32, 10, "4a4d57")
		_plug(lp, at + Vector3(0, 0.08, 0), Vector3.DOWN, 0.30)
	# Cửa vòm: khi đậu là lối vào nhà, khi bay là cửa bụng phát luồng sáng.
	_arch(lp, 1.15, 1.45, 4.35, -1.75, -2.10, "4a4450")
	lp.glow = 0.85
	_arch(lp, 0.80, 1.60, 4.05, -2.0, -2.13, "ffbf62")
	lp.glow = 0.0
	# Bàn và kệ nhỏ thấy qua cửa.
	lp.box(_stand(Vector3(0.36, 1.95, -2.14)), Vector3(0.62, 0.05, 0.62), "8a5632")
	lp.box(_stand(Vector3(-0.45, 2.75, -2.14)), Vector3(0.42, 0.05, 0.12), "8a5632")
	lp.glow = 0.75
	lp.blob(Vector3(-2.75, AXIS + 0.80, 1.6), Vector3.ONE * 0.13, "ff4030", 0.0, 6, 4)
	lp.blob(Vector3(2.75, AXIS + 0.80, 1.6), Vector3.ONE * 0.13, "40ff80", 0.0, 6, 4)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("gloss", 0.25)
	if _hull:
		_hull.queue_free()
	_hull = MeshInstance3D.new()
	_hull.mesh = lp.mesh(mat)
	_frame.add_child(_hull)


## Đổi một điểm của tàu đang đứng (y là độ cao, z âm là phía cửa) sang toạ độ lúc nằm ngang.
func _stand(at: Vector3) -> Vector3:
	return Vector3(at.x, AXIS + at.z, TAIL - at.y)


func _porthole(lp: LowPoly, around: float, z: float, r: float) -> void:
	var out := Vector3(sin(around), cos(around), 0)
	var far := lerpf(1.68, 2.06, smoothstep(-2.3, 1.0, z))
	var at := Vector3(0, AXIS, z) + out * far
	lp.tube([at - out * 0.15, at + out * 0.10], r + 0.10, r + 0.05, 12, "4a4450")
	lp.glow = 0.7
	lp.tube([at, at + out * 0.115], r, r - 0.03, 12, "ffc873")
	lp.blob(at + out * 0.08, Vector3.ONE * (r - 0.05), "ffc873", 0.0, 10, 6)
	lp.glow = 0.0


## Khối hình vòm dựng đứng: nửa rộng `half`, chân ở y0, đỉnh ở y1, dày từ z0 ra z1.
func _arch(lp: LowPoly, half: float, y0: float, y1: float, z0: float, z1: float, hex: String) -> void:
	var color := Color(hex).srgb_to_linear()
	var line: Array[Vector2] = [Vector2(-half, y0)]
	for i in 11:
		var a := PI * i / 10.0
		line.append(Vector2(-cos(a) * half, y1 - half + sin(a) * half))
	line.append(Vector2(half, y0))
	var heart := _stand(Vector3(0, (y0 + y1) * 0.5, z0 + 1.0))
	var mid := _stand(Vector3(0, (y0 + y1) * 0.5, z1))
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		var a1 := _stand(Vector3(a.x, a.y, z1))
		var b1 := _stand(Vector3(b.x, b.y, z1))
		lp.tri(a1, b1, mid, color, heart)
		lp.tri(a1, b1, _stand(Vector3(a.x, a.y, z0)), color * 0.8, mid)
		lp.tri(b1, _stand(Vector3(b.x, b.y, z0)), _stand(Vector3(a.x, a.y, z0)), color * 0.8, mid)


## Chân đáp, chỉ bung ra khi tàu dựng đứng.
func _build_legs() -> void:
	var lp := LowPoly.new(5)
	lp.grad = 0.14
	for a: float in [0.6, -0.6, PI - 0.6, PI + 0.6]:
		var out := Vector3(cos(a), sin(a), 0)
		var hub := Vector3(0, AXIS, 0)
		lp.tube([hub + out * 1.5 + Vector3(0, 0, 2.7), hub + out * 2.35 + Vector3(0, 0, 3.5), hub + out * 2.5 + Vector3(0, 0, TAIL - 0.15)], 0.20, 0.15, 7, "5d5666")
		lp.tube([hub + out * 2.5 + Vector3(0, 0, TAIL - 0.2), hub + out * 2.5 + Vector3(0, 0, TAIL + 0.5)], 0.45, 0.55, 9, "3f3a47")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	_legs.mesh = lp.mesh(mat)
	_frame.add_child(_legs)


## Đồ đạc quanh tàu khi đậu: thang, cột đèn, thùng hàng.
func _build_camp() -> void:
	var lp := LowPoly.new(6)
	lp.grad = 0.14
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.45, 1.65, -2.05), Vector3(s * 0.52, -0.6, -3.75)], 0.07, 0.07, 6, "7d5236")
	for i in 6:
		var k := (i + 0.6) / 6.0
		lp.box(Vector3(0, lerpf(1.60, -0.1, k), lerpf(-2.09, -3.37, k)), Vector3(1.0, 0.07, 0.24), "a06f45")
	var post := Vector3(3.5, 0, -2.6)
	lp.tube([post - Vector3.UP * 1.2, post + Vector3.UP * 3.9], 0.11, 0.09, 6, "5f4032")
	lp.tube([post + Vector3(0.25, 3.55, 0), post + Vector3(-1.15, 3.6, 0)], 0.07, 0.06, 6, "5f4032")
	lp.tube([post + Vector3(-1.0, 3.6, 0), post + Vector3(-1.0, 3.2, 0)], 0.02, 0.02, 4, "3a3440")
	var lamp := post + Vector3(-1.0, 2.85, 0)
	lp.cone(lamp + Vector3.UP * 0.28, 0.30, 0.06, 0.18, 6, "4a4450")
	lp.cone(lamp - Vector3.UP * 0.34, 0.24, 0.27, 0.08, 6, "4a4450")
	for i in 2:
		var at := Vector3(-3.3 + i * 0.95, 0.30, -2.75 + i * 0.35)
		lp.box(at, Vector3(0.85, 0.95, 0.75), "8b8291")
		lp.box(at + Vector3.UP * 0.50, Vector3(0.92, 0.12, 0.82), "a9a1ad")
		lp.box(at + Vector3(0, 0.18, -0.40), Vector3(0.22, 0.14, 0.05), _accent)
	lp.glow = 0.95
	lp.blob(lamp, Vector3(0.21, 0.27, 0.21), "ffd07a", 0.0, 8, 5)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	_camp.add_child(mi)
	for at: Array in [[lamp, 9.0, 1.6], [Vector3(0, 2.6, -3.0), 6.0, 1.1]]:
		var light := OmniLight3D.new()
		light.position = at[0]
		light.light_color = Color("ffbe6a")
		light.omni_range = at[1]
		light.light_energy = at[2]
		_camp.add_child(light)
	add_child(_camp)


## other: màu xen kẽ theo từng cặp múi, "" = một màu.
func _loft(lp: LowPoly, rows: Array, segs: int, hex: String, other := "") -> void:
	var main := Color(hex).srgb_to_linear()
	var second := Color(other).srgb_to_linear() if other != "" else main
	var rings: Array = []
	for r: Array in rows:
		var ring: Array[Vector3] = []
		for i in segs:
			var a := TAU * (i + 0.5) / segs
			ring.append(Vector3(cos(a) * r[1], r[3] + sin(a) * r[2], r[0]))
		rings.append(ring)
	for k in rows.size() - 1:
		var core := Vector3(0, (rows[k][3] + rows[k + 1][3]) * 0.5, (rows[k][0] + rows[k + 1][0]) * 0.5)
		for i in segs:
			var n := (i + 1) % segs
			var color := second if i % 4 < 2 else main
			lp.tri(rings[k][i], rings[k][n], rings[k + 1][i], color, core)
			lp.tri(rings[k][n], rings[k + 1][n], rings[k + 1][i], color, core)
	# Bịt cả hai đầu: khúc sau to hơn khúc trước, để hở thì đứng trước mũi nhìn xuyên qua tàu.
	for k: int in [0, -1]:
		var end := Vector3(0, rows[k][3], rows[k][0])
		var inward := Vector3(0, 0, 1 if k == 0 else -1)
		for i in segs:
			lp.tri(rings[k][i], rings[k][(i + 1) % segs], end, main * (0.85 if k == 0 else 0.6), end + inward)


## Mặt tròn quay về hướng `out`, bịt lòng ống phụt.
func _plug(lp: LowPoly, at: Vector3, out: Vector3, r: float) -> void:
	var x := out.cross(Vector3(0.31, 0.12, 0.94) if absf(out.z) < 0.5 else Vector3.UP).normalized() * r
	for i in 12:
		lp.tri(at, at + x.rotated(out, TAU * i / 12.0), at + x.rotated(out, TAU * (i + 1) / 12.0), Color("2a2833").srgb_to_linear(), at - out)
