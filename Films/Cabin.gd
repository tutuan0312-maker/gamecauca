class_name Cabin
extends Node3D
## Khoang trong con tàu, dùng cho phim kết: thân ống tròn, kính lái lớn phía sau (-Z), bàn điều khiển, bàn thợ có hộp huy hiệu.

const WIDE := 2.75                        ## bán kính thân
const MID := Vector3(0, 1.55, 0)          ## trục thân
const BACK := -2.7                        ## vách có kính lái
const BENCH := Vector3(0, 0.92, 0.85)     ## giữa mặt bàn thợ
const GLASS := Vector2(2.05, 0.98)        ## nửa rộng, nửa cao của kính lái
const CASE := Vector3(0.62, 0.99, 0.95)   ## giữa hộp huy hiệu

var lights: Array[OmniLight3D] = []


func setup(film: Film) -> void:
	_hull(film)
	_desk(film)
	_bench(film)
	lights.append(film.lamp(Vector3(-0.9, 3.4, 1.6), Color("ffd9a6"), 2.6, 7.5, true, self))
	lights.append(film.lamp(Vector3(0.0, 1.5, BACK + 0.7), Color("6fd8ff"), 1.0, 3.6, false, self))
	lights.append(film.lamp(Vector3(1.9, 2.2, 1.8), Color("ff9f6a"), 0.8, 4.0, false, self))


## Chỗ nằm của huy hiệu thứ i trong hộp.
static func slot(i: int) -> Vector3:
	return CASE + Vector3(-0.27 + 0.18 * (i % 4) + (0.09 if i >= 4 else 0.0), 0.045, -0.09 if i < 4 else 0.09)


func _hull(film: Film) -> void:
	var lp := LowPoly.new(301)
	var n := 24
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := MID + Vector3(cos(a), sin(a), 0) * WIDE
		var q := MID + Vector3(cos(b), sin(b), 0) * WIDE
		if p.y < -0.6 and q.y < -0.6:
			continue
		for k in 5:
			var z0 := BACK + k * 1.5
			var hex := "e9e2d2" if (i + k) % 2 == 0 else "ddd4c2"
			if (p.y + q.y) * 0.5 < 0.95:
				hex = "8a5f4a"
			var c := lp.vary(Color(hex).srgb_to_linear())
			var out := (p + q) * 0.5 + ((p + q) * 0.5 - MID) * 3.0 + Vector3(0, 0, z0 + 0.75)
			lp.tri(p + Vector3(0, 0, z0), q + Vector3(0, 0, z0), q + Vector3(0, 0, z0 + 1.5), c, out)
			lp.tri(p + Vector3(0, 0, z0), q + Vector3(0, 0, z0 + 1.5), p + Vector3(0, 0, z0 + 1.5), c, out)
		# Vách trước, khoét ô kính bầu dục.
		var gp := Vector3(cos(a) * GLASS.x, 2.0 + sin(a) * GLASS.y, 0)
		var gq := Vector3(cos(b) * GLASS.x, 2.0 + sin(b) * GLASS.y, 0)
		var w := lp.vary(Color("d8cfbd").srgb_to_linear())
		var behind := Vector3(0, 1.5, BACK - 20.0)
		var at := Vector3(0, 0, BACK)
		lp.tri(p + at, q + at, gq + at, w, behind)
		lp.tri(p + at, gq + at, gp + at, w, behind)
		lp.tube([gp + at, gq + at], 0.075, 0.075, 6, "e8793e")
	# Gân thân tàu.
	for z: float in [-1.2, 0.3, 1.8, 3.3]:
		var ring: Array = []
		for i in 25:
			var a := TAU * i / 24.0
			ring.append(MID + Vector3(cos(a), sin(a), 0) * (WIDE - 0.02) + Vector3(0, 0, z))
		lp.tube(ring, 0.07, 0.07, 6, "e8793e")
	for i in 9:
		lp.box(Vector3(0, -0.05, BACK + 0.4 + i * 0.8), Vector3(5.2, 0.1, 0.77), "6b5a66")
	for x: float in [-0.7, 0.0, 0.7]:
		lp.tube([Vector3(x, 1.0, BACK), Vector3(x, 3.0, BACK)] if x == 0.0 else [Vector3(x * 1.2, 1.12, BACK), Vector3(x * 1.2, 2.88, BACK)], 0.035, 0.035, 5, "e8793e")
	film.mesh(lp, Vector3.ZERO, 0.0, self)


func _desk(film: Film) -> void:
	var lp := LowPoly.new(302)
	lp.box(Vector3(0, 0.42, BACK + 0.42), Vector3(4.0, 0.84, 0.75), "4a4d5e")
	lp.box(Vector3(0, 0.88, BACK + 0.45), Vector3(4.1, 0.08, 0.85), "6a6f86")
	lp.glow = 0.9
	for i in 14:
		var tone: String = ["6fd8ff", "ffcf5a", "ff7a5a", "9ff5d8"][i % 4]
		lp.box(Vector3(-1.75 + i * 0.27, 0.94, BACK + 0.62 - 0.16 * (i % 2)), Vector3(0.10, 0.04, 0.07), tone)
	for x: float in [-1.35, 1.35]:
		lp.box(Vector3(x, 1.12, BACK + 0.22), Vector3(0.62, 0.34, 0.04), "2f7f9a")
	lp.glow = 0.0
	for x: float in [-1.35, 1.35]:
		lp.box(Vector3(x, 1.12, BACK + 0.19), Vector3(0.72, 0.44, 0.05), "2c2f3c")
	# Hai cần lái và bể cá nhỏ.
	for x: float in [-0.35, 0.35]:
		lp.tube([Vector3(x, 0.92, BACK + 0.65), Vector3(x * 1.1, 1.18, BACK + 0.78)], 0.025, 0.02, 5, "3a3142")
		lp.blob(Vector3(x * 1.1, 1.20, BACK + 0.79), Vector3.ONE * 0.05, "e8793e", 0.0, 7, 5)
	# Ống và hộp đồ hai bên.
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 2.35, 2.75, BACK), Vector3(s * 2.35, 2.75, 4.2)], 0.06, 0.06, 6, "7a8296")
		lp.box(Vector3(s * 2.15, 0.45, 0.2), Vector3(0.6, 0.9, 1.2), "a8683a")
		lp.box(Vector3(s * 2.15, 0.93, 0.2), Vector3(0.66, 0.07, 1.26), "c8854a")
	film.mesh(lp, Vector3.ZERO, 0.0, self)


func _bench(film: Film) -> void:
	var lp := LowPoly.new(303)
	lp.box(BENCH + Vector3(0, -0.04, 0), Vector3(2.1, 0.08, 0.78), "9a6a44")
	for x: float in [-0.95, 0.95]:
		lp.box(BENCH + Vector3(x, -0.50, 0), Vector3(0.09, 0.84, 0.6), "7a5238")
	lp.box(BENCH + Vector3(-0.42, 0.01, 0.02), Vector3(0.78, 0.02, 0.66), "3a4f7a")
	lp.cone(BENCH + Vector3(-0.42, 0.02, 0.0), 0.22, 0.18, 0.05, 12, "5a4030")
	# Hộp da mở nắp, bảy ổ nhung.
	lp.box(CASE + Vector3(0, -0.02, 0), Vector3(0.84, 0.10, 0.44), "7a4d32")
	lp.box(CASE + Vector3(0, 0.02, 0), Vector3(0.76, 0.04, 0.38), "5a2438")
	lp.box(CASE + Vector3(0, 0.18, -0.25), Vector3(0.84, 0.36, 0.05), "7a4d32")
	lp.box(CASE + Vector3(0, 0.18, -0.22), Vector3(0.74, 0.28, 0.02), "5a2438")
	film.mesh(lp, Vector3.ZERO, 0.0, self)
