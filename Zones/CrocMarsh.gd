class_name CrocMarsh
extends HardZone
## Nghĩa địa Bùn: đầm sương có mười ba con cá sấu ngủ lim dim. Chúng nghe tiếng chạy, nhảy và cành khô gãy.

const CROCS: Array[Vector2] = [Vector2(35, 17), Vector2(58, 27), Vector2(104, 13), Vector2(132, 25), Vector2(168, 13), Vector2(214, 15), Vector2(236, 27), Vector2(278, 10), Vector2(328, 25), Vector2(78, 32), Vector2(150, 19), Vector2(252, 20), Vector2(345, 14)]
const LAMPS: Array[Vector2] = [Vector2(82, 22), Vector2(190, 25), Vector2(300, 19)]
const TWIGS := 36

var twigs: Array[Dictionary] = []   ## {at, node, broken}


func make() -> void:
	set_entry(spot(0.0, 36.5))
	for a in LAMPS:
		_mound(at_deg(a), 2.4)
		add_lamp(at_deg(a) + at_deg(a).normalized() * 0.35)
	_mound(spot(0.0, 0.0), 3.0)
	add_chest(spot(0.0, 0.0) + center * 0.35)
	for a in CROCS:
		planet.fauna.add("croc", at_deg(a).normalized())
	for i in 200:
		var a := Vector2(rng.randf() * TAU, 30.0 * sqrt(rng.randf()) + 1.0)
		var at := spot(a.x, a.y)
		var free := twigs.size() < TWIGS and at.distance_to(chest.at) > 5.0
		for l in lamps:
			free = free and at.distance_to(l.at) > 4.0
		for t in twigs:
			free = free and at.distance_to(t.at) > 4.2
		if free:
			twigs.append({at = at, node = _twig(at), broken = false})
	_reeds()


func _mound(at: Vector3, r: float) -> void:
	var lp := LowPoly.new(rng.randi())
	lp.cone(Vector3(0, -0.8, 0), r * 1.35, r, 1.15, 9, "5d5648", 0.06)
	solid(lp, upright(at, rng.randf() * TAU))


## Đống cành khô nhạt màu, nhìn kỹ là thấy.
func _twig(at: Vector3) -> Node3D:
	var lp := LowPoly.new(rng.randi())
	for i in 6:
		var a := rng.randf() * TAU
		var out := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.55, 0.95)
		var mid := Vector3(rng.randf_range(-0.2, 0.2), 0.10 + i * 0.03, rng.randf_range(-0.2, 0.2))
		lp.tube([mid - out, mid + Vector3.UP * 0.05, mid + out], 0.055, 0.02, 5, "c9b796")
	var mi := _mesh(lp, self)
	mi.transform = upright(at)
	return mi


func _reeds() -> void:
	var lp := LowPoly.new(21)
	for i in 90:
		var a := Vector2(rng.randf() * TAU, rng.randf_range(5.0, 33.0))
		var at := spot(a.x, a.y)
		var up := at.normalized()
		for k in 5:
			var foot := at + up.cross(TerrainShape.random_dir(rng)) * rng.randf_range(0.1, 0.5) - up * 0.1
			lp.blade(foot, foot + up * rng.randf_range(0.8, 1.7) + up.cross(TerrainShape.random_dir(rng)) * 0.35, 0.05, "6f7452" if k % 2 == 0 else "565f48")
	_mesh(lp, self)


func tick(_delta: float) -> void:
	alarm = ""
	if not inside:
		return
	for t in twigs:
		if not t.broken and p.is_on_floor() and p.velocity.length() > 1.0 and p.global_position.distance_to(t.at) < 1.05 and dangerous():
			t.broken = true
			Sound.at("twig", t.at)
			t.node.scale = Vector3(1.0, 0.35, 1.0)
			planet.fauna.noise = 1.6
			p.say("Rắc! Bạn giẫm gãy cành khô")
	if dangerous():
		for one in planet.fauna.animals:
			var croc := one as Hunter
			if croc and croc.mood in [Hunter.Mood.ALERT, Hunter.Mood.CHASE, Hunter.Mood.AIM] and croc.global_position.distance_to(p.global_position) < 40.0:
				alarm = "Cá sấu đã thức giấc!"


func weather(sky: SkyController) -> void:
	sky.gloom = 0.45
	sky.cover = 0.5
	sky.mist = 0.018
	sky.mist_color = Color("6f6a80")


func reset() -> void:
	super()
	for t in twigs:
		t.broken = false
		t.node.scale = Vector3.ONE
