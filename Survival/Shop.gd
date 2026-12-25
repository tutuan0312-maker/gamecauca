class_name Shop
extends Node3D
## Cửa hàng ở Verdant, gần chỗ xuất phát: nhà nhỏ có quầy, robot bán hàng và viên gemi xoay trên mái.
## Mặt quầy quay về -Z. Bảng mua bán là UI/ShopPanel.gd, mở bằng F.

const REACH := 6.0   ## đứng gần quầy thế này thì mua bán được
const CLEAR := 7.0   ## quanh cửa hàng không mọc cây cỏ

var stash := Stash.new()  ## rương đồ đứng cạnh nhà
var _keeper: MeshInstance3D
var _sign: MeshInstance3D


## Chỗ khô, phẳng nhất quanh điểm xuất phát.
static func find_place(planet: Planet) -> Vector3:
	var home := planet.spawn_dir
	var shape := planet.shape
	var side := home.cross(Vector3.RIGHT if absf(home.x) < 0.9 else Vector3.UP).normalized()
	var best := home
	var best_score := INF
	for ring in 6:
		for i in 28:
			var d := home.rotated(side.rotated(home, i * TAU / 28.0), (14.0 + ring * 3.0) / planet.radius).normalized()
			var low := INF
			var high := -INF
			var wet := shape.liquid_depth(d) > 0.0
			var across := d.cross(home).normalized()
			for k in 12:
				var e := d.rotated(across.rotated(d, k * TAU / 12.0), (3.5 if k % 2 else 6.0) / planet.radius).normalized()
				var h := shape.height(e)
				low = minf(low, h)
				high = maxf(high, h)
				wet = wet or shape.liquid_depth(e) > 0.0
			if wet or (not shape.river.is_empty() and shape.river_nearest(d).x < 9.0):
				continue
			var score := high - low + ring * 0.15
			if score < best_score:
				best_score = score
				best = d
	return best


func build(planet: Planet) -> void:
	var d := planet.shop_dir
	var shape := planet.shape
	var to := (planet.spawn_dir - d * planet.spawn_dir.dot(d)).normalized()
	basis = Basis(to.cross(d), d, -to)
	var front := (d + to * 2.6 / planet.radius).normalized()
	position = d * (planet.radius + maxf(shape.height(d), shape.height(front)) + 0.05)

	var lp := LowPoly.new(41)
	lp.grad = 0.15
	lp.box(Vector3(0, -1.2, 0.5), Vector3(7.6, 2.6, 6.0), "8d8378")
	lp.box(Vector3(0, 1.75, 1.6), Vector3(6.4, 3.4, 3.2), "efe2c8")
	for x: float in [-3.2, 3.2]:
		lp.box(Vector3(x, 1.75, 0.05), Vector3(0.28, 3.5, 0.28), "7a5236")
		lp.box(Vector3(x, 1.4, -2.3), Vector3(0.16, 2.8, 0.16), "7a5236")
	# Mái hai dốc.
	var ridge := 5.1
	for s: float in [-1.0, 1.0]:
		var a := Vector3(-3.7, 3.3, 1.6 + s * 2.1)
		var b := Vector3(3.7, 3.3, 1.6 + s * 2.1)
		var c := Vector3(3.7, ridge, 1.6)
		var e := Vector3(-3.7, ridge, 1.6)
		var red := Color("c9573f").srgb_to_linear()
		var mid := Vector3(0, 3.6, 1.6)
		lp.tri(a, b, c, red, mid)
		lp.tri(a, c, e, red, mid)
	for x: float in [-3.7, 3.7]:
		lp.tri(Vector3(x, 3.3, -0.5), Vector3(x, 3.3, 3.7), Vector3(x, ridge, 1.6), Color("e0cfae").srgb_to_linear(), Vector3(0, 3.6, 1.6))
	lp.box(Vector3(0, 3.27, 1.6), Vector3(7.4, 0.08, 4.2), "7a5236")
	# Quầy, đồ bày trên quầy, thùng hàng.
	lp.box(Vector3(0, 0.6, -1.3), Vector3(5.2, 1.1, 0.8), "9a6a43")
	lp.box(Vector3(0, 1.2, -1.35), Vector3(5.6, 0.12, 1.1), "c08a58")
	for i in 3:
		lp.blob(Vector3(-2.2 + i * 0.42, 1.44, -1.4), Vector3(0.15, 0.18, 0.15), "ff5a5f", 0.0, 8, 5)
		lp.blob(Vector3(1.4 + i * 0.42, 1.44, -1.4), Vector3(0.15, 0.18, 0.15), "5cc8ff", 0.0, 8, 5)
		lp.cone(Vector3(-2.2 + i * 0.42, 1.60, -1.4), 0.06, 0.05, 0.14, 6, "e8dcc0")
		lp.cone(Vector3(1.4 + i * 0.42, 1.60, -1.4), 0.06, 0.05, 0.14, 6, "e8dcc0")
	lp.box(Vector3(3.9, 0.45, -0.6), Vector3(0.9, 0.9, 0.9), "a87a4c")
	lp.box(Vector3(4.0, 0.35, -1.7), Vector3(0.7, 0.7, 0.7), "8f653e")
	lp.box(Vector3(3.9, 1.2, -0.6), Vector3(0.6, 0.6, 0.6), "b98a58")
	# Mái hiên sọc.
	for i in 8:
		var x := -3.2 + i * 0.8
		var tone := Color("e8604a" if i % 2 else "f6efe0").srgb_to_linear()
		var q: Array[Vector3] = [Vector3(x, 3.2, -0.05), Vector3(x + 0.8, 3.2, -0.05), Vector3(x + 0.8, 2.75, -2.5), Vector3(x, 2.75, -2.5)]
		for under: float in [-9.0, 9.0]:
			lp.tri(q[0], q[1], q[2], tone, Vector3(0, under, -1))
			lp.tri(q[0], q[2], q[3], tone, Vector3(0, under, -1))
	lp.glow = 0.55
	lp.box(Vector3(0, 2.0, -0.02), Vector3(4.4, 1.3, 0.06), "ffcf8a")
	lp.glow = 0.8
	for x: float in [-3.2, 3.2]:
		lp.blob(Vector3(x, 2.5, -2.55), Vector3(0.16, 0.20, 0.16), "ffd98a", 0.0, 7, 5)
	lp.glow = 0.0
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var house := MeshInstance3D.new()
	house.mesh = lp.mesh(mat)
	add_child(house)
	var body := StaticBody3D.new()
	body.set_meta("step", "wood")
	body.collision_layer = 3
	var solid := ConcavePolygonShape3D.new()
	solid.set_faces(lp.verts)
	solid.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = solid
	body.add_child(col)
	add_child(body)

	var robot := LowPoly.new(5)
	robot.blob(Vector3.ZERO, Vector3(0.42, 0.40, 0.38), "f3efe6", 0.0, 12, 8)
	robot.blob(Vector3(0, 0.03, -0.14), Vector3(0.32, 0.25, 0.27), "26394a", 0.0, 12, 8)
	robot.cone(Vector3(0, 0.38, 0), 0.03, 0.02, 0.24, 5, "8a8f98")
	robot.box(Vector3(0, -0.42, 0), Vector3(0.34, 0.10, 0.30), "e8793e")
	robot.glow = 0.8
	robot.blob(Vector3(0, 0.66, 0), Vector3.ONE * 0.07, "ff9a4a", 0.0, 7, 5)
	for s: float in [-1.0, 1.0]:
		robot.blob(Vector3(s * 0.12, 0.06, -0.38), Vector3(0.05, 0.08, 0.04), "7fe8ff", 0.0, 7, 5)
	_keeper = MeshInstance3D.new()
	_keeper.mesh = robot.mesh(mat)
	add_child(_keeper)

	var gem := LowPoly.new(3)
	gem.glow = 0.35
	# Giống logo gemi (UI/Icons.gd): mặt bàn, vành, đáy nhọn và vành đai vàng nghiêng.
	gem.cone(Vector3(0, 0.02, 0), 0.62, 0.38, 0.30, 8, "7df2cd")
	gem.cone(Vector3(0, 0.32, 0), 0.38, 0.0, 0.02, 8, "e6fff4")
	gem.cone(Vector3(0, -0.88, 0), 0.0, 0.62, 0.90, 8, "22b795")
	var belt: Array = []
	for i in 25:
		var a := i * TAU / 24.0
		belt.append(Vector3(cos(a) * 0.95, sin(a + 0.5) * 0.26 - 0.18, sin(a) * 0.95))
	gem.tube(belt, 0.055, 0.055, 5, "ffc84a")
	_sign = MeshInstance3D.new()
	_sign.mesh = gem.mesh(mat)
	add_child(_sign)

	add_child(stash)
	stash.build(planet, self)
	var text := Label3D.new()
	text.text = "CỬA HÀNG"
	text.font_size = 96
	text.pixel_size = 0.006
	text.outline_size = 20
	text.modulate = Color("fff3d6")
	text.outline_modulate = Color("5a3020")
	text.position = Vector3(0, 3.55, -0.7)
	text.rotation.y = PI
	add_child(text)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.3, -2.4)
	lamp.light_color = Color("ffcf8a")
	lamp.light_energy = 1.5
	lamp.omni_range = 9.0
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 90.0
	add_child(lamp)


func in_reach(pos: Vector3) -> bool:
	return is_inside_tree() and pos.distance_to(global_transform * Vector3(0, 0.2, -3.0)) < REACH


func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	_keeper.position = Vector3(0, 1.85 + sin(t * 2.0) * 0.06, -1.25)
	_keeper.rotation = Vector3(0, sin(t * 0.7) * 0.4, sin(t * 1.3) * 0.05)
	_sign.position = Vector3(0, 6.4 + sin(t * 1.4) * 0.12, 1.6)
	_sign.rotation.y = t * 1.2
