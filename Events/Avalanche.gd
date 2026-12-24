class_name Avalanche
extends WorldEvent
## Tuyết lở: một bức tường tuyết từ phía núi cao đổ xuống chỗ người chơi. Bay lên thì tránh được.
## Dễ có một đợt, Trung bình hai, Khó ba; mỗi đợt đổ từ một phía khác.

const FROM := 70.0
const PAST := 48.0
const PACE := 15.0
const PAUSE := 1.6   ## nghỉ giữa hai đợt
const WIDE := 24.0   ## nửa bề ngang

var front := -FROM   ## cách chỗ người chơi đứng lúc đầu bao nhiêu mét
var struck := false
var passed := false
var wave := 1
var waves := 1

var _home := Vector3.UP
var _way := Vector3.FORWARD
var _snow := Puffs.new()
var _grain := WeatherFx.new()
var _chunks := MultiMeshInstance3D.new()
var _lanes: Array[Vector3] = []   ## x: lệch ngang, y: tụt lại, z: cỡ
var _cold := 0.0
var _still := 0.0   ## đợt vừa rồi đã nằm yên bao lâu


func begin() -> void:
	waves = 1 + Rules.crowd()
	_aim()
	_build()


## Chọn phía cao nhất quanh người chơi, trừ phía của đợt trước.
func _aim() -> void:
	var old := _way if wave > 1 else Vector3.ZERO
	_home = p.global_position.normalized()
	var best := -INF
	for i in 16:
		var g := beside(_home, i * TAU / 16.0, 55.0)
		var high := planet.shape.height(g.normalized()) + rng.randf() * 1.5 - 30.0 * maxf((_home - g.normalized()).normalized().dot(old), 0.0)
		if high > best:
			best = high
			_way = (_home - g.normalized()).normalized()
	_way = (_way - _home * _way.dot(_home)).normalized()


func _build() -> void:
	add_child(_snow)
	_snow.setup(330, Color(1.0, 1.0, 1.0, 0.95))
	_snow.grow = 2.1
	add_child(_grain)
	_grain.setup(2600, Color.WHITE, 9.0, 0.0, 0.05, true)
	var lp := LowPoly.new(3)
	lp.grad = 0.25
	lp.blob(Vector3.ZERO, Vector3.ONE, "fbfdff", 0.22, 7, 5)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lp.mesh(solid())
	mm.instance_count = 54
	_chunks.multimesh = mm
	_chunks.custom_aabb = AABB(Vector3.ONE * -700.0, Vector3.ONE * 1400.0)
	_chunks.top_level = true
	_chunks.visible = false
	add_child(_chunks)
	for i in mm.instance_count:
		_lanes.append(Vector3(rng.randf_range(-WIDE, WIDE), rng.randf_range(-0.5, 9.0), rng.randf_range(0.5, 1.9)))


func _place(ahead: float, side: float) -> Vector3:
	var across := _way.cross(_home)
	return on_ground((_home + (_way * ahead + across * side) / planet.radius).normalized())


func run(delta: float, level: float, active: bool) -> void:
	var here := p.global_position.normalized()
	var mine := (here - _home).dot(_way) * planet.radius
	var side := (here - _home).dot(_way.cross(_home)) * planet.radius
	_cold = maxf(_cold - delta * 0.22, 0.0)
	var rolling := active and front < PAST
	if rolling:
		front += PACE * delta
		for i in 4:
			if rng.randf() < delta * 45.0:
				var g := _place(front + rng.randf_range(-7.0, 2.5), rng.randf_range(-WIDE, WIDE))
				var up := g.normalized()
				_snow.emit(g + up * rng.randf_range(0.5, 2.5), _way * PACE * 0.75 + up * rng.randf_range(1.0, 5.0), rng.randf_range(2.2, 5.2), rng.randf_range(1.2, 2.4))
	elif active and level > 0.9:
		_still += delta
		if wave == waves:
			over = _still > 2.5
		elif _still > PAUSE:
			wave += 1
			_still = 0.0
			front = -FROM
			struck = false
			passed = false
			_aim()
			Sound.play("danger")
			d.fx.say("ĐỢT THỨ %s!" % ["HAI", "BA"][wave - 2], "Tuyết đổ xuống từ phía khác", 2.5)
	_snow.step(delta, light() * 1.12)
	_chunks.visible = active and level > 0.02
	var melt := 1.0
	if front >= PAST:
		melt = smoothstep(0.0, 0.25, level) if wave == waves else 1.0 - _still / PAUSE
	for i in _lanes.size():
		var lane := _lanes[i]
		var g := _place(front - lane.y, lane.x)
		var up := g.normalized()
		var hop := absf(sin(time * 5.0 + lane.x)) * 0.9 * float(rolling)
		var turn := Basis(_way.cross(up).normalized(), -front * 0.55 - lane.x) if rolling else Basis(up, lane.x)
		_chunks.multimesh.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * lane.z * maxf(melt, 0.01)), g + up * (lane.z * 0.35 + hop)))

	var gap := absf(mine - front)
	var roar := smoothstep(70.0, 6.0, gap) * float(rolling)
	Sound.keep("avalanche", (0.5 + 0.7 * roar) * float(rolling), 0.9 + 0.15 * roar, _place(front, clampf(side, -WIDE, WIDE)))
	Sound.keep("quake", roar * 0.8)
	p.shake = maxf(p.shake, (0.12 * level + roar * 0.75) * d.touch)
	if rolling and not struck and not passed:
		if gap < 3.0 and absf(side) < WIDE + 2.0:
			if p.clearance < 4.5 and d.hit(2.0, _way * 10.0 + p.up_direction * 2.0):
				struck = true
				Sound.play("buried")
				_cold = 1.0
				d.jolt(1.0)
				d.harm(20.0, "tuyết lở vùi lấp")
				d.fx.say("Bị tuyết vùi!", "Chờ một chút để rũ tuyết ra", 2.5)
		elif front > mine + 5.0:
			passed = true
			Sound.play("relief")
			d.fx.say("Tránh được rồi!", "", 2.5)
	if struck and _cold > 0.4:
		p.slow = 0.6
	_grain.way = (_way * 0.8 - here * 0.4).normalized()
	_grain.level = clampf(0.25 * level + roar, 0.0, 1.0) * d.near
	_grain.step(delta, light())
	game.sky.mist = (0.006 * level + 0.03 * roar) * d.near
	game.sky.mist_color = Color("dfe9f3")
	game.sky.cover = (0.25 * level + 0.5 * roar) * d.near
	d.fx.set_look(Color.WHITE, light())
	d.screen("frost", maxf(0.08 * level + 0.30 * roar, _cold))
