class_name Ride
extends Node3D
## Câu trúng thứ quá lớn: thắng kéo co thì không lôi nó lên được mà bị nó lôi đi.
## Hành tinh Cát: đứng trên lưng sâu cát, giằng dây như cầm cương. Hành tinh Băng: đứng trên ván, bị cá khổng lồ kéo trượt tuyết.
## A D: lạng sang hai bên. Space: nhảy. Chốc chốc nó quẫy: bấm đúng phím hiện ra để ghì lại.
## Va đá hoặc ghì hụt ba lần thì ngã. Nhặt gemi dọc đường, đi hết quãng thì có thưởng.

enum State { IDLE, CALL, RUN }

const PLACES := {
	"cat": {foe = "Old Grumble", call = "F: đóng chày xuống cát, gọi Old Grumble", rest = "Old Grumble còn mệt, quay lại sau %d:%02d",
		pace = 15.0, title = "GIỮ CHẶT!", lost = "Old Grumble giật đứt dây rồi lặn mất", done = "Old Grumble chịu thua, thả bạn xuống rồi lặn êm", dust = "dcb074"},
	"bang": {foe = "Big Shiver", call = "F: thả mồi lớn, gọi Big Shiver", rest = "Big Shiver đang ngủ lại, quay lại sau %d:%02d",
		pace = 17.0, title = "BÁM VÀO DÂY!", lost = "Big Shiver giật đứt dây rồi lặn mất", done = "Big Shiver buông dây, vẫy đuôi chào bạn", dust = "eef6fb"},
}
const POINTS := 108        ## quãng đường dài nhất: chừng này điểm, khoảng 26 giây
const AGAIN := 180.0
const TUG := 8.0
const STEP := 4.0          ## hai điểm trên đường cách nhau chừng này mét
const TURNS: Array[float] = [0.0, 0.10, -0.10, 0.22, -0.22, 0.36, -0.36]  ## bẻ khúc cua thêm bao nhiêu, thử lần lượt
const SIDE := 3.2          ## lạng ra xa nhất
const COIN := 2
const PRIZE := 40
const LUCK := 0.10         ## câu thường cũng có lúc gặp nó
const KEYS := {1: "Q", 3: "E", 4: "R"}

var state := State.IDLE
var game: SolarSystem
var at := Vector3.ZERO     ## chỗ cọc gọi; ZERO nếu hành tinh này không có
var info := {}
var grip := 3
var coins := 0
var time := 0.0
var key := 0               ## phím đang phải bấm để ghì, 0 là không có
var key_age := 0.0
var key_life := 1.6

var _home: Planet
var _post: Node3D
var _path := PackedVector3Array()   ## các điểm trên mặt đất
var _items: Array[Dictionary] = []  ## {node, s, x, coin}
var _best := PackedVector3Array()   ## đường dài nhất đã tìm được
var _road := PackedVector3Array()   ## đường chạy bắt đầu từ cọc gọi
var _looking := false               ## đang dò chỗ dựng cọc
var _try := 0
var _runs := 0            ## đã dò kỹ mấy chỗ; càng nhiều càng dễ tính, để cọc hiện ra trong khoảng nửa phút
var _trail: Array[Dictionary] = []  ## đường đang dò
var _tried := {}
var goal := 1.0            ## quãng này dài bao nhiêu mét
var gone := 0.0            ## đã đi được bao nhiêu mét
var _x := 0.0
var _slide := 0.0
var _high := 0.0
var _rise := 0.0
var _next_key := 0.0
var _safe := 0.0
var _worm: Sandworm
var _fish: MeshInstance3D
var _board: MeshInstance3D
var _puffs: Puffs
var _cord := ImmediateMesh.new()
var _cord_mat := StandardMaterial3D.new()
var _ball := SphereShape3D.new()
var _coin_mesh: ArrayMesh
var _rock_mesh: ArrayMesh
var _rng := RandomNumberGenerator.new()


func setup(p_game: SolarSystem) -> void:
	game = p_game
	_rng.randomize()
	_ball.radius = 1.0
	top_level = true
	process_priority = 20
	game.player.fishing.duel_over.connect(_on_duel)
	_cord_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cord_mat.albedo_color = Color("e8d9b0")
	_cord_mat.disable_fog = true
	var line := MeshInstance3D.new()
	line.mesh = _cord
	line.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(line)


func on() -> bool:
	return state == State.RUN


## Còn bao nhiêu giây nữa mới gọi được lần nữa.
func rest() -> float:
	var past := Time.get_unix_time_from_system() - float(Progress.chests.get("ride_" + _home.planet_id, 0.0))
	return 0.0 if past < 0.0 else maxf(AGAIN - past, 0.0)


func near_post() -> bool:
	return at != Vector3.ZERO and game.player.global_position.distance_to(at) < 3.0


func hint() -> String:
	var left := ceili(rest())
	return info.rest % [left / 60, left % 60] if left > 0 else info.call


## Câu ở chỗ thường mà gặp may: con khổng lồ cắn câu. Trả về true nếu có.
func tempt() -> bool:
	if at == Vector3.ZERO or state != State.IDLE or _looking or rest() > 0.0 or _rng.randf() > LUCK or not Progress.glove:
		return false
	call_beast()
	return true


## Gọi nó lên: vào trận kéo co trước đã.
func call_beast() -> void:
	var p := game.player
	if state != State.IDLE or rest() > 0.0:
		return
	state = State.CALL
	time = 0.0
	var up := p.up_direction
	var ahead := p.look_direction()
	ahead = (ahead - up * ahead.dot(up)).normalized()
	_looking = false
	if near_post():
		_best = _road.duplicate()
		_trail.clear()
	else:
		_begin_search(p.global_position, ahead)
	p.fishing.start_duel({id = "ride", name = info.foe, planet = _home.planet_id, level = 2, size = Vector2(900, 900), body = "b98a58" if _home.planet_id == "cat" else "9fb8c8"}, _floor((p.global_position + ahead * 15.0).normalized()), TUG)
	Sound.at("worm_warn", p.global_position + ahead * 15.0)
	game.events.fx.say(info.foe.to_upper(), "Nó cắn câu rồi! Thắng kéo co để không bị giật đứt dây", 4.0)
	_dress()


func _on_duel(won: bool) -> void:
	if state != State.CALL:
		return
	if won and _best.size() < 20:
		won = false  # quanh đây chật quá, không có đường mà chạy
	if not won:
		Sound.play("snap_line")
		game.player.say(info.lost)
		stop()
		return
	state = State.RUN
	time = 0.0
	grip = 3
	coins = 0
	key = 0
	_next_key = 5.0
	_safe = 1.5
	gone = 0.0
	_x = 0.0
	_slide = 0.0
	_high = 0.0
	_rise = 0.0
	Progress.chests["ride_" + _home.planet_id] = Time.get_unix_time_from_system()
	Progress.save_game()
	var p := game.player
	_smooth()
	goal = (_path.size() - 4) * STEP
	for i in range(6, _path.size() - 4, 4):
		_scatter(i * STEP, (i / 4) % 2 == 0)
	p.blend_camera()
	p.carried = true
	p.riding = true
	p.mode = Player.Mode.WALK
	Sound.at("worm_hit", p.global_position, -4.0)
	game.ears.threat = 26.0
	game.events.fx.say(info.title, "A D: né đá, nhặt gemi   ·   Space: nhảy   ·   Hiện phím nào bấm phím đó để ghì", 5.0)


func _physics_process(delta: float) -> void:
	if game == null:
		return
	if not is_instance_valid(_home) or _home != game.planet:
		_settle()
	if _looking:
		_survey()
	if state == State.IDLE:
		return
	time += delta
	var p := game.player
	if state == State.CALL:
		if p.fishing.duel <= 0.0:
			stop()
			return
		_search(14)
		_circle()
		_puffs.step(delta, lerpf(0.22, 1.0, game.sky.day))
		return
	if not p.carried or game.vitals.dead:
		stop()
		return
	_steer(delta)
	_place(delta)
	_touch(p)
	_buck(delta)
	_puffs.step(delta, lerpf(0.22, 1.0, game.sky.day))
	if grip <= 0:
		_let_go(false)
	elif gone >= goal:
		_let_go(true)


func _pace() -> float:
	return info.pace * (0.6 + 0.4 * smoothstep(0.0, 2.5, time)) * (1.0 + 0.15 * smoothstep(0.3, 1.0, gone / goal))


func _steer(delta: float) -> void:
	var turn := Input.get_axis("move_left", "move_right")
	_slide = lerpf(_slide, turn * 7.5, 1.0 - exp(-7.0 * delta))
	_x = clampf(_x + _slide * delta, -SIDE, SIDE)
	if Input.is_action_just_pressed("jump") and _high <= 0.0:
		_rise = 8.6
		Sound.play("jump")
	_rise -= 21.0 * delta
	_high = maxf(_high + _rise * delta, 0.0)
	if _high <= 0.0:
		_rise = maxf(_rise, 0.0)
	gone += _pace() * delta


## Đặt người và con vật vào đúng chỗ trên đường.
func _place(delta: float) -> void:
	var p := game.player
	var way := _heading(gone)
	var up := _point(gone).normalized()
	var right := way.cross(up).normalized()
	var ride_high := 0.12
	if _worm:
		_worm.crawl(func(s: float) -> Vector3: return _body(s), gone + 6.5, 0.18 + 0.12 * sin(time * 2.1))
		ride_high = 2.35 + _wave(gone)
	var spot := _point(gone) + right * _x + up * (ride_high + _high)
	p.velocity = way * _pace()
	p.global_position = spot
	p._facing = way.rotated(up, -_slide * 0.05)
	p._forward = p._forward.slerp(way, 1.0 - exp(-2.2 * delta)).normalized()
	p._orient_body(1.0 - exp(-12.0 * delta))
	if _board:
		_board.global_transform = Transform3D(Basis.looking_at(way.rotated(up, -_slide * 0.06), (up + right * _slide * 0.05).normalized()), spot)
		var lead := gone + 11.0
		var leap := absf(sin(time * 1.9))
		var at_fish := _point(lead) + right * _x * 0.5 + _point(lead).normalized() * (leap * 2.6 - 1.0)
		var next := _heading(lead) + up * cos(time * 1.9) * signf(sin(time * 1.9)) * 0.55
		_fish.global_transform = Transform3D(Basis.looking_at(next.normalized(), up).scaled(Vector3.ONE * _fish.get_meta("big")), at_fish)
		if leap < 0.35 and _rng.randf() < 0.6:
			_puffs.emit(at_fish + up, up * _rng.randf_range(3.0, 8.0) + right * _rng.randf_range(-4.0, 4.0), _rng.randf_range(0.8, 1.7), 1.0)
	# Bụi cát hay bụi tuyết phụt ra hai bên.
	if _rng.randf() < 0.7 and _high < 0.3:
		var out := 1.0 if _rng.randf() < 0.5 else -1.0
		var from := _point(gone + 1.0) + right * (_x + out * (2.2 if _worm else 0.5))
		_puffs.emit(from, right * out * _rng.randf_range(2.0, 5.0) + up * _rng.randf_range(1.0, 4.0), _rng.randf_range(0.6, 1.4) * (1.0 if _worm else 0.6), 1.1)
	Sound.keep("worm_dig" if _worm else "rush", 0.8 if _worm else 0.7, 1.05)


func _process(_delta: float) -> void:
	if game == null or state != State.RUN:
		return
	var body := game.player.body
	body.hold = 1.0
	body.strain = 0.75
	body.lean = clampf(_slide / 7.5, -1.0, 1.0)
	_draw_cord()


func _draw_cord() -> void:
	_cord.clear_surfaces()
	var body := game.player.body.global_transform
	var hand := game.player.get_global_transform_interpolated().origin + body.basis.y * 1.1 - body.basis.z * 0.55
	var ends: Array[Vector3] = []
	if _worm:
		var head := _worm.head()
		for s: float in [-1.0, 1.0]:
			ends.append(head * Vector3(s * 1.7, 1.2, 0.2))
	else:
		ends.append(_fish.get_global_transform_interpolated() * Vector3(0, 0.1, -0.45))
	_cord.surface_begin(Mesh.PRIMITIVE_LINES, _cord_mat)
	for one in ends:
		for i in 8:
			for k in 2:
				var t := (i + k) / 8.0
				_cord.surface_add_vertex(hand.lerp(one, t) - body.basis.y * sin(t * PI) * 0.18)
	_cord.surface_end()


## Va đá thì tuột bớt tay, chạm gemi thì nhặt.
func _touch(p: Player) -> void:
	_safe -= get_physics_process_delta_time()
	for item in _items.duplicate():
		var gap: float = item.s - gone
		if gap < -14.0:
			item.node.queue_free()
			_items.erase(item)
			continue
		if item.coin:
			item.node.basis = (item.node.basis * Basis(Vector3.UP, 0.06)).orthonormalized()
			if absf(gap) < 1.3 and absf(item.x - _x) < 1.7 and _high < 2.4:
				coins += 1
				Sound.play("note", -2.0, Fishing.SCALE[coins % Fishing.SCALE.size()])
				item.node.queue_free()
				_items.erase(item)
		elif _safe <= 0.0 and absf(gap) < 1.2 and absf(item.x - _x) < 1.75 and _high < 1.0:
			_slip("Va đá rồi!")
	p.shake = maxf(p.shake, 0.06)


func _slip(why: String) -> void:
	grip -= 1
	_safe = 1.6
	key = 0
	_next_key = maxf(_next_key, 2.0)
	game.player.body.flinch = 1.0
	game.events.jolt(0.7)
	Sound.play("cat_hurt")
	Sound.play("note_miss")
	if grip > 0:
		game.player.say("%s Còn chịu được %d lần nữa" % [why, grip - 1] if grip > 1 else "%s Lần nữa là ngã đấy" % why)


## Nó quẫy: hiện một phím, bấm đúng trong lúc vòng còn khép thì ghì được.
func _buck(delta: float) -> void:
	if key != 0:
		key_age += delta
		if key_age > key_life:
			_slip("Tuột tay!")
		return
	_next_key -= delta
	if _next_key <= 0.0 and gone < goal - 40.0:
		key = KEYS.keys()[_rng.randi() % KEYS.size()]
		key_age = 0.0
		key_life = 1.7 * float(Rules.now().life)
		_next_key = _rng.randf_range(3.2, 5.0)
		Sound.play("note_show")


func _unhandled_input(event: InputEvent) -> void:
	if state != State.RUN or key == 0 or event.is_echo():
		return
	for digit: int in KEYS:
		if event.is_action_pressed("note_%d" % digit):
			get_viewport().set_input_as_handled()
			if digit == key:
				key = 0
				coins += 1
				game.player.body.yank = 1.0
				Sound.play("note", 2.0, Fishing.SCALE[4])
			else:
				_slip("Nhầm phím!")
			return


func _let_go(done: bool) -> void:
	var p := game.player
	var way := _heading(gone)
	var got := coins * COIN + (PRIZE if done else 0)
	Progress.gemi += got
	if done:
		Progress.note("ride_" + _home.planet_id)
	Progress.save_game()
	Progress.changed.emit()
	stop()
	p.velocity = way * 5.0 + p.up_direction * 4.0
	Sound.play("chest" if done else "land_hard")
	Sound.play("cat_happy" if done else "cat_dizzy")
	if not done:
		p.stun = 0.8
	game.events.fx.say("CƯỠI TRỌN QUÃNG ĐƯỜNG!" if done else "NGÃ RỒI!", "%s   ·   +%d gemi" % [info.done if done else "Phủi bụi đứng dậy thôi", got], 5.0)


## Dừng hẳn, trả người về mặt đất.
func stop() -> void:
	var p := game.player
	if state == State.RUN:
		if p.riding and game.planet == _home:
			p.blend_camera()
			var up := p.global_position.normalized()
			p.global_position = _floor(up) + up * (0.6 + _high)
			p.reset_physics_interpolation()
		if p.riding:
			p.carried = false
		p.riding = false
		p.mode = Player.Mode.WALK
	state = State.IDLE
	key = 0
	_cord.clear_surfaces()
	for item in _items:
		item.node.queue_free()
	_items.clear()
	for one: Node3D in [_worm, _fish, _board, _puffs]:
		if one:
			one.queue_free()
	_puffs = null
	game.ears.threat = 0.0
	_worm = null
	_fish = null
	_board = null


# ---------------------------------------------------------------- đường đi

func _floor(d: Vector3) -> Vector3:
	return d * _home.floor_radius(d)


func _clear(d: Vector3, from: Vector3) -> bool:
	var shape := _home.shape
	if shape.liquid_depth(d) > 0.05 or shape.reserved(d, 9.0) or shape.in_hole(d, 5.0) or _home.near_shop(d, 7.0) or shape.normal(d).dot(d) < 0.84:
		return false
	var here := _floor(d)
	if absf(here.length() - from.length()) > STEP * 0.5:
		return false
	var side := (here - from).cross(d).normalized()
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _ball
	query.exclude = [game.player.get_rid()]
	# Tảng thấp ở giữa đường, rồi vật cao hai bên.
	for spot: Vector2 in [Vector2(0.0, 1.5), Vector2(-2.6, 2.6), Vector2(0.0, 2.6), Vector2(2.6, 2.6)]:
		query.transform = Transform3D(Basis.IDENTITY, here + d * spot.y + side * spot.x)
		if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
			return false
	return true


## Dò đường: đi tới, vướng thì quay lui thử khúc cua khác. Mỗi khung hình chỉ thử `tries` bước cho máy nhẹ.
func _search(tries: int) -> void:
	for i in tries:
		if _trail.is_empty() or _best.size() >= POINTS:
			return
		var node: Dictionary = _trail[-1]
		if node.turn >= TURNS.size():
			_trail.pop_back()
			continue
		var here: Vector3 = node.at
		var up := here.normalized()
		var bend: float = clampf(node.bend + TURNS[node.turn] * node.hand, -0.30, 0.30) if _trail.size() > 1 else node.turn * TAU / TURNS.size()
		node.turn += 1
		var way: Vector3 = node.way.rotated(up, bend)
		var next := _floor((here + way * STEP).normalized())
		# Chỗ này đã thử theo hướng gần giống vậy rồi thì thôi.
		var cell := [next.round(), (way * 5.0).round()]
		if _tried.has(cell):
			continue
		_tried[cell] = true
		if not _clear(next.normalized(), here):
			continue
		var on := next - here
		var top := next.normalized()
		_trail.append({at = next, way = (on - top * on.dot(top)).normalized(), bend = bend if _trail.size() > 1 else 0.0, turn = 0, hand = 1.0 if _rng.randf() < 0.5 else -1.0})
		if _trail.size() > _best.size():
			_best.clear()
			for one in _trail:
				_best.append(one.at)


func _begin_search(from: Vector3, ahead: Vector3) -> void:
	var up := from.normalized()
	_tried.clear()
	_best.clear()
	_trail.assign([{at = _floor(up), way = (ahead - up * ahead.dot(up)).normalized(), bend = 0.0, turn = 0, hand = 1.0}])


## Vừa tới hành tinh: thử lần lượt các chỗ bằng quanh nơi xuất phát, chỗ nào có đường chạy dài thì dựng cọc ở đó.
func _survey() -> void:
	if _trail.is_empty() or _tried.size() > 1600 or _best.size() >= POINTS:
		if _best.size() > _road.size():
			_road = _best.duplicate()
		if _road.size() >= POINTS * (1.0 - maxf(_try / 260.0, _runs / 24.0)) and _road.size() >= 45 or _try >= 460:
			_looking = false
			_best.clear()
			_trail.clear()
			_tried.clear()
			if _road.size() >= 40:
				_raise_post(_road[0])
			return
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([_home.planet_id, PlanetData.world, _try])
		var side := _home.spawn_dir.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(_home.spawn_dir, rng.randf() * TAU)
		var d := (_home.spawn_dir + side * (20.0 + _try * 0.6) / _home.radius).normalized()
		_try += 1
		_trail.clear()
		if _home.shape.normal(d).dot(d) > 0.95 and _roomy(d):
			_runs += 1
			_begin_search(_floor(d), side)
		return
	_search(24)


## Quanh cọc phải trống để người chơi đứng vừa.
func _roomy(d: Vector3) -> bool:
	if not _clear(d, _floor(d)):
		return false
	var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	for i in 6:
		if not _clear((_floor(d) + side.rotated(d, i * TAU / 6.0) * 2.4).normalized(), _floor(d)):
			return false
	return true


## San bớt gò nhỏ và khúc gãy cho người ngồi trên không bị nảy.
func _smooth() -> void:
	_path = _best.duplicate()
	for lap in 2:
		var old := _path.duplicate()
		for i in range(1, _path.size() - 1):
			var mid := (old[i - 1] + old[i] * 2.0 + old[i + 1]) * 0.25
			_path[i] = mid.normalized() * maxf(mid.length(), old[i].length() - 0.15)


## Mỗi đoạn có một hàng gemi, hoặc một hai tảng đá với gemi ở lối thoát.
func _scatter(s: float, rocks: bool) -> void:
	var lanes: Array[float] = [-2.8, 0.0, 2.8]
	lanes.shuffle()
	if rocks:
		_drop(s, lanes[0], false)
		if Rules.crowd() > 0:
			_drop(s, lanes[1], false)
		_drop(s, lanes[2], true)
	else:
		for i in 3:
			_drop(s + i * 2.2, lanes[0], true)


func _drop(s: float, x: float, coin: bool) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _coin_mesh if coin else _rock_mesh
	add_child(mi)
	var base := _point(s)
	var up := base.normalized()
	var way := _heading(s)
	var right := way.cross(up).normalized()
	var high := (3.2 if _worm else 0.95) if coin else 0.0
	mi.global_transform = Transform3D(Basis.looking_at(way.rotated(up, _rng.randf() * TAU), up), base + right * x + up * high)
	if not coin:
		mi.scale = Vector3.ONE * _rng.randf_range(0.9, 1.15) * (1.0 if not _worm else 1.35)
	_items.append({node = mi, s = s, x = x, coin = coin})


func _point(s: float) -> Vector3:
	var f := clampf(s / STEP, 0.0, _path.size() - 1.001)
	var i := int(f)
	# Đường cong trơn qua các điểm để không gãy khúc.
	return _path[i].cubic_interpolate(_path[i + 1], _path[maxi(i - 1, 0)], _path[mini(i + 2, _path.size() - 1)], f - i)


func _heading(s: float) -> Vector3:
	var here := _point(s)
	var way := _point(s + 3.0) - _point(maxf(s - 3.0, 0.0))
	var up := here.normalized()
	return (way - up * way.dot(up)).normalized()


func _wave(s: float) -> float:
	return sin(s * 0.32 - time * 1.5) * 0.35


## Chỗ của từng đốt sâu: nửa thân nổi trên cát, lượn nhấp nhô.
func _body(s: float) -> Vector3:
	var here := _point(s)
	var up := here.normalized()
	var x := _x * smoothstep(-14.0, 0.0, s - gone) * smoothstep(12.0, 5.0, s - gone)
	var sink := 6.0 * smoothstep(-9.0, -26.0, s - gone)
	return here + _heading(s).cross(up).normalized() * x + up * (0.2 + _wave(s) - sink)


# ---------------------------------------------------------------- cọc gọi và con vật

## Vừa tới một hành tinh khác: dời cọc gọi sang chỗ mới, hoặc cất đi.
func _settle() -> void:
	if state != State.IDLE:
		stop()
	_home = game.planet
	at = Vector3.ZERO
	_looking = false
	if _post:
		_post.queue_free()
		_post = null
	if not PLACES.has(_home.planet_id):
		return
	info = PLACES[_home.planet_id]
	_road.clear()
	_best.clear()
	_trail.clear()
	_try = 0
	_runs = 0
	_looking = true


func _raise_post(where: Vector3) -> void:
	at = where
	_post = Node3D.new()
	var up := at.normalized()
	_post.transform = Transform3D(Basis.looking_at(up.cross(Vector3(0.31, 0.83, 0.47)).normalized(), up), at)
	add_child(_post)
	var mi := MeshInstance3D.new()
	mi.mesh = _model().mesh()
	mi.material_override = AnimalForms.material()
	_post.add_child(mi)


## Cát: chày rung ba chân. Băng: giá treo mồi lớn với cờ cam.
func _model() -> LowPoly:
	var lp := LowPoly.new(12)
	lp.grad = 0.2
	if _home.planet_id == "cat":
		for k in 3:
			var a := TAU * k / 3.0
			lp.tube([Vector3(cos(a) * 0.75, -0.2, sin(a) * 0.75), Vector3(cos(a) * 0.12, 1.7, sin(a) * 0.12)], 0.06, 0.05, 6, "6e4a2c")
		lp.cone(Vector3(0, 0.0, 0), 0.30, 0.24, 1.25, 8, "8f8a86")
		lp.cone(Vector3(0, 1.25, 0), 0.10, 0.10, 0.75, 6, "c9573f")
		lp.blob(Vector3(0, 2.1, 0), Vector3(0.22, 0.14, 0.22), "ffcf5a", 0.0, 8, 5)
	else:
		lp.tube([Vector3(-0.9, -0.2, 0), Vector3(-0.75, 2.4, 0)], 0.09, 0.08, 6, "7a5236")
		lp.tube([Vector3(0.9, -0.2, 0), Vector3(0.75, 2.4, 0)], 0.09, 0.08, 6, "7a5236")
		lp.box(Vector3(0, 2.4, 0), Vector3(2.1, 0.14, 0.14), "8f6242")
		lp.tube([Vector3(0, 2.35, 0), Vector3(0, 1.35, 0)], 0.02, 0.02, 4, "e8d9b0")
		lp.blob(Vector3(0, 1.1, 0), Vector3(0.20, 0.20, 0.42), "f08a7a", 0.05, 9, 6)
		lp.box(Vector3(0.95, 2.75, 0), Vector3(0.05, 0.7, 0.05), "7a5236")
		lp.box(Vector3(1.25, 2.95, 0), Vector3(0.6, 0.34, 0.03), "ff8a3a")
	return lp


## Dựng con vật, ván trượt, gemi và đá cho một lượt; xong lượt thì bỏ đi hết.
func _dress() -> void:
	_puffs = Puffs.new()
	add_child(_puffs)
	_puffs.setup(110, Color(Color(info.dust), 0.65))
	_puffs.grow = 2.0
	if _home.planet_id == "cat":
		_worm = Sandworm.new()
		add_child(_worm)
		_worm.build(_home)
	else:
		_fish = FishModel.create(FishCatalog.fish("ca_tuyet"))
		_fish.set_meta("big", 5.0)
		add_child(_fish)
		var lp := LowPoly.new(5)
		lp.grad = 0.15
		lp.box(Vector3(0, -0.05, 0.1), Vector3(0.62, 0.07, 1.9), "e8793e")
		lp.box(Vector3(0, 0.05, -0.98), Vector3(0.62, 0.07, 0.35), "fff3c4")
		_board = MeshInstance3D.new()
		_board.mesh = lp.mesh()
		_board.material_override = AnimalForms.material()
		_board.visible = false
		add_child(_board)
	if _coin_mesh == null:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://Shaders/PlanetShader.gdshader")
		mat.set_shader_parameter("glow_color", Color("4df0c0"))
		mat.set_shader_parameter("glow_energy", 0.7)
		var gem := LowPoly.new(8)
		gem.cone(Vector3(0, 0.0, 0), 0.42, 0.22, 0.28, 6, "9ff5da")
		gem.cone(Vector3(0, -0.6, 0), 0.02, 0.42, 0.6, 6, "35d9b0")
		_coin_mesh = gem.mesh(mat)
	var rock := LowPoly.new(21)
	rock.grad = 0.3
	var tone := "a8713f" if _home.planet_id == "cat" else "a9cfe6"
	rock.blob(Vector3(0, 0.45, 0), Vector3(1.25, 0.95, 1.15), tone, 0.22, 7, 5)
	rock.blob(Vector3(0.6, 0.15, 0.5), Vector3(0.6, 0.55, 0.6), tone, 0.22, 6, 4)
	var plain := ShaderMaterial.new()
	plain.shader = preload("res://Shaders/PlanetShader.gdshader")
	_rock_mesh = rock.mesh(plain)


## Lúc kéo co: nó lượn vòng quanh chỗ mồi.
func _circle() -> void:
	var mid := game.player.fishing._bobber.global_position
	var up := mid.normalized()
	var side := up.cross(game.player.global_position).normalized()
	if _worm:
		_worm.crawl(func(s: float) -> Vector3:
			var a := s / 6.5
			var here := (mid + side.rotated(up, a) * 6.5).normalized()
			return _floor(here) + here * (-0.9 + 0.9 * sin(a * 2.0)), time * 9.0, 0.5 + 0.35 * sin(time * 5.0))
	else:
		var a := time * 1.6
		var leap := sin(time * 3.2)
		var here := (mid + side.rotated(up, a) * 5.0).normalized()
		var way := here.cross(side.rotated(up, a)) + here * cos(time * 3.2) * 0.6
		_fish.global_transform = Transform3D(Basis.looking_at(way.normalized(), here).scaled(Vector3.ONE * _fish.get_meta("big")), _floor(here) + here * (leap * 2.2 - 0.6))
	if _rng.randf() < 0.6:
		var out := side.rotated(up, _rng.randf() * TAU)
		_puffs.emit(_floor((mid + out * _rng.randf_range(4.0, 8.0)).normalized()), up * _rng.randf_range(2.0, 6.0) + out * 2.0, _rng.randf_range(0.8, 1.8), 1.2)
	if _board:
		_board.visible = false


## Bảng admin và bài kiểm tra: vào thẳng lượt cưỡi, bỏ qua kéo co và thời gian nghỉ.
func test_run() -> void:
	Progress.chests.erase("ride_" + _home.planet_id)
	call_beast()
	_search(3000)
	game.player.fishing._end_duel(true)
