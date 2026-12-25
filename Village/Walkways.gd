class_name Walkways
extends RefCounted
## Sàn gỗ (Mudgrave), bè lau sậy (Lilymere) và suối dung nham (Emberfall) của các làng.
## Những thứ này trải rộng khắp làng nên dựng thẳng trên mặt cầu, không phẳng rồi đặt lên như nhà cửa.

const BED := -1.27     ## đáy vũng bùn so với mặt sàn nhà sàn
const HOT := 0.95      ## nửa bề ngang suối dung nham, mét

var hard := LowPoly.new(21)
var soft := LowPoly.new(22)

var _planet: Planet
var _base := Basis()
var _level := 0.0
var _decks: Array = []


func _init(planet: Planet, base: Basis, level: float) -> void:
	_planet = planet
	_base = base
	_level = level
	hard.grad = 0.14
	soft.grad = 0.14


## Điểm trong làng, cao `y` mét so với chỗ đứng.
func _at(v: Vector2, y: float) -> Vector3:
	return VillagePlan.out(_planet, _base, v) * (_planet.radius + _level + y)


## Tấm phẳng từ bốn điểm trong làng, mặt trên cao `top`, dày `thick`.
func _plank(lp: LowPoly, q: Array[Vector2], top: float, thick: float, face: String, side: String) -> void:
	var low: Array = q.map(func(v: Vector2) -> Vector3: return _at(v, top - thick))
	VillageForms._slab(lp, low, _base.y * thick, face, side)


func _post(lp: LowPoly, v: Vector2, low: float, high: float, thick: float, hex: String) -> void:
	VillageForms._beam(lp, _at(v, low), _at(v, high), thick, hex)


func _covered(v: Vector2, but: Dictionary) -> bool:
	for d: Dictionary in _decks:
		var b: Vector2 = d.get("b", d.a)
		if d != but and Geometry2D.get_closest_point_to_segment(v, d.a, b).distance_to(v) < d.half - 0.05:
			return true
	return false


## Mọi sàn của làng. raft: bè lau sậy nổi trên biển, không thì là sàn gỗ trên cọc.
func decks(list: Array, raft: bool) -> void:
	_decks = list
	var top: Array = ["c9a866", "bc9a58", "d3b472"] if raft else ["8c7a6e", "7d6c62", "978578"]
	var side := "a88a4e" if raft else "54474a"
	for d: Dictionary in list:
		var a: Vector2 = d.a
		var b: Vector2 = d.get("b", a)
		if a.distance_to(b) < 0.1:
			_disc(d, top, side, raft)
		else:
			_path(d, top, side, raft)


## Sàn tròn: ván xếp song song, cắt theo mép tròn.
func _disc(d: Dictionary, top: Array, side: String, raft: bool) -> void:
	var c: Vector2 = d.a
	var r: float = d.half
	var n := int(r * 2.0 / 0.62)
	var turn := c.angle()
	for i in n:
		var y0 := -r + 2.0 * r * i / n
		var y1 := -r + 2.0 * r * (i + 0.95) / n
		var w := sqrt(maxf(r * r - pow(minf(absf(y0), absf(y1)), 2.0), 0.0))
		var parts := maxi(ceili(w / 2.2), 1)
		for k in parts:
			var x0 := lerpf(-w, w, float(k) / parts)
			var x1 := lerpf(-w, w, (k + 0.985) / parts)
			var q: Array[Vector2] = []
			for v: Vector2 in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]:
				if raft:  # mép ván vát theo vành bè, nằm gọn trong bó sậy viền
					v.x *= sqrt(maxf(r * r - v.y * v.y, 0.0)) / maxf(w, 0.01)
				q.append(c + v.rotated(turn))
			_plank(hard, q, 0.0, 0.14, top[(i + k) % 3], side)
	var count := int(TAU * r / 1.3)
	for i in count:
		var v := c + Vector2.from_angle(TAU * i / count) * r
		var w := c + Vector2.from_angle(TAU * (i + 1) / count) * r
		if raft:
			# Bó sậy quấn quanh mép bè, nửa chìm nửa nổi.
			hard.tube([_at(v, -0.30), _at(w, -0.30)], 0.40, 0.40, 7, ["c9a55a", "b99448"][i % 2])
			if i % 3 == 0:
				soft.tube([_at(v, -0.30), _at(v.lerp(w, 0.12), -0.30)], 0.44, 0.44, 7, "7d6234")
			continue
		var hidden := _covered(v, d) or _covered(w, d)
		VillageForms._slab(hard, [_at(v, BED - 0.3), _at(w, BED - 0.3), _at(w, -0.05), _at(v, -0.05)], _base.y * 0.01 + (_at(v, 0) - _at(c, 0)).normalized() * 0.06, "4a3f42", "4a3f42")
		if i % 2 == 0:
			_post(hard, v, BED - 0.4, 0.85 if not hidden and i % 4 == 0 else -0.16, 0.22, "453a3d")


## Lối đi thẳng: ván lát ngang.
func _path(d: Dictionary, top: Array, side: String, raft: bool) -> void:
	var a: Vector2 = d.a
	var b: Vector2 = d.b
	var way := (b - a).normalized()
	var out := way.orthogonal() * float(d.half)
	var n := int(a.distance_to(b) / 0.46)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, (i + 0.93) / n)
		if _covered(p, d) and _covered(q, d) and _covered(p + out, d) and _covered(p - out, d):
			continue
		_plank(hard, [p - out, q - out, q + out, p + out] as Array[Vector2], -0.012, 0.12, top[i % 3], side)  # thấp hơn sàn tròn một chút, khỏi nhấp nháy chỗ chồng nhau
	var steps := maxi(int(a.distance_to(b) / 1.6), 1)
	for s: float in [-1.0, 1.0]:
		for i in steps:
			var p := a.lerp(b, float(i) / steps) + out * s
			var q := a.lerp(b, float(i + 1) / steps) + out * s
			if raft:
				if not _covered(p, d) and not _covered(q, d):
					hard.tube([_at(p, -0.22), _at(q, -0.22)], 0.20, 0.20, 6, "b99448")
				continue
			VillageForms._slab(hard, [_at(p, BED - 0.3), _at(q, BED - 0.3), _at(q, -0.05), _at(p, -0.05)], _base.y * 0.01 + (_at(p, 0) - _at(p - out * s, 0)).normalized() * 0.05, "4a3f42", "4a3f42")
			_post(hard, p, BED - 0.4, 0.95 if not _covered(p, d) and i % 2 == 0 else -0.16, 0.17, "453a3d")
			# Dây chăng giữa các cọc, trễ xuống ở giữa.
			if i % 2 == 0 and i + 2 <= steps and not _covered(p, d):
				var next := a.lerp(b, float(i + 2) / steps) + out * s
				if not _covered(next, d):
					soft.tube([_at(p, 0.85), _at(p.lerp(next, 0.5), 0.62), _at(next, 0.85)], 0.025, 0.025, 4, "b3a48c")


## Ván dốc từ sàn xuống bùn, đi bộ lên lại được.
func ramp(a: Vector2, b: Vector2, half: float) -> void:
	var out := (b - a).orthogonal().normalized() * half
	var n := 9
	for i in n:
		var u := float(i) / n
		var v := float(i + 1) / n
		var q: Array = [_at(a.lerp(b, u) - out, lerpf(0.0, BED - 0.25, u) - 0.10), _at(a.lerp(b, v) - out, lerpf(0.0, BED - 0.25, v) - 0.10), _at(a.lerp(b, v) + out, lerpf(0.0, BED - 0.25, v) - 0.10), _at(a.lerp(b, u) + out, lerpf(0.0, BED - 0.25, u) - 0.10)]
		VillageForms._slab(hard, q, _base.y * 0.10, ["8c7a6e", "7d6c62"][i % 2], "54474a")
		VillageForms._beam(soft, q[0] + _base.y * 0.12, q[3] + _base.y * 0.12, 0.07, "54474a")


## Thang nhỏ thò xuống nước ở mép bè.
func ladder(v: Vector2) -> void:
	var out := v.normalized() if v.length() > 0.1 else Vector2.UP
	var side := out.orthogonal() * 0.32
	for s: float in [-1.0, 1.0]:
		VillageForms._beam(soft, _at(v + out * 0.58 + side * s, -0.66), _at(v + out * 0.40 + side * s, 0.75), 0.09, "7d6234")
	for i in 4:
		var y := -0.50 + i * 0.27
		VillageForms._beam(soft, _at(v + out * 0.60 - side, y), _at(v + out * 0.60 + side, y), 0.07, "a88a4e")


## Việc leo cái thang ấy, xem Handles.gd.
func rungs(v: Vector2) -> Dictionary:
	var out := v.normalized() if v.length() > 0.1 else Vector2.UP
	var foot := _at(v + out * 0.50, -0.52)
	return {kind = "climb", foot = foot, head = _at(v + out * 0.45, 0.06), top = _at(v - out * 0.9, 0.05), out = (_at(v + out, 0.0) - _at(v, 0.0)).normalized(), wet = "Nhúng thử một chân: lạnh, và mặn. Mèo thì chỉ tới đây thôi"}


## Suối dung nham chảy qua làng: lòng suối phát sáng, hai bờ xếp đá có hàng rào xích, chừa chỗ cầu.
func stream(line: Array, gap: Vector2) -> void:
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var n := int(a.distance_to(b) / 1.1)
		var before: Vector2 = line[maxi(i - 1, 0)]
		var after: Vector2 = line[mini(i + 2, line.size() - 1)]
		var from := (b - before).normalized().orthogonal() * HOT
		var to := (after - a).normalized().orthogonal() * HOT
		for k in n:
			var u := float(k) / n
			var v := float(k + 1) / n
			var p := a.lerp(b, u)
			var q := a.lerp(b, v)
			var o0 := from.lerp(to, u)
			var o1 := from.lerp(to, v)
			soft.glow = 0.62 + 0.10 * (k % 3)
			for part: Array in [[-1.0, -0.35, "ff6a1c"], [-0.35, 0.35, "ffb040"], [0.35, 1.0, "ff7a22"]]:
				_plank(soft, [p + o0 * part[0], q + o1 * part[0], q + o1 * part[1], p + o0 * part[1]] as Array[Vector2], 0.05, 0.10, part[2], part[2])
			soft.glow = 0.0
			for s: float in [-1.0, 1.0]:
				var edge := p + o0 * s * 1.28
				hard.blob(_at(edge, 0.08), Vector3(0.46, 0.34, 0.46), ["3a3136", "4b3f43", "2e272b"][(k + i) % 3], 0.18, 7, 5)
				if k % 2 == 0 and edge.distance_to(gap) > 2.0:
					_post(hard, edge + o0 * s * 0.12, 0.0, 1.05, 0.15, "2a2226")
					var next := (a.lerp(b, minf(u + 2.0 / n, 1.0)) + from.lerp(to, minf(u + 2.0 / n, 1.0)) * s * 1.4)
					if next.distance_to(gap) > 2.0:
						for y: float in [0.62, 0.98]:
							VillageForms._beam(hard, _at(edge + o0 * s * 0.12, y), _at(next, y), 0.06, "5c4a48")
