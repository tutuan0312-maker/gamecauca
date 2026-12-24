class_name WeatherFx
extends MultiMeshInstance3D
## Mưa, tuyết, cát, tàn lửa bay quanh camera. Hạt lặp vòng trong shader nên không tốn CPU.

var level := 0.0        ## 0..1, độ dày đang hiện
var speed := 10.0
var way := Vector3.DOWN ## hướng bay

var _travel := Vector3.ZERO
var _mat := ShaderMaterial.new()
var _tint := Color.WHITE
var _last := 0          ## khung hình gần nhất còn được gọi step()


func setup(count: int, tint: Color, p_speed: float, long: float, wide: float, flake: bool, reach := 15.0) -> void:
	speed = p_speed
	_tint = tint
	_mat.shader = preload("res://Shaders/WeatherShader.gdshader")
	_mat.set_shader_parameter("long", long)
	_mat.set_shader_parameter("wide", wide)
	_mat.set_shader_parameter("flake", 1.0 if flake else 0.0)
	_mat.set_shader_parameter("reach", reach)
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.material = _mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var data := PackedFloat32Array()
	for i in count:
		data.append_array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, rng.randf(), rng.randf(), rng.randf(), rng.randf()])
	mm.buffer = data
	multimesh = mm
	custom_aabb = AABB(Vector3.ONE * -700.0, Vector3.ONE * 1400.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true


## Nơi gọi mưa ngừng chạy (người chơi đã đi xa) thì tắt hẳn, không để hạt đứng im giữa trời.
func _process(_delta: float) -> void:
	if visible and Engine.get_process_frames() - _last > 2:
		level = 0.0
		hide()


func step(delta: float, bright: float) -> void:
	_last = Engine.get_process_frames()
	visible = level > 0.01
	_travel += way * speed * delta
	_mat.set_shader_parameter("travel", _travel)
	_mat.set_shader_parameter("way", way)
	_mat.set_shader_parameter("bright", bright)
	_mat.set_shader_parameter("tint", Color(_tint, _tint.a * minf(level * 1.5, 1.0)))
	multimesh.visible_instance_count = int(multimesh.instance_count * clampf(level, 0.0, 1.0))
