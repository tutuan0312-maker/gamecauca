class_name Crater
extends HardZone
## Hành tinh Lửa: vòng trụ bazan trong lòng miệng núi lửa. Dung nham dâng rồi rút theo từng đợt,
## chỉ trụ có đèn là đủ cao; phải đi hết đoạn giữa hai đèn trong lúc dung nham rút. Bom lửa rơi vào vòng đỏ.

const GATE := 4.7      ## độ cao khe vào so với nền, cao hơn đỉnh dung nham
const LOW := -1.6
const PEAK := 3.5
const CALM := 9.5      ## dung nham nằm im bao lâu lúc đầu
const RISE := 3.0
const STAY := 1.8
const DROP := 2.6
const TOP := 4.3       ## đỉnh các trụ có đèn
const DIP: Array[float] = [3.3, 2.1, 1.0, 2.0, 3.1]  ## độ cao các trụ giữa hai đèn
const STOPS: Array[Vector2] = [Vector2(98, 15.5), Vector2(208, 15.5), Vector2(318, 15.5)]

var tide := LOW

var _t := 0.0
var heat_now := 0.0    ## dung nham đang sôi mạnh chừng nào, 0..1
var _lava: MeshInstance3D
var _mat := ShaderMaterial.new()
var _light := OmniLight3D.new()
var _smoke := Puffs.new()


func make() -> void:
	set_entry(spot(0.0, 26.0))
	cry = "fire_fly"
	crash = "fire_hit"
	_mat.shader = preload("res://Shaders/LavaShader.gdshader")
	_lava = disc(26.5, 0.0, _mat)
	var from := Vector2(deg_to_rad(-6.0), 23.0)  # trụ đầu gần lối vào, đi bộ lấy đà cũng tới
	for stop in STOPS:
		var to := Vector2(deg_to_rad(stop.x), stop.y)
		for i in DIP.size():
			var k := from.lerp(to, (i + 1.0) / (DIP.size() + 1.0))
			_pillar(spot(k.x, k.y, DIP[i]), 1.55)
		_pillar(spot(to.x, to.y, TOP), 2.4)
		add_lamp(spot(to.x, to.y, TOP))
		from = to
	_pillar(spot(from.x, 10.4, 3.2), 1.5)
	_pillar(spot(from.x + 0.2, 5.9, 3.9), 1.3)
	_pillar(spot(0.0, 0.0, 4.6), 2.9)
	add_chest(spot(0.0, 0.0, 4.6))
	_light.light_color = Color("ff8a3c")
	_light.omni_range = 34.0
	_light.light_energy = 1.6
	add_child(_light)
	add_child(_smoke)
	_smoke.setup(60, Color(1.0, 0.42, 0.10, 0.8), 1.2)
	var ball_lp := LowPoly.new(3)
	ball_lp.glow = 0.9
	ball_lp.blob(Vector3.ZERO, Vector3.ONE * 0.8, "ff8a24", 0.2, 8, 6)
	_shot.mesh = ball_lp.mesh(AnimalForms.material())


## Trụ bazan: bó cột sáu cạnh cao thấp lệch nhau, mặt trên phẳng.
func _pillar(top: Vector3, r: float) -> void:
	var lp := LowPoly.new(rng.randi())
	var deep := 9.5
	lp.cone(Vector3(0, -deep, 0), r * 1.25, r, deep, 7, "4a3a3c")
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf()
		lp.cone(Vector3(cos(a) * r * 0.95, -deep, sin(a) * r * 0.95), r * 0.42, r * 0.36, deep - rng.randf_range(0.5, 2.2), 6, "3a2c30")
	solid(lp, upright(top, rng.randf() * TAU))


func tick(delta: float) -> void:
	_flow(delta)
	bombard(delta, 5.0, 2.5, 1 + Rules.crowd())
	var at := polar(p.global_position)
	if inside and not opened and at.y < 25.0 and high(p.global_position) < tide + 0.12:
		for i in 12:
			_smoke.emit(p.global_position + p.up_direction * 0.5, TerrainShape.random_dir(rng) * 3.0 + p.up_direction * 6.0, 0.5, 0.9)
		dunk(22.0, "rơi xuống dung nham", "Nóng quá! Quay lại chỗ an toàn")


func _flow(delta: float) -> void:
	var calm_time := (CALM - 0.5 * lit) * ease_time()  # càng vào sâu dung nham dâng càng dày
	var heat := 0.0
	alarm = ""
	if dangerous():
		if _t < calm_time - 2.5 and _t + delta >= calm_time - 2.5:
			Sound.play("alarm")
			Sound.play("noise_low")
		_t += delta
		Sound.keep("quake", heat_now * 0.7)
		if _t < calm_time:
			tide = LOW
			heat = smoothstep(calm_time - 2.5, calm_time, _t)
			if heat > 0.0:
				alarm = "Dung nham sắp dâng!"
				_shake = maxf(_shake, 0.16)
		elif _t < calm_time + RISE:
			tide = lerpf(LOW, PEAK, smoothstep(0.0, 1.0, (_t - calm_time) / RISE))
			heat = 1.0
			alarm = "Dung nham đang dâng, đứng yên trên trụ có đèn"
		elif _t < calm_time + RISE + STAY:
			tide = PEAK
			heat = 0.7
			alarm = "Dung nham đang dâng, đứng yên trên trụ có đèn"
		else:
			tide = lerpf(PEAK, LOW, smoothstep(0.0, 1.0, (_t - calm_time - RISE - STAY) / DROP))
			heat = 0.2
			if _t > calm_time + RISE + STAY + DROP:
				_t = 0.0
	else:
		_t = 0.0
		tide = move_toward(tide, LOW, delta * 2.0)
	heat_now = heat
	_lava.position = center * tide
	_mat.set_shader_parameter("heat", heat)
	_light.position = center * (ball() + tide + 5.0)
	_light.light_energy = 1.6 + heat * 1.4
	if rng.randf() < delta * (6.0 + 20.0 * heat):
		_smoke.emit(spot(rng.randf() * TAU, 22.0 * sqrt(rng.randf()), tide + 0.3), center * rng.randf_range(2.0, 5.0), rng.randf_range(0.12, 0.35), 1.2)
	_smoke.step(delta, 1.0)


## Bom kèm rơi xuống hồ dung nham quanh người.
func aside() -> Vector3:
	var at := polar(p.global_position)
	return spot(at.x + rng.randf_range(-0.5, 0.5), clampf(at.y + rng.randf_range(-7.0, 7.0), 4.0, 23.0), maxf(tide, LOW) + 0.4)


func landed(was_hit: bool, out: Vector3) -> void:
	_shot.visible = false
	_flash.light_color = Color("ff9a4a")
	_flash.light_energy = 7.0
	_shake = maxf(_shake, 0.35)
	for i in 14:
		_smoke.emit(_mark.center + p.up_direction * 0.4, TerrainShape.random_dir(rng) * 5.0 + p.up_direction * 4.0, rng.randf_range(0.3, 0.8), 0.8)
	if was_hit:
		harm(18.0, "trúng bom lửa", out * 3.0 + p.up_direction * 4.0)
