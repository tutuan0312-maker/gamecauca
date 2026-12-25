class_name Perch
extends RefCounted
## Chú mèo đang bám vào một thứ trong làng: ngồi ghế, nằm giường, leo thang, ghé mắt vào ống nhòm.
## Lúc đó vật lý đi bộ nghỉ, người được đặt thẳng vào chỗ. Bị đánh, bị choáng hay bị dời đi nơi khác thì rời ra ngay.

const CLIMB := 2.1        ## leo mấy mét một giây
const OFF := 0.50         ## người cách mặt thang chừng này mét
const SEAT := 0.22        ## mặt ghế cao hơn gót chân lúc ngồi
const HEAD := 0.72        ## nằm thì bàn chân cách giữa giường chừng này mét
const NAP_HP := 40.0
const NAP_EVERY := 300.0  ## ngủ một giấc thì chừng này giây sau mới lại sức được lần nữa
const NAP_LONG := 1.05    ## giấc dài nhất, tính bằng số ngày chạy nhanh

var used := false
var kind := ""            ## seat, bed, climb, scope
var act := {}             ## thứ đang bám vào, xem Handles.gd
var sleep := 0            ## 0 thức, 1 ngủ tới sáng, -1 ngủ tới tối
var dark := 0.0           ## 0..1, màn hình tối đi khi ngủ
var rest := 0.0           ## còn bao nhiêu giây nữa ngủ mới lại sức
var laid := 0.0           ## 0..1, máy quay đã hạ xuống ngang giường

var _p: Player
var _from := Vector3.ZERO  ## chỗ đứng trước khi ngồi, rời ra thì về đây
var _last := Vector3.ZERO
var _goal := Vector3.ZERO
var _going := false        ## đang bước ra
var _held := false         ## phím đi được giữ từ trước thì chưa tính là muốn đứng dậy
var _hp := 0.0
var _s := 0.0              ## 0 chân thang, 1 đầu thang
var _rung := 0.0
var _slept := 0.0
var _passed := false       ## đã qua nửa kia của ngày, giờ chờ mặt trời mọc hoặc lặn
var _dipped := false


func _init(player: Player) -> void:
	_p = player


func take(what: Dictionary) -> void:
	if used or _p.stun > 0.0 or _p.fishing.busy() or _p.vitals.dead:
		return
	_p.chair.leave()
	act = what
	kind = what.kind
	used = true
	_going = false
	_held = true
	_dipped = false
	_from = _p.global_position
	_last = _from
	_hp = Progress.hp
	_p.velocity = Vector3.ZERO
	_p.mode = Player.Mode.WALK
	if kind == "climb":
		var up := _p.up_direction
		_s = 1.0 if up.dot(_from - what.foot) > up.dot(what.head - what.foot) * 0.6 else 0.0
		_rung = 0.0
		if _s > 0.0:  # leo xuống thì xoay cả máy quay vào thang, khỏi kẹt ở phía trong
			_p.blend_camera()
			_p.look_toward(_from - what.out * 5.0)
		Sound.play("rope", -4.0)
	elif kind == "bed":
		Sound.play("door_cloth", -8.0, 0.8)
	elif kind == "scope":
		Sound.play("zoom")
		_p.look_toward(_p.global_position + _view(what.at, what.face) * 10.0, 0.02)
	else:
		Sound.play("step_wood", 0.0, 0.8)


## Hướng thoáng nhất quanh ống nhòm, để ghé mắt vào là thấy xa chứ không thấy vách đá.
func _view(at: Vector3, face: Vector3) -> Vector3:
	var up := _p.up_direction
	var space := _p.get_world_3d().direct_space_state
	var best := face
	var most := -INF
	for i in 24:
		var way := face.rotated(up, TAU * i / 24.0)
		var from := at + up * 1.5 + way * 0.8
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + way * 220.0, 1, [_p.get_rid()]))
		var far := 30.0 if hit.is_empty() else minf(from.distance_to(hit.position), 160.0)
		if far + 6.0 * way.dot(face) > most:
			most = far + 6.0 * way.dot(face)
			best = way
	return best


## Bấm phím để đứng dậy.
func leave() -> void:
	if used and not _going:
		_wake("")
		_going = true
		_goal = _from


## Rời ra ngay lập tức. back: đưa người về chỗ đứng trước đó.
func drop(back := false) -> void:
	if not used:
		return
	_wake("")
	if back and kind != "climb":
		_p.global_position = _from
	_finish()


func _finish() -> void:
	used = false
	_going = false
	kind = ""
	act = {}
	_p.velocity = Vector3.ZERO


## Gọi mỗi nhịp vật lý trước khi đi bộ. Trả về true nếu người đang được giữ ở đây.
func hold(delta: float, input: Vector2) -> bool:
	if not used:
		return false
	var p := _p
	if p.global_position.distance_to(_last) > 1.5 or p.mode != Player.Mode.WALK or act.has("node") and not is_instance_valid(act.node):
		drop()  # bị dời đi nơi khác: hồi sinh, đổi hành tinh, bảng admin
		return false
	if p.stun > 0.0 or p.no_fly or p.vitals.dead or p.body.flinch > 0.6 or p.push.length() > 9.0 or p.fishing.busy():
		drop(true)
		return false
	if input == Vector2.ZERO:
		_held = false
	if _going:
		_slide(_goal, delta)
		if p.global_position.distance_to(_goal) < 0.06:
			_finish()
	elif kind == "climb":
		_climb(delta, input)
	else:
		_slide(_place(), delta)
		if sleep != 0:
			_doze(delta)
		if input != Vector2.ZERO and not _held or Input.is_action_just_pressed("jump"):
			leave()
	_last = p.global_position
	p.velocity = Vector3.ZERO
	return used


## Hoạt cảnh và độ tối của màn hình, gọi mỗi khung hình.
func animate(delta: float) -> void:
	rest = maxf(rest - delta, 0.0)
	var body := _p.body
	var resting := used and not _going
	laid = move_toward(laid, float(resting and kind == "bed"), delta * 2.2)
	dark = move_toward(dark, float(sleep != 0), delta * (0.8 if sleep != 0 else 1.6))
	body.held = used and kind in ["seat", "bed", "climb"]
	body.lie = smoothstep(0.0, 1.0, laid)
	body.asleep = sleep != 0
	body.perch_sit = move_toward(body.perch_sit, float(resting and kind == "seat"), delta * 5.0)
	body.climb = move_toward(body.climb, float(resting and kind == "climb"), delta * 5.0)
	if used and kind == "bed":
		Sound.keep("cat_purr", 1.6 if sleep != 0 else 0.7, 1.0, Vector3.INF, "nap")


func _slide(to: Vector3, delta: float) -> void:
	var at := _p.global_position
	_p.global_position = at.lerp(to, 1.0 - exp(-9.0 * delta)).move_toward(to, delta * 0.8)


## Chỗ đặt bàn chân, tính theo thứ đang ngồi (xích đu thì theo nhịp đưa).
func _place() -> Vector3:
	var p := _p
	var up := p.up_direction
	var at: Vector3 = act.at
	var face: Vector3 = act.face
	if act.has("node"):
		var node: Node3D = act.node
		at = node.global_transform * (act.local as Vector3)
	match kind:
		"seat":
			p.face(face)
			return at - up * SEAT
		"bed":
			# Nằm nghiêng, mặt quay về phía lúc nãy đứng.
			var look := face.cross(up).normalized()
			var side := 1.0 if look.dot(_from - at) >= 0.0 else -1.0
			p.body.lie_side = side
			p.face(look * side)
			return at - face * HEAD
	return _from


func _climb(delta: float, input: Vector2) -> void:
	var p := _p
	var foot: Vector3 = act.foot
	var head: Vector3 = act.head
	var out: Vector3 = act.out
	var pull := input.y if absf(input.y) > 0.1 else 0.0
	var before := _s
	_s = clampf(_s + pull * CLIMB * delta / foot.distance_to(head), 0.0, 1.0)
	p.face(-out)
	_slide(foot.lerp(head, _s) + out * OFF, delta)
	var gone := (_s - before) * foot.distance_to(head)
	p.body.climb_phase += gone * 5.2
	_rung += absf(gone)
	if _rung > 0.55:
		_rung = 0.0
		Sound.at(act.get("step", "step_wood"), p.global_position, 3.0)
	if Input.is_action_just_pressed("jump"):
		p.global_position += out * 0.25
		_finish()
		p.velocity = out * 2.0
	elif _s >= 1.0 and pull > 0.0:
		_going = true
		_goal = act.top
	elif _s <= 0.0 and pull < 0.0 and not _held:
		if not act.has("wet"):
			_going = true
			_goal = foot + out * (OFF + 0.2)
		elif not _dipped:
			_dipped = true
			Sound.at("splash", p.global_position, -8.0, 1.4)
			p.say(act.wet)


# ---------------------------------------------------------------- ngủ

func is_day() -> bool:
	return _sun() > 0.0


func _sun() -> float:
	return _p.up_direction.dot(_p.game.orbit.sun_dir)


## to: 1 ngủ tới sáng, -1 ngủ tới tối. Thời gian chạy nhanh như khi giữ T.
func nap(to: int) -> void:
	var game := _p.game
	if game.hud.threat.level > 0:
		_p.say("Có thú dữ quanh đây, nhắm mắt sao nổi")
		return
	if game.events.touch > 0.3 and game.events.state == EventDirector.State.ACTIVE:
		_p.say("Trời đang thế này thì chưa ngủ được")
		return
	sleep = to
	_slept = 0.0
	_passed = false
	_hp = Progress.hp


func _doze(delta: float) -> void:
	var game := _p.game
	game.orbit.rush = true
	_slept += delta
	var sun := _sun()
	_passed = _passed or sun * sleep < -0.02
	if Progress.hp < _hp - 0.5:
		_wake("Giật mình tỉnh giấc")
	elif game.hud.threat.level > 0:
		_wake("Có tiếng động gần đây. Tỉnh cả ngủ")
	elif _passed and sun * sleep > 0.12 or _slept > game.orbit.fast_day * NAP_LONG:
		_rise()


## Ngủ đủ giấc.
func _rise() -> void:
	var words := "Trời sáng rồi" if sleep > 0 else "Trời tối rồi"
	if rest <= 0.0:
		rest = NAP_EVERY
		var had := Progress.hp
		Progress.hp = minf(Progress.hp + NAP_HP, maxf(Rules.max_hp(), Progress.hp))
		Progress.warmth = Rules.NORMAL
		Progress.changed.emit()
		words += ". Ngủ ngon quá" + ("   ·   +%d máu" % roundi(Progress.hp - had) if Progress.hp > had + 0.5 else "")
	else:
		words += ". Mới ngủ dậy lúc nãy nên người không khoẻ thêm"
	Progress.note("nap")
	Sound.play("cat_happy", -4.0)
	_wake(words)


func _wake(words: String) -> void:
	if sleep == 0:
		return
	sleep = 0
	_p.game.orbit.rush = false
	if words != "":
		_p.say(words)


# ---------------------------------------------------------------- phím

## Dòng nhắc lúc đang bám.
func words() -> String:
	match kind:
		"climb":
			return "W: leo lên   ·   S: leo xuống   ·   Space: buông tay"
		"bed":
			if sleep != 0:
				return "Đang ngủ   ·   Space: dậy"
			return "F: ngủ tới tối   ·   E: ngủ tới sáng   ·   Space: dậy" if is_day() else "F: ngủ tới sáng   ·   E: ngủ tới tối   ·   Space: dậy"
		"scope":
			return "F: rời ống nhòm"
	return ("F: %s   ·   Space: đứng dậy" % act.play) if act.has("play") else ""


## F, hoặc E khi `other`.
func press(other := false) -> void:
	if _going:
		return
	if kind == "bed" and sleep == 0:
		nap((-1 if is_day() else 1) * (-1 if other else 1))
	elif kind == "scope" and not other:
		leave()
