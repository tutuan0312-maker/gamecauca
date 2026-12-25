class_name Ship
extends CharacterBody3D
## Tàu của người chơi, bình thường thu nhỏ trong chiếc nhẫn hố đen.
## G: nhẫn chiếu tia sáng phóng to tàu. Chỗ bằng phẳng thì tàu đứng trên mặt đất, chật quá hoặc dưới là nước thì lơ lửng trên đầu.
## G lần nữa: cất tàu. F: lên thang vào tàu, hoặc được luồng sáng hút lên / thả xuống. Trong không gian F bay tới hành tinh đang chọn.

enum State {
	STOWED,     ## trong nhẫn
	GROWING,    ## đang được phóng to
	HOVER,      ## lơ lửng chờ
	LIFTING,    ## luồng sáng hút người lên
	FLYING, TRIP,
	GLIDING,    ## bay tới chỗ thả người
	LOWERING,   ## luồng sáng hạ người xuống
	SHRINKING,  ## thu nhỏ vào nhẫn
}

const SPEED_RATIO := 10.0          ## nhanh gấp mấy lần bay bằng đai tên lửa
const TRIP_TIME := Vector2(15, 25) ## giây, chuyến gần nhất và xa nhất
const TRIP_SPAN := Vector2(4000, 50000)
const BOARD_RANGE := 24.0
const TIDY := 60.0                 ## người đi xa tàu chừng này mét thì tàu tự về nhẫn
const TIDY_SEEN := 150.0           ## xa hơn mức này thì không thấy gì nữa, cất ngay
const SPACE := 135.0               ## cao hơn mức này là ngoài không gian
const HOVER_AT := Vector3(4.0, 8.5, -4.5)  ## vị trí chờ so với người: phải, trên, trước mặt
const DOOR := Vector3(0, 1.65, -2.3)       ## cửa vào khi tàu đứng trên mặt đất
const BELLY := Vector3(0, 0.05, 0.9)       ## cửa bụng tàu, nơi luồng sáng phát ra
const MAX_TURN := 0.62             ## tốc độ xoay tối đa, rad/giây: tàu to và nặng

var state := State.STOWED
var target := ""          ## hành tinh đang ngắm hoặc đang bay tới
var trip_left := 0.0      ## giây còn lại của chuyến bay
var speed := 0.0
var parked := false       ## đang đứng trên mặt đất chứ không lơ lửng

var _game: SolarSystem
var _player: Player
var _planet: Planet:
	get: return _game.planet
var _look := Basis.IDENTITY
var _turn := Vector2.ZERO  ## phần xoay người lái đã yêu cầu nhưng tàu chưa xoay tới
var _spin := Vector2.ZERO  ## tốc độ xoay hiện tại
var _bank := 0.0
var _cam := Basis.IDENTITY
var _fov := 72.0
var _locked := false      ## chọn bằng phím số thì giữ, không đổi theo hướng ngắm

var _from := Transform3D()
var _to := Transform3D()
var _ground := Vector3.ZERO  ## chỗ thả người xuống
var _afloat := false         ## thả người giữa không gian
var _t := 0.0
var _length := 1.0

var _start := Vector3.ZERO   ## các điểm của đường bay, trong toạ độ hệ sao
var _bend_a := Vector3.ZERO
var _bend_b := Vector3.ZERO
var _arrive := Vector3.ZERO

@onready var model := ShipModel.new()
@onready var cockpit := Cockpit.new()
@onready var fx := RingFx.new()
var _hull := CollisionShape3D.new()
var _tower := CollisionShape3D.new()  ## thân tàu lúc đứng, để không đi xuyên qua


func setup(game: SolarSystem) -> void:
	_game = game
	_player = game.player
	motion_mode = MOTION_MODE_FLOATING
	collision_mask = 5
	add_child(model)
	add_child(cockpit)
	cockpit.position = Vector3(0, 2.7, -3.2)
	cockpit.hide()
	add_child(fx)
	fx.setup(_player.body)
	var box := BoxShape3D.new()
	box.size = Vector3(4.2, 3.4, 8.8)
	_hull.shape = box
	_hull.position = Vector3(0, 2.1, -0.9)
	_hull.disabled = true
	add_child(_hull)
	var tower := CylinderShape3D.new()
	tower.radius = 2.2
	tower.height = 8.0
	_tower.shape = tower
	_tower.position = Vector3(0, 4.6, 0)
	_tower.disabled = true
	add_child(_tower)
	stow()


func can_board() -> bool:
	return state == State.HOVER and not _player.piloting and not _game.trial() and _player.global_position.distance_to(global_position) < BOARD_RANGE


func in_space() -> bool:
	return global_position.length() > _planet.radius + SPACE


## Tốc độ tối đa: đúng 10 lần tốc độ bay thường ngoài không gian.
func cruise_speed() -> float:
	return _player.fly_speed_space * SPEED_RATIO


func distance_to(id: String) -> float:
	var body: Node3D = self if _player.piloting else _player
	return body.global_position.distance_to(_game.orbit.world_of(id)) - PlanetData.find(id).radius


func trip_time(id: String) -> float:
	return clampf(remap(distance_to(id), TRIP_SPAN.x, TRIP_SPAN.y, TRIP_TIME.x, TRIP_TIME.y), TRIP_TIME.x, TRIP_TIME.y)


## Chuột chỉ đặt hướng muốn tới; tàu xoay theo từ từ như một vật nặng.
func steer(turn: Vector2) -> void:
	if state == State.FLYING:
		_turn = (_turn + turn * 0.6).limit_length(0.8)


## Cất ngay vào nhẫn, không có hoạt ảnh.
func stow() -> void:
	state = State.STOWED
	velocity = Vector3.ZERO
	target = ""
	_locked = false
	hide()
	fx.stop()
	parked = false
	model.upright = 0.0
	_hull.set_deferred("disabled", true)
	_tower.set_deferred("disabled", true)
	if _player.piloting or _player.carried:
		_release()


func _release() -> void:
	_player.piloting = false
	_player.carried = false
	_player.velocity = Vector3.ZERO
	_player.body.show()
	for part in ["Feet", "Torso"]:
		_player.get_node(part).set_deferred("disabled", false)


func _unhandled_input(event: InputEvent) -> void:
	if _game == null or event.is_echo() or _player.carried:
		return
	if event.is_action_pressed("interact"):
		if can_board() and not _player.fishing.busy() and _player.stun <= 0.0:
			board()
		elif _player.piloting:
			_use()
		else:
			return
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("call_ship"):
		if _player.piloting:
			leave()  # ở ngoài tàu thì phím G do UI/RingWheel.gd lo
	elif _player.piloting and event is InputEventKey and event.pressed:
		var n: int = event.physical_keycode - KEY_1
		if n >= 0 and n < PlanetData.open().size() and state == State.FLYING:
			var id: String = PlanetData.open()[n].id
			_locked = id != _planet.planet_id
			target = id if _locked else ""


# ---------------------------------------------------------------- nhẫn hố đen

## G khi ở ngoài tàu: gọi tàu ra khỏi nhẫn, hoặc cất vào.
func call_here() -> void:
	if _player.fishing.busy() or _player.stun > 0.0 or not state in [State.STOWED, State.HOVER]:
		return
	if state == State.HOVER and _player.global_position.distance_to(global_position) < BOARD_RANGE:
		_shrink()
		return
	if _game.trial():
		_player.say("Ra khỏi vòng rồi hãy gọi tàu")
		return
	var up := _player._look.y if _player.free else _planet.up_at(_player.global_position)
	var ahead := _player.look_direction()
	ahead = (ahead - up * ahead.dot(up)).normalized()
	var spot := _stand_spot(_player.global_position, up, ahead) if not _player.free else Transform3D()
	parked = spot != Transform3D()
	if not parked:
		spot = _hover_spot(_player.global_position, up, ahead)
	if spot == Transform3D():
		_player.say("Chỗ này chật quá, tàu không ra được. Thử tìm nơi thoáng hơn")
		return
	state = State.GROWING
	_t = 0.0
	global_transform = spot
	_look = spot.basis
	model.upright = float(parked)
	model.scale = Vector3.ONE * 0.01
	reset_physics_interpolation()
	show()


func _shrink() -> void:
	state = State.SHRINKING
	_t = 0.0
	velocity = Vector3.ZERO
	_hull.set_deferred("disabled", true)
	_tower.set_deferred("disabled", true)


## Chỗ đất bằng, khô và trống gần người để tàu đứng, cửa quay về phía người. Transform3D() = không có.
func _stand_spot(pos: Vector3, up: Vector3, ahead: Vector3) -> Transform3D:
	var shape := _planet.shape
	if absf(pos.length() - _planet.floor_radius(up)) > 3.0:
		return Transform3D()  # đang ở trên đảo mây, mái nhà hoặc đang bay
	var tube := CylinderShape3D.new()
	tube.radius = 3.4
	tube.height = 8.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = tube
	query.collision_mask = 5
	query.exclude = [_player.get_rid(), get_rid()]
	var space := get_world_3d().direct_space_state
	# Ưu tiên phía trước mặt, xa hơn một chút cũng được, rồi mới tới hai bên và sau lưng.
	for turn: float in [0.35, -0.35, 0.0, 0.7, -0.7, 1.1, -1.1, 1.6, -1.6, 2.2, -2.2, PI]:
		for far: float in [8.0, 10.5, 13.0]:
			var d := (pos + ahead.rotated(up, turn) * far).normalized()
			if _planet.near_shop(d, 4.0) or shape.in_pool(d, 3.0) or shape.liquid_depth(d) > 0.0:
				continue
			var basis_at := Basis.looking_at((pos - d * pos.dot(d)).normalized(), d)
			var low := INF
			var high := -INF
			for foot: Vector3 in [Vector3.ZERO, Vector3(2.1, 0, 1.4), Vector3(-2.1, 0, 1.4), Vector3(2.1, 0, -1.4), Vector3(-2.1, 0, -1.4), Vector3(0, 0, -4.4)]:
				var at := (d * _planet.radius + basis_at * foot).normalized()
				var level := _planet.floor_radius(at) if shape.liquid_depth(at) <= 0.0 else -INF
				low = minf(low, level)
				high = maxf(high, level)
			if high - low > 1.0 or absf(high - pos.length()) > 4.0:
				continue
			query.transform = Transform3D(basis_at, d * (high + 4.9))
			if space.intersect_shape(query, 1).is_empty():
				return Transform3D(basis_at, d * ((low + high) * 0.5 + 0.1))
	return Transform3D()


## Chỗ trống để tàu lơ lửng: chếch phía trên bên phải; vướng cây, vách thì thử cao hơn và các hướng khác.
func _hover_spot(pos: Vector3, up: Vector3, ahead: Vector3) -> Transform3D:
	var ball := SphereShape3D.new()
	ball.radius = 4.6
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.collision_mask = 5
	query.exclude = [_player.get_rid(), get_rid()]
	var space := get_world_3d().direct_space_state
	for higher: float in [0.0, 3.0, 6.5, 11.0]:
		for turn: float in [0.0, 0.5, -0.5, 1.1, -1.1, 1.8, -1.8, 2.6, -2.6, PI]:
			var f := ahead.rotated(up, turn)
			var at := pos + f.cross(up) * HOVER_AT.x + up * (HOVER_AT.y + higher) - f * HOVER_AT.z
			query.transform = Transform3D(Basis(), at + up * 1.6)
			if not space.intersect_shape(query, 1).is_empty():
				continue
			var ray := PhysicsRayQueryParameters3D.create(pos + up * 1.2, at + up * 0.8, 5, [_player.get_rid(), get_rid()])
			if not space.intersect_ray(ray).is_empty():
				continue
			return Transform3D(Basis.looking_at(f.rotated(up, 0.35), up), at)
	return Transform3D()


# ---------------------------------------------------------------- lên xuống bằng luồng sáng

func board() -> void:
	state = State.LIFTING
	_t = 0.0
	_from = Transform3D(Basis(), _player.global_position)
	_length = clampf(_player.global_position.distance_to(_belly()) / 5.5, 1.6, 3.2)
	_tower.set_deferred("disabled", true)
	_player.carried = true
	_player.velocity = Vector3.ZERO
	_player.mode = Player.Mode.FLY
	for part in ["Feet", "Torso"]:
		_player.get_node(part).set_deferred("disabled", true)


func _belly() -> Vector3:
	return global_transform * (DOOR if parked else BELLY)


func _take_helm() -> void:
	_player.blend_camera()
	_player.carried = false
	_player.piloting = true
	_player.body.hide()
	state = State.FLYING
	_hull.set_deferred("disabled", false)
	_look = global_basis.orthonormalized()
	_cam = _look
	_turn = Vector2.ZERO
	_spin = Vector2.ZERO
	velocity = global_basis.y * (15.0 if parked else 0.0)  # đứng trên đất thì phóng thẳng lên
	parked = false


## Phím F khi đang lái.
func _use() -> void:
	if state != State.FLYING:
		return
	if in_space():
		if target == "":
			_player.say("Ngắm vào một hành tinh, hoặc bấm phím số để chọn")
		else:
			start_trip(target)
		return
	leave()


## Xuống tàu: gần mặt đất thì tìm chỗ đứng rồi thả xuống, ngoài không gian thì thả trôi tự do.
func leave() -> void:
	if state != State.FLYING:
		return
	_afloat = in_space()
	if _afloat:
		_ground = _belly() - global_basis.y * 7.0
		_begin_lowering()
		return
	var spot := landing_spot(global_position)
	if spot == Vector3.ZERO:
		_player.say("Dưới này không có chỗ đứng, thử bay qua chỗ khác")
		return
	_ground = spot
	var up := spot.normalized()
	var ahead := -_look.z
	ahead = (ahead - up * ahead.dot(up)).normalized() if absf(ahead.dot(up)) < 0.98 else up.cross(_look.x).normalized()
	var over := _stand_spot(spot, up, ahead)
	parked = over != Transform3D()
	if parked:
		var foot := (over * Vector3(0, 0, -4.6)).normalized()
		_ground = foot * (_planet.floor_radius(foot) + 0.25)
	else:
		over = _hover_spot(spot, up, ahead)
	if over == Transform3D():
		over = Transform3D(Basis.looking_at(ahead, up), spot + up * 13.0)
	state = State.GLIDING
	_hull.set_deferred("disabled", true)
	_from = global_transform.orthonormalized()
	_to = over
	_t = 0.0
	_length = clampf(_from.origin.distance_to(over.origin) / 26.0, 2.6 if parked else 1.0, 6.0)
	velocity = Vector3.ZERO


func _begin_lowering() -> void:
	state = State.LOWERING
	_t = 0.0
	_hull.set_deferred("disabled", true)
	velocity = Vector3.ZERO
	_length = clampf(_belly().distance_to(_ground) / 4.6, 1.2 if parked else 1.6, 3.6)
	_player.blend_camera()
	_player.piloting = false
	_player.carried = true
	_player.global_position = _belly()
	_player.altitude = _player.global_position.length() - _planet.radius
	_player.mode = Player.Mode.FLY
	_player.free = _afloat
	_player._look = _look
	_player.body.show()
	_player._cam_up = _look.y if _afloat else _planet.up_at(_player.global_position)
	if not _afloat:
		_player.look_toward(global_position - _look.z * 60.0, -0.14)
	_player._orient_body(1.0)
	_player.reset_physics_interpolation()


func _set_down() -> void:
	_player.global_position = _ground
	_release()
	if _afloat:
		_player._set_fly(true, 0.0)
	else:
		_player.mode = Player.Mode.WALK
	_player.reset_physics_interpolation()
	_shrink()


## Chỗ một người đứng được gần điểm ngay dưới tàu nhất. Vector3.ZERO = không có.
func landing_spot(pos: Vector3) -> Vector3:
	var island := _planet.nearest_island(pos)
	if island and pos.distance_to(island.global_position) < 60.0:
		return island.to_global(Vector3(0, 0.5, 1.2))
	var up := pos.normalized()
	var side := up.cross(Vector3.UP if absf(up.y) < 0.9 else Vector3.RIGHT).normalized()
	var shape := _planet.shape
	var ball := SphereShape3D.new()
	ball.radius = 1.1
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.collision_mask = 6
	var space := get_world_3d().direct_space_state
	# Hành tinh Nước chỉ có mai rùa và lá sen để đứng.
	var pad := shape.nearest_pad(up, 2.6)
	if not pad.is_empty() and up.angle_to(pad.dir) * _planet.radius < 14.0:
		return pad.dir * (_planet.floor_radius(pad.dir) + 0.25)
	for i in 900:
		var away := 150.0 * pow(i / 900.0, 0.8)
		var d := up.rotated(side.rotated(up, i * 2.39996).normalized(), away / _planet.radius)
		if shape.liquid_depth(d) > 0.0 or shape.normal(d).dot(d) < 0.90:
			continue
		var fits := true
		for a in 4:
			var rim := d.rotated(side.rotated(up, a * TAU / 4.0).normalized(), 1.6 / _planet.radius)
			fits = fits and shape.liquid_depth(rim) <= 0.0
		if not fits:
			continue
		var out := d * _planet.floor_radius(d)
		query.transform = Transform3D(Basis(), out + d * 1.8)
		if space.intersect_shape(query, 1).is_empty():
			return out + d * 0.25
	return Vector3.ZERO if pad.is_empty() else pad.dir * (_planet.floor_radius(pad.dir) + 0.25)


# ---------------------------------------------------------------- mỗi bước vật lý

func _physics_process(delta: float) -> void:
	if _game == null or _player.planet == null:
		return
	var reach := 0.0
	var ring := 0.0    # độ mở của hố đen quanh tàu
	var beam := 0.0    # độ sáng của luồng hút
	match state:
		State.STOWED:
			global_position = _player.global_position
			speed = 0.0
		State.GROWING:
			_t = minf(_t + delta / 1.7, 1.0)
			reach = smoothstep(0.0, 0.12, _t) * smoothstep(1.0, 0.85, _t)
			ring = smoothstep(0.05, 0.35, _t) * smoothstep(1.0, 0.75, _t)
			var k := smoothstep(0.22, 0.92, _t)
			model.scale = Vector3.ONE * maxf(k * (1.0 + 0.16 * sin(k * PI)), 0.01)
			model.lift = 0.0 if parked else k * 0.6
			if parked:
				# Tàu mọc lên ngoài tầm nhìn thì quay mặt về phía nó.
				var up := _player.up_direction
				var to := (global_position - _player.global_position).slide(up).normalized()
				var off := _player._forward.signed_angle_to(to, up)
				if absf(off) > 0.5:
					_player._forward = _player._forward.rotated(up, off * minf(delta * 4.0, 1.0)).normalized()
			if _t >= 1.0:
				model.scale = Vector3.ONE
				state = State.HOVER
				_tower.set_deferred("disabled", not parked)
		State.HOVER:
			speed = 0.0
			model.lift = 0.0 if parked else 0.45
			model.power = 0.0
			var away := _player.global_position.distance_to(global_position)
			if _game.trial() and not _player.fishing.busy():
				_player.say("Tàu tự về nhẫn trong lúc bạn vượt thử thách")
				_shrink()
			elif away > TIDY and not _player.fishing.busy():
				_player.say("Tàu đã tự về nhẫn. Bấm G để gọi lại")
				if away > TIDY_SEEN:
					stow()
				else:
					_shrink()
		State.SHRINKING:
			_t = minf(_t + delta / 1.3, 1.0)
			reach = smoothstep(0.0, 0.15, _t) * smoothstep(1.0, 0.88, _t)
			ring = smoothstep(0.0, 0.25, _t) * smoothstep(1.0, 0.85, _t)
			model.scale = Vector3.ONE * maxf(1.0 - smoothstep(0.15, 0.85, _t), 0.01)
			model.lift = 0.0
			model.power = 0.0
			if _t >= 1.0:
				stow()
		State.LIFTING:
			_t = minf(_t + delta / _length, 1.0)
			beam = 0.0 if parked else smoothstep(0.0, 0.15, _t)
			model.lift = 0.0 if parked else 0.5
			_carry(_from.origin, _belly(), smoothstep(0.12, 1.0, _t), delta)
			if _t >= 1.0:
				_take_helm()
		State.LOWERING:
			_t = minf(_t + delta / _length, 1.0)
			beam = 0.0 if parked else smoothstep(1.0, 0.9, _t)
			model.lift = 0.0 if parked else 0.5
			model.power = lerpf(model.power, 0.0, 0.15)
			_carry(_belly(), _ground, smoothstep(0.0, 1.0, _t), delta)
			if _t >= 1.0:
				_set_down()
		State.GLIDING: _glide(delta)
		State.FLYING: _fly(delta)
		State.TRIP: _travel(delta)
	if _player.piloting:
		_player.global_position = global_position + global_basis.y * 1.2
	_player.body.reach = move_toward(_player.body.reach, reach, delta * 6.0)
	fx.ring = ring
	fx.beam = beam
	fx.feet = _ground if state == State.LOWERING else _from.origin
	_blow_dust()


## Người trôi trong luồng sáng, xoay chậm.
func _carry(a: Vector3, b: Vector3, k: float, delta: float) -> void:
	_player.global_position = a.lerp(b, k)
	var up := _planet.up_at(_player.global_position)
	_player.up_direction = up
	if parked:
		_player.face((a - b if state == State.LOWERING else b - a).slide(up).normalized() * (-1.0 if state == State.LOWERING else 1.0))
		_player._orient_body(1.0 - exp(-8.0 * delta))
	elif not _player.free:
		_player.face(_player._facing.rotated(up, delta * 0.9 * sin(k * PI)))
		_player._orient_body(1.0 - exp(-6.0 * delta))


func _fly(delta: float) -> void:
	var pos := global_position
	var up := _planet.up_at(pos)
	var surface: float = _game.nearest(pos)[1]
	var clear := pos.length() - _planet.floor_radius(pos)

	# Lò xo tắt dần: tàu tăng tốc xoay từ từ, dừng xoay cũng từ từ.
	var want := (_turn * 1.0).limit_length(MAX_TURN)
	_spin = _spin.lerp(want, 1.0 - exp(-3.6 * delta))
	var turn := _spin * delta
	_turn -= turn
	_look = _look.rotated(_look.y.normalized(), -turn.x).orthonormalized()
	_look = _look.rotated(_look.x.normalized(), -turn.y).orthonormalized()
	# Gần hành tinh thì tự giữ thăng bằng, sàn tàu hướng xuống đất.
	var f := -_look.z
	var level := smoothstep(1400.0, 250.0, surface) * (1.0 - pow(f.dot(up), 2.0))
	if level > 0.01:
		var roll := _look.y.signed_angle_to((up - f * up.dot(f)).normalized(), f)
		_look = _look.rotated(f, roll * level * minf(1.0, 2.0 * delta)).orthonormalized()

	var throttle := Input.get_axis("move_back", "move_forward")
	var slide := Input.get_axis("move_left", "move_right")
	var lift := Input.get_axis("descend", "jump")
	# Càng gần mặt đất càng chậm; ra xa thì đạt tốc độ tối đa.
	var top := clampf(maxf(surface, 0.0) * 0.65 + 16.0, 20.0, cruise_speed())
	if Input.is_action_pressed("boost"):
		top *= _player.boost_at(surface)
	var wish := (f * throttle + _look.x * slide * 0.4 + (up if clear < 400.0 else _look.y) * lift * 0.5).limit_length(1.0) * top
	# Quán tính lớn: nhả ga vẫn trôi, đổi hướng thì trượt theo đường cũ một đoạn.
	velocity = velocity.lerp(wish, 1.0 - exp(-(1.15 if wish != Vector3.ZERO else 0.9) * delta))
	if clear < 3.0:
		velocity += up * (maxf(-velocity.dot(up), 0.0) + (3.0 - clear) * 4.0)
	velocity = _game.contain(pos, velocity, delta, 260.0)
	move_and_slide()
	speed = velocity.length()
	var near := 0.35 * smoothstep(45.0, 12.0, clear)
	_pose(delta, _spin.x, clampf(throttle * 0.75 + 0.15, 0.08, 1.0), clampf(near + maxf(lift, 0.0) * 0.75, 0.0, 1.0))
	_aim()


## Hành tinh gần tâm màn hình nhất sẽ được chọn làm đích.
func _aim() -> void:
	if _locked and target != _planet.planet_id:
		return
	_locked = false
	target = ""
	if not in_space():
		return
	var best := 0.965
	for p in PlanetData.open():
		if p.id == _planet.planet_id:
			continue
		var dot := (_game.orbit.world_of(p.id) - global_position).normalized().dot(-_look.z)
		if dot > best:
			best = dot
			target = p.id


func _glide(delta: float) -> void:
	_t = minf(_t + delta / _length, 1.0)
	# Lượn ngang trước, hạ thẳng đứng sau.
	var over := _from.origin.lerp(_to.origin, smoothstep(0.0, 0.85, _t))
	var k := smoothstep(0.0, 1.0, _t)
	global_position = over.normalized() * lerpf(_from.origin.length(), _to.origin.length(), k)
	if parked:
		# Lên cao trên chỗ đậu, dựng đứng tàu rồi hạ thẳng xuống bằng lửa đuôi.
		var high := _to.origin.length() + 15.0
		over = _from.origin.lerp(_to.origin, smoothstep(0.0, 0.55, _t))
		global_position = over.normalized() * (lerpf(_from.origin.length(), high, smoothstep(0.0, 0.5, _t)) if _t < 0.5 else lerpf(high, _to.origin.length(), smoothstep(0.5, 1.0, _t)))
		model.upright = smoothstep(0.25, 0.62, _t)
	global_basis = _from.basis.slerp(_to.basis, smoothstep(0.0, 0.9, _t))
	_look = global_basis
	speed = _from.origin.distance_to(_to.origin) / _length * (1.0 - _t)
	model.power = lerpf(model.power, 0.12 if not parked or _t < 0.4 else 0.34 * (1.0 - smoothstep(0.9, 1.0, _t)), 0.1)
	model.lift = lerpf(model.lift, 0.6, 0.1)
	if _t >= 1.0:
		_begin_lowering()


# ---------------------------------------------------------------- chuyến bay

func start_trip(id: String) -> void:
	target = id
	var orbit := _game.orbit
	var goal := orbit.system_position(id)
	_start = orbit.to_system(global_position)
	# Tới nơi ở phía có nắng cho đẹp.
	var back := (_start - goal).normalized()
	var data := PlanetData.find(id)
	_arrive = (back + -goal.normalized() * 0.9).normalized() * (data.radius + 330.0)
	var d := _start.distance_to(goal)
	var out := (_start - orbit.system_position(_planet.planet_id)).normalized()
	_length = trip_time(id)
	_plan_path(out * minf(d * 0.25, 1600.0), _arrive.normalized() * minf(d * 0.25, 2600.0), goal)
	_t = 0.0
	trip_left = _length
	state = State.TRIP
	_game.prepare(id)


## Chọn đường cong không đi xuyên mặt trời và các hành tinh khác.
func _plan_path(a: Vector3, b: Vector3, goal: Vector3) -> void:
	var orbit := _game.orbit
	var bodies := [[Vector3.ZERO, orbit.sun.size * 2.4]]
	for p in PlanetData.open():
		bodies.append([orbit.system_position(p.id), p.radius + 100.0])
	var axis := (goal - _start).normalized()
	var side := axis.cross(Vector3.UP).normalized()
	var best := -INF
	for reach: float in [0.0, 700.0, 1800.0, 4000.0, 8000.0]:
		for i in 8:
			var push := side.rotated(axis, i * TAU / 8.0) * reach
			var gap := INF
			for k in 61:
				var at := _curve(_start, _start + a + push, goal + _arrive + b + push, goal + _arrive, k / 60.0)
				for body: Array in bodies:
					gap = minf(gap, at.distance_to(body[0]) - body[1])
			if gap > best:
				best = gap
				_bend_a = a + push
				_bend_b = b + push
			if best > 0.0:
				return


static func _curve(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	return p0.bezier_interpolate(p1, p2, p3, t)


func _trip_point(t: float) -> Vector3:
	var goal := _game.orbit.system_position(target)
	return _game.orbit.to_world(_curve(_start, _start + _bend_a, goal + _arrive + _bend_b, goal + _arrive, t))


func _travel(delta: float) -> void:
	if Input.is_action_just_pressed("move_back"):
		state = State.FLYING
		velocity = -_look.z * minf(speed, cruise_speed())
		_spin = Vector2.ZERO
		_turn = Vector2.ZERO
		_player.say("Đã dừng chuyến bay")
		return
	# Đích chưa dựng xong thì chờ giữa đường, bình thường không xảy ra.
	var limit := 1.0 if _planet.planet_id == target else 0.62
	_t = minf(_t + delta / _length, limit)
	trip_left = (1.0 - _t) * _length
	var k := _ease(_t)
	var at := _trip_point(k)
	speed = at.distance_to(global_position) / delta
	var heading := _trip_point(minf(k + 0.004, 1.0)) - _trip_point(maxf(k - 0.004, 0.0))
	var f := heading.normalized()
	var up := _look.y
	if _planet.planet_id == target:
		up = up.lerp(_planet.up_at(at), 0.02)
	up = (up - f * up.dot(f)).normalized()
	var want := Basis.looking_at(f, up)
	var yaw := (-_look.z).signed_angle_to(f, _look.y) / maxf(delta, 0.001)
	_look = _look.slerp(want, 1.0 - exp(-lerpf(1.6, 4.0, smoothstep(0.1, 0.4, _t)) * delta)).orthonormalized()
	velocity = Vector3.ZERO
	global_position = at
	_pose(delta, -yaw * 0.3, 1.0, 0.0)
	if _t >= 1.0:
		state = State.FLYING
		velocity = f * 40.0
		_spin = Vector2.ZERO
		_turn = Vector2.ZERO
		target = ""
		_locked = false
		_player.say("Đã tới %s. Giữ Ctrl để hạ xuống, bấm F để xuống tàu" % _planet.planet_name)


## Tăng tốc êm, chạy nhanh ở giữa, hãm êm khi tới nơi.
static func _ease(t: float) -> float:
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


func _pose(delta: float, yaw_rate: float, power: float, lift: float) -> void:
	global_basis = global_basis.orthonormalized().slerp(_look, 1.0 - exp(-6.0 * delta)).orthonormalized()
	_bank = lerpf(_bank, clampf(-yaw_rate * 0.75, -0.6, 0.6), 1.0 - exp(-2.2 * delta))
	model.power = lerpf(model.power, power, 1.0 - exp(-3.0 * delta))
	model.lift = lerpf(model.lift, lift, 1.0 - exp(-5.0 * delta))


## Động cơ thổi bụi, nước hoặc tuyết bên dưới khi bay thấp.
func _blow_dust() -> void:
	var up := _planet.up_at(global_position)
	var clear := global_position.length() - _planet.floor_radius(global_position)
	fx.dust(visible and model.lift > 0.15 and clear < 17.0 and model.scale.x > 0.5, up * _planet.floor_radius(global_position), up, _planet)


func _process(delta: float) -> void:
	var flying := state in [State.FLYING, State.TRIP]
	model.rotation.z = lerpf(model.rotation.z, _bank if flying else 0.0, 1.0 - exp(-6.0 * delta))
	model.position.y = sin(Time.get_ticks_msec() * 0.0014) * 0.16 if state in [State.HOVER, State.LIFTING, State.LOWERING] and not parked else 0.0
	if flying:
		model.upright = move_toward(model.upright, 0.0, delta / 1.2)
	cockpit.turn = lerpf(cockpit.turn, _spin.x / MAX_TURN if state == State.FLYING else _bank * -1.2, 1.0 - exp(-7.0 * delta))
	cockpit.pull = lerpf(cockpit.pull, _spin.y / MAX_TURN, 1.0 - exp(-7.0 * delta))
	if state != State.STOWED and not _player.piloting:
		model.visible = true
		cockpit.visible = false


## Kéo camera lại gần nếu có vách đá chắn giữa nó và tàu, nhưng không gần tới mức chui vào thân tàu.
func _clear(from: Vector3, to: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [get_rid(), _player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return to
	return from + (to - from).normalized() * maxf(from.distance_to(hit.position) - 0.8, 9.5)


## Camera khi đang lái, do Player gọi mỗi khung hình.
func frame_camera(cam: Camera3D, delta: float) -> void:
	var xf := get_global_transform_interpolated()
	var first := _player.first_person
	model.visible = not first
	cockpit.visible = first
	var body := xf.basis.orthonormalized()
	_cam = _cam.orthonormalized().slerp(body, 1.0 if first else 1.0 - exp(-3.4 * delta))
	var pos := xf.origin + body * cockpit.position
	if not first:
		pos = xf.origin + body.y * 2.0 + _cam * Vector3(0, 3.0, 15.5 + 3.0 * smoothstep(200.0, 1500.0, speed))
		var low := _planet.floor_radius(pos) + 1.2
		pos = pos.normalized() * maxf(pos.length(), low)
	var turn := _cam
	if _player.front:
		# Góc nhìn thứ hai: camera đứng trước mũi tàu, nhìn ngược lại.
		turn = _cam * Basis(Vector3.UP, PI)
		pos = xf.origin + body.y * 2.0 + _cam * Vector3(0, 2.5, -17.0)
		pos = pos.normalized() * maxf(pos.length(), _planet.floor_radius(pos) + 1.2)
	if not first:
		pos = _clear(xf.origin + body.y * 2.0, pos)
	cam.global_transform = Transform3D(turn, pos)
	_fov = lerpf(_fov, 72.0 + (10.0 if first else 20.0) * smoothstep(100.0, 1800.0, speed), 1.0 - exp(-2.5 * delta))
	cam.fov = lerpf(_fov, Player.ZOOM_FOV, _player.zoom)
