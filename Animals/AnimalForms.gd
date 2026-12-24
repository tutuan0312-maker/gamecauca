class_name AnimalForms
extends RefCounted
## Hình các con thú, dựng bằng LowPoly và chia thành khớp để cử động. Mặt quay về -Z, chân chạm y = 0.
## create() trả về {tên khớp: Node3D}: body, head, jaw, tail, leg0.., wing0.., claw0.., eye.

static var _made := {}  ## loài -> [{name, at, mesh, parent}]
static var _mat: ShaderMaterial


static func create(kind: String, holder: Node3D) -> Dictionary:
	if not _made.has(kind):
		var list: Array = []
		_build(kind, list)
		_made[kind] = list
	var out := {}
	for part: Dictionary in _made[kind]:
		var mi := MeshInstance3D.new()
		mi.mesh = part.mesh
		mi.material_override = material()
		mi.position = part.at
		(out[part.parent] if part.parent != "" else holder).add_child(mi)
		out[part.name] = mi
	return out


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	return _mat


## Thêm một khớp. Hình bên trong tính theo gốc khớp.
static func _add(list: Array, name: String, at: Vector3, draw: Callable) -> void:
	_sub(list, "", name, at, draw)


## Khớp gắn vào một khớp khác.
static func _sub(list: Array, parent: String, name: String, at: Vector3, draw: Callable) -> void:
	var lp := LowPoly.new(hash(name) + list.size())
	lp.grad = 0.22
	draw.call(lp)
	list.append({name = name, at = at, mesh = lp.mesh(), parent = parent})


## Bốn chân: trái trước, phải trước, trái sau, phải sau.
static func _legs(list: Array, x: float, front: float, back: float, high: float, thick: float, hex: String, foot: String, wide := 1.25) -> void:
	for i in 4:
		var s := -1.0 if i % 2 == 0 else 1.0
		_add(list, "leg%d" % i, Vector3(s * x, high, front if i < 2 else back), func(lp: LowPoly) -> void:
			lp.tube([Vector3(0, 0.06, 0), Vector3(0, -high * 0.5, 0.03), Vector3(0, -high + 0.05, 0)], thick, thick * 0.72, 6, hex)
			lp.box(Vector3(0, -high + 0.05, -thick * 0.35), Vector3(thick * 2.0 * wide, 0.10, thick * 2.7 * wide), foot))


static func _eyes(lp: LowPoly, x: float, y: float, z: float, size: float, hex := "17151c") -> void:
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * x, y, z), Vector3.ONE * size, hex, 0.0, 6, 4)


static func _build(kind: String, list: Array) -> void:
	match kind:
		"sheep": _sheep(list)
		"camel": _camel(list)
		"penguin": _penguin(list)
		"crow": _crow(list)
		"whale": _whale(list)
		"scorpion": _scorpion(list)
		"bear": _bear(list)
		"shark": _shark(list)
		"croc": _croc(list)
		"lizard": _lizard(list)
		"guard": _guard(list)
		_: _butterfly(list, kind)


## Cừu mây: người là một cụm mây trắng, chân và mặt sẫm.
static func _sheep(list: Array) -> void:
	_add(list, "body", Vector3(0, 0.78, 0), func(lp: LowPoly) -> void:
		for b: Array in [[Vector3(0, 0, 0), 0.50], [Vector3(-0.26, 0.10, 0.28), 0.36], [Vector3(0.26, 0.06, 0.30), 0.36], [Vector3(-0.24, 0.10, -0.26), 0.35],
				[Vector3(0.25, 0.12, -0.24), 0.35], [Vector3(0, 0.34, 0.06), 0.36], [Vector3(0, 0.10, 0.52), 0.30], [Vector3(0, -0.12, 0), 0.42]]:
			lp.blob(b[0], Vector3(1, 0.88, 1) * b[1], "f7f9ff", 0.07, 9, 6)
		lp.blob(Vector3(0, 0.18, 0.80), Vector3.ONE * 0.13, "ffffff", 0.05, 7, 4))
	_add(list, "head", Vector3(0, 0.98, -0.50), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0, -0.16), Vector3(0.17, 0.19, 0.26), "5a5266", 0.04, 8, 6)
		lp.blob(Vector3(0, 0.19, -0.02), Vector3(0.21, 0.14, 0.18), "ffffff", 0.06, 8, 5)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.25, 0.05, -0.04), Vector3(0.13, 0.05, 0.07), "6a6178", 0.0, 6, 3)
			lp.blob(Vector3(s * 0.115, 0.05, -0.30), Vector3(0.045, 0.055, 0.04), "f8f8ff", 0.0, 6, 4)
			lp.blob(Vector3(s * 0.125, 0.05, -0.33), Vector3(0.025, 0.035, 0.025), "14121a", 0.0, 5, 3))
	_legs(list, 0.22, -0.24, 0.30, 0.50, 0.065, "4c455a", "332e3f")


static func _camel(list: Array) -> void:
	var fur := "c99a5b"
	_add(list, "body", Vector3(0, 1.72, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3.ZERO, Vector3(0.46, 0.44, 0.98), fur, 0.05, 10, 7)
		lp.blob(Vector3(0, 0.44, -0.34), Vector3(0.27, 0.38, 0.32), "b8874a", 0.07, 8, 6)
		lp.blob(Vector3(0, 0.42, 0.38), Vector3(0.27, 0.36, 0.32), "b8874a", 0.07, 8, 6)
		lp.tube([Vector3(0, 0.12, 0.95), Vector3(0, -0.2, 1.16), Vector3(0, -0.55, 1.14)], 0.05, 0.035, 5, "a87a42")
		lp.blob(Vector3(0, -0.60, 1.14), Vector3.ONE * 0.08, "7d5730", 0.05, 6, 4))
	_add(list, "head", Vector3(0, 1.76, -0.84), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, -0.02, 0.10), Vector3(0, -0.12, -0.38), Vector3(0, 0.28, -0.70), Vector3(0, 0.72, -0.76)], 0.23, 0.14, 8, fur)
		lp.blob(Vector3(0, 0.82, -0.88), Vector3(0.16, 0.16, 0.24), fur, 0.04, 8, 6)
		lp.blob(Vector3(0, 0.75, -1.12), Vector3(0.12, 0.11, 0.17), "ddb67c", 0.04, 8, 5)
		lp.blob(Vector3(0, 0.96, -0.78), Vector3(0.12, 0.07, 0.12), "9a6d38", 0.1, 7, 4)
		_eyes(lp, 0.14, 0.88, -0.96, 0.035)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.15, 0.98, -0.74), Vector3(0.05, 0.08, 0.04), "b8874a", 0.0, 5, 3))
	_legs(list, 0.27, -0.62, 0.62, 1.42, 0.10, fur, "8a6334", 1.15)


static func _penguin(list: Array) -> void:
	_add(list, "body", Vector3(0, 0.10, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.36, 0.02), Vector3(0.24, 0.40, 0.22), "27304a", 0.03, 10, 8)
		lp.blob(Vector3(0, 0.33, -0.05), Vector3(0.19, 0.34, 0.19), "f6f8fc", 0.02, 10, 8)
		lp.blob(Vector3(0, 0.72, -0.12), Vector3(0.10, 0.05, 0.09), "ffb648", 0.05, 7, 4)
		lp.cone(Vector3(0, 0.06, 0.20), 0.09, 0.0, 0.10, 4, "1d2438"))
	_add(list, "head", Vector3(0, 0.84, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.05, 0), Vector3(0.17, 0.17, 0.17), "27304a", 0.02, 10, 7)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.085, 0.04, -0.08), Vector3(0.075, 0.085, 0.09), "f6f8fc", 0.0, 7, 5)
			lp.blob(Vector3(s * 0.095, 0.07, -0.155), Vector3.ONE * 0.026, "0c0d14", 0.0, 5, 4)
		lp.tube([Vector3(0, 0.02, -0.14), Vector3(0, 0.0, -0.29)], 0.05, 0.008, 5, "ff9a3c"))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_add(list, "wing%d" % i, Vector3(s * 0.22, 0.66, 0.02), func(lp: LowPoly) -> void:
			lp.blob(Vector3(s * 0.03, -0.20, 0), Vector3(0.035, 0.24, 0.10), "1f2740", 0.03, 7, 5))
		_add(list, "leg%d" % i, Vector3(s * 0.11, 0.12, 0), func(lp: LowPoly) -> void:
			lp.blob(Vector3(0, -0.09, -0.07), Vector3(0.09, 0.035, 0.14), "ff9a3c", 0.04, 6, 3))


static func _crow(list: Array) -> void:
	_add(list, "body", Vector3(0, 0.30, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3.ZERO, Vector3(0.13, 0.13, 0.25), "23202e", 0.05, 8, 6)
		lp.blob(Vector3(0, 0.0, 0.33), Vector3(0.08, 0.025, 0.18), "1a1824", 0.05, 6, 3)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(s * 0.06, -0.10, 0.02), Vector3(s * 0.06, -0.29, 0.0)], 0.014, 0.012, 4, "4a4452"))
	_add(list, "head", Vector3(0, 0.42, -0.20), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.03, -0.03), Vector3(0.095, 0.095, 0.11), "262333", 0.03, 8, 6)
		lp.tube([Vector3(0, 0.02, -0.11), Vector3(0, 0.0, -0.26)], 0.036, 0.006, 5, "57505e")
		lp.glow = 0.5
		_eyes(lp, 0.075, 0.06, -0.08, 0.018, "ff5a4a")
		lp.glow = 0.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_add(list, "wing%d" % i, Vector3(s * 0.10, 0.36, -0.02), func(lp: LowPoly) -> void:
			lp.blob(Vector3(s * 0.20, 0, 0.03), Vector3(0.22, 0.018, 0.13), "2a2638", 0.04, 7, 3)
			for k in 4:
				lp.blob(Vector3(s * (0.36 + k * 0.035), 0, 0.15 - k * 0.07), Vector3(0.15 - k * 0.012, 0.012, 0.035), "1c1926", 0.0, 5, 3))


static func _butterfly(list: Array, kind: String) -> void:
	var tone: Array = {"butterfly0": ["ffb84a", "ff7a3c"], "butterfly1": ["7fc4ff", "3f7df0"], "butterfly2": ["ffa8d8", "e2589c"], "butterfly3": ["fffbe8", "ffe07a"]}[kind]
	_add(list, "body", Vector3.ZERO, func(lp: LowPoly) -> void:
		lp.blob(Vector3.ZERO, Vector3(0.022, 0.022, 0.12), "3a2f38", 0.0, 5, 4)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(0, 0.01, -0.10), Vector3(s * 0.05, 0.07, -0.19)], 0.005, 0.004, 3, "3a2f38"))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_add(list, "wing%d" % i, Vector3(s * 0.015, 0.01, 0), func(lp: LowPoly) -> void:
			lp.blob(Vector3(s * 0.13, 0, -0.06), Vector3(0.14, 0.006, 0.10), tone[0], 0.05, 7, 3)
			lp.blob(Vector3(s * 0.10, 0, 0.09), Vector3(0.10, 0.006, 0.08), tone[1], 0.05, 7, 3))


## Cá voi dài 15 m. y = 0 là tâm thân.
static func _whale(list: Array) -> void:
	_add(list, "body", Vector3.ZERO, func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0, -1.6), Vector3(2.15, 1.85, 5.2), "3d5f8a", 0.03, 14, 10)
		lp.blob(Vector3(0, -0.55, -2.2), Vector3(1.95, 1.55, 4.4), "cfe0ec", 0.02, 14, 9)
		lp.tube([Vector3(0, 0.1, 1.6), Vector3(0, 0.05, 4.0), Vector3(0, 0.0, 6.0)], 1.45, 0.5, 11, "3d5f8a")
		for i in 6:
			var x := (i - 2.5) * 0.55
			lp.tube([Vector3(x, -1.55 + absf(x) * 0.28, -5.4), Vector3(x * 1.05, -2.02 + absf(x) * 0.24, -2.6), Vector3(x, -1.75 + absf(x) * 0.25, 0.2)], 0.05, 0.03, 4, "9fb8cc")
		lp.cone(Vector3(0, 1.45, 1.4), 0.55, 0.0, 0.7, 4, "35557d")
		lp.blob(Vector3(0, 1.78, -3.6), Vector3(0.28, 0.12, 0.35), "27415f", 0.0, 7, 4)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 1.78, 0.0, -4.5), Vector3(0.18, 0.18, 0.18), "f4f8fb", 0.0, 7, 5)
			lp.blob(Vector3(s * 1.90, 0.0, -4.58), Vector3.ONE * 0.11, "10141c", 0.0, 6, 4)
			for k in 5:
				lp.blob(Vector3(s * (0.5 + k * 0.17), 1.55 - k * 0.16, -4.6 + k * 0.7), Vector3.ONE * (0.10 + 0.03 * (k % 2)), "dfe8ee", 0.1, 6, 4))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_add(list, "wing%d" % i, Vector3(s * 1.7, -0.6, -2.4), func(lp: LowPoly) -> void:
			lp.blob(Vector3(s * 1.5, 0, 0.5), Vector3(1.7, 0.16, 0.62), "35557d", 0.04, 9, 4))
	_add(list, "tail", Vector3(0, 0, 5.8), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, 0, -0.2), Vector3(0, 0, 1.0)], 0.5, 0.25, 8, "3d5f8a")
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 1.15, 0, 1.45), Vector3(1.35, 0.13, 0.62), "35557d", 0.05, 8, 4))


## Bọ cạp sa mạc to bằng con bò.
static func _scorpion(list: Array) -> void:
	var shell := "a5522c"
	_add(list, "body", Vector3(0, 0.55, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0, -0.55), Vector3(0.52, 0.25, 0.55), shell, 0.04, 9, 5)
		for i in 5:
			lp.blob(Vector3(0, 0.02, -0.1 + i * 0.26), Vector3(0.55 - i * 0.06, 0.24 - i * 0.015, 0.21), "b9633a" if i % 2 == 0 else shell, 0.03, 9, 5)
		lp.glow = 0.55
		_eyes(lp, 0.14, 0.20, -0.92, 0.055, "ffd23c")
		lp.glow = 0.0)
	for i in 6:
		var s := -1.0 if i % 2 == 0 else 1.0
		_add(list, "leg%d" % i, Vector3(s * 0.40, 0.52, -0.45 + (i / 2) * 0.42), func(lp: LowPoly) -> void:
			lp.tube([Vector3.ZERO, Vector3(s * 0.45, 0.28, 0.02), Vector3(s * 0.88, -0.50, 0.08)], 0.075, 0.03, 5, "8a4021"))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_add(list, "claw%d" % i, Vector3(s * 0.38, 0.52, -0.85), func(lp: LowPoly) -> void:
			lp.tube([Vector3.ZERO, Vector3(s * 0.38, 0.05, -0.25), Vector3(s * 0.32, 0.05, -0.70)], 0.10, 0.09, 6, "8a4021")
			lp.blob(Vector3(s * 0.30, 0.06, -0.95), Vector3(0.20, 0.15, 0.30), "c46b3e", 0.04, 8, 5)
			for k: float in [-1.0, 1.0]:
				lp.tube([Vector3(s * 0.30 + k * 0.12, 0.06, -1.12), Vector3(s * 0.30 + k * 0.17, 0.06, -1.36), Vector3(s * 0.30 + k * 0.03, 0.06, -1.56)], 0.085, 0.012, 5, "7a371c"))
	_add(list, "tail", Vector3(0, 0.60, 1.05), func(lp: LowPoly) -> void:
		var pts := [Vector3.ZERO, Vector3(0, 0.40, 0.50), Vector3(0, 1.05, 0.62), Vector3(0, 1.62, 0.25), Vector3(0, 1.80, -0.40)]
		for i in 4:
			lp.tube([pts[i], pts[i + 1]], 0.20 - i * 0.02, 0.16 - i * 0.02, 7, shell if i % 2 == 0 else "b9633a")
			lp.blob(pts[i + 1], Vector3.ONE * (0.20 - i * 0.02), "8a4021", 0.04, 7, 5)
		lp.glow = 0.45
		lp.tube([Vector3(0, 1.78, -0.48), Vector3(0, 1.62, -0.82), Vector3(0, 1.30, -0.98)], 0.13, 0.008, 6, "ffb02e")
		lp.glow = 0.0)


static func _bear(list: Array) -> void:
	var fur := "eef2f6"
	_add(list, "body", Vector3(0, 1.22, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0, 0.30), Vector3(0.68, 0.64, 0.95), fur, 0.05, 10, 7)
		lp.blob(Vector3(0, 0.14, -0.55), Vector3(0.62, 0.60, 0.72), "f8fafc", 0.05, 10, 7)
		lp.blob(Vector3(0, 0.05, 1.22), Vector3.ONE * 0.15, "ffffff", 0.05, 6, 4))
	_add(list, "head", Vector3(0, 1.48, -1.12), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, -0.02, 0.35), Vector3(0, 0.0, -0.10)], 0.44, 0.34, 9, fur)
		lp.blob(Vector3(0, 0.04, -0.28), Vector3(0.36, 0.33, 0.38), "f8fafc", 0.03, 10, 7)
		lp.blob(Vector3(0, -0.03, -0.66), Vector3(0.19, 0.15, 0.26), "e4e9ee", 0.03, 8, 5)
		lp.blob(Vector3(0, 0.04, -0.90), Vector3(0.09, 0.07, 0.06), "191a20", 0.0, 6, 4)
		_eyes(lp, 0.19, 0.14, -0.58, 0.05)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.27, 0.33, -0.14), Vector3(0.12, 0.12, 0.07), "dfe5ea", 0.0, 7, 4))
	_sub(list, "head", "jaw", Vector3(0, -0.12, -0.42), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, -0.05, -0.20), Vector3(0.15, 0.07, 0.22), "d8dee4", 0.02, 7, 4)
		lp.blob(Vector3(0, -0.01, -0.20), Vector3(0.11, 0.05, 0.17), "8a3a44", 0.0, 7, 3)
		for s: float in [-1.0, 1.0]:
			lp.cone(Vector3(s * 0.09, 0.0, -0.34), 0.03, 0.0, 0.10, 4, "ffffff"))
	_legs(list, 0.42, -0.72, 0.80, 0.98, 0.24, fur, "d5dce3", 0.95)


## Cá mập dài 4 m. y = 0 là tâm thân.
static func _shark(list: Array) -> void:
	_add(list, "body", Vector3.ZERO, func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0, -0.35), Vector3(0.50, 0.50, 1.75), "56697e", 0.02, 12, 9)
		lp.blob(Vector3(0, -0.14, -0.35), Vector3(0.46, 0.42, 1.60), "e8eef2", 0.02, 12, 8)
		lp.tube([Vector3(0, 0.02, 0.8), Vector3(0, 0.03, 1.9)], 0.36, 0.13, 9, "56697e")
		# Vây lưng.
		var c := Color("44566a").srgb_to_linear()
		for s: float in [-0.045, 0.045]:
			lp.tri(Vector3(s, 0.40, -0.55), Vector3(s, 0.42, 0.45), Vector3(0, 1.22, 0.42), c, Vector3(-s * 40.0, 0.6, 0.1))
		_eyes(lp, 0.40, 0.10, -1.42, 0.06)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.72, -0.18, -0.45), Vector3(0.48, 0.05, 0.22), "4a5c70", 0.04, 7, 3)
			for k in 3:
				lp.box(Vector3(s * 0.485, 0.0, -0.95 + k * 0.12), Vector3(0.03, 0.26, 0.03), "35424f"))
	_add(list, "jaw", Vector3(0, -0.20, -1.25), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, -0.04, -0.28), Vector3(0.30, 0.12, 0.42), "dbe3e8", 0.02, 9, 4)
		lp.blob(Vector3(0, 0.02, -0.28), Vector3(0.24, 0.09, 0.36), "9c3a46", 0.0, 9, 3)
		for i in 9:
			var a := PI + PI * i / 8.0
			lp.cone(Vector3(cos(a) * 0.23, 0.04, -0.28 + sin(a) * 0.36), 0.035, 0.0, 0.11, 3, "ffffff"))
	_add(list, "tail", Vector3(0, 0.03, 1.80), func(lp: LowPoly) -> void:
		var c := Color("44566a").srgb_to_linear()
		for s: float in [-0.04, 0.04]:
			lp.tri(Vector3(s, 0.10, 0.0), Vector3(s, -0.08, 0.05), Vector3(0, 0.95, 0.80), c, Vector3(-s * 40.0, 0.1, 0.3))
			lp.tri(Vector3(s, 0.10, 0.0), Vector3(s, -0.08, 0.05), Vector3(0, -0.58, 0.55), c, Vector3(-s * 40.0, 0.1, 0.3)))


static func _croc(list: Array) -> void:
	var skin := "57604a"
	_add(list, "body", Vector3(0, 0.42, 0), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, 0.0, -0.95), Vector3(0, 0.06, 0.0), Vector3(0, 0.02, 1.05)], 0.46, 0.42, 9, skin)
		lp.blob(Vector3(0, -0.10, 0.0), Vector3(0.42, 0.26, 1.0), "8c9070", 0.03, 9, 5)
		for s: float in [-1.0, 1.0]:
			for i in 6:
				lp.cone(Vector3(s * 0.16, 0.40, -0.80 + i * 0.34), 0.09, 0.0, 0.17, 4, "3d4435"))
	_add(list, "head", Vector3(0, 0.46, -0.95), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.03, -0.32), Vector3(0.38, 0.22, 0.46), "616a52", 0.03, 9, 5)
		lp.blob(Vector3(0, 0.02, -1.05), Vector3(0.23, 0.11, 0.66), "687158", 0.03, 9, 4)
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.20, 0.24, -0.38), Vector3(0.11, 0.11, 0.13), "454c3b", 0.0, 7, 4)
			lp.glow = 0.55
			lp.blob(Vector3(s * 0.26, 0.27, -0.45), Vector3(0.05, 0.055, 0.055), "ffd23c", 0.0, 6, 4)
			lp.glow = 0.0
			for i in 7:
				lp.cone(Vector3(s * (0.22 - i * 0.012), -0.10, -0.62 - i * 0.15), 0.03, 0.0, -0.11, 3, "f0ead2"))
	_sub(list, "head", "jaw", Vector3(0, -0.10, -0.20), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, -0.05, -0.80), Vector3(0.21, 0.07, 0.72), "8c9070", 0.02, 9, 4)
		lp.blob(Vector3(0, -0.01, -0.80), Vector3(0.16, 0.05, 0.62), "a24a4a", 0.0, 9, 3)
		for s: float in [-1.0, 1.0]:
			for i in 6:
				lp.cone(Vector3(s * (0.18 - i * 0.012), 0.0, -0.45 - i * 0.16), 0.028, 0.0, 0.10, 3, "f0ead2"))
	_add(list, "tail", Vector3(0, 0.42, 1.0), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, 0, -0.1), Vector3(0, -0.06, 0.7), Vector3(0, -0.16, 1.5), Vector3(0, -0.24, 2.2)], 0.40, 0.05, 8, skin)
		for i in 7:
			lp.cone(Vector3(0, 0.32 - i * 0.075, 0.1 + i * 0.28), 0.08, 0.0, 0.20, 4, "3d4435"))
	for i in 4:
		var s := -1.0 if i % 2 == 0 else 1.0
		_add(list, "leg%d" % i, Vector3(s * 0.38, 0.40, -0.62 if i < 2 else 0.72), func(lp: LowPoly) -> void:
			lp.tube([Vector3.ZERO, Vector3(s * 0.34, -0.10, 0.0), Vector3(s * 0.40, -0.36, -0.08)], 0.15, 0.09, 6, skin)
			lp.box(Vector3(s * 0.42, -0.37, -0.14), Vector3(0.24, 0.07, 0.30), "454c3b"))


## Thằn lằn magma: da đá đen, khe nứt rực lửa.
static func _lizard(list: Array) -> void:
	var skin := "2e2429"
	_add(list, "body", Vector3(0, 0.55, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3.ZERO, Vector3(0.50, 0.36, 0.95), skin, 0.10, 8, 6)
		lp.glow = 0.7
		for i in 5:
			lp.blob(Vector3(0, 0.30 - absf(i - 2) * 0.05, -0.62 + i * 0.32), Vector3(0.09, 0.12, 0.10), "ff7a1e", 0.1, 6, 4)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(s * 0.40, 0.10, -0.55), Vector3(s * 0.49, 0.02, 0.0), Vector3(s * 0.38, 0.08, 0.6)], 0.035, 0.025, 4, "ff5a14")
		lp.glow = 0.0
		for i in 4:
			lp.cone(Vector3(0, 0.30, -0.46 + i * 0.32), 0.12, 0.0, 0.30, 4, "453439"))
	_add(list, "head", Vector3(0, 0.66, -0.88), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, 0.05, -0.28), Vector3(0.33, 0.24, 0.42), "382b31", 0.06, 8, 6)
		lp.blob(Vector3(0, 0.0, -0.66), Vector3(0.22, 0.14, 0.24), "453439", 0.05, 8, 5)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(s * 0.20, 0.20, -0.10), Vector3(s * 0.34, 0.42, 0.18)], 0.07, 0.01, 5, "5b474c")
		lp.glow = 0.75
		_eyes(lp, 0.25, 0.14, -0.48, 0.055, "ffd84a")
		lp.glow = 0.0)
	_sub(list, "head", "jaw", Vector3(0, -0.08, -0.30), func(lp: LowPoly) -> void:
		lp.blob(Vector3(0, -0.04, -0.26), Vector3(0.21, 0.07, 0.34), "33272c", 0.04, 8, 4)
		lp.glow = 0.8
		lp.blob(Vector3(0, 0.0, -0.24), Vector3(0.15, 0.05, 0.26), "ff8a24", 0.0, 7, 3)
		lp.glow = 0.0)
	_add(list, "tail", Vector3(0, 0.55, 0.80), func(lp: LowPoly) -> void:
		lp.tube([Vector3(0, 0, -0.1), Vector3(0, -0.10, 0.6), Vector3(0, -0.22, 1.3), Vector3(0, -0.12, 1.9)], 0.30, 0.06, 7, skin)
		lp.glow = 0.7
		lp.blob(Vector3(0, -0.08, 1.98), Vector3(0.10, 0.12, 0.20), "ff7a1e", 0.12, 6, 4)
		lp.glow = 0.0)
	for i in 4:
		var s := -1.0 if i % 2 == 0 else 1.0
		_add(list, "leg%d" % i, Vector3(s * 0.40, 0.50, -0.55 if i < 2 else 0.55), func(lp: LowPoly) -> void:
			lp.tube([Vector3.ZERO, Vector3(s * 0.38, 0.05, 0.0), Vector3(s * 0.46, -0.44, -0.06)], 0.13, 0.08, 6, "382b31")
			lp.box(Vector3(s * 0.48, -0.46, -0.12), Vector3(0.24, 0.07, 0.30), "221a1e"))


## Robot gác: quả cầu bay có một mắt đỏ. Gốc toạ độ ở mặt đất, thân lơ lửng.
static func _guard(list: Array) -> void:
	_add(list, "body", Vector3(0, 1.9, 0), func(lp: LowPoly) -> void:
		lp.blob(Vector3.ZERO, Vector3(0.62, 0.62, 0.62), "8b8f9c", 0.0, 14, 10)
		lp.blob(Vector3(0, 0.18, 0), Vector3(0.66, 0.50, 0.66), "5b6070", 0.0, 14, 8)
		lp.blob(Vector3(0, 0, -0.42), Vector3(0.36, 0.36, 0.28), "23252f", 0.0, 12, 8)
		lp.tube([Vector3(0.3, 0.55, 0.1), Vector3(0.42, 1.05, 0.2)], 0.03, 0.015, 5, "b0b4c0")
		for s: float in [-1.0, 1.0]:
			lp.box(Vector3(s * 0.72, 0.0, 0.05), Vector3(0.22, 0.42, 0.50), "c0662f")
			lp.box(Vector3(s * 0.80, -0.10, -0.30), Vector3(0.10, 0.12, 0.55), "3b3e4a")
		lp.cone(Vector3(0, -0.88, 0), 0.10, 0.30, 0.34, 9, "3b3e4a")
		lp.glow = 0.75
		lp.cone(Vector3(0, -1.10, 0), 0.03, 0.09, 0.24, 7, "6ad0ff")
		lp.glow = 0.0)
	_sub(list, "body", "eye", Vector3(0, 0, -0.62), func(lp: LowPoly) -> void:
		lp.glow = 0.85
		lp.blob(Vector3.ZERO, Vector3(0.17, 0.17, 0.12), "ff3a2a", 0.0, 10, 6)
		lp.glow = 0.0)
