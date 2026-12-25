class_name VillageForms
extends RefCounted
## Khuôn dựng hình cho mọi ngôi làng, bằng LowPoly. Mặt trước quay về -Z, nền ở y = 0.
## Mỗi làng là một file trong Village/Towns/: kế thừa lớp này, có bảng PLACE, FOLK, JOBS và hàm draw() vẽ các công trình của mình.
## Làng nào cũng phải có hình "gate", "post", "fence"; có lát đường thì thêm "stone".

const WOOD := "8a5f3c"
const DARK := "5e4029"
const PALE := "b98a58"
const STONE := "8d8781"
const SNOW := "eef5fb"

var hard := LowPoly.new(11)   ## nhìn thấy và va chạm
var soft := LowPoly.new(12)   ## chỉ nhìn thấy
var rooms: Array[AABB] = []   ## bên trong nhà: đêm ấm, ngày mát, máy quay kéo gần, bão không tới
var lights: Array[Dictionary] = []  ## {at, range, power, fire}
var smokes: Array[Vector3] = []     ## chỗ bay khói
var heat := 0.0               ## đứng cách ngọn đèn đầu tiên chừng này mét thì được sưởi (bếp lửa ngoài trời)
var moving: LowPoly           ## phần cử động riêng: cánh quạt, xích đu, chuông, ăng-ten
var pivot := Vector3.ZERO
var swing := false            ## true: đung đưa, false: quay quanh trục `spin`
var spin := Vector3.BACK * 0.55
var beam := false             ## phần quay có đèn pha
var blink: Array[LowPoly] = []  ## hai nhóm đèn thay nhau chớp
var sign_at := Vector3(0, 2.55, -0.08)  ## chỗ ghi tên trên cổng hay trên quầy
var acts: Array[Dictionary] = []    ## việc nhỏ làm được ở đây bằng phím F, xem Handles.gd
var doors: Array[Dictionary] = []
var step := "stone"           ## tiếng bước chân
var glow := "ffc476"          ## màu đèn của làng


func _init() -> void:
	hard.grad = 0.16
	soft.grad = 0.16


## Vẽ một công trình của làng này. info: mục tương ứng trong PLACE.works.
func draw(form: String, _info := {}) -> void:
	push_error("Chưa có hình: " + form)


# ---------------------------------------------------------------- khối cơ bản

## Tấm phẳng dày: bốn góc `q` đẩy theo `lift`. Mặt phía `lift` màu `top`, các mặt còn lại màu `side`.
static func _slab(lp: LowPoly, q: Array, lift: Vector3, top: String, side: String) -> void:
	var mid: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25 + lift * 0.5
	var up := lp.vary(Color(top).srgb_to_linear())
	var low := lp.vary(Color(side).srgb_to_linear())
	for layer: Array in [[Vector3.ZERO, low], [lift, up]]:
		lp.tri(q[0] + layer[0], q[1] + layer[0], q[2] + layer[0], layer[1], mid)
		lp.tri(q[0] + layer[0], q[2] + layer[0], q[3] + layer[0], layer[1], mid)
	for i in 4:
		var a: Vector3 = q[i]
		var b: Vector3 = q[(i + 1) % 4]
		lp.tri(a, b, b + lift, low, mid)
		lp.tri(a, b + lift, a + lift, low, mid)


## Thanh gỗ vuông từ a tới b.
static func _beam(lp: LowPoly, a: Vector3, b: Vector3, thick: float, hex: String) -> void:
	var way := (b - a).normalized()
	var x := way.cross(Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT).normalized() * thick * 0.5
	var y := way.cross(x).normalized() * thick * 0.5
	_slab(lp, [a - x - y, a + x - y, a + x + y, a - x + y], b - a, hex, hex)


## Tam giác dày, dùng cho đầu hồi.
static func _gable(lp: LowPoly, a: Vector3, b: Vector3, c: Vector3, lift: Vector3, hex: String) -> void:
	var color := lp.vary(Color(hex).srgb_to_linear())
	var mid := (a + b + c) / 3.0 + lift * 0.5
	lp.tri(a, b, c, color, mid)
	lp.tri(a + lift, b + lift, c + lift, color, mid)


func _light(at: Vector3, reach: float, power := 1.3, fire := false) -> void:
	lights.append({at = at, range = reach, power = power, fire = fire})


## Đèn lồng nhỏ có lõi sáng.
func _lantern(at: Vector3, size := 0.15) -> void:
	soft.cone(at + Vector3(0, size * 1.1, 0), size * 0.95, 0.02, size * 0.8, 6, DARK)
	soft.box(at + Vector3(0, -size * 1.15, 0), Vector3(size * 1.5, size * 0.3, size * 1.5), DARK)
	soft.glow = 0.75
	soft.blob(at, Vector3(size * 0.8, size, size * 0.8), glow, 0.0, 7, 5)
	soft.glow = 0.0


## Ngọn lửa trên mấy khúc củi.
func _fire(at: Vector3, size: float) -> void:
	for i in 4:
		var a := i * TAU / 4.0 + 0.4
		var out := Vector3(cos(a), 0, sin(a)) * size * 0.75
		soft.tube([at + out + Vector3(0, 0.05, 0), at + Vector3(0, size * 0.55, 0)], 0.07, 0.05, 5, "5a3d28")
	soft.glow = 0.62
	soft.cone(at + Vector3(0, 0.05, 0), size * 0.42, 0.0, size * 1.5, 7, "ff7a2a", 0.12)
	soft.glow = 0.85
	soft.cone(at + Vector3(0.03, 0.08, 0), size * 0.24, 0.0, size * 0.95, 6, "ffd070", 0.1)
	soft.glow = 0.0


## Vỏ tròn xoay: `line` là các điểm (bán kính, cao) từ chân lên ngọn. inward: mặt quay vào trong phòng.
## Ô nào có góc lọt vào `gate` thì bỏ trống làm cửa.
func _round(line: Array, segs: int, tones: Array, inward := false, gate := Callable(), jitter := 0.0, off := Vector3.ZERO) -> void:
	var rows: Array = []
	for p: Vector2 in line:
		var row: Array[Vector3] = []
		for i in segs:
			var a := TAU * i / segs
			var r := p.x * (1.0 + hard.rng.randf_range(-jitter, jitter))
			row.append(off + Vector3(cos(a) * r, p.y, sin(a) * r))
		rows.append(row)
	for j in line.size() - 1:
		var color := Color(tones[j % tones.size()]).srgb_to_linear()
		for i in segs:
			var k := (i + 1) % segs
			var q: Array[Vector3] = [rows[j][i], rows[j][k], rows[j + 1][k], rows[j + 1][i]]
			if gate.is_valid() and q.any(gate):
				continue
			var mid := off + Vector3(0, (line[j].y + line[j + 1].y) * 0.5, 0)
			if inward:
				mid = q[0] + q[2] - mid
			var c := hard.vary(color)
			hard.tri(q[0], q[1], q[2], c, mid)
			hard.tri(q[0], q[2], q[3], c, mid)


## Lối đi mái vòm dọc theo z, nửa bề ngang `half`, tường dày `thick`, chia thành `count` khoanh.
func _arch_way(half: float, thick: float, from: float, to: float, count: int, tones := ["f0f6fb", "dfebf4"]) -> void:
	var line := func(out: float) -> PackedVector2Array:
		var pts := PackedVector2Array([Vector2(-half - out, -0.4), Vector2(-half - out, 1.05)])
		for i in range(1, 8):
			var b := PI - PI * i / 8.0
			pts.append(Vector2(cos(b) * (half + out), 1.05 + sin(b) * (half + out)))
		pts.append_array(PackedVector2Array([Vector2(half + out, 1.05), Vector2(half + out, -0.4)]))
		return pts
	var small: PackedVector2Array = line.call(0.0)
	for k in count:
		var z0 := lerpf(from, to, float(k) / count)
		var z1 := lerpf(from, to, (k + 0.96) / count) if k < count - 1 else to
		var big: PackedVector2Array = line.call(thick - 0.07 * (k % 2))
		for i in small.size() - 1:
			var color := hard.vary(Color(tones[(i + k) % 2]).srgb_to_linear())
			var axis := Vector3(0, 0.9, (z0 + z1) * 0.5)
			var at := func(p: Vector2, z: float) -> Vector3: return Vector3(p.x, p.y, z)
			var o0: Vector3 = at.call(big[i], z0)
			var o1: Vector3 = at.call(big[i + 1], z0)
			hard.tri(o0, o1, at.call(big[i + 1], z1), color, axis)
			hard.tri(o0, at.call(big[i + 1], z1), at.call(big[i], z1), color, axis)
			var far: Vector3 = at.call(small[i], z0) * 3.0 - axis * 2.0
			hard.tri(at.call(small[i], z0), at.call(small[i + 1], z0), at.call(small[i + 1], lerpf(from, to, (k + 1.0) / count)), color, far)
			hard.tri(at.call(small[i], z0), at.call(small[i + 1], lerpf(from, to, (k + 1.0) / count)), at.call(small[i], lerpf(from, to, (k + 1.0) / count)), color, far)
			for z: float in [z0, z1]:
				var ref := Vector3(0, 0.9, lerpf(z0, z1, 0.5))
				ref.x = (small[i].x + big[i].x) * 0.5
				ref.y = (small[i].y + big[i].y) * 0.5
				hard.tri(at.call(small[i], z), at.call(small[i + 1], z), at.call(big[i + 1], z), color, ref)
				hard.tri(at.call(small[i], z), at.call(big[i + 1], z), at.call(big[i], z), color, ref)


## Ống nằm dọc theo z, tâm cao `cy`, từ góc `from` tới `to` độ. Mỗi ô một mảnh màu.
func _pipe_shell(r: float, cy: float, z0: float, z1: float, tones: Array, inward: bool, from := -40.0, to := 220.0, segs := 20, rows := 5) -> void:
	for j in rows:
		var za := lerpf(z0, z1, float(j) / rows)
		var zb := lerpf(z0, z1, (j + 1.0) / rows)
		for i in segs:
			var a := deg_to_rad(lerpf(from, to, float(i) / segs))
			var b := deg_to_rad(lerpf(from, to, (i + 1.0) / segs))
			var p := Vector3(cos(a) * r, cy + sin(a) * r, 0)
			var q := Vector3(cos(b) * r, cy + sin(b) * r, 0)
			var hex: String = tones[(i / 3 * 7 + j * 3 + (i / 3 + j) % 2) % tones.size()]
			var color := hard.vary(Color(hex).srgb_to_linear())
			var mid := Vector3(0, cy, (za + zb) * 0.5)
			if inward:
				mid = (p + q) * 1.0 + Vector3(0, -cy, (za + zb) * 0.5)
			hard.tri(p + Vector3(0, 0, za), q + Vector3(0, 0, za), q + Vector3(0, 0, zb), color, mid)
			hard.tri(p + Vector3(0, 0, za), q + Vector3(0, 0, zb), p + Vector3(0, 0, zb), color, mid)


## Vách tròn bịt đầu ống, ghép từ những tấm dọc. door: nửa bề ngang cửa, 0 là không có cửa.
func _bulkhead(r: float, cy: float, z: float, thick: float, door: float, high: float, tones: Array) -> void:
	var cuts: Array[float] = []
	for i in 13:
		cuts.append(lerpf(-r, r, i / 12.0))
	if door > 0.0:
		cuts = cuts.filter(func(x: float) -> bool: return absf(absf(x) - door) > 0.2)
		cuts.append_array([-door, door])
		cuts.sort()
	for i in cuts.size() - 1:
		var a: float = cuts[i]
		var b: float = cuts[i + 1]
		var mid := (a + b) * 0.5
		var low := high if door > 0.0 and absf(mid) < door else -0.6
		var ha := cy + sqrt(maxf(r * r - a * a, 0.0))
		var hb := cy + sqrt(maxf(r * r - b * b, 0.0))
		var la := maxf(low, cy - sqrt(maxf(r * r - a * a, 0.0)))
		var lb := maxf(low, cy - sqrt(maxf(r * r - b * b, 0.0)))
		_slab(hard, [Vector3(a, la, z), Vector3(b, lb, z), Vector3(b, hb, z), Vector3(a, ha, z)], Vector3(0, 0, thick), tones[i % tones.size()], tones[(i + 1) % tones.size()])


# ---------------------------------------------------------------- việc nhỏ, xem Handles.gd

## Cửa ở giữa ngưỡng `at`. style: hinge (gỗ), iron (sắt), slide (tấm sắt trượt), cloth (rèm, da thú), roll (mành sậy).
func _door(at: Vector3, half: float, high: float, style: String, tone: String, more := {}) -> void:
	doors.append({at = at, half = half, high = high, style = style, tone = tone, out = Vector3.FORWARD}.merged(more, true))


## Chỗ ngồi: `at` là giữa mặt ghế, nhìn về `face`.
func _seat(at: Vector3, face: Vector3, more := {}) -> void:
	acts.append({kind = "seat", at = at, face = face, words = "ngồi xuống"}.merged(more, true))


## Chỗ nằm: `at` là giữa mặt giường, `head` là phía để gối.
func _rest(at: Vector3, head: Vector3, more := {}) -> void:
	acts.append({kind = "bed", at = at, face = head, words = "nằm lên giường"}.merged(more, true))


## Thang từ `foot` lên `head`, người leo ở phía `out`, tới nơi thì bước sang `top`.
func _climb(foot: Vector3, head: Vector3, out: Vector3, top: Vector3, more := {}) -> void:
	acts.append({kind = "climb", foot = foot, head = head, out = out, top = top}.merged(more, true))


func _use(at: Vector3, words: String, sound: String, lines: Array, more := {}) -> void:
	acts.append({kind = "use", at = at, words = words, sound = sound, lines = lines}.merged(more, true))


## Công tắc: tắt hoặc thắp đèn trong nhà.
func _switch(at: Vector3) -> void:
	acts.append({kind = "use", at = at, words = "tắt đèn", lamp = true, reach = 1.5})


func _spyglass(at: Vector3, face: Vector3) -> void:
	acts.append({kind = "scope", at = at, face = face, words = "ghé mắt vào ống nhòm"})


# ---------------------------------------------------------------- hình dùng chung

## Quầy có mái che sọc, `x` là tâm quầy.
func _awning(x: float, z: float, wide: float, a: String, b: String) -> void:
	hard.box(Vector3(x, 0.52, z), Vector3(wide, 1.04, 0.75), WOOD)
	hard.box(Vector3(x, 1.08, z), Vector3(wide + 0.25, 0.10, 0.98), PALE)
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(x + s * wide * 0.5, 0, z - 0.35), Vector3(x + s * wide * 0.5, 2.55, z - 0.35), 0.12, DARK)
		_beam(hard, Vector3(x + s * wide * 0.5, 0, z + 1.3), Vector3(x + s * wide * 0.5, 2.95, z + 1.3), 0.12, DARK)
	var n := 6
	for i in n:
		var l := x - wide * 0.5 - 0.15 + i * (wide + 0.3) / n
		var r := l + (wide + 0.3) / n
		_slab(soft, [Vector3(l, 2.50, z - 0.75), Vector3(r, 2.50, z - 0.75), Vector3(r, 3.02, z + 1.45), Vector3(l, 3.02, z + 1.45)], Vector3(0, 0.06, 0), a if i % 2 else b, a if i % 2 else b)


func _tower(wood: String, dark: String, roof: String) -> void:
	step = "wood"
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_beam(hard, Vector3(x * 1.75, -0.8, z * 1.75), Vector3(x * 1.25, 8.2, z * 1.25), 0.26, dark)
	for i in 3:
		var y := 1.2 + i * 1.6
		var k := 1.68 - 0.09 * i
		for s: float in [-1.0, 1.0]:
			_beam(soft, Vector3(-k, y, s * k), Vector3(k, y + 1.3, s * k), 0.12, wood)
			_beam(soft, Vector3(s * k, y + 1.3, -k), Vector3(s * k, y, k), 0.12, wood)
	hard.box(Vector3(0, 5.95, 0), Vector3(3.7, 0.20, 3.7), wood)
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.78, 6.65, 0), Vector3(0.10, 0.12, 3.6), wood)
		hard.box(Vector3(0, 6.65, 1.78), Vector3(3.6, 0.12, 0.10), wood)
		hard.box(Vector3(s * 1.30, 6.65, -1.78), Vector3(0.95, 0.12, 0.10), wood)
	hard.cone(Vector3(0, 8.1, 0), 2.35, 0.1, 1.5, 4, roof)
	# Thang trước mặt.
	for s: float in [-0.32, 0.32]:
		_beam(hard, Vector3(s, 0, -2.5), Vector3(s, 6.3, -1.80), 0.10, dark)
	for i in 14:
		var k := (i + 1) / 15.0
		_beam(soft, Vector3(-0.32, 6.2 * k, lerpf(-2.5, -1.82, k)), Vector3(0.32, 6.2 * k, lerpf(-2.5, -1.82, k)), 0.07, wood)
	_climb(Vector3(0, 0, -2.5), Vector3(0, 6.05, -1.83), Vector3(0, 0.1, -1).normalized(), Vector3(0, 6.06, -1.0), {step = "step_wood"})
	hard.cone(Vector3(1.15, 6.05, 1.15), 0.16, 0.07, 1.05, 7, dark)
	soft.tube([Vector3(0.85, 7.02, 0.85), Vector3(1.15, 7.12, 1.15), Vector3(1.55, 7.24, 1.55)], 0.08, 0.13, 8, "c9a45c")
	_spyglass(Vector3(0.85, 6.9, 0.85), Vector3(0.7, 0, 0.7))
	_lantern(Vector3(0, 7.55, 0), 0.24)
	_lantern(Vector3(1.55, 2.2, -1.75), 0.17)
	_light(Vector3(0, 7.4, 0), 11.0, 1.3)
	_light(Vector3(1.6, 2.3, -2.3), 7.0, 1.0)


## Cầu cong qua suối, dài 2 * half, hai đầu cao a và b so với gốc.
static func bridge(half: float, a: float, b: float, rise: float) -> VillageForms:
	var kit := VillageForms.new()
	kit.step = "wood"
	var n := 18
	var at := func(i: int) -> Vector3:
		var k := float(i) / n
		return Vector3(lerpf(-half, half, k), lerpf(a, b, k) + sin(k * PI) * rise, 0)
	for i in n:
		var p: Vector3 = at.call(i)
		var q: Vector3 = at.call(i + 1)
		var z := Vector3(0, 0, 1.25)
		_slab(kit.hard, [p - z - Vector3(0, 0.12, 0), q - z - Vector3(0, 0.12, 0), q + z - Vector3(0, 0.12, 0), p + z - Vector3(0, 0.12, 0)], Vector3(0, 0.17, 0), PALE if i % 2 else "a87a4c", WOOD)
		for s: float in [-1.2, 1.2]:
			if i % 3 == 0:
				_beam(kit.hard, p + Vector3(0, -0.2, s), p + Vector3(0, 0.95, s), 0.12, DARK)
			_beam(kit.hard, p + Vector3(0, 0.90, s), q + Vector3(0, 0.90, s), 0.09, WOOD)
			_beam(kit.soft, p + Vector3(0, -0.22, s * 0.9), q + Vector3(0, -0.22, s * 0.9), 0.20, DARK)
	return kit
