class_name Hunter
extends Animal
## Thú dữ: đi loanh quanh, thấy người thì đuổi, lấy đà rồi mới đánh. Mỗi loài ba đòn, chọn theo chỗ người chơi đứng, xem _pick().
## Chỗ đòn rơi (`zone`) chốt lúc bắt đầu lấy đà và không vẽ ra: nhìn dáng lấy đà mà chạy khỏi đó là né được.

enum Mood { ROAM, ALERT, CHASE, AIM, STRIKE, REST }

const LEASH := 62.0   ## đuổi xa nhà quá mức này thì thôi
const PATIENCE := 15.0
const TIRED := 2.0    ## đánh xong nghỉ chừng này giây
const AGAIN := 0.6    ## đòn thứ hai lấy đà ít nhất chừng này giây
const BOG := 26.0     ## cá sấu canh hồ nghe thấy người câu từ xa thế này
const SHORE := 16.0   ## và không đi xa bờ hồ quá chừng này
const ORBIT := 7.5    ## cá mập lượn vòng cách người chơi chừng này mét
const LEAD := 1.6     ## và lượn chừng này giây rồi mới quay đầu lấy đà
## Tiếng của từng đòn: lấy đà (độ cao giọng), ra đòn, chạm đất. Tên trống là tiếng "<loài>_hit" của chính nó.
const VOICE := {
	"claw": [1.25, "swing", 1.15, "", 1.25], "pounce": [1.0, "bear_warn", 1.3, "", 1.0], "slam": [0.8, "swing", 0.75, "rock_hit", 0.85],
	"bite": [1.3, "swing", 1.3, "chomp", 1.1], "lunge": [1.0, "croc_warn", 1.35, "", 1.0], "tail": [0.85, "swing", 0.8, "", 0.75],
	"pinch": [1.3, "swing", 1.35, "chomp", 1.4], "sting": [1.0, "scorpion_warn", 1.4, "", 1.0], "whirl": [0.75, "swing", 0.7, "", 0.8],
	"ram": [1.25, "splash", 0.8, "hit_big", 0.9], "leap": [1.0, "splash_big", 1.1, "", 1.0], "circle": [0.8, "shark_warn", 1.45, "", 1.15],
	"spit": [1.0, "", 1.0, "fire_hit", 1.0],
	"shock": [0.75, "zap", 0.9, "shock", 0.8], "beam": [1.12, "", 1.0, "", 1.0], "sweep": [0.8, "", 0.75, "shock", 1.2],
}
const DASH := {"lunge": 0.26, "ram": 0.26, "circle": 0.40}   ## các đòn lao dọc theo dải, mỗi cú bao nhiêu giây
const AIMED := ["pounce", "sting", "leap", "spit", "beam"]    ## các đòn nhắm vào chỗ người chơi đứng, vòng tròn
const AROUND := ["slam", "whirl", "shock"]                    ## các đòn đánh quanh mình
const BACK := ["claw", "pinch", "leap", "beam"]               ## vừa dùng đòn này thì lần sau tới đòn đặc biệt

var mood := Mood.ROAM
var zone := HitZone.new(_ray)
var move := ""          ## đòn đang ra
var guard := false      ## cá sấu canh hồ: bơi được qua hồ, không rời bờ

var _clock := 0.0
var _sense := 0.0
var _saw := false
var _from := Vector3.ZERO
var _spot := Vector3.ZERO
var _struck := false
var _warn := 2.0
var _lead := 0.0        ## còn phải lượn vòng bao lâu rồi mới lấy đà
var _bolt: MeshInstance3D   ## cục lửa hoặc tia
var _arcs: MeshInstance3D   ## chùm điện quanh robot
var _side := 0          ## tay đang cào, hoặc phía quất đuôi
var _hits := 0          ## đòn thứ mấy trong chuỗi
var _close := false     ## lần này phải áp sát mới đánh
var _special := false   ## lần sau tới đòn đặc biệt
var _tilt := 0.0        ## thân chồm lên bao nhiêu
var _low := 0.0         ## thân hạ xuống bao nhiêu
var _paws := Vector2.ZERO  ## hai tay hoặc hai càng
var _turned := 0.0      ## thân vặn sang bên bao nhiêu


func setup(p_fauna: Fauna, p_kind: String, at: Vector3, p_herd: Dictionary) -> void:
	super(p_fauna, p_kind, at, p_herd)
	var lp := LowPoly.new(3)
	lp.glow = 0.9
	if kind == "lizard":
		lp.blob(Vector3.ZERO, Vector3.ONE * 0.42, "ff8a24", 0.18, 8, 6)
		_bolt = _shine(lp)
	elif kind == "guard":
		lp.cone(Vector3.ZERO, 1.0, 1.0, 1.0, 7, "ff3a2a")
		_bolt = _shine(lp)
		# Mười tia điện gãy khúc toả ra, dài một mét, lúc dùng thì phóng to.
		lp = LowPoly.new(4)
		lp.glow = 0.95
		for i in 10:
			var way := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 10.0)
			var side := way.cross(Vector3.UP)
			lp.tube([way * 0.16, way * 0.42 + side * 0.08, way * 0.62 - side * 0.07 - Vector3(0, 0.08, 0), way * 0.8 + side * 0.05 - Vector3(0, 0.12, 0), way - Vector3(0, 0.24, 0)], 0.018, 0.006, 4, "9fe4ff")
		_arcs = _shine(lp)


func _shine(lp: LowPoly) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(AnimalForms.material())
	mi.top_level = true
	mi.visible = false
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func away(_delta: float) -> void:
	if mood != Mood.ROAM:
		_turn(Mood.ROAM)


func _process(delta: float) -> void:
	super(delta)
	if fauna.game and visible and mood not in [Mood.ROAM, Mood.REST] and fauna.prey():
		fauna.game.hud.threat.feel(2 if mood == Mood.AIM and _lead <= 0.0 else 1)


func act(delta: float) -> void:
	_clock += delta
	var p := fauna.game.player
	var to := p.global_position - global_position
	var flat := to - dir * to.dot(dir)
	var gap := flat.length()
	_sense -= delta
	if _sense <= 0.0:
		_sense = 0.2
		_saw = _notice(gap)
	match mood:
		Mood.ROAM:
			if _saw:
				_turn(Mood.ALERT)
				fauna.shout(info)
				return
			_think -= delta
			if _think <= 0.0:
				_think = _rng.randf_range(3.0, 7.0)
				_goal = fauna.beside(home, _rng.randf() * TAU, _rng.randf_range(2.0, info.get("wide", 11.0))) if _rng.randf() < info.get("restless", 0.6) or info.has("water") else Vector3.ZERO
			stroll(info.walk, delta)
		Mood.ALERT:
			if not _behind(flat):
				_face(flat, delta)
			speed = move_toward(speed, 0.0, delta * 12.0)
			if _clock > 0.6:
				_turn(Mood.CHASE if _saw else Mood.ROAM)
		Mood.CHASE:
			var need: float = info.near if _close and _clock < 3.5 else info.reach
			var lost := _clock > PATIENCE or home.distance_to(dir) * fauna.planet.radius > LEASH or p.clearance > 9.0 and _clock > 3.0
			if lost or not fauna.prey():
				_turn(Mood.REST)
			elif gap < need and p.clearance < 4.5 and fauna.grace <= 0.0 and fauna.aiming < 2 and (_saw or gap < 3.0):
				_hits = 0
				_aim(p, flat)
			elif gap > need * 0.75:
				walk(flat, info.run, delta)
			else:
				_face(flat, delta)
				speed = move_toward(speed, 0.0, delta * 12.0)
		Mood.AIM:
			if _lead > 0.0:
				_circle(p, flat, delta)
				return
			if move not in ["tail", "whirl"]:
				_face(_spot - global_position, delta)
			speed = move_toward(speed, 0.0, delta * 20.0)
			_wind_up(_clock / _warn, delta)
			if not fauna.prey():
				_turn(Mood.REST)
			elif _clock >= _warn:
				_from = dir
				_struck = false
				_turn(Mood.STRIKE)
		Mood.STRIKE:
			_strike(delta)
		Mood.REST:
			_goal = home
			stroll(info.walk * 1.6, delta)
			if _clock > TIRED:
				_turn(Mood.ROAM)


func _exit_tree() -> void:
	if mood == Mood.AIM:
		fauna.aiming -= 1
		mood = Mood.ROAM


func _turn(next: Mood) -> void:
	if mood == Mood.AIM:
		fauna.aiming -= 1
	if next == Mood.AIM:
		fauna.aiming += 1
	if next not in [Mood.AIM, Mood.STRIKE]:
		lift = 0.0
		_lead = 0.0
		for one: MeshInstance3D in [_bolt, _arcs]:
			if one:
				one.visible = false
	_speak(next)
	mood = next
	_clock = 0.0
	_think = 0.0


## Mỗi loài một tiếng gầm khi phát hiện, khi vận đòn và khi ra đòn.
func _speak(next: Mood) -> void:
	match next:
		Mood.ALERT:
			Sound.at(kind + "_warn", global_position)
		Mood.AIM: Sound.at("aim" if move in ["beam", "sweep"] else kind + "_warn", global_position, -2.0, VOICE[move][0])
		Mood.STRIKE: _sound(1, global_position)
		Mood.REST:
			if mood == Mood.CHASE and visible:
				Sound.play("relief", -5.0)


func _sound(i: int, at: Vector3) -> void:
	var voice: Array = VOICE[move]
	Sound.at(voice[i] if voice[i] else kind + "_hit", at, 0.0, voice[i + 1])


## Nhìn thấy (không bị đá chắn) hoặc nghe thấy người chơi.
func _notice(gap: float) -> bool:
	var p := fauna.game.player
	if not fauna.prey() or p.clearance > 10.0:
		return false
	if guard:
		if p.global_position.distance_to(fauna.planet.shape.pool * fauna.planet.radius) > TerrainShape.POOL + SHORE or not _my_turn(gap):
			return false
		if fauna.bog_fishing() and gap < BOG:
			return true
	if info.has("hear"):
		# Cá sấu ngủ lim dim: chỉ nghe tiếng chạy, nhảy và đai tên lửa; đi thường thì phải sát bên mới biết.
		var loud := fauna.noise > 0.0 or p.jet == 2 or p.sprinting() or p.mode == Player.Mode.WALK and not p.is_on_floor()
		return gap < (info.hear if loud or mood != Mood.ROAM else info.sight)
	var sight: float = info.sight * (1.3 if p.sprinting() or mood != Mood.ROAM else 1.0)
	if gap > sight:
		return false
	return _ray(global_position + dir * 1.5 * _size, p.global_position + p.up_direction * 1.3).is_empty()


## Mỗi lúc chỉ một con cá sấu canh hồ ra tay, con ở gần nhất trước.
func _my_turn(gap: float) -> bool:
	for one in fauna.guards:
		if one == self or one.mood == Mood.REST:
			continue
		if one.mood != Mood.ROAM or mood == Mood.ROAM and one.global_position.distance_to(fauna.game.player.global_position) < gap - 1.0:
			return false
	return true


## Người chơi ở sát phía sau lưng một con biết quất đuôi.
func _behind(flat: Vector3) -> bool:
	return info.moves.has("tail") and flat.length() < info.moves.tail.reach - 0.2 and flat.normalized().dot(head) < -0.3


func _face(way: Vector3, delta: float) -> void:
	way -= dir * way.dot(dir)
	if way.length() < 0.05:
		return
	head = (head - dir * head.dot(dir)).normalized()
	head = head.rotated(dir, clampf(head.signed_angle_to(way.normalized(), dir), -5.0 * delta, 5.0 * delta))


## Chọn đòn theo chỗ người chơi đang đứng: gần, xa, hay sau lưng.
func _pick(flat: Vector3) -> String:
	if _behind(flat):
		return "tail"
	var near: bool = flat.length() <= info.near
	var aside := flat.normalized().dot(head) < 0.3
	match kind:
		"bear": return "pounce" if not near else "slam" if _special or aside else "claw"
		"scorpion": return "sting" if not near else "whirl" if _special or aside else "pinch"
		"shark": return "ram" if near else "circle" if _special else "leap"
		"guard": return "shock" if near else "sweep" if _special else "beam"
		"lizard": return "bite" if near else "spit"
	return "bite" if near else "lunge"


func _aim(p: Player, flat: Vector3) -> void:
	if _hits == 0:
		move = _pick(flat)
		_side = _rng.randi() % 2
		_warn = Rules.now().hunt
		_close = move in ["pounce", "lunge", "sting", "circle", "spit", "sweep"]
		_special = move in BACK or _special and move not in ["slam", "whirl", "circle", "sweep"]
	else:
		_side = 1 - _side
		_warn = maxf(_warn * 0.45, AGAIN)
	_turn(Mood.AIM)
	if move == "circle":
		_lead = LEAD
	else:
		_lay_zone(p, flat)


## Chốt chỗ đòn sẽ rơi xuống.
func _lay_zone(p: Player, flat: Vector3) -> void:
	var up := p.global_position.normalized()
	var hit := _ray(p.global_position + up * 0.6, p.global_position - up * 7.0)
	_spot = hit.position if hit else up * fauna.planet.floor_radius(up)
	var here := dir * _ground
	var how: Dictionary = info.moves[move]
	zone.sea = fauna.planet.radius if guard or info.has("water") else 0.0
	if move in AIMED:
		zone.circle(_spot, how.reach)
	elif move in AROUND:
		zone.circle(here, how.reach)
	elif move == "tail":
		zone.fan(here, how.reach, -head, how.half)
	elif move == "sweep":
		# Dải nằm ngang trước mặt robot, tia quét từ đầu này tới đầu kia.
		var side := flat.cross(dir).normalized() * (1.0 if _side == 0 else -1.0)
		zone.strip(_spot - side * how.reach * 0.5, how.reach, side, how.wide)
	elif move in DASH:
		zone.strip(here, clampf(flat.length() + 2.5, 5.0, how.reach), flat, how.wide)
	else:
		zone.fan(here, how.reach, flat, how.half)


## Cá mập lượn vòng quanh người chơi, vây nổi trên mặt nước; hết giờ thì quay đầu lấy đà.
func _circle(p: Player, flat: Vector3, delta: float) -> void:
	if not fauna.prey():
		_turn(Mood.REST)
		return
	_lead -= delta
	var out := -flat.normalized()
	var way := out.cross(dir) * (1.0 if _side == 0 else -1.0) + out * clampf((ORBIT - flat.length()) * 0.4, -1.0, 1.0)
	_face(way, delta)
	walk(way, info.run * 1.2, delta)
	if _lead <= 0.0:
		_clock = 0.0
		Sound.at("shark_warn", global_position, 0.0, 1.1)
		_lay_zone(p, flat)


## Tích lửa trong họng, tích điện quanh thân.
func _wind_up(k: float, delta: float) -> void:
	match move:
		"spit":
			_bolt.visible = true
			_bolt.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * (0.2 + 0.9 * k)), _mouth())
		"shock":
			_spark(0.9 + 0.5 * k, parts.body.global_position)
		"ram", "circle":
			# Lùi ra khỏi lá sen cho thấy cả thân, quẫy đuôi tung nước phía sau.
			var back := (dir - head * 4.0 * delta / fauna.planet.radius).normalized()
			if _covered() and allowed(back):
				dir = back
			if _rng.randf() < delta * 40.0:
				fauna.dust.emit(dir * (fauna.planet.radius + 0.2) - head * 2.2, -head * 3.0 + dir * _rng.randf_range(2.0, 4.5), 0.7, 0.7)


## Chùm điện dài `far` mét, mỗi khung hình xoay đi một kiểu.
func _spark(far: float, at: Vector3) -> void:
	_arcs.visible = true
	_arcs.global_transform = Transform3D(Basis.looking_at(head, dir).rotated(dir, _rng.randf() * TAU).scaled_local(Vector3(far, 2.4, far)), at)


func _mouth() -> Vector3:
	return parts.head.global_transform * Vector3(0, 0.05, -1.05) if parts.has("head") else parts.eye.global_position


func _draw_beam(to: Vector3, wide: float) -> void:
	var a := _mouth()
	var way := to - a
	var side := way.cross(dir).normalized()
	_bolt.visible = true
	_bolt.global_transform = Transform3D(Basis(side * wide, way, side.cross(way.normalized()) * wide), a)


func _strike(delta: float) -> void:
	var goal := _spot.normalized()
	match move:
		"pounce", "sting":
			var k := minf(_clock / 0.24, 1.0)
			var stop := goal.slerp(_from, minf(info.moves[move].stop / maxf(_from.distance_to(goal) * fauna.planet.radius, info.moves[move].stop), 1.0))
			var next := _from.slerp(stop, k)
			if allowed(next):
				dir = next
			lift = sin(k * PI) * (0.9 if move == "pounce" else 0.35)
			if k >= 1.0 and not _struck:
				_land()
				fauna.dust.emit(_spot + goal * 0.4, goal * 2.0, 1.6, 0.9)
			if _clock > 0.75:
				_turn(Mood.REST)
		"leap":
			# Cá mập phóng khỏi mặt nước, vọt qua chỗ người chơi rồi rơi xuống phía bên kia.
			var k := minf(_clock / 0.72, 1.0)
			var over := (goal * 2.0 - _from * _from.dot(goal)).normalized()
			if not allowed(over):
				over = _from
			dir = _from.slerp(goal, k * 2.0) if k < 0.5 else goal.slerp(over, k * 2.0 - 1.0)
			lift = sin(k * PI) * 3.0
			if k >= 0.46 and not _struck:
				_land()
			if k >= 1.0:
				_splash()
				_turn(Mood.REST)
		"spit":
			var k := minf(_clock / 0.34, 1.0)
			var at := _mouth().lerp(_spot, k) + dir * sin(k * PI) * 2.2
			_bolt.visible = k < 1.0
			_bolt.global_transform = Transform3D(Basis(Vector3(0.6, 0.8, 0).normalized(), _clock * 20.0).scaled(Vector3.ONE * 1.1), at)
			if k >= 1.0 and not _struck:
				_land()
				for i in 8:
					fauna.dust.emit(_spot + goal * 0.5, TerrainShape.random_dir(_rng) * 4.0 + goal * 4.0, 1.0, 0.8)
			if _clock > 0.8:
				_turn(Mood.REST)
		"beam":
			_draw_beam(_spot, 0.16 * maxf(1.0 - _clock / 0.35, 0.0) + 0.001)
			if not _struck:
				_shoot()
			if _clock > 0.6:
				_turn(Mood.REST)
		"sweep":
			var k := minf(_clock / 0.42, 1.0)
			var at := zone.center + zone.way * zone.radius * k
			_draw_beam(at, 0.13 * float(k < 1.0) + 0.001)
			if _rng.randf() < delta * 60.0:
				fauna.dust.emit(at + dir * 0.2, dir * 2.0, 0.6, 0.6)
			if k >= 0.5 and not _struck:
				_shoot()
			if _clock > 0.7:
				_turn(Mood.REST)
		_: _swipe()


## Bắn trúng chỗ đã nhắm. Tấm vỏ tàu che được tia: kiểm tra đường từ mắt robot tới người chơi.
func _shoot() -> void:
	var p := fauna.game.player
	if _ray(_mouth(), p.global_position + p.up_direction * 1.1).is_empty():
		_land()
	_struck = true


## Các đòn gần và các cú lao. Đánh xong khựng lại một chút.
func _swipe() -> void:
	var dash: float = DASH.get(move, 0.0)
	if dash > 0.0:
		# Lao dọc theo dải, dừng gần cuối dải.
		var next := _from.slerp((zone.center + zone.way * (zone.radius - 2.0)).normalized(), smoothstep(0.0, dash, _clock))
		if allowed(next):
			dir = next
		if info.has("water"):
			lift = sin(minf(_clock / dash, 1.0) * PI) * 0.9
	elif move in ["bite", "pinch"] and kind != "croc":
		# Chồm tới một bước nhỏ.
		var next := _from.slerp((zone.center + zone.way).normalized(), smoothstep(0.0, 0.14, _clock))
		if allowed(next):
			dir = next
	if move == "shock":
		if _clock < 0.4:
			_spark(zone.radius, zone.center + dir * 1.1)
		else:
			_arcs.visible = false
	if not _struck and _clock >= (dash * 0.62 if dash > 0.0 else 0.12):
		_land()
		var up := dir
		if move in AROUND:
			for i in 14:
				var way := zone.way.rotated(up, i * TAU / 14.0)
				fauna.dust.emit(zone.center + way * 1.6 + up * 0.3, way * 5.0 + up * 1.5, 1.3, 0.8)
		elif not info.has("water"):
			fauna.dust.emit(zone.center + zone.way * zone.radius * 0.6 + up * 0.3, zone.way * 2.5 + up, 1.1, 0.7)
		if move == "tail" and kind == "lizard":
			fauna.burn(zone.center, zone.way, info.moves.tail)
	if move == "claw" and _hits == 1:
		if _clock < 0.34:
			return
		# Cào tiếp tay kia nếu người chơi còn ở trước mặt.
		var flat := fauna.game.player.global_position - global_position
		flat -= dir * flat.dot(dir)
		if fauna.prey() and flat.length() < info.moves.claw.reach + 0.6 and flat.normalized().dot(head) > 0.2:
			_aim(fauna.game.player, flat)
			return
	if _clock > 0.7:
		if info.has("water"):
			_splash()
		_turn(Mood.REST)


func _land() -> void:
	_struck = true
	_hits += 1
	_sound(3, zone.center)
	var p := fauna.game.player
	if not zone.covers(p.global_position):
		return
	var out := p.global_position - _from * p.global_position.length()
	out -= p.up_direction * out.dot(p.up_direction)
	var kick := (out.normalized() if out.length() > 0.1 else head) * 9.0 + p.up_direction * 5.0
	if move == "claw" and _hits == 1:
		kick = Vector3.ZERO  # cú đầu chỉ làm khựng, cú sau mới hất văng
	fauna.strike(info, kick, info.moves[move])


func _splash() -> void:
	Sound.at("splash_big", global_position)
	for i in 10:
		fauna.dust.emit(dir * (fauna.planet.radius + 0.3), TerrainShape.random_dir(_rng) * 3.0 + dir * _rng.randf_range(3.0, 7.0), 0.9, 1.0)


## Cá mập chỉ ở dưới nước sâu, không chui dưới sàn làng; loài khác tránh nước như thường.
func allowed(d: Vector3) -> bool:
	if info.has("water"):
		return fauna.planet.shape.raw_height(d) < -2.5 and not fauna.planet.shape.in_village(d, 4.0)
	if guard:
		var off := d.distance_to(fauna.planet.shape.pool) * fauna.planet.radius - TerrainShape.POOL
		return off < 2.0 or off < SHORE and super(d)
	# Thú dữ không vào làng, cũng không lại sát mấy điểm nhỏ.
	return super(d) and not fauna.planet.shape.in_village(d, 4.0) and not fauna.planet.shape.in_spot(d, 0.0)


func _blocked(way: Vector3, far: float) -> bool:
	if info.has("water"):
		return not allowed((dir + way * (far + 3.0) / fauna.planet.radius).normalized())
	if guard:
		# Mặt hồ coi như đất bằng, nên không sợ bờ dốc.
		var next := (dir + way * far / fauna.planet.radius).normalized()
		if fauna.planet.shape.in_pool(next, 2.0) or fauna.planet.shape.in_pool(dir, 2.0):
			return not allowed(next)
	return super(way, far)


func _find_ground(delta: float) -> void:
	if not info.has("water"):
		super(delta)
		return
	# Bơi chìm, chỉ ló vây; chui xuống dưới lá sen.
	_ground = lerpf(_ground, fauna.planet.radius - (2.3 if _covered() and mood != Mood.STRIKE else 0.75), 1.0 - exp(-4.0 * delta))
	_up = dir


## Đang ở dưới lá sen, hoặc mõm chạm mép lá.
func _covered() -> bool:
	var shape := fauna.planet.shape
	return not shape.pad_at(dir).is_empty() or not shape.pad_at((dir + head * 3.0 / fauna.planet.radius).normalized()).is_empty()


func pose(delta: float) -> void:
	_phase += speed * delta * info.step / _size
	var t := fauna.clock + _size * 30.0
	var go := clampf(speed / 1.2, 0.0, 1.0)
	var aim := clampf(_clock / _warn, 0.0, 1.0) if mood == Mood.AIM and _lead <= 0.0 else 0.0
	var bite := 1.0 if mood == Mood.STRIKE and _clock < 0.45 else 0.0
	var up := smoothstep(0.0, 0.6, aim)   # vào thế sớm rồi giữ, cho người chơi kịp nhận ra đòn
	var side := 1.0 if _side == 0 else -1.0
	var fast := minf(delta * (26.0 if bite else 11.0), 1.0)
	swing_legs(clampf(0.25 + speed * 0.06, 0.0, 0.7) * go)
	if parts.has("jaw") and move not in ["tail", "ram"]:
		parts.jaw.rotation.x = lerpf(parts.jaw.rotation.x, -(0.08 + 0.65 * aim + 0.75 * bite), minf(delta * 16.0, 1.0))
	match kind:
		"scorpion": _pose_scorpion(t, up, bite, side, fast)
		"bear": _pose_bear(t, up, bite, fast)
		"shark": _pose_shark(t, up, bite, side, fast)
		"croc":
			var tail := 0.0
			var nose := 0.0
			var low := 0.25 if guard and fauna.planet.shape.in_pool(dir, 0.0) else 0.0
			match move:
				"bite": nose = 0.5 * aim - 0.2 * bite
				"lunge":
					nose = 0.2 * aim + 0.1 * bite
					low += 0.14 * aim
				"tail": tail = side * (1.15 * aim - 1.3 * bite)
			_coil(tail, low, nose, fast)
			parts.tail.rotation.y = sin(_phase * 0.7) * 0.35 * go + sin(t * 0.8) * 0.05 + _tilt
			parts.body.scale.y = 1.0 + sin(t * 1.2) * 0.03
		"lizard":
			# Cắn: thu mình cúi thấp. Khạc: ngẩng cao đầu, lửa đầy họng. Quất: cuộn đuôi sang một bên.
			var tail := 0.0
			var nose := 0.0
			var low := 0.0
			match move:
				"bite":
					nose = -0.35 * up + 0.35 * bite
					low = 0.26 * up
				"spit":
					nose = 0.75 * up - 0.4 * bite
					low = -0.12 * up
				"tail":
					tail = side * (1.3 * up - 1.4 * bite)
					low = 0.10 * up
			_coil(tail, low, nose, fast)
			parts.tail.rotation.y = sin(_phase * 0.7) * 0.4 * go + sin(t * 1.1) * 0.12 + _tilt
		"guard": _pose_guard(t, up, bite, side, fast)


## Cá sấu và thằn lằn: cuộn đuôi, hạ thân, ngẩng đầu.
func _coil(tail: float, low: float, nose: float, fast: float) -> void:
	_tilt = lerpf(_tilt, tail, fast)
	_low = lerpf(_low, low, fast)
	rotate_object_local(Vector3.UP, -_tilt * 0.55)
	global_position -= dir * _low
	parts.head.rotation.x = lerpf(parts.head.rotation.x, nose, fast)


## Kẹp: dang rộng hai càng giơ cao. Chích: càng thu lại, đuôi ngửa hết ra sau. Quét: nằm rạp, duỗi thẳng đuôi rồi xoay cả vòng.
func _pose_scorpion(t: float, up: float, bite: float, side: float, fast: float) -> void:
	var tail := sin(t * 1.6) * 0.05
	var claws := Vector2(0.075 * sin(t * 2.0), 0.0)  # dang ra, giơ lên
	var low := 0.0
	var spin := 0.0
	match move:
		"pinch":
			claws += Vector2(0.95 * up - 0.45 * bite, 0.45 * up)
			tail += 0.25 * up
			low = 0.16 * up
		"sting":
			claws += Vector2(-0.25 * up, -0.25 * up)
			tail += 0.75 * up - 1.05 * bite
			low = -0.22 * up
		"whirl":
			tail += 1.25 * maxf(up, bite)
			low = 0.26 * maxf(up, bite)
			spin = side * (-0.7 * up + TAU * smoothstep(0.0, 0.34, _clock) * float(mood == Mood.STRIKE))
	_tilt = lerpf(_tilt, tail, fast)
	_low = lerpf(_low, low, fast)
	_paws = _paws.lerp(claws, fast)
	_turned = spin if mood == Mood.STRIKE else lerpf(_turned, spin, fast) if absf(_turned) < 1.0 else 0.0
	rotate_object_local(Vector3.UP, _turned)
	global_position -= dir * _low
	parts.tail.rotation.x = _tilt
	for i in 2:
		parts["claw%d" % i].rotation = Vector3(_paws.y, (1.0 if i == 0 else -1.0) * _paws.x, 0)


## Cào: giơ một tay. Vồ: thu mình rồi phóng. Đập: đứng hẳn dậy, hai tay giơ cao.
func _pose_bear(t: float, up: float, bite: float, fast: float) -> void:
	var tilt := 0.0
	var low := 0.0
	var paws := Vector2.ZERO
	match move:
		"claw":
			tilt = 0.32 * up + 0.12 * bite
			paws[_side] = 2.0 * up - 0.5 * bite
		"pounce":
			tilt = -0.14 * up + 0.5 * bite
			low = 0.24 * up
			paws = Vector2.ONE * (1.5 * bite - 0.25 * up)
		"slam":
			tilt = 1.0 * up - 0.12 * bite
			low = -0.42 * up
			paws = Vector2.ONE * (2.1 * up + 0.5 * bite)
	_tilt = lerpf(_tilt, tilt, fast)
	_low = lerpf(_low, low, fast)
	_paws = _paws.lerp(paws, fast)
	rotate_object_local(Vector3.RIGHT, _tilt)
	global_position -= dir * _low
	for i in 2:
		parts["leg%d" % i].rotation.x += _paws[i]
		parts["leg%d" % i].rotation.y = (0.5 if i == _side else 0.0) * _paws[i] * (1.0 - 2.0 * i) * 0.4 if move == "claw" else 0.0
	parts.head.rotation.x = sin(t * 1.1) * 0.08 - 0.45 * _tilt


## Húc: nổi hẳn lưng lên, quẫy đuôi dữ dội. Phóng: dựng đứng, thò đầu há miệng khỏi mặt nước. Lượn vòng: vây dựng cao, thân nghiêng, rồi há miệng nằm ngang.
func _pose_shark(t: float, up: float, bite: float, side: float, fast: float) -> void:
	var tilt := 0.0
	var low := 0.0
	var roll := 0.0
	var wag := sin(t * (3.0 + speed)) * 0.45
	match move:
		"ram":
			low = -0.55 * up
			wag = lerpf(wag, sin(t * 26.0) * 0.85, up)
		"leap":
			tilt = 1.05 * up
			low = -1.25 * up
			wag = lerpf(wag, sin(t * 12.0) * 0.5, up)
		"circle":
			if mood == Mood.AIM:
				low = -0.35
				roll = side * 0.45 * float(_lead > 0.0)
				tilt = 0.18 * up
				wag = lerpf(wag, side * 0.9, up)
	if mood == Mood.STRIKE:
		tilt = cos(clampf(_clock / 0.72, 0.0, 1.0) * PI) * 0.8 if move == "leap" else 0.12
		low = 0.0
	_tilt = lerpf(_tilt, tilt, fast)
	_low = lerpf(_low, low, fast)
	_turned = lerpf(_turned, roll, fast)
	rotate_object_local(Vector3.BACK, _turned)
	rotate_object_local(Vector3.RIGHT, _tilt)
	global_position -= dir * _low
	parts.tail.rotation.y = wag


## Giật điện: hạ sát đất, xoay tít, điện nhảy quanh thân. Bắn: bay cao lên, ngửa ra sau, mắt phồng to. Quét: xoay mặt hẳn sang một bên.
func _pose_guard(t: float, up: float, bite: float, side: float, fast: float) -> void:
	var high := 0.0
	var tilt := 0.0
	var turn := sin(t * 0.8) * 0.5 if mood == Mood.ROAM else 0.0
	var eye := 1.0
	match move if mood in [Mood.AIM, Mood.STRIKE] else "":
		"shock":
			high = -0.85 * maxf(up, bite)
			turn = _turned + 0.35 * maxf(up, bite)
			eye = 1.0 - 0.6 * up
		"beam":
			high = 0.55 * up
			tilt = 0.30 * up - 0.15 * bite
			eye = 1.0 + 1.5 * up
		"sweep":
			turn = side * (1.05 * up if mood == Mood.AIM else lerpf(0.6, -0.6, minf(_clock / 0.42, 1.0)))
			tilt = -0.12 * up
			eye = 1.0 + 0.7 * up
	_low = lerpf(_low, high, fast)
	_tilt = lerpf(_tilt, tilt, fast)
	_turned = turn if move == "shock" and high < 0.0 else lerp_angle(_turned, turn, fast)
	parts.body.position.y = 1.9 + sin(t * 1.7) * 0.16 + _low
	parts.body.rotation = Vector3(_tilt, _turned, 0)
	parts.eye.scale = parts.eye.scale.lerp(Vector3.ONE * eye, fast)
