class_name SkyController
extends WorldEnvironment
## Đổi bầu trời, sương và sao theo độ cao camera và giờ trong ngày.

var air := 1.0       ## 1 = trong khí quyển, 0 = ngoài không gian
var day := 1.0
var whiteout := 0.0  ## độ trắng khi camera ở trong tầng mây

# Thời tiết, do EventDirector đặt mỗi khung hình.
var mist := 0.0      ## sương/bụi dày thêm
var mist_color := Color.WHITE
var cover := 0.0     ## 0..1, sương che kín bầu trời
var gloom := 0.0     ## 0..1, trời tối lại

var _sky: ShaderMaterial
var _nebula_a := Color("3a1a5c")
var _nebula_b := Color("123f5a")


func _ready() -> void:
	_sky = ShaderMaterial.new()
	_sky.shader = preload("res://Shaders/SkyShader.gdshader")
	var sky := Sky.new()
	sky.sky_material = _sky
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# Ánh sáng nền do WorldLight.gdshaderinc tính, để mặt đêm tối đúng chỗ.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.5
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.15
	env.fog_enabled = true
	env.fog_sky_affect = 0.0
	env.adjustment_contrast = 1.04
	# Bóng tối nhẹ ở kẽ đá, gốc cây.
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.ssao_light_affect = 0.25
	environment = env
	Settings.changed.connect(_dress)
	_dress()


## Các mục ánh sáng người chơi chọn trong trang Cài đặt.
func _dress() -> void:
	Settings.dress_air(environment, 1.12)
	environment.ssao_enabled = Settings.depth


func refresh(planet: Planet, orbit: OrbitManager) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var pos := cam.global_position
	var r := pos.length()
	var up := pos / maxf(r, 0.001)
	var cloud_r := planet.clouds.radius
	var s := up.dot(orbit.sun_dir)
	air = 1.0 - smoothstep(cloud_r - 6.0, cloud_r + 58.0, r)
	day = smoothstep(-0.12, 0.22, s)
	var sunset := smoothstep(-0.28, 0.0, s) * (1.0 - smoothstep(0.05, 0.42, s))
	_sky.set_shader_parameter("up_dir", up)
	_sky.set_shader_parameter("air", air)
	_sky.set_shader_parameter("day", day)
	_sky.set_shader_parameter("sunset", sunset)
	_sky.set_shader_parameter("spin", orbit.stars.basis.inverse())
	var d := planet.data
	var flash := planet.flash * (0.3 if Settings.calm else 1.0)
	for pair: Array in [["low", "sky_low"], ["high", "sky_high"], ["night", "night"], ["dusk", "sunset"]]:
		_sky.set_shader_parameter(pair[0], Color(d[pair[1]]))
	# Vùng trời quanh Xác Tàu có tinh vân đỏ cam.
	var red: bool = d.id == "tau"
	_nebula_a = _nebula_a.lerp(Color("c23a16") if red else Color("4a2478"), 0.01)
	_nebula_b = _nebula_b.lerp(Color("d9822b") if red else Color("145a78"), 0.01)
	_sky.set_shader_parameter("nebula_a", _nebula_a)
	_sky.set_shader_parameter("nebula_b", _nebula_b)
	RenderingServer.global_shader_parameter_set("ambient_day", Color(d.ambient) * (1.0 + flash * 1.6) * (1.0 - gloom * 0.25))
	_sky.set_shader_parameter("flash", flash * 0.35)

	var night := Color(d.night)
	var haze := night.lerp(Color(d.sky_low), day).lerp(Color(d.sunset), sunset * 0.5)
	# Sương của bão đổi màu trời; ban đêm thì sương cũng tối theo.
	var thick := clampf(cover * 1.1, 0.0, 1.0)
	haze = haze.lerp(mist_color * lerpf(0.16, 1.0, day) * (1.0 - gloom * 0.35), thick)
	environment.fog_light_color = haze.lerp(Color.WHITE, flash * 0.25)
	environment.fog_density = (d.fog + mist) * air
	environment.fog_sky_affect = cover * air
	orbit.sun.light.light_energy = lerpf(1.35, 1.35 * d.sun, air) * (1.0 - gloom * 0.75 * air)
	orbit.stars.set_brightness(1.0 - air * day)

	# Phía trên mỏng hơn phía dưới, để đứng trên đảo mây vẫn nhìn rõ.
	whiteout = 1.0 - smoothstep(3.0, 9.0 if r > cloud_r else 20.0, absf(r - cloud_r))
	# Bóng đổ chỉ cần ở gần mặt đất; lên cao thì nới xa ra.
	var height := maxf(r - planet.radius, 0.0)
	orbit.sun.light.shadow_enabled = Settings.shadows > 0
	orbit.sun.light.directional_shadow_max_distance = clampf(110.0 + height * 2.0, 110.0, 420.0)
