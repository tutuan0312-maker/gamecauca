class_name Fishing
extends Node3D
## Câu cá: giữ chuột trái lấy đà -> thả để quăng -> chờ cá cắn -> giằng co.
## Giằng co là một thanh kéo co (`pull`): bấm đúng thì nghiêng về mình, bấm trượt thì nghiêng về cá.
## Có hai kiểu nốt: bấm và giữ. Mỗi số sao dùng bộ phím và kiểu nốt riêng, xem FishCatalog.LEVELS.
## Hết nhạc của chặng cuối là tới đoạn kéo lên bờ (`haul`): thanh tụt dần, bấm Space liên tục đẩy qua vạch đích thì bắt được.
## Chặng trước đó và trận đặc biệt thì đầy thanh hay hết nhạc mà hơn nửa thanh là thắng. Cạn thanh lúc nào cũng là cá sổng.

const SPACE := 0  ## phím Space; 1 tới 4 là Q W E R
const NAMES: Array[String] = ["SPACE", "Q", "W", "E", "R"]
const SCALE: Array[float] = [1.0, 1.122, 1.26, 1.498, 1.682, 2.0, 2.245, 2.52]  ## thang năm âm, bấm đúng nốt nào cũng thuận tai
## Nhịp của các nốt trong một ô nhạc bốn phách, mỗi mức khó vài kiểu, chọn ngẫu nhiên từng ô.
const RHYTHMS := [
	[[0.0, 1.0, 2.0, 3.0], [0.0, 1.0, 2.0, 3.0], [0.0, 1.0, 2.0]],
	[[0.0, 1.0, 2.0, 3.0], [0.0, 1.5, 2.0, 3.0], [0.0, 1.0, 2.5, 3.0]],
	[[0.0, 1.0, 2.0, 3.0], [0.0, 1.0, 1.5, 3.0], [0.0, 1.5, 2.0, 3.0], [0.0, 0.5, 2.0, 3.0]],
	[[0.0, 1.0, 2.0, 3.0], [0.0, 0.5, 1.5, 3.0], [0.0, 1.0, 1.5, 2.5], [0.0, 1.5, 2.0, 3.0]],
]
const IN_TIME := 0.12    ## bấm lệch phách không quá chừng này giây là đúng nhịp
const START := 0.4        ## thanh kéo co lúc mới vào trận
const SNATCH := 0.12      ## giật cần đúng lúc cá cắn thì được lợi thêm chừng này
const WEIGHT := {"tap": 1.0, "hold": 2.0}  ## một nốt giữ đáng giá bằng mấy nốt bấm
const HOLD_BEATS := 2.0
const CENTER := Vector2(0.5, 0.43)  ## chỗ của nốt giữ và nút Space lớn trên màn hình
const TOP := 0.66         ## chặng cuối: còn nhạc thì thanh chỉ lên được tới đây
const LINE := 0.92        ## vạch đích của đoạn kéo lên bờ
const BREATH := 0.5       ## mới vào đoạn cuối, thanh chưa tụt trong chừng này giây
const TIRE := 0.04        ## càng kéo lâu thanh càng tụt nhanh: thêm chừng này phần mỗi giây
const CALM := 2.5         ## giằng co xong, thú dữ còn để yên chừng này giây
const SURE := 4.0         ## cá chắc chắn câu được thì sau chừng này giây tự lên bờ
const TOUCH := 0.18       ## đang khoe cá mà bấm rồi thả ngay thì chỉ cất cá, không quăng
const GAP := 1.0          ## xong trận bao lâu mới nhận phím đi và phím nhảy

enum State { IDLE, CHARGE, CAST, WAIT, BITE, REEL, SHOW }

signal message(text: String)
signal judged(note: Dictionary, ok: bool)
signal deeper(stage: int, all: int)  ## thắng một chặng, cá lặn sâu hơn
signal duel_over(won: bool)  ## xong trận giằng co đặc biệt (Kraken)
signal swapped(id: String)  ## túi đầy, vừa bỏ một ô để lấy viên ngọc mới
signal caught(fish: Dictionary, size_cm: float, result: Dictionary)

@export var min_throw := 7.0
@export var max_throw := 17.0
@export var bite_time := 1.0       ## báo "cá cắn câu" bao lâu rồi mới giằng co
@export var wait_time := Vector2(3.0, 10.0)

var state := State.IDLE
var power := 0.0      ## lực quăng 0..1
var hits := 0
var misses := 0
var pull := START     ## thanh kéo co: 0 là cá thắng, 1 là mình thắng
var stage := 1        ## chặng thứ mấy, cá 5 sao mới có nhiều chặng
var haul := -1.0      ## đã vào đoạn kéo lên bờ bao lâu, <0 là chưa tới
var thump := 0.0      ## vừa bấm Space trong đoạn đó, tắt dần về 0
var snatched := false ## đã giật cần đúng lúc cá cắn
var notes: Array[Dictionary] = []  ## các nốt đang hiện, cũ nhất ở đầu: {digit, kind, len, at, age, due, held}; due: bấm lúc age bằng số này là đúng nhịp
var fish: Dictionary = {}
var wish := ""          ## bảng admin: loài sẽ cắn câu, bỏ trống thì ngẫu nhiên
var spare := 0          ## vừa câu được mà túi đầy: còn bấy nhiêu viên ngọc nằm ngoài túi
var sure := false  ## bảng admin: bấm trượt hết vẫn câu được
var fight: Dictionary = {}  ## lượt giằng co đang diễn ra, xem FishCatalog.fight()
var duel := 0.0         ## >0: trận đặc biệt dài chừng này giây, không tính vào sổ cá
var _spot := {}       ## chỗ câu đang dùng, xem Planet.fishing_spot()
var rng := RandomNumberGenerator.new()

var _player: Player
var _calm := 0.0        ## thú dữ còn để yên bao lâu
var _rest := 0.0        ## vừa giằng co xong: bấm Space thừa không làm nhân vật nhảy
var _clock := 0.0
var _turn := 0.0
var _velocity := Vector3.ZERO
var _float_dir := Vector3.UP
var _aim := Vector3.FORWARD    ## hướng quăng, nằm ngang
var _reach := 10.0             ## cá đang cách người bao xa (mét)
var _reach_start := 10.0
var _swim := Vector2.ZERO      ## cá lệch khỏi tâm: x = phải, y = ra xa
var _swim_speed := Vector2.ZERO
var _swim_goal := Vector2.ZERO
var _swim_turn := 0.0
var _leap := -1.0              ## 0..1 khi cá đang nhảy lên
var _hooked: MeshInstance3D
var _wake: CPUParticles3D
var _nibble := 0.0
var _score: Array[Dictionary] = []  ## các nốt chưa tới lượt: {t, digit, kind, len}
var _load := 1.0        ## tổng giá trị các nốt của chặng này
var _fresh := false     ## từ lúc giơ cá lên đã thả hết phím đi chưa
var _rod: Node3D
var _shaft: ShaderMaterial  ## thân cần
var _coil: MeshInstance3D   ## xúc tu quấn quanh cần câu Kraken
var _tip: Node3D
var _bobber: MeshInstance3D
var _line := ImmediateMesh.new()
var _line_mat := StandardMaterial3D.new()
var _splash: CPUParticles3D
var _trophy: MeshInstance3D
var _still := 0.0       ## đã đứng yên bao lâu
var _again := false     ## đang lấy đà bằng chính cú bấm vừa cất cá
var groove := 0         ## bấm đúng nhịp liền mấy vòng
var _astray := 0.0      ## nốt đã lệch xa tiếng nhạc bao lâu
var _streak := 0        ## bấm đúng liền mấy vòng: nốt nhạc cao dần


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	rng.randomize()
	_player = get_parent()
	_build_visuals.call_deferred()


func busy() -> bool:
	return state != State.IDLE


## Đang khoe cá mà bấm phím đi thì cất cá và đi luôn. Phím W còn giữ dở từ trận giằng co thì không tính.
func _wants_go() -> bool:
	var going := false
	for move: String in ["move_left", "move_right", "move_back", "move_forward"]:
		going = going or Input.is_action_pressed(move)
	_fresh = _fresh or not going
	return going and _fresh and _clock > GAP


## Vừa giằng co xong, chưa nhận phím đi và phím nhảy.
func resting() -> bool:
	return _rest > 0.0


## Đang dở một kịch bản ẩn hay ở trong khu khó thì không quăng câu được.
func barred() -> bool:
	return _player.planet.secret.active or _player.planet.zone.showing() or _player.perch.used


## Thú dữ phải để yên: đang giằng co, vừa giằng co xong, trận đặc biệt, hoặc đang chọn ô để lấy viên ngọc mới.
func sheltered() -> bool:
	return state == State.REEL or _calm > 0.0 or duel > 0.0 or state == State.SHOW and spare > 0


## Bị đánh trúng lúc đang câu: tuột dây, không mất ngọc.
func interrupt(why: String) -> void:
	if state != State.SHOW:
		Sound.play("snap_line")
		message.emit(why)
	cancel()


func cancel() -> void:
	state = State.IDLE
	spare = 0
	duel = 0.0
	fish = {}
	notes.clear()
	_clear_trophy()


func _unhandled_input(event: InputEvent) -> void:
	if _player.planet == null or _player.piloting:
		return
	if event.is_action_pressed("fish"):
		match state:
			State.IDLE:
				_begin()
			State.WAIT:
				message.emit("Đã thu dây")
				Sound.play("cast", -6.0, 0.7)
				cancel()
			State.SHOW:
				if _clock > GAP:
					cancel()
					_begin()
					_again = state == State.CHARGE
	elif event.is_action_released("fish") and state == State.CHARGE:
		if _again and _clock < TOUCH:
			cancel()
		else:
			_throw()
	elif state == State.BITE and event.is_action_pressed("jump") and not event.is_echo():
		snatch()
	elif state == State.REEL and not event.is_echo():
		for digit in NAMES.size():
			var action := "jump" if digit == SPACE else "note_%d" % digit
			if event.is_action_pressed(action):
				press(digit)
			elif event.is_action_released(action):
				release(digit)


## Giằng co ngay với một con vật khổng lồ ở hướng `at`, không cần quăng câu.
func start_duel(what: Dictionary, at: Vector3, seconds: float) -> void:
	cancel()
	duel = seconds
	fish = what
	_spot = {name = "", zone = "", at = at, level = at.length(), reach = 99.0}
	_float_dir = at.normalized()
	_bobber.global_position = at
	var up := _player.up_direction
	_aim = ((at - _player.global_position) - up * (at - _player.global_position).dot(up)).normalized()
	_player.face(_aim)
	state = State.BITE
	_clock = 0.0
	snatched = false
	_strike_bell()


## Bài nhạc của mức khó này.
func _song() -> String:
	return "fight_%d" % mini(fish.level, 4)


## Một phách dài bao nhiêu giây.
func _beat() -> float:
	return 60.0 / SoundBank.MUSIC[_song()].bpm


func _strike_bell() -> void:
	Sound.play("bite")
	Sound.at("splash", _bobber.global_position)
	# Canh cho lúc hết "cá cắn câu" là phách thứ tư của ô đếm: vòng đầu tiên hiện ra, bấm nó đúng đầu ô nhạc sau.
	Sound.song(_song(), 3.0 * _beat() - bite_time)


func _begin() -> void:
	_again = false
	if barred() or _player.vitals and (_player.vitals.safe() or _player.vitals.dead) or _player.stun > 0.0:
		return
	if _player.mode != Player.Mode.WALK or not _player.is_on_floor():
		message.emit("Hãy đáp xuống trước khi câu")
		return
	_spot = _player.planet.fishing_spot(_player.global_position)
	if _spot.is_empty():
		message.emit("Quanh đây không có chỗ câu")
		return
	if _spot.zone == "pool" and _player.planet.at_spot(_player.global_position):
		var owner_fish := FishCatalog.pool_fish(_player.planet.planet_id)
		if owner_fish.night and wish == "" and not _player.planet.is_night(_player.global_position):
			message.emit("%s chỉ cắn câu khi trời tối. Giữ T cho đêm tới nhanh" % owner_fish.name)
			return
	state = State.CHARGE
	_clock = 0.0
	Sound.play("charge")


func _throw() -> void:
	var up := _player.up_direction
	var look := _player.look_direction()
	var flat := (look - up * look.dot(up)).normalized()
	_player.face(flat)
	_aim = flat
	_velocity = (flat + up * 0.65).normalized() * lerpf(min_throw, max_throw, power)
	_bobber.global_position = _player.global_position + up * 2.4 + flat * 0.8
	state = State.CAST
	_clock = 0.0
	Sound.play("cast")
	_player.planet.fauna.noise = 1.0  # cá sấu nghe thấy


## Cá vừa cắn mà giật cần ngay thì vào trận có lợi thế.
func snatch() -> void:
	if snatched:
		return
	snatched = true
	_player.body.yank = 1.0
	_burst(0.9)
	Sound.play("note", 0.0, SCALE[4])


func _hook() -> void:
	state = State.REEL
	_clock = 0.0
	hits = 0
	misses = 0
	stage = 1
	haul = -1.0
	_streak = 0
	groove = 0
	pull = START + SNATCH * float(snatched)
	fight = FishCatalog.fight(fish, rng)
	if duel > 0.0:
		fight.beats = roundi(duel / (4.0 * _beat()) * 4.0)
	notes.clear()
	_compose(0)
	var up := _player.global_position.normalized()
	_reach_start = maxf(up.angle_to(_float_dir) * _spot.level, 6.0)
	_reach = _reach_start
	_swim = Vector2.ZERO
	_swim_speed = Vector2.ZERO
	_swim_turn = 0.0
	_leap = -1.0
	_hooked = FishModel.create(fish) if duel <= 0.0 else MeshInstance3D.new()
	_hooked.scale = Vector3.ONE * float(fish.get("big", lerpf(1.3, 2.3, clampf(fish.size.y / 120.0, 0.0, 1.0))))
	add_child(_hooked)


## Xếp các nốt theo nhịp nhạc từ ô nhạc thứ `bar`. Mỗi nốt hiện ra trước phách của nó đúng một phách.
func _compose(bar: int) -> void:
	_score.clear()
	_load = 0.0
	var first := bar
	var kinds: Array = RHYTHMS[mini(fish.level, 4) - 1]
	# Nốt giữ chiếm gần trọn một ô.
	var special: Array[String] = []
	special.assign(fight.special)
	special.shuffle()
	while _load < fight.beats:
		var kind := "tap"
		if bar > first and not special.is_empty() and (bar - first) % 2 == 1:
			kind = special.pop_front()
			special.append(kind)
		if kind == "hold":
			_write(bar, 0.0, "hold", HOLD_BEATS)
			_write(bar, 3.0)
		else:
			for at: float in kinds[rng.randi() % kinds.size()] if bar > first else kinds[0]:
				if _load < fight.beats:
					_write(bar, at)
		bar += 1


func _write(bar: int, at: float, kind := "tap", beats := 0.0) -> void:
	_score.append({t = (bar * 4.0 + at) * _beat(), digit = _next_note(), kind = kind, len = beats * _beat()})
	_load += WEIGHT[kind]


func _process(delta: float) -> void:
	if _bobber == null or _player.planet == null:
		return
	_clock += delta
	_rest -= delta
	_calm = CALM if state == State.REEL else _calm - delta
	_still = 0.0 if _player.velocity.length() > 0.6 else _still + delta
	if state == State.SHOW and _wants_go():
		cancel()
	match state:
		State.CHARGE:
			power = pingpong(_clock * 0.9, 1.0)
		State.CAST:
			_fly_bobber(delta)
		State.WAIT:
			_nibble = maxf(_nibble - delta * 3.0, 0.0)
			if rng.randf() < delta * 0.5:
				_nibble = 0.5
				Sound.at("nibble", _bobber.global_position)
			if _clock > _turn:
				_bite()
		State.BITE:
			if _clock > bite_time:
				_hook()
		State.REEL:
			_reel(_follow(delta))
		State.SHOW:
			if _clock > (20.0 if spare > 0 else 9.0):
				cancel()
	_draw_scene(delta)


func _fly_bobber(delta: float) -> void:
	var planet := _player.planet
	var from := _bobber.global_position
	var up := from.normalized()
	_velocity -= up * 14.0 * delta
	var to := from + _velocity * delta
	var surface: float = _spot.level
	if from.length() > surface and to.length() <= surface and planet.can_fish(to, _spot.zone):
		_float_dir = to.normalized()
		_bobber.global_position = _float_dir * surface
		_burst(1.0)
		Sound.at("bobber", _bobber.global_position)
		_player.planet.fauna.noise = 1.0
		state = State.WAIT
		_clock = 0.0
		_turn = rng.randf_range(wait_time.x, wait_time.y if Progress.glove else wait_time.x + 2.0) * (1.0 - Perks.share("bite"))
		return
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [_player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit or to.length() < planet.radius or _clock > 5.0:
		var cloud := not planet.islands.is_empty()
		if planet.at_spot(_player.global_position):
			_lose("Trượt rồi. Hãy quăng ra %s" % ("biển mây trước mặt" if cloud else "giữa vùng nước" if _spot.zone != "" else "chỗ sâu của " + String(_spot.name).to_lower()))
		else:
			_lose("Ở đây không có cá. Cá của %s sống trên mây!" % planet.planet_name if cloud else "Ở đây không có cá. %s gần nhất cách %d m" % [_spot.name, roundi(_player.global_position.distance_to(_spot.at))])
		return
	_bobber.global_position = to


func _bite() -> void:
	if duel <= 0.0 and wish == "" and _spot.zone == "" and _player.game.ride.tempt():
		return
	fish = FishCatalog.GLOVE if not Progress.glove else FishCatalog.pick(_player.planet.planet_id, _player.planet.is_night(_player.global_position), rng, _spot.zone) if wish == "" else FishCatalog.fish(wish)
	if fish.is_empty():
		_lose("Lúc này không có con nào cắn câu")
		return
	state = State.BITE
	_clock = 0.0
	snatched = false
	_burst(0.7)
	_strike_bell()


func _next_note() -> int:
	if fight.space and rng.randf() < 0.22:
		return SPACE
	return rng.randi_range(1, fight.digits)


## Giữ các nốt khớp với tiếng nhạc đang nghe thấy, dù máy có lúc giật. Trả về thời gian trôi của khung hình này.
func _follow(delta: float) -> float:
	var heard := Sound.song_time(_song())
	if heard < 0.0:
		return delta
	var loop := Sound.tune(_song()).get_length() - 8.0 * _beat()
	var late := wrapf(heard - 3.0 * _beat() - _clock, -loop * 0.5, loop * 0.5)
	# Lệch nhiều mà chỉ trong vài khung hình thì bỏ qua (loa báo sai chỗ); lệch thật thì nốt đuổi kịp hoặc chờ nhạc.
	_astray = _astray + delta if absf(late) > 0.15 else 0.0
	var fix := 0.0
	if late > 0.15 and _astray > 0.12:
		fix = late
	elif absf(late) <= 0.15 or _astray > 0.12:
		fix = clampf(late, -delta * 0.5, delta * 0.5)
	_clock += fix
	return delta + fix


func _reel(delta: float) -> void:
	_rest = GAP
	_struggle(delta)
	if haul >= 0.0:
		_haul(delta)
		return
	for note in notes:
		note.age += delta
	if not notes.is_empty():
		_sustain(notes[0], delta)
	while state == State.REEL and not notes.is_empty() and notes[0].age > _deadline(notes[0]):
		_judge(false)
	if state != State.REEL:
		return
	while not _score.is_empty() and _clock >= _score[0].t:
		var one: Dictionary = _score.pop_front()
		one.merge({at = CENTER if one.kind == "hold" else _free_place(), age = _clock - one.t, due = _beat(), held = -1.0})
		notes.append(one)
		Sound.play("note_show")
	if notes.is_empty() and _score.is_empty():
		if _last_stage():
			haul = 0.0
			thump = 0.0
			Sound.play("charge")
		else:
			_finish(pull >= 0.5 or _safe())


## Chặng cuối của một trận câu thường, sau nó là đoạn kéo lên bờ.
func _last_stage() -> bool:
	return duel <= 0.0 and stage >= fight.stages


## Đoạn cuối: thanh tụt dần, bấm Space liên tục để đẩy qua vạch đích.
func _haul(delta: float) -> void:
	haul += delta
	thump = move_toward(thump, 0.0, delta * 6.0)
	pull -= slip(haul) * delta
	if Settings.auto_mash(delta):
		_heave()
	if _safe():
		pull = maxf(pull, 0.1)
	if pull >= LINE or _safe() and haul > SURE:
		_finish(true)
	elif pull <= 0.0:
		_finish(false)


## Vào đoạn cuối được `t` giây thì mỗi giây thanh tụt bao nhiêu.
func slip(t: float) -> float:
	return fight.drag * fight.push * (1.0 + TIRE * (t - BREATH)) if t > BREATH else 0.0


## Mỗi lần bấm Space trong đoạn cuối đẩy thanh lên bao nhiêu.
func heft() -> float:
	return fight.push * (1.0 + Perks.share("pull"))


func _heave() -> void:
	pull += heft()
	thump = 1.0
	_player.body.yank = 1.0
	Sound.play("note", -4.0, lerpf(0.8, 2.2, clampf(pull, 0.0, 1.0)))


## Nốt sống được bao lâu kể từ lúc hiện ra.
func _deadline(note: Dictionary) -> float:
	return INF if note.held >= 0.0 else fight.life


## Đang giữ phím thì vòng đầy dần, đủ lâu là xong, không cần canh lúc thả.
func _sustain(note: Dictionary, delta: float) -> void:
	if note.kind == "hold" and note.held >= 0.0:
		note.held += delta
		_player.body.yank = maxf(_player.body.yank, 0.35)
		if note.held >= note.len:
			_judge(true)


## Găng tay luôn câu được; bảng admin có thể bật câu chắc chắn trong thế giới Cheat.
func _safe() -> bool:
	return sure and Progress.mode == "cheat" or fish.id == FishCatalog.GLOVE.id


## Hết một chặng: thắng thì sang chặng sau hoặc bắt được cá, thua thì cá sổng.
func _finish(won: bool) -> void:
	if not won:
		_lose("Cá sổng mất!")
	elif stage < fight.stages:
		stage += 1
		pull = START
		notes.clear()
		fight.life *= 0.92
		_leap = 0.0
		_burst(1.4)
		Sound.play("lamp_on", 0.0, 0.9 + 0.12 * stage)
		_compose(ceili(_clock / (4.0 * _beat()) + 0.25))
		deeper.emit(stage, fight.stages)
	else:
		_land()


## Cá tìm đường thoát: liên tục đổi hướng trái, phải, ra xa, lại gần, đôi lúc nhảy lên.
func _struggle(delta: float) -> void:
	var wild: float = fight.wild  # loài khó thì bơi loạn hơn
	_swim_turn -= delta
	if _swim_turn <= 0.0:
		_swim_turn = rng.randf_range(0.45, 0.95) / wild * 1.3
		# Luôn đổi sang phía đối diện để thấy rõ cá giằng co.
		var side := -signf(_swim_goal.x) if _swim_goal.x != 0.0 else 1.0
		_swim_goal = Vector2(side * rng.randf_range(1.5, 5.0), rng.randf_range(-2.4, 3.2))
		if _leap < 0.0 and rng.randf() < 0.35:
			_leap = 0.0
			_burst(0.9)
			Sound.at("leap", _bobber.global_position)
	_swim_speed = _swim_speed.lerp((_swim_goal - _swim).limit_length(1.6) * 5.0 * wild, 1.0 - exp(-7.0 * delta))
	_swim += _swim_speed * delta
	Sound.keep("reel", 0.35 + 0.1 * _swim_speed.length(), 0.85 + 0.05 * _swim_speed.length())
	if _leap >= 0.0:
		_leap += delta / 0.75
		if _leap >= 1.0:
			_leap = -1.0
			_burst(1.1)
			Sound.at("splash", _bobber.global_position, 3.0)
	# Bấm đúng kéo cá lại gần, bấm trượt cá vùng ra xa.
	var want := _reach_start * lerpf(1.45, 0.45, pull)
	_reach = lerpf(_reach, minf(want, _reach_start + 6.0), 1.0 - exp(-4.0 * delta))


func _fish_point(swim: Vector2, leap: float) -> Vector3:
	var up := _player.global_position.normalized()
	var ahead := (_aim - up * _aim.dot(up)).normalized()
	var surface: float = _spot.level
	var p := up * surface + ahead * (_reach + swim.y) + ahead.cross(up) * swim.x
	if _spot.zone != "":
		# Giữ cá trong vũng, không cho trườn lên bờ.
		var pool := (_spot.at as Vector3).normalized() * surface
		p = pool + (p - pool).limit_length((TerrainShape.POOL if _spot.zone == "pool" else TerrainShape.GALE) - 3.0)
	elif _player.planet.islands.is_empty() and not _player.planet.can_fish(p):
		# Cá không trườn lên bờ: kéo nó về phía chỗ phao cho tới khi gặp nước.
		var near := 0.0
		var far := 1.0
		var home := _float_dir * surface
		for i in 5:
			var mid := (near + far) * 0.5
			if _player.planet.can_fish(home.lerp(p, mid)):
				near = mid
			else:
				far = mid
		p = home.lerp(p, near)
	return p.normalized() * (surface + 0.12 + maxf(sin(leap * PI), 0.0) * 1.9)


## Người chơi bấm một phím. Phải khớp với nốt xuất hiện trước nhất.
func press(digit: int) -> void:
	if state == State.REEL and haul >= 0.0 and digit == SPACE:
		_heave()
	if state != State.REEL or notes.is_empty():
		return
	var note := notes[0]
	if note.kind == "hold":
		if note.held >= 0.0:
			return
		if note.digit == digit:
			note.held = 0.0
			note.start = note.age
			Sound.play("note", -3.0, SCALE[_streak % SCALE.size()])
		else:
			_judge(false)
	else:
		_judge(note.digit == digit)


## Thả phím: nốt giữ mà thả sớm quá thì trượt.
func release(digit: int) -> void:
	if state == State.REEL and not notes.is_empty() and notes[0].kind == "hold" and notes[0].held >= 0.0 and notes[0].digit == digit:
		_judge(notes[0].held > notes[0].len * 0.8)


func _judge(ok: bool) -> void:
	var note: Dictionary = notes.pop_front()
	if ok:
		hits += 1
		groove = groove + 1 if absf(note.get("start", note.age) - note.due) <= IN_TIME else 0
		note.groove = groove
		pull += WEIGHT[note.kind] / _load * fight.gain * (1.0 + Perks.share("pull")) * (1.25 if groove > 0 else 1.0)
		Sound.play("note", 2.0 if groove > 0 else -2.0, SCALE[_streak if _streak < SCALE.size() else 4 + _streak % 4])
		_streak += 1
		_player.body.yank = 1.0
	else:
		misses += 1
		pull -= WEIGHT[note.kind] / _load * fight.loss
		_streak = 0
		groove = 0
		Sound.play("note_miss")
		_player.body.yank = -1.0
		_swim_speed.y += 7.0
		_burst(0.9)
	judged.emit(note, ok)
	if _safe():
		pull = maxf(pull, 0.1)
	if _last_stage():
		pull = minf(pull, TOP)
	if pull >= 1.0 or pull <= 0.0:
		_finish(pull >= 1.0)


## Chỗ ngẫu nhiên trên màn hình, không đè lên các vòng đang hiện.
func _free_place() -> Vector2:
	var at := Vector2(0.5, 0.4)
	for tries in 20:
		at = Vector2(rng.randf_range(0.27, 0.73), rng.randf_range(0.20, 0.66))
		# Giữa màn hình để dành cho nốt giữ.
		var free: bool = fight.special.is_empty() or ((at - CENTER) * Vector2(1.78, 1.0)).length() > 0.27
		for note in notes:
			free = free and ((note.at - at) * Vector2(1.78, 1.0)).length() > 0.23
		if free:
			break
	return at


func _land() -> void:
	if duel > 0.0:
		_end_duel(true)
		return
	var size := FishCatalog.grow(fish, rng)
	_burst(1.4)
	Sound.at("splash_big", _bobber.global_position)
	_clear_trophy()
	state = State.SHOW
	_clock = 0.0
	_fresh = false
	if misses == 0 and fish.id != FishCatalog.GLOVE.id:
		Progress.note("clean")
	_trophy = FishModel.create(fish)
	_trophy.scale = Vector3.ONE * lerpf(0.7, 1.35 if fish.get("big", 0.0) == 0.0 else 2.3, clampf(size / fish.size.y if fish.has("big") else size / 110.0, 0.0, 1.0))
	add_child(_trophy)
	var result := Progress.find_glove() if fish.id == FishCatalog.GLOVE.id else Progress.add_catch(fish, size)
	spare = result.get("left", 0)
	caught.emit(fish, size, result)


## Túi đầy: bỏ hẳn ô thứ `i` để lấy viên ngọc đang nằm ngoài. Trả về câu báo lỗi, "" là xong.
func swap(i: int) -> String:
	if state != State.SHOW or spare == 0 or _clock < GAP:
		return "Chờ một chút"
	var id: String = Progress.slots()[i].get("id", "")
	if id == FishCatalog.LAST.id:
		return "Ngọc Thế Giới chỉ có một, không bỏ được"
	if id == VillageData.PARCEL:
		return "Gói hàng có người đang đợi, chọn ô khác"
	if id == fish.id:
		return "Ô này cũng là %s, chọn ô khác" % fish.gem.name
	Progress.throw_slot(i)
	spare = Progress.add(fish.id, spare)
	Progress.save_game()
	Progress.changed.emit()
	swapped.emit(id)
	return ""


func _end_duel(won: bool) -> void:
	duel = 0.0
	cancel()
	duel_over.emit(won)


func _lose(text: String) -> void:
	if duel > 0.0:
		_end_duel(false)
		return
	if state == State.REEL:
		Sound.play("snap_line")
		Sound.play("lose")
	else:
		Sound.play("ui_deny", -4.0)
	message.emit(text)
	cancel()


func _clear_trophy() -> void:
	if _trophy:
		_trophy.queue_free()
		_trophy = null
	if _hooked:
		_hooked.queue_free()
		_hooked = null


func _burst(amount: float) -> void:
	_splash.global_position = _bobber.global_position
	var up := _bobber.global_position.normalized()
	_splash.direction = up
	_splash.gravity = -up * 7.0
	var tone := Color(FishCatalog.planet(_player.planet.planet_id).splash)
	for part in [_splash, _wake]:
		part.color = tone
	_splash.initial_velocity_max = 5.0 * amount
	_splash.restart()


# ---------- Hình ảnh ----------

func _build_visuals() -> void:
	_rod = Node3D.new()
	_player.body.torso.add_child(_rod)
	_stick(_rod, 0.035, 0.6, 0.0, Color("80593a"))
	_shaft = _stick(_rod, 0.018, 2.0, 0.55, Color(Rules.ROD_COLOR))
	_tip = Node3D.new()
	_tip.position = Vector3(0, 2.5, 0)
	_rod.add_child(_tip)
	var arm := LowPoly.new(9)
	var turns: Array = []
	for i in 41:
		var a := i * 0.62
		turns.append(Vector3(cos(a) * lerpf(0.055, 0.02, i / 40.0), 0.42 + i * 0.045, sin(a) * lerpf(0.055, 0.02, i / 40.0)))
	arm.tube(turns, 0.034, 0.012, 5, "ffffff")
	_coil = MeshInstance3D.new()
	_coil.mesh = arm.mesh(_solid(Color("e6a8d0"), 0.25))
	_rod.add_child(_coil)
	_dress_rod()
	Progress.changed.connect(_dress_rod)

	_bobber = MeshInstance3D.new()
	var lp := LowPoly.new(4)
	lp.blob(Vector3(0, 0.05, 0), Vector3(0.20, 0.17, 0.20), "f6f3ec", 0.0, 9, 6)
	lp.blob(Vector3(0, 0.14, 0), Vector3(0.18, 0.17, 0.18), "e2463c", 0.0, 9, 6)
	lp.cone(Vector3(0, 0.26, 0), 0.03, 0.02, 0.22, 5, "f6f3ec")
	_bobber.mesh = lp.mesh(_solid(Color.WHITE))
	_bobber.scale = Vector3.ONE * 1.7
	add_child(_bobber)

	_line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_line_mat.disable_fog = true
	var line := MeshInstance3D.new()
	line.mesh = _line
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(line)

	_splash = CPUParticles3D.new()
	_splash.emitting = false
	_splash.one_shot = true
	_splash.amount = 22
	_splash.lifetime = 0.9
	_splash.explosiveness = 0.95
	_splash.spread = 50.0
	_splash.initial_velocity_min = 1.5
	_splash.scale_amount_min = 0.5
	_splash.scale_amount_max = 1.3
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	_splash.scale_amount_curve = shrink
	var puff := LowPoly.new(6)
	puff.blob(Vector3.ZERO, Vector3.ONE * 0.24, "ffffff", 0.12, 6, 4)
	_splash.mesh = puff.mesh(_solid(Color.WHITE, 0.35))
	add_child(_splash)
	# Vệt mây tung lên sau con cá đang giằng co.
	_wake = _splash.duplicate()
	_wake.one_shot = false
	_wake.explosiveness = 0.0
	_wake.amount = 34
	_wake.lifetime = 0.8
	_wake.initial_velocity_max = 3.2
	add_child(_wake)


## Màu thân cần, hoặc theo cần thưởng đang chọn trong túi đồ.
func _dress_rod() -> void:
	var special := Looks.worn("rod")
	_coil.visible = not special.is_empty()
	_shaft.set_shader_parameter("tint", Color(special.get("main", Rules.ROD_COLOR)))


func _solid(color: Color, glow := 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("glow_color", color)
	mat.set_shader_parameter("glow_energy", glow)
	return mat


func _stick(parent: Node3D, r: float, length: float, from: float, color: Color) -> ShaderMaterial:
	var m := CylinderMesh.new()
	m.top_radius = r * 0.5
	m.bottom_radius = r
	m.height = length
	m.radial_segments = 6
	m.material = _solid(color)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position.y = from + length * 0.5
	parent.add_child(mi)
	return m.material


## Dáng người: cầm cần, ngả ra sau ghì cá, xoay theo hướng cá chạy, giơ cá khi bắt được.
func _pose_player(delta: float) -> void:
	var body := _player.body
	var w := 1.0 - exp(-10.0 * delta)
	body.hold = float(_rod.visible)
	body.cheer = float(state == State.SHOW)
	body.strain = lerpf(body.strain, float(state == State.REEL), w)
	var side := 0.0
	if state == State.REEL:
		side = clampf(_swim.x / 4.0, -1.0, 1.0)
		var up := _player.up_direction
		var to := _fish_point(_swim, 0.0) - _player.global_position
		_player.face((to - up * to.dot(up)).normalized())
	body.lean = lerpf(body.lean, side, w)
	_rod.position = _rod.position.lerp(Vector3(0.05, 1.02, -0.52), w)
	_rod.rotation.z = lerpf(_rod.rotation.z, side * 0.45 - 0.08, w)


func _draw_scene(delta: float) -> void:
	var planet := _player.planet
	# Đang giơ cá bằng hai tay hay đang đi thì cất cần, đứng yên bên hồ mới cầm ra.
	_rod.visible = state != State.SHOW and (busy() or _still > 0.35 and not _player.perch.used and planet.at_spot(_player.global_position))
	var tilt := -0.75
	match state:
		State.CHARGE: tilt = lerpf(-0.4, 0.75, power)
		State.CAST: tilt = -1.15
		State.REEL: tilt = lerpf(-0.80, -0.25, pull) + sin(_clock * 38.0) * 0.03
	_rod.rotation.x = lerp_angle(_rod.rotation.x, tilt, 1.0 - exp(-14.0 * delta))

	_pose_player(delta)

	var out := state in [State.CAST, State.WAIT, State.BITE, State.REEL]
	_bobber.visible = out and state != State.REEL
	_wake.emitting = state == State.REEL
	_line.clear_surfaces()
	if state == State.SHOW and _trophy:
		var up := _player.up_direction
		var at := _player.get_global_transform_interpolated().origin + up * 2.75 + _player.look_direction() * 0.6
		var side := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, _clock * 1.3)
		if fish.id == FishCatalog.GLOVE.id:
			# Mu bàn tay có bảy ổ luôn quay ra phía máy quay, chỉ đung đưa nhẹ.
			at -= up * 0.12
			side = Basis.looking_at(-(_aim - up * _aim.dot(up)).normalized().rotated(up, -0.25 + 0.35 * sin(_clock * 1.1)), up)
		_trophy.global_transform = Transform3D(side.scaled_local(_trophy.scale), at + up * sin(_clock * 2.0) * 0.06)
	if not out:
		return

	if state in [State.WAIT, State.BITE]:
		var dip := sin(_clock * 2.2) * 0.05 - _nibble * 0.18
		if state == State.BITE:
			dip = -0.42 + sin(_clock * 26.0) * 0.10
		_bobber.global_position = _float_dir * (_spot.level + 0.15 + dip)
	elif state == State.REEL and _hooked:
		var at := _fish_point(_swim, _leap)
		var next := _fish_point(_swim + _swim_speed * 0.05, _leap + 0.05 if _leap >= 0.0 else _leap)
		var heading := next - at
		if heading.length() > 0.01:
			var want := Basis.looking_at(heading.normalized(), at.normalized()).orthonormalized()
			var now := _hooked.global_basis.orthonormalized()
			_hooked.global_basis = now.slerp(want, 1.0 - exp(-12.0 * delta)).orthonormalized().scaled_local(_hooked.scale)
		_hooked.global_position = at
		_bobber.global_position = at
		_wake.global_position = _fish_point(_swim, 0.0)
		_wake.direction = at.normalized()
		_wake.gravity = -at.normalized() * 6.0
	_bobber.global_basis = Basis(Quaternion(Vector3.UP, _bobber.global_position.normalized())).scaled_local(Vector3.ONE * 1.7)

	var a := _tip.get_global_transform_interpolated().origin
	var b := _bobber.global_position + _bobber.global_basis.y * 0.4
	if state == State.REEL and _hooked:
		b = _hooked.global_position - _hooked.global_basis.z * 0.45
	var slack := a.distance_to(b) * (0.02 if state == State.REEL else 0.10)
	var bright := 0.95 - 0.55 * float(planet.is_night(a))
	_line_mat.albedo_color = Color(bright, bright, bright).lerp(Color(1.0, 0.25, 0.15), smoothstep(0.35, 0.08, pull) * float(state == State.REEL))
	_line.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, _line_mat)
	for i in 17:
		var t := i / 16.0
		_line.surface_add_vertex(a.lerp(b, t) - a.normalized() * sin(t * PI) * slack)
	_line.surface_end()
