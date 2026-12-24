class_name OceanLife
extends Node3D
## Hành tinh Nước: ba con rùa cổ đại nổi trên biển và các cụm sen.
## Vị trí nằm trong TerrainShape (turtles, pads, groves), ở đây chỉ dựng hình và va chạm.

const SCALE := 2.18  ## rùa to gấp mấy lần cỡ gốc lúc vẽ
const STEP := 0.95  ## cỡ ô lưới của mai rùa, mét

var _planet: Planet
var _shape: TerrainShape
var _rng := RandomNumberGenerator.new()
var _heads: Array[Node3D] = []


func build(planet: Planet) -> void:
	_planet = planet
	_shape = planet.shape
	_rng.seed = PlanetData.seed_of(planet.data) + 90
	for t in _shape.turtles:
		_turtle(t)
	_lotus()


func _process(_delta: float) -> void:
	# Rùa ngủ: chỉ có cái đầu nhấp nhô theo sóng.
	var t := Time.get_ticks_msec() * 0.001
	for i in _heads.size():
		var beat := t * 0.42 + i * 2.1
		_heads[i].position.y = 1.7 + sin(beat) * 0.6
		_heads[i].rotation = Vector3(sin(beat - 0.7) * 0.07, sin(beat * 0.37) * 0.16, 0)


func _material(near_fade := 0.0, wind := 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("near_fade", near_fade)
	mat.set_shader_parameter("wind", wind)
	return mat


func _show(lp: LowPoly, mat: Material, at: Transform3D, solid: bool, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	mi.transform = at
	parent.add_child(mi)
	if solid:
		var body := StaticBody3D.new()
		body.set_meta("step", "stone")
		body.collision_layer = 3
		var col := CollisionShape3D.new()
		var s := ConcavePolygonShape3D.new()
		s.set_faces(lp.verts)
		s.backface_collision = true
		col.shape = s
		body.add_child(col)
		mi.add_child(body)
	return mi


# ---------------------------------------------------------------- rùa

func _turtle(t: Dictionary) -> void:
	var radius := _planet.radius
	var shell := LowPoly.new(_rng.randi())
	shell.keep_alpha = true
	var nx := int(TerrainShape.SHELL.x * 1.09 / STEP)
	var nz := int(TerrainShape.SHELL.y * 1.09 / STEP)
	var pts := {}
	for j in range(-nz, nz + 1):
		for i in range(-nx, nx + 1):
			var at := Vector2(i, j) * STEP
			if (at / TerrainShape.SHELL).length() < 1.09:
				var d: Vector3 = (t.dir + (t.side * at.x + t.ahead * at.y) / radius).normalized()
				pts[Vector2i(i, j)] = d * (radius + _shape.raw_height(d))
	for key: Vector2i in pts:
		var a: Variant = pts.get(key)
		var b: Variant = pts.get(key + Vector2i(1, 0))
		var c: Variant = pts.get(key + Vector2i(0, 1))
		var d: Variant = pts.get(key + Vector2i(1, 1))
		if b == null or c == null or d == null:
			continue
		if (key.x + key.y) % 2 == 0:
			_shell_tri(shell, a, b, c)
			_shell_tri(shell, b, d, c)
		else:
			_shell_tri(shell, a, b, d)
			_shell_tri(shell, a, d, c)
	var mat := _material()
	mat.set_shader_parameter("rocky", 2.0)
	mat.set_shader_parameter("rock_size", 5.0)
	mat.set_shader_parameter("crack_glow", Color(0, 0, 0, 0))
	_show(shell, mat, Transform3D(), true)

	# Chân, cổ, đuôi: dựng trong hệ trục của rùa (-Z là phía trước, đơn vị cỡ gốc) rồi phóng to và uốn theo mặt biển.
	var skin := "857a55"
	var limbs := LowPoly.new(_rng.randi())
	limbs.grad = 0.22
	for s: float in [-1.0, 1.0]:
		limbs.tube([Vector3(s * 9.5, -0.2, -9.5), Vector3(s * 12.6, 0.7, -12.2), Vector3(s * 15.8, 0.7, -12.8), Vector3(s * 19.0, 0.3, -10.6), Vector3(s * 21.0, -0.5, -7.2)], 2.5, 1.1, 10, skin)
		limbs.tube([Vector3(s * 7.5, -0.2, 11.8), Vector3(s * 10.2, 0.6, 15.0), Vector3(s * 11.2, -0.4, 18.6)], 2.1, 1.0, 9, skin)
	# Chân bơi dẹt như mái chèo.
	for i in limbs.verts.size():
		limbs.verts[i].y *= 0.55
		limbs.norms[i] = (limbs.norms[i] * Vector3(1, 1.8, 1)).normalized()
	limbs.tube([Vector3(0, 0.0, 14.8), Vector3(0, 0.2, 17.8), Vector3(0.6, -0.4, 20.6)], 1.1, 0.15, 7, skin)
	limbs.tube([Vector3(0, 0.2, -13.0), Vector3(0, 0.5, -15.2), Vector3(0, 0.6, -17.2), Vector3(0, 0.7, -19.4)], 2.0, 1.55, 11, skin)
	for i in limbs.verts.size():
		limbs.verts[i] = _bend(t, limbs.verts[i] * SCALE)
		limbs.norms[i] = (t.side * limbs.norms[i].x + t.dir * limbs.norms[i].y - t.ahead * limbs.norms[i].z).normalized()
	_show(limbs, _hide(), Transform3D(), true)

	var head := Node3D.new()
	var lp := LowPoly.new(_rng.randi())
	lp.grad = 0.22
	lp.blob(Vector3(0, 0.6, -1.4), Vector3(1.95, 1.55, 2.6), "8d8159", 0.05, 12, 8)
	lp.blob(Vector3(0, 0.30, -3.6), Vector3(1.30, 1.05, 1.5), "978b60", 0.04, 10, 7)
	lp.blob(Vector3(0, 0.05, -4.7), Vector3(0.62, 0.70, 0.7), "a59a6e", 0.03, 8, 5)  # mỏ
	lp.blob(Vector3(0, -0.40, -2.6), Vector3(1.45, 0.6, 2.0), "a89d72", 0.05, 9, 5)
	lp.blob(Vector3(0.15, 1.85, -0.7), Vector3(1.15, 0.36, 1.4), "5c8f45", 0.20, 9, 4)  # rêu trên đầu
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 1.36, 0.98, -2.75), Vector3(0.42, 0.44, 0.52), "6d6345", 0.0, 9, 6)
		lp.blob(Vector3(s * 1.60, 0.90, -2.95), Vector3(0.20, 0.12, 0.30), "23231d", 0.0, 7, 4)  # mắt nhắm
		lp.blob(Vector3(s * 0.26, 0.62, -5.12), Vector3(0.10, 0.09, 0.10), "3a3628", 0.0, 6, 3)
	for i in lp.verts.size():
		lp.verts[i] *= SCALE
	_show(lp, _hide(), Transform3D(), false, head)
	var body := AnimatableBody3D.new()
	body.collision_layer = 3
	body.sync_to_physics = false
	for part: Array in [[Vector3(0, 0.6, -1.4), 1.95], [Vector3(0, 0.3, -3.5), 1.3], [Vector3(0, 0.1, -4.7), 0.7]]:
		var col := CollisionShape3D.new()
		var ball := SphereShape3D.new()
		ball.radius = part[1] * SCALE
		col.shape = ball
		col.position = part[0] * SCALE
		body.add_child(col)
	head.add_child(body)
	# Đầu nằm trên mặt biển phía trước, theo hướng lên tại chỗ đó.
	var at := _bend(t, Vector3(0, 0, -19.6) * SCALE)
	var up := at.normalized()
	var back: Vector3 = (-t.ahead + up * t.ahead.dot(up)).normalized()
	var holder := Node3D.new()
	holder.transform = Transform3D(Basis(up.cross(back), up, back), at)
	holder.add_child(head)
	add_child(holder)
	_heads.append(head)
	_forest(t)


## Da rùa: vảy sần, rêu bám phía trên.
func _hide() -> ShaderMaterial:
	var mat := _material()
	mat.set_shader_parameter("rocky", 2.0)
	mat.set_shader_parameter("rock_size", 1.5)
	mat.set_shader_parameter("moss", Color(Color("66853f"), 0.45))
	return mat


## Điểm trong hệ trục của rùa -> điểm thật, uốn theo độ cong của hành tinh.
func _bend(t: Dictionary, v: Vector3) -> Vector3:
	return (t.dir + (t.side * v.x - t.ahead * v.z) / _planet.radius).normalized() * (_planet.radius + v.y)


func _shell_tri(lp: LowPoly, a: Vector3, b: Vector3, c: Vector3) -> void:
	var mid := (a + b + c) / 3.0
	var d := mid.normalized()
	var flat := absf((b - a).cross(c - a).normalized().dot(d))
	var col := _shape.color(d, maxf(mid.length() - _planet.radius, 0.1), flat)
	var k := lp.rng.randf_range(0.94, 1.06)
	lp.tri(a, b, c, Color(col.r * k, col.g * k, col.b * k).srgb_to_linear(), Vector3.ZERO)


## Khu rừng giữa lưng rùa: đá xám, cây, cọ, dương xỉ; quanh mép chỉ có cỏ rêu và hoa.
## Mỗi loại: [tên, số lần thử, vành trong, vành ngoài, cỡ nhỏ nhất, lớn nhất, bán kính va chạm]
func _forest(t: Dictionary) -> void:
	var stones := Props.make_stone(_planet.data)
	var taken: Array[Vector3] = []
	for kind: Array in [["crag", 13, 0.0, 0.42, 1.5, 3.4, 9.0], ["round", 34, 0.05, 0.60, 1.1, 1.9, 0.35], ["palm", 30, 0.15, 0.66, 0.9, 1.6, 0.3], ["birch", 8, 0.2, 0.6, 1.0, 1.5, 0.25],
			["fern", 170, 0.0, 0.70, 0.9, 1.9, 0.0], ["bush", 60, 0.1, 0.72, 0.8, 1.7, 0.0], ["grass", 2600, 0.0, 0.93, 0.6, 1.3, 0.0],
			["flower_white", 90, 0.3, 0.92, 0.9, 1.5, 0.0], ["flower_violet", 70, 0.3, 0.92, 0.9, 1.5, 0.0], ["flower_gold", 50, 0.3, 0.92, 0.9, 1.4, 0.0]]:
		var name: String = kind[0]
		var lists := {}
		for i in kind[1]:
			var a := _rng.randf() * TAU
			var rim := sqrt(lerpf(kind[2] * kind[2], kind[3] * kind[3], _rng.randf()))
			var at := Vector2(cos(a), sin(a)) * TerrainShape.SHELL * rim
			var d: Vector3 = (t.dir + (t.side * at.x + t.ahead * at.y) / _planet.radius).normalized()
			if d.distance_to(_planet.spawn_dir) * _planet.radius < (6.0 if kind[6] > 0.0 else 2.2):
				continue
			var gap := 4.5 if name == "crag" else 2.6
			if kind[6] > 0.0 and taken.any(func(o: Vector3) -> bool: return o.distance_to(d) * _planet.radius < gap):
				continue
			if _shape.normal(d).dot(d) < 0.70:
				continue
			# Cỏ mọc theo mảng rêu, không phủ kín vảy.
			if name == "grass" and _shape.color(d, 3.0, 1.0).g < 0.47:
				continue
			if kind[6] > 0.0:
				taken.append(d)
			var s := _rng.randf_range(kind[4], kind[5])
			var spot := _stand(d, _shape.raw_height(d) - (0.5 * s if name == "crag" else 0.12), s)
			var which := _rng.randi() % 5 if name == "crag" else 0
			lists.get_or_add(which, []).append(spot)
			_block(name, kind[6], spot.orthonormalized(), s, d, stones[which] if name == "crag" else null)
		for which: int in lists:
			var list: Array[Transform3D] = []
			list.assign(lists[which])
			var mat := _material(1.6 if name in ["grass", "fern"] else 4.0 if kind[6] < 0.7 and name != "crag" else 0.0, 0.10 if name == "grass" else 0.03 if name == "fern" else Props.wind_of(name))
			var mesh: Mesh
			match name:
				"grass":
					mesh = Props.grass()
					mat.set_shader_parameter("tint", Color("7fae52"))
					mat.set_shader_parameter("grow_range", 95.0)
				"fern":
					mesh = _fern_mesh()
				"crag":
					mesh = stones[which]
					mat.set_shader_parameter("rocky", 2.0)
					mat.set_shader_parameter("rock_size", 2.0)
					mat.set_shader_parameter("moss", Color(Color("6f9448"), 0.8))
				_:
					mesh = Props.create(name)
			_many(mesh, list, mat, 170.0 if name in ["grass", "fern"] or name.begins_with("flower") else 0.0)


## Va chạm của cây và đá trên lưng rùa, dùng chung cách làm với Ecosystem.
func _block(kind: String, solid: float, at: Transform3D, s: float, d: Vector3, mesh: Mesh) -> void:
	if solid <= 0.0:
		return
	var eco := _planet.ecosystem
	var cell := Vector3i((d * 6.0).floor()) + Vector3i.ONE * 90
	if mesh:
		var concave := ConcavePolygonShape3D.new()
		var faces := mesh.get_faces()
		for k in faces.size():
			faces[k] *= s
		concave.set_faces(faces)
		concave.backface_collision = true
		eco._add_shape(cell, concave, at)
		return
	var trunk := CylinderShape3D.new()
	trunk.height = 5.0
	trunk.radius = solid
	eco._add_shape(cell, trunk, Transform3D(at.basis, at.origin + d * 2.2))
	for part: Array in Ecosystem.CANOPY.get(kind, []):
		eco._add_shape(cell, eco._canopy(part, s), at * Transform3D(Basis(), part[0] * s if part[0] is Vector3 else Vector3.ZERO), 4)


## Dương xỉ: vòng lá cong rủ ra ngoài.
func _fern_mesh() -> Mesh:
	var lp := LowPoly.new(81)
	for i in 9:
		var a := TAU * i / 9.0 + lp.rng.randf() * 0.4
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x) * 0.15
		var high := lp.rng.randf_range(0.5, 0.85)
		var root := d * 0.05
		var mid := d * 0.55 + Vector3(0, high, 0)
		var tip := d * 1.15 + Vector3(0, high * 0.45, 0)
		var c := lp.vary(Color("4f8f43").srgb_to_linear())
		for flip: float in [-1.0, 1.0]:
			var ref := Vector3(0, flip * 9.0, 0)
			lp.tri(root, mid + side, mid - side, c * 0.8, ref)
			lp.tri(mid + side, mid - side, tip, c * 1.15, ref)
	return lp.mesh()


## Đứng thẳng theo hướng lên tại chỗ đó, xoay ngẫu nhiên.
func _stand(d: Vector3, h: float, s: float) -> Transform3D:
	var up := Basis(Quaternion(Vector3.UP, d)) if d.y > -0.9999 else Basis(Vector3.RIGHT, PI)
	return Transform3D(up * Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), d * (_planet.radius + h))


func _many(mesh: Mesh, list: Array[Transform3D], mat: Material, reach: float) -> void:
	if list.is_empty():
		return
	var center := list[0].origin
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, Transform3D(list[i].basis, list[i].origin - center))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	node.position = center
	if reach > 0.0:
		node.visibility_range_end = reach
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


# ---------------------------------------------------------------- sen

func _lotus() -> void:
	var small := _pad_mesh(false)
	var big := _pad_mesh(true)
	var flowers: Array[Mesh] = [_flower_mesh("f08fb4", "ffd3e2"), _flower_mesh("f6f3ff", "ffffff"), _flower_mesh("b98cf0", "e6d4ff")]
	var tall := _tall_leaf()
	var reed := _reed()
	var flat_mat := _material()
	var soft := _material(2.5, 0.02)
	var lists := {}
	var bodies := {}
	for p in _shape.pads:
		if p.group == TerrainShape.ROCK:
			continue  # bệ đá của vùng bão, xem Gale.gd
		var t := _stand(p.dir, p.top, 1.0)
		var body: StaticBody3D = bodies.get(p.group)
		if body == null:
			body = StaticBody3D.new()
			body.set_meta("step", "grass")
			body.collision_layer = 3
			add_child(body)
			bodies[p.group] = body
		var disc := CylinderShape3D.new()
		disc.radius = p.r * 0.97
		disc.height = 0.7
		var id := body.create_shape_owner(body)
		body.shape_owner_set_transform(id, t * Transform3D(Basis(), Vector3(0, -0.35, 0)))
		body.shape_owner_add_shape(id, disc)
		_list(lists, [big if p.r > 2.2 else small, flat_mat, p.group, 0.0]).append(t * Transform3D(Basis.from_scale(Vector3(p.r, 1.0, p.r)), Vector3.ZERO))
		# Một số lá mang hoa ở mép.
		if _rng.randf() < 0.22:
			_list(lists, [flowers[_rng.randi() % 3], soft, p.group, 260.0]).append(t * Transform3D(Basis.from_scale(Vector3.ONE * _rng.randf_range(0.7, 1.2)), Vector3(p.r * 0.72, 0.0, 0)))
	for g in _shape.groves.size():
		var grove := _shape.groves[g]
		for i in int(grove.wide * 2.2):
			var way: Vector3 = grove.dir.cross(TerrainShape.random_dir(_rng)).normalized()
			var d: Vector3 = grove.dir.rotated(way, grove.wide * 1.05 * sqrt(_rng.randf()) / _planet.radius)
			if _shape.height(d) > -2.0:
				continue
			var pick := _rng.randf()
			if pick < 0.42:
				_list(lists, [flowers[_rng.randi() % 3], soft, g, 260.0]).append(_stand(d, _rng.randf_range(0.35, 1.5), _rng.randf_range(0.9, 1.9)))
			elif pick < 0.74:
				_list(lists, [tall, soft, g, 0.0]).append(_stand(d, 0.0, _rng.randf_range(0.7, 1.5)))
			else:
				_list(lists, [reed, soft, g, 260.0]).append(_stand(d, 0.0, _rng.randf_range(0.8, 1.5)))
	for key: Array in lists:
		var list: Array[Transform3D] = []
		list.assign(lists[key])
		_many(key[0], list, key[1], key[3])


func _list(lists: Dictionary, key: Array) -> Array:
	return lists.get_or_add(key, [])


## Lá sen bán kính 1 m, có gân toả ra; lá lớn có vành cong lên như súng nia.
func _pad_mesh(rimmed: bool) -> Mesh:
	var lp := LowPoly.new(61 + int(rimmed))
	var segs := 22 if rimmed else 16
	var notch := 0 if rimmed else 1
	var green := Color("5aa657" if rimmed else "4f9d58").srgb_to_linear()
	var light := Color("86c66a").srgb_to_linear()
	var under := Color("7a4a5c").srgb_to_linear()
	var ring := func(i: int, r: float, y: float) -> Vector3:
		var a := TAU * i / segs
		return Vector3(cos(a) * r, y, sin(a) * r)
	for i in segs - notch:
		var c: Color = lp.vary(green if i % 2 == 0 else green.lerp(light, 0.45))
		var below := Vector3(0, -9, 0)
		var a: Vector3 = ring.call(i, 0.55, 0.0)
		var b: Vector3 = ring.call(i + 1, 0.55, 0.0)
		var e: Vector3 = ring.call(i, 0.98, 0.015)
		var f: Vector3 = ring.call(i + 1, 0.98, 0.015)
		lp.tri(Vector3(0, -0.02, 0), a, b, c.lerp(light, 0.35), below)
		lp.tri(a, b, e, c, below)
		lp.tri(b, f, e, c, below)
		if rimmed:
			var g: Vector3 = ring.call(i, 1.03, 0.24)
			var h: Vector3 = ring.call(i + 1, 1.03, 0.24)
			for inside: Vector3 in [Vector3(0, 0.1, 0), (e + f) * 20.0]:
				lp.tri(e, f, g, under if inside.length() < 1.0 else c * 1.1, inside)
				lp.tri(f, h, g, under if inside.length() < 1.0 else c * 1.1, inside)
		else:
			lp.tri(e, f, e - Vector3(0, 0.10, 0), under, Vector3.ZERO)
			lp.tri(f, f - Vector3(0, 0.10, 0), e - Vector3(0, 0.10, 0), under, Vector3.ZERO)
	return lp.mesh()


## Hoa sen: ba lớp cánh, nhuỵ vàng, cuống cắm xuống nước.
func _flower_mesh(outer: String, inner: String) -> Mesh:
	var lp := LowPoly.new(hash(outer))
	lp.tube([Vector3(0.1, -2.2, 0), Vector3(0, 0.05, 0)], 0.045, 0.05, 5, "5f9a4e")
	for layer in 3:
		var count := 8 - layer
		var c := Color(outer).lerp(Color(inner), layer * 0.5).srgb_to_linear()
		for i in count:
			var a := TAU * (i + layer * 0.5) / count
			var d := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-d.z, 0, d.x) * (0.17 - layer * 0.02)
			var lift := 0.16 + layer * 0.17
			var root := d * 0.06 + Vector3(0, 0.05, 0)
			var mid := d * (0.34 - layer * 0.07) + Vector3(0, lift, 0)
			var tip := d * (0.56 - layer * 0.14) + Vector3(0, lift * 1.9 + 0.05, 0)
			var shade := lp.vary(c)
			for flip: float in [-1.0, 1.0]:
				var ref := mid + (Vector3.UP - d) * flip * 9.0
				lp.tri(root, mid + side, mid - side, shade * 0.86, ref)
				lp.tri(mid + side, mid - side, tip, shade, ref)
	lp.cone(Vector3(0, 0.10, 0), 0.07, 0.12, 0.14, 8, "f2c545")
	return lp.mesh()


## Lá sen đứng cao trên cuống như chiếc ô.
func _tall_leaf() -> Mesh:
	var lp := LowPoly.new(71)
	lp.tube([Vector3(0.15, -1.6, 0), Vector3(0.05, 0.8, 0.05), Vector3(0, 2.1, 0)], 0.055, 0.04, 5, "5f9a4e")
	var green := Color("5ba456").srgb_to_linear()
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var y0 := 2.32 + sin(i * 2.6) * 0.09
		var y1 := 2.32 + sin(((i + 1) % 12) * 2.6) * 0.09
		var p := Vector3(cos(a) * 0.95, y0, sin(a) * 0.95)
		var q := Vector3(cos(b) * 0.95, y1, sin(b) * 0.95)
		var c := lp.vary(green)
		lp.tri(Vector3(0, 2.08, 0), p, q, c * 1.15, Vector3(0, -9, 0))
		lp.tri(Vector3(0, 2.07, 0), p - Vector3(0, 0.01, 0), q - Vector3(0, 0.01, 0), c * 0.72, Vector3(0, 19, 0))
	return lp.mesh()


func _reed() -> Mesh:
	var lp := LowPoly.new(72)
	for i in 5:
		var a := i * 1.7
		var at := Vector3(cos(a), 0, sin(a)) * 0.28
		var top := at * 1.7 + Vector3(0, lp.rng.randf_range(1.5, 2.6), 0)
		lp.tube([at - Vector3(0, 1.2, 0), at + Vector3(0, 0.8, 0), top], 0.035, 0.02, 4, "7fa556")
		lp.tube([top - Vector3(0, 0.42, 0), top], 0.085, 0.07, 6, "7a5236")
		lp.blade(at, at * 3.2 + Vector3(0, 1.7, 0), 0.06, "8fb860")
	return lp.mesh()
