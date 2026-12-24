class_name FishForms
extends RefCounted
## Hình dáng các loài ngoài Verdant: lươn, tôm, cua, sứa... Cùng quy ước với FishModel: dài khoảng 1 đơn vị, đầu quay về -Z.


static func build(lp: LowPoly, f: Dictionary) -> bool:
	match f.form:
		"eel": _eel(lp, f)
		"dragon": _dragon(lp, f)
		"shrimp": _shrimp(lp, f)
		"crab": _crab(lp, f)
		"star": _star(lp, f)
		"dune": _dune(lp, f)
		"cod": _cod(lp, f)
		"needle": _needle(lp, f)
		"aurora": _aurora(lp, f)
		"flying": _flying(lp, f)
		"jelly": _jelly(lp, f)
		"ray": _ray(lp, f)
		"sword": _sword(lp, f)
		"catfish": _catfish(lp, f)
		"bone": _bone(lp, f)
		"ember": _ember(lp, f)
		"cell": _cell(lp, f)
		"wire": _wire(lp, f)
		"embryo": _embryo(lp, f)
		"ancient": _ancient(lp, f)
		_: return false
	return true


## Cá Cuối Cùng: con cá trắng ngà già nua, bảy chiếc vảy mang màu bảy hành tinh, lưng mọc rêu và một cái cây nhỏ,
## trước trán treo ngôi sao cuối cùng của hệ.
static func _ancient(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.0, -0.08), Vector3(0.21, 0.27, 0.46), f.body, 0.05, 13, 9)
	lp.blob(Vector3(0, -0.08, -0.12), Vector3(0.18, 0.21, 0.40), f.belly, 0.03, 11, 7)
	lp.blob(Vector3(0, -0.01, -0.45), Vector3(0.14, 0.15, 0.17), f.body, 0.04, 10, 7)
	lp.tube([Vector3(0, 0, 0.22), Vector3(0, 0.01, 0.42), Vector3(0, 0.03, 0.56)], 0.15, 0.06, 8, f.body)
	# Vảy lưng xếp như ngói.
	for row in 5:
		for s: float in [-1.0, 1.0]:
			var z := -0.30 + row * 0.13
			var r := sqrt(maxf(1.0 - pow((z + 0.08) / 0.47, 2.0), 0.0))
			lp.blob(Vector3(s * 0.135 * r, 0.20 * r, z), Vector3(0.06, 0.035, 0.085), "e2cd9c" if row % 2 == 0 else "d6bb82", 0.02, 7, 4)
	# Đuôi và vây xoè như cánh hoa, có tia vàng.
	for s: float in [-1.0, 1.0]:
		for k in 5:
			var a := 0.12 + k * 0.24
			var b := a + 0.24
			var tone: String = f.fin if k % 2 == 0 else "ffd98a"
			FishModel._fin(lp, Vector3(0, s * 0.02, 0.52), Vector3(0, s * 0.62 * sin(a), 0.54 + 0.58 * cos(a) * (0.72 + 0.1 * k)), Vector3(0, s * 0.62 * sin(b), 0.54 + 0.58 * cos(b) * (0.72 + 0.1 * (k + 1))), tone)
		for k in 4:
			var a := 0.15 + k * 0.33
			var b := a + 0.33
			var tone: String = f.fin if k % 2 == 0 else "ffd98a"
			FishModel._fin(lp, Vector3(s * 0.17, -0.08, -0.22), Vector3(s * (0.17 + 0.46 * cos(a)), -0.14 - 0.10 * sin(a), -0.24 + 0.46 * sin(a)), Vector3(s * (0.17 + 0.46 * cos(b)), -0.14 - 0.10 * sin(b), -0.24 + 0.46 * sin(b)), tone)
		FishModel._fin(lp, Vector3(s * 0.12, -0.18, 0.10), Vector3(s * 0.10, -0.16, 0.24), Vector3(s * 0.24, -0.34, 0.34), f.fin)
		# Râu dài.
		lp.tube([Vector3(s * 0.08, -0.07, -0.58), Vector3(s * 0.20, -0.15, -0.60), Vector3(s * 0.28, -0.25, -0.46), Vector3(s * 0.30, -0.30, -0.24)], 0.016, 0.005, 5, "ffd98a")
	# Bảy chiếc vảy của bảy hành tinh, mỗi bên hông một hàng.
	lp.glow = 0.7
	for i in 7:
		var z := -0.30 + i * 0.09
		var r := sqrt(maxf(1.0 - pow((z + 0.08) / 0.47, 2.0), 0.0))
		for s: float in [-1.0, 1.0]:
			lp.blob(Vector3(s * 0.205 * r, 0.015 + 0.03 * sin(i * 1.3), z), Vector3(0.022, 0.045, 0.04), FishCatalog.PLANETS[i].color, 0.0, 7, 5)
	# Ngôi sao treo trước trán.
	lp.glow = 0.0
	lp.tube([Vector3(0, 0.12, -0.48), Vector3(0, 0.30, -0.58), Vector3(0, 0.33, -0.76), Vector3(0, 0.24, -0.86)], 0.022, 0.009, 5, "d6bb82")
	lp.glow = 1.0
	lp.blob(Vector3(0, 0.20, -0.87), Vector3.ONE * 0.06, "fff3b8", 0.0, 8, 6)
	lp.glow = 0.0
	# Rêu và cái cây nhỏ trên lưng.
	lp.blob(Vector3(0, 0.255, 0.0), Vector3(0.10, 0.045, 0.17), "6fae5a", 0.03, 8, 4)
	lp.tube([Vector3(0, 0.27, 0.02), Vector3(0.012, 0.38, 0.03), Vector3(0, 0.45, 0.02)], 0.020, 0.010, 5, "8a6a48")
	lp.blob(Vector3(0, 0.50, 0.02), Vector3(0.10, 0.075, 0.10), "7cc463", 0.04, 8, 5)
	lp.blob(Vector3(0.05, 0.45, 0.07), Vector3(0.06, 0.045, 0.06), "93d673", 0.04, 7, 4)
	FishModel._eyes(lp, Vector3(0.115, 0.05, -0.54), 0.042)


static func _body(from: float, to: float, sway: float) -> Array:
	var pts: Array = []
	for i in 13:
		var k := i / 12.0
		pts.append(Vector3(sin(k * TAU * 1.2) * sway, 0, lerpf(from, to, k)))
	return pts


static func _eel(lp: LowPoly, f: Dictionary) -> void:
	var pts := _body(-0.46, 0.72, 0.09)
	lp.tube(pts, 0.125, 0.02, 9, f.body)
	lp.blob(Vector3(0, 0.0, -0.52), Vector3(0.14, 0.13, 0.26), f.body, 0.03, 9, 6)
	lp.blob(Vector3(0, -0.05, -0.54), Vector3(0.115, 0.08, 0.18), f.belly, 0.02, 9, 5)
	for i in range(2, 12):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var top := lerpf(0.11, 0.02, i / 12.0)
		FishModel._fin(lp, a + Vector3.UP * top * 0.8, b + Vector3.UP * top * 0.8, (a + b) * 0.5 + Vector3(0, top + 0.10, 0.05), f.fin)
		FishModel._fin(lp, a - Vector3.UP * top * 0.8, b - Vector3.UP * top * 0.8, (a + b) * 0.5 - Vector3(0, top + 0.05, -0.05), f.belly)
	FishModel._side_fins(lp, 0.11, 0.13, f.fin)
	FishModel._eyes(lp, Vector3(0.095, 0.05, -0.60), 0.04)


static func _dragon(lp: LowPoly, f: Dictionary) -> void:
	var pts := _body(-0.40, 0.80, 0.12)
	lp.tube(pts, 0.15, 0.025, 9, f.body)
	lp.blob(Vector3(0, 0.03, -0.50), Vector3(0.17, 0.15, 0.20), f.body, 0.05, 9, 6)
	lp.blob(Vector3(0, -0.02, -0.68), Vector3(0.11, 0.08, 0.15), f.body, 0.05, 8, 5)
	lp.blob(Vector3(0, -0.10, -0.60), Vector3(0.10, 0.04, 0.17), f.belly, 0.03, 8, 5)
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.09, 0.14, -0.44), Vector3(s * 0.17, 0.27, -0.34), Vector3(s * 0.15, 0.38, -0.20)], 0.035, 0.006, 5, "f4e2b8")
		lp.tube([Vector3(s * 0.08, -0.02, -0.78), Vector3(s * 0.20, 0.02, -0.80), Vector3(s * 0.30, 0.10, -0.62), Vector3(s * 0.36, 0.05, -0.44)], 0.014, 0.004, 4, f.fin)
		FishModel._fin(lp, Vector3(s * 0.13, 0.02, -0.40), Vector3(s * 0.13, -0.06, -0.30), Vector3(s * 0.34, 0.10, -0.14), f.fin)
	lp.glow = 0.8
	for i in range(1, 12):
		var a: Vector3 = pts[i]
		var top := lerpf(0.14, 0.02, i / 12.0)
		FishModel._fin(lp, a + Vector3(0, top * 0.8, -0.04), a + Vector3(0, top * 0.8, 0.05), a + Vector3(0, top + 0.13, 0.08), f.fin)
		lp.blob(a - Vector3.UP * top * 0.75, Vector3(top * 0.55, top * 0.4, 0.045), f.belly, 0.0, 6, 3)
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.12, 0.09, -0.61), Vector3.ONE * 0.040, "fff07a", 0.0, 7, 4)
	FishModel._tail(lp, 0.80, 0.22, 0.17, f.fin)
	lp.glow = 0.0


static func _shrimp(lp: LowPoly, f: Dictionary) -> void:
	var hot: bool = f.get("hot", false)
	var at := Vector3(0, 0.02, -0.26)
	lp.blob(at, Vector3(0.15, 0.17, 0.26), f.body, 0.04, 9, 6)
	lp.cone(at + Vector3(0, 0.10, -0.18), 0.05, 0.0, 0.02, 5, f.fin)
	FishModel._fin(lp, at + Vector3(0, 0.12, -0.14), at + Vector3(0, 0.02, -0.24), at + Vector3(0, 0.15, -0.46), f.fin)
	# Bụng gập xuống từng đốt.
	var p := at + Vector3(0, 0.04, 0.24)
	var way := Vector3.BACK
	for i in 5:
		var k := i / 4.0
		lp.glow = 0.55 if hot and i % 2 else 0.0
		lp.blob(p, Vector3(0.14, 0.15, 0.085) * lerpf(1.0, 0.55, k), f.body if i % 2 == 0 else f.belly, 0.02, 8, 5)
		way = Vector3(0, -sin(i * 0.36), cos(i * 0.36))
		p += way * lerpf(0.11, 0.07, k)
	lp.glow = 0.0
	for s: float in [-1.0, 0.0, 1.0]:
		FishModel._fin(lp, p - way * 0.06 + Vector3(s * 0.05 - 0.03, 0, 0), p - way * 0.06 + Vector3(s * 0.05 + 0.03, 0, 0), p + way * 0.16 + Vector3(s * 0.13, 0, 0), f.fin)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var z := -0.36 + i * 0.09
			lp.tube([Vector3(s * 0.08, -0.08, z), Vector3(s * 0.17, -0.18, z - 0.02), Vector3(s * 0.15, -0.30, z - 0.04)], 0.018, 0.008, 4, f.fin)
		lp.tube([Vector3(s * 0.05, 0.05, -0.48), Vector3(s * 0.12, 0.22, -0.66), Vector3(s * 0.24, 0.30, -0.40), Vector3(s * 0.32, 0.24, -0.02)], 0.012, 0.004, 4, f.belly)
		lp.tube([Vector3(s * 0.09, -0.04, -0.40), Vector3(s * 0.19, -0.06, -0.54), Vector3(s * 0.14, -0.05, -0.66)], 0.028, 0.03, 5, f.body)
		lp.blob(Vector3(s * 0.13, -0.05, -0.70), Vector3(0.045, 0.035, 0.075), f.fin, 0.03, 6, 4)
	FishModel._eyes(lp, Vector3(0.11, 0.12, -0.46), 0.045)


static func _crab(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.02, 0), Vector3(0.40, 0.17, 0.30), f.body, 0.05, 11, 6)
	lp.blob(Vector3(0, -0.05, -0.02), Vector3(0.36, 0.13, 0.27), f.belly, 0.03, 10, 5)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var z := -0.04 + i * 0.13
			lp.tube([Vector3(s * 0.30, -0.03, z), Vector3(s * 0.54, 0.11, z + 0.05), Vector3(s * 0.66, -0.20, z + 0.12)], 0.042, 0.014, 5, f.body)
		lp.tube([Vector3(s * 0.28, 0.0, -0.18), Vector3(s * 0.48, 0.05, -0.32), Vector3(s * 0.40, 0.08, -0.46)], 0.05, 0.06, 6, f.body)
		lp.blob(Vector3(s * 0.37, 0.09, -0.54), Vector3(0.10, 0.09, 0.12), f.fin, 0.05, 8, 5)
		for k: float in [-1.0, 1.0]:
			lp.tube([Vector3(s * 0.37 + k * 0.05, 0.09, -0.60), Vector3(s * 0.37 + k * 0.085, 0.10, -0.68), Vector3(s * 0.37 + k * 0.02, 0.10, -0.77)], 0.036, 0.006, 5, f.fin)
		lp.tube([Vector3(s * 0.11, 0.10, -0.23), Vector3(s * 0.13, 0.24, -0.29)], 0.022, 0.02, 5, f.body)
	FishModel._eyes(lp, Vector3(0.13, 0.27, -0.30), 0.058)
	match f.deco:
		"snow":
			for i in 5:
				lp.blob(Vector3(-0.22 + i * 0.11, 0.17 + 0.05 * sin(i * 1.7), 0.04 + 0.05 * (i % 2)), Vector3(0.12, 0.09, 0.13), "ffffff", 0.06, 7, 4)
		"moss":
			for i in 9:
				var at := Vector3(lp.rng.randf_range(-0.27, 0.27), 0.14, lp.rng.randf_range(-0.12, 0.18))
				lp.blob(at, Vector3(0.09, 0.06, 0.09), f.fin, 0.15, 6, 4)
				if i % 3 == 0:
					lp.tube([at, at + Vector3(0.02, 0.16, 0.0)], 0.012, 0.008, 4, "5fae52")
					lp.blob(at + Vector3(0.02, 0.18, 0), Vector3.ONE * 0.04, ["ff9ac0", "ffe07a", "ffffff"][i / 3], 0.0, 6, 4)
		"lava":
			for i in 9:
				var at := Vector3(lp.rng.randf_range(-0.28, 0.28), 0.12, lp.rng.randf_range(-0.16, 0.18))
				lp.glow = 0.8 if i % 2 else 0.0
				lp.blob(at, Vector3(0.05, 0.075, 0.05) if i % 2 else Vector3(0.10, 0.09, 0.10), f.belly if i % 2 else f.fin, 0.2, 6, 4)
			lp.glow = 0.0


static func _star(lp: LowPoly, f: Dictionary) -> void:
	var top := Vector3(0, 0.17, 0)
	var a := Color(f.body).srgb_to_linear()
	var b := Color(f.belly).srgb_to_linear()
	for i in 10:
		var p: Array[Vector3] = []
		for k in 2:
			var t := -PI * 0.5 + TAU * (i + k) / 10.0
			p.append(Vector3(cos(t), 0, sin(t)) * (0.62 if (i + k) % 2 == 0 else 0.25))
		lp.tri(p[0], p[1], top, a if i % 2 else a.lerp(b, 0.35), Vector3.ZERO)
		lp.tri(p[0], p[1], Vector3(0, -0.10, 0), b, Vector3.ZERO)
	lp.glow = 0.7
	for i in 5:
		var t := -PI * 0.5 + TAU * i / 5.0
		for k in 3:
			var far := 0.20 + k * 0.12
			lp.blob(Vector3(cos(t) * far, 0.155 - far * 0.24, sin(t) * far), Vector3.ONE * (0.042 - k * 0.008), "fff2a8" if k % 2 == 0 else f.fin, 0.0, 6, 4)
	lp.glow = 0.0
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.085, 0.17, -0.04), Vector3.ONE * 0.058, "ffffff", 0.0, 8, 5)
		lp.blob(Vector3(s * 0.085, 0.205, -0.055), Vector3.ONE * 0.036, "1b2233", 0.0, 7, 4)


static func _dune(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, -0.02, 0), Vector3(0.21, 0.20, 0.46), f.body, 0.05, 10, 7)
	lp.blob(Vector3(0, -0.09, -0.02), Vector3(0.18, 0.14, 0.40), f.belly, 0.04, 9, 6)
	# Ba cồn cát trên lưng, sườn thoải sườn dốc.
	for i in 3:
		var z := -0.24 + i * 0.22
		var tall := [0.24, 0.31, 0.22][i] as float
		for s: float in [-1.0, 1.0]:
			lp.tri(Vector3(s * 0.13, 0.08, z - 0.13), Vector3(s * 0.12, 0.08, z + 0.13), Vector3(0, 0.12 + tall, z + 0.09), Color(f.fin).lightened(0.12 * (i % 2)).srgb_to_linear(), Vector3(0, 0, z))
		lp.tri(Vector3(-0.12, 0.08, z + 0.13), Vector3(0.12, 0.08, z + 0.13), Vector3(0, 0.12 + tall, z + 0.09), Color(f.fin).darkened(0.25).srgb_to_linear(), Vector3(0, 0, z))
	FishModel._tail(lp, 0.40, 0.28, 0.20, f.fin)
	FishModel._side_fins(lp, 0.20, 0.24, f.fin)
	FishModel._eyes(lp, Vector3(0.14, 0.06, -0.33), 0.06)


static func _cod(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0, 0.02), Vector3(0.17, 0.21, 0.50), f.body, 0.05, 10, 8)
	lp.blob(Vector3(0, -0.07, -0.02), Vector3(0.15, 0.16, 0.44), f.belly, 0.04, 9, 7)
	for i in 3:
		var z := -0.20 + i * 0.22
		FishModel._fin(lp, Vector3(0, 0.17, z), Vector3(0, 0.15, z + 0.17), Vector3(0, 0.35 - i * 0.03, z + 0.15), f.fin)
	for i in 8:
		lp.blob(Vector3((1.0 if i % 2 else -1.0) * 0.145, 0.09 - 0.03 * (i % 3), -0.18 + i * 0.07), Vector3(0.03, 0.03, 0.03), "ffffff", 0.0, 6, 4)
	lp.tube([Vector3(0, -0.16, -0.42), Vector3(0, -0.27, -0.44), Vector3(0, -0.33, -0.38)], 0.018, 0.006, 4, "eafcff")
	FishModel._tail(lp, 0.46, 0.22, 0.20, f.fin)
	FishModel._side_fins(lp, 0.16, 0.17, f.fin)
	FishModel._eyes(lp, Vector3(0.115, 0.05, -0.36), 0.06)


static func _needle(lp: LowPoly, f: Dictionary) -> void:
	lp.tube([Vector3(0, 0, -0.95), Vector3(0, 0, -0.45), Vector3(0, 0, -0.30)], 0.006, 0.07, 6, f.belly)
	lp.tube([Vector3(0, 0, -0.32), Vector3(0, 0, -0.10), Vector3(0, 0, 0.30), Vector3(0, 0, 0.55)], 0.085, 0.03, 6, f.body)
	lp.glow = 0.5
	for i in 6:
		var z := -0.20 + i * 0.12
		lp.tube([Vector3(0, 0.05, z), Vector3(0, 0.20 - i * 0.015, z + 0.12)], 0.028, 0.002, 4, f.fin)
	lp.glow = 0.0
	FishModel._fin(lp, Vector3(0, -0.05, 0.18), Vector3(0, -0.04, 0.36), Vector3(0, -0.22, 0.42), f.fin)
	FishModel._tail(lp, 0.54, 0.26, 0.20, f.fin)
	FishModel._side_fins(lp, 0.07, 0.20, f.fin)
	FishModel._eyes(lp, Vector3(0.062, 0.03, -0.30), 0.042)


static func _aurora(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0, -0.08), Vector3(0.13, 0.17, 0.42), f.body, 0.04, 10, 8)
	lp.blob(Vector3(0, -0.06, -0.10), Vector3(0.11, 0.12, 0.36), "4a6fc0", 0.03, 9, 6)
	# Vây dài như dải cực quang, đổi màu dần.
	lp.glow = 0.85
	var tones: Array[String] = [f.fin, "6fe0ff", "8f7cff", "d07cff"]
	for band in 3:
		var x := (band - 1) * 0.05
		for i in 7:
			var z := -0.16 + i * 0.15
			var a := Vector3(x + sin(i * 0.9 + band) * 0.05, 0.10 + band * 0.02, z)
			var b := Vector3(x + sin((i + 1) * 0.9 + band) * 0.05, 0.10 + band * 0.02, z + 0.15)
			var tall := 0.42 * sin(PI * (i + 1.0) / 8.5) + 0.08 * band
			var hex: String = tones[(band + i / 3) % 4]
			FishModel._fin(lp, a, b, a + Vector3(x, tall, 0.14), hex)
			FishModel._fin(lp, b, a + Vector3(x, tall, 0.14), b + Vector3(x, tall * 0.92, 0.14), hex)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			FishModel._fin(lp, Vector3(0, s * 0.03, 0.26), Vector3(0, s * (0.05 + i * 0.03), 0.40), Vector3(s * 0.05, s * (0.16 + i * 0.09), 0.62 + i * 0.13), tones[i])
		FishModel._fin(lp, Vector3(s * 0.11, -0.04, -0.20), Vector3(s * 0.11, -0.06, -0.02), Vector3(s * 0.50, -0.16, 0.24), tones[1])
	for i in 6:
		lp.blob(Vector3((1.0 if i % 2 else -1.0) * 0.118, 0.02, -0.28 + i * 0.08), Vector3.ONE * 0.022, "d8fff0", 0.0, 6, 4)
	lp.glow = 0.0
	FishModel._eyes(lp, Vector3(0.09, 0.05, -0.37), 0.05)


static func _flying(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3.ZERO, Vector3(0.11, 0.13, 0.46), f.body, 0.04, 9, 8)
	lp.blob(Vector3(0, -0.05, -0.02), Vector3(0.095, 0.10, 0.40), f.belly, 0.03, 8, 6)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var a := 0.25 + i * 0.32
			var b := a + 0.32
			var tone: String = f.fin if i % 2 == 0 else "bfeaff"
			FishModel._fin(lp, Vector3(s * 0.09, 0.03, -0.16 + i * 0.02), Vector3(s * (0.09 + 0.82 * cos(a)), 0.16, -0.24 + 0.62 * sin(a)), Vector3(s * (0.09 + 0.80 * cos(b)), 0.15, -0.24 + 0.62 * sin(b)), tone)
		FishModel._fin(lp, Vector3(s * 0.06, -0.02, 0.22), Vector3(s * 0.05, -0.02, 0.32), Vector3(s * 0.34, 0.02, 0.44), f.fin)
	FishModel._fin(lp, Vector3(0, 0.10, 0.12), Vector3(0, 0.08, 0.30), Vector3(0, 0.24, 0.34), f.fin)
	FishModel._tail(lp, 0.42, 0.26, 0.22, f.fin)
	FishModel._eyes(lp, Vector3(0.08, 0.03, -0.33), 0.052)


static func _jelly(lp: LowPoly, f: Dictionary) -> void:
	var a := Color(f.body).srgb_to_linear()
	var b := Color(f.belly).srgb_to_linear()
	var rows: Array = []
	for r in 5:
		var phi := PI * 0.5 * r / 4.0
		var row: Array[Vector3] = []
		for i in 12:
			var t := TAU * i / 12.0
			var out := sin(phi) * 0.40 * (1.08 if r == 4 and i % 2 else 1.0)
			row.append(Vector3(cos(t) * out, 0.10 + cos(phi) * 0.34, sin(t) * out))
		rows.append(row)
	lp.glow = 0.45
	for r in 4:
		for i in 12:
			var k := (i + 1) % 12
			var tone := a.lerp(b, 0.7 if i % 3 == 0 else r * 0.12)
			lp.tri(rows[r][i], rows[r][k], rows[r + 1][i], tone, Vector3.ZERO)
			lp.tri(rows[r][k], rows[r + 1][k], rows[r + 1][i], tone, Vector3.ZERO)
	for i in 12:
		lp.tri(rows[4][i], rows[4][(i + 1) % 12], Vector3(0, 0.16, 0), a * 0.55, Vector3(0, 0.6, 0))
	for i in 8:
		var t := TAU * i / 8.0
		var d := Vector3(cos(t), 0, sin(t))
		var pts: Array = []
		for k in 5:
			pts.append(d * (0.30 + 0.05 * sin(k * 1.6 + i)) + Vector3(0, 0.12 - k * (0.13 + 0.03 * (i % 3)), 0))
		lp.tube(pts, 0.022, 0.006, 4, f.fin if i % 2 else f.belly)
	for i in 4:
		var t := TAU * i / 4.0 + 0.4
		lp.tube([Vector3(cos(t) * 0.09, 0.14, sin(t) * 0.09), Vector3(cos(t) * 0.12, -0.08, sin(t) * 0.12), Vector3(cos(t) * 0.05, -0.26, sin(t) * 0.05)], 0.06, 0.02, 5, "ffffff")
	lp.glow = 0.0
	FishModel._eyes(lp, Vector3(0.13, 0.22, -0.33), 0.052)


static func _ray(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.02, -0.02), Vector3(0.20, 0.10, 0.36), f.body, 0.03, 10, 6)
	var dark := Color(f.body).srgb_to_linear()
	var pale := Color(f.belly).srgb_to_linear()
	for s: float in [-1.0, 1.0]:
		var rim: Array[Vector3] = [Vector3(0, 0, -0.42), Vector3(s * 0.26, 0.0, -0.36), Vector3(s * 0.52, 0.03, -0.17), Vector3(s * 0.80, 0.09, 0.06), Vector3(s * 0.46, 0.02, 0.17), Vector3(s * 0.18, 0.0, 0.32), Vector3(0, 0, 0.36)]
		for i in rim.size() - 1:
			lp.tri(rim[i], rim[i + 1], Vector3(0, 0.11, 0), dark if i % 2 else dark.lightened(0.10), Vector3(0, -1, 0))
			lp.tri(rim[i], rim[i + 1], Vector3(0, -0.07, 0), pale, Vector3(0, 1, 0))
		for i in 4:
			lp.blob(Vector3(s * (0.20 + i * 0.12), 0.085 - 0.005 * i, -0.12 + 0.09 * (i % 2)), Vector3(0.036, 0.02, 0.036), "bfe6ff", 0.0, 6, 3)
		FishModel._fin(lp, Vector3(s * 0.10, 0, -0.38), Vector3(s * 0.17, 0, -0.35), Vector3(s * 0.15, 0.02, -0.54), f.fin)
	lp.tube([Vector3(0, 0.03, 0.28), Vector3(0, 0.05, 0.62), Vector3(0, 0.03, 0.95), Vector3(0, 0.06, 1.18)], 0.035, 0.005, 5, f.fin)
	FishModel._fin(lp, Vector3(0, 0.04, 0.50), Vector3(0, 0.05, 0.60), Vector3(0, 0.16, 0.62), "f0c83c")
	FishModel._eyes(lp, Vector3(0.14, 0.10, -0.24), 0.048)


static func _sword(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0, 0.05), Vector3(0.13, 0.17, 0.50), f.body, 0.03, 10, 8)
	lp.blob(Vector3(0, -0.06, 0.02), Vector3(0.11, 0.13, 0.43), f.belly, 0.03, 9, 7)
	lp.tube([Vector3(0, 0.02, -0.36), Vector3(0, 0.03, -0.60), Vector3(0, 0.03, -1.0)], 0.06, 0.004, 5, f.fin)
	# Vây lưng như cánh buồm xẻ tia.
	for i in 6:
		var z := -0.24 + i * 0.09
		FishModel._fin(lp, Vector3(0, 0.13, z), Vector3(0, 0.13, z + 0.10), Vector3(0, 0.54 - i * 0.055, z + 0.17), f.fin if i % 2 else "3f66c8")
	lp.glow = 0.6
	for s: float in [-1.0, 1.0]:
		var z := -0.20
		for i in 5:
			lp.tube([Vector3(s * 0.125, 0.03 * (1 if i % 2 else -1), z), Vector3(s * 0.125, -0.03 * (1 if i % 2 else -1), z + 0.09)], 0.012, 0.012, 4, f.fin)
			z += 0.09
	lp.glow = 0.0
	FishModel._fin(lp, Vector3(0, 0.04, 0.48), Vector3(0, -0.01, 0.60), Vector3(0, 0.42, 0.82), f.body)
	FishModel._fin(lp, Vector3(0, -0.04, 0.48), Vector3(0, 0.01, 0.60), Vector3(0, -0.42, 0.82), f.body)
	FishModel._side_fins(lp, 0.12, 0.26, f.body)
	FishModel._eyes(lp, Vector3(0.095, 0.05, -0.30), 0.055)


static func _catfish(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.0, -0.26), Vector3(0.27, 0.17, 0.27), f.body, 0.05, 10, 6)
	lp.blob(Vector3(0, -0.02, 0.12), Vector3(0.17, 0.15, 0.40), f.body, 0.04, 9, 7)
	lp.blob(Vector3(0, -0.07, -0.20), Vector3(0.24, 0.12, 0.28), f.belly, 0.03, 9, 5)
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.19, -0.04, -0.46), Vector3(s * 0.38, 0.04, -0.60), Vector3(s * 0.56, -0.02, -0.44), Vector3(s * 0.62, -0.12, -0.24)], 0.020, 0.005, 4, f.belly)
		lp.tube([Vector3(s * 0.10, -0.12, -0.48), Vector3(s * 0.16, -0.22, -0.56), Vector3(s * 0.22, -0.30, -0.46)], 0.016, 0.005, 4, f.belly)
	# Rêu và một mẩu bia mộ dính trên lưng.
	lp.box(Vector3(0.02, 0.22, 0.0), Vector3(0.05, 0.20, 0.16), "9a9a90")
	for i in 6:
		lp.blob(Vector3(lp.rng.randf_range(-0.11, 0.11), 0.13, lp.rng.randf_range(-0.2, 0.26)), Vector3(0.07, 0.04, 0.07), f.fin, 0.15, 6, 4)
	FishModel._fin(lp, Vector3(0, -0.12, 0.16), Vector3(0, -0.08, 0.44), Vector3(0, -0.26, 0.40), f.fin)
	FishModel._tail(lp, 0.46, 0.20, 0.15, f.fin)
	FishModel._side_fins(lp, 0.22, 0.17, f.fin)
	FishModel._eyes(lp, Vector3(0.19, 0.10, -0.40), 0.045)


static func _bone(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.02, -0.38), Vector3(0.14, 0.18, 0.20), f.body, 0.05, 9, 6)
	lp.blob(Vector3(0, -0.09, -0.46), Vector3(0.09, 0.05, 0.15), f.belly, 0.04, 8, 4)
	lp.tube([Vector3(0, 0.02, -0.24), Vector3(0, 0.03, 0.10), Vector3(0, 0.0, 0.55)], 0.035, 0.018, 6, f.body)
	for i in 7:
		var z := -0.14 + i * 0.09
		var tall := 0.25 * sin(PI * (i + 1.5) / 9.0)
		lp.tube([Vector3(0, 0.03, z), Vector3(0, 0.03 + tall, z + 0.09)], 0.018, 0.005, 4, f.body)
		for s: float in [-1.0, 1.0]:
			lp.tube([Vector3(0, 0.02, z), Vector3(s * tall * 0.55, -tall * 0.4, z + 0.03), Vector3(s * tall * 0.32, -tall * 1.05, z + 0.06)], 0.018, 0.006, 4, f.body)
	for s: float in [-1.0, 1.0]:
		for k in 3:
			lp.tube([Vector3(0, 0, 0.54), Vector3(0, s * (0.09 + k * 0.08), 0.74 - k * 0.02)], 0.015, 0.005, 4, f.body)
		lp.blob(Vector3(s * 0.10, 0.06, -0.44), Vector3(0.05, 0.065, 0.065), "2a2a30", 0.0, 8, 5)
		lp.glow = 0.95
		lp.blob(Vector3(s * 0.135, 0.06, -0.455), Vector3.ONE * 0.030, f.fin, 0.0, 7, 4)
		lp.glow = 0.0


static func _ember(lp: LowPoly, f: Dictionary) -> void:
	lp.glow = 0.9
	lp.blob(Vector3.ZERO, Vector3(0.27, 0.27, 0.35), f.belly, 0.03, 10, 7)
	lp.glow = 0.0
	# Vảy than nguội bọc ngoài, kẽ hở lộ lõi đỏ.
	for r in 4:
		var phi := PI * (r + 0.9) / 4.8
		var n: int = [5, 8, 8, 5][r]
		for i in n:
			var a := TAU * (i + 0.5 * (r % 2)) / n
			var d := Vector3(sin(phi) * cos(a), cos(phi), sin(phi) * sin(a))
			lp.blob(d * Vector3(0.27, 0.27, 0.35), Vector3(0.105, 0.105, 0.115), f.body, 0.22, 6, 4)
	lp.glow = 0.9
	for i in 3:
		FishModel._fin(lp, Vector3(0, 0.26, -0.12 + i * 0.12), Vector3(0, 0.26, 0.02 + i * 0.12), Vector3(0, 0.50 - i * 0.04, 0.10 + i * 0.12), f.fin if i % 2 else "ffd24a")
	FishModel._tail(lp, 0.34, 0.34, 0.26, f.fin)
	FishModel._fin(lp, Vector3(0, 0.05, 0.32), Vector3(0, -0.05, 0.32), Vector3(0, 0, 0.62), "ffd24a")
	FishModel._side_fins(lp, 0.30, 0.20, f.fin)
	lp.glow = 0.0
	FishModel._eyes(lp, Vector3(0.20, 0.10, -0.31), 0.072)


static func _cell(lp: LowPoly, f: Dictionary) -> void:
	lp.glow = 0.25
	lp.blob(Vector3(0.08, 0, 0.10), Vector3(0.33, 0.31, 0.33), f.body, 0.06, 11, 7)
	lp.blob(Vector3(-0.10, 0.06, -0.16), Vector3(0.27, 0.26, 0.27), f.belly, 0.05, 10, 6)
	lp.glow = 0.8
	for i in 7:
		var d := TerrainShape.random_dir(lp.rng)
		lp.blob(Vector3(0.08, 0, 0.10) + d * 0.31, Vector3.ONE * lp.rng.randf_range(0.05, 0.09), f.fin, 0.0, 7, 5)
	lp.glow = 0.0
	for i in 26:
		var d := TerrainShape.random_dir(lp.rng)
		if d.z < -0.35:
			continue
		var at := Vector3(0.06, 0.01, 0.06) + d * 0.33
		lp.tube([at, at + d * 0.10 + Vector3(0, 0.02, 0.03), at + d * 0.15 + Vector3(0, 0, 0.08)], 0.014, 0.004, 3, f.fin)
	FishModel._eyes(lp, Vector3(0.10, 0.10, -0.40), 0.075)


static func _wire(lp: LowPoly, f: Dictionary) -> void:
	lp.box(Vector3(0, 0, -0.12), Vector3(0.26, 0.26, 0.46), f.body)
	lp.box(Vector3(0, 0, -0.38), Vector3(0.20, 0.20, 0.10), "8894a4")
	for i in 3:
		lp.box(Vector3(0, 0, -0.24 + i * 0.13), Vector3(0.29, 0.29, 0.03), "3a424e")
	for i in 4:
		var x := (i - 1.5) * 0.07
		var pts: Array = []
		for k in 6:
			pts.append(Vector3(x * (1.0 + k * 0.35), sin(k * 1.2 + i) * 0.06, 0.10 + k * 0.11))
		lp.tube(pts, 0.026, 0.02, 5, [f.belly, "e84a4a", f.fin, "5fd07a"][i])
		lp.glow = 0.9
		lp.blob(pts[5], Vector3.ONE * 0.042, f.fin, 0.0, 6, 4)
		lp.glow = 0.0
	lp.glow = 0.8
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.13, 0.0, -0.18), Vector3(s * 0.26, 0.08, -0.10), Vector3(s * 0.24, -0.04, -0.03), Vector3(s * 0.42, 0.05, 0.08)], 0.02, 0.006, 4, f.fin)
	lp.tube([Vector3(0, 0.12, -0.16), Vector3(0, 0.25, -0.08), Vector3(0, 0.20, 0.0), Vector3(0, 0.38, 0.09)], 0.022, 0.006, 4, f.belly)
	lp.glow = 0.0
	FishModel._eyes(lp, Vector3(0.115, 0.05, -0.36), 0.07)


static func _embryo(lp: LowPoly, f: Dictionary) -> void:
	lp.blob(Vector3(0, 0.10, -0.22), Vector3(0.27, 0.27, 0.29), f.body, 0.03, 12, 8)
	lp.blob(Vector3(0, -0.04, 0.0), Vector3(0.20, 0.21, 0.24), f.body, 0.03, 10, 7)
	var pts: Array = []
	for i in 12:
		var a := -0.6 + i * 0.42
		var r := 0.30 - i * 0.017
		pts.append(Vector3(0, -0.08 - cos(a) * r + 0.12, 0.20 + sin(a) * r))
	lp.tube(pts, 0.13, 0.02, 8, f.body)
	lp.glow = 0.75
	for i in 9:
		var out := (pts[i] as Vector3) - Vector3(0, 0.04, 0.20)
		lp.blob((pts[i] as Vector3) + out.normalized() * lerpf(0.11, 0.03, i / 9.0), Vector3.ONE * 0.035, f.fin, 0.0, 6, 4)
	var ring: Array = []
	for i in 21:
		var a := TAU * i / 20.0
		ring.append(Vector3(cos(a) * 0.52, sin(a) * 0.16 + 0.02, sin(a) * 0.52))
	lp.tube(ring, 0.016, 0.016, 4, "b890ff")
	lp.glow = 0.0
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.17, 0.13, -0.38), Vector3(0.085, 0.10, 0.085), "1a1026", 0.0, 9, 6)
		lp.glow = 0.95
		lp.blob(Vector3(s * 0.20, 0.17, -0.445), Vector3.ONE * 0.026, "d8b8ff", 0.0, 6, 4)
		lp.glow = 0.0
		lp.tube([Vector3(s * 0.16, -0.06, -0.08), Vector3(s * 0.26, -0.14, -0.14), Vector3(s * 0.22, -0.18, -0.24)], 0.04, 0.02, 5, f.belly)
