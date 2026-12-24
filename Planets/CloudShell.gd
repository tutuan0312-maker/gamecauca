class_name CloudShell
extends Node3D
## Vỏ mây nhiều tầng bọc quanh hành tinh + quầng khí quyển.

const NOISE_SIZE := 64

var altitude := 72.0
var layers := 5
var layer_gap := 2.4
var drift_speed := 0.006  ## radian/giây
var atmosphere_height := 135.0
var threshold := 0.5

static var _images: Array[Image] = []   ## noise dùng chung cho mọi hành tinh
static var _texture: ImageTexture3D

var radius := 0.0          ## bán kính giữa tầng mây
var surface_radius := 0.0  ## mặt trên của biển mây, nơi phao nổi

var _materials: Array[ShaderMaterial] = []
var _puffs: MultiMeshInstance3D
var _air: ShaderMaterial
var _drift := 0.0


static func noise_texture() -> ImageTexture3D:
	if _texture == null:
		var noise := FastNoiseLite.new()
		noise.seed = 21
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = 0.045
		noise.fractal_octaves = 4
		_images = noise.get_seamless_image_3d(NOISE_SIZE, NOISE_SIZE, NOISE_SIZE)
		var tex := ImageTexture3D.new()
		tex.create(_images[0].get_format(), NOISE_SIZE, NOISE_SIZE, NOISE_SIZE, false, _images)
		_texture = tex
	return _texture


func build(planet_radius: float, look: Dictionary) -> void:
	radius = planet_radius + altitude + layer_gap * (layers - 1) * 0.5
	surface_radius = planet_radius + altitude + layer_gap * (layers - 1)
	noise_texture()
	threshold = _threshold_for(look.cover)

	for i in layers:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://Shaders/CloudShader.gdshader")
		mat.set_shader_parameter("lit_color", Color(look.lit))
		mat.set_shader_parameter("shade_color", Color(look.shade))
		mat.set_shader_parameter("threshold", threshold)
		mat.set_shader_parameter("layer", float(i) / maxi(layers - 1, 1))
		mat.set_shader_parameter("opacity", 0.90 if i == 0 else 0.62)
		_materials.append(mat)
		_add_sphere(planet_radius + altitude + i * layer_gap, mat)

	_air = ShaderMaterial.new()
	_air.shader = preload("res://Shaders/AtmosphereShader.gdshader")
	_air.render_priority = -10
	_air.set_shader_parameter("inner_radius", radius)
	_air.set_shader_parameter("outer_radius", planet_radius + atmosphere_height)
	_air.set_shader_parameter("tint", Color(look.air))
	_add_sphere(planet_radius + atmosphere_height, _air)
	_add_puffs(look)


## Giữ mây luôn dày quanh các đảo câu cá.
func set_spots(dirs: PackedVector3Array) -> void:
	var all := _materials.duplicate()
	all.append(_puffs.multimesh.mesh.surface_get_material(0))
	for mat: ShaderMaterial in all:
		mat.set_shader_parameter("spots", dirs)
		mat.set_shader_parameter("spot_count", dirs.size())


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _materials.is_empty():
		return
	_drift += drift_speed * delta
	_puffs.rotation.y = -_drift
	RenderingServer.global_shader_parameter_set("cloud_info", Vector4(threshold, _drift, radius, 0.55))
	var r := cam.global_position.length()
	var below := 1.0 - smoothstep(radius - 25.0, radius - 4.0, r)
	# Đứng trên đảo thì mây trước mặt phải đặc; chỉ tan khi camera ở trong mây.
	var near_fade := lerpf(34.0, 2.0, smoothstep(5.0, 9.5, r - radius))
	for i in _materials.size():
		var mat := _materials[i]
		mat.set_shader_parameter("near_fade", near_fade)
		mat.set_shader_parameter("drift", _drift)
		mat.set_shader_parameter("below", below)
		# Vẽ tầng xa trước, tầng gần sau.
		var priority := i if r > radius else _materials.size() - 1 - i
		if mat.render_priority != priority:
			mat.render_priority = priority
	_puffs.multimesh.mesh.surface_get_material(0).set_shader_parameter("below", below)
	_air.set_shader_parameter("strength", smoothstep(radius, radius + 90.0, r) * 1.1)


func _add_sphere(r: float, mat: Material) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 128
	s.rings = 64
	s.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Cụm mây low-poly, chỉ mọc ở những chỗ mây dày.
func _add_puffs(look: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var lp := LowPoly.new(30)
	lp.blob(Vector3.ZERO, Vector3(7.0, 2.6, 5.5), "ffffff", 0.10, 9, 5)
	lp.blob(Vector3(5.0, -0.3, 1.5), Vector3(4.5, 1.9, 3.8), "ffffff", 0.10, 8, 4)
	lp.blob(Vector3(-5.2, -0.2, -1.0), Vector3(4.8, 1.8, 4.0), "ffffff", 0.10, 8, 4)
	lp.blob(Vector3(0.8, 1.7, -0.5), Vector3(4.0, 2.2, 3.5), "ffffff", 0.10, 8, 4)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PuffShader.gdshader")
	mat.render_priority = 10
	mat.set_shader_parameter("lit_color", Color(look.lit))
	mat.set_shader_parameter("shade_color", Color(look.shade))
	var puff_count: int = look.puffs
	var spots: Array[Transform3D] = []
	for i in puff_count * 40:
		if spots.size() >= puff_count:
			break
		var d := TerrainShape.random_dir(rng)
		if _field(d) < threshold + 0.10 or absf(d.y) > 0.999:
			continue
		var b := Basis(Quaternion(Vector3.UP, d)) * Basis(Vector3.UP, rng.randf() * TAU)
		b = b * Basis.from_scale(Vector3.ONE * rng.randf_range(0.6, 1.5))
		spots.append(Transform3D(b, d * (radius + rng.randf_range(-3.0, 7.0))))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lp.mesh(mat)
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	_puffs = MultiMeshInstance3D.new()
	_puffs.multimesh = mm
	_puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_puffs)


## Tìm ngưỡng noise sao cho đúng `amount` phần mặt cầu có mây.
func _threshold_for(amount: float) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var values := PackedFloat32Array()
	for i in 6000:
		values.append(_field(TerrainShape.random_dir(rng)))
	values.sort()
	# -0.02 bù cho mép mây mờ dần trong shader.
	return values[clampi(int((1.0 - amount) * values.size()), 0, values.size() - 1)] - 0.02


## Bản CPU của field() trong CloudShader (tại drift = 0).
func _field(d: Vector3) -> float:
	return _sample(d * 0.62) * 0.58 + _sample(d * 1.45 + Vector3.ONE * 0.37) * 0.30 + _sample(d * 3.6 + Vector3.ONE * 0.71) * 0.12


func _sample(uvw: Vector3) -> float:
	var p := uvw * NOISE_SIZE
	return _images[posmod(floori(p.z), NOISE_SIZE)].get_pixel(posmod(floori(p.x), NOISE_SIZE), posmod(floori(p.y), NOISE_SIZE)).r
