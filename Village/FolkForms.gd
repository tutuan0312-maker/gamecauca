class_name FolkForms
extends RefCounted
## Hình dân làng: dựa trên con vật của hành tinh nhưng đứng hai chân, thêm mũ, khăn, kính, giỏ... để phân biệt.
## Khớp: body, head, wing0, wing1 (tay), leg0, leg1. Mặt quay về -Z, chân chạm y = 0. `wear` lấy từ VillageData.FOLK.

## Dáng của từng loài. tall: chiều cao. hip: gốc khớp thân. crown: đỉnh đầu, r: bán kính đầu (để đội mũ). neck, girth: chỗ quàng khăn trên thân.
## eyes: chỗ đeo kính, x là nửa khoảng cách hai mắt. front: mặt trước của bụng (để đeo tạp dề). waddle: lắc lư khi đi. pace: nhịp chân.
const BUILD := {
	"sheep": {tall = 1.50, hip = 0.34, crown = Vector3(0, 0.355, 0), r = 0.20, neck = Vector3(0, 0.70, 0), girth = 0.20, eyes = Vector3(0.078, 0.135, -0.275), front = 0.335, waddle = 0.0, pace = 5.0},
	"penguin": {tall = 1.12, hip = 0.10, crown = Vector3(0, 0.19, 0), r = 0.165, neck = Vector3(0, 0.70, 0), girth = 0.155, eyes = Vector3(0.095, 0.07, -0.18), front = 0.235, waddle = 0.13, pace = 6.5},
	"camel": {tall = 1.98, hip = 0.62, crown = Vector3(0, 0.70, -0.26), r = 0.150, neck = Vector3(0, 0.66, -0.06), girth = 0.17, eyes = Vector3(0.085, 0.56, -0.44), front = 0.30, waddle = 0.05, pace = 4.2},
	"crow": {tall = 1.42, hip = 0.34, crown = Vector3(0, 0.30, 0), r = 0.175, neck = Vector3(0, 0.70, 0), girth = 0.17, eyes = Vector3(0.088, 0.13, -0.17), front = 0.275, waddle = 0.07, pace = 5.6},
	"robot": {tall = 1.52, hip = 0.44, crown = Vector3(0, 0.36, 0), r = 0.200, neck = Vector3(0, 0.62, 0), girth = 0.17, eyes = Vector3(0.085, 0.19, -0.20), front = 0.235, waddle = 0.04, pace = 5.0},
	"lizard": {tall = 1.50, hip = 0.38, crown = Vector3(0, 0.29, -0.04), r = 0.170, neck = Vector3(0, 0.68, 0), girth = 0.16, eyes = Vector3(0.105, 0.20, -0.20), front = 0.27, waddle = 0.05, pace = 5.4},
	"turtle": {tall = 1.34, hip = 0.26, crown = Vector3(0, 0.27, -0.08), r = 0.155, neck = Vector3(0, 0.66, -0.06), girth = 0.17, eyes = Vector3(0.080, 0.15, -0.22), front = 0.31, waddle = 0.10, pace = 5.2},
}

static var _made := {}


static func create(id: String, holder: Node3D) -> Dictionary:
	if not _made.has(id):
		var who: Dictionary = VillageData.FOLK[id]
		var list: Array = []
		match who.form:
			"penguin": AnimalForms._build("penguin", list)
			"camel": _camel(list, who.wool)
			"crow": _crow(list, who.wool)
			"robot": _robot(list, who.wool)
			"lizard": _lizard(list, who.wool)
			"turtle": _turtle(list, who.wool)
			_: _sheep(list, who.wool)
		_dress(list, who.wear, BUILD[who.form])
		_made[id] = list
	var out := {}
	for part: Dictionary in _made[id]:
		var mi := MeshInstance3D.new()
		mi.mesh = part.mesh
		mi.material_override = AnimalForms.material()
		mi.position = part.at
		(out[part.parent] if part.parent != "" else holder).add_child(mi)
		out[part.name] = mi
	return out


## Cừu đứng hai chân, cao khoảng 1,45 m.
static func _sheep(list: Array, wool: String) -> void:
	AnimalForms._add(list, "body", Vector3(0, 0.34, 0), func(lp: LowPoly) -> void:
		for b: Array in [[Vector3(0, 0.30, 0), Vector3(0.36, 0.34, 0.32)], [Vector3(0, 0.56, 0), Vector3(0.30, 0.26, 0.27)], [Vector3(-0.20, 0.24, 0.10), Vector3(0.20, 0.20, 0.20)],
				[Vector3(0.20, 0.26, 0.10), Vector3(0.20, 0.20, 0.20)], [Vector3(-0.16, 0.44, -0.14), Vector3(0.18, 0.17, 0.16)], [Vector3(0.17, 0.42, -0.13), Vector3(0.18, 0.18, 0.16)], [Vector3(0, 0.16, -0.16), Vector3(0.22, 0.18, 0.17)]]:
			lp.blob(b[0], b[1], wool, 0.07, 9, 6)
		lp.blob(Vector3(0, 0.20, 0.36), Vector3.ONE * 0.10, wool, 0.05, 7, 4))
	AnimalForms._add(list, "head", Vector3(0, 1.08, -0.02), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.10, -0.08), Vector3(0.155, 0.175, 0.20), "5a5266", 0.03, 9, 7)
		lp.blob(Vector3(0, 0.04, -0.23), Vector3(0.10, 0.085, 0.09), "6a6178", 0.02, 8, 5)
		lp.blob(Vector3(0, 0.27, 0.02), Vector3(0.20, 0.13, 0.19), wool, 0.06, 9, 6)
		lp.blob(Vector3(0, 0.12, 0.10), Vector3(0.18, 0.18, 0.12), wool, 0.06, 8, 5)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.235, 0.15, -0.01), Vector3(0.12, 0.045, 0.065), "6a6178", 0.0, 6, 4)
			lp.blob(Vector3(s * 0.075, 0.135, -0.235), Vector3(0.042, 0.050, 0.035), "f8f8ff", 0.0, 7, 5)
			lp.blob(Vector3(s * 0.078, 0.135, -0.262), Vector3(0.024, 0.032, 0.020), "14121a", 0.0, 6, 4))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		AnimalForms._add(list, "wing%d" % i, Vector3(s * 0.29, 0.92, 0), func(lp: LowPoly) -> void:
			lp.blob(Vector3(s * 0.03, -0.09, 0), Vector3(0.11, 0.16, 0.11), wool, 0.06, 7, 5)
			lp.tube([Vector3(s * 0.04, -0.16, 0), Vector3(s * 0.06, -0.38, -0.02)], 0.050, 0.044, 6, "5a5266")
			lp.blob(Vector3(s * 0.06, -0.41, -0.02), Vector3(0.055, 0.055, 0.060), "332e3f", 0.0, 6, 4))
		AnimalForms._add(list, "leg%d" % i, Vector3(s * 0.13, 0.38, 0), func(lp: LowPoly) -> void:
			lp.tube([Vector3(0, 0.04, 0), Vector3(0, -0.30, 0)], 0.075, 0.062, 7, "4c455a")
			lp.box(Vector3(0, -0.335, -0.03), Vector3(0.15, 0.09, 0.21), "332e3f"))


## Tay và chân: mỗi bên một khớp, `draw_arm`, `draw_leg` nhận (lp, bên trái -1 hay phải 1).
static func _limbs(list: Array, shoulder: Vector3, hip: Vector3, draw_arm: Callable, draw_leg: Callable) -> void:
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		AnimalForms._add(list, "wing%d" % i, shoulder * Vector3(s, 1, 1), draw_arm.bind(s))
		AnimalForms._add(list, "leg%d" % i, hip * Vector3(s, 1, 1), draw_leg.bind(s))


## Mắt to có tròng đen, cho dễ mến.
static func _eyes(lp: LowPoly, x: float, y: float, z: float, r: float, white := "f8f8ff", dark := "14121a") -> void:
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * x, y, z), Vector3(r, r * 1.15, r * 0.8), white, 0.0, 7, 5)
		lp.blob(Vector3(s * x * 1.04, y, z - r * 0.62), Vector3(r * 0.58, r * 0.72, r * 0.5), dark, 0.0, 6, 4)


## Lạc đà đứng thẳng: chân dài, một bướu sau lưng, cổ cong, lông mi dày.
static func _camel(list: Array, fur: String) -> void:
	var dark := Color(fur).darkened(0.28).to_html(false)
	AnimalForms._add(list, "body", Vector3(0, 0.62, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.26, 0), Vector3(0.30, 0.38, 0.27), fur, 0.04, 10, 7)
		lp.blob(Vector3(0, 0.02, 0.0), Vector3(0.25, 0.20, 0.23), fur, 0.04, 9, 5)
		lp.blob(Vector3(0, 0.44, 0.25), Vector3(0.21, 0.27, 0.20), dark, 0.06, 8, 6)
		lp.tube([Vector3(0, 0.0, 0.22), Vector3(0, -0.10, 0.34), Vector3(0, -0.34, 0.36)], 0.03, 0.02, 5, dark)
		lp.blob(Vector3(0, -0.38, 0.36), Vector3.ONE * 0.05, dark, 0.05, 6, 4))
	AnimalForms._add(list, "head", Vector3(0, 1.18, -0.02), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, -0.04, 0.0), Vector3(0, 0.10, -0.14), Vector3(0, 0.34, -0.19), Vector3(0, 0.50, -0.20)], 0.16, 0.10, 8, fur)
		lp.blob(Vector3(0, 0.55, -0.27), Vector3(0.135, 0.145, 0.19), fur, 0.03, 9, 6)
		lp.blob(Vector3(0, 0.48, -0.46), Vector3(0.105, 0.095, 0.13), Color(fur).lightened(0.25).to_html(false), 0.03, 8, 5)
		lp.blob(Vector3(0, 0.68, -0.22), Vector3(0.10, 0.06, 0.11), dark, 0.12, 7, 4)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.135, 0.68, -0.18), Vector3(0.045, 0.075, 0.035), dark, 0.0, 5, 4)
			lp.blob(Vector3(s * 0.045, 0.50, -0.585), Vector3(0.018, 0.012, 0.012), "4a3020", 0.0, 5, 3)
		_eyes(lp, 0.105, 0.59, -0.375, 0.042)
		for s: float in [-1.0, 1.0]:
			lp.box(Vector3(s * 0.112, 0.638, -0.385), Vector3(0.085, 0.018, 0.075), dark))
	_limbs(list, Vector3(0.27, 1.10, 0), Vector3(0.13, 0.62, 0), func(lp: LowPoly, s: float) -> void:
		lp.tube([Vector3(0, 0, 0), Vector3(s * 0.05, -0.24, 0.02), Vector3(s * 0.05, -0.46, -0.05)], 0.075, 0.055, 7, fur)
		lp.blob(Vector3(s * 0.05, -0.50, -0.06), Vector3(0.065, 0.055, 0.075), "7a5532", 0.0, 6, 4)
	, func(lp: LowPoly, _s: float) -> void:
		lp.tube([Vector3(0, 0.06, 0), Vector3(0, -0.28, -0.01), Vector3(0, -0.56, 0)], 0.095, 0.062, 7, fur)
		lp.blob(Vector3(0, -0.28, -0.02), Vector3(0.085, 0.07, 0.085), dark, 0.04, 6, 4)
		lp.box(Vector3(0, -0.575, -0.03), Vector3(0.17, 0.09, 0.22), "7a5532"))


## Quạ già đứng khoác đôi cánh như khoác áo choàng.
static func _crow(list: Array, ink: String) -> void:
	var pale := Color(ink).lightened(0.16).to_html(false)
	AnimalForms._add(list, "body", Vector3(0, 0.34, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.32, 0), Vector3(0.27, 0.40, 0.25), ink, 0.05, 10, 7)
		lp.blob(Vector3(0, 0.30, -0.08), Vector3(0.19, 0.32, 0.20), pale, 0.05, 9, 6)
		for k in 3:
			lp.blob(Vector3((k - 1) * 0.10, 0.02 - 0.02 * absf(k - 1.0), 0.30), Vector3(0.07, 0.035, 0.26), ink, 0.03, 6, 3)
		# Cổ lông xù.
		for i in 9:
			var a := i * TAU / 9.0
			lp.cone(Vector3(cos(a) * 0.13, 0.62, sin(a) * 0.12), 0.07, 0.0, 0.13, 5, pale))
	AnimalForms._add(list, "head", Vector3(0, 1.03, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.12, 0), Vector3(0.175, 0.18, 0.18), ink, 0.03, 9, 7)
		lp.tube([Vector3(0, 0.11, -0.12), Vector3(0, 0.10, -0.27), Vector3(0, 0.02, -0.43)], 0.070, 0.008, 6, "6d6670")
		lp.tube([Vector3(0, 0.06, -0.12), Vector3(0, 0.03, -0.32)], 0.045, 0.008, 5, "544d58")
		for k in 3:
			lp.cone(Vector3((k - 1) * 0.05, 0.26, 0.05 + 0.03 * k), 0.035, 0.0, 0.13, 4, pale)
		lp.glow = 0.35
		_eyes(lp, 0.100, 0.15, -0.115, 0.048, "ffe7a8", "1a1420")
		lp.glow = 0.0)
	_limbs(list, Vector3(0.24, 0.92, 0.02), Vector3(0.10, 0.36, 0), func(lp: LowPoly, s: float) -> void:
		lp.blob(Vector3(s * 0.03, -0.20, 0.02), Vector3(0.055, 0.27, 0.16), ink, 0.04, 8, 5)
		for k in 3:
			lp.blob(Vector3(s * 0.04, -0.44 + 0.03 * k, -0.05 + 0.08 * k), Vector3(0.028, 0.12, 0.045), pale, 0.0, 5, 4)
	, func(lp: LowPoly, _s: float) -> void:
		lp.tube([Vector3(0, 0.04, 0), Vector3(0, -0.30, 0)], 0.028, 0.022, 5, "8a7a5c")
		for k in 3:
			lp.tube([Vector3(0, -0.32, 0), Vector3((k - 1) * 0.07, -0.345, -0.13)], 0.020, 0.010, 4, "8a7a5c")
		lp.tube([Vector3(0, -0.32, 0), Vector3(0, -0.345, 0.09)], 0.018, 0.010, 4, "8a7a5c"))


## Robot vá víu: thân hộp, mặt màn hình có hai chấm mắt vàng ấm. Robot gác thì tròn, bay và có một mắt đỏ.
static func _robot(list: Array, coat: String) -> void:
	AnimalForms._add(list, "body", Vector3(0, 0.44, 0), func(lp: LowPoly) -> void:
		lp.box(Vector3(0, 0.30, 0), Vector3(0.48, 0.54, 0.38), coat)
		lp.box(Vector3(0, 0.0, 0), Vector3(0.36, 0.12, 0.30), "4b4a55")
		lp.box(Vector3(-0.10, 0.40, -0.195), Vector3(0.20, 0.16, 0.02), "d8cfc0")
		lp.box(Vector3(0.245, 0.26, 0.05), Vector3(0.02, 0.22, 0.18), "8a5a42")
		lp.box(Vector3(0, 0.30, 0.24), Vector3(0.32, 0.36, 0.14), "5d5c68")
		lp.glow = 0.7
		lp.blob(Vector3(0.13, 0.42, -0.20), Vector3(0.035, 0.035, 0.015), "7dffcf", 0.0, 7, 4)
		lp.blob(Vector3(0.13, 0.32, -0.20), Vector3(0.028, 0.028, 0.015), "ffb84a", 0.0, 7, 4)
		lp.glow = 0.0
		lp.tube([Vector3(0, 0.55, 0), Vector3(0, 0.66, 0)], 0.075, 0.075, 8, "4b4a55"))
	AnimalForms._add(list, "head", Vector3(0, 1.10, 0), func(lp: LowPoly) -> void:
		lp.box(Vector3(0, 0.18, 0), Vector3(0.42, 0.33, 0.36), coat)
		lp.box(Vector3(0, 0.18, -0.175), Vector3(0.34, 0.24, 0.03), "17202e")
		lp.glow = 0.9
		for s: float in [-1.0, 1.0]:
			lp.box(Vector3(s * 0.085, 0.20, -0.195), Vector3(0.055, 0.085, 0.012), "ffd76a")
		lp.box(Vector3(0, 0.105, -0.195), Vector3(0.10, 0.018, 0.012), "ffd76a")
		lp.glow = 0.0
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(s * 0.20, 0.18, 0), Vector3(s * 0.26, 0.18, 0)], 0.065, 0.065, 8, "8a5a42")
		lp.tube([Vector3(0.12, 0.33, 0.06), Vector3(0.15, 0.56, 0.08)], 0.012, 0.010, 4, "b0b4c0")
		lp.glow = 0.8
		lp.blob(Vector3(0.15, 0.58, 0.08), Vector3.ONE * 0.032, "ffb84a", 0.0, 6, 4)
		lp.glow = 0.0)
	_limbs(list, Vector3(0.28, 0.92, 0), Vector3(0.12, 0.42, 0), func(lp: LowPoly, s: float) -> void:
		lp.blob(Vector3(s * 0.01, 0, 0), Vector3(0.075, 0.075, 0.075), "4b4a55", 0.0, 7, 5)
		lp.tube([Vector3(s * 0.03, -0.03, 0), Vector3(s * 0.05, -0.36, -0.03)], 0.038, 0.038, 6, "7f8390")
		lp.box(Vector3(s * 0.05, -0.41, -0.03), Vector3(0.10, 0.11, 0.12), coat)
	, func(lp: LowPoly, _s: float) -> void:
		lp.tube([Vector3(0, 0.02, 0), Vector3(0, -0.34, 0)], 0.045, 0.045, 6, "7f8390")
		lp.box(Vector3(0, -0.375, -0.04), Vector3(0.17, 0.09, 0.26), "4b4a55"))


## Thằn lằn hiền: da sáng, bụng kem, mắt to, mào lá. Không có khe nứt rực lửa như thằn lằn magma.
static func _lizard(list: Array, skin: String) -> void:
	var dark := Color(skin).darkened(0.30).to_html(false)
	AnimalForms._add(list, "body", Vector3(0, 0.38, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.30, 0), Vector3(0.23, 0.38, 0.22), skin, 0.04, 10, 7)
		lp.blob(Vector3(0, 0.27, -0.07), Vector3(0.18, 0.33, 0.18), "f3e2bd", 0.03, 9, 6)
		lp.tube([Vector3(0, 0.04, 0.12), Vector3(0, -0.10, 0.36), Vector3(0.05, -0.26, 0.62), Vector3(0.16, -0.30, 0.86)], 0.15, 0.03, 8, skin)
		for i in 4:
			lp.cone(Vector3(0, 0.14 + i * 0.13, 0.21 - 0.02 * i), 0.05, 0.0, 0.12, 4, dark))
	AnimalForms._add(list, "head", Vector3(0, 1.08, -0.02), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.12, -0.05), Vector3(0.175, 0.155, 0.20), skin, 0.03, 10, 7)
		lp.blob(Vector3(0, 0.07, -0.24), Vector3(0.125, 0.085, 0.14), Color(skin).lightened(0.12).to_html(false), 0.03, 9, 5)
		lp.blob(Vector3(0, 0.02, -0.20), Vector3(0.12, 0.05, 0.15), "f3e2bd", 0.02, 8, 4)
		_eyes(lp, 0.118, 0.205, -0.135, 0.058, "fff3c8")
		for s: float in [-1.0, 1.0]:
			for k in 3:
				lp.cone(Vector3(s * (0.13 + 0.02 * k), 0.10 + 0.07 * k, 0.08), 0.045, 0.0, 0.15, 4, dark)
		for k in 3:
			lp.cone(Vector3(0, 0.25 - 0.03 * k, 0.02 + 0.07 * k), 0.045, 0.0, 0.10, 4, dark))
	_limbs(list, Vector3(0.21, 0.94, -0.02), Vector3(0.12, 0.38, 0), func(lp: LowPoly, s: float) -> void:
		lp.tube([Vector3.ZERO, Vector3(s * 0.07, -0.19, 0), Vector3(s * 0.05, -0.38, -0.06)], 0.060, 0.045, 7, skin)
		lp.blob(Vector3(s * 0.05, -0.42, -0.07), Vector3(0.06, 0.045, 0.07), dark, 0.0, 6, 4)
	, func(lp: LowPoly, s: float) -> void:
		lp.tube([Vector3(0, 0.04, 0), Vector3(s * 0.04, -0.16, -0.03), Vector3(0, -0.33, 0)], 0.085, 0.055, 7, skin)
		lp.blob(Vector3(0, -0.345, -0.06), Vector3(0.085, 0.035, 0.13), dark, 0.0, 7, 4))


## Rùa đứng thẳng, mai trên lưng. `shell` là màu mai.
static func _turtle(list: Array, shell: String) -> void:
	var skin := "9db87a"
	AnimalForms._add(list, "body", Vector3(0, 0.26, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.34, -0.02), Vector3(0.27, 0.38, 0.20), "f0dda8", 0.02, 10, 7)
		for y: float in [0.16, 0.34, 0.52]:
			lp.tube([Vector3(-0.19, y, -0.185), Vector3(0, y - 0.02, -0.222), Vector3(0.19, y, -0.185)], 0.010, 0.010, 4, "c9ad6c")
		lp.blob(Vector3(0, 0.36, 0.12), Vector3(0.35, 0.42, 0.26), shell, 0.03, 11, 8)
		lp.blob(Vector3(0, 0.35, 0.06), Vector3(0.375, 0.445, 0.13), Color(shell).darkened(0.35).to_html(false), 0.02, 12, 6)
		for v: Vector2 in [Vector2(0, 0.38), Vector2(-0.17, 0.52), Vector2(0.17, 0.52), Vector2(-0.18, 0.22), Vector2(0.18, 0.22), Vector2(0, 0.64), Vector2(0, 0.12)]:
			var off := 1.0 - pow(v.x / 0.35, 2.0) - pow((v.y - 0.36) / 0.42, 2.0)
			lp.blob(Vector3(v.x, v.y, 0.11 + 0.26 * sqrt(maxf(off, 0.0))), Vector3(0.095, 0.10, 0.035), Color(shell).lightened(0.22).to_html(false), 0.05, 6, 4)
		lp.cone(Vector3(0, -0.02, 0.24), 0.06, 0.0, 0.10, 5, skin))
	AnimalForms._add(list, "head", Vector3(0, 0.98, -0.06), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, -0.10, 0.02), Vector3(0, 0.08, -0.05)], 0.105, 0.095, 8, skin)
		lp.blob(Vector3(0, 0.13, -0.09), Vector3(0.150, 0.140, 0.170), skin, 0.02, 10, 7)
		lp.blob(Vector3(0, 0.08, -0.22), Vector3(0.095, 0.070, 0.085), "b4cc90", 0.02, 8, 5)
		_eyes(lp, 0.095, 0.165, -0.190, 0.044)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.098, 0.205, -0.185), Vector3(0.052, 0.028, 0.045), "7f9a5e", 0.0, 6, 3))
	_limbs(list, Vector3(0.28, 0.80, -0.04), Vector3(0.14, 0.28, -0.01), func(lp: LowPoly, s: float) -> void:
		lp.tube([Vector3.ZERO, Vector3(s * 0.08, -0.18, -0.02), Vector3(s * 0.07, -0.33, -0.07)], 0.070, 0.055, 7, skin)
		lp.blob(Vector3(s * 0.07, -0.36, -0.08), Vector3(0.07, 0.05, 0.08), "7f9a5e", 0.0, 7, 4)
	, func(lp: LowPoly, _s: float) -> void:
		lp.tube([Vector3(0, 0.05, 0), Vector3(0, -0.20, 0)], 0.105, 0.095, 8, skin)
		lp.blob(Vector3(0, -0.235, -0.04), Vector3(0.11, 0.045, 0.14), "7f9a5e", 0.0, 7, 4))


## Đồ đội và đồ đeo.
static func _dress(list: Array, wear: Dictionary, build: Dictionary) -> void:
	var girth: float = build.girth
	var eyes: Vector3 = build.eyes
	if wear.has("hat"):
		AnimalForms._sub(list, "head", "hat", build.crown, _hat.bind(wear, build.r))
	if wear.has("glasses"):
		AnimalForms._sub(list, "head", "glasses", Vector3(0, eyes.y, eyes.z), func(lp: LowPoly) -> void:
			for s: float in [-1.0, 1.0]:
				var ring: Array = []
				for i in 11:
					var a := TAU * i / 10.0
					ring.append(Vector3(s * eyes.x + cos(a) * 0.056, sin(a) * 0.056, absf(cos(a)) * 0.01))
				lp.tube(ring, 0.010, 0.010, 4, wear.glasses)
				lp.tube([Vector3(s * 0.15, 0, 0.01), Vector3(s * 0.18, 0.02, 0.16)], 0.008, 0.008, 4, wear.glasses)
			lp.tube([Vector3(-0.03, 0.005, 0), Vector3(0.03, 0.005, 0)], 0.009, 0.009, 4, wear.glasses))
	if wear.has("scarf") or wear.has("shawl") or wear.has("apron"):
		AnimalForms._sub(list, "body", "cloth", build.neck, func(lp: LowPoly) -> void:
			if wear.has("scarf"):
				lp.tube([Vector3(0, -0.055, 0.01), Vector3(0, 0.0, 0.0), Vector3(0, 0.055, 0.0)], girth * 1.18, girth * 1.05, 11, wear.scarf)
				_strip(lp, Vector3(0.09, -0.03, -girth * 1.12), 0.10, 0.30, wear.scarf)
			if wear.has("shawl"):
				lp.tube([Vector3(0, -0.24, 0.02), Vector3(0, -0.10, 0.01), Vector3(0, 0.03, 0)], girth * 2.02, girth * 0.95, 13, wear.shawl)
				for i in 13:
					var a := i * TAU / 13.0
					lp.blob(Vector3(cos(a) * girth * 2.0, -0.27, sin(a) * girth * 2.0 + 0.02), Vector3(0.022, 0.04, 0.022), "f4efe2", 0.0, 5, 3)
				lp.blob(Vector3(0, -0.04, -girth * 1.32), Vector3.ONE * 0.035, "ffd257", 0.0, 6, 4)
			if wear.has("apron"):
				var front: float = -float(build.front) - build.neck.z
				lp.box(Vector3(0, -0.40, front), Vector3(0.30, 0.42, 0.030), wear.apron)
				lp.box(Vector3(0, -0.46, front - 0.02), Vector3(0.17, 0.11, 0.02), "8a6a4c"))
	if wear.has("basket"):
		AnimalForms._sub(list, "wing1", "basket", Vector3(0.08, -0.44, -0.06), func(lp: LowPoly) -> void:
			lp.cone(Vector3(0, -0.24, 0), 0.10, 0.15, 0.16, 9, wear.basket)
			lp.tube([Vector3(-0.13, -0.08, 0), Vector3(-0.07, 0.03, 0), Vector3(0.07, 0.03, 0), Vector3(0.13, -0.08, 0)], 0.012, 0.012, 4, wear.basket)
			for i in 5:
				lp.blob(Vector3(cos(i * 1.3) * 0.08, -0.07, sin(i * 1.3) * 0.08), Vector3.ONE * 0.042, ["ff9fc0", "ffd257", "b9a8ff"][i % 3], 0.05, 6, 4))


static func _strip(lp: LowPoly, at: Vector3, wide: float, long: float, hex: String) -> void:
	lp.box(at + Vector3(0, -long * 0.5, 0), Vector3(wide, long, 0.035), hex)
	lp.box(at + Vector3(0, -long, 0), Vector3(wide, 0.045, 0.038), "f4f1e8")


## Mũ; r là bán kính đầu, gốc ở đỉnh đầu.
static func _hat(lp: LowPoly, wear: Dictionary, r: float) -> void:
	var tone: String = wear.get("tone", "c0593f")
	match wear.get("hat", ""):
		"cap":
			lp.blob(Vector3(0, -0.02, 0.0), Vector3(r * 1.10, 0.075, r * 1.15), tone, 0.02, 10, 5)
			lp.blob(Vector3(0, -0.035, -r * 0.95), Vector3(r * 0.75, 0.018, 0.085), "4a3a30", 0.0, 9, 3)
			lp.blob(Vector3(0, 0.05, 0), Vector3.ONE * 0.022, "f4f1e8", 0.0, 6, 4)
		"straw":
			lp.cone(Vector3(0, -0.055, 0), r * 1.95, r * 1.85, 0.025, 14, tone)
			lp.tube([Vector3(0, -0.04, 0), Vector3(0, 0.10, 0)], r * 1.02, r * 0.80, 12, tone)
			lp.blob(Vector3(0, 0.10, 0), Vector3(r * 0.80, 0.03, r * 0.80), tone, 0.0, 12, 4)
			lp.tube([Vector3(0, -0.02, 0), Vector3(0, 0.03, 0)], r * 1.05, r * 0.99, 12, "8a4a3a")
		"flowers":
			for i in 9:
				var a := i * TAU / 9.0
				lp.blob(Vector3(cos(a) * r * 1.02, -0.05, sin(a) * r * 1.02), Vector3.ONE * 0.048, ["ff9fc0", "ffd257", "fffaf0"][i % 3], 0.08, 6, 4)
				lp.blob(Vector3(cos(a + 0.35) * r * 1.02, -0.07, sin(a + 0.35) * r * 1.02), Vector3(0.05, 0.02, 0.05), "6f9f48", 0.0, 5, 3)
		"captain":
			lp.tube([Vector3(0, -0.07, 0), Vector3(0, 0.02, 0)], r * 1.04, r * 1.08, 12, "24314f")
			lp.blob(Vector3(0, 0.05, 0), Vector3(r * 1.42, 0.055, r * 1.42), "f8fafc", 0.0, 12, 5)
			lp.blob(Vector3(0, -0.06, -r * 1.05), Vector3(r * 0.70, 0.016, 0.07), "151b2c", 0.0, 9, 3)
			lp.blob(Vector3(0, -0.02, -r * 1.10), Vector3(0.04, 0.04, 0.02), "ffd257", 0.0, 6, 4)
		"beanie":
			lp.tube([Vector3(0, -0.09, 0), Vector3(0, -0.02, 0)], r * 1.10, r * 1.08, 12, "f4f1e8")
			lp.blob(Vector3(0, -0.02, 0), Vector3(r * 1.04, 0.13, r * 1.04), tone, 0.0, 12, 6)
			lp.blob(Vector3(0, 0.13, 0), Vector3.ONE * 0.055, "f4f1e8", 0.08, 7, 5)
		"earmuffs":
			var band: Array = []
			for i in 9:
				var a := PI * i / 8.0
				band.append(Vector3(cos(a) * r * 1.12, -0.14 + sin(a) * 0.17, 0))
			lp.tube(band, 0.022, 0.022, 5, tone)
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(s * r * 1.12, -0.14, 0), Vector3(0.05, 0.085, 0.085), "ffd9ea", 0.06, 8, 5)
		"turban":
			for i in 3:
				lp.tube([Vector3(0, -0.08 + i * 0.055, 0), Vector3(0, -0.01 + i * 0.055, 0)], r * (1.22 - 0.16 * i), r * (1.12 - 0.20 * i), 11, tone if i % 2 == 0 else Color(tone).lightened(0.18).to_html(false))
			lp.blob(Vector3(0, 0.10, 0), Vector3(r * 0.62, 0.06, r * 0.62), tone, 0.0, 9, 4)
			lp.blob(Vector3(0, -0.01, -r * 1.15), Vector3(0.035, 0.045, 0.02), "7fe8d0", 0.0, 6, 4)
		"tophat":
			lp.cone(Vector3(0, -0.03, 0), r * 1.65, r * 1.65, 0.022, 14, tone)
			lp.tube([Vector3(0, -0.03, 0), Vector3(0.01, 0.12, 0), Vector3(-0.02, 0.27, 0.02)], r * 0.94, r * 1.02, 12, tone)
			lp.blob(Vector3(-0.02, 0.27, 0.02), Vector3(r * 1.02, 0.015, r * 1.02), tone, 0.0, 12, 3)
			lp.tube([Vector3(0, -0.005, 0), Vector3(0, 0.05, 0)], r * 0.98, r * 0.99, 12, "7a4a8a")
		"goggles":
			lp.tube([Vector3(0, -0.10, 0), Vector3(0, -0.055, 0)], r * 1.06, r * 1.04, 12, "4a3a30")
			for s: float in [-1.0, 1.0]:
				lp.tube([Vector3(s * 0.065, -0.075, -r * 0.95), Vector3(s * 0.068, -0.075, -r * 1.25)], 0.055, 0.052, 9, tone)
				lp.blob(Vector3(s * 0.068, -0.075, -r * 1.26), Vector3(0.044, 0.044, 0.012), "9fe3ff", 0.0, 8, 4)
		"bow":
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(s * 0.085, 0.02, 0.0), Vector3(0.085, 0.060, 0.035), tone, 0.04, 7, 5)
			lp.blob(Vector3(0, 0.02, -0.005), Vector3.ONE * 0.035, Color(tone).darkened(0.2).to_html(false), 0.0, 6, 4)
		"pot":
			lp.tube([Vector3(0, -0.09, 0), Vector3(0, 0.08, 0)], r * 1.10, r * 1.02, 12, tone)
			lp.blob(Vector3(0, 0.08, 0), Vector3(r * 1.02, 0.02, r * 1.02), tone, 0.0, 12, 3)
			lp.tube([Vector3(r * 1.0, -0.02, 0), Vector3(r * 2.2, 0.02, 0)], 0.022, 0.018, 5, "3b3e4a")
		"lotus":
			lp.blob(Vector3(0, -0.045, 0), Vector3(r * 1.7, 0.02, r * 1.7), "6fae5c", 0.05, 11, 3)
			for i in 8:
				var a := i * TAU / 8.0
				lp.blob(Vector3(cos(a) * 0.065, 0.02, sin(a) * 0.065), Vector3(0.045, 0.075, 0.045), "ffb3cc" if i % 2 else "ffd9e6", 0.03, 6, 4)
			lp.blob(Vector3(0, 0.03, 0), Vector3(0.035, 0.05, 0.035), "ffe07a", 0.0, 6, 4)
		"hood":
			lp.blob(Vector3(0, -0.12, 0.055), Vector3(r * 1.28, 0.22, r * 1.10), tone, 0.03, 11, 7)
			var fur: Array = []
			for i in 13:
				var a := TAU * i / 12.0
				fur.append(Vector3(cos(a) * r * 1.16, -0.12 + sin(a) * 0.205, -0.045))
			lp.tube(fur, 0.042, 0.042, 6, "f3ead8")
