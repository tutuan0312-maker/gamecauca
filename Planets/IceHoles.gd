class_name IceHoles
extends Node3D
## Các lỗ câu khoét trên biển băng: mặt nước tối, viền băng vỡ, cờ cam để thấy từ xa.
## Vị trí chọn trong TerrainShape.place_holes().


func build(planet: Planet) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(planet.data) + 61
	var ice := ShaderMaterial.new()
	ice.shader = preload("res://Shaders/PlanetShader.gdshader")
	var water := ShaderMaterial.new()
	water.shader = preload("res://Shaders/HoleShader.gdshader")
	var pool := _pool(planet.radius, TerrainShape.HOLE)
	pool.surface_set_material(0, water)
	var lake := MeshInstance3D.new()
	lake.mesh = _pool(planet.radius, TerrainShape.POOL)
	lake.material_override = water
	lake.basis = Basis(Quaternion(Vector3.UP, planet.shape.pool))
	lake.position = planet.shape.pool * planet.radius
	add_child(lake)
	var rims: Array[Mesh] = []
	for i in 3:
		rims.append(_rim(i + 3, planet.radius).mesh(ice))
	for i in planet.shape.holes.size():
		var d := planet.shape.holes[i]
		var side := d.cross(TerrainShape.random_dir(rng)).normalized()
		var at := Node3D.new()
		at.transform = Transform3D(Basis(side, d, side.cross(d)), d * planet.radius)
		add_child(at)
		for mesh: Mesh in [pool, rims[i % 3]]:
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.visibility_range_end = 420.0
			at.add_child(mi)


## Mặt nước tròn, cong theo hành tinh, nhô hơn mặt băng một chút.
func _pool(radius: float, size: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 5
	var around := 28
	for r in rows:
		for i in around:
			var quad: Array[Vector2] = [Vector2(r, i), Vector2(r, i + 1), Vector2(r + 1, i + 1), Vector2(r + 1, i)]
			for k: int in [0, 1, 2, 0, 2, 3]:
				var far := quad[k].x / rows
				var a := TAU * quad[k].y / around
				var flat := Vector3(cos(a), 0, sin(a)) * far * (size + 0.5)
				var p := (flat + Vector3.UP * radius).normalized() * (radius + 0.10) - Vector3.UP * radius
				st.set_normal(Vector3.UP)
				st.set_uv2(Vector2(far, 0))
				st.add_vertex(p)
	return st.commit()


func _rim(p_seed: int, radius: float) -> LowPoly:
	var lp := LowPoly.new(p_seed)
	lp.grad = 0.2
	for i in 26:
		var a := TAU * i / 26.0
		var far := TerrainShape.HOLE + lp.rng.randf_range(0.1, 0.8)
		var drop := far * far * 0.5 / radius
		lp.blob(Vector3(cos(a) * far, 0.02 - drop, sin(a) * far), Vector3(lp.rng.randf_range(0.7, 1.2), lp.rng.randf_range(0.14, 0.42), lp.rng.randf_range(0.6, 1.0)),
			["e8f4fb", "bfe0f0", "d6ecf7"][i % 3], 0.22, 6, 4)
	for i in 5:
		var a := lp.rng.randf() * TAU
		var far := TerrainShape.HOLE + lp.rng.randf_range(1.6, 3.2)
		lp.cone(Vector3(cos(a) * far, -0.3, sin(a) * far), 0.5, 0.0, lp.rng.randf_range(0.8, 1.7), 5, "a9dcf2", 0.15)
	# Cờ cam và ghế gỗ của người câu trước.
	var side := Vector3(TerrainShape.HOLE + 2.0, 0, 0)
	lp.cone(side + Vector3(0, -0.3, 0), 0.07, 0.05, 4.2, 6, "80593a")
	var orange := Color("ff7a33").srgb_to_linear()
	for s: float in [-1.0, 1.0]:
		lp.tri(side + Vector3(0, 3.8, 0), side + Vector3(0, 2.9, 0), side + Vector3(0.1, 3.3, 1.5), orange, side + Vector3(s, 3.3, 0.5))
	lp.box(side + Vector3(0.2, 0.42, 1.5), Vector3(0.7, 0.10, 0.7), "b58556")
	for x: float in [-0.25, 0.25]:
		for z: float in [-0.25, 0.25]:
			lp.box(side + Vector3(0.2 + x, 0.15, 1.5 + z), Vector3(0.09, 0.5, 0.09), "80593a")
	return lp
