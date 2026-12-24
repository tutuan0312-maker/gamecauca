class_name Props
extends RefCounted
## Các vật thể low-poly dựng bằng code. Mỗi hàm vẽ một món, gốc toạ độ ở mặt đất.
## Muốn dùng model .glb: đặt file res://Models/<tên>.glb, game sẽ tự dùng thay hình khối.


static func create(kind: String) -> Mesh:
	var path := "res://Models/%s.glb" % kind
	if ResourceLoader.exists(path):
		return _from_glb(path)
	var lp := LowPoly.new(hash(kind))
	lp.grad = 0.24
	match kind:
		"pine", "snow_pine": _pine(lp, kind == "snow_pine")
		"round": _round(lp)
		"birch": _birch(lp)
		"bush": _bush(lp, "4f8c45", "68a550")
		"dry_bush": _dry_bush(lp)
		"rock": _rock(lp, "8d867d", "a39b90")
		"boulder": _boulder(lp, "8f8a80", "6f9a4a")
		"flower_blue": _flower(lp, "5f8ff0", "f6e28a")
		"flower_violet": _flower(lp, "a583e6", "f7e7b0")
		"rock_dark": _rock(lp, "393238", "4a4146")
		"rock_red": _rock(lp, "b0683f", "c98456")
		"rock_snow": _rock(lp, "7d8ea2", "f2f7fb")
		"flower_white": _flower(lp, "f6f2ff", "f2c84a")
		"flower_gold": _flower(lp, "f5b23c", "a85a1c")
		"flower_pink": _flower(lp, "e56f96", "f7d9a0")
		"flower_fire": _flower(lp, "f07a22", "ffc04a")
		"basalt": _basalt(lp)
		"burnt": _branches(lp, 3.4, "231d20", 5)
		"ember": _ember(lp)
		"cactus": _cactus(lp)
		"arch": _arch(lp)
		"bones": _bones(lp)
		"dead_tree": _branches(lp, 6.4, "4a4250", 8)
		"twisted": _twisted(lp)
		"grave": _grave(lp)
		"stele_a": _stele(lp, 0)
		"stele_b": _stele(lp, 1)
		"stele_c": _stele(lp, 2)
		"mangrove": _mangrove(lp)
		"croc": _croc(lp)
		"cross": _cross(lp)
		"tomb": _tomb(lp)
		"mushroom": _mushroom(lp)
		"fence": _fence(lp)
		"antenna": _antenna(lp)
		"hull_plate": _hull_plate(lp)
		"pipe": _pipe(lp)
		"vent": _vent(lp)
		"egg": _egg(lp)
		"dome": _dome(lp)
		"palm": _palm(lp)
		"reed": _reed(lp)
		"coral": _coral(lp)
		"ice_crystal": _crystal(lp)
		_: push_error("Không có vật thể tên " + kind)
	return lp.mesh()


## Bật vân đá trên một vật liệu. whole = cả vật thể là đá, ngược lại chỉ mặt dốc của địa hình.
static func make_rocky(mat: ShaderMaterial, data: Dictionary, whole: bool) -> void:
	var c: Dictionary = data.get("crags", {})
	if c.is_empty():
		return
	mat.set_shader_parameter("rocky", 2.0 if whole else 1.0)
	mat.set_shader_parameter("rock_from", c.get("slope", 0.86))
	mat.set_shader_parameter("moss", Color(Color(c.moss), c.cover))
	mat.set_shader_parameter("crack_glow", Color(Color(c.get("fire", "000000")), 1.0 if c.has("fire") else 0.0))


## Khối vách đá: vài phiến lăng trụ méo chồng lên nhau, mặt trên phẳng. Bán kính khoảng 1 m.
static func crag(kind: int, stone: String) -> Mesh:
	var lp := LowPoly.new(700 + kind)
	lp.grad = 0.20
	var layers := 3 + kind % 2
	var y := -1.3
	var at := Vector3.ZERO
	var wide := 1.0
	for i in layers:
		var tall := lp.rng.randf_range(0.45, 0.85)
		_slab(lp, at + Vector3(0, y, 0), wide, tall, stone)
		y += tall * 0.92
		at += Vector3(lp.rng.randf_range(-0.22, 0.22), 0, lp.rng.randf_range(-0.22, 0.22))
		wide *= lp.rng.randf_range(0.70, 0.92)
	# Vài phiến nhỏ dựng cạnh bên cho đỡ tròn.
	for i in 2 + kind % 2:
		var a := lp.rng.randf() * TAU
		_slab(lp, Vector3(cos(a), 0, sin(a)) * 0.85 + Vector3(0, -1.2, 0), 0.42, lp.rng.randf_range(0.9, 1.5), stone)
	return lp.mesh()


## Năm kiểu khối đá xám dùng trên lưng rùa.
static func make_stone(_data: Dictionary) -> Array[Mesh]:
	var out: Array[Mesh] = []
	for k in 5:
		out.append(crag(k, "8b8c88"))
	return out


static func _slab(lp: LowPoly, base: Vector3, wide: float, tall: float, stone: String) -> void:
	var n := lp.rng.randi_range(5, 7)
	var color := Color(stone).srgb_to_linear()
	var rows: Array = [[], [], []]
	var turn := lp.rng.randf() * TAU
	var tilt := Vector2(lp.rng.randf_range(-0.12, 0.12), lp.rng.randf_range(-0.12, 0.12))
	for i in n:
		var a := turn + TAU * (i + lp.rng.randf_range(-0.28, 0.28)) / n
		var d := Vector3(cos(a), 0, sin(a)) * wide * lp.rng.randf_range(0.82, 1.15)
		var lean := d.x * tilt.x + d.z * tilt.y
		rows[0].append(base + d * 0.92)
		rows[1].append(base + d * 1.04 + Vector3(0, tall * 0.80 + lean, 0))
		rows[2].append(base + d * 0.84 + Vector3(0, tall + lean, 0))
	var mid := base + Vector3(0, tall * 0.5, 0)
	for i in n:
		var k := (i + 1) % n
		for r in 2:
			var c := lp.vary(color)
			lp.tri(rows[r][i], rows[r][k], rows[r + 1][i], c, mid)
			lp.tri(rows[r][k], rows[r + 1][k], rows[r + 1][i], c, mid)
		lp.tri(rows[2][i], rows[2][k], base + Vector3(0, tall, 0), color, mid)


static func wind_of(kind: String) -> float:
	if kind.begins_with("flower") or kind in ["dry_bush", "reed"]:
		return 0.07
	return 0.010 if kind in ["pine", "round", "birch", "bush", "snow_pine", "palm", "mangrove"] else 0.0


static func _from_glb(path: String) -> Mesh:
	var root: Node = load(path).instantiate()
	var found := root.find_children("*", "MeshInstance3D", true, false)
	var mesh: Mesh = found[0].mesh if not found.is_empty() else null
	root.free()
	return mesh


static func grass() -> Mesh:
	var lp := LowPoly.new(14)
	for i in 6:
		var a := TAU * i / 6.0 + lp.rng.randf() * 0.6
		var d := Vector3(cos(a), 0, sin(a))
		var out := lp.rng.randf_range(0.18, 0.42)
		lp.blade(d * lp.rng.randf_range(0.04, 0.22), d * out + Vector3.UP * lp.rng.randf_range(0.32, 0.62), 0.055, "ffffff")
	return lp.mesh()


static func _pine(lp: LowPoly, snowy: bool) -> void:
	lp.cone(Vector3.ZERO, 0.32, 0.20, 1.5, 6, "6b4a32")
	var tones := ["2a6248", "2f6f50", "387d58", "458c62"]
	for i in 4:
		var k := float(i) / 4.0
		var y := 0.9 + i * 1.15
		lp.cone(Vector3(0, y, 0), lerpf(1.85, 0.75, k), 0.0, lerpf(2.4, 1.9, k), 9, tones[i], 0.13)
		if snowy:
			lp.cone(Vector3(0, y + 0.62, 0), lerpf(1.42, 0.58, k), 0.0, lerpf(1.85, 1.36, k), 9, "f2f8fd", 0.12)


static func _round(lp: LowPoly) -> void:
	lp.tube([Vector3.ZERO, Vector3(0.06, 1.2, 0.03), Vector3(-0.05, 2.5, 0)], 0.36, 0.20, 7, "73513a")
	lp.tube([Vector3(0, 1.7, 0), Vector3(0.55, 2.4, 0.3)], 0.13, 0.07, 5, "73513a")
	lp.blob(Vector3(0, 3.5, 0), Vector3(1.55, 1.30, 1.55), "4f9445", 0.12, 9, 6)
	lp.blob(Vector3(0.95, 2.9, 0.45), Vector3(1.0, 0.82, 1.0), "458a42", 0.13, 8, 5)
	lp.blob(Vector3(-0.85, 3.05, -0.5), Vector3(1.05, 0.85, 1.0), "4a8f43", 0.13, 8, 5)
	lp.blob(Vector3(-0.25, 4.5, 0.1), Vector3(1.10, 0.90, 1.10), "68ab4e", 0.12, 8, 5)
	lp.blob(Vector3(0.45, 3.9, -0.75), Vector3(0.85, 0.72, 0.85), "5a9f49", 0.13, 8, 5)


static func _birch(lp: LowPoly) -> void:
	lp.tube([Vector3.ZERO, Vector3(0.05, 1.8, 0), Vector3(-0.04, 3.6, 0.04)], 0.20, 0.11, 6, "e6e2d8")
	for y: float in [0.7, 1.5, 2.2]:
		lp.box(Vector3(0.10, y, 0.05), Vector3(0.18, 0.07, 0.22), "4a443f")
	lp.blob(Vector3(0, 4.1, 0), Vector3(0.95, 1.45, 0.95), "a9bf4e", 0.13, 8, 6)
	lp.blob(Vector3(0.45, 3.3, 0.2), Vector3(0.65, 0.75, 0.65), "95b047", 0.13, 7, 5)
	lp.blob(Vector3(-0.35, 5.1, 0), Vector3(0.6, 0.75, 0.6), "bfd060", 0.13, 7, 5)


static func _bush(lp: LowPoly, a: String, b: String) -> void:
	lp.blob(Vector3(0, 0.42, 0), Vector3(0.85, 0.62, 0.85), a, 0.14, 8, 5)
	lp.blob(Vector3(0.6, 0.30, 0.3), Vector3(0.55, 0.42, 0.55), b, 0.14, 7, 4)
	lp.blob(Vector3(-0.5, 0.28, 0.35), Vector3(0.5, 0.38, 0.5), b, 0.14, 7, 4)


static func _dry_bush(lp: LowPoly) -> void:
	for i in 9:
		var a := TAU * i / 9.0
		lp.blade(Vector3(cos(a), 0, sin(a)) * 0.08, Vector3(cos(a) * 0.6, lp.rng.randf_range(0.4, 0.8), sin(a) * 0.6), 0.035, "a07a45")


static func _rock(lp: LowPoly, a: String, top: String) -> void:
	lp.grad = 0.32
	lp.blob(Vector3(0, 0.32, 0), Vector3(1.0, 0.74, 0.85), a, 0.22, 8, 5)
	lp.blob(Vector3(0.55, 0.14, 0.45), Vector3(0.5, 0.38, 0.45), a, 0.22, 7, 4)
	lp.blob(Vector3(-0.08, 0.62, 0), Vector3(0.62, 0.45, 0.55), top, 0.18, 7, 4)


static func _boulder(lp: LowPoly, a: String, top: String) -> void:
	lp.grad = 0.28
	lp.blob(Vector3(0, 0.30, 0), Vector3(1.0, 0.86, 0.92), a, 0.10, 10, 6)
	lp.blob(Vector3(0.75, 0.10, 0.35), Vector3(0.52, 0.46, 0.50), a, 0.12, 8, 5)
	lp.blob(Vector3(-0.05, 0.62, 0), Vector3(0.80, 0.60, 0.74), top, 0.08, 10, 5)


static func _flower(lp: LowPoly, petal: String, heart: String) -> void:
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var top := Vector3(cos(a) * 0.26, lp.rng.randf_range(0.34, 0.60), sin(a) * 0.26)
		lp.blade(Vector3(cos(a), 0, sin(a)) * 0.08, top, 0.028, "5f9a48")
		for k in 5:
			var b := TAU * k / 5.0
			var out := Vector3(cos(b) * 0.13, 0.03, sin(b) * 0.13)
			lp.blade(top, top + out, 0.05, petal)
		lp.blob(top + Vector3(0, 0.02, 0), Vector3(0.045, 0.035, 0.045), heart, 0.0, 5, 3)


static func _basalt(lp: LowPoly) -> void:
	for i in 7:
		var a := TAU * i / 6.0
		var at := Vector3.ZERO if i == 6 else Vector3(cos(a), 0, sin(a)) * 0.62
		lp.cone(at - Vector3(0, 0.4, 0), 0.37, 0.34, lp.rng.randf_range(0.9, 3.0) + (1.0 if i == 6 else 0.0), 6, "3b343a")


static func _branches(lp: LowPoly, height: float, hex: String, count: int) -> void:
	var trunk: Array = []
	for i in 5:
		trunk.append(Vector3(lp.rng.randf_range(-0.2, 0.2) * i * 0.5, height * i / 4.0, lp.rng.randf_range(-0.2, 0.2) * i * 0.5))
	lp.tube(trunk, height * 0.055, 0.03, 6, hex)
	for i in count:
		var k := lp.rng.randf_range(0.35, 0.92)
		var from: Vector3 = trunk[int(k * 4)].lerp(trunk[mini(int(k * 4) + 1, 4)], k * 4 - int(k * 4))
		var a := i * 2.4
		var out := Vector3(cos(a), 0.45, sin(a)) * height * lp.rng.randf_range(0.13, 0.26) * (1.3 - k)
		var tip := from + out * 1.7 + Vector3(0, -0.25 * k, 0)
		lp.tube([from, from + out, tip], height * 0.018, 0.012, 4, hex)
		lp.tube([from + out, from + out + Vector3(-out.z, out.y * 1.4, out.x) * 0.55], height * 0.010, 0.008, 3, hex)


static func _ember(lp: LowPoly) -> void:
	lp.blob(Vector3(0, 0.1, 0), Vector3(0.5, 0.25, 0.45), "2a2226", 0.2, 7, 4)
	lp.glow = 0.75
	lp.blob(Vector3(0.05, 0.22, 0), Vector3(0.22, 0.14, 0.2), "ff6a1c", 0.2, 6, 4)


static func _cactus(lp: LowPoly) -> void:
	lp.tube([Vector3(0, -0.2, 0), Vector3(0, 1.6, 0), Vector3(0, 2.9, 0), Vector3(0, 3.15, 0)], 0.36, 0.20, 8, "5f8f4e")
	lp.tube([Vector3(0.2, 1.2, 0), Vector3(0.85, 1.3, 0), Vector3(0.95, 1.7, 0), Vector3(0.95, 2.4, 0)], 0.20, 0.15, 7, "6b9a55")
	lp.tube([Vector3(-0.2, 1.6, 0), Vector3(-0.75, 1.7, 0.1), Vector3(-0.82, 2.0, 0.1), Vector3(-0.82, 2.5, 0.1)], 0.18, 0.13, 7, "6b9a55")
	lp.blob(Vector3(0, 3.2, 0), Vector3(0.16, 0.12, 0.16), "ef6f8a", 0.1, 6, 3)


static func _arch(lp: LowPoly) -> void:
	var pts: Array = []
	for i in 9:
		var a := PI * i / 8.0
		pts.append(Vector3(cos(a) * 4.6, sin(a) * 5.4 - 0.9, sin(a * 2.0) * 0.5))
	lp.tube(pts.slice(0, 5), 1.5, 0.85, 7, "b86f45")
	lp.tube(pts.slice(4), 0.85, 1.35, 7, "c27a4e")


static func _bones(lp: LowPoly) -> void:
	lp.tube([Vector3(0, 0.3, -2.4), Vector3(0, 0.55, 0), Vector3(0, 0.25, 2.4)], 0.16, 0.10, 6, "efe6d2")
	for i in 6:
		var z := -1.7 + i * 0.68
		var s := 1.0 - absf(z) * 0.22
		for side: float in [-1.0, 1.0]:
			lp.tube([Vector3(0, 0.45, z), Vector3(side * 0.95 * s, 1.35 * s, z), Vector3(side * 1.15 * s, 0.3, z), Vector3(side * 0.9 * s, -0.4, z)], 0.09, 0.05, 5, "f3ebd8")
	lp.blob(Vector3(0, 0.45, -3.0), Vector3(0.42, 0.38, 0.62), "efe6d2", 0.08, 8, 5)


static func _twisted(lp: LowPoly) -> void:
	# Cây cổ thụ xoắn với rễ lớn chồm ra, theo ảnh mẫu nghĩa địa.
	var trunk: Array = []
	for i in 7:
		var a := i * 0.75
		trunk.append(Vector3(cos(a) * 0.7 - 0.7, i * 1.35 - 0.3, sin(a) * 0.7))
	lp.tube(trunk, 1.25, 0.35, 8, "55495c")
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([Vector3(0, 1.3, 0), d * 1.5 + Vector3(0, 1.5, 0), d * 2.8 + Vector3(0, 0.55, 0), d * 3.9 + Vector3(0, -0.6, 0)], 0.42, 0.12, 6, "4c4254")
	for i in 7:
		var a := i * 2.4
		var d := Vector3(cos(a), 0, sin(a))
		var from: Vector3 = trunk[4 + i % 3]
		var mid := from + d * 2.2 + Vector3(0, 1.1, 0)
		var tip := mid + d * 1.9 + Vector3(d.z, -0.5, -d.x)
		lp.tube([from, mid, tip], 0.27, 0.06, 5, "55495c")
		lp.tube([mid, mid + Vector3(0.1, -1.4, 0.1), mid + Vector3(0, -2.6 - lp.rng.randf(), 0.2)], 0.035, 0.015, 3, "3d4a40")
		lp.tube([tip, tip + Vector3(d.z * 0.8, 0.7, -d.x * 0.8)], 0.06, 0.02, 4, "55495c")


## Chữ cổ tự nghĩ ra: mỗi chữ vài nét thẳng nét chéo khắc lõm trên mặt đá, nhìn từ xa như bia cổ.
static func _glyphs(lp: LowPoly, at: Vector3, wide: float, tall: float, cell: float, glow := 0.0) -> void:
	var cols := maxi(int(wide / cell), 1)
	var rows := maxi(int(tall / (cell * 1.15)), 1)
	for r in rows:
		for c in cols:
			if lp.rng.randf() < 0.07:
				continue  # chữ đã mòn mất
			var o := at + Vector3((c + 0.5) * wide / cols - wide * 0.5, tall * 0.5 - (r + 0.5) * tall / rows, 0)
			var u := cell * 0.30
			var pts: Array[Vector2] = []
			for y in 3:
				for x in 3:
					pts.append(Vector2(x - 1, y - 1) * u)
			lp.glow = glow if lp.rng.randf() < 0.5 else 0.0
			var hex := "7fe8d0" if lp.glow > 0.0 else "26232c"
			for i in lp.rng.randi_range(3, 5):
				var p := pts[lp.rng.randi() % 9]
				var q := pts[lp.rng.randi() % 9]
				if p.distance_to(q) < u * 0.9 or p.distance_to(q) > u * 2.3:
					q = Vector2(p.x, -p.y) if absf(p.y) > 0.01 else Vector2(-p.x + u * 0.01, p.y + u)
				_stroke(lp, o + Vector3(p.x, p.y, 0), o + Vector3(q.x, q.y, 0), cell * 0.075, hex)
	lp.glow = 0.0


static func _stroke(lp: LowPoly, a: Vector3, b: Vector3, half: float, hex: String) -> void:
	if a.distance_to(b) < 0.01:
		return
	var side := (b - a).normalized().cross(Vector3.BACK) * half
	var along := (b - a).normalized() * half
	var c := Color(hex).srgb_to_linear()
	var inside := a - Vector3(0, 0, 9)
	lp.tri(a - along - side, b + along - side, b + along + side, c, inside)
	lp.tri(a - along - side, b + along + side, a - along + side, c, inside)


## Phiến đá dựng: mặt cắt từ hẹp tới rộng theo các điểm (y, nửa bề ngang), hai mặt phẳng.
static func _tablet(lp: LowPoly, outline: Array, thick: float, hex: String) -> void:
	var color := Color(hex).srgb_to_linear()
	var rows: Array = []
	for o: Vector2 in outline:
		var w := o.y * lp.rng.randf_range(0.97, 1.03)
		var t := thick * 0.5 * lerpf(1.0, 0.8, clampf(o.x / 14.0, 0.0, 1.0))
		rows.append([Vector3(-w, o.x, t), Vector3(w, o.x, t), Vector3(w, o.x, -t), Vector3(-w, o.x, -t)])
	for i in rows.size() - 1:
		var mid := Vector3(0, (rows[i][0].y + rows[i + 1][0].y) * 0.5, 0)
		for k in 4:
			var n := (k + 1) % 4
			var c := lp.vary(color)
			lp.tri(rows[i][k], rows[i][n], rows[i + 1][k], c, mid)
			lp.tri(rows[i][n], rows[i + 1][n], rows[i + 1][k], c, mid)
	var top: Array = rows[-1]
	var under := Vector3(0, top[0].y - 3.0, 0)
	lp.tri(top[0], top[1], top[2], color, under)
	lp.tri(top[0], top[2], top[3], color, under)


## Bia cổ khổng lồ, ba kiểu: đỉnh vòm, cột nhọn bốn mặt, phiến đôi vỡ đỉnh. Cao 8-11 m ở cỡ 1.
static func _stele(lp: LowPoly, kind: int) -> void:
	lp.grad = 0.16
	match kind:
		0:
			lp.box(Vector3(0, 0.1, 0), Vector3(6.4, 1.6, 3.4), "4a4650")
			lp.box(Vector3(0, 1.0, 0), Vector3(5.2, 0.8, 2.5), "57535e")
			var arch: Array = [Vector2(1.2, 2.0), Vector2(4.0, 2.05), Vector2(7.2, 2.0)]
			for i in 6:
				var a := PI * 0.5 * (i + 1) / 6.5
				arch.append(Vector2(7.2 + sin(a) * 2.0, cos(a) * 2.0))
			_tablet(lp, arch, 1.1, "7b7784")
			for s: float in [1.0, -1.0]:
				# Khắc chữ cả hai mặt: mặt sau xoay nửa vòng.
				var sub := LowPoly.new(31 + int(s))
				_glyphs(sub, Vector3(0, 4.4, 0.60), 3.3, 5.4, 0.72, 0.42)
				_ring(sub, Vector3(0, 8.0, 0.58), 0.75, 0.10, "7fe8d0", 0.45)
				_join(lp, sub, Basis(Vector3.UP, 0.0 if s > 0.0 else PI))
		1:
			lp.box(Vector3(0, 0.0, 0), Vector3(4.8, 1.8, 4.8), "46424d")
			for k in 4:
				var sub := LowPoly.new(41 + k)
				_glyphs(sub, Vector3(0, 5.0, 1.475), 1.7, 7.0, 0.80, 0.42)
				# Nghiêng theo mặt thuôn của cột.
				_join(lp, sub, Basis(Vector3.UP, k * PI * 0.5), 0.05)
			_pillar(lp, 1.42, 0.98, 0.8, 9.6, "74707d")
			_pillar(lp, 0.98, 0.05, 9.6, 11.2, "817d8b")
		2:
			lp.box(Vector3(0, 0.0, 0), Vector3(8.4, 1.4, 3.0), "46424d")
			var left := LowPoly.new(51)
			_tablet(left, [Vector2(0.5, 1.7), Vector2(4.2, 1.72), Vector2(7.4, 1.6), Vector2(8.3, 0.7)], 1.0, "736f7c")
			_glyphs(left, Vector3(0, 4.2, 0.53), 2.8, 5.8, 0.66, 0.36)
			var behind := LowPoly.new(54)
			_glyphs(behind, Vector3(0, 4.2, 0.53), 2.8, 5.8, 0.66, 0.36)
			_join(left, behind, Basis(Vector3.UP, PI))
			_join(lp, left, Basis(), 0.0, Vector3(-2.05, 0, 0))
			var right := LowPoly.new(52)
			_tablet(right, [Vector2(0.5, 1.7), Vector2(3.0, 1.7), Vector2(5.0, 1.35), Vector2(5.6, 0.4)], 1.0, "6a6673")
			_glyphs(right, Vector3(0, 2.8, 0.53), 2.6, 3.6, 0.66, 0.0)
			_join(lp, right, Basis(Vector3.BACK, -0.07), 0.0, Vector3(2.05, 0, 0))
			# Mảnh vỡ rơi cạnh chân bia.
			var broken := LowPoly.new(53)
			_tablet(broken, [Vector2(0.0, 1.2), Vector2(1.6, 1.4), Vector2(2.6, 0.9)], 0.9, "6a6673")
			_join(lp, broken, Basis(Vector3.RIGHT, 1.25) * Basis(Vector3.BACK, 0.4), 0.0, Vector3(3.4, 0.4, 2.2))
	# Rêu phủ chân và vai bia.
	for i in 7:
		var a := i * 0.9
		lp.blob(Vector3(cos(a) * 2.6, 0.75, sin(a) * 1.5), Vector3(0.9, 0.35, 0.6), "46553f", 0.25, 7, 4)


static func _ring(lp: LowPoly, at: Vector3, r: float, half: float, hex: String, glow: float) -> void:
	lp.glow = glow
	for i in 14:
		var a := TAU * i / 14.0
		var b := TAU * (i + 1) / 14.0
		_stroke(lp, at + Vector3(cos(a), sin(a), 0) * r, at + Vector3(cos(b), sin(b), 0) * r, half, hex)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		_stroke(lp, at, at + Vector3(cos(a), sin(a), 0) * r, half, hex)
	lp.glow = 0.0


static func _pillar(lp: LowPoly, w0: float, w1: float, y0: float, y1: float, hex: String) -> void:
	var c := Color(hex).srgb_to_linear()
	var mid := Vector3(0, (y0 + y1) * 0.5, 0)
	for k in 4:
		var b := Basis(Vector3.UP, k * PI * 0.5)
		var p := b * Vector3(-w0, y0, w0)
		var q := b * Vector3(w0, y0, w0)
		var r := b * Vector3(-w1, y1, w1)
		var s := b * Vector3(w1, y1, w1)
		lp.tri(p, q, r, lp.vary(c), mid)
		lp.tri(q, s, r, lp.vary(c), mid)


## Ghép một mảnh đã dựng vào vật lớn, có xoay, dời và thu vào theo độ cao.
static func _join(lp: LowPoly, part: LowPoly, turn: Basis, taper := 0.0, at := Vector3.ZERO) -> void:
	for i in part.verts.size():
		var v := part.verts[i]
		v.z -= maxf(v.y - 1.0, 0.0) * taper
		lp.verts.append(turn * v + at)
		lp.norms.append(turn * part.norms[i])
		lp.cols.append(part.cols[i])


## Bia mộ cao bằng hai người, khắc chữ cổ.
static func _grave(lp: LowPoly) -> void:
	lp.box(Vector3(0, 0.0, 0.7), Vector3(1.5, 0.5, 2.6), "3f3a40")
	var top: Array = [Vector2(0.1, 0.62), Vector2(1.5, 0.62)]
	for i in 4:
		var a := PI * 0.5 * (i + 1) / 4.4
		top.append(Vector2(1.5 + sin(a) * 0.6, cos(a) * 0.62))
	_tablet(lp, top, 0.34, "7d7a88")
	_glyphs(lp, Vector3(0, 1.05, 0.18), 1.0, 1.3, 0.30)


## Cây đước: bộ rễ chân nơm chống trên bùn, tán thấp và rộng.
static func _mangrove(lp: LowPoly) -> void:
	lp.tube([Vector3(0, 1.3, 0), Vector3(0.15, 2.6, 0.1), Vector3(-0.1, 4.2, -0.1), Vector3(0.3, 5.4, 0)], 0.36, 0.14, 7, "5b4c50")
	for i in 9:
		var a := TAU * i / 9.0 + lp.rng.randf() * 0.4
		var d := Vector3(cos(a), 0, sin(a))
		var far := lp.rng.randf_range(1.3, 2.5)
		var from := lp.rng.randf_range(1.2, 2.3)
		lp.tube([Vector3(0, from, 0), d * far * 0.55 + Vector3(0, from * 0.86, 0), d * far * 0.9 + Vector3(0, from * 0.35, 0), d * far + Vector3(0, -0.8, 0)], 0.15, 0.07, 5, "524449")
	for i in 5:
		var a := i * 1.3
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([Vector3(0, 3.6, 0), d * 1.1 + Vector3(0, 4.6, 0), d * 1.8 + Vector3(0, 5.2, 0)], 0.13, 0.05, 5, "5b4c50")
	for part: Array in [[Vector3(0.5, 5.6, 0), Vector3(1.9, 0.95, 1.7), "3f5a48"], [Vector3(-1.2, 5.3, 0.7), Vector3(1.4, 0.75, 1.3), "36503f"], [Vector3(0.2, 5.3, -1.4), Vector3(1.4, 0.7, 1.2), "4a6650"], [Vector3(-0.3, 6.2, 0.1), Vector3(1.2, 0.6, 1.1), "547058"]]:
		lp.blob(part[0], part[1], part[2], 0.16, 9, 5)
	for i in 6:
		var a := i * 1.05
		var at := Vector3(cos(a) * 1.6, 4.9, sin(a) * 1.4)
		lp.tube([at, at + Vector3(0.05, -0.9, 0), at + Vector3(0, -1.5 - lp.rng.randf(), 0.1)], 0.03, 0.012, 3, "45584a")


## Cá sấu nằm im trong bùn, dài khoảng 4 m.
static func _croc(lp: LowPoly) -> void:
	lp.grad = 0.30
	var skin := "4d5042"
	lp.tube([Vector3(0, 0.22, -0.9), Vector3(0, 0.30, 0.0), Vector3(0.05, 0.26, 1.0)], 0.46, 0.38, 8, skin)
	lp.tube([Vector3(0.05, 0.26, 1.0), Vector3(0.25, 0.20, 1.8), Vector3(0.75, 0.14, 2.5), Vector3(1.4, 0.08, 2.9)], 0.36, 0.05, 7, skin)
	lp.blob(Vector3(0, 0.26, -1.35), Vector3(0.38, 0.24, 0.48), "565a49", 0.05, 8, 5)
	lp.blob(Vector3(0, 0.18, -2.0), Vector3(0.22, 0.13, 0.62), "5d614e", 0.05, 8, 4)
	lp.blob(Vector3(0, 0.27, -2.5), Vector3(0.12, 0.07, 0.10), "44473a", 0.0, 6, 3)
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.20, 0.47, -1.42), Vector3(0.10, 0.10, 0.12), "3f4236", 0.0, 6, 4)
		lp.glow = 0.35
		lp.blob(Vector3(s * 0.26, 0.49, -1.48), Vector3(0.045, 0.05, 0.05), "e8c24a", 0.0, 5, 3)
		lp.glow = 0.0
		lp.tube([Vector3(s * 0.35, 0.25, -0.7), Vector3(s * 0.75, 0.14, -0.85), Vector3(s * 0.95, 0.02, -1.15)], 0.13, 0.08, 5, skin)
		lp.tube([Vector3(s * 0.33, 0.25, 0.8), Vector3(s * 0.75, 0.16, 0.7), Vector3(s * 0.95, 0.02, 0.4)], 0.14, 0.08, 5, skin)
		for i in 9:
			var z := -0.9 + i * 0.36
			lp.cone(Vector3(s * 0.13 + maxf(z - 1.0, 0.0) * 0.25, 0.60 - absf(z) * 0.10, z), 0.075, 0.0, 0.13, 4, "3d4035")
		for i in 6:
			lp.cone(Vector3(s * (0.19 - i * 0.012), 0.12, -1.65 - i * 0.14), 0.022, 0.0, 0.07, 3, "e4dcc4")
	for i in lp.verts.size():
		lp.verts[i].y -= 0.10  # lún xuống bùn


static func _cross(lp: LowPoly) -> void:
	lp.box(Vector3(0, 0.75, 0), Vector3(0.18, 1.9, 0.16), "5c4a42")
	lp.box(Vector3(0, 1.15, 0), Vector3(0.95, 0.17, 0.15), "66534a")


static func _tomb(lp: LowPoly) -> void:
	for i in 3:
		lp.box(Vector3(0, 0.1 + i * 0.28, 2.6 - i * 0.45), Vector3(3.2, 0.3, 0.7), "5f5b66")
	lp.box(Vector3(0, 0.3, 0), Vector3(5.2, 1.1, 4.4), "55515c")
	lp.box(Vector3(0, 2.3, -0.2), Vector3(4.2, 3.0, 3.4), "67636f")
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(s * 1.85, 2.3, 1.65), Vector3(0.5, 3.0, 0.5), "77737f")
	lp.box(Vector3(0, 4.0, -0.1), Vector3(5.0, 0.45, 4.3), "77737f")
	lp.cone(Vector3(0, 4.2, -0.1), 3.0, 0.0, 1.5, 4, "4d4954")
	lp.box(Vector3(0, 1.95, 1.52), Vector3(1.5, 2.3, 0.1), "100e16")
	lp.glow = 0.55
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 1.2, 1.3, 1.95), Vector3(0.13, 0.2, 0.13), "3affc8", 0.0, 6, 4)


static func _mushroom(lp: LowPoly) -> void:
	for i in 4:
		var a := i * 2.2
		var h := [0.75, 0.45, 0.32, 0.55][i] as float
		var at := Vector3(cos(a), 0, sin(a)) * 0.32 * (0.0 if i == 0 else 1.0)
		lp.glow = 0.25
		lp.tube([at, at + Vector3(0.03, h * 0.5, 0), at + Vector3(0, h, 0)], 0.045, 0.035, 5, "a8f0dc")
		lp.glow = 0.62
		lp.cone(at + Vector3(0, h - 0.02, 0), h * 0.36, 0.0, h * 0.30, 8, "26e0b8", 0.05)


static func _fence(lp: LowPoly) -> void:
	for i in 9:
		lp.box(Vector3(-2.4 + i * 0.6, 0.6, 0), Vector3(0.06, 1.5, 0.06), "4b4754")
		lp.cone(Vector3(-2.4 + i * 0.6, 1.35, 0), 0.07, 0.0, 0.2, 4, "5a5664")
	for y: float in [0.35, 1.1]:
		lp.box(Vector3(0, y, 0), Vector3(5.0, 0.07, 0.05), "4b4754")
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(s * 2.6, 0.75, 0), Vector3(0.36, 2.0, 0.36), "6d6976")


static func _antenna(lp: LowPoly) -> void:
	lp.cone(Vector3(0, -0.2, 0), 0.8, 0.45, 0.9, 7, "4f474c")
	lp.tube([Vector3(0, 0.5, 0), Vector3(0.1, 3.5, 0), Vector3(0.45, 8.0, 0.1)], 0.24, 0.03, 6, "857273")
	for y: float in [2.2, 3.6, 4.8]:
		lp.box(Vector3(0.05, y, 0), Vector3(1.5 - y * 0.2, 0.09, 0.09), "6a5c60")
	lp.glow = 0.7
	lp.blob(Vector3(0.45, 8.0, 0.1), Vector3.ONE * 0.13, "ff4a2a", 0.0, 6, 4)


static func _hull_plate(lp: LowPoly) -> void:
	lp.box(Vector3(0, 0.25, 0), Vector3(2.6, 0.16, 1.7), "75676a")
	lp.box(Vector3(0.5, 0.42, 0.1), Vector3(1.3, 0.22, 1.0), "5a4f55")
	lp.tube([Vector3(-1.2, 0.1, 0.6), Vector3(-1.7, 1.0, 0.8), Vector3(-1.6, 1.7, 0.5)], 0.07, 0.03, 4, "8a4a30")
	lp.tube([Vector3(-1.2, 0.1, -0.5), Vector3(-1.9, 0.6, -0.6)], 0.07, 0.03, 4, "8a4a30")


static func _pipe(lp: LowPoly) -> void:
	lp.tube([Vector3(-2.6, -0.3, 0), Vector3(-2.3, 0.7, 0), Vector3(0, 0.8, 0.1), Vector3(2.2, 0.7, 0), Vector3(2.6, -0.3, 0)], 0.32, 0.32, 8, "6d5f62")
	for x: float in [-1.2, 0.4, 1.7]:
		lp.tube([Vector3(x, 0.77, 0.06), Vector3(x + 0.18, 0.77, 0.06)], 0.42, 0.42, 8, "8e5a40")


static func _vent(lp: LowPoly) -> void:
	lp.cone(Vector3(0, -0.2, 0), 1.0, 0.8, 0.8, 8, "4c454a")
	lp.glow = 0.72
	lp.cone(Vector3(0, 0.58, 0), 0.55, 0.5, 0.06, 8, "ff7a26")


static func _egg(lp: LowPoly) -> void:
	# Trứng sinh vật trôi dạt, nằm sát mép nước đen.
	for i in 4:
		var a := i * 1.9
		var r := [0.42, 0.30, 0.34, 0.22][i] as float
		var at := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else 0.62)
		lp.glow = 0.22
		lp.blob(at + Vector3(0, r * 0.9, 0), Vector3(r, r * 1.35, r), "7a5fd6", 0.05, 8, 6)
		lp.glow = 0.7
		lp.blob(at + Vector3(0, r * 1.5, r * 0.45), Vector3(r, r, r) * 0.55, "58e6ff", 0.05, 6, 4)


static func _dome(lp: LowPoly) -> void:
	lp.cone(Vector3(0, -0.4, 0), 2.6, 2.3, 1.1, 12, "5d5357")
	lp.blob(Vector3(0, 0.6, 0), Vector3(1.9, 1.5, 1.9), "8c7b7a", 0.02, 12, 7)
	lp.glow = 0.6
	for i in 6:
		var a := TAU * i / 6.0
		lp.box(Vector3(cos(a) * 2.35, 0.3, sin(a) * 2.35), Vector3(0.3, 0.2, 0.3), "ffb060")


static func _palm(lp: LowPoly) -> void:
	lp.tube([Vector3.ZERO, Vector3(0.25, 1.4, 0), Vector3(0.7, 2.9, 0.1), Vector3(1.3, 4.3, 0.1)], 0.24, 0.13, 6, "94714d")
	var top := Vector3(1.3, 4.3, 0.1)
	for i in 8:
		var a := TAU * i / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x) * 0.34
		var mid := top + d * 1.1 + Vector3(0, 0.35, 0)
		var tip := top + d * 2.3 + Vector3(0, -0.75, 0)
		var c := lp.vary(Color("4f9a52").srgb_to_linear())
		for flip: float in [-1.0, 1.0]:
			var ref := Vector3(0, flip * 9.0, 0)
			lp.tri(top, mid + side, mid - side, c, mid + ref)
			lp.tri(mid + side, mid - side, tip, c * 0.9, mid + ref)
	for i in 3:
		lp.blob(top + Vector3(cos(i * 2.1), -0.7, sin(i * 2.1)) * 0.22, Vector3.ONE * 0.15, "6b4a30", 0.05, 6, 4)


## Lau sậy mép nước, vài bông nâu.
static func _reed(lp: LowPoly) -> void:
	for i in 11:
		var a := i * 2.4
		var at := Vector3(cos(a), 0, sin(a)) * lp.rng.randf_range(0.05, 0.38)
		var top := at * 1.5 + Vector3.UP * lp.rng.randf_range(0.9, 1.7)
		lp.blade(at, top, 0.045, "6fa84a" if i % 3 else "8dbb55")
		if i % 4 == 0:
			lp.tube([at, at * 1.2 + Vector3.UP * 1.45], 0.018, 0.014, 4, "7fa24c")
			lp.blob(at * 1.2 + Vector3.UP * 1.52, Vector3(0.05, 0.16, 0.05), "7a4a2c", 0.0, 6, 4)


static func _coral(lp: LowPoly) -> void:
	for i in 6:
		var a := i * 1.05
		var d := Vector3(cos(a) * 0.5, 1.0 + lp.rng.randf() * 0.6, sin(a) * 0.5)
		lp.tube([Vector3.ZERO, d * 0.55, d], 0.13, 0.07, 5, ["f0788c", "f5a75c", "c86fd0"][i % 3])


static func _crystal(lp: LowPoly) -> void:
	lp.glow = 0.12
	for i in 5:
		var a := i * 1.4
		var lean := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else 0.55)
		var h := 2.6 if i == 0 else lp.rng.randf_range(0.9, 1.7)
		lp.tube([lean * 0.4 - Vector3(0, 0.3, 0), lean + Vector3(0, h * 0.7, 0), lean * 1.25 + Vector3(0, h, 0)], 0.34 if i == 0 else 0.22, 0.02, 6, "9fdcf5")
