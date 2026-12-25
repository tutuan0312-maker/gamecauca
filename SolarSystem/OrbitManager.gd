class_name OrbitManager
extends Node3D
## Vị trí mặt trời và 7 hành tinh.
## Hành tinh người chơi đang ở luôn nằm yên tại gốc toạ độ để vật lý ổn định;
## mặt trời, sao và các hành tinh khác được đặt quanh nó.
## Ngày đêm: xoay cả bầu trời, nhìn từ mặt đất giống hệt hành tinh tự quay.

@export var fast_day := 24.0           ## giữ phím T thì một ngày đêm trôi qua trong bấy nhiêu giây
@export var fast_multiplier := 25.0    ## và các hành tinh chạy trên quỹ đạo nhanh gấp mấy lần
@export var start_angle_deg := -48.0   ## âm = buổi sáng, 0 = giữa trưa tại chỗ xuất phát

var sun_dir := Vector3.UP
var sun_position := Vector3.UP
var home: Dictionary = PlanetData.find("goc")
var time := 0.0
var rush := false  ## đang ngủ: thời gian chạy nhanh như khi giữ T

var _axis := Vector3.RIGHT
var _noon := Vector3.UP
var _angle := 0.0
var _base := Basis.IDENTITY  ## xoay hệ sao khi góc ngày = 0
var _spin := Basis.IDENTITY

@onready var sun: Sun = $Sun
@onready var stars: Node3D = $Stars


func setup(spawn_dir: Vector3) -> void:
	_noon = spawn_dir
	_axis = spawn_dir.cross(Vector3.UP if absf(spawn_dir.y) < 0.9 else Vector3.RIGHT).normalized()
	set_angle_deg(start_angle_deg)


## 0 = giữa trưa tại chỗ xuất phát, 180 = nửa đêm.
func set_angle_deg(deg: float) -> void:
	_angle = deg_to_rad(deg)
	_base = Basis(_turn(-system_position(home.id).normalized(), _noon))
	_apply()


## Đặt giờ cho một chỗ bất kỳ trên hành tinh (0 = giữa trưa tại đó).
func set_local_time(dir: Vector3, deg: float) -> void:
	_noon = dir
	_axis = dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
	set_angle_deg(deg)


## Đổi hành tinh trung tâm. Hướng nhìn ra bầu trời không bị giật.
func change_home(id: String, spawn_dir: Vector3) -> void:
	home = PlanetData.find(id)
	var now := _spin * -system_position(id).normalized()
	_noon = spawn_dir
	_axis = _noon.cross(now)
	_axis = _axis.normalized() if _axis.length() > 0.01 else _noon.cross(Vector3(0.3, 0.9, 0.2)).normalized()
	_angle = _noon.angle_to(now)
	_base = Basis(_axis, -_angle) * _spin
	_apply()


func system_position(id: String) -> Vector3:
	return PlanetData.orbit_position(PlanetData.find(id), time)


## Toạ độ trong game của tâm một hành tinh.
func world_of(id: String) -> Vector3:
	return _spin * (system_position(id) - system_position(home.id))


func to_system(world: Vector3) -> Vector3:
	return _spin.inverse() * world + system_position(home.id)


func to_world(at: Vector3) -> Vector3:
	return _spin * (at - system_position(home.id))


func _process(delta: float) -> void:
	var fast := Input.is_action_pressed("fast_time") or rush
	time += delta * (fast_multiplier if fast else 1.0)
	var day: float = fast_day if fast else home.day * 60.0  # mỗi hành tinh một nhịp ngày đêm riêng
	var cam := get_viewport().get_camera_3d()
	# Ra xa thì bầu trời đứng yên, để hành tinh đích không trôi khỏi mũi tàu.
	var away := cam.global_position.length() if cam else 0.0
	_angle = wrapf(_angle + delta * TAU / day * (1.0 - smoothstep(550.0, 1200.0, away)), -PI, PI)
	_apply()


func _apply() -> void:
	_spin = Basis(_axis, _angle) * _base
	sun_position = _spin * -system_position(home.id)
	var cam := get_viewport().get_camera_3d()
	var eye := Vector3.ZERO
	if cam:
		stars.global_position = cam.global_position
		eye = cam.global_position * smoothstep(700.0, 2500.0, cam.global_position.length())
	sun_dir = (sun_position - eye).normalized()
	sun.place(sun_position, sun_dir)
	stars.basis = _spin
	RenderingServer.global_shader_parameter_set("sun_dir", sun_dir)


static func _turn(a: Vector3, b: Vector3) -> Quaternion:
	return Quaternion(a, b) if a.dot(b) > -0.9999 else Quaternion(a.cross(Vector3(0.3, 0.9, 0.2)).normalized(), PI)
