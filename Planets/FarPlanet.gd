class_name FarPlanet
extends Node3D
## Bản đơn giản của một hành tinh khi nhìn từ xa: một quả cầu thô, một lớp mây, một quầng sáng.

const QUADS := 22  ## số ô mỗi cạnh khi nhìn từ xa

var data: Dictionary
var _mats: Array[ShaderMaterial] = []


func setup(p: Dictionary, quads := QUADS, cover := -1.0) -> void:
	data = p
	name = "Far_" + p.id
	var shape := TerrainShape.new(p)
	var lp := LowPoly.new(PlanetData.seed_of(p))
	lp.keep_alpha = true
	for face in Planet.FACES:
		var ax := Vector3(face.y, face.z, face.x)
		var ay := face.cross(ax)
		var pts := PackedVector3Array()
		for j in quads + 1:
			for i in quads + 1:
				var u := tan((float(i) / quads * 2.0 - 1.0) * PI * 0.25)
				var v := tan((float(j) / quads * 2.0 - 1.0) * PI * 0.25)
				var d := (face + ax * u + ay * v).normalized()
				pts.append(d * (shape.radius + maxf(shape.height(d), 0.0)))
		for j in quads:
			for i in quads:
				var k := j * (quads + 1) + i
				_tri(lp, shape, pts[k], pts[k + 1], pts[k + quads + 1])
				_tri(lp, shape, pts[k + 1], pts[k + quads + 2], pts[k + quads + 1])
	_add(lp.mesh(), preload("res://Shaders/FarPlanetShader.gdshader"), 0.0)
	var sphere := SphereMesh.new()
	sphere.radius = p.radius + 76.0
	sphere.height = sphere.radius * 2.0
	_add(sphere, preload("res://Shaders/FarPlanetShader.gdshader"), 1.0)
	if cover >= 0.0:
		_mats[1].set_shader_parameter("cover", cover)
	var halo := QuadMesh.new()
	halo.size = Vector2.ONE * (p.radius + 150.0) * 2.0
	_add(halo, preload("res://Shaders/FarHaloShader.gdshader"), 0.0)


func set_light(sun_pos: Vector3, veil: float) -> void:
	for m in _mats:
		m.set_shader_parameter("sun_pos", sun_pos)
		m.set_shader_parameter("veil", veil)


func _tri(lp: LowPoly, shape: TerrainShape, a: Vector3, b: Vector3, c: Vector3) -> void:
	var mid := (a + b + c) / 3.0
	var d := mid.normalized()
	var h := shape.height(d)
	var col := shape.color(d, h, 1.0 if h < 12.0 else 0.78)
	if h < 0.0:
		col = Color(data.liquid.deep).lerp(Color(data.liquid.shallow), smoothstep(-4.0, 0.0, h))
		col.a = 1.0 - minf(data.liquid.glow, 0.7)
	lp.tri(a, b, c, col.srgb_to_linear(), Vector3.ZERO)


func _add(mesh: Mesh, shader: Shader, cloud: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.render_priority = -46 + _mats.size()
	m.set_shader_parameter("cloud", cloud)
	m.set_shader_parameter("cover", data.cloud.cover)
	m.set_shader_parameter("tint", Color(data.cloud.lit) if cloud > 0.0 else Color(data.sky_low))
	_mats.append(m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
