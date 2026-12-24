class_name PearlForms
extends RefCounted
## Hình ngọc của các loài ngoài Verdant, mỗi loài một hình. Kích thước khoảng ±0,9 như trong PearlModel.


static func build(lp: LowPoly, g: Dictionary) -> bool:
	var a: String = g.color
	var b: String = g.color2
	match g.shape:
		"world":  # hành tinh tí hon có vành đai
			lp.blob(Vector3.ZERO, Vector3.ONE * 0.58, a, 0.0, 14, 9)
			for i in 7:
				var d := Vector3(cos(i * 2.4) * cos(i * 0.9 - 2.7), sin(i * 0.9 - 2.7), sin(i * 2.4) * cos(i * 0.9 - 2.7))
				lp.blob(d * 0.44, Vector3(0.24, 0.20, 0.24), b, 0.08, 7, 5)
			var belt: Array = []
			for i in 33:
				belt.append(Vector3(cos(i * TAU / 32.0) * 0.95, sin(i * TAU / 32.0) * 0.24, sin(i * TAU / 32.0) * 0.90))
			lp.tube(belt, 0.05, 0.05, 6, "ffe08a")
		"pyramid":  # tháp bậc như cồn cát
			for i in 4:
				lp.cone(Vector3(0, -0.72 + i * 0.36, 0), 0.92 - i * 0.22, 0.80 - i * 0.22, 0.30, 4, a if i % 2 == 0 else b)
			lp.cone(Vector3(0, 0.66, 0), 0.20, 0.0, 0.34, 4, b)
		"coil":  # xoáy ốc phẳng
			var pts: Array = []
			for i in 40:
				var t := i * 0.36
				pts.append(Vector3(cos(t), sin(t), 0) * (0.08 + i * 0.0195) + Vector3(0, 0, 0.22 - i * 0.007))
			lp.tube(pts, 0.09, 0.17, 8, a)
			lp.blob(Vector3(0, 0, 0.25), Vector3.ONE * 0.17, b, 0.0, 9, 6)
		"hourglass":
			lp.cone(Vector3(0, -0.72, 0), 0.52, 0.07, 0.74, 9, a)
			lp.cone(Vector3(0, -0.02, 0), 0.07, 0.52, 0.74, 9, b)
			for y: float in [-0.84, 0.72]:
				lp.cone(Vector3(0, y, 0), 0.64, 0.64, 0.13, 9, "a86a3c")
		"star":
			extrude(lp, _star(5, 0.92, 0.42), 0.30, a, b)
		"flake":  # bông tuyết sáu cánh
			for i in 6:
				var t := TAU * i / 6.0
				var d := Vector3(cos(t), sin(t), 0)
				lp.tube([Vector3.ZERO, d * 0.88], 0.10, 0.07, 6, a)
				lp.blob(d * 0.88, Vector3.ONE * 0.12, b, 0.0, 7, 5)
				for s: float in [-1.0, 1.0]:
					lp.tube([d * 0.48, d * 0.48 + d.rotated(Vector3.BACK, s * 0.95) * 0.34], 0.07, 0.04, 5, b)
			lp.blob(Vector3.ZERO, Vector3.ONE * 0.20, b, 0.0, 9, 6)
		"cube":  # khối băng lồng khối băng
			lp.box(Vector3.ZERO, Vector3.ONE * 0.86, a)
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					for z: float in [-1.0, 1.0]:
						lp.box(Vector3(x, y, z) * 0.44, Vector3.ONE * 0.26, b)
		"shard":  # tinh thể nhọn hai đầu
			for s: Array in [[Vector3.ZERO, 0.30, 0.92, a], [Vector3(0.36, -0.28, 0.06), 0.17, 0.52, b], [Vector3(-0.34, -0.36, 0.10), 0.15, 0.44, b]]:
				lp.cone(s[0] - Vector3.UP * s[2] * 0.45, s[1], s[1], s[2] * 0.9, 6, s[3])
				lp.cone(s[0] + Vector3.UP * s[2] * 0.45, s[1], 0.0, s[2] * 0.55, 6, s[3])
				lp.cone(s[0] - Vector3.UP * s[2], 0.0, s[1], s[2] * 0.55, 6, s[3])
		"rainbow":  # ba vòng cung cực quang
			for k in 3:
				var pts: Array = []
				for i in 15:
					var t := PI * i / 14.0
					pts.append(Vector3(cos(t) * (0.90 - k * 0.25), sin(t) * (0.90 - k * 0.25) - 0.42, 0))
				lp.tube(pts, 0.12, 0.12, 8, [a, "6fd0ff", b][k])
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(s * 0.65, -0.48, 0), Vector3(0.36, 0.20, 0.24), "ffffff", 0.08, 8, 5)
		"lotus":  # nụ sen nở
			for r in 2:
				for i in 6:
					var t := TAU * (i + r * 0.5) / 6.0
					var d := Vector3(cos(t), 0, sin(t))
					var tilt := 0.62 if r == 0 else 0.30
					lp.blob(d * tilt + Vector3(0, -0.10 + r * 0.16, 0), Vector3(0.24, 0.42 + r * 0.10, 0.24), a if r == 0 else Color(a).lightened(0.35).to_html(false), 0.0, 7, 6)
			lp.blob(Vector3(0, 0.20, 0), Vector3(0.24, 0.24, 0.24), b, 0.0, 9, 6)
			lp.cone(Vector3(0, -0.72, 0), 0.10, 0.38, 0.30, 8, "6fb86a")
		"clam":  # vỏ sò xoè tia
			for i in 9:
				var t := PI * (0.10 + 0.80 * i / 8.0)
				lp.tube([Vector3(0, -0.62, 0), Vector3(cos(t) * 0.52, -0.62 + sin(t) * 0.80, 0.16), Vector3(cos(t) * 0.86, -0.62 + sin(t) * 1.34, 0.02)], 0.08, 0.17, 6, a if i % 2 == 0 else b)
			lp.blob(Vector3(0, -0.66, 0), Vector3(0.30, 0.15, 0.17), b, 0.0, 8, 5)
		"wing":  # đôi cánh
			for s: float in [-1.0, 1.0]:
				for i in 4:
					var tip := Vector3(s * (0.95 - i * 0.12), 0.70 - i * 0.36, 0.0)
					lp.tube([Vector3(s * 0.10, -0.28 - i * 0.05, 0), Vector3(s * 0.52, 0.12 - i * 0.18, 0.10), tip], 0.16, 0.02, 6, a if i % 2 == 0 else b)
			lp.blob(Vector3(0, -0.30, 0.02), Vector3(0.20, 0.32, 0.20), b, 0.0, 9, 6)
		"bell":  # quả chuông có tua
			lp.cone(Vector3(0, -0.20, 0), 0.72, 0.50, 0.40, 12, a)
			lp.cone(Vector3(0, 0.20, 0), 0.50, 0.12, 0.42, 12, a)
			lp.blob(Vector3(0, 0.68, 0), Vector3.ONE * 0.15, b, 0.0, 8, 5)
			for i in 6:
				var t := TAU * i / 6.0
				var d := Vector3(cos(t), 0, sin(t)) * 0.52
				lp.tube([d - Vector3.UP * 0.18, d * 0.9 - Vector3.UP * 0.62], 0.05, 0.03, 5, b)
				lp.blob(d * 0.9 - Vector3.UP * 0.68, Vector3.ONE * 0.10, b, 0.0, 7, 5)
		"ring":
			var pts: Array = []
			for i in 25:
				var t := TAU * i / 24.0
				pts.append(Vector3(cos(t), sin(t), 0) * 0.64)
			lp.tube(pts, 0.23, 0.23, 9, a)
			for i in 6:
				var t := TAU * i / 6.0
				lp.blob(Vector3(cos(t), sin(t), 0) * 0.64 + Vector3(0, 0, 0.0), Vector3(0.12, 0.12, 0.29), b, 0.0, 8, 5)
		"bolt":  # tia sét
			extrude(lp, PackedVector2Array([Vector2(0.28, 0.95), Vector2(-0.48, 0.02), Vector2(-0.06, 0.02), Vector2(-0.30, -0.95), Vector2(0.50, 0.20), Vector2(0.08, 0.20)]), 0.26, a, b)
		"tomb":  # bia mộ nhỏ phủ rêu
			var out := PackedVector2Array([Vector2(-0.50, -0.70), Vector2(0.50, -0.70), Vector2(0.50, 0.32)])
			for i in 7:
				var t := PI * (i + 1) / 8.0
				out.append(Vector2(cos(t) * 0.50, 0.32 + sin(t) * 0.50))
			out.append(Vector2(-0.50, 0.32))
			extrude(lp, out, 0.24, a, Color(a).darkened(0.25).to_html(false))
			lp.box(Vector3(0, 0.22, 0.26), Vector3(0.12, 0.58, 0.08), b)
			lp.box(Vector3(0, 0.30, 0.26), Vector3(0.40, 0.12, 0.08), b)
			lp.blob(Vector3(0, -0.76, 0), Vector3(0.74, 0.17, 0.44), b, 0.12, 9, 5)
		"knot":  # nút thắt
			var pts: Array = []
			for i in 61:
				var t := TAU * i / 60.0
				pts.append(Vector3(sin(t) + 2.0 * sin(2.0 * t), cos(t) - 2.0 * cos(2.0 * t), -sin(3.0 * t)) * 0.27)
			lp.tube(pts, 0.14, 0.14, 7, a)
			for i in 3:
				lp.blob(pts[i * 20 + 6], Vector3(0.18, 0.12, 0.18), b, 0.1, 7, 4)
		"bone":
			lp.tube([Vector3(-0.48, -0.48, 0), Vector3(0.48, 0.48, 0)], 0.15, 0.15, 8, a)
			for s: float in [-1.0, 1.0]:
				for d: Vector2 in [Vector2(0.72, 0.42), Vector2(0.42, 0.72)]:
					lp.blob(Vector3(d.x, d.y, 0) * s, Vector3.ONE * 0.25, a, 0.0, 9, 6)
			lp.blob(Vector3.ZERO, Vector3(0.24, 0.24, 0.24), b, 0.0, 9, 6)
		"ember":  # cục than nứt lộ lõi lửa
			lp.blob(Vector3.ZERO, Vector3.ONE * 0.56, b, 0.0, 12, 8)
			for i in 26:
				var y := 1.0 - 2.0 * (i + 0.5) / 26.0
				var t := i * 2.39996
				lp.blob(Vector3(cos(t) * sqrt(1.0 - y * y), y, sin(t) * sqrt(1.0 - y * y)) * 0.56, Vector3.ONE * 0.185, a, 0.18, 6, 4)
		"flame":  # ngọn lửa ba lưỡi
			for i in 3:
				var t := TAU * i / 3.0 + 0.5
				var d := Vector3(cos(t), 0, sin(t))
				lp.tube([d * 0.22 - Vector3.UP * 0.62, d * 0.44 - Vector3.UP * 0.20, d * 0.30 + Vector3.UP * 0.22, d * 0.42 + Vector3.UP * 0.60], 0.30, 0.01, 8, a)
			lp.tube([Vector3(0, -0.60, 0), Vector3(0.06, 0.0, 0), Vector3(-0.08, 0.45, 0), Vector3(0.05, 0.95, 0)], 0.36, 0.01, 8, b)
			lp.blob(Vector3(0, -0.56, 0), Vector3(0.48, 0.32, 0.48), a, 0.0, 10, 6)
		"geode":  # hốc đá bổ đôi, trong đầy tinh thể
			for i in 14:
				var t := TAU * i / 14.0
				lp.blob(Vector3(cos(t) * 0.66, sin(t) * 0.60, -0.06), Vector3(0.23, 0.23, 0.32), a, 0.15, 7, 5)
			lp.blob(Vector3(0, 0, -0.22), Vector3(0.70, 0.64, 0.28), a, 0.08, 10, 6)
			for i in 11:
				var t := i * 2.4
				var d := Vector3(cos(t), sin(t), 0) * 0.13 * sqrt(i)
				lp.tube([d - Vector3(0, 0, 0.05), d * 0.85 + Vector3(0, 0, 0.42 - 0.018 * i)], 0.13, 0.0, 6, b if i % 2 else Color(b).lightened(0.4).to_html(false))
		"eye":  # mắt rồng
			lp.blob(Vector3.ZERO, Vector3(0.72, 0.72, 0.72), a, 0.0, 16, 10)
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(0, 0, s * 0.62), Vector3(0.12, 0.52, 0.16), b, 0.0, 10, 7)
			for s: float in [-1.0, 1.0]:
				lp.tube([Vector3(-0.80, s * 0.12, 0), Vector3(-0.45, s * 0.72, 0), Vector3(0.45, s * 0.72, 0), Vector3(0.80, s * 0.12, 0)], 0.10, 0.10, 6, "a8261c")
		"morula":  # cụm tế bào đang chia
			for i in 14:
				var y := 1.0 - 2.0 * (i + 0.5) / 14.0
				var t := i * 2.39996
				lp.blob(Vector3(cos(t) * sqrt(1.0 - y * y), y, sin(t) * sqrt(1.0 - y * y)) * 0.48, Vector3.ONE * 0.31, a if i % 3 else b, 0.0, 9, 6)
		"spring":  # lò xo dựng đứng
			var pts: Array = []
			for i in 49:
				var t := TAU * i / 12.0
				pts.append(Vector3(cos(t) * 0.46, -0.74 + i * 0.031, sin(t) * 0.46))
			lp.tube(pts, 0.095, 0.095, 6, a)
			lp.blob(Vector3.ZERO, Vector3(0.20, 0.50, 0.20), b, 0.0, 9, 6)
		"void":  # hố đen có hai vành
			lp.blob(Vector3.ZERO, Vector3.ONE * 0.44, a, 0.0, 14, 9)
			for k in 2:
				var turn := Basis(Vector3(1, 0, 0.4).normalized(), 1.1 if k else -0.55)
				var pts: Array = []
				for i in 33:
					var t := TAU * i / 32.0
					pts.append(turn * (Vector3(cos(t), sin(t), 0) * (0.90 - k * 0.18)))
				lp.tube(pts, 0.055, 0.055, 5, b if k == 0 else "ffd0ff")
			for i in 5:
				var t := TAU * i / 5.0
				lp.blob(Vector3(cos(t) * 0.62, sin(t * 2.0) * 0.4, sin(t) * 0.62), Vector3.ONE * 0.07, "ffffff", 0.0, 6, 4)
		_:
			return false
	return true


static func _star(points: int, far: float, near: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points * 2:
		var t := PI * 0.5 + PI * i / points
		out.append(Vector2(cos(t), sin(t)) * (far if i % 2 == 0 else near))
	return out


## Hình phẳng dày `half` mỗi bên, mặt vát cạnh như đá quý.
static func extrude(lp: LowPoly, shape: PackedVector2Array, half: float, face: String, edge: String) -> void:
	var front := Color(face).srgb_to_linear()
	var side := Color(edge).srgb_to_linear()
	if Geometry2D.is_polygon_clockwise(shape):
		shape.reverse()
	var small := PackedVector2Array()
	for p in shape:
		small.append(p * 0.78)
	var ids := Geometry2D.triangulate_polygon(small)
	for s: float in [-1.0, 1.0]:
		for i in range(0, ids.size(), 3):
			var t: Array[Vector3] = []
			for k in 3:
				t.append(Vector3(small[ids[i + k]].x, small[ids[i + k]].y, s * half))
			lp.tri(t[0], t[1], t[2], front, (t[0] + t[1] + t[2]) / 3.0 - Vector3(0, 0, s))
		for i in shape.size():
			var k := (i + 1) % shape.size()
			var out := (shape[k] - shape[i]).orthogonal().normalized()
			var a := Vector3(shape[i].x, shape[i].y, s * half * 0.35)
			var b := Vector3(shape[k].x, shape[k].y, s * half * 0.35)
			var c := Vector3(small[i].x, small[i].y, s * half)
			var d := Vector3(small[k].x, small[k].y, s * half)
			var inside := (a + b) * 0.5 - Vector3(out.x, out.y, s)
			lp.tri(a, b, c, side, inside)
			lp.tri(b, d, c, side, inside)
	for i in shape.size():
		var k := (i + 1) % shape.size()
		var e := shape[k] - shape[i]
		var out := Vector3(e.y, -e.x, 0).normalized()
		var p: Array[Vector3] = [Vector3(shape[i].x, shape[i].y, -half * 0.35), Vector3(shape[k].x, shape[k].y, -half * 0.35), Vector3(shape[i].x, shape[i].y, half * 0.35), Vector3(shape[k].x, shape[k].y, half * 0.35)]
		lp.tri(p[0], p[1], p[2], side, p[0] - out)
		lp.tri(p[1], p[3], p[2], side, p[1] - out)
