class_name StormIsle
extends HardZone
## Verdant: vòng đảo mây xoáy trong cơn bão trên tầng mây. Mây tan khi đứng lâu, sét đánh vào vòng đỏ,
## gió giật đẩy người đang nhảy lệch hướng.

const GUST := 5.0
const HOLD := 2.5

var pads := HopPads.new()
var wind := Vector3.ZERO

var _rain := WeatherFx.new()
var _wisps := Puffs.new()
var _gust := 0.0


func make() -> void:
	level = planet.clouds.surface_radius - planet.radius + 4.0
	center = _free_sky()
	gate = center.cross(TerrainShape.random_dir(rng)).normalized()
	add_child(pads)
	pads.thick = 2.2
	pads.stuff = "cloud"
	crash = "bolt"
	var dark := Color(0.62, 0.65, 0.76)
	var start := spot(0.0, 40.5, 0.0)
	set_entry(start)
	pads.add(upright(start), 4.6, true, HOLD, Color(0.95, 0.96, 1.0))
	var path := spiral(31.5, 9.5, 0.155, 7.2)
	for i in path.size():
		var at := spot(path[i].x, path[i].y, 0.35 * sin(i * 1.7))
		var lamp := i % 6 == 5 and lamps.size() < 3
		pads.add(upright(at, rng.randf() * TAU), 3.1 if lamp else 1.95, lamp, HOLD, Color(0.86, 0.88, 0.96) if lamp else dark * rng.randf_range(0.9, 1.08))
		if lamp:
			add_lamp(at)
	pads.add(upright(middle()), 4.4, true, HOLD, Color(0.95, 0.96, 1.0))
	add_chest(middle())
	pads.finish(_cloud())
	add_child(_rain)
	_rain.setup(1500, Color(0.80, 0.88, 1.0, 0.32), 27.0, 0.55, 0.010, false)
	add_child(_wisps)
	_wisps.setup(70, Color(0.80, 0.84, 0.95, 0.42))
	_shot.mesh = _bolt_mesh()


## Vùng trời trống: xa mọi đảo câu cá nhưng không quá xa chỗ xuất phát.
func _free_sky() -> Vector3:
	var best := Vector3.UP
	var top := -INF
	for i in 400:
		var d := TerrainShape.random_dir(rng)
		var gap := 9.0
		for island in planet.islands:
			gap = minf(gap, d.angle_to(island.position))
		var score := minf(gap, 0.42) * 4.0 - d.angle_to(planet.spawn_dir) * 0.3
		if score > top and d.angle_to(planet.spawn_dir) > 0.35:
			top = score
			best = d
	return best


func _cloud() -> ArrayMesh:
	var lp := LowPoly.new(4)
	lp.grad = 0.22
	lp.cone(Vector3(0, -0.26, 0), 0.92, 0.97, 0.26, 12, "f4f5fb")
	for i in 8:
		var a := TAU * i / 8.0
		lp.blob(Vector3(cos(a) * 0.70, -0.24, sin(a) * 0.70), Vector3(0.34, 0.20, 0.34), "eceef7", 0.10, 7, 4)
	lp.blob(Vector3(0, -0.36, 0), Vector3(0.72, 0.30, 0.72), "dfe2ef", 0.12, 9, 4)
	return lp.mesh()


static func _bolt_mesh() -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(2.4, 2.8, 3.4)
	mat.disable_fog = true
	var lp := LowPoly.new(12)
	var pts: Array = []
	for i in 9:
		pts.append(Vector3(lp.rng.randf_range(-1.6, 1.6), 0, lp.rng.randf_range(-1.6, 1.6)) * float(i > 0) + Vector3.UP * i * 5.0)
	lp.tube(pts, 0.10, 0.30, 4, "ffffff")
	return lp.mesh(mat)


func tick(delta: float) -> void:
	pads.tick(delta, p, ease_time(), dangerous())
	bombard(delta, 4.6, 2.7, 1 + Rules.crowd())
	_blow(delta)
	if inside and not opened and high(p.global_position) < -6.0:
		dunk(12.0, "rơi khỏi đảo mây bão", "Rơi xuyên mây rồi! Quay lại chỗ an toàn")


## Gió nổi lên rồi thổi hơn hai giây; vệt mây bay cho thấy hướng gió.
func _blow(delta: float) -> void:
	_gust += delta
	var up := p.up_direction
	if _gust > 6.5 * ease_time():
		_gust = 0.0
		wind = up.cross(TerrainShape.random_dir(rng)).normalized()
		if inside:
			Sound.play("gust")
	var k := smoothstep(0.8, 1.5, _gust) * smoothstep(3.8, 3.1, _gust)
	alarm = "Gió đang nổi lên" if inside and _gust < 3.4 and wind != Vector3.ZERO else ""
	if dangerous():
		p.push = wind * GUST * k / ease_time()
	if inside and _gust < 3.6 and rng.randf() < delta * 26.0:
		var side := wind.cross(up)
		_wisps.emit(p.global_position - wind * 9.0 + side * rng.randf_range(-7.0, 7.0) + up * rng.randf_range(-0.5, 3.5), wind * rng.randf_range(11.0, 17.0), rng.randf_range(0.25, 0.7), 1.3)
	var bright := lerpf(0.25, 0.9, game.sky.day)
	_wisps.step(delta, bright)
	_rain.level = move_toward(_rain.level, 0.75 if inside else 0.0, delta * 0.8)
	_rain.way = (wind * (0.25 + 0.6 * k) - up).normalized()
	_rain.step(delta, bright)


func weather(sky: SkyController) -> void:
	sky.gloom = 0.75
	sky.cover = 0.72
	sky.mist = 0.004
	sky.mist_color = Color("4a5168")


## Sét đánh kèm vào các bệ mây gần đó.
func aside() -> Vector3:
	var near: Array[Vector3] = []
	for pad in pads.pads:
		var far: float = pad.at.origin.distance_to(p.global_position)
		if far > 4.0 and far < 17.0 and pad.gone < 0.0:
			near.append(pad.at.origin)
	return near[rng.randi() % near.size()] if not near.is_empty() else Vector3.ZERO


func fall_look(_k: float, _up: Vector3) -> void:
	_shot.visible = _bolt > 0.0


func landed(was_hit: bool, out: Vector3) -> void:
	_bolt = 0.28
	_shot.visible = true
	_shot.global_transform = upright(_mark.center, rng.randf() * TAU)
	_flash.light_color = Color("cfe0ff")
	_flash.light_energy = 9.0
	_shake = maxf(_shake, 0.35)
	if was_hit:
		harm(20.0, "trúng sét", out * 4.0 + p.up_direction * 4.0)


func reset() -> void:
	super()
	pads.reset()
