class_name Handles
extends Node3D
## Những thứ nghịch được trong một ngôi làng: cửa, thang, giường, ghế, chuông, giếng, đèn...
## Mỗi hình ở VillageForms khai báo `acts` (toạ độ trong hình), ở đây đổi ra toạ độ thật, tìm thứ gần nhất và làm việc của nó.
##
## Một mục: kind: use (bấm là xong), seat, bed, climb, scope (xem Perch.gd), door. at: chỗ để đứng gần. words: lời nhắc.
## Thêm cho "use": sound, pitch, lines (nói lần lượt), sip (ăn uống, sưởi: hồi chút máu), loud (dân làng quay ra nhìn),
## stir (phần cử động đung đưa mạnh lên), lamp (tắt bật đèn của nhà), blaze (nhóm lửa), own (của ai) và says (họ nói gì).

const REACH := 2.0
const NEAR := 9.0          ## chỉ xét những thứ trong tầm này, lọc lại nửa giây một lần
const SIP_EVERY := 180.0
const SIP_HP := 8.0
const OPEN_TIME := 0.42
const SHUT_FAR := 12.0     ## người chơi đi xa thế này thì cửa tự đóng
const BLAZE := 180.0       ## lửa trại nhóm lại cháy được bao lâu

var village: Village
var list: Array[Dictionary] = []
var doors: Array[Dictionary] = []

var _near: Array[Dictionary] = []
var _scan := 0.0
var _leaves := {}
var _sip := 0.0
var _fires: Array[Dictionary] = []   ## {node, light, left, heat: chỉ số trong village._heats}


func setup(p_village: Village) -> void:
	village = p_village
	name = "Handles"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Đưa các việc của một hình vào làng. node: phần cử động của hình, house: {mesh, lights} để tắt bật đèn, own: nhà của ai.
func add(kit: VillageForms, at: Transform3D, node: Node3D, house: Dictionary, own: String) -> void:
	for a in kit.acts:
		var one := a.duplicate()
		if a.kind == "bed" and own != "":
			one.own = own
			one.says = VillageData.FOLK[own].guest
		for key: String in ["at", "foot", "head", "top"]:
			if one.has(key):
				one[key] = at * (one[key] as Vector3)
		for key: String in ["face", "out"]:
			if one.has(key):
				one[key] = (at.basis * (one[key] as Vector3)).normalized()
		if one.has("ride"):
			one.node = node
			one.local = (a.at as Vector3) - kit.pivot
		if one.has("stir"):
			one.node = node
		if one.has("lamp"):
			one.house = house
		list.append(one)
	for d in kit.doors:
		_door(d, at)


# ---------------------------------------------------------------- cửa

func _door(d: Dictionary, home: Transform3D) -> void:
	var frame := home * Transform3D(Basis.looking_at(d.out, Vector3.UP), d.at)  # -Z của khung quay ra ngoài
	var key := "%s %.2f %.2f %s" % [d.style, d.half, d.high, d.tone]
	if not _leaves.has(key):
		_leaves[key] = _leaf(d).mesh(village._mat)
	var node := MeshInstance3D.new()
	node.mesh = _leaves[key]
	node.visibility_range_end = Village.FAR
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 3
	body.transform = frame * Transform3D(Basis(), Vector3(0, d.high * 0.5, 0))
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(d.half * 2.0, d.high, 0.14)
	col.shape = box
	body.add_child(col)
	add_child(body)
	var one := {kind = "door", at = frame * Vector3(0, 1.0, 0), frame = frame, node = node, col = col, half = d.half, high = d.high, style = d.style,
		open = 0.0, want = false, side = 1.0, wait = 0.0, sound = {"hinge": "door_wood", "iron": "door_metal", "slide": "door_metal", "cloth": "door_cloth", "roll": "door_reed"}[d.style]}
	doors.append(one)
	list.append(one)
	_swing(one)


## Cánh cửa, gốc ở mép bản lề (hinge, iron, cloth), giữa (slide) hay mép trên (roll).
func _leaf(d: Dictionary) -> LowPoly:
	var lp := LowPoly.new(31)
	lp.grad = 0.10
	var w: float = d.half * 2.0 - 0.06
	var h: float = d.high - 0.04
	var tone: String = d.tone
	var dark := Color(tone).darkened(0.35).to_html(false)
	match d.style:
		"hinge", "iron":
			var n := 5
			for i in n:
				# Cửa vòm: ván ở giữa cao hơn ván hai bên.
				var x := (i + 0.5) * w / n
				var up := h
				if d.get("arch", false):
					up = 1.05 + sqrt(maxf(d.half * d.half - pow(x - w * 0.5, 2.0), 0.0)) - 0.05
				lp.box(Vector3(x, up * 0.5 + 0.02, 0), Vector3(w / n - 0.02, up, 0.08), tone if i % 2 else Color(tone).lightened(0.10).to_html(false))
			for y: float in [0.35, minf(h - 0.45, 1.25)]:
				lp.box(Vector3(w * 0.5, y, 0), Vector3(w * 0.94, 0.13, 0.14), dark)
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(w - 0.17, 1.0, s * 0.10), Vector3.ONE * 0.065, "ffd257" if d.style == "hinge" else "c9c4cc", 0.0, 7, 5)
		"slide":
			lp.box(Vector3(0, h * 0.5, 0), Vector3(w, h, 0.08), tone)
			for y: float in [0.18, h * 0.5, h - 0.18]:
				lp.box(Vector3(0, y, 0), Vector3(w * 0.96, 0.10, 0.12), dark)
			for i in 5:
				lp.box(Vector3((i - 2) * w * 0.19, 0.42, 0), Vector3(w * 0.10, 0.16, 0.11), "e8b83a" if i % 2 else "2c2a30")
			lp.glow = 0.6
			lp.blob(Vector3(0, h * 0.70, 0), Vector3(0.20, 0.20, 0.07), village.info.lamp, 0.0, 10, 5)
			lp.glow = 0.0
		"cloth":
			var n := 7
			for i in n:
				var x := (i + 0.5) * w / n
				lp.box(Vector3(x, h * 0.5 + 0.03, 0.05 * (1 if i % 2 else -1)), Vector3(w / n + 0.02, h, 0.05), tone if i % 2 else dark)
				if d.get("trim", "") != "":
					lp.box(Vector3(x, 0.32, 0.05 * (1 if i % 2 else -1)), Vector3(w / n + 0.02, 0.14, 0.07), d.trim)
					lp.box(Vector3(x, h - 0.30, 0.05 * (1 if i % 2 else -1)), Vector3(w / n + 0.02, 0.10, 0.07), d.trim)
		"roll":
			var n := 12
			for i in n:
				var y := -(i + 0.5) * h / n
				lp.box(Vector3(0, y, 0), Vector3(w, h / n * 0.86, 0.06), tone if i % 2 else Color(tone).lightened(0.12).to_html(false))
			for s: float in [-0.55, 0.55]:
				lp.box(Vector3(s * w * 0.6, -h * 0.5, 0), Vector3(0.05, h, 0.09), dark)
	return lp


func _swing(d: Dictionary) -> void:
	var frame: Transform3D = d.frame
	var k := smoothstep(0.0, 1.0, d.open)
	var node: Node3D = d.node
	match d.style:
		"hinge", "iron":
			node.transform = frame * Transform3D(Basis(Vector3.UP, 1.52 * k * d.side), Vector3(-d.half + 0.03, 0, 0))
		"slide":
			node.transform = frame * Transform3D(Basis(), Vector3(d.half * 1.96 * k, 0, 0))
		"cloth":
			node.transform = frame * Transform3D(Basis.from_scale(Vector3(lerpf(1.0, 0.16, k), 1.0, 1.0 + 0.8 * k)), Vector3(-d.half + 0.03, 0, 0))
		"roll":
			node.transform = frame * Transform3D(Basis.from_scale(Vector3(1.0, lerpf(1.0, 0.10, k), 1.0 + 2.2 * k)), Vector3(0, d.high, 0))


## Mở hay đóng. from: người mở đứng ở đâu, cánh cửa quay ra phía bên kia.
func turn(d: Dictionary, open: bool, from: Vector3) -> void:
	if d.want == open:
		return
	d.want = open
	d.wait = 0.0
	if open and d.open < 0.05:
		d.side = 1.0 if ((d.frame as Transform3D).affine_inverse() * from).z > 0.0 else -1.0
	Sound.at(d.sound, d.at, 0.0 if open else -2.0, 1.0 if open else 0.92)


## Có ai đứng ngay ô cửa không: khi đó cửa chờ, không kẹp ai cả.
func _blocked(d: Dictionary) -> bool:
	var back := (d.frame as Transform3D).affine_inverse()
	var in_way := func(at: Vector3) -> bool:
		var v := back * at
		return absf(v.x) < d.half + 0.45 and absf(v.z) < 0.75 and v.y > -1.5 and v.y < d.high + 0.5
	return in_way.call(village.game.player.global_position) or village.folk.any(func(o: Villager) -> bool: return in_way.call(o.global_position))


func _process(delta: float) -> void:
	if village.game == null:
		return
	_sip = maxf(_sip - delta, 0.0)
	var p := village.game.player
	var here := p.global_position
	_scan -= delta
	var look := _scan <= 0.0
	if look:
		_scan = 0.4
		_near = list.filter(func(a: Dictionary) -> bool: return _spot(a, here).distance_to(here) < NEAR)
	for d in doors:
		var far: float = here.distance_to(d.at)
		if look and far < 70.0:
			var guest := village.folk.any(func(o: Villager) -> bool: return o.visible and o.global_position.distance_to(d.at) < 1.7)
			if guest and not d.want:
				turn(d, true, here)
				d.guest = true
			elif d.want and not guest and d.get("guest", false) and far > 3.0:
				d.guest = false
				turn(d, false, here)
		if look and d.want and far > SHUT_FAR and not d.get("guest", false):
			turn(d, false, here)
		if d.open == float(d.want):
			continue
		if not d.want and d.open >= 0.99 and _blocked(d):
			continue
		if not d.want and _blocked(d):
			d.want = true  # đang khép mà có người bước vào thì mở lại
		d.open = move_toward(d.open, float(d.want), delta / OPEN_TIME)
		(d.col as CollisionShape3D).disabled = d.open > 0.02
		_swing(d)
	for f in _fires:
		f.left -= delta
		var k := clampf(f.left * 0.3, 0.0, 1.0)
		var t := Time.get_ticks_msec() * 0.001
		f.node.visible = k > 0.0
		f.node.scale = Vector3.ONE * maxf(k, 0.01) * (1.0 + 0.06 * sin(t * 9.0))
		f.light.light_energy = 1.6 * k * (1.0 + 0.13 * sin(t * 11.0) * sin(t * 7.3))
		village._heats[f.heat].w = 5.0 * float(k > 0.0)


# ---------------------------------------------------------------- tìm và làm

## Điểm để đo khoảng cách. Thang có hai đầu: lấy đầu gần hơn theo chiều cao.
func _spot(a: Dictionary, here: Vector3) -> Vector3:
	if a.kind == "climb":
		return a.top if _aloft(a, here) else a.foot
	if a.has("ride") and is_instance_valid(a.node) and a.node.is_inside_tree():
		return a.node.global_transform * (a.local as Vector3)
	return a.at


func _aloft(a: Dictionary, here: Vector3) -> bool:
	return here.distance_to(a.top) < here.distance_to(a.foot)


## Điểm số của một chỗ: càng gần và càng ở giữa tầm nhìn thì càng nhỏ. INF là không với tới.
static func score(p: Player, at: Vector3, reach := REACH) -> float:
	var up := p.up_direction
	var off := at - p.global_position
	var high := off.dot(up)
	off -= up * high
	var far := off.length()
	if far > reach or high > 2.6 or high < -1.0:
		return INF
	var facing := maxf(p._forward.dot(off.normalized()), 0.85 * p._facing.dot(off.normalized()))
	if far > 0.8 and facing < 0.2:
		return INF
	return far - 1.5 * facing * minf(far, 1.0)


## Thứ đáng nhắc nhất lúc này, {} nếu không có. Kèm `score` để so với dân làng đứng cạnh.
func nearest(p: Player) -> Dictionary:
	var best := {}
	var least := INF
	for a in _near:
		var s := score(p, _spot(a, p.global_position), a.get("reach", REACH))
		if s < least and not _tired(a):
			least = s
			best = a
	if not best.is_empty():
		best.score = least
	return best


## Lửa trại đang cháy thì khỏi nhóm nữa.
func _tired(a: Dictionary) -> bool:
	return a.has("blaze") and a.has("fire") and a.fire.left > 0.0


func words(a: Dictionary) -> String:
	match a.kind:
		"door":
			return {"cloth": "vén rèm", "roll": "cuốn mành"}.get(a.style, "mở cửa") if not a.want else {"cloth": "buông rèm", "roll": "thả mành"}.get(a.style, "đóng cửa")
		"climb":
			return "leo xuống" if _aloft(a, village.game.player.global_position) else "leo thang"
	if a.has("lamp"):
		return "thắp đèn" if a.house.get("off", false) else a.words
	return a.words


func use(a: Dictionary) -> void:
	var p := village.game.player
	var at := _spot(a, p.global_position)
	var to := at - p.global_position
	to -= p.up_direction * to.dot(p.up_direction)
	if to.length() > 0.2 and a.kind not in ["seat", "bed", "scope"]:
		p.face(to.normalized())
	if a.kind == "door":
		p.body.yank = 0.5
		turn(a, not a.want, p.global_position)
		return
	if a.kind != "use":
		p.perch.take(a)
		if a.kind == "bed" and a.has("own"):
			_remark(a)
		return
	touch(a)


## Việc bấm một cái là xong. Lúc đang ngồi mà ghế có trò riêng thì cũng gọi vào đây.
func touch(a: Dictionary) -> void:
	var p := village.game.player
	var at := _spot(a, p.global_position)
	p.body.yank = 0.6
	if a.has("sound"):
		Sound.at(a.sound, at, a.get("db", 0.0), a.get("pitch", 1.0))
	if a.has("stir"):
		village.stir(a.node, a.stir)
	if a.has("lamp"):
		_toggle(a.house)
	if a.has("blaze"):
		_light_up(a)
	if a.get("loud", false):
		for one in village.folk:
			if one.global_position.distance_to(at) < 30.0:
				one.hear(at)
	var said := false
	if a.has("own"):
		said = _remark(a)
	var line := ""
	if a.has("lines") and not said and not a.lines.is_empty():
		var turn_of: int = a.get("turn", 0)
		line = a.lines[turn_of % a.lines.size()]
		a.turn = turn_of + 1
	if a.has("sip") and _sip <= 0.0 and Progress.hp > 0.0:
		_sip = SIP_EVERY
		var had := Progress.hp
		Progress.hp = maxf(minf(had + SIP_HP, Rules.max_hp()), had)
		Progress.warmth = lerpf(Progress.warmth, Rules.NORMAL, 0.5)
		Progress.changed.emit()
		if Progress.hp > had + 0.5:
			line += ("   ·   " if line != "" else "") + "+%d máu" % roundi(Progress.hp - had)
	if line != "":
		p.say(line)


## Chủ của món đồ mà đứng gần thì lên tiếng.
func _remark(a: Dictionary) -> bool:
	var who := village.villager(a.own)
	if who == null or who.global_position.distance_to(village.game.player.global_position) > 14.0:
		return false
	who.hear(village.game.player.global_position)
	village.game.player.say("%s: \"%s\"" % [who.who.name, a.says])
	return true


func _toggle(house: Dictionary) -> void:
	house.off = not house.get("off", false)
	(house.mesh as MeshInstance3D).material_override = village.dark_mat() if house.off else null
	for l: Dictionary in house.lights:
		l.off = house.off
	Sound.play("torch", 2.0)


func _light_up(a: Dictionary) -> void:
	if not a.has("fire"):
		var kit := VillageForms.new()
		kit._fire(Vector3.ZERO, 0.46)
		var node := MeshInstance3D.new()
		node.mesh = kit.soft.mesh(village._mat)
		var up := (a.at as Vector3).normalized()
		node.transform = Transform3D(Basis(Quaternion(Vector3.UP, up)), a.at)
		add_child(node)
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("ff9a4a")
		lamp.omni_range = 8.5
		lamp.position = Vector3(0, 0.9, 0)
		node.add_child(lamp)
		village._heats.append(Vector4(a.at.x, a.at.y, a.at.z, 5.0))
		a.fire = {node = node, light = lamp, left = 0.0, heat = village._heats.size() - 1}
		_fires.append(a.fire)
	a.fire.left = BLAZE
	Progress.warmth = lerpf(Progress.warmth, Rules.NORMAL, 0.4)
