class_name RingFx
extends Node3D
## Hiệu ứng của tàu: tia và hố đen từ chiếc nhẫn, luồng sáng hút người, bụi dưới động cơ.

var ring := 0.0           ## 0..1, hố đen quanh tàu và tia từ nhẫn
var beam := 0.0           ## 0..1, luồng sáng hút người
var feet := Vector3.ZERO  ## đầu dưới của luồng sáng

var _body: CatModel
var _ray: MeshInstance3D
var _hole: MeshInstance3D
var _cone: MeshInstance3D
var _lamp := OmniLight3D.new()
var _dust := CPUParticles3D.new()
var _dust_mat: ShaderMaterial


func setup(body: CatModel) -> void:
	_body = body
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_ray = _tube(0.035, 0.30, "res://Shaders/RayShader.gdshader", 31)
	_cone = _tube(0.75, 2.5, "res://Shaders/BeamShader.gdshader", 32)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 2.0
	_hole = _add(quad, "res://Shaders/RingHoleShader.gdshader", 29)
	_hole.extra_cull_margin = 30.0
	_lamp.omni_range = 16.0
	_lamp.shadow_enabled = false
	add_child(_lamp)
	_build_dust()
	stop()


func stop() -> void:
	ring = 0.0
	beam = 0.0
	_update()


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	if _ray == null:
		return
	var ship: Ship = get_parent()
	_ray.visible = ring > 0.01
	_hole.visible = ring > 0.01
	_cone.visible = beam > 0.01
	_lamp.visible = ring > 0.01 or beam > 0.01
	if not _lamp.visible or not is_inside_tree():
		return
	var at := ship.get_global_transform_interpolated()
	if ring > 0.01:
		var hand := _body.ring_point()
		var heart := at * Vector3(0, lerpf(1.8, 4.5, ship.model.upright), 0)
		_stretch(_ray, hand, heart)
		_ray.material_override.set_shader_parameter("amount", ring)
		_hole.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * lerpf(1.0, 8.5, ring)), heart)
		_hole.material_override.set_shader_parameter("amount", ring)
		_lamp.global_position = heart
		_lamp.light_color = Color("a184ff")
		_lamp.light_energy = ring * 4.0
	if beam > 0.01:
		var top := at * Ship.BELLY
		_stretch(_cone, top, feet + (feet - top).normalized() * 0.3)
		var mat: ShaderMaterial = _cone.material_override
		mat.set_shader_parameter("amount", beam)
		mat.set_shader_parameter("upward", 1.0 if ship.state == Ship.State.LIFTING else -1.0)
		_lamp.global_position = feet.lerp(top, 0.25)
		_lamp.light_color = Color("8ff2ff")
		_lamp.light_energy = beam * 3.5


## Đặt ống sao cho đầu trên (UV.y = 0) ở a, đầu dưới ở b.
func _stretch(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis := a - b
	var length := maxf(axis.length(), 0.01)
	var turn := Basis(Quaternion(Vector3.UP, axis / length)) if axis.y / length > -0.9999 else Basis(Vector3.RIGHT, PI)
	mi.global_transform = Transform3D(turn * Basis.from_scale(Vector3(1, length, 1)), (a + b) * 0.5)


func _tube(top: float, bottom: float, shader: String, order: int) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = 1.0
	c.radial_segments = 28
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	return _add(c, shader, order)


func _add(mesh: Mesh, shader: String, order: int) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = load(shader)
	mat.render_priority = order
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _build_dust() -> void:
	var lp := LowPoly.new(3)
	lp.blob(Vector3.ZERO, Vector3.ONE * 0.30, "ffffff", 0.15, 6, 4)
	_dust_mat = ShaderMaterial.new()
	_dust_mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	_dust.mesh = lp.mesh(_dust_mat)
	_dust.amount = 46
	_dust.lifetime = 1.1
	_dust.local_coords = false
	_dust.emitting = false
	_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_dust.emission_sphere_radius = 1.6
	_dust.spread = 90.0
	_dust.flatness = 0.9
	_dust.initial_velocity_min = 5.0
	_dust.initial_velocity_max = 11.0
	_dust.damping_min = 5.0
	_dust.damping_max = 8.0
	_dust.gravity = Vector3.ZERO
	var fade := Curve.new()
	for p: Vector2 in [Vector2(0, 0.2), Vector2(0.25, 1.0), Vector2(1, 0)]:
		fade.add_point(p)
	_dust.scale_amount_curve = fade
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dust)


func dust(on: bool, at: Vector3, up: Vector3, planet: Planet) -> void:
	_dust.emitting = on
	if not on:
		return
	var d := up
	var wet := planet.shape.liquid_depth(d) > 0.0
	_dust_mat.set_shader_parameter("tint", Color(planet.data.liquid.foam if wet else planet.data.low).lightened(0.15))
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.UP).normalized()
	_dust.global_transform = Transform3D(Basis(side, up, side.cross(up)), at + up * 0.3)
	_dust.direction = Vector3(1, 0.12, 0)
