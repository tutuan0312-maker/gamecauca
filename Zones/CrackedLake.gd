class_name CrackedLake
extends HardZone
## Hành tinh Băng: mặt hồ ghép bằng các tảng băng sáu cạnh. Giẫm lên là rạn rồi vỡ, một lúc sau đóng băng lại.
## Từng đợt nứt chạy tới trước mặt người chơi. Ba tảng băng trôi lớn có đèn thì đứng vững.

const GAP := 4.3      ## khoảng cách giữa hai tảng
const WATER := -0.95
const HOLD := 1.5
const THIN := 0.65
const BERGS: Array[Vector2] = [Vector2(110, 16), Vector2(240, 17), Vector2(350, 13)]  ## góc (độ), khoảng cách

var plates := HopPads.new()

var _quake := 4.0
var _spray := Puffs.new()


func make() -> void:
	set_entry(spot(0.0, TerrainShape.LAKE + 4.5))
	var water := ShaderMaterial.new()
	water.shader = preload("res://Shaders/HoleShader.gdshader")
	disc(TerrainShape.LAKE + 0.8, WATER, water)
	for b in BERGS:
		_berg(at_deg(b, 0.45), 2.7)
		add_lamp(at_deg(b, 0.45))
	_berg(spot(0.0, 0.0, 0.6), 3.5)
	add_chest(spot(0.0, 0.0, 0.6))
	add_child(plates)
	plates.tall = 0.45
	plates.sticky = true
	plates.stuff = "stone"
	var side := gate.cross(center).normalized()
	for row in range(-7, 8):
		for col in range(-10, 11):
			var flat := Vector2((col + row * 0.5) * GAP, row * GAP * 0.866)
			var far := flat.length()
			var hold := HOLD
			var free := far < TerrainShape.LAKE - 1.0 and far > 5.4
			for b in BERGS:
				free = free and flat.distance_to(Vector2(cos(deg_to_rad(b.x)), -sin(deg_to_rad(b.x))) * b.y) > 4.6
			# Sát bờ phía lối vào thì liền nhau, càng vào trong càng nhiều chỗ trống.
			var roll := rng.randf()
			if not free or roll < 0.30 and flat.x < TerrainShape.LAKE - 7.0:
				continue
			if roll > 0.70:
				hold = THIN
			var d := (center + (gate * flat.x + side * flat.y) / ball()).normalized()
			var x := (gate - d * gate.dot(d)).normalized()
			plates.add(Transform3D(Basis(x, d, x.cross(d)), d * (ball() - 0.12)), 2.42, false, hold, Color(0.62, 0.74, 0.86) if hold == THIN else Color(0.94, 0.98, 1.0) * rng.randf_range(0.95, 1.03))
	plates.finish(_plate())
	add_child(_spray)
	_spray.setup(60, Color(0.85, 0.95, 1.0, 0.7))


## Tảng sáu cạnh khít với các tảng bên cạnh.
func _plate() -> ArrayMesh:
	var lp := LowPoly.new(8)
	var top := Color("dff1fa").srgb_to_linear()
	var wall := Color("8fc4de").srgb_to_linear()
	for i in 6:
		var a := PI / 6.0 + TAU * i / 6.0
		var b := a + TAU / 6.0
		var p1 := Vector3(cos(a), 0, sin(a))
		var p2 := Vector3(cos(b), 0, sin(b))
		var low := Vector3.DOWN * 0.42
		lp.tri(Vector3.ZERO, p1 * 0.93, p2 * 0.93, lp.vary(top), low)
		for f: Array in [[p1 * 0.93, p2 * 0.93, p1 + Vector3.DOWN * 0.07], [p2 * 0.93, p2 + Vector3.DOWN * 0.07, p1 + Vector3.DOWN * 0.07],
				[p1 + Vector3.DOWN * 0.07, p2 + Vector3.DOWN * 0.07, p1 * 0.9 + low], [p2 + Vector3.DOWN * 0.07, p2 * 0.9 + low, p1 * 0.9 + low]]:
			lp.tri(f[0], f[1], f[2], wall, low * 0.5)
	return lp.mesh()


func _berg(top: Vector3, r: float) -> void:
	var lp := LowPoly.new(rng.randi())
	lp.grad = 0.2
	lp.cone(Vector3(0, -3.6, 0), r * 0.8, r * 1.18, 2.7, 9, "7fb6d4", 0.10)
	lp.cone(Vector3(0, -0.95, 0), r * 1.18, r, 0.95, 9, "cfe8f4")
	for i in 4:
		var a := TAU * i / 4.0 + 0.6
		lp.cone(Vector3(cos(a) * r * 0.95, -0.5, sin(a) * r * 0.95), 0.55, 0.0, rng.randf_range(1.2, 2.1), 5, "b5e0f4", 0.15)
	solid(lp, upright(top, rng.randf() * TAU))


func tick(delta: float) -> void:
	plates.tick(delta, p, ease_time(), dangerous())
	_spray.step(delta, lerpf(0.25, 1.0, game.sky.day))
	if dangerous() and polar(p.global_position).y < TerrainShape.LAKE:
		_quake -= delta
		if _quake <= 0.0:
			_quake = 4.4 * ease_time()
			_run_crack(p._facing)
			for i in 1 + Rules.crowd():
				_run_crack(p._facing.rotated(p.up_direction, rng.randf_range(1.0, TAU - 1.0)))
	if inside and not opened and high(p.global_position) < WATER - 0.25 and polar(p.global_position).y < TerrainShape.LAKE:
		for i in 10:
			_spray.emit(p.global_position + p.up_direction * 0.6, TerrainShape.random_dir(rng) * 3.0 + p.up_direction * 5.0, 0.6, 0.9)
		dunk(15.0, "rơi xuống hồ băng", "Nước lạnh buốt! Quay lại chỗ an toàn")


## Vết nứt lan tới các tảng cách người chơi vài bước về phía `way`.
func _run_crack(way: Vector3) -> void:
	var ahead := p.global_position + way * 5.5
	_shake = maxf(_shake, 0.3)
	Sound.at("ice_crack", ahead, 3.0, 0.8)
	for i in plates.pads.size():
		if plates.pads[i].at.origin.distance_to(ahead) < 3.4:
			plates.crack(i)


func reset() -> void:
	super()
	plates.reset()
