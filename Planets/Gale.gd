class_name Gale
extends Node3D
## Vùng bão không bao giờ tan ở hành tinh Nước, nơi duy nhất Cá Kiếm Bão sống. Từ xa đã thấy mây đen và sét.
## Quanh vùng có sáu bệ đá để đứng câu. Gốc toạ độ ở tâm vùng, Y hướng lên trời.

const HIGH := 34.0

var _planet: Planet
var _rain := WeatherFx.new()
var _fish: MeshInstance3D
var _near := 0.0


func build(planet: Planet) -> void:
	_planet = planet
	var up := planet.shape.gale
	var side := up.cross(planet.spawn_dir).normalized()
	transform = Transform3D(Basis(side, up, side.cross(up)), up * planet.radius)
	var body := StaticBody3D.new()
	body.collision_layer = 3
	body.set_meta("step", "stone")
	add_child(body)
	var lp := LowPoly.new(29)
	lp.grad = 0.3
	for p in planet.shape.pads:
		if p.group != TerrainShape.ROCK:
			continue
		var at: Vector3 = transform.affine_inverse() * (p.dir * (planet.radius + p.top))
		lp.cone(at - Vector3.UP * 7.0, p.r * 0.75, p.r, 6.9, 9, "3d4450", 0.10)
		lp.cone(at - Vector3.UP * 0.1, p.r, p.r * 0.96, 0.1, 9, "59626f", 0.02)
		var out := Vector3(at.x, 0, at.z).normalized()
		# Mũi đá nhọn phía ngoài, chắn sóng.
		for k in 4:
			var turn: Vector3 = out.rotated(Vector3.UP, [-1.9, -1.15, 1.15, 1.9][k]) * p.r * 0.92
			var tall: float = [1.2, 2.6, 3.4, 1.5][k]
			lp.tube([at + turn - Vector3.UP * 2.0, at + turn * 1.05 + Vector3.UP * tall * 0.45, at + turn * 1.25 + Vector3.UP * tall], 0.6, 0.06, 6, "323945")
		var disc := CylinderShape3D.new()
		disc.radius = p.r * 0.97
		disc.height = 1.0
		var col := CollisionShape3D.new()
		col.shape = disc
		col.position = at - Vector3.UP * 0.5
		body.add_child(col)
	var rocks := MeshInstance3D.new()
	rocks.mesh = lp.mesh(AnimalForms.material())
	body.add_child(rocks)
	# Mây đen xoáy trên cao.
	var dark := LowPoly.new(31)
	dark.grad = 0.5
	for i in 34:
		var a := i * 2.4
		var far := 5.0 + 30.0 * sqrt(i / 34.0)
		dark.blob(Vector3(cos(a) * far, HIGH + sin(i * 1.7) * 2.0 - far * 0.08, sin(a) * far), Vector3(8.0 - far * 0.08, 2.6, 7.0), ["232836", "2d3344", "1b202c"][i % 3], 0.12, 9, 5)
	var cloud := MeshInstance3D.new()
	cloud.name = "Mây"
	cloud.mesh = dark.mesh(AnimalForms.material())
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)
	add_child(_rain)
	_rain.setup(1100, Color(0.78, 0.86, 1.0, 0.34), 27.0, 0.6, 0.011, false)
	_fish = FishModel.create(FishCatalog.zone_fish(planet.planet_id, "gale"))
	add_child(_fish)
	var storm := Storm.new()
	storm.gap = Vector2(2.5, 7.0)
	storm.tint = Color(2.3, 2.7, 3.6)
	storm.over = up
	storm.name = "Storm"
	planet.add_child(storm)


## 0 ở ngoài xa, 1 khi đứng trong vùng bão.
func strength() -> float:
	return _near


func weather(sky: SkyController) -> void:
	sky.gloom = maxf(sky.gloom, 0.62 * _near)
	sky.cover = maxf(sky.cover, 0.72 * _near)
	if _near > 0.02:
		sky.mist = maxf(sky.mist, 0.007 * _near)
		sky.mist_color = Color("5d7080")


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var gap := cam.global_position.distance_to(global_position)
	_near = smoothstep(62.0, 26.0, gap)
	visible = gap < 420.0
	if not visible:
		return
	get_node("Mây").rotation.y += delta * 0.07
	_rain.level = move_toward(_rain.level, 0.8 * _near, delta)
	_rain.way = (global_basis.x * 0.25 - global_basis.y).normalized()
	if _near > 0.0:
		_rain.step(delta, lerpf(0.3, 0.9, clampf(_planet.sun_dir.dot(global_basis.y) + 0.5, 0.0, 1.0)))
	var game := _planet.secret.game if _planet.secret else null
	var fishing: Fishing = game.player.fishing if game else null
	_fish.visible = gap < 130.0 and not (fishing and fishing.state in [Fishing.State.BITE, Fishing.State.REEL, Fishing.State.SHOW])
	var t := Time.get_ticks_msec() * 0.001
	var at := _swim(t)
	_fish.transform = Transform3D(Basis.looking_at(_swim(t + 0.06) - at, Vector3.UP).scaled_local(Vector3.ONE * 3.2), at)


## Lượn vòng, chốc chốc phóng khỏi mặt nước.
func _swim(t: float) -> Vector3:
	var a := t * 0.55
	var far := 8.0 + sin(t * 0.4) * 2.0
	var leap := pow(maxf(sin(t * 0.7), 0.0), 6.0) * 4.2
	return Vector3(cos(a) * far, leap - 0.35, sin(a) * far)
