class_name Landmarks
extends RefCounted
## Vật thể độc nhất của từng hành tinh: cổng động cơ, vành mảnh vỡ, cực quang.


static func build(planet: Planet) -> void:
	match planet.planet_id:
		"goc":
			planet.shop = Shop.new()
			planet.shop.name = "Shop"
			planet.shop.build(planet)
			planet.add_child(planet.shop)
		"tau":
			_engine_port(planet)
			_debris(planet)
		"cuoi":
			_aurora(planet)
		"bang":
			_aurora(planet)
			var holes := IceHoles.new()
			planet.add_child(holes)
			holes.build(planet)
		"bun":
			planet.add_child(Storm.new())
			var pool := CrocPool.new()
			pool.name = "CrocPool"
			planet.add_child(pool)
			pool.build(planet)
		"nuoc":
			var life := OceanLife.new()
			life.name = "OceanLife"
			planet.add_child(life)
			life.build(planet)
			planet.gale = Gale.new()
			planet.add_child(planet.gale)
			planet.gale.build(planet)
	if planet.planet_id not in ["goc", "bun"]:
		var den := FishDen.new()
		den.name = "FishDen"
		planet.add_child(den)
		den.build(planet)
	if planet.planet_id not in ["goc", "cuoi"]:
		var school := FishSchool.new()
		planet.add_child(school)
		school.build(planet)


static func _solid(lp: LowPoly, planet: Planet, at: Transform3D, collide: bool) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	mi.transform = at
	planet.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.set_meta("step", "metal" if planet.planet_id == "tau" else "stone")
		body.collision_layer = 3
		var col := CollisionShape3D.new()
		var s := ConcavePolygonShape3D.new()
		s.set_faces(lp.verts)
		s.backface_collision = true
		col.shape = s
		body.add_child(col)
		mi.add_child(body)


## Cổng động cơ tròn khổng lồ phát sáng, như trong ảnh mẫu xác tàu.
static func _engine_port(planet: Planet) -> void:
	var lp := LowPoly.new(5)
	lp.grad = 0.2
	var ring := func(r: float, y: float, thick: float, hex: String) -> void:
		var pts: Array = []
		for i in 37:
			var a := TAU * i / 36.0
			pts.append(Vector3(cos(a) * r, y, sin(a) * r))
		lp.tube(pts, thick, thick, 7, hex)
	ring.call(34.0, 5.0, 3.4, "5c5056")
	ring.call(27.0, 9.5, 2.0, "8a7874")
	ring.call(17.0, 7.0, 1.5, "6e6064")
	for i in 28:
		var a := TAU * i / 28.0
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([d * 27.0 + Vector3(0, 9.5, 0), d * 17.0 + Vector3(0, 7.0, 0)], 0.55, 0.45, 5, "9c8a86")
	for i in 10:
		var a := TAU * i / 10.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		lp.tube([d * 33.0 + Vector3(0, 6, 0), d * 41.0 + Vector3(0, 24, 0), d * 46.0 + Vector3(0, 44.0 + (i % 3) * 7.0, 0)], 1.1, 0.12, 6, "7c6a68")
	lp.glow = 0.75
	ring.call(22.0, 6.2, 0.7, "ff8a3a")
	lp.blob(Vector3(0, 3.0, 0), Vector3(11.0, 5.0, 11.0), "ffe2c4", 0.03, 16, 7)
	for i in 8:
		var a := TAU * i / 8.0
		lp.blob(Vector3(cos(a) * 13.5, 6.0, sin(a) * 13.5), Vector3.ONE * 1.3, "fff0dc", 0.0, 7, 5)
	var d := planet.spawn_dir.rotated(planet.spawn_dir.cross(Vector3.UP).normalized(), 0.55)
	_solid(lp, planet, Transform3D(Basis(Quaternion(Vector3.UP, d)), d * (planet.radius - 1.0)), true)


## Mảnh vỡ trôi quanh xác tàu.
static func _debris(planet: Planet) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	for kind: String in ["hull_plate", "rock_dark", "pipe"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Props.create(kind)
		mm.instance_count = 420
		for i in mm.instance_count:
			var a := rng.randf() * TAU
			var r := planet.radius + rng.randf_range(110.0, 330.0)
			var p := Vector3(cos(a) * r, rng.randfn(0.0, 22.0), sin(a) * r).rotated(Vector3(1, 0, 0.4).normalized(), 0.45)
			var b := Basis(TerrainShape.random_dir(rng), rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 3.6))
			mm.set_instance_transform(i, Transform3D(b, p))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		planet.add_child(node)


## Dải cực quang uốn lượn phía trên mây.
## Dải cực quang thứ `band` đi qua hướng nào ở góc `a`. Việc chụp ảnh cực quang cũng dùng hàm này.
static func aurora_dir(band: int, a: float) -> Vector3:
	var lift := 0.35 + sin(a * 5.0 + band) * 0.07 + sin(a * 11.0) * 0.03
	return Basis(Vector3(1, 0, 0.3).normalized(), 0.5 + band * 0.75) * Vector3(cos(a), lift, sin(a)).normalized()


static func _aurora(planet: Planet) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 3:
		var first := band * 242
		for i in 121:
			var a := TAU * i / 120.0
			var d := aurora_dir(band, a)
			for s in 2:
				st.set_uv(Vector2(i / 120.0, s))
				st.add_vertex(d * (planet.radius + 38.0 + s * 26.0))
		for i in 120:
			var k := first + i * 2
			for idx in [k, k + 1, k + 2, k + 1, k + 3, k + 2]:
				st.add_index(idx)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/AuroraShader.gdshader")
	mat.render_priority = -12
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.add_child(mi)
