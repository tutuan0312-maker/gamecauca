class_name Flyer
extends Animal
## Quạ và bướm. Quạ mổ dưới đất, thấy người lại gần thì cả đàn bay lên rồi đậu chỗ khác. Bướm lượn quanh hoa.

var _air := 0.0     ## 0..1, đang bay
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _trip := -1.0   ## 0..1 trên đường bay
var _time := 1.0
var _high := 8.0


func act(delta: float) -> void:
	if kind == "butterfly":
		_flutter(delta)
		return
	var p := fauna.game.player
	if _trip < 0.0:
		_air = move_toward(_air, 0.0, delta * 3.0)
		var gap := global_position.distance_to(p.global_position)
		if friend > 0.0:
			_tag_along(p, gap, delta)
			return
		if fauna.noticed() and gap < info.shy and p.velocity.length() > 1.0 or _rng.randf() < delta * 0.012:
			_take_off(p.global_position)
			return
		_think -= delta
		if _think <= 0.0:
			_think = _rng.randf_range(1.5, 5.0)
			_goal = fauna.beside(herd.at, _rng.randf() * TAU, _rng.randf_range(0.5, 6.0)) if _rng.randf() < 0.5 else Vector3.ZERO
		stroll(info.walk, delta)
		return
	_air = move_toward(_air, 1.0, delta * 4.0)
	_trip += delta / _time
	var next := _from.slerp(_to, minf(_trip, 1.0))
	var way := next - dir
	if way.length() > 1e-6:
		head = (way - next * way.dot(next)).normalized()
	dir = next
	lift = sin(minf(_trip, 1.0) * PI) * _high
	speed = 0.0
	if _trip >= 1.0:
		_trip = -1.0
		lift = 0.0


func _take_off(scare: Vector3) -> void:
	# Cả đàn cùng đậu quanh một chỗ mới, ở phía xa người.
	var off := dir - scare.normalized()
	off = (off - dir * off.dot(dir)).normalized()
	if herd.get("moved", -99.0) < fauna.clock - 3.0:
		herd.moved = fauna.clock
		# Đầm lầy ít chỗ khô: thử nhiều lần, càng về sau càng nhận cả hướng chéo.
		for tries in 48:
			var wide := 1.0 + tries * 0.03
			var d: Vector3 = (dir + off.rotated(dir, _rng.randf_range(-wide, wide)) * _rng.randf_range(24.0, 42.0) / fauna.planet.radius).normalized()
			if fauna.fits(d, info):
				herd.at = d
				break
	_from = dir
	_to = fauna.beside(herd.at, _rng.randf() * TAU, _rng.randf_range(1.0, 7.0))
	if not allowed(_to):
		_to = herd.at
	_time = maxf(_from.angle_to(_to) * fauna.planet.radius / info.run, 1.6)
	_high = _rng.randf_range(6.0, 11.0)
	Sound.at("wings", global_position)
	Sound.at("crow", global_position)
	_trip = 0.0


func _flutter(delta: float) -> void:
	var t := fauna.clock * 0.55 + _size * 40.0
	var spot: Vector2 = Vector2(sin(t * 0.9) + 0.6 * sin(t * 2.3), cos(t * 0.7) + 0.6 * cos(t * 1.9)) * info.wide * 0.5
	var side := home.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var next: Vector3 = (home + (side * spot.x + side.cross(home) * spot.y) / fauna.planet.radius).normalized()
	var way := next - dir
	if way.length() > 1e-6:
		head = head.slerp((way - next * way.dot(next)).normalized(), minf(delta * 5.0, 1.0)).normalized()
	dir = next
	lift = 1.1 + 0.5 * sin(t * 3.1) + 0.25 * sin(t * 7.0)
	visible = not fauna.planet.is_night(global_position)


func pose(delta: float) -> void:
	var t := fauna.clock + _size * 17.0
	if kind == "butterfly":
		for i in 2:
			parts["wing%d" % i].rotation.z = (1.0 if i == 0 else -1.0) * -(0.15 + 1.05 * absf(sin(t * 11.0)))
		return
	_phase += speed * delta * 9.0
	parts.head.rotation.x = -0.9 * maxf(sin(t * 2.3), 0.0) * (1.0 - _air) * float(speed < 0.1)
	parts.body.rotation.x = -0.5 * (1.0 - _air) * 0.35
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var wing: Node3D = parts["wing%d" % i]
		wing.rotation = Vector3(0, s * -1.25 * (1.0 - _air), s * (sin(t * 13.0) * 0.75 * _air))
		wing.scale = Vector3.ONE * lerpf(0.75, 1.0, _air)
