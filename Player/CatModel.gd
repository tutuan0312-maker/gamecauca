class_name CatModel
extends Node3D
## Mèo câu cá: mũ lông vũ, khăn, ủng kiểu mèo đi hia, ba lô tên lửa. Dựng bằng hình khối.
## Gốc toạ độ ở bàn chân, mặt quay về -Z.

const HIP := 0.68    ## độ cao khớp hông
const LEG := 0.30    ## độ dài đùi, cũng là độ dài cẳng chân
const ANKLE := 0.11  ## cổ chân cao hơn đế giày
const NECK := 1.22
const SEAT := 0.33   ## ngồi ghế thì người thấp xuống chừng này
const SUIT := Color("f3efe6")    ## phần áo đổi màu theo trang phục
const TRIM := Color("e8793e")    ## phần viền đổi màu theo trang phục
const FUR := "e8954a"
const DARK := "3a3142"           ## khăn, găng, ủng
const LEATHER := "7a4d32"
const GOLD := "ffcf5a"
const ROCKET := Vector2(0.165, 0.42)  ## hai ống tên lửa sau lưng: lệch sang bên, lùi về sau

var torso: Node3D        ## để gắn cần câu
var hold := 0.0          ## 1 = hai tay cầm cần
var strain := 0.0        ## 1 = đang ghì cần kéo cá
var cheer := 0.0         ## 1 = giơ cá lên khoe
var lean := 0.0          ## -1..1, cá đang ở bên trái/phải
var jet := 0             ## mức của đai tên lửa: 0, 1, 2
var reach := 0.0         ## 1 = giơ tay phải chỉa nhẫn lên trời
var sit := 0.0           ## 1 = ngồi trên ghế nghỉ
var shades := 0.0        ## 1 = đã đeo kính râm
var offer := 0.0         ## 1 = chìa tay phải ra lấy đồ từ nhẫn
var yank := 0.0          ## >0 giật được cá về, <0 bị cá lôi tới

var held := false        ## đang ngồi, nằm hay bám vào đồ trong làng (xem Perch): chân không dò mặt đất
var perch_sit := 0.0     ## 1 = ngồi trên ghế dài, xích đu
var lie := 0.0           ## 1 = nằm nghiêng cuộn mình
var lie_side := 1.0      ## 1: đầu quay sang trái, -1: sang phải
var asleep := false
var climb := 0.0         ## 1 = đang leo thang
var climb_phase := 0.0

var flinch := 0.0        ## 1 = vừa trúng đòn: giật người và loé đỏ
var fallen := 0.0        ## 1 = đã gục, nằm ngửa ra

var _down := 0.0
var _red := 0.0
var _arms: Array[Node3D] = []
var _legs: Array[Array] = []        ## mỗi chân: [đùi, cẳng, bàn chân]
var _rig: Node3D                    ## cả người, hạ thấp xuống khi đứng trên dốc
var _drop := 0.0
var _touch := Vector3.ZERO
var _stand := Vector3.ZERO
var _soles: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _normals: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _flames: Array[Node3D] = []
var _ring: Node3D
var _parts: Array[MeshInstance3D] = []
var _dressed := "?"               ## trang phục đang mặc, xem dress()
var _extras: Array[Node3D] = []     ## mũ, đèn đeo
var _seen := true
var _head: Node3D
var _eyes: Node3D
var _glasses: Node3D
var _tail: Array[Node3D] = []
var _ghost := false
var _jet := 0.0


func _ready() -> void:
	_rig = _joint(self, Vector3.ZERO)
	_rig.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	torso = _joint(_rig, Vector3.ZERO)
	_build_body()
	_build_head()
	_build_tail()
	for side: float in [-1.0, 1.0]:
		_build_arm(side)
		_build_leg(side)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.092
		cone.bottom_radius = 0.0
		cone.height = 0.6
		cone.radial_segments = 7
		var flame := _joint(torso, Vector3(side * ROCKET.x, 0.57, ROCKET.y))
		_part(flame, cone, Vector3(0, -0.3, 0), Color("ffb45e"), 0.0, 3.0)
		_flames.append(flame)
	dress()
	Progress.changed.connect(dress)


func _paint(p_seed: int) -> LowPoly:
	var lp := LowPoly.new(p_seed)
	lp.grad = 0.12
	return lp


func _build_body() -> void:
	var suit := _paint(1)
	suit.tube([Vector3(0, 0.70, 0), Vector3(0, 0.95, 0), Vector3(0, 1.22, 0)], 0.31, 0.22, 12, "ffffff")
	suit.blob(Vector3(0, 0.72, 0), Vector3(0.31, 0.16, 0.30), "ffffff", 0.0, 12, 6)
	# Ba lô: hai ống tên lửa đặt cân hai bên.
	for s: float in [-1.0, 1.0]:
		var x := s * ROCKET.x
		suit.tube([Vector3(x, 0.66, ROCKET.y), Vector3(x, 0.90, ROCKET.y), Vector3(x, 1.12, ROCKET.y)], 0.142, 0.122, 10, "ffffff")
	_part(torso, suit.mesh(), Vector3.ZERO, SUIT)
	var trim := _paint(2)
	for s: float in [-1.0, 1.0]:
		var x := s * ROCKET.x
		trim.cone(Vector3(x, 1.11, ROCKET.y), 0.128, 0.02, 0.24, 10, "ffffff")
		trim.tube([Vector3(x, 0.77, ROCKET.y), Vector3(x, 0.83, ROCKET.y)], 0.148, 0.146, 10, "ffffff")
		trim.box(Vector3(x + s * 0.155, 0.70, ROCKET.y + 0.02), Vector3(0.05, 0.22, 0.14), "ffffff")
		trim.box(Vector3(x, 0.70, ROCKET.y + 0.155), Vector3(0.05, 0.22, 0.05), "ffffff")
	_part(torso, trim.mesh(), Vector3.ZERO, TRIM)
	var lp := _paint(3)
	for s: float in [-1.0, 1.0]:
		lp.cone(Vector3(s * ROCKET.x, 0.55, ROCKET.y), 0.125, 0.10, 0.12, 10, "4a4d57")
	# Tấm lưng nối hai ống, lõi năng lượng ở giữa.
	lp.box(Vector3(0, 0.98, 0.31), Vector3(0.36, 0.26, 0.16), "4a4d57")
	lp.blob(Vector3(0, 0.99, 0.42), Vector3(0.09, 0.09, 0.05), "4a4d57", 0.0, 12, 6)
	# Thắt lưng da, khoá vàng, túi bên hông.
	lp.tube([Vector3(0, 0.755, 0), Vector3(0, 0.845, 0)], 0.325, 0.312, 12, LEATHER)
	lp.box(Vector3(0, 0.80, -0.320), Vector3(0.15, 0.12, 0.04), GOLD)
	lp.box(Vector3(0, 0.80, -0.342), Vector3(0.08, 0.06, 0.02), LEATHER)
	lp.box(Vector3(0.31, 0.71, -0.08), Vector3(0.12, 0.20, 0.22), LEATHER)
	lp.box(Vector3(0.32, 0.78, -0.08), Vector3(0.13, 0.08, 0.24), "8f5f3e")
	# Khăn quấn cổ, một đầu buông sau lưng.
	var wrap: Array = []
	for i in 15:
		var a := TAU * i / 14.0
		wrap.append(Vector3(cos(a) * 0.235, 1.215 + 0.02 * sin(a * 2.0), sin(a) * 0.225))
	lp.tube(wrap, 0.095, 0.095, 7, DARK)
	lp.tube([Vector3(-0.18, 1.20, 0.18), Vector3(-0.40, 1.02, 0.28), Vector3(-0.45, 0.76, 0.32), Vector3(-0.42, 0.52, 0.38)], 0.075, 0.05, 6, DARK)
	lp.glow = 0.9
	lp.blob(Vector3(0, 0.99, 0.455), Vector3(0.060, 0.060, 0.035), "6fd8ff", 0.0, 10, 5)
	_part(torso, lp.mesh(), Vector3.ZERO, Color.WHITE)


func _build_head() -> void:
	_head = _joint(torso, Vector3(0, NECK, 0))
	var lp := _paint(4)
	lp.blob(Vector3(0, 0.36, 0), Vector3(0.43, 0.36, 0.39), FUR, 0.0, 14, 9)
	for s: float in [-1.0, 1.0]:
		lp.cone(Vector3(s * 0.25, 0.50, 0.0), 0.17, 0.0, 0.42, 5, FUR)
		lp.cone(Vector3(s * 0.25, 0.51, -0.055), 0.12, 0.0, 0.34, 4, "f4b9a4")
		lp.blob(Vector3(s * 0.12, 0.25, -0.31), Vector3(0.15, 0.105, 0.10), "fbeedd", 0.0, 9, 6)
		lp.tube([Vector3(s * 0.25, 0.525, -0.305), Vector3(s * 0.08, 0.49, -0.385)], 0.022, 0.016, 5, "a4592a")
		for y: float in [0.24, 0.29]:
			lp.tube([Vector3(s * 0.20, y, -0.37), Vector3(s * 0.46, y + (y - 0.265) * 1.6, -0.36)], 0.009, 0.004, 3, "ffffff")
		for y: float in [0.27, 0.38]:
			lp.blob(Vector3(s * 0.405, y, 0.05), Vector3(0.035, 0.022, 0.13), "c86e33", 0.0, 7, 4)
	lp.blob(Vector3(0, 0.17, -0.27), Vector3(0.14, 0.08, 0.11), "fbeedd", 0.0, 9, 5)
	lp.blob(Vector3(0, 0.315, -0.405), Vector3(0.045, 0.030, 0.03), "d8707f", 0.0, 7, 4)
	for k in 3:
		lp.blob(Vector3(0, 0.44 - k * 0.095, 0.365 - k * k * 0.012), Vector3(0.19 - k * 0.03, 0.022, 0.04), "c86e33", 0.0, 8, 4)
	_part(_head, lp.mesh(), Vector3.ZERO, Color.WHITE)
	var eye := LowPoly.new(5)
	for s: float in [-1.0, 1.0]:
		eye.blob(Vector3(s * 0.155, 0, 0), Vector3(0.058, 0.082, 0.045), "2a2133", 0.0, 9, 6)
		eye.glow = 0.7
		eye.blob(Vector3(s * 0.155 - 0.018, 0.032, -0.038), Vector3(0.018, 0.022, 0.012), "ffffff", 0.0, 6, 4)
		eye.glow = 0.0
	_eyes = _part(_head, eye.mesh(), Vector3(0, 0.405, -0.342), Color.WHITE)
	var shade := LowPoly.new(7)
	for s: float in [-1.0, 1.0]:
		shade.blob(Vector3(s * 0.155, 0, 0), Vector3(0.132, 0.098, 0.040), GOLD, 0.0, 12, 6)
		shade.blob(Vector3(s * 0.155, 0, -0.014), Vector3(0.116, 0.083, 0.040), "17131f", 0.0, 12, 6)
		shade.tube([Vector3(s * 0.27, 0.02, 0.01), Vector3(s * 0.42, 0.03, 0.20), Vector3(s * 0.43, 0.01, 0.36)], 0.016, 0.014, 5, GOLD)
		shade.glow = 0.5
		shade.tube([Vector3(s * 0.155 - 0.05, 0.015, -0.050), Vector3(s * 0.155 - 0.01, 0.050, -0.047)], 0.010, 0.006, 4, "cfe6ff")
		shade.glow = 0.0
	shade.tube([Vector3(-0.05, 0.02, -0.02), Vector3(0.05, 0.02, -0.02)], 0.018, 0.018, 5, GOLD)
	_glasses = _part(_head, shade.mesh(), Vector3.ZERO, Color.WHITE)
	_glasses.hide()


## Đuôi nhiều khúc, chếch sang phải để khỏi vướng lửa ba lô.
func _build_tail() -> void:
	var parent := torso
	for i in 6:
		var joint := _joint(parent, Vector3(0, 0.70, 0.22) if i == 0 else Vector3(0, 0, 0.15))
		var lp := _paint(20 + i)
		var hex: String = "fbeedd" if i == 5 else "c86e33" if i % 2 == 1 else FUR
		var r := 0.085 - i * 0.004
		lp.tube([Vector3(0, 0, -0.02), Vector3(0, 0, 0.17)], r, r - 0.004, 8, hex)
		lp.blob(Vector3(0, 0, 0.15), Vector3(r, r, r) * (1.0 if i < 5 else 1.05), hex, 0.0, 8, 5)
		_part(joint, lp.mesh(), Vector3.ZERO, Color.WHITE)
		_tail.append(joint)
		parent = joint


func _build_arm(side: float) -> void:
	var arm := _joint(torso, Vector3(side * 0.29, 1.13, 0))
	_part(arm, _capsule(0.115, 0.50), Vector3(side * 0.03, -0.18, 0), SUIT)
	_part(arm, _sphere(0.062), Vector3(side * 0.115, -0.12, 0), TRIM)
	var lp := _paint(6)
	lp.tube([Vector3(side * 0.045, -0.31, 0), Vector3(side * 0.05, -0.41, 0)], 0.145, 0.125, 10, LEATHER)
	lp.blob(Vector3(side * 0.05, -0.47, 0), Vector3(0.13, 0.12, 0.135), DARK, 0.0, 10, 6)
	_part(arm, lp.mesh(), Vector3.ZERO, Color.WHITE)
	_arms.append(arm)
	if side < 0.0:
		return
	# Nhẫn hố đen: vòng vàng, viên đá đen có viền tím.
	_ring = _joint(arm, Vector3(0.05, -0.58, 0))
	var band := TorusMesh.new()
	band.inner_radius = 0.055
	band.outer_radius = 0.085
	band.rings = 14
	band.ring_segments = 7
	_part(_ring, band, Vector3.ZERO, Color(GOLD), 1.0, 0.15)
	_part(_ring, _sphere(0.052), Vector3(0, -0.055, 0), Color("0a0614"), 1.5)
	var halo := TorusMesh.new()
	halo.inner_radius = 0.058
	halo.outer_radius = 0.074
	halo.rings = 14
	halo.ring_segments = 6
	_part(_ring, halo, Vector3(0, -0.055, 0), Color("9a6bff"), 0.0, 2.2)


func _build_leg(side: float) -> void:
	var thigh := _joint(_rig, Vector3(side * 0.17, HIP, 0))
	_part(thigh, _capsule(0.145, LEG + 0.22), Vector3(0, -LEG * 0.5, 0), SUIT)
	var shin := _joint(thigh, Vector3(0, -LEG, 0))
	# Ủng cao, cổ ủng lật ra ngoài.
	var boot := _paint(7)
	boot.tube([Vector3(0, -0.02, 0), Vector3(0, -LEG, 0)], 0.135, 0.115, 10, DARK)
	boot.tube([Vector3(0, 0.05, 0), Vector3(0, -0.09, 0)], 0.185, 0.158, 10, LEATHER)
	boot.blob(Vector3(0, 0.03, 0), Vector3(0.175, 0.05, 0.175), "5c3926", 0.0, 10, 4)
	_part(shin, boot.mesh(), Vector3.ZERO, Color.WHITE)
	var foot := _joint(shin, Vector3(0, -LEG, 0))
	var shoe := _paint(8)
	shoe.box(Vector3(0, -ANKLE + 0.085, -0.03), Vector3(0.22, 0.13, 0.30), DARK)
	shoe.blob(Vector3(0, -ANKLE + 0.085, -0.17), Vector3(0.125, 0.080, 0.13), DARK, 0.0, 9, 6)
	shoe.box(Vector3(0, -ANKLE + 0.02, -0.06), Vector3(0.24, 0.04, 0.40), "241d29")
	shoe.box(Vector3(0, -ANKLE + 0.155, -0.12), Vector3(0.10, 0.05, 0.06), GOLD)
	_part(foot, shoe.mesh(), Vector3.ZERO, Color.WHITE)
	_legs.append([thigh, shin, foot])


## Mặc trang phục đã chọn trong túi đồ: màu áo, mũ, đèn đeo bên hông.
func dress() -> void:
	var wanted := str(Progress.looks)
	if wanted == _dressed:
		return
	_dressed = wanted
	var suit := Looks.worn("suit")
	for part in _parts:
		var base: Color = part.get_meta("base")
		var tint := base
		if not suit.is_empty():
			if base == TRIM:
				tint = Color(suit.accent)
			elif base == SUIT:
				tint = Color(suit.main)
		part.set_meta("tint", tint)
		part.material_override.set_shader_parameter("tint", tint)
	for old in _extras:
		_parts.erase(old)
		old.queue_free()
	_extras.clear()
	match Progress.looks.get("hat", ""):
		"bang": _wear(_santa_hat(), Vector3(0, 0.53, 0.02), Vector3(0.12, 0, 0), _head).scale = Vector3(1.22, 1.15, 1.15)
		"cuoi": _wear(_crown(), Vector3(0, 0.56, 0.02), Vector3(0.08, 0, 0), _head).scale = Vector3.ONE * 1.15
		"k_rom": _wear(_straw_hat(), Vector3(0, 0.545, 0.02), Vector3(0.08, 0, -0.04), _head)
		"k_len": _wear(_beanie(), Vector3(0, 0.50, 0.03), Vector3(0.10, 0, 0), _head)
		"v_goc": _wear(_wreath(), Vector3(0, 0.50, 0.03), Vector3(0.10, 0, 0), _head)
		"v_bang": _wear(_fur_hat(), Vector3(0, 0.50, 0.03), Vector3(0.06, 0, 0), _head)
		"v_cat": _wear(_turban(), Vector3(0, 0.60, 0.05), Vector3(0.08, 0, 0), _head)
		"v_bun": _wear(_crooked_hat(), Vector3(0, 0.59, 0.03), Vector3(0.02, 0, -0.08), _head)
		"v_tau": _wear(_goggles(), Vector3(0, 0.60, 0.03), Vector3(0.16, 0, 0), _head)
		"v_lua": _wear(_forge_cap(), Vector3(0, 0.62, 0.05), Vector3(0.08, 0, 0), _head)
		"v_nuoc": _wear(_lily_hat(), Vector3(0, 0.66, 0.02), Vector3(0.06, 0, 0.05), _head)
		"k_khong": pass
		_: _wear(_plume_hat(), Vector3(0, 0.555, 0.02), Vector3(0.05, 0, -0.06), _head)
	if Progress.looks.get("lamp", "") == "bun":
		var lamp := _wear(_pumpkin(), Vector3(-0.50, 0.66, -0.06), Vector3(0, 0.35, 0))
		var light := OmniLight3D.new()
		light.light_color = Color("ff9a3a")
		light.light_energy = 1.1
		light.omni_range = 5.0
		lamp.add_child(light)


func _wear(lp: LowPoly, at: Vector3, turn: Vector3, on: Node3D = torso) -> MeshInstance3D:
	var mi := _part(on, lp.mesh(), at, Color.WHITE)
	mi.rotation = turn
	mi.cast_shadow = _parts[0].cast_shadow
	mi.material_override.set_shader_parameter("ghost", 0.62 if _ghost else 0.0)
	_extras.append(mi)
	return mi


## Mũ rộng vành cắm lông trắng, đội mặc định.
func _plume_hat() -> LowPoly:
	var lp := _paint(9)
	var felt := Color("352d3d").srgb_to_linear()
	var n := 18
	for i in n:
		var rim: Array[Vector3] = []
		var inner: Array[Vector3] = []
		for k in 2:
			var a := TAU * (i + k) / n
			var out := Vector3(cos(a), 0, sin(a))
			inner.append(out * 0.30)
			rim.append(out * 0.64 + Vector3.UP * (0.045 + 0.075 * cos(a * 2.0)))
		for y: float in [0.018, -0.018]:
			var lift := Vector3.UP * y
			var mid := (rim[0] + inner[1]) * 0.5 - lift * 200.0
			lp.tri(inner[0] + lift, inner[1] + lift, rim[0], felt, mid)
			lp.tri(inner[1] + lift, rim[1], rim[0], felt, mid)
	lp.tube([Vector3(0, -0.03, 0), Vector3(0, 0.14, 0), Vector3(0, 0.27, 0.02)], 0.34, 0.25, 12, "3d3446")
	lp.blob(Vector3(0, 0.26, 0.02), Vector3(0.25, 0.07, 0.25), "3d3446", 0.0, 12, 5)
	lp.tube([Vector3(0, 0.02, 0), Vector3(0, 0.10, 0)], 0.350, 0.335, 12, LEATHER)
	lp.box(Vector3(0, 0.06, -0.345), Vector3(0.12, 0.10, 0.03), GOLD)
	var stem: Array = [Vector3(-0.31, 0.07, 0.05), Vector3(-0.42, 0.27, 0.12), Vector3(-0.46, 0.41, 0.28), Vector3(-0.43, 0.45, 0.48), Vector3(-0.38, 0.38, 0.66)]
	lp.tube(stem, 0.022, 0.012, 5, "ece6f2")
	for i in 4:
		var c := Color("ffffff" if i % 2 == 0 else "e6def0").srgb_to_linear()
		var a: Vector3 = stem[i]
		var b: Vector3 = stem[i + 1]
		var wide: Vector3 = Vector3(0.12, 0.05, 0.0) * [0.5, 1.0, 1.0, 0.8][i]
		var next: Vector3 = Vector3(0.12, 0.05, 0.0) * [1.0, 1.0, 0.8, 0.0][i]
		for s: float in [-1.0, 1.0]:
			for y: float in [-9.0, 9.0]:
				var ref := (a + b) * 0.5 + Vector3(0, y, y)
				lp.tri(a, b, a + wide * s + Vector3(0, -0.02, 0.05), c, ref)
				lp.tri(b, b + next * s + Vector3(0, -0.02, 0.05), a + wide * s + Vector3(0, -0.02, 0.05), c, ref)
	return lp


func _straw_hat() -> LowPoly:
	var lp := LowPoly.new(6)
	lp.grad = 0.16
	lp.cone(Vector3(0, -0.02, 0), 0.60, 0.56, 0.045, 16, "d9b05c")
	lp.tube([Vector3(0, 0.0, 0), Vector3(0, 0.13, 0), Vector3(0, 0.23, 0)], 0.34, 0.27, 14, "e8c675")
	lp.blob(Vector3(0, 0.22, 0), Vector3(0.27, 0.07, 0.27), "e8c675", 0.0, 14, 5)
	lp.tube([Vector3(0, 0.03, 0), Vector3(0, 0.10, 0)], 0.352, 0.338, 14, "c0453a")
	return lp


func _beanie() -> LowPoly:
	var lp := LowPoly.new(7)
	lp.grad = 0.14
	lp.tube([Vector3(0, 0.02, 0), Vector3(0, 0.13, 0)], 0.40, 0.39, 14, "f4f1e8")
	lp.tube([Vector3(0, 0.12, 0), Vector3(0, 0.24, 0), Vector3(0, 0.33, 0.01)], 0.375, 0.22, 14, "3f8f8a")
	lp.blob(Vector3(0, 0.33, 0.01), Vector3(0.23, 0.08, 0.23), "3f8f8a", 0.0, 12, 5)
	lp.blob(Vector3(0, 0.45, 0.01), Vector3.ONE * 0.11, "f4f1e8", 0.10, 8, 6)
	return lp


## Vòng hoa của làng Woolwick.
func _wreath() -> LowPoly:
	var lp := LowPoly.new(8)
	lp.grad = 0.12
	var ring: Array = []
	for i in 15:
		ring.append(Vector3(cos(TAU * i / 14.0) * 0.37, 0.05, sin(TAU * i / 14.0) * 0.37))
	lp.tube(ring, 0.035, 0.035, 6, "6f9f48")
	for i in 11:
		var a := TAU * i / 11.0
		var at := Vector3(cos(a) * 0.38, 0.08, sin(a) * 0.38)
		var tone: String = ["ff9fc0", "fffaf0", "ffd257", "b9a8ff"][i % 4]
		for k in 5:
			var b := TAU * k / 5.0
			lp.blob(at + Vector3(cos(b) * 0.045, 0.0, sin(b) * 0.045), Vector3(0.036, 0.028, 0.036), tone, 0.0, 5, 3)
		lp.blob(at + Vector3(0, 0.022, 0), Vector3.ONE * 0.026, "e0a030" if tone != "ffd257" else "a85a1c", 0.0, 5, 3)
	return lp


## Mũ lông có hai tai che của làng Huddlestead.
func _fur_hat() -> LowPoly:
	var lp := LowPoly.new(9)
	lp.grad = 0.14
	lp.tube([Vector3(0, 0.10, 0), Vector3(0, 0.22, 0)], 0.37, 0.33, 13, "7a5a44")
	lp.blob(Vector3(0, 0.22, 0), Vector3(0.33, 0.12, 0.33), "7a5a44", 0.02, 13, 5)
	lp.tube([Vector3(0, 0.0, 0), Vector3(0, 0.08, 0), Vector3(0, 0.14, 0)], 0.43, 0.41, 14, "f3ead8")
	lp.box(Vector3(0, 0.12, -0.40), Vector3(0.30, 0.17, 0.07), "f3ead8")
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.41, -0.10, 0.03), Vector3(0.055, 0.17, 0.12), "7a5a44", 0.03, 9, 6)
		lp.blob(Vector3(s * 0.40, -0.24, 0.03), Vector3(0.06, 0.05, 0.12), "f3ead8", 0.05, 8, 4)
	return lp


## Khăn quấn của người Sunbarrow, có viên đá và đuôi khăn thả sau gáy.
func _turban() -> LowPoly:
	var lp := _paint(41)
	for i in 4:
		var tone := "2f9a9a" if i % 2 == 0 else "49b3ae"
		var r := 0.42 - 0.055 * i
		lp.tube([Vector3(0.02 * (i % 2), -0.07 + 0.075 * i, 0), Vector3(0, 0.03 + 0.075 * i, 0.01)], r, r - 0.045, 13, tone)
	lp.blob(Vector3(0, 0.23, 0), Vector3(0.22, 0.08, 0.22), "2f9a9a", 0.02, 10, 5)
	lp.blob(Vector3(0, 0.05, -0.41), Vector3(0.07, 0.09, 0.04), GOLD, 0.0, 8, 5)
	lp.blob(Vector3(0, 0.05, -0.44), Vector3(0.04, 0.055, 0.03), "ff6a4a", 0.0, 7, 5)
	for k in 3:
		lp.box(Vector3(0.10, -0.16 - 0.15 * k, 0.39 + 0.03 * k), Vector3(0.18 - 0.02 * k, 0.17, 0.035), "2f9a9a" if k % 2 == 0 else "f3e4c4")
	return lp


## Mũ chóp vẹo của Lanternstilt, treo một ngọn đèn lồng nhỏ ở đỉnh.
func _crooked_hat() -> LowPoly:
	var lp := _paint(42)
	lp.cone(Vector3(0, -0.03, 0), 0.60, 0.56, 0.035, 14, "3b3354")
	lp.tube([Vector3(0, -0.02, 0), Vector3(0.02, 0.22, 0), Vector3(0.09, 0.42, 0.03), Vector3(0.24, 0.55, 0.06), Vector3(0.36, 0.53, 0.08)], 0.36, 0.035, 11, "433a5e")
	lp.tube([Vector3(0, 0.0, 0), Vector3(0.005, 0.07, 0)], 0.37, 0.345, 11, "7a5a9a")
	lp.tube([Vector3(0.36, 0.53, 0.08), Vector3(0.37, 0.42, 0.08)], 0.012, 0.012, 4, "2c2640")
	lp.cone(Vector3(0.37, 0.39, 0.08), 0.06, 0.01, 0.05, 6, "2c2640")
	lp.glow = 0.75
	lp.blob(Vector3(0.37, 0.34, 0.08), Vector3(0.055, 0.07, 0.055), "7fe8d8", 0.0, 7, 5)
	lp.glow = 0.0
	return lp


## Kính thợ của Patchwork Station, đẩy lên trán, kèm cái cờ lê giắt bên tai.
func _goggles() -> LowPoly:
	var lp := _paint(43)
	lp.tube([Vector3(0, -0.10, 0), Vector3(0, 0.0, 0)], 0.42, 0.40, 14, "5e4029")
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.15, -0.03, -0.36), Vector3(s * 0.16, -0.02, -0.49)], 0.125, 0.115, 11, "b8875a")
		lp.glow = 0.25
		lp.blob(Vector3(s * 0.16, -0.02, -0.492), Vector3(0.095, 0.095, 0.025), "9fe3ff", 0.0, 10, 5)
		lp.glow = 0.0
	lp.box(Vector3(0, -0.03, -0.43), Vector3(0.08, 0.05, 0.05), "7f8390")
	lp.tube([Vector3(0.42, -0.10, 0.06), Vector3(0.46, 0.20, 0.10)], 0.025, 0.025, 5, "a9adb8")
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(0.465 + s * 0.045, 0.25, 0.10), Vector3(0.035, 0.10, 0.04), "a9adb8")
	return lp


## Mũ da của thợ rèn Cinderhollow, viền than còn hồng.
func _forge_cap() -> LowPoly:
	var lp := _paint(44)
	lp.blob(Vector3(0, 0.0, 0.0), Vector3(0.42, 0.24, 0.42), "4b4048", 0.03, 12, 7)
	lp.tube([Vector3(0, -0.10, 0), Vector3(0, -0.01, 0)], 0.43, 0.425, 13, "3a3036")
	for i in 9:
		var a := TAU * i / 9.0
		lp.glow = 0.55 if i % 2 == 0 else 0.0
		lp.blob(Vector3(cos(a) * 0.43, -0.05, sin(a) * 0.43), Vector3(0.055, 0.05, 0.055), "ff8a3a" if i % 2 == 0 else "6a5a5e", 0.08, 6, 4)
	lp.glow = 0.0
	for k in 4:
		lp.cone(Vector3(0, 0.20 - 0.03 * absf(k - 1.0), -0.18 + 0.13 * k), 0.06, 0.0, 0.17, 5, "ff8a3a")
	return lp


## Lá sen úp ngược của Reedhaven, trên đỉnh đậu một bông sen.
func _lily_hat() -> LowPoly:
	var lp := _paint(45)
	for i in 14:
		if i == 6:
			continue  # khe hở của lá sen, nằm ở phía sau
		var a := TAU * i / 14.0 - PI * 0.35
		var b := TAU * (i + 1) / 14.0 - PI * 0.35
		var color := Color("6fae5c" if i % 2 else "7fbd68").srgb_to_linear()
		for y: float in [0.0, -0.03]:
			var p := Vector3(cos(a) * 0.66, -0.07 + 0.05 * sin(i * 2.0), sin(a) * 0.66) + Vector3.UP * y
			var q := Vector3(cos(b) * 0.66, -0.07 + 0.05 * sin((i + 1) * 2.0), sin(b) * 0.66) + Vector3.UP * y
			lp.tri(Vector3(0, 0.12 + y, 0), p, q, color, Vector3(0, -9 if y == 0.0 else 9, 0))
	for i in 9:
		var a := i * TAU / 9.0
		var out := Vector3(cos(a), 0, sin(a))
		lp.blob(out * (0.13 if i % 2 else 0.08) + Vector3.UP * (0.17 if i % 2 else 0.22), Vector3(0.07, 0.12, 0.07), "ffb3cc" if i % 2 else "ffd9e6", 0.03, 6, 5)
	lp.blob(Vector3(0, 0.22, 0), Vector3(0.06, 0.08, 0.06), "ffe07a", 0.0, 7, 5)
	return lp


func _santa_hat() -> LowPoly:
	var lp := LowPoly.new(1)
	lp.grad = 0.12
	lp.tube([Vector3(0, 0.02, 0), Vector3(0, 0.12, 0)], 0.33, 0.32, 12, "ffffff")
	lp.tube([Vector3(0, 0.10, 0), Vector3(0, 0.34, 0.03), Vector3(0.05, 0.52, 0.12), Vector3(0.14, 0.52, 0.27)], 0.28, 0.06, 10, "d42c38")
	lp.blob(Vector3(0.16, 0.48, 0.31), Vector3.ONE * 0.10, "ffffff", 0.05, 8, 6)
	return lp


func _crown() -> LowPoly:
	var lp := LowPoly.new(2)
	lp.grad = 0.12
	lp.tube([Vector3(0, 0.04, 0), Vector3(0, 0.15, 0)], 0.27, 0.29, 12, "ffd24a")
	for i in 6:
		var a := TAU * i / 6.0
		var at := Vector3(sin(a) * 0.27, 0.14, cos(a) * 0.27)
		lp.cone(at, 0.075, 0.01, 0.20, 5, "ffd24a")
		lp.glow = 0.7
		lp.blob(at + Vector3(0, 0.22, 0), Vector3.ONE * 0.036, "7fe8ff", 0.0, 6, 4)
		lp.glow = 0.0
	return lp


func _pumpkin() -> LowPoly:
	var lp := LowPoly.new(3)
	lp.grad = 0.15
	for i in 7:
		var a := TAU * i / 7.0
		lp.blob(Vector3(sin(a) * 0.075, 0, cos(a) * 0.075), Vector3(0.085, 0.13, 0.085), "e07a2a" if i % 2 == 0 else "cf6a20", 0.0, 7, 5)
	lp.tube([Vector3(0, 0.11, 0), Vector3(0.01, 0.20, 0)], 0.03, 0.02, 5, "5a6a3a")
	lp.tube([Vector3(0, 0.18, 0), Vector3(0.10, 0.26, 0), Vector3(0.20, 0.20, 0)], 0.012, 0.012, 4, "3a3440")
	lp.glow = 0.95
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.05, 0.03, -0.150), Vector3(0.026, 0.028, 0.02), "ffd24a", 0.0, 5, 3)
	lp.blob(Vector3(0, -0.045, -0.150), Vector3(0.065, 0.018, 0.02), "ffd24a", 0.0, 6, 3)
	return lp


## Ẩn người ở góc nhìn thứ nhất nhưng vẫn giữ bóng đổ.
func set_seen(on: bool) -> void:
	if on == _seen:
		return
	_seen = on
	for part in _parts:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


## Tàng hình: người thành lấm tấm nhìn xuyên được.
func set_ghost(on: bool) -> void:
	if on == _ghost:
		return
	_ghost = on
	for part in _parts:
		part.material_override.set_shader_parameter("ghost", 0.62 if on else 0.0)


func animate(mode: Player.Mode, phase: float, speed: float, grounded: bool, delta: float, contact := Vector3.ZERO) -> void:
	var w := 1.0 - exp(-12.0 * delta)
	# contact: điểm thân người thật sự chạm đất, có thể lệch khỏi tâm khi đứng ở dốc hay mép đá.
	_touch = _touch.lerp(global_basis.orthonormalized().inverse() * contact, w)
	_stand = Vector3(_touch.x, 0, _touch.z)
	var t := Time.get_ticks_msec() * 0.001
	var seat := maxf(sit, perch_sit)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var step := Vector2.ZERO  # x: bàn chân tiến/lùi, y: nhấc lên
		var arm := 0.0
		var spread := 0.10
		match mode:
			Player.Mode.WALK:
				var stride := smoothstep(0.0, 0.5, speed)
				step = Vector2(sin(phase) * side * 0.40, maxf(cos(phase) * side, 0.0) * 0.20) * stride if grounded else Vector2(0.16 * side, 0.16)
				arm = -sin(phase) * side * lerpf(0.0, 0.85, speed)
				spread = 0.10 if grounded else 0.7
			Player.Mode.SWIM:
				step = Vector2(sin(t * 5.0) * side * 0.25, 0.1)
				spread = 0.9 + sin(t * 3.0) * 0.25
			Player.Mode.FLY:
				step = Vector2(-0.16 + sin(t * 1.7 + side) * 0.05, 0.05 + 0.05 * side)
				arm = -0.25
				spread = 0.45 + sin(t * 1.3) * 0.06
		if hold > 0.0:
			# Hai tay chụm lại cầm cần, càng ghì càng rung.
			arm = 1.15 + strain * (0.15 + sin(t * 23.0 + side) * 0.10) + yank * 0.5
			spread = -0.42
			step = step.lerp(Vector2(0.27 * side, 0.0), strain)
		if seat > 0.0:
			step = Vector2(0.44 * seat, 0.0)
			if hold <= 0.0 and cheer <= 0.0:
				# Tay gác lên thành ghế; lúc đeo kính thì đưa tay phải lên mặt.
				arm = lerpf(arm, 0.62, seat)
				spread = lerpf(spread, 0.20, seat)
				if i == 1:
					arm = lerpf(arm, 2.35, sin(shades * PI))
					spread = lerpf(spread, -0.42, sin(shades * PI))
		if lie > 0.0:
			step = step.lerp(Vector2(0.30 + 0.05 * side, 0.34), lie)
			arm = lerpf(arm, 1.25 + 0.15 * side, lie)
			spread = lerpf(spread, -0.25, lie)
		if climb > 0.0:
			var beat := sin(climb_phase) * side
			step = step.lerp(Vector2(0.30, 0.20 + 0.18 * beat), climb)
			arm = lerpf(arm, 2.35 - 0.40 * beat, climb)
			spread = lerpf(spread, 0.12, climb)
		if offer > 0.0 and i == 1:
			arm = 1.35
			spread = 0.15
		if reach > 0.0 and i == 1:
			arm = lerpf(arm, 2.45, reach)
			spread = lerpf(spread, 0.30, reach)
		if cheer > 0.0:
			arm = 2.75
			spread = 0.25
		_place_foot(i, Vector3(side * 0.17, step.y, -step.x), mode == Player.Mode.WALK and grounded and not held, w)
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, arm, w)
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, spread * side, w)
		# Mức 1 lửa ngắn, mức 2 lửa dài và phụt mạnh.
		_jet = lerpf(_jet, float(jet), 1.0 - exp(-9.0 * delta))
		_flames[i].visible = _jet > 0.06
		var flick := 1.0 + 0.30 * sin(t * 31.0 + side) * sin(t * 17.0)
		_flames[i].scale = Vector3(0.65 + 0.35 * _jet, (0.15 + 0.62 * _jet * _jet) * flick if _jet < 1.0 else (0.77 + 1.15 * (_jet - 1.0)) * flick, 0.65 + 0.35 * _jet)
	# Hạ hông theo bàn chân thấp hơn, chân cao hơn thì co gối lại.
	var low := clampf(minf(_soles[0].y - _lift(0), _soles[1].y - _lift(1)), -0.42, 0.40)
	_drop = lerpf(_drop, lerpf(0.0 if held else low, -SEAT, seat) if mode == Player.Mode.WALK and grounded else 0.0, w)
	_down = move_toward(_down, fallen, delta * (1.8 if fallen > _down else 99.0))
	_rig.rotation.x = smoothstep(0.0, 1.0, _down) * 1.5
	_rig.rotation.z = lie_side * lie * 1.5
	_rig.position = _stand + Vector3(0, _drop + 0.28 * _down + 0.34 * lie, 0)
	for i in 2:
		_bend_leg(i)
	var bob := absf(sin(phase)) * 0.06 * speed if mode == Player.Mode.WALK else 0.0
	# Ngả người ra sau và nghiêng ngược hướng cá, xoay quanh hông.
	var back := strain * (0.36 + sin(t * 9.0) * 0.07) + yank * 0.38 + flinch * 0.55
	var turn := Vector3(back + 0.10 * sit * (1.0 - strain) - 0.42 * lie - 0.12 * climb, 0.0, lean * strain * 0.38)
	torso.rotation = torso.rotation.lerp(turn, w)
	var hip := Vector3(0, 0.72, 0)
	torso.position = hip - torso.basis * hip + Vector3(0, bob - strain * 0.07, 0)
	_live(t, speed if grounded and mode == Player.Mode.WALK else 0.0, mode == Player.Mode.FLY, w)
	yank = move_toward(yank, 0.0, delta * 3.0)
	flinch = move_toward(flinch, 0.0, delta * 2.2)
	if flinch > 0.0 or _red > 0.0:
		_red = flinch
		for part in _parts:
			part.material_override.set_shader_parameter("tint", (part.get_meta("tint") as Color).lerp(Color(1.0, 0.12, 0.08), _red * 0.7))


## Đứng yên cho tủ đồ và các đoạn phim: không cần mặt đất hay người chơi. left, right: góc xoay hai tay.
func pose(left := Vector3(0, 0, -0.16), right := Vector3(0, 0, 0.16)) -> void:
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		_arms[i].rotation = left if i == 0 else right
		_flames[i].visible = false
		_soles[i] = Vector3(side * 0.17, 0, 0)
		_bend_leg(i)
	_live(Time.get_ticks_msec() * 0.001, 0.0, false, 0.2)


## Chớp mắt, gật đầu, vẫy đuôi. Đang ghì cá thì đuôi quất nhanh, bay thì đuôi duỗi ra sau.
func _live(t: float, speed: float, flying: bool, w: float) -> void:
	var blink := fmod(t, 3.7) < 0.13 or fmod(t + 1.1, 9.3) < 0.13
	_glasses.visible = shades > 0.35
	_glasses.position = Vector3(0, 0.405 + 0.16 * smoothstep(1.0, 0.35, shades), -0.385)
	for one in _extras:
		one.visible = lie < 0.5  # nằm xuống thì bỏ mũ, khỏi cấn gối
	_eyes.scale.y = 0.12 if blink or _down > 0.8 or asleep else 0.45 if lie > 0.5 else 0.75 if strain > 0.5 else 1.0
	_head.rotation.x = lerpf(_head.rotation.x, -torso.rotation.x * 0.55 + sin(t * 1.6) * 0.025 + cheer * 0.22, w)
	_head.rotation.z = lerpf(_head.rotation.z, sin(t * 0.7) * 0.03, w)
	var rate := lerpf(2.0, 9.0, maxf(speed * 0.7, maxf(strain, cheer)))
	_wag += rate * get_process_delta_time()
	for i in _tail.size():
		var sway := sin(_wag - i * 0.7) * (0.16 + 0.10 * strain)
		var curl := (0.55 if i == 0 else -0.36) if not flying else (0.75 if i == 0 else -0.08)
		_tail[i].rotation = _tail[i].rotation.lerp(Vector3(curl, sway + (0.70 if i == 0 else 0.0), 0), w)


var _wag := 0.0
var _lifts := [0.0, 0.0]


func _lift(i: int) -> float:
	return _lifts[i]


## Tìm mặt đất dưới từng bàn chân. want: vị trí bàn chân so với thân, y là độ nhấc.
func _place_foot(i: int, want: Vector3, on_ground: bool, w: float) -> void:
	var height := 0.0
	var normal := Vector3.UP
	var at := Vector2(want.x, want.z)
	if on_ground:
		var xf := get_global_transform_interpolated()
		var back := xf.affine_inverse()
		var space := get_world_3d().direct_space_state
		var skip: Array[RID] = [(get_parent() as CollisionObject3D).get_rid()]
		height = _touch.y
		# Mép đá nhọn: bàn chân hụt ra ngoài thì thu dần về điểm đang đứng.
		for k: float in [1.0, 0.55, 0.2, 0.0]:
			var spot := Vector3(_stand.x + want.x * k, _touch.y, _stand.z + want.z * k)
			var query := PhysicsRayQueryParameters3D.create(xf * (spot + Vector3.UP * 0.6), xf * (spot - Vector3.UP * 0.6), 1, skip)
			var hit := space.intersect_ray(query)
			if hit and absf((back * hit.position).y - _touch.y) < 0.34:
				height = (back * hit.position).y
				normal = (xf.basis.inverse() * hit.normal).normalized()
				at = Vector2(want.x, want.z) * k
				break
	_lifts[i] = lerpf(_lifts[i], want.y, w)
	_soles[i] = _soles[i].lerp(Vector3(at.x, height + want.y, at.y), w)
	_normals[i] = _normals[i].lerp(normal, w).normalized()


## Gập đùi và cẳng chân sao cho đế giày chạm đúng điểm đã tìm.
func _bend_leg(i: int) -> void:
	var hip := Vector3(0.17 * (-1.0 if i == 0 else 1.0), HIP, 0)
	var ankle := _soles[i] - Vector3(0, _drop, 0) + _normals[i] * ANKLE
	var d := ankle - hip
	var reach := clampf(d.length(), 0.16, LEG * 2.0 - 0.004)
	var half := acos(reach / (LEG * 2.0))
	var parts := _legs[i]
	var tilt := asin(clampf(d.x / maxf(d.length(), 0.01), -0.9, 0.9))
	parts[0].basis = Basis(Vector3.BACK, tilt) * Basis(Vector3.RIGHT, atan2(-d.z, Vector2(d.x, d.y).length()) + half)
	parts[1].rotation.x = -half * 2.0
	var chain: Basis = parts[0].basis * parts[1].basis
	parts[2].basis = chain.inverse() * Basis(Quaternion(Vector3.UP, _normals[i]))


## Cánh tay trái, để phim gắn găng vào (tay phải đã đeo nhẫn).
func left_arm() -> Node3D:
	return _arms[0]


## Vị trí viên đá trên nhẫn, nơi tia hố đen phát ra.
func ring_point() -> Vector3:
	return _ring.get_global_transform_interpolated() * Vector3(0, -0.06, 0)


## Đế giày thấp nhất so với mặt đất ngay bên dưới, dùng khi kiểm tra.
func sole_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for parts in _legs:
		out.append(parts[2].global_transform * Vector3(0, -ANKLE, 0))
	return out


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	return n


func _part(parent: Node3D, mesh: Mesh, at: Vector3, color: Color, gloss := 0.0, glow := 0.0) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("gloss", gloss)
	mat.set_shader_parameter("glow_color", color)
	mat.set_shader_parameter("glow_energy", glow)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.set_meta("tint", color)
	mi.set_meta("base", color)
	parent.add_child(mi)
	_parts.append(mi)
	return mi


func _capsule(r: float, h: float) -> Mesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 12
	m.rings = 3
	return m


func _sphere(r: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 9
	return m


func _box(size: Vector3) -> Mesh:
	var m := BoxMesh.new()
	m.size = size
	return m
