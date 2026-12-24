class_name Hunter
extends Animal
## Thú dữ: đi loanh quanh, thấy người thì đuổi, vận đòn có vòng đỏ báo trước rồi mới đánh.
## Đòn đánh rơi đúng chỗ vòng đỏ, nên bước ra khỏi vòng là né được.

enum Mood { ROAM, ALERT, CHASE, AIM, STRIKE, REST }

const LEASH := 62.0   ## đuổi xa nhà quá mức này thì thôi
const PATIENCE := 15.0

var mood := Mood.ROAM
var mark := WarnMark.new()

var _clock := 0.0
var _sense := 0.0
var _saw := false
var _from := Vector3.ZERO
var _spot := Vector3.ZERO
var _struck := false
var _warn := 2.0
var _bolt: MeshInstance3D
var _call := Label3D.new()


func _ready() -> void:
	add_child(mark)
	_call.text = "!"
	_call.font_size = 190
	_call.pixel_size = 0.006
	_call.outline_size = 40
	_call.modulate = Color(1.0, 0.25, 0.12)
	_call.outline_modulate = Color(0.12, 0.02, 0.02)
	_call.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_call.position.y = 2.9
	_call.visible = false
	add_child(_call)


func setup(p_fauna: Fauna, p_kind: String, at: Vector3, p_herd: Dictionary) -> void:
	super(p_fauna, p_kind, at, p_herd)
	if info.style in ["spit", "beam"]:
		_bolt = MeshInstance3D.new()
		var lp := LowPoly.new(3)
		lp.glow = 0.9
		if info.style == "spit":
			lp.blob(Vector3.ZERO, Vector3.ONE * 0.42, "ff8a24", 0.18, 8, 6)
		else:
			lp.cone(Vector3.ZERO, 1.0, 1.0, 1.0, 7, "ff3a2a")
		_bolt.mesh = lp.mesh(AnimalForms.material())
		_bolt.top_level = true
		_bolt.visible = false
		_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_bolt)


func away(_delta: float) -> void:
	if mood != Mood.ROAM:
		_turn(Mood.ROAM)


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
	_call.visible = mood in [Mood.ALERT, Mood.CHASE, Mood.AIM]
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
			_face(flat, delta)
			speed = move_toward(speed, 0.0, delta * 12.0)
			if _clock > 0.6:
				_turn(Mood.CHASE if _saw else Mood.ROAM)
		Mood.CHASE:
			var lost := _clock > PATIENCE or home.distance_to(dir) * fauna.planet.radius > LEASH or p.clearance > 9.0 and _clock > 3.0
			if lost or not fauna.prey():
				_turn(Mood.REST)
			elif gap < info.reach and p.clearance < 4.5 and fauna.grace <= 0.0 and fauna.aiming < 2 and (_saw or gap < 3.0):
				_aim(p)
			elif gap > info.reach * 0.75:
				walk(flat, info.run, delta)
			else:
				_face(flat, delta)
				speed = move_toward(speed, 0.0, delta * 12.0)
		Mood.AIM:
			_face(_spot - global_position, delta)
			speed = move_toward(speed, 0.0, delta * 20.0)
			var k := _clock / _warn
			mark.fill(k)
			_wind_up(k)
			if not fauna.prey():
				_turn(Mood.REST)
			elif k >= 1.0:
				_from = dir
				_struck = false
				_turn(Mood.STRIKE)
		Mood.STRIKE:
			_strike(delta)
		Mood.REST:
			_goal = home
			stroll(info.walk * 1.6, delta)
			if _clock > 3.2:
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
		mark.visible = false
		lift = 0.0
		if _bolt:
			_bolt.visible = false
	_speak(next)
	mood = next
	_clock = 0.0
	_think = 0.0


## Mỗi loài một tiếng gầm khi phát hiện, khi vận đòn và khi ra đòn.
func _speak(next: Mood) -> void:
	match next:
		Mood.ALERT:
			Sound.play("seen")
			Sound.at(kind + "_warn", global_position)
		Mood.AIM: Sound.at("aim" if info.style == "beam" else kind + "_warn", global_position, -2.0, 1.12)
		Mood.STRIKE: Sound.at(kind + "_hit" if info.style in ["spit", "beam"] else "swing", global_position)
		Mood.REST:
			if mood == Mood.CHASE and visible:
				Sound.play("relief", -5.0)


## Nhìn thấy (không bị đá chắn) hoặc nghe thấy người chơi.
func _notice(gap: float) -> bool:
	var p := fauna.game.player
	if not fauna.prey() or p.clearance > 10.0:
		return false
	if info.has("hear"):
		# Cá sấu ngủ lim dim: chỉ nghe tiếng chạy, nhảy và đai tên lửa; đi thường thì phải sát bên mới biết.
		var loud := fauna.noise > 0.0 or p.jet == 2 or p.sprinting() or p.mode == Player.Mode.WALK and not p.is_on_floor()
		return gap < (info.hear if loud or mood != Mood.ROAM else info.sight)
	var sight: float = info.sight * (1.3 if p.sprinting() or mood != Mood.ROAM else 1.0)
	if gap > sight:
		return false
	return _ray(global_position + dir * 1.5 * _size, p.global_position + p.up_direction * 1.3).is_empty()


func _face(way: Vector3, delta: float) -> void:
	way -= dir * way.dot(dir)
	if way.length() < 0.05:
		return
	head = (head - dir * head.dot(dir)).normalized()
	head = head.rotated(dir, clampf(head.signed_angle_to(way.normalized(), dir), -5.0 * delta, 5.0 * delta))


func _aim(p: Player) -> void:
	_turn(Mood.AIM)
	_warn = Rules.now().warn
	# Vòng đỏ rơi đúng chỗ người chơi đang đứng.
	var up := p.global_position.normalized()
	var hit := _ray(p.global_position + up * 0.6, p.global_position - up * 7.0)
	_spot = hit.position if hit else up * fauna.planet.floor_radius(up)
	mark.place(_spot, info.mark, [p.get_rid()])


## Lấy đà: chồm lên, há miệng, tích lửa, chỉnh tia ngắm.
func _wind_up(k: float) -> void:
	match info.style:
		"spit":
			_bolt.visible = true
			_bolt.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * (0.2 + 0.9 * k)), _mouth())
		"beam":
			_draw_beam(0.012 + 0.012 * absf(sin(_clock * lerpf(8.0, 40.0, k))))


func _mouth() -> Vector3:
	return parts.head.global_transform * Vector3(0, 0.05, -1.05) if parts.has("head") else parts.eye.global_position


func _draw_beam(wide: float) -> void:
	var a := _mouth()
	var way := _spot - a
	var side := way.cross(dir).normalized()
	_bolt.visible = true
	_bolt.global_transform = Transform3D(Basis(side * wide, way, side.cross(way.normalized()) * wide), a)


func _strike(delta: float) -> void:
	var goal := _spot.normalized()
	match info.style:
		"pounce":
			var k := minf(_clock / 0.32, 1.0)
			var stop := goal.slerp(_from, minf(1.1 / maxf(_from.distance_to(goal) * fauna.planet.radius, 1.1), 1.0))
			var next := _from.slerp(stop, k)
			if allowed(next):
				dir = next
			lift = sin(k * PI) * 0.9
			if k >= 1.0 and not _struck:
				_land()
				fauna.dust.emit(_spot + goal * 0.4, goal * 2.0, 1.6, 0.9)
			if _clock > 0.8:
				_turn(Mood.REST)
		"leap":
			# Cá mập phóng khỏi mặt nước, vọt qua chỗ vòng đỏ rồi rơi xuống phía bên kia.
			var k := minf(_clock / 0.95, 1.0)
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
			var k := minf(_clock / 0.45, 1.0)
			var at := _mouth().lerp(_spot, k) + dir * sin(k * PI) * 2.2
			_bolt.visible = k < 1.0
			_bolt.global_transform = Transform3D(Basis(Vector3(0.6, 0.8, 0).normalized(), _clock * 20.0).scaled(Vector3.ONE * 1.1), at)
			if k >= 1.0 and not _struck:
				_land()
				for i in 8:
					fauna.dust.emit(_spot + goal * 0.5, TerrainShape.random_dir(_rng) * 4.0 + goal * 4.0, 1.0, 0.8)
			if _clock > 0.9:
				_turn(Mood.REST)
		"beam":
			_draw_beam(0.16 * maxf(1.0 - _clock / 0.35, 0.0) + 0.001)
			if not _struck:
				# Tấm vỏ tàu che được tia: kiểm tra đường từ mắt robot tới người chơi.
				var p := fauna.game.player
				if _ray(_mouth(), p.global_position + p.up_direction * 1.1).is_empty():
					_land()
				_struck = true
			if _clock > 0.7:
				_turn(Mood.REST)


func _land() -> void:
	_struck = true
	mark.visible = false
	Sound.at("fire_hit" if info.style == "spit" else kind + "_hit", mark.center)
	var p := fauna.game.player
	if not mark.covers(p.global_position):
		return
	var out := p.global_position - _from * p.global_position.length()
	out -= p.up_direction * out.dot(p.up_direction)
	fauna.strike(info, (out.normalized() if out.length() > 0.1 else head) * 9.0 + p.up_direction * 5.0)


func _splash() -> void:
	Sound.at("splash_big", global_position)
	for i in 10:
		fauna.dust.emit(dir * (fauna.planet.radius + 0.3), TerrainShape.random_dir(_rng) * 3.0 + dir * _rng.randf_range(3.0, 7.0), 0.9, 1.0)


## Cá mập chỉ ở dưới nước sâu; loài khác tránh nước như thường.
func allowed(d: Vector3) -> bool:
	if info.has("water"):
		return fauna.planet.shape.raw_height(d) < -2.5
	return super(d)


func _blocked(way: Vector3, far: float) -> bool:
	if info.has("water"):
		return not allowed((dir + way * (far + 3.0) / fauna.planet.radius).normalized())
	return super(way, far)


func _find_ground(delta: float) -> void:
	if not info.has("water"):
		super(delta)
		return
	# Bơi chìm, chỉ ló vây; chui xuống dưới lá sen.
	var under := not fauna.planet.shape.pad_at(dir).is_empty() or not fauna.planet.shape.pad_at((dir + head * 3.0 / fauna.planet.radius).normalized()).is_empty()
	_ground = lerpf(_ground, fauna.planet.radius - (2.3 if under and mood != Mood.STRIKE else 0.75), 1.0 - exp(-4.0 * delta))
	_up = dir


func pose(delta: float) -> void:
	_phase += speed * delta * info.step / _size
	var t := fauna.clock + _size * 30.0
	var go := clampf(speed / 1.2, 0.0, 1.0)
	var aim := clampf(_clock / _warn, 0.0, 1.0) if mood == Mood.AIM else 0.0
	var bite := 1.0 if mood == Mood.STRIKE and _clock < 0.45 else 0.0
	swing_legs(clampf(0.25 + speed * 0.06, 0.0, 0.7) * go)
	if parts.has("jaw"):
		parts.jaw.rotation.x = lerpf(parts.jaw.rotation.x, -(0.08 + 0.65 * aim + 0.75 * bite), minf(delta * 16.0, 1.0))
	match kind:
		"scorpion":
			parts.tail.rotation.x = lerpf(parts.tail.rotation.x, 0.35 * aim - 0.85 * bite + sin(t * 1.6) * 0.05, minf(delta * 18.0, 1.0))
			for i in 2:
				parts["claw%d" % i].rotation.y = (1.0 if i == 0 else -1.0) * (0.25 * sin(t * 2.0) * 0.3 + 0.45 * aim)
		"bear":
			# Đứng chồm lên trước khi vồ.
			rotate_object_local(Vector3.RIGHT, 0.62 * smoothstep(0.0, 0.7, aim))
			parts.head.rotation.x = sin(t * 1.1) * 0.08 - 0.25 * aim
		"shark":
			parts.tail.rotation.y = sin(t * (3.0 + speed)) * 0.45
			if mood == Mood.STRIKE:
				rotate_object_local(Vector3.RIGHT, cos(clampf(_clock / 0.95, 0.0, 1.0) * PI) * 0.8)
		"croc":
			parts.tail.rotation.y = sin(_phase * 0.7) * 0.35 * go + sin(t * 0.8) * 0.05
			parts.body.scale.y = 1.0 + sin(t * 1.2) * 0.03
		"lizard":
			parts.tail.rotation.y = sin(_phase * 0.7) * 0.4 * go + sin(t * 1.1) * 0.12
			parts.head.rotation.x = 0.35 * aim - 0.3 * bite
		"guard":
			parts.body.position.y = 1.9 + sin(t * 1.7) * 0.16
			parts.body.rotation.y = sin(t * 0.8) * 0.5 if mood == Mood.ROAM else 0.0
			parts.eye.scale = Vector3.ONE * (1.0 + 0.6 * aim)
