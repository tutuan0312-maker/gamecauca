extends MultiMeshInstance3D
## 4000 ngôi sao trong một lần vẽ.

@export var count := 4000
@export var distance := 6000.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var quad := QuadMesh.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/StarShader.gdshader")
	mat.render_priority = -50
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = count
	var tints: Array[Color] = [Color(1, 1, 1), Color(0.75, 0.85, 1), Color(1, 0.9, 0.72), Color(1, 0.75, 0.6)]
	for i in count:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, TerrainShape.random_dir(rng) * distance))
		mm.set_instance_color(i, tints[rng.randi() % 4] * rng.randf_range(0.5, 1.0))
		mm.set_instance_custom_data(i, Color(12.0 + 34.0 * pow(rng.randf(), 5.0), rng.randf(), 0))
	multimesh = mm
	custom_aabb = AABB(Vector3.ONE * -distance, Vector3.ONE * distance * 2.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func set_brightness(value: float) -> void:
	visible = value > 0.01
	(multimesh.mesh as QuadMesh).material.set_shader_parameter("brightness", value)
