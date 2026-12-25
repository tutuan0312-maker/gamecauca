class_name WeatherEvent
extends WorldEvent
## Bão cát, bão tuyết, tuyết rơi, sương mù, mưa giông, mưa nhẹ rồi cầu vồng.
## count/tint/speed/long/wide/flake: hạt bay; tilt: gió thổi ngang bao nhiêu (0 = rơi thẳng).
## mist/cover/gloom: sương dày, che trời, tối trời. slow/push/shake: tác động lên người chơi. sting: bão làm mất máu dần, là tên để báo. screen: hiệu ứng trên kính.

const LOOKS := {
	"sandstorm": {count = 3400, tint = "f0c078", alpha = 0.55, speed = 27.0, long = 0.55, wide = 0.016, flake = false, tilt = 0.97,
		mist = 0.034, color = "d9a462", cover = 0.94, gloom = 0.45, slow = 0.58, push = 13.0, shake = 0.14, screen = {dust = 0.85}, thunder = true, sting = "bão cát"},
	"blizzard": {count = 4200, tint = "ffffff", alpha = 0.95, speed = 21.0, long = 0.0, wide = 0.045, flake = true, tilt = 0.93,
		mist = 0.046, color = "dbe7f2", cover = 0.95, gloom = 0.45, slow = 0.50, push = 10.0, shake = 0.12, screen = {frost = 0.95}, thunder = true, sting = "bão tuyết"},
	"snowfall": {count = 3600, tint = "ffffff", alpha = 0.95, speed = 2.4, long = 0.0, wide = 0.055, flake = true, tilt = 0.25,
		mist = 0.010, color = "d6e4f0", cover = 0.60, gloom = 0.25, slow = 0.78, push = 0.0, shake = 0.0, screen = {frost = 0.36}},
	"fog": {count = 260, tint = "c9b8e6", alpha = 0.30, speed = 1.2, long = 0.0, wide = 0.05, flake = true, tilt = 0.95,
		mist = 0.075, color = "8b7d9c", cover = 0.97, gloom = 0.55, slow = 0.72, push = 0.0, shake = 0.0, screen = {blur = 0.95}, thunder = true, lost = 1.0},
	"rain": {count = 5200, tint = "cfe6f5", alpha = 0.42, speed = 25.0, long = 0.75, wide = 0.0085, flake = false, tilt = 0.20,
		mist = 0.012, color = "71899a", cover = 0.80, gloom = 0.60, slow = 0.82, push = 3.0, shake = 0.0, screen = {drops = 1.0}, thunder = true},
	"drizzle": {count = 2600, tint = "dff0fa", alpha = 0.32, speed = 17.0, long = 0.42, wide = 0.007, flake = false, tilt = 0.08,
		mist = 0.004, color = "a9c3d3", cover = 0.35, gloom = 0.20, slow = 1.0, push = 0.0, shake = 0.0, screen = {drops = 0.55}, rainbow = true},
}
const DRY := 28.0  ## mưa nhẹ tạnh sau bao nhiêu giây, rồi tới cầu vồng

var sheltered := 0.0  ## 0..1, đang nấp gió

var _look := {}
var _fx := WeatherFx.new()
var _storm: Storm
var _bow: MeshInstance3D
var _blow := 0.0


func begin() -> void:
	_look = LOOKS[d.kind]
	_blow = rng.randf() * TAU
	_fx.setup(_look.count, Color(Color(_look.tint), _look.alpha), _look.speed, _look.long, _look.wide, _look.flake)
	add_child(_fx)
	if _look.has("thunder"):
		_storm = Storm.new()
		_storm.gap = Vector2(5.0, 10.0) / (1.0 + 0.6 * Rules.crowd())
		_storm.tint = Color(2.4, 2.7, 3.2)
		_storm.struck.connect(func(_at: Vector3) -> void: d.jolt(0.35))
		planet.add_child(_storm)


func _exit_tree() -> void:
	if _storm and is_instance_valid(_storm):
		_storm.queue_free()


## Hướng gió, luôn nằm ngang tại chỗ người chơi và đổi hướng rất chậm.
func wind() -> Vector3:
	var up := p.global_position.normalized()
	return up.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(up, _blow + sin(time * 0.13) * 0.5)


func run(delta: float, level: float, _active: bool) -> void:
	var up := p.global_position.normalized()
	var side := wind()
	var k := level
	if _look.has("rainbow"):
		k *= smoothstep(DRY + 5.0, DRY, time)
		_rainbow()
	_fx.way = (side * _look.tilt - up * (1.0 - _look.tilt * 0.9)).normalized()
	_fx.level = k * d.near
	_fx.step(delta, light())
	var gust := 0.8 + 0.2 * sin(time * 1.7) * sin(time * 0.6 + 1.0)
	game.sky.mist = _look.mist * k * gust * d.near
	game.sky.mist_color = Color(_look.color)
	game.sky.cover = _look.cover * k * d.near
	game.sky.gloom = _look.gloom * k * d.near

	# Có đá, cây hay bia mộ chắn phía gió thổi tới thì đỡ hẳn.
	var hidden := 0.0
	if _look.push > 5.0:
		var chest := p.global_position + up * 1.1
		var ray := PhysicsRayQueryParameters3D.create(chest, chest - side * 9.0, 7, [p.get_rid()])
		hidden = float(not p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty())
	sheltered = lerpf(sheltered, hidden, 1.0 - exp(-3.0 * delta))
	var felt := k * d.touch * (1.0 - 0.85 * sheltered)
	p.slow = lerpf(1.0, _look.slow, felt)
	if _look.has("sting") and felt > 0.3:
		d.harm(felt * delta, _look.sting, false)  # không nấp thì mất khoảng 1 máu mỗi giây
	p.push = side * _look.push * felt * gust * (1.0 - d.haven)  # trong làng gió không đẩy ai ra khỏi cổng
	p.shake = maxf(p.shake, _look.shake * felt * gust)
	d.fx.set_look(Color("d9a865"), light())
	for key: String in _look.screen:
		var amount: float = _look.screen[key]
		if key == "blur":
			# Lúc mờ lúc tỏ như đang mơ; bật giảm rung/chớp thì mờ nhẹ thôi.
			amount *= (0.78 + 0.22 * sin(time * 0.8)) * (0.55 if Settings.calm else 1.0)
		d.screen(key, amount * k * (1.0 - 0.5 * sheltered))
	if _look.has("lost"):
		game.hud.minimap.signal_lost = k * d.near


## Cầu vồng đứng ở phía đối diện mặt trời. Ban đêm thì không có.
func _rainbow() -> void:
	if _bow == null and time > DRY - 4.0:
		var up := p.global_position.normalized()
		var away := -(planet.sun_dir - up * planet.sun_dir.dot(up))
		away = away.normalized() if away.length() > 0.05 else p.look_direction()
		away = (away - up * away.dot(up)).normalized()
		var right := away.cross(up)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 64:
			var a := PI * i / 64.0
			var b := PI * (i + 1) / 64.0
			for c: Array in [[a, 0.0], [b, 0.0], [a, 1.0], [b, 0.0], [b, 1.0], [a, 1.0]]:
				st.set_uv(Vector2(c[0] / PI, c[1]))
				st.add_vertex((right * cos(c[0]) + up * sin(c[0])) * lerpf(96.0, 112.0, c[1]))
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://Shaders/RainbowShader.gdshader")
		mat.render_priority = 20  # vẽ sau mây, không thì mây che mất
		_bow = MeshInstance3D.new()
		_bow.mesh = st.commit()
		_bow.material_override = mat
		_bow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_bow)
		Sound.play("shine")
		_bow.global_position = up * (planet.radius - 26.0) + away * 165.0
		d.fx.say("CẦU VỒNG", "Nhìn về phía đối diện mặt trời", 5.0)
	if _bow:
		var power := smoothstep(DRY - 4.0, DRY + 5.0, time) * smoothstep(0.0, 0.25, d.level)
		_bow.material_override.set_shader_parameter("power", power * game.sky.day)
