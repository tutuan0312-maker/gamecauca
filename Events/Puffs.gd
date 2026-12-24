class_name Puffs
extends MultiMeshInstance3D
## Cuộn khói, bụi, tuyết mềm. Gọi emit() để thả một cuộn, step() mỗi khung hình.

var drag := 0.8
var grow := 1.6   ## lúc tan thì to gấp mấy lần lúc sinh ra

var _pos := PackedVector3Array()
var _vel := PackedVector3Array()
var _size := PackedFloat32Array()
var _age := PackedFloat32Array()
var _life := PackedFloat32Array()
var _seed := PackedFloat32Array()
var _next := 0
var _mat := ShaderMaterial.new()


## foggy = false: không chìm vào sương, dùng cho cột khói nhìn từ rất xa.
func setup(count: int, tint: Color, glow := 0.0, foggy := true) -> void:
	_mat.shader = preload("res://Shaders/SoftShader.gdshader")
	if not foggy:
		_mat.shader = _mat.shader.duplicate()
		_mat.shader.code = _mat.shader.code.replace("shadows_disabled;", "shadows_disabled, fog_disabled;")
	_mat.set_shader_parameter("tint", tint)
	_mat.set_shader_parameter("glow", glow)
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.material = _mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = count
	multimesh = mm
	custom_aabb = AABB(Vector3.ONE * -700.0, Vector3.ONE * 1400.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	for i in count:
		_pos.append(Vector3.ZERO)
		_vel.append(Vector3.ZERO)
		_size.append(0.001)
		_age.append(1.0)
		_life.append(0.0)
		_seed.append(fposmod(i * 0.618, 1.0))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))


func emit(at: Vector3, velocity: Vector3, size: float, life: float) -> void:
	_pos[_next] = at
	_vel[_next] = velocity
	_size[_next] = size
	_age[_next] = 0.0
	_life[_next] = life
	_next = (_next + 1) % _pos.size()


func step(delta: float, bright: float) -> void:
	_mat.set_shader_parameter("bright", bright)
	var slow := exp(-drag * delta)
	for i in _pos.size():
		if _age[i] >= _life[i]:
			if _life[i] > 0.0:
				_life[i] = 0.0
				multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))
			continue
		_age[i] += delta
		_vel[i] *= slow
		_pos[i] += _vel[i] * delta
		var k := clampf(_age[i] / _life[i], 0.0, 1.0)
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * _size[i] * lerpf(1.0, grow, k)), _pos[i]))
		multimesh.set_instance_custom_data(i, Color(_seed[i], smoothstep(0.0, 0.12, k) * smoothstep(1.0, 0.45, k), 0, 0))
