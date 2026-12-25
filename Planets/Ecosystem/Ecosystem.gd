class_name Ecosystem
extends Node3D
## Rải vật thể theo bảng props trong PlanetData. Mỗi vùng một MultiMesh.

var tree_count := 0

var _planet: Planet
var _rng := RandomNumberGenerator.new()
var _forest := FastNoiseLite.new()
var _bodies := {}
var _big: Array[Vector3] = []
var _palms: Array[Vector3] = []

## Tán cây đặc để không bay xuyên hay nhìn xuyên qua được: [tâm, bán kính] hoặc [đáy, bán kính, đỉnh] cho tán hình nón.
const CANOPY := {
	"round": [[Vector3(0, 3.6, 0), 1.45], [Vector3(-0.1, 4.5, 0), 1.05]],
	"birch": [[Vector3(0, 4.0, 0), 1.0], [Vector3(-0.2, 5.0, 0), 0.65]],
	"palm": [[Vector3(1.3, 4.25, 0.1), 1.1]],
	"pine": [[1.5, 1.45, 6.3]], "snow_pine": [[1.5, 1.45, 6.3]],
	"mangrove": [[Vector3(0.5, 5.2, 0), 1.5], [Vector3(-0.8, 5.6, 0.5), 1.1]],
}


func build(planet: Planet) -> void:
	_planet = planet
	_rng.seed = PlanetData.seed_of(planet.data) + 50
	_forest.seed = PlanetData.seed_of(planet.data) + 51
	_forest.frequency = 3.2
	for p: Array in planet.data.props:
		_scatter(p)
	_place_crags()


## Góc này có nằm trong lối đi từ chỗ xuất phát tới hồ không.
func _in_path(a: float) -> bool:
	return absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.28 or absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.28


func forest_density(d: Vector3) -> float:
	return smoothstep(-0.12, 0.18, _forest.get_noise_3dv(d))


func _scatter(p: Array) -> void:
	var kind: String = p[0]
	var zones := {}
	var solids := {}
	var mesh := Props.create(kind)
	var trunk := CylinderShape3D.new()
	trunk.height = 5.0
	var shape := _planet.shape
	var gap := 6.5 if p[7] > 0.0 else 5.0
	for i in p[1]:
		var d := TerrainShape.random_dir(_rng)
		if p[8] == 3:
			var a := _rng.randf() * TAU
			var side := shape.pool.cross(_planet.spawn_dir).normalized().rotated(shape.pool, a)
			d = (shape.pool + side * (TerrainShape.POOL + _rng.randf_range(p[2], p[3])) / _planet.radius).normalized()
			if p[7] > 0.0:
				# Cọ không mọc sát nhau và chừa lối vào từ phía chỗ xuất phát.
				if _in_path(a) or _palms.any(func(o: Vector3) -> bool: return o.distance_to(d) * _planet.radius < 3.6):
					continue
				_palms.append(d)
		if p[8] == 1 and _rng.randf() > forest_density(d) * 0.95 + 0.03:
			continue
		if p[8] == 2 and _forest.get_noise_3dv(d * 2.3 + Vector3.ONE * (hash(kind) % 7)) < 0.10:
			continue
		var h := shape.height(d)
		if p[8] != 3 and (h < p[2] or h > p[3]):
			continue
		if d.distance_to(_planet.spawn_dir) * _planet.radius < (13.0 if p[7] > 0.0 else 3.0):
			continue
		if _planet.near_shop(d, 3.0 if p[7] > 0.0 else 0.0):
			continue
		if p[8] != 3 and shape.reserved(d, 14.0 if p[7] >= 2.0 else 5.0) or p[7] > 0.0 and shape.in_lane(d, 1.5 + p[7]):
			continue
		if not shape.river.is_empty() and shape.river_nearest(d).x < gap:
			continue
		if shape.normal(d).dot(d) < p[4]:
			continue
		if p[7] >= 2.0:
			# Công trình lớn không mọc chồng lên nhau.
			if _big.any(func(o: Vector3) -> bool: return o.distance_to(d) * _planet.radius < 20.0):
				continue
			_big.append(d)
		var s := snappedf(_rng.randf_range(p[5], p[6]), (p[6] - p[5]) / 6.0) if p[7] >= 0.7 or CANOPY.has(kind) else _rng.randf_range(p[5], p[6])
		var yaw := Basis(Vector3.UP, _rng.randf() * TAU)
		var align := Basis(Quaternion(Vector3.UP, d)) if d.y > -0.9999 else Basis(Vector3.RIGHT, PI)
		var t := Transform3D(align * yaw * Basis.from_scale(Vector3.ONE * s), d * (_planet.radius + h - 0.22 * minf(s, 1.5)))
		var m := maxf(absf(d.x), maxf(absf(d.y), absf(d.z)))
		var cell := Vector3i((d / m * 1.999 + Vector3.ONE * 2.0).floor())
		zones.get_or_add(cell, []).append(t)
		if p[7] >= 0.7:
			# Đá và công trình: va chạm đúng theo hình, đứng lên trên không bị hổng chân.
			var key := roundi(s * 20.0)
			if not solids.has(key):
				var concave := ConcavePolygonShape3D.new()
				var faces := mesh.get_faces()
				for k in faces.size():
					faces[k] *= s
				concave.set_faces(faces)
				concave.backface_collision = true
				solids[key] = concave
			_add_shape(cell, solids[key], t.orthonormalized())
		elif p[7] > 0.0:
			tree_count += 1
			trunk.radius = p[7]
			_add_shape(cell, trunk, Transform3D(t.basis.orthonormalized(), t.origin + d * 2.2))
			for part: Array in CANOPY.get(kind, []):
				var key := "%d %s" % [roundi(s * 50.0), part[0]]
				if not solids.has(key):
					solids[key] = _canopy(part, s)
				_add_shape(cell, solids[key], t.orthonormalized() * Transform3D(Basis(), part[0] * s if part[0] is Vector3 else Vector3.ZERO), 4)
	if zones.is_empty():
		return
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("wind", Props.wind_of(kind))
	if kind.begins_with("rock") or kind in ["boulder", "arch", "basalt"]:
		Props.make_rocky(mat, _planet.data, true)
		mat.set_shader_parameter("rock_size", 1.3)
		if kind == "boulder":
			mat.set_shader_parameter("moss", Color(0, 0, 0, 0))
	if p[7] < 0.7:
		mat.set_shader_parameter("near_fade", 4.0)
	var small := kind.begins_with("flower") or kind in ["mushroom", "ember", "dry_bush", "egg", "reed"]
	for list: Array in zones.values():
		var center := Vector3.ZERO
		for t: Transform3D in list:
			center += t.origin
		center /= list.size()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			var t: Transform3D = list[i]
			t.origin -= center
			mm.set_instance_transform(i, t)
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.position = center
		node.material_override = mat
		if small:
			node.visibility_range_end = 170.0
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)


## Khối đá lớn gắn vào sườn dốc cho vách núi góc cạnh, gồ ghề.
func _place_crags() -> void:
	var c: Dictionary = _planet.data.get("crags", {})
	if c.is_empty():
		return
	var shape := _planet.shape
	var meshes: Array[Mesh] = []
	for k in 5:
		meshes.append(Props.crag(k, _planet.data.rock))
	var solids := {}
	var groups := {}
	var made := 0
	for i in 9000:
		if made >= c.count:
			break
		var d := TerrainShape.random_dir(_rng)
		var h := shape.height(d)
		if h < c.low:
			continue
		var n := shape.normal(d)
		var flat := n.dot(d)
		if flat > c.get("slope", 0.86) - 0.08 or d.distance_to(_planet.spawn_dir) * _planet.radius < 20.0:
			continue
		if shape.reserved(d, 10.0) or shape.in_lane(d, 8.0) or _planet.near_shop(d, 7.0):
			continue
		if not shape.river.is_empty() and shape.river_nearest(d).x < 11.0:
			continue
		made += 1
		var k := _rng.randi() % meshes.size()
		var s := 1.8 + 0.8 * floorf(pow(_rng.randf(), 1.6) * 5.0)
		# Đứng thẳng, hơi ngả theo sườn, chôn một phần vào núi.
		var up := d.lerp(n, 0.22).normalized()
		var basis_up := Basis(Quaternion(Vector3.UP, up)) if up.y > -0.9999 else Basis(Vector3.RIGHT, PI)
		var t := Transform3D(basis_up * Basis(Vector3.UP, _rng.randf() * TAU), d * (_planet.radius + h) - n * s * 0.35)
		var m := maxf(absf(d.x), maxf(absf(d.y), absf(d.z)))
		var cell := Vector3i((d / m * 1.999 + Vector3.ONE * 2.0).floor())
		var key := [k, roundi(s * 10.0)]
		if not solids.has(key):
			var concave := ConcavePolygonShape3D.new()
			var faces := meshes[k].get_faces()
			for v in faces.size():
				faces[v] *= s
			concave.set_faces(faces)
			concave.backface_collision = true
			solids[key] = concave
		_add_shape(cell, solids[key], t)
		groups.get_or_add([k, Vector3i(d.sign())], []).append(t * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	Props.make_rocky(mat, _planet.data, true)
	mat.set_shader_parameter("rock_size", 2.0)
	for key: Array in groups:
		var list: Array = groups[key]
		var center: Vector3 = list[0].origin
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[key[0]]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, Transform3D(list[i].basis, list[i].origin - center))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.position = center
		node.material_override = mat
		add_child(node)


## Vật cản gom theo vùng, mỗi vùng một StaticBody3D.
func _add_shape(where: Vector3i, shape: Shape3D, at: Transform3D, layer := 3) -> void:
	var cell := [where, layer]
	if not _bodies.has(cell):
		var made := StaticBody3D.new()
		made.set_meta("step", "stone" if layer == 3 else "grass")
		made.collision_layer = layer  # lớp 2: tàu tìm chỗ trống; lớp 3 (giá trị 4): tán cây, camera đi qua được
		add_child(made)
		_bodies[cell] = made
	var body: StaticBody3D = _bodies[cell]
	var id := body.create_shape_owner(body)
	body.shape_owner_set_transform(id, at)
	body.shape_owner_add_shape(id, shape)


func _canopy(part: Array, s: float) -> Shape3D:
	if part[0] is Vector3:
		var ball := SphereShape3D.new()
		ball.radius = part[1] * s
		return ball
	var pts := PackedVector3Array([Vector3(0, part[2] * s, 0)])
	for i in 7:
		var a := TAU * i / 7.0
		pts.append(Vector3(cos(a) * part[1], part[0], sin(a) * part[1]) * s)
		pts.append(Vector3(cos(a) * part[1] * 0.75, part[0] + 1.6, sin(a) * part[1] * 0.75) * s)
	var hull := ConvexPolygonShape3D.new()
	hull.points = pts
	return hull
