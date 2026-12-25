class_name Villager
extends Node3D
## Một người dân làng: ban ngày đi lại giữa vài chỗ quen, trời tối thì về đứng gần đèn, có người lại gần thì quay ra nhìn.
## Đi trên mặt phẳng của làng (nền đã san bằng) nên không cần dò đất.

const SEEN := 130.0    ## xa hơn thì không vẽ
const ALIVE := 60.0    ## xa hơn thì đứng yên
const NOTICE := 5.5    ## người chơi lại gần thế này thì dừng lại nhìn
const PACE := 1.15

var id := ""
var who := {}
var village: Village
var base := Basis()        ## khung toạ độ của làng hoặc của điểm nhỏ
var level := 0.0           ## độ cao nền
var at := Vector2.ZERO     ## chỗ đứng trong khung ấy
var talking := false       ## đang nói chuyện với người chơi

var _parts := {}
var _heading := 0.0        ## hướng mặt trong mặt phẳng làng, radian: 0 là nhìn về cổng
var _goal := Vector2.ZERO
var _route: Array[Vector2] = []  ## các nút còn phải đi qua, chỉ dùng ở làng dựng trên sàn
var _think := 0.0
var _rail := false         ## đi theo các nút của sàn, không đi thẳng
var _speed := 0.0
var _phase := 0.0
var _heed := 0.0           ## >0: đang ngoái nhìn chỗ vừa có tiếng động
var _heed_at := Vector2.ZERO
var _nod := 0.0            ## đang gật gù khi nói
var _rng := RandomNumberGenerator.new()
var _mark := Label3D.new()
var _name := Label3D.new()


func setup(p_village: Village, p_id: String) -> void:
	village = p_village
	id = p_id
	name = id
	who = VillageData.FOLK[id]
	_rng.seed = hash(id)
	_think = _rng.randf_range(1.0, 5.0)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_parts = FolkForms.create(id, self)
	scale = Vector3.ONE * float(who.size)
	base = VillagePlan.frame(village.planet, who.get("spot", -1))
	level = village.planet.shape.village_level if not who.has("spot") else village.planet.shape.spots[who.spot].level
	if who.get("keeper", false):
		who = who.duplicate()
		who.day = [village.counter_at]
	at = who.day[0]
	_goal = at
	_rail = village.info.has("nodes") and not who.has("spot")
	_heading = _rng.randf() * TAU
	var tall: float = FolkForms.BUILD[who.form].tall + 0.22
	for l: Array in [[_mark, 130, tall + 0.32], [_name, 44, tall]]:
		var label: Label3D = l[0]
		label.font_size = l[1]
		label.pixel_size = 0.004
		label.outline_size = 16
		label.outline_modulate = Color(0.05, 0.07, 0.14, 0.9)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position.y = l[2]
		label.visible = false
		add_child(label)
	_name.text = who.name
	_stand()


## Có tiếng động ở `from`: ngẩng lên nhìn một lát.
func hear(from: Vector3) -> void:
	_heed = 2.6 + _rng.randf()
	_heed_at = VillagePlan.into(village.planet, base, from.normalized())


## Chỗ đang đứng, cao ngang ngực.
func chest() -> Vector3:
	return global_position + global_position.normalized() * 0.8 * who.size


func _process(delta: float) -> void:
	if village.game == null:
		return
	var p := village.game.player
	var far := global_position.distance_to(p.camera.global_position)
	visible = far < SEEN
	if not visible:
		return
	var gap := global_position.distance_to(p.global_position)
	_signs(gap)
	if far > ALIVE:
		return
	_heed -= delta
	if _heed > 0.0:
		_speed = move_toward(_speed, 0.0, delta * 5.0)
		_face(_heed_at - at, delta * 5.0)
	elif gap < NOTICE and not p.piloting:
		_speed = move_toward(_speed, 0.0, delta * 5.0)
		var off := VillagePlan.into(village.planet, base, p.global_position.normalized()) - at
		_face(off, delta * 4.0)
		if off.length() < 0.75 and not who.get("keeper", false) and not _rail:
			at -= off.normalized() * delta * 1.6  # nhường đường, khỏi đứng lồng vào nhau
	else:
		_wander(delta)
	_stand()
	_pose(delta, gap)


func _wander(delta: float) -> void:
	_think -= delta
	if global_position.normalized().dot(village.planet.sun_dir) < -0.02 and not who.get("keeper", false):
		_head_for(who.night)
	elif _think <= 0.0:
		_think = _rng.randf_range(9.0, 22.0)
		_head_for(who.day[_rng.randi() % who.day.size()] + Vector2(_rng.randf_range(-0.8, 0.8), _rng.randf_range(-0.8, 0.8)) * float(who.day.size() > 2 and not _rail))
	if not _route.is_empty() and at.distance_to(_route[0]) < 0.3:
		_route.remove_at(0)
	var to := (_goal if _route.is_empty() else _route[0]) - at
	if to.length() < 0.25:
		_speed = move_toward(_speed, 0.0, delta * 4.0)
		if who.get("keeper", false):
			_heading = lerp_angle(_heading, village.counter_heading, minf(delta * 3.0, 1.0))
		return
	var way := to.normalized() if _rail else village.steer(at, to.normalized(), who.has("spot"))
	_face(way, delta * 3.5)
	_speed = move_toward(_speed, PACE * (1.3 if who.size < 1.0 else 1.0), delta * 2.0)
	at += Vector2(sin(_heading), -cos(_heading)) * _speed * delta * clampf(way.dot(Vector2(sin(_heading), -cos(_heading))), 0.0, 1.0)


func _head_for(goal: Vector2) -> void:
	if goal == _goal:
		return
	_goal = goal
	if _rail:
		_route = village.route(at, goal)


func _face(way: Vector2, amount: float) -> void:
	if way.length() > 0.05:
		_heading = lerp_angle(_heading, atan2(way.x, -way.y), minf(amount, 1.0))


func _stand() -> void:
	transform = Village.stand(village.planet, base, at, _heading, level).scaled_local(Vector3.ONE * float(who.size))


func _pose(delta: float, gap: float) -> void:
	var build: Dictionary = FolkForms.BUILD[who.form]
	var bird: bool = build.waddle > 0.0
	_phase += _speed * delta * float(build.pace)
	_nod = move_toward(_nod, float(talking), delta * 3.0)
	var t := Time.get_ticks_msec() * 0.001 + _rng.seed % 100
	var go := clampf(_speed / PACE, 0.0, 1.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		_parts["leg%d" % i].rotation.x = sin(_phase + PI * i) * 0.55 * go
		var arm: Node3D = _parts["wing%d" % i]
		arm.rotation.x = sin(_phase + PI * (1 - i)) * 0.45 * go + (0.35 + 0.25 * sin(t * 5.0 + i)) * _nod * float(i == 0)
		arm.rotation.z = s * (0.16 + 0.05 * sin(t * 1.6) + (0.35 if bird else 0.0) * go)
	_parts.body.scale = Vector3(1.0, 1.0 + 0.012 * sin(t * 1.9), 1.0)
	_parts.body.position.y = build.hip + absf(sin(_phase)) * 0.035 * go
	var look := 0.0
	if gap < NOTICE + 3.0:
		# Đầu hơi ngước lên hay cúi xuống theo người đang nói chuyện.
		look = clampf((1.5 - 0.8 * build.tall * float(who.size)) * 0.5, -0.25, 0.35)
	_parts.head.rotation = Vector3(lerpf(_parts.head.rotation.x, look + 0.10 * sin(t * 6.0) * _nod, minf(delta * 5.0, 1.0)), sin(t * 0.45) * 0.30 * float(gap > NOTICE), sin(t * 0.8) * 0.05)
	if bird:
		rotate_object_local(Vector3.BACK, sin(_phase) * float(build.waddle) * go)


## Dấu trên đầu: "!" vàng là có việc cần nhờ, "?" xanh là việc đã xong, tới nhận quà.
func _signs(gap: float) -> void:
	var sign := village.game.errands.sign_of(id) if gap < 70.0 else ""
	_mark.visible = sign != "" and not talking
	if _mark.visible:
		_mark.text = sign
		_mark.modulate = UiKit.GOLD if sign == "!" else Color("7dffcf")
		_mark.position.y = _name.position.y + 0.34 + 0.05 * sin(Time.get_ticks_msec() * 0.004)
	_name.visible = gap < 9.0
	_name.modulate.a = clampf((9.0 - gap) * 0.5, 0.0, 1.0)
