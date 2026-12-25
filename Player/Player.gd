class_name Player
extends CharacterBody3D
## Nhân vật: đi bộ quanh hành tinh, bơi, bay và ra không gian.
## Trọng lực luôn hướng về tâm hành tinh.

signal notice(text: String)

enum Mode { WALK, SWIM, FLY }

const WADE := 0.35       ## lội được tới độ sâu này
const VIEW_FOV := 68.0
const JUMP_EARLY := 0.15 ## khu cấm bay: bấm nhảy sớm chừng này giây trước khi đáp vẫn được tính
const JUMP_LATE := 0.1   ## hụt chân chừng này giây rồi vẫn nhảy được
const FRONT_DISTANCE := 4.4
const INDOORS := 2.5     ## máy quay cách bao xa khi ở trong nhà
const PRESS := 0.3       ## lực ấn chân xuống đất khi đi, m/s
const ZOOM_FOV := 13.0   ## góc nhìn khi soi ống nhòm (khoảng 6 lần)
const PORTRAIT_FOV := 34.0 ## góc nhìn thứ hai thì R chỉ kéo gần khuôn mặt

@export_group("Đi bộ")
@export var walk_speed := 6.0
@export var run_speed := 8.4
@export var jump_speed := 8.5
@export var allow_swim := false        ## tạm khóa xuống nước; bật lại thì bơi được
@export_group("Bay")
@export var fly_speed_ground := 13.5   ## tốc độ bay sát đất
@export var fly_speed_space := 95.0    ## tốc độ bay ngoài không gian
@export var fly_boost := 1.3            ## giữ Shift khi bay gần hành tinh
@export var space_boost := 1.8         ## giữ Shift ngoài không gian
@export var sprint_time := 0.9         ## giữ Shift bao lâu thì đạt tốc độ cao nhất (giây)
@export var sink_low := 2.0            ## thả Space: rơi chậm cỡ này khi sát đất (m/s)
@export var sink_high := 9.0           ## và cỡ này khi còn ở trên cao
@export var auto_jet_speed := 9.5      ## rơi nhanh hơn mức này thì đai tên lửa tự bật mức 1
@export_group("Camera")
@export var mouse_sensitivity := 0.0025
@export var camera_distance := 6.0

var mode := Mode.WALK
var first_person := false
var front := false      ## góc nhìn thứ hai: camera đứng trước mặt, nhìn thẳng vào chú mèo
var zoom := 0.0       ## 0..1, đang giữ R soi ống nhòm
var ship: Ship
var vitals: Vitals
var game: SolarSystem
var chair := Chair.new()  ## ghế nghỉ cất trong nhẫn
var perch := Perch.new(self)  ## đang ngồi ghế, nằm giường hay leo thang trong làng
var piloting := false ## đang ngồi trong tàu
var planet: Planet
var altitude := 0.0   ## so với mực nước biển
var clearance := 0.0  ## so với mặt đất/mặt nước ngay bên dưới
var jet := 0          ## đai tên lửa: 0 = tắt, 1 = đỡ rơi chậm, 2 = đẩy bay lên
var free := false     ## ngoài không gian: trôi tự do, xoay nhìn mọi hướng
var riding := false   ## đang bị sâu cát hay cá khổng lồ kéo đi (xem Ride); lúc đó carried cũng bật
var carried := false  ## đang được luồng sáng của tàu nâng lên / hạ xuống

# Tác động của sự kiện (bão, động đất...), do EventDirector đặt mỗi khung hình.
var slow := 1.0            ## nhân với tốc độ di chuyển
var push := Vector3.ZERO   ## gió đẩy, m/s
var stun := 0.0            ## còn bao nhiêu giây không cử động được
var shake := 0.0           ## độ rung camera
var no_fly := false        ## trong khu khó: đai tên lửa không bật được
var boxed := false         ## trong mê cung và lăng mộ: chỉ nhìn được bằng mắt mèo, ra ngoài thì trở lại góc nhìn cũ
var jet_broken := false    ## đai tên lửa chập chờn, không lên được mức 2

var _jump_wish := 0.0      ## >0: vừa bấm nhảy khi chưa chạm đất, đáp xuống là nhảy ngay
var _ledge := 0.0          ## >0: chân vừa rời mặt đất, vẫn còn nhảy được
var _forward := Vector3.FORWARD  ## hướng nhìn ngang, luôn vuông góc với hướng lên
var _facing := Vector3.FORWARD   ## hướng thân người
var _pitch := -0.16
var _fly_time := 0.0
var _walk_phase := 0.0
var _sprint := 0.0    ## 0..1, tăng dần khi giữ Shift
var _torch := Torch.new()
var _dark_told := false
var _cam_dist := 6.0
var _notice_time := 0.0
var _wide := VIEW_FOV
var _look := Basis.IDENTITY   ## hướng nhìn khi trôi tự do
var _cam_up := Vector3.UP
var _blend := 0.0             ## 1 -> 0: camera đang lướt từ chỗ cũ sang chỗ mới
var _blend_from := Transform3D()
var _ball := SphereShape3D.new()
var _shoulder := 0.0  ## camera lệch sang phải khi câu để nhìn thấy phao

@onready var body: CatModel = $Body
@onready var _feet: CollisionShape3D = $Feet
@onready var _torso: CollisionShape3D = $Torso
@onready var camera: Camera3D = $Camera
@onready var fishing: Fishing = $Fishing


func _ready() -> void:
	motion_mode = MOTION_MODE_GROUNDED
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.6
	floor_constant_speed = true  # lên dốc không bị chậm lại
	add_child(_torch)
	add_child(chair)
	chair.setup(self)
	camera.top_level = true
	camera.far = 90000.0
	camera.near = 0.05
	_ball.radius = 0.24
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func spawn(p_planet: Planet) -> void:
	planet = p_planet
	fishing.cancel()
	if ship:
		ship.stow()
	stun = 0.0
	place_at(planet.spawn_dir, 1.0)
	# Nhìn về phía suối cho khung hình đầu tiên đẹp.
	var river := planet.shape.river
	if not river.is_empty():
		look_toward(river[river.size() / 2] * planet.radius)


func place_at(dir: Vector3, above_ground: float) -> void:
	dir = dir.normalized()
	var ground := planet.floor_radius(dir)
	global_position = dir * (ground + above_ground)
	altitude = global_position.length() - planet.radius
	velocity = Vector3.ZERO
	mode = Mode.FLY if above_ground > 3.0 else Mode.WALK
	_fly_time = 0.0
	free = false
	_cam_up = dir
	_place_shapes(dir)
	look_toward(global_position + dir.cross(Vector3.RIGHT if absf(dir.x) < 0.9 else Vector3.UP))
	_orient_body(1.0)
	reset_physics_interpolation()


## Đặt người vào đúng một điểm (đỉnh trụ, lá sen...), đứng yên. Dùng khi rơi ở khu khó.
func put(at: Vector3) -> void:
	blend_camera()
	global_position = at
	velocity = Vector3.ZERO
	mode = Mode.WALK
	free = false
	_cam_up = at.normalized()
	_place_shapes(at.normalized())
	reset_physics_interpolation()


func look_toward(target: Vector3, pitch := -0.16) -> void:
	var up := planet.up_at(global_position)
	var f := target - global_position
	f -= up * f.dot(up)
	if f.length() > 0.01:
		_forward = f.normalized()
		_facing = _forward
	_pitch = pitch


## Quay người về một hướng nằm ngang.
func face(dir: Vector3) -> void:
	_facing = dir


func look_direction() -> Vector3:
	if free:
		return -_look.z
	var up := planet.up_at(global_position)
	return _forward.rotated(_forward.cross(up).normalized(), _pitch)


func _unhandled_input(event: InputEvent) -> void:
	if planet == null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var turn: Vector2 = event.relative * mouse_sensitivity * camera.fov / VIEW_FOV
		if piloting:
			ship.steer(turn)
			return
		if free:
			_look = (_look * Basis(Vector3.UP, -turn.x) * Basis(Vector3.RIGHT, -turn.y)).orthonormalized()
			return
		_forward = _forward.rotated(planet.up_at(global_position), -turn.x).normalized()
		_pitch = clampf(_pitch - turn.y, -1.5, 1.5)
	elif event.is_action_pressed("toggle_view"):
		_next_view()
	elif event.is_action_pressed("torch"):
		toggle_torch()
	elif event.is_action_pressed("chair") and not event.is_echo():
		chair.toggle()
	elif perch.used:
		return
	elif piloting:
		return  # tàu tự nhận phím
	elif fishing.busy() or carried or stun > 0.0:
		return  # đang câu, đang trong luồng sáng hoặc bị choáng thì đứng yên
	elif event.is_action_pressed("jump") and not event.is_echo() and not fishing.resting():
		if no_fly:
			_jump_wish = JUMP_EARLY
			if not is_on_floor() and clearance > 2.5 and _ledge <= 0.0:
				_set_fly(true)  # chỉ để báo là đai đang bị khoá
		elif mode == Mode.SWIM or (mode == Mode.WALK and not is_on_floor() and _ledge <= 0.0):
			_set_fly(true)


## C: góc nhìn thứ ba -> thứ nhất -> thứ hai -> thứ ba.
func _next_view() -> void:
	if boxed:
		say("Ở trong này chỉ nhìn được bằng mắt mèo thôi")
	elif front:
		front = false
	elif first_person:
		first_person = false
		front = true
		_cam_dist = FRONT_DISTANCE
		face_ahead()
	else:
		first_person = true


## Quay người về hướng đang nhìn.
func face_ahead() -> void:
	if not fishing.busy() and not chair.used and not perch.used:
		_facing = _forward


func toggle_torch() -> void:
	_torch.on = not _torch.on
	_dark_told = true


func torch_on() -> bool:
	return _torch.on


## Kháng được mấy phần các hiệu ứng xấu (choáng, gió, ghì chân, độc, nhiễu sóng), 0..1.
func ward() -> float:
	return 0.0 if vitals == null or vitals.dead else 1.0 if vitals.immune else Perks.share("ward")


## Hiện một dòng thông báo, không lặp lại liên tục.
func say(text: String) -> void:
	if _notice_time <= 0.0:
		_notice_time = 2.5
		notice.emit(text)


func _set_fly(on: bool, kick := 5.0) -> void:
	if on and no_fly:
		if kick > 0.0:
			say("Đai tên lửa không bật được ở đây, chỉ nhảy thôi")
		return
	if on and mode != Mode.FLY:
		mode = Mode.FLY
		_fly_time = 0.0 if kick > 0.0 else 0.5
		velocity += planet.up_at(global_position) * kick
	elif not on:
		mode = Mode.WALK


func _physics_process(delta: float) -> void:
	if planet == null:
		return
	var up := planet.up_at(global_position)
	up_direction = up
	_place_shapes(up)
	_forward = (_forward - up * _forward.dot(up)).normalized()
	altitude = global_position.length() - planet.radius
	clearance = global_position.length() - planet.floor_radius(global_position)
	_notice_time -= delta
	# Kháng hiệu ứng: choáng qua nhanh hơn, gió đẩy và bùn cát ghì chân nhẹ hơn.
	var wind := push * (1.0 - ward())
	stun = maxf(stun - delta / maxf(1.0 - ward(), 0.02), 0.0)
	_jump_wish -= delta
	_ledge = JUMP_LATE if is_on_floor() else _ledge - delta
	_sprint = move_toward(_sprint, float(Input.is_action_pressed("boost")), delta / (sprint_time if Input.is_action_pressed("boost") else 0.35))
	if piloting or carried:
		jet = 0
		chair.leave()
		perch.drop()
		return

	var input := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	if perch.hold(delta, input):
		jet = 0
		_orient_body(1.0 - exp(-9.0 * delta))
		return
	if chair.stay(input):
		input = Vector2.ZERO
	if fishing.busy() or fishing.resting() or stun > 0.0:
		input = Vector2.ZERO
	var right := _forward.cross(up)
	if mode == Mode.WALK and wind.dot(up) > 5.0 and not fishing.busy():
		_set_fly(true, 3.0)  # bị gió lốc nhấc lên
	if mode == Mode.FLY and no_fly:
		mode = Mode.WALK
	if mode == Mode.FLY:
		_fly(delta, up, right, input)
	else:
		_walk(delta, up, right, input)
	if wind != Vector3.ZERO and not fishing.busy():
		if mode == Mode.FLY or not is_on_floor():
			velocity += (wind - up * wind.dot(up)) * delta
		velocity += up * maxf(wind.dot(up), 0.0) * delta
	if not allow_swim:
		_keep_dry(up)
	if game:
		velocity = game.contain(global_position, velocity, delta, 200.0)
	move_and_slide()
	if mode == Mode.FLY:
		_try_land(up)
	_rescue()
	_orient_body(1.0 - exp(-10.0 * delta))


func _walk(delta: float, up: Vector3, right: Vector3, input: Vector2) -> void:
	jet = 0
	var speed := lerpf(walk_speed, run_speed, _sprint) * (1.0 + Perks.share("run")) * lerpf(slow, 1.0, ward())
	var vertical := velocity.dot(up)
	var flat := velocity - up * vertical
	mode = Mode.SWIM if allow_swim and altitude < -0.75 else Mode.WALK
	if mode == Mode.SWIM:
		speed *= 0.6
		vertical = lerpf(vertical, (-1.0 - altitude) * 4.0, 1.0 - exp(-8.0 * delta))
	elif _ledge > 0.0 and (_jump_wish > 0.0 or Input.is_action_just_pressed("jump")) and not fishing.busy() and not fishing.resting() and stun <= 0.0:
		vertical = jump_speed
		_jump_wish = 0.0
		_ledge = 0.0
	elif is_on_floor():
		# Luôn ấn nhẹ xuống: đúng bằng 0 thì sai số làm tròn hay thành "đang đi lên", chân rời đất từng nhịp.
		vertical = -PRESS
	else:
		vertical -= planet.gravity * pull() * delta
		if vertical < -auto_jet_speed and clearance > 1.5:
			_set_fly(true, 0.0)  # rơi từ trên cao: đai tên lửa tự bật mức 1
	var wish := (_forward * input.y + right * input.x) * speed
	if push != Vector3.ZERO and is_on_floor() and not fishing.busy():
		wish += (push - up * push.dot(up)) * (1.0 - ward()) * (0.10 if input == Vector2.ZERO else 0.15)  # gió lùa
	flat = flat.move_toward(wish, (45.0 if is_on_floor() else 18.0) * delta)
	velocity = flat + up * maxf(vertical, -60.0)
	if input != Vector2.ZERO:
		_facing = (_forward * input.y + right * input.x).normalized()
	_walk_phase += flat.length() * delta * 2.1


## Không cho đi xuống nước sâu, dung nham, bùn...: đi bộ thì bị chặn ở mép và trượt dọc bờ,
## bay thì được giữ lơ lửng bên trên.
func _keep_dry(up: Vector3) -> void:
	if no_fly or planet.on_bridge(global_position):
		return  # khu khó tự lo chuyện rơi xuống nước
	var here := planet.shape.liquid_depth(up)
	if mode == Mode.FLY:
		if here > WADE and clearance < 1.4:
			velocity += up * maxf((1.4 - clearance) * 3.0 - velocity.dot(up), 0.0)
			if clearance < 0.2:
				global_position += up * (0.2 - clearance)
		return
	# Lá sen chỉ cao hơn mặt nước chừng gang tay, nên ở đó phải chạm nước thật mới tính là rơi xuống.
	if here > WADE and clearance < (0.9 if planet.shape.pads.is_empty() else 0.1):
		_set_fly(true)  # lỡ rơi xuống thì balo phản lực tự đỡ
		say(_wet_text())
		return
	var flat := velocity - up * velocity.dot(up)
	if flat.length() < 0.05 or clearance > 3.5 or not is_on_floor() and not planet.shape.pads.is_empty():
		return
	if is_on_floor() and _hop_pad(up, flat.normalized()):
		return
	var ahead := up * global_position.length() + flat * 0.05 + flat.normalized() * 0.5
	var there := planet.shape.liquid_depth(ahead.normalized())
	if there <= WADE or there <= here:
		return
	# Hướng nước sâu dần: bỏ phần vận tốc đi về phía đó.
	var a := flat.normalized()
	var b := a.cross(up)
	var deeper := a * (_depth(ahead + a * 0.4) - _depth(ahead - a * 0.4)) + b * (_depth(ahead + b * 0.4) - _depth(ahead - b * 0.4))
	deeper = deeper.normalized() if deeper.length() > 0.001 else a
	velocity -= deeper * maxf(velocity.dot(deeper), 0.0)
	var rest := velocity - up * velocity.dot(up)
	if _depth(ahead - flat * 0.05 - a * 0.5 + rest * 0.05 + rest.limit_length(1.0) * 0.4) > WADE:
		velocity = up * velocity.dot(up)
	say(_wet_text())


## Đang đi mà trước mặt có lá sen hay bệ đá khác vừa tầm thì tự bước nhảy sang.
func _hop_pad(up: Vector3, way: Vector3) -> bool:
	if planet.shape.pads.is_empty() or fishing.busy() or _depth(global_position + way * 0.6) <= WADE:
		return false
	for i in 7:
		var far := 1.0 + i * 0.45
		if not planet.shape.pad_at((global_position + way * far).normalized()).is_empty():
			var pace := clampf(velocity.dot(way), 4.5, 9.0)
			velocity = way * pace + up * clampf(planet.gravity * (far + 0.5) / pace * 0.5, 2.5, jump_speed)
			_ledge = 0.0
			return true
	return false


## Bay là là trên lá sen mà không bấm gì thì người trôi nhẹ về giữa lá để đáp cho trúng.
func _seek_pad(up: Vector3, delta: float) -> void:
	var best := {}
	var gap := 3.0
	for off: Vector3 in [Vector3.ZERO, _forward, -_forward, _forward.cross(up), up.cross(_forward)]:
		var pad := planet.shape.pad_at((global_position + off * 1.1).normalized())
		if not pad.is_empty() and global_position.distance_to(pad.dir * global_position.length()) < gap + pad.r:
			best = pad
			break
	if best.is_empty():
		return
	var to: Vector3 = best.dir * global_position.length() - global_position
	to -= up * to.dot(up)
	if to.length() > maxf(best.r - 0.9, 0.15):
		velocity = velocity.lerp(to.limit_length(1.0) * 3.5 + up * velocity.dot(up), 1.0 - exp(-5.0 * delta))


func _depth(pos: Vector3) -> float:
	return planet.shape.liquid_depth(pos.normalized())


func _wet_text() -> String:
	return "Tạm thời chưa xuống %s được. Bay qua nhé (giữ Space)" % ("lỗ băng" if planet.data.liquid.solid else planet.data.liquid.name)


## Sức hút của hành tinh: 1 ở gần mặt đất, giảm dần theo độ cao, 0 ngoài không gian.
func pull() -> float:
	return fade(altitude)


static func fade(high: float) -> float:
	return 1.0 - smoothstep(70.0, 420.0, high)


## Shift nhân tốc độ bay lên bao nhiêu: vừa phải ở gần hành tinh, nhiều hơn ngoài không gian.
func boost_at(high: float) -> float:
	return lerpf(fly_boost, space_boost, smoothstep(150.0, 420.0, high))


## Đang giữ Shift và thật sự di chuyển.
func sprinting() -> bool:
	return _sprint > 0.5 and Input.get_vector("move_left", "move_right", "move_back", "move_forward") != Vector2.ZERO


func in_space() -> bool:
	return altitude > 300.0


## Bay bằng đai tên lửa. Giữ Space: mức 2, phản lực thắng trọng lực nên bay lên.
## Thả Space: mức 1, phản lực yếu hơn trọng lực một chút nên rơi chậm. Ctrl: tắt, rơi nhanh.
func _fly(delta: float, up: Vector3, right: Vector3, input: Vector2) -> void:
	_fly_time += delta
	var lift := Input.get_axis("descend", "jump") if stun <= 0.0 else 0.0
	if lift > 0.0 and not free and vitals and not vitals.can_lift():
		lift = 0.0  # cạn năng lượng: chỉ còn đỡ cho rơi chậm
	jet = 2 if lift > 0.0 and not jet_broken else 0 if lift < 0.0 else 1
	var pulling := pull()
	_set_free(pulling, up, delta)
	var speed := lerpf(fly_speed_ground, fly_speed_space, smoothstep(8.0, 220.0, clearance))
	speed *= lerpf(1.0, boost_at(altitude), _sprint * float(free or vitals == null or vitals.can_lift())) * slow
	# Tới gần đảo mây thì bay chậm lại cho dễ đáp.
	speed = minf(speed, lerpf(9.0, 220.0, smoothstep(6.0, 70.0, planet.island_distance(global_position))))
	if free:
		var wish := (-_look.z * input.y + _look.x * input.x + _look.y * lift).limit_length(1.0) * speed
		velocity = velocity.lerp(wish, 1.0 - exp(-1.8 * delta))
		return

	var dir := (look_direction() * input.y + right * input.x).limit_length(1.0)
	var climb := dir.dot(up)
	var vertical := velocity.dot(up)
	var flat := velocity - up * vertical
	flat = flat.lerp((dir - up * climb) * speed, 1.0 - exp(-2.4 * delta))
	# Hành tinh nặng: rơi nhanh hơn, đai tên lửa đẩy lên chậm hơn. Hành tinh nhẹ thì ngược lại.
	var heavy := pow(planet.data.gravity, 0.6)
	var want := -lerpf(sink_low, sink_high, smoothstep(6.0, 70.0, clearance)) * pulling * heavy
	# Nhìn xuống mà đi tới thì rơi nhanh thêm; nhìn lên chỉ có tác dụng khi sức hút đã yếu.
	want += climb * speed * (1.0 if climb < 0.0 else 1.0 - pulling)
	var quick := 1.5
	if jet == 2:
		want = maxf(speed * 0.95, 9.0) * lerpf(1.0, 1.4 - 0.4 * planet.data.gravity, pulling)
		quick = 2.4
	elif jet == 0:
		want = -maxf(speed * 0.95, 12.0) * lerpf(1.0, heavy, pulling)
		quick = 2.6
	vertical = lerpf(vertical, want, 1.0 - exp(-quick * delta))
	velocity = flat + up * vertical
	if input != Vector2.ZERO and flat.length() > 1.0:
		_facing = flat.normalized()
	if input == Vector2.ZERO and lift <= 0.0 and clearance < 5.0 and not planet.shape.pads.is_empty():
		_seek_pad(up, delta)
	# Hạ sát đất và không bấm bay lên thì tự đáp.
	if _fly_time > 0.8 and clearance < 0.7 and (allow_swim or _depth(global_position) < WADE) and lift <= 0.0 and velocity.dot(up) < 1.0:
		mode = Mode.WALK


## Chuyển giữa hai kiểu nhìn: gần hành tinh có trên dưới rõ ràng, ngoài không gian xoay tự do.
func _set_free(pulling: float, up: Vector3, delta: float) -> void:
	if not free and pulling < 0.03:
		_look = Basis.looking_at(look_direction(), up)
		free = true
	elif free and pulling > 0.08:
		free = false
		var pitch := asin(clampf(-_look.z.dot(up), -1.0, 1.0))
		var flat := -_look.z * cos(pitch) - _look.y * sin(pitch)
		flat -= up * flat.dot(up)
		if flat.length() > 0.01:
			_forward = flat.normalized()
		_facing = _forward
		_pitch = clampf(pitch, -1.5, 1.5)
	if not free:
		return
	# Lại gần hành tinh thì tự xoay cho chân hướng về mặt đất.
	var f := -_look.z
	var level := smoothstep(1300.0, 500.0, altitude) * (1.0 - pow(f.dot(up), 2.0))
	if level > 0.01:
		var roll := _look.y.signed_angle_to((up - f * up.dot(f)).normalized(), f)
		_look = _look.rotated(f, roll * level * minf(1.0, 2.0 * delta)).orthonormalized()
	var ahead := f - up * f.dot(up)
	if ahead.length() > 0.05:
		_forward = ahead.normalized()


## Khối va chạm phải nằm theo hướng lên của hành tinh: quả cầu ở chân và thân người tới đầu.
func _place_shapes(up: Vector3) -> void:
	_feet.position = up * 0.42
	_torso.transform = Transform3D(Basis(Quaternion(Vector3.UP, up)) if up.y > -0.9999 else Basis(Vector3.RIGHT, PI), up * 1.16)


## Đáp xuống vật thể đứng được, như đảo mây.
func _try_land(up: Vector3) -> void:
	if _fly_time < 0.8 or Input.is_action_pressed("jump"):
		return
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().dot(up) > 0.8:
			mode = Mode.WALK
			return


## Lưới an toàn: lỡ lọt xuống dưới địa hình thì đưa lên lại.
func _rescue() -> void:
	var dir := global_position.normalized()
	var ground := planet.surface_radius(global_position)
	if global_position.length() < ground - 4.0:
		global_position = dir * (ground + 1.0)
		velocity = Vector3.ZERO
		reset_physics_interpolation()


func _orient_body(weight: float) -> void:
	var up := planet.up_at(global_position)
	_facing = (_facing - up * _facing.dot(up)).normalized()
	if not _facing.is_normalized():
		_facing = _forward
	var body_up := up
	if free:
		# Ngoài không gian: người duỗi theo hướng bay.
		var fast := velocity.limit_length(60.0) / 60.0
		body_up = (_look.y * 0.8 + fast * 1.1).normalized()
		_facing = -_look.z
	elif mode == Mode.FLY:
		# Nghiêng người theo hướng bay.
		body_up = (up + velocity.limit_length(30.0) / 30.0 * 0.9).normalized()
	var f := _facing - body_up * _facing.dot(body_up)
	if f.length() < 0.05:
		return
	var target := Basis.looking_at(f.normalized(), body_up)
	body.global_basis = body.global_basis.orthonormalized().slerp(target, weight)


func _process(delta: float) -> void:
	if planet == null:
		return
	perch.animate(delta)
	var spying := perch.used and perch.kind == "scope"
	var zooming := spying or Input.is_action_pressed("zoom") and not fishing.busy() and not fishing.resting()
	zoom = lerpf(zoom, float(zooming), 1.0 - exp(-11.0 * delta))
	# Đang ở góc nhìn sau lưng mà giữ R thì mượn tạm mắt mèo để soi cho rõ.
	var facing_me := front and not boxed and not spying
	var eyes := boxed or first_person or zooming and not facing_me
	if piloting:
		ship.frame_camera(camera, delta)
		RenderingServer.global_shader_parameter_set("see_through", 1.0)
		_finish_camera(delta)
		_torch.shine(ship.get_global_transform_interpolated() * Vector3(0, 0.9, -5.5), -ship.global_basis.z, true, delta)
		return
	var pos := get_global_transform_interpolated().origin
	var up := planet.up_at(pos)
	var fwd := (_forward - up * _forward.dot(up)).normalized()
	var look := -_look.z if free else fwd.rotated(fwd.cross(up).normalized(), _pitch)
	_cam_up = _cam_up.lerp(_look.y if free else up, 1.0 - exp((-3.0 if free else -9.0) * delta)).normalized()
	var speed := velocity.length()

	var want := camera_distance + (4.0 if riding else 0.0) + (2.5 + clampf(speed / 60.0, 0.0, 1.0) * 3.0 if mode == Mode.FLY else 0.0)
	if eyes:
		want = 0.0
	elif planet.village and planet.village.shelter > 0.0:
		want = lerpf(want, INDOORS, planet.village.shelter)  # trong nhà chật nên kéo máy quay lại gần
	elif facing_me:
		want -= camera_distance - FRONT_DISTANCE
	# Góc nhìn thứ hai: quay ngược lại, giữ nguyên độ ngẩng lên hay cúi xuống.
	var gaze := look if not facing_me else -look if free else 2.0 * up * look.dot(up) - look
	_cam_dist = lerpf(_cam_dist, want, 1.0 - exp((-12.0 if eyes else -4.0) * delta))
	# Góc nhìn thứ nhất đặt camera ngang mắt, góc thứ ba nhìn qua đầu.
	var pivot := pos + _cam_up * lerpf(1.60, 1.9, clampf(_cam_dist / 2.0, 0.0, 1.0)) - _cam_up * CatModel.SEAT * maxf(body.sit, body.perch_sit)
	if perch.laid > 0.0:
		pivot = pivot.lerp(pos + _cam_up * 0.75 + (perch.act.get("face", Vector3.ZERO) as Vector3) * (1.35 if eyes else 0.7), body.lie)
	_shoulder = lerpf(_shoulder, 1.7 if fishing.busy() and not eyes else 0.0, 1.0 - exp(-5.0 * delta))
	pivot += fwd.cross(up) * _shoulder
	body.set_seen(_cam_dist > 1.0)
	# Quét một quả cầu nhỏ từ ngực lên đầu rồi ra sau, để camera không chui vào đá hay vách.
	var chest := pos + _cam_up * 0.95
	pivot = _sweep(chest, pivot, 5 if eyes else 1)
	var cam_pos := pivot
	if _cam_dist > 0.05:
		cam_pos = _sweep(pivot, pivot - gaze * _cam_dist, 1)
	# Không cho camera chìm dưới mặt nước.
	cam_pos = cam_pos.normalized() * maxf(cam_pos.length(), planet.floor_radius(cam_pos) + 0.4)
	camera.global_transform = Transform3D(Basis.looking_at(gaze, _cam_up), cam_pos)
	RenderingServer.global_shader_parameter_set("see_through", clampf(_cam_dist - 0.8, 0.0, 1.0))
	var boost_fov := clampf(speed / 200.0, 0.0, 1.0) * 14.0 if mode == Mode.FLY else 0.0
	_wide = lerpf(_wide, VIEW_FOV + boost_fov, 1.0 - exp(-3.0 * delta))
	camera.fov = lerpf(_wide, PORTRAIT_FOV if facing_me else ZOOM_FOV, zoom)
	_finish_camera(delta)
	_torch.shine(pos + _cam_up * 1.62 + look * 0.5, look, false, delta)
	if not _dark_told and not _torch.on and mode == Mode.WALK and not fishing.busy() and planet.is_night(pos):
		_dark_told = true
		say("Trời tối rồi. Bấm V, hoặc giữ G, để bật đèn pin")

	var contact := (up - get_floor_normal()) * 0.42 if is_on_floor() and mode == Mode.WALK and not riding and not perch.used else Vector3.ZERO
	var flat_speed := (velocity - up * velocity.dot(up)).length()
	body.jet = jet
	body.animate(mode, _walk_phase, clampf(flat_speed / run_speed, 0.0, 1.0), (is_on_floor() or perch.used) and not riding, delta, contact)


## Điểm xa nhất quả cầu camera đi được từ a tới b mà không chạm vật cản.
func _sweep(a: Vector3, b: Vector3, mask: int) -> Vector3:
	if a.distance_to(b) < 0.001:
		return b
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _ball
	query.transform = Transform3D(Basis(), a)
	query.motion = b - a
	query.collision_mask = mask
	query.exclude = [get_rid()]
	return a.lerp(b, get_world_3d().direct_space_state.cast_motion(query)[0])


## Bắt đầu lướt camera từ vị trí hiện tại sang vị trí mới, dùng khi lên xuống tàu.
func blend_camera() -> void:
	_blend = 1.0
	_blend_from = camera.global_transform


func _finish_camera(delta: float) -> void:
	if _blend > 0.0:
		_blend = maxf(_blend - delta / 0.9, 0.0)
		camera.global_transform = camera.global_transform.orthonormalized().interpolate_with(_blend_from.orthonormalized(), smoothstep(0.0, 1.0, _blend))
	if shake > 0.001:
		var t := Time.get_ticks_msec() * 0.001
		var k := shake * Settings.motion()
		var tilt := Vector3(sin(t * 31.0) + sin(t * 47.0 + 1.0), sin(t * 37.0 + 2.0) + sin(t * 53.0), sin(t * 29.0 + 4.0)) * 0.011 * k
		camera.global_transform = camera.global_transform * Transform3D(Basis.from_euler(tilt), Vector3(sin(t * 41.0), sin(t * 33.0 + 1.0), 0) * 0.05 * k)
