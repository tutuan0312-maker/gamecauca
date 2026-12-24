class_name FishSchool
extends Node3D
## Cá nhảy khỏi mặt nước quanh người chơi, để biết chỗ nào có cá.

const JUMPERS := 4

var _planet: Planet
var _fish: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func build(planet: Planet) -> void:
	_planet = planet
	var kinds := FishCatalog.fish_of(planet.planet_id).filter(func(f: Dictionary) -> bool: return not f.has("zone"))
	for i in JUMPERS:
		var kind: Dictionary = kinds[i % kinds.size()]
		var node := FishModel.create(kind)
		node.scale = Vector3.ONE * clampf(kind.size.x / 40.0, 0.7, 1.7)
		node.visible = false
		add_child(node)
		_fish.append({node = node, night = kind.night, wait = _rng.randf_range(0.5, 5.0), t = -1.0, from = Vector3.UP, to = Vector3.UP})


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.length() > _planet.radius + 60.0:
		return
	for f in _fish:
		if f.t < 0.0:
			f.wait -= delta
			if f.wait <= 0.0:
				_leap(f, cam.global_position.normalized())
			continue
		f.t += delta / 1.3
		f.node.visible = f.t < 1.0
		if f.t >= 1.0:
			f.t = -1.0
			f.wait = _rng.randf_range(1.5, 6.0)
			continue
		var at := _arc(f, f.t)
		var size: Vector3 = f.node.scale
		f.node.position = at
		f.node.basis = Basis.looking_at(_arc(f, f.t + 0.02) - at, at.normalized()).scaled_local(size)


## Chọn một quãng nước trống gần người chơi để nhảy.
func _leap(f: Dictionary, here: Vector3) -> void:
	f.wait = 0.4
	if f.night and not _planet.is_night(here):
		return
	var side := here.cross(TerrainShape.random_dir(_rng)).normalized()
	var ice := not _planet.shape.holes.is_empty()
	var from := (here + side * _rng.randf_range(8.0, 30.0) / _planet.radius).normalized()
	if ice:
		var hole := _planet.water.nearest(here)
		if hole.distance_to(here) * _planet.radius > 60.0:
			return
		from = (hole + side * _rng.randf_range(1.0, 5.0) / _planet.radius).normalized()
	var to := (from + from.cross(side.rotated(here, _rng.randf_range(-1.0, 1.0))) * (3.0 if ice else 5.0) / _planet.radius).normalized()
	if _planet.can_fish(from * _planet.radius) and _planet.can_fish(to * _planet.radius):
		f.from = from
		f.to = to
		f.t = 0.0


func _arc(f: Dictionary, t: float) -> Vector3:
	return f.from.slerp(f.to, clampf(t, 0.0, 1.2)) * (_planet.radius - 0.9 + sin(t * PI) * 3.4)
