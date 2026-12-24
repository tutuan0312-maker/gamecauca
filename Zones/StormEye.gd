class_name StormEye
extends HardZone
## Hành tinh Nước: đường lá sen xoắn vào mắt bão. Lá chìm dần khi đứng lâu, bốn con cá mập tuần dưới nước.

const HOLD := 2.7
const WEAK := 1.7     ## lá vàng chìm nhanh hơn

var pads := HopPads.new()

var _rain := WeatherFx.new()


func make() -> void:
	level = 1.45  # đủ cao để sóng không phủ, đủ thấp để bước lên từ lá sen thường
	add_child(pads)
	pads.tall = 0.4
	var start := planet.shape.nearest_pad(spot(0.0, TerrainShape.ARENA + 4.0, 0.0).normalized(), 4.0)
	set_entry(start.dir * planet.floor_radius(start.dir))
	var stems := LowPoly.new(7)
	var path := spiral(30.5, 9.0, 0.150, 7.7)
	for i in path.size():
		var h := -0.45 if i == 0 else 0.25 * sin(i * 1.9)
		var at := spot(path[i].x, path[i].y, h)
		var lamp := i % 6 == 5 and lamps.size() < 3
		pads.add(upright(at, rng.randf() * TAU), 3.2 if lamp else 2.15, lamp, HOLD if i % 3 != 1 else WEAK, Color.WHITE if lamp else Color(1.0, 0.86, 0.45) if i % 3 == 1 else Color(0.78, 0.95, 0.80) * rng.randf_range(0.88, 1.05))
		_stem(stems, at, 0.34 if lamp else 0.17)
		if lamp:
			add_lamp(at)
	pads.add(upright(middle()), 4.2, true, HOLD)
	_stem(stems, middle(), 0.5)
	add_chest(middle())
	pads.finish(_leaf())
	_mesh(stems, self)
	for a: float in [1.2, 4.2, 2.7, 5.7]:
		planet.fauna.add("shark", spot(a, 16.0 if a in [1.2, 4.2] else 24.0, 0.0).normalized())
	add_child(_rain)
	_rain.setup(1500, Color(0.80, 0.90, 1.0, 0.34), 25.0, 0.55, 0.010, false)


func _stem(lp: LowPoly, at: Vector3, r: float) -> void:
	var up := at.normalized()
	lp.tube([at - up * 0.15, at - up * 1.6 + up.cross(gate) * 0.3, at - up * 5.0], r, r * 0.8, 6, "3c7a46")


## Lá sen tròn có viền cong, gân toả từ tâm.
func _leaf() -> ArrayMesh:
	var lp := LowPoly.new(6)
	lp.cone(Vector3(0, -0.16, 0), 0.55, 0.96, 0.16, 16, "5fae55")
	for i in 16:
		var a := TAU * i / 16.0
		var b := TAU * (i + 1) / 16.0
		var c := Color("4a9650" if i % 2 == 0 else "6fbd62").srgb_to_linear()
		var p1 := Vector3(cos(a), 0, sin(a))
		var p2 := Vector3(cos(b), 0, sin(b))
		lp.tri(Vector3(0, 0.02, 0), p1 * 0.92 + Vector3.UP * 0.01, p2 * 0.92 + Vector3.UP * 0.01, lp.vary(c), Vector3.DOWN)
		lp.tri(p1 * 0.90, p2 * 0.90, p1 * 1.02 + Vector3.UP * 0.12, lp.vary(c * 0.85), Vector3.DOWN)
		lp.tri(p2 * 0.90, p2 * 1.02 + Vector3.UP * 0.12, p1 * 1.02 + Vector3.UP * 0.12, lp.vary(c * 0.85), Vector3.DOWN)
	return lp.mesh()


func tick(delta: float) -> void:
	pads.tick(delta, p, ease_time(), dangerous())
	var up := p.up_direction
	var at := polar(p.global_position)
	var storm := smoothstep(6.0, 16.0, at.y) if inside else 0.0
	# Gió cuộn quanh tâm bão, đẩy nhẹ khi đang nhảy.
	var around := center.cross(p.global_position).normalized()
	if dangerous():
		p.push = around * 3.4 * storm * (0.7 + 0.3 * sin(time * 0.9)) / ease_time()
	_rain.level = move_toward(_rain.level, 0.85 * storm, delta * 0.8)
	_rain.way = (around * 0.8 - up).normalized()
	_rain.step(delta, lerpf(0.25, 0.9, game.sky.day))
	if inside and not opened and p.altitude < 0.15:
		dunk(12.0, "rơi xuống mắt bão", "Rơi xuống nước rồi! Quay lại chỗ an toàn")


func weather(sky: SkyController) -> void:
	var storm := smoothstep(6.0, 18.0, polar(p.global_position).y)
	sky.gloom = 0.7 * storm
	sky.cover = 0.55 * storm
	sky.mist = 0.008 * storm
	sky.mist_color = Color("64788a")


func reset() -> void:
	super()
	pads.reset()
