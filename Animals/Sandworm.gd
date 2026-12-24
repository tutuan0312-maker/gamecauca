class_name Sandworm
extends Node3D
## Sâu cát khổng lồ: rung cát, rồi phóng lên khỏi mặt cát ngay dưới con mồi, uốn cong rồi chui xuống chỗ khác.

const LINKS := 20
const GAP := 1.75       ## khoảng cách giữa hai đốt
const SPAN := 24.0      ## phóng xa chừng này mét
const HIGH := 15.0
const MARK := 5.4
const LONG := 5.2       ## cả cú phóng kéo dài bao nhiêu giây

var busy := false
var warn := -1.0        ## đang báo trước
var spectacle := false  ## chỉ trồi lên ở xa cho người chơi thấy, không đánh ai
var mark := WarnMark.new()

var _planet: Planet
var _links: Array[MeshInstance3D] = []
var _petals: Array[Node3D] = []
var _dust := Puffs.new()
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _t := -1.0
var _wait := 1.0
var _rng := RandomNumberGenerator.new()


func build(planet: Planet) -> void:
	_planet = planet
	add_child(mark)
	add_child(_dust)
	_dust.setup(120, Color(Color("dcb074"), 0.65))
	_dust.grow = 2.2
	for i in LINKS:
		var lp := LowPoly.new(i + 1)
		lp.grad = 0.25
		var r := _radius(i)
		# Mỗi đốt là một vòng giáp, trục dọc theo -Z.
		lp.tube([Vector3(0, 0, -GAP * 0.62), Vector3(0, 0, -GAP * 0.1), Vector3(0, 0, GAP * 0.62)], r, r * 0.88, 14, "b98a58" if i % 2 == 0 else "a97a4a")
		lp.tube([Vector3(0, 0, GAP * 0.05), Vector3(0, 0, GAP * 0.40)], r * 1.10, r * 0.98, 14, "8a5f38")
		for k in 5:
			var a := PI * (0.15 + 0.175 * k)
			lp.blob(Vector3(cos(a) * r, sin(a) * r, 0.1), Vector3(0.28, 0.28, 0.5), "6e4a2c", 0.1, 5, 4)
		if i == 0:
			_mouth(lp, r)
		var mi := MeshInstance3D.new()
		mi.mesh = lp.mesh()
		mi.material_override = AnimalForms.material()
		mi.visible = false
		add_child(mi)
		_links.append(mi)
		if i == 0:
			for k in 3:
				_petals.append(_petal(mi, r, TAU * k / 3.0 + PI * 0.5))


func _radius(i: int) -> float:
	return 2.25 * (0.94 if i == 0 else 1.0 if i < 9 else lerpf(1.0, 0.16, float(i - 8) / (LINKS - 9)))


## Họng tròn đầy răng, xếp ba vòng.
func _mouth(lp: LowPoly, r: float) -> void:
	lp.blob(Vector3(0, 0, -GAP * 0.35), Vector3(r * 0.92, r * 0.92, 0.7), "5a1f22", 0.0, 14, 6)
	for ring in 3:
		for k in 14:
			var a := TAU * (k + ring * 0.5) / 14.0
			var out := Vector3(cos(a), sin(a), 0)
			var at := out * r * (0.88 - ring * 0.22) + Vector3(0, 0, -GAP * 0.62 - 0.34 + ring * 0.05)
			lp.tube([at, at - out * r * 0.20 + Vector3(0, 0, -0.35)], 0.10, 0.01, 4, "f3e6c4")


## Ba cánh miệng mở ra như hoa.
func _petal(parent: Node3D, r: float, a: float) -> Node3D:
	var hinge := Node3D.new()
	hinge.transform = Transform3D(Basis(Vector3.BACK, a), Vector3(cos(a), sin(a), 0) * r * 0.95 + Vector3(0, 0, -GAP * 0.5))
	parent.add_child(hinge)
	var lp := LowPoly.new(31)
	lp.grad = 0.2
	lp.blob(Vector3(-0.35, 0, -1.25), Vector3(0.36, 1.55, 1.45), "a97a4a", 0.05, 9, 5)
	lp.blob(Vector3(-0.58, 0, -1.20), Vector3(0.28, 1.25, 1.20), "7c2f30", 0.03, 9, 5)
	for k in 5:
		lp.tube([Vector3(-0.75, (k - 2) * 0.5, -1.75 + absf(k - 2) * 0.3), Vector3(-1.25, (k - 2) * 0.45, -1.95 + absf(k - 2) * 0.3)], 0.10, 0.01, 4, "f3e6c4")
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = AnimalForms.material()
	hinge.add_child(mi)
	return hinge


## Lao lên tại một điểm sau `wait` giây báo trước.
func attack(at: Vector3, wait: float, skip: Array[RID] = [], show_off := false) -> void:
	if busy:
		return
	busy = true
	spectacle = show_off
	_wait = wait
	Sound.at("worm_warn", at)
	warn = 0.0
	_t = -1.0
	_from = at
	mark.center = at
	var up := at.normalized()
	var way := up.cross(TerrainShape.random_dir(_rng)).normalized()
	var d := (up + way * SPAN / _planet.radius).normalized()
	_to = d * _planet.floor_radius(d)
	if not show_off:
		mark.place(at, MARK, skip)


## Trả về true đúng lúc cái miệng phóng lên khỏi cát.
func step(delta: float, bright: float) -> bool:
	var burst := false
	var up := _from.normalized()
	if warn >= 0.0:
		warn += delta
		mark.fill(-1.0 if spectacle else warn / _wait)
		Sound.keep("worm_dig", 1.0, 0.9 + 0.3 * warn / _wait, _from)
		if _rng.randf() < delta * 60.0:
			var out := up.cross(TerrainShape.random_dir(_rng)).normalized()
			_dust.emit(_from + out * _rng.randf_range(0.5, MARK) + up * 0.3, up * _rng.randf_range(1.5, 5.0), _rng.randf_range(0.7, 1.5), 1.0)
		if warn >= _wait:
			warn = -1.0
			_t = 0.0
			mark.visible = false
			burst = true
			Sound.at("worm_hit", _from)
			for i in 40:
				var out := up.cross(TerrainShape.random_dir(_rng)).normalized()
				_dust.emit(_from + out * _rng.randf_range(0.5, 4.0), out * 6.0 + up * _rng.randf_range(6.0, 15.0), _rng.randf_range(1.4, 3.0), _rng.randf_range(1.4, 2.6))
	elif _t >= 0.0:
		_t += delta
		_pose()
		Sound.keep("worm_dig", smoothstep(1.2, 1.8, _t) * smoothstep(LONG, LONG - 1.0, _t), 0.8, _to)
		if _t > 1.6 and _t < LONG - 0.8 and _rng.randf() < delta * 30.0:
			_dust.emit(_to + _to.normalized() * 0.5, _to.normalized() * _rng.randf_range(3.0, 8.0) + TerrainShape.random_dir(_rng) * 3.0, _rng.randf_range(1.2, 2.4), 1.6)
		if _t > LONG:
			_t = -1.0
			busy = false
			for l in _links:
				l.visible = false
	_dust.step(delta, bright)
	return burst


## Điểm trên đường cong, s tính bằng mét dọc thân: dưới cát, vọt lên, uốn qua rồi chui xuống.
func _path(s: float) -> Vector3:
	var u := s / 46.0
	var d := _from.normalized().slerp(_to.normalized(), clampf(u, -0.12, 1.12))
	var h := sin(clampf(u, 0.0, 1.0) * PI) * HIGH
	if u < 0.0:
		h = u * 60.0
	elif u > 1.0:
		h = (1.0 - u) * 60.0
	return d * (lerpf(_from.length(), _to.length(), clampf(u, 0.0, 1.0)) + h - 2.0)


## Bò sát mặt cát theo đường `path` (hàm nhận mét, trả về điểm), đầu ở mét thứ `lead`. Dùng lúc người chơi cưỡi nó.
func crawl(path: Callable, lead: float, open: float) -> void:
	for i in LINKS:
		var s := lead - i * GAP
		var here: Vector3 = path.call(s)
		var way: Vector3 = path.call(s + 0.8) - here
		_links[i].visible = true
		if way.length() > 0.01:
			_links[i].global_transform = Transform3D(Basis.looking_at(way.normalized(), here.normalized()), here)
	_gape(open)


func head() -> Transform3D:
	return _links[0].get_global_transform_interpolated()


func _pose() -> void:
	var lead := _t / LONG * (46.0 + LINKS * GAP + 6.0)
	for i in LINKS:
		var s := lead - i * GAP
		var at := _path(s)
		var way := _path(s + 0.6) - at
		var up := at.normalized()
		var side := way.cross(up)
		_links[i].visible = s > -4.0 and s < 52.0
		if way.length() > 0.01:
			_links[i].global_transform = Transform3D(Basis.looking_at(way.normalized(), up if side.length() > 0.05 else _to.normalized().cross(_from).normalized()), at)
	var open := 0.95 * smoothstep(0.0, 0.5, _t) * smoothstep(3.0, 2.0, _t) + 0.08
	_gape(open)


func _gape(open: float) -> void:
	for k in 3:
		_petals[k].rotation = Vector3.ZERO
		_petals[k].basis = Basis(Vector3.BACK, TAU * k / 3.0 + PI * 0.5) * Basis(Vector3.UP, -open)
