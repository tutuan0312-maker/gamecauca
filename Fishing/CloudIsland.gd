class_name CloudIsland
extends Node3D
## Đảo nhỏ nổi trên biển mây, có cầu gỗ để ngồi câu và tủ đồ để thay trang phục. Cầu quay về -Z.

const JUMPERS := 4
const CLOSET := Vector3(0, 0.2, 3.1)  ## đứng gần đây thì mở được tủ đồ

var planet: Planet

var _rng := RandomNumberGenerator.new()
var _fish: Array[Dictionary] = []


func build(p_planet: Planet, p_seed: int) -> void:
	planet = p_planet
	_rng.seed = p_seed
	var lp := LowPoly.new(p_seed)
	_rock(lp)
	_pier(lp)
	lp.cone(Vector3(-2.6, 0.2, 2.6), 0.30, 0.18, 2.2, 6, "80593a")
	lp.blob(Vector3(-2.6, 3.1, 2.6), Vector3(1.6, 1.35, 1.6), "f2b6c6", 0.13, 8, 5)
	lp.blob(Vector3(-1.8, 2.6, 3.1), Vector3(1.0, 0.85, 1.0), "e99bb2")
	lp.blob(Vector3(4.6, 0.3, 0.6), Vector3(1.0, 0.7, 0.8), "918a80", 0.2, 6, 4)
	_closet(lp)

	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var body := StaticBody3D.new()
	body.set_meta("step", "island")
	add_child(body)
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	body.add_child(mi)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(lp.verts)
	shape.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	_lantern(Vector3(-1.25, 1.55, -8.0))
	_lantern(Vector3(1.25, 1.55, -8.0))
	_lantern(Vector3(-1.75, 2.35, 3.55))
	_lantern(Vector3(1.75, 2.35, 3.55))
	var text := Label3D.new()
	text.text = "TỦ ĐỒ"
	text.font_size = 96
	text.pixel_size = 0.0055
	text.outline_size = 20
	text.modulate = Color("fff3d6")
	text.outline_modulate = Color("4a2a5a")
	text.position = Vector3(0, 3.35, 3.6)
	text.rotation.y = PI
	add_child(text)

	var kinds := FishCatalog.fish_of(planet.planet_id)
	for i in JUMPERS:
		var kind: Dictionary = kinds[i % kinds.size()]
		var node := FishModel.create(kind)
		node.scale = Vector3.ONE * lerpf(1.0, 2.0, kind.size.x / 60.0)
		node.visible = false
		add_child(node)
		_fish.append({node = node, night = kind.night, wait = _rng.randf_range(0.5, 6.0), t = -1.0, from = Vector3.ZERO, to = Vector3.ZERO})


## Cá nhảy khỏi mặt mây quanh cầu.
func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(global_position) > 160.0:
		return
	var night := planet.is_night(global_position)
	for f in _fish:
		var node: MeshInstance3D = f.node
		if f.t < 0.0:
			f.wait -= delta
			if f.wait <= 0.0 and (night or not f.night):
				var a := _rng.randf_range(-1.25, 1.25)
				var from := Vector3(sin(a), 0, -cos(a)) * _rng.randf_range(16.0, 28.0)
				f.from = from
				f.to = from + Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized() * 6.0
				f.t = 0.0
				Sound.at("splash", to_global(from), -6.0)
			continue
		f.t += delta / 1.5
		if f.t >= 1.0:
			f.t = -1.0
			f.wait = _rng.randf_range(2.0, 8.0)
			node.visible = false
			continue
		var p := _arc(f, f.t)
		node.visible = true
		node.position = p
		node.basis = Basis.looking_at(_arc(f, f.t + 0.02) - p, Vector3.UP).scaled(node.scale)


func _arc(f: Dictionary, t: float) -> Vector3:
	var p: Vector3 = f.from.lerp(f.to, t)
	# Mặt mây cong theo hành tinh nên tính theo bán kính thật.
	var world := (transform * p).normalized() * (planet.clouds.surface_radius - 1.5 + sin(t * PI) * 5.0)
	return transform.affine_inverse() * world


func _rock(lp: LowPoly) -> void:
	var rings := [[6.6, 0.0], [7.0, -0.7], [4.8, -3.6], [2.0, -6.4]]
	var pts: Array = []
	for r: Array in rings:
		var row: Array[Vector3] = []
		for i in 12:
			var a := TAU * i / 12.0
			var k: float = r[0] * lp.rng.randf_range(0.92, 1.08)
			row.append(Vector3(cos(a) * k, r[1] + (0.0 if r[1] == 0.0 else lp.rng.randf_range(-0.3, 0.3)), sin(a) * k))
		pts.append(row)
	var core := Vector3(0, -2, 0)
	var grass := Color("86c257").srgb_to_linear()
	var rock := Color("8d8579").srgb_to_linear()
	for i in 12:
		var k := (i + 1) % 12
		lp.tri(pts[0][i], pts[0][k], Vector3(0, 0.25, 0), lp.vary(grass), core)
		for r in 3:
			var c := grass * 0.8 if r == 0 else rock
			lp.tri(pts[r][i], pts[r][k], pts[r + 1][i], lp.vary(c), core)
			lp.tri(pts[r][k], pts[r + 1][k], pts[r + 1][i], lp.vary(c), core)
		lp.tri(pts[3][i], pts[3][k], Vector3(0, -8.0, 0), lp.vary(rock), core)


func _pier(lp: LowPoly) -> void:
	for i in 11:
		lp.box(Vector3(0, 0.20, -5.0 - i * 0.74), Vector3(2.7 + lp.rng.randf_range(-0.12, 0.12), 0.14, 0.68), "b58556")
	# Ván dốc để bước thẳng từ cỏ lên cầu, không vấp.
	var wood := Color("a3754b").srgb_to_linear()
	var foot: Array[Vector3] = [Vector3(-1.35, 0.03, -3.5), Vector3(1.35, 0.03, -3.5), Vector3(1.35, 0.28, -4.72), Vector3(-1.35, 0.28, -4.72)]
	lp.tri(foot[0], foot[1], foot[2], wood, Vector3(0, -3, -4))
	lp.tri(foot[0], foot[2], foot[3], wood, Vector3(0, -3, -4))
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(s * 0.9, 0.03, -8.7), Vector3(0.2, 0.2, 8.0), "80593a")
		for z: float in [-8.0, -12.4]:
			lp.box(Vector3(s * 1.25, -1.2, z), Vector3(0.22, 3.6, 0.22), "80593a")
		lp.box(Vector3(s * 1.25, 1.0, -8.0), Vector3(0.14, 1.0, 0.14), "80593a")


## Tủ đồ: gian gỗ nhỏ có rèm, gương đứng, mũ trên kệ và giá treo áo.
func _closet(lp: LowPoly) -> void:
	lp.box(Vector3(0, 0.25, 4.65), Vector3(3.9, 0.24, 2.1), "9a6a43")
	lp.box(Vector3(0, 1.65, 5.55), Vector3(3.6, 2.7, 0.14), "e6d3ee")
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(s * 1.76, 1.65, 4.85), Vector3(0.14, 2.7, 1.5), "7a5236")
		lp.box(Vector3(s * 1.76, 1.55, 3.75), Vector3(0.16, 2.7, 0.16), "7a5236")
		for i in 3:
			lp.box(Vector3(s * (1.55 - i * 0.21), 1.60, 3.98 + 0.07 * (i % 2)), Vector3(0.20, 2.4, 0.09), "8a4fa8" if i % 2 else "a565c4")
		lp.box(Vector3(s * 1.12, 1.35, 5.35), Vector3(0.9, 0.07, 0.36), "9a6a43")
		lp.box(Vector3(s * 1.12, 2.10, 5.35), Vector3(0.9, 0.07, 0.36), "9a6a43")
	# Mũ bày trên kệ.
	for hat: Array in [[-1.12, 1.39, "352d3d", "7a4d32"], [1.12, 1.39, "e8c675", "c0453a"], [-1.12, 2.14, "3f8f8a", "f4f1e8"], [1.12, 2.14, "d42c38", "ffffff"]]:
		lp.cone(Vector3(hat[0], hat[1], 5.33), 0.27, 0.25, 0.03, 10, hat[2])
		lp.cone(Vector3(hat[0], hat[1] + 0.03, 5.33), 0.165, 0.155, 0.06, 10, hat[3])
		lp.cone(Vector3(hat[0], hat[1] + 0.09, 5.33), 0.155, 0.11, 0.13, 10, hat[2])
	# Gương.
	lp.box(Vector3(0, 1.45, 5.42), Vector3(1.10, 2.10, 0.10), "ffcf5a")
	lp.glow = 0.35
	lp.box(Vector3(0, 1.45, 5.36), Vector3(0.94, 1.94, 0.06), "bfe6f5")
	lp.glow = 0.0
	for i in 6:
		var x := -2.1 + i * 0.7
		var tone := Color("8a4fa8" if i % 2 else "f6efe0").srgb_to_linear()
		var q: Array[Vector3] = [Vector3(x, 3.45, 5.7), Vector3(x + 0.7, 3.45, 5.7), Vector3(x + 0.7, 2.90, 3.3), Vector3(x, 2.90, 3.3)]
		for under: float in [-9.0, 9.0]:
			lp.tri(q[0], q[1], q[2], tone, Vector3(0, under, 4.5))
			lp.tri(q[0], q[2], q[3], tone, Vector3(0, under, 4.5))
	# Giá treo áo.
	for x: float in [2.35, 4.05]:
		lp.tube([Vector3(x, 0.1, 3.7), Vector3(x, 1.75, 3.7)], 0.05, 0.05, 6, "7a5236")
	lp.tube([Vector3(2.25, 1.72, 3.7), Vector3(4.15, 1.72, 3.7)], 0.04, 0.04, 6, "7a5236")
	var shirts := ["f3efe6", "3f6fb0", "f3b3c8", "6f8f4e"]
	for i in shirts.size():
		var x := 2.62 + i * 0.38
		lp.box(Vector3(x, 1.22, 3.7), Vector3(0.13, 0.72, 0.52), shirts[i])
		lp.box(Vector3(x, 1.42, 3.7), Vector3(0.11, 0.24, 0.92), shirts[i])


func by_closet(pos: Vector3) -> bool:
	return pos.distance_to(global_transform * CLOSET) < 2.4


func _lantern(at: Vector3) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("tint", Color("ffd489"))
	mat.set_shader_parameter("glow_color", Color("ffb45e"))
	mat.set_shader_parameter("glow_energy", 1.6)
	var ball := SphereMesh.new()
	ball.radius = 0.2
	ball.height = 0.4
	ball.radial_segments = 8
	ball.rings = 4
	ball.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = ball
	mi.position = at
	add_child(mi)
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, 0.3, 0)
	light.light_color = Color("ffbe73")
	light.light_energy = 0.9
	light.omni_range = 9.0
	light.distance_fade_enabled = true
	light.distance_fade_begin = 90.0
	add_child(light)
