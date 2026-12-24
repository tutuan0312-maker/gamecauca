class_name CrocPool
extends Node3D
## Vũng cá sấu ở Nghĩa địa Bùn: vũng bùn tròn có bờ đất bao quanh, tách khỏi mọi vùng nước khác.
## Ở đây chỉ câu được Cá Sấu, đứng chỗ nào quanh bờ cũng câu được. Gốc toạ độ ở mép bờ, -Z hướng ra giữa vũng.

const LAMPS: Array[float] = [-3.0, 6.0]  ## hai cột đèn hai bên biển báo

var _planet: Planet
var _swimmers: Array[Dictionary] = []


func build(planet: Planet) -> void:
	_planet = planet
	var shape := planet.shape
	var center := shape.pool
	var r := planet.radius
	# Biển báo và đèn nằm ở phía gần chỗ xuất phát.
	var way := planet.spawn_dir - center * planet.spawn_dir.dot(center)
	way = way.normalized() if way.length() > 0.01 else center.cross(Vector3.RIGHT).normalized()
	var bank := (center + way * (TerrainShape.POOL + 1.5) / r).normalized()
	var ahead := (center - bank * center.dot(bank)).normalized()
	transform = Transform3D(Basis(ahead.cross(bank), bank, -ahead), bank * r)

	var lp := LowPoly.new(23)
	lp.grad = 0.15
	for x: float in LAMPS:
		lp.box(Vector3(x, 1.4, 1.6), Vector3(0.24, 3.2, 0.24), "4c3d36")
	# Biển cảnh báo: hình hàm răng cá sấu.
	lp.box(Vector3(2.6, 1.9, 1.6), Vector3(0.2, 2.4, 0.2), "4c3d36")
	lp.box(Vector3(2.6, 2.9, 1.72), Vector3(1.7, 1.0, 0.1), "7a6656")
	for i in 5:
		for s: float in [-1.0, 1.0]:
			lp.tri(Vector3(2.0 + i * 0.26, 2.9 + s * 0.32, 1.79), Vector3(2.26 + i * 0.26, 2.9 + s * 0.32, 1.79), Vector3(2.13 + i * 0.26, 2.9 + s * 0.04, 1.79), Color("e8dcc0").srgb_to_linear(), Vector3(2.6, 2.9, 0))
	lp.glow = 0.7
	for x: float in LAMPS:
		lp.blob(Vector3(x, 3.25, 1.6), Vector3(0.17, 0.24, 0.17), "7fe8d0", 0.0, 7, 5)
	lp.glow = 0.0
	_solid(lp.mesh(), lp.verts, Transform3D())
	for x: float in LAMPS:
		var light := OmniLight3D.new()
		light.position = Vector3(x, 3.5, 1.2)
		light.light_color = Color("7fe8d0")
		light.light_energy = 1.1
		light.omni_range = 10.0
		light.distance_fade_enabled = true
		light.distance_fade_begin = 90.0
		add_child(light)

	# Vài con nằm phơi trên bờ, hai con bơi lờ đờ chỉ ló lưng và mắt.
	var croc := Props.create("croc")
	var faces := croc.get_faces()
	for i in 5:
		var d := (center + way.rotated(center, 1.0 + i * 1.05) * (TerrainShape.POOL + 1.0) / r).normalized()
		var side := d.cross(center).normalized()
		var at := Transform3D(Basis(side.rotated(d, 0.5 * i), d, side.rotated(d, 0.5 * i).cross(d)), d * (r + shape.height(d) + 0.06))
		_solid(croc, faces, transform.affine_inverse() * at, 1.2 + 0.12 * i)
	for i in 2:
		var node := MeshInstance3D.new()
		node.mesh = croc
		node.material_override = _material()
		add_child(node)
		_swimmers.append({node = node, turn = i * 3.4, wide = 9.0 + i * 5.0, size = 1.5 - i * 0.25})


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(global_position) > 200.0:
		return
	var t := Time.get_ticks_msec() * 0.001
	var center := _planet.shape.pool
	var east := center.cross(Vector3.UP if absf(center.y) < 0.9 else Vector3.RIGHT).normalized()
	for s in _swimmers:
		var a: float = s.turn + t * 0.9 / s.wide
		var wide: float = s.wide
		var d := (center + east.rotated(center, a) * wide / _planet.radius).normalized()
		var ahead := center.cross(east.rotated(center, a)).normalized()
		# Thỉnh thoảng lặn hẳn xuống rồi nổi lên.
		var sink := smoothstep(0.55, 0.95, sin(t * 0.21 + s.turn)) * 0.9
		var size: float = s.size
		var at := Transform3D(Basis(ahead.cross(d), d, -ahead) * Basis.from_scale(Vector3.ONE * size), d * (_planet.radius - 0.30 * size - sink))
		s.node.global_transform = at


func _material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	return mat


func _solid(mesh: Mesh, faces: PackedVector3Array, at: Transform3D, size := 1.0) -> void:
	var body := StaticBody3D.new()
	body.set_meta("step", "wood")
	body.collision_layer = 3
	body.transform = at
	add_child(body)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.scale = Vector3.ONE * size
	mi.material_override = _material()
	body.add_child(mi)
	var shape := ConcavePolygonShape3D.new()
	var pts := faces.duplicate()
	for i in pts.size():
		pts[i] *= size
	shape.set_faces(pts)
	shape.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
