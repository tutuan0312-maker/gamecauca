class_name SolarSystem
extends Node3D
## Scene chính: nối hành tinh, mặt trời, bầu trời, nhân vật, tàu và giao diện.
## Chỉ hành tinh gần nhất được dựng chi tiết; các hành tinh khác là bản nhìn từ xa.

const FIRST := "goc"
const EDGE := 36000.0  ## ranh giới hệ sao, tính từ mặt trời

var planet: Planet
var far_planets: Dictionary = {}  ## id -> FarPlanet
var events := EventDirector.new()
var vitals := Vitals.new()
var finale := Finale.new()
var ears := Soundscape.new()
var clips := Clips.new()
var chronicle := Chronicle.new()
var wheel := RingWheel.new()
var flasks := RingWheel.new()  ## vòng chọn ba bình thuốc, phím ~
var shots := PhotoCam.new()
var touch := Touch.new()
var nest := SpiderNest.new()  ## ổ nhện ở hành tinh Bùn
var ride := Ride.new()  ## cưỡi sâu cát, trượt tuyết
var errands := Errands.new()  ## việc dân làng nhờ
var talk := TalkBox.new()  ## hộp thoại với dân làng và dòng việc đang nhận
var calm_beasts := false  ## thú dữ không tấn công (bảng admin)

var _thread: Thread
var _incoming: Planet
var _incoming_id := ""
var _quitting := false
var _jumping := false

@onready var orbit: OrbitManager = $OrbitManager
@onready var sky: SkyController = $Sky
@onready var player: Player = $Player
@onready var ship: Ship = $Ship
@onready var hud: Hud = $HUD
@onready var fishing_hud: FishingHud = $FishingHUD
@onready var ship_hud: ShipHud = $ShipHUD


func _ready() -> void:
	get_tree().auto_accept_quit = false
	RenderingServer.global_shader_parameter_set("cloud_noise", CloudShell.noise_texture())
	_place_far()
	Progress.changed.connect(_place_far)
	planet = Planet.create(FIRST)
	add_child(planet)
	Progress.at_home = true
	orbit.setup(planet.spawn_dir)
	ship.setup(self)
	player.ship = ship
	player.game = self
	player.spawn(planet)
	vitals.name = "Vitals"
	add_child(vitals)
	vitals.setup(self)
	hud.setup(self)
	fishing_hud.setup(player)
	ship_hud.setup(self)
	events.name = "Events"
	add_child(events)
	events.setup(self)
	finale.name = "Finale"
	add_child(finale)
	finale.setup(self)
	calm_beasts = Progress.testing  # bài kiểm tra nào cần thú dữ thì tự bật
	planet.wake(self)
	_refresh()
	add_child(ears)
	ears.setup(self)
	add_child(clips)
	clips.setup(self)
	add_child(chronicle)
	chronicle.setup(self)
	add_child(touch)
	touch.setup(self)
	add_child(nest)
	nest.setup(self)
	add_child(ride)
	ride.setup(self)
	add_child(errands)
	errands.setup(self)
	add_child(talk)
	talk.setup(self)
	add_child(shots)
	shots.setup(self)
	add_child(wheel)
	wheel.setup(self)
	add_child(flasks)
	flasks.setup(self, true)
	teach()
	_tell_moved()
	if Film.on and not Progress.intro:
		_open_film()


## Hướng dẫn từng bước, chỉ hiện khi thế giới này chưa học lần nào.
func teach() -> void:
	if Progress.taught or has_node("Lesson"):
		return
	var lesson := Lesson.new()
	lesson.name = "Lesson"
	add_child(lesson)
	lesson.setup(self)
	hud.hide_help()  # khỏi chồng lên nhau


## File lưu trước bản 1.1 có nhiều đồ hơn chín ô: báo cho người chơi biết phần dư ở đâu.
func _tell_moved() -> void:
	if Progress.moved == 0:
		return
	var n := Progress.moved
	Progress.moved = 0
	Progress.save_game()
	await get_tree().create_timer(2.0, false).timeout
	events.fx.say("TÚI GIỜ CÓ CHÍN Ô", "%d món dư đã nằm trong rương cạnh cửa hàng ở Verdant, không mất món nào" % n, 9.0)


## Lượt chơi mới: phim mở đầu, rồi chú mèo tỉnh dậy ở chỗ xuất phát.
func _open_film() -> void:
	Progress.intro = true
	Progress.save_game()
	await show_film(Intro.new())
	if is_inside_tree() and planet.planet_id == FIRST:
		clips.wake()


## Chiếu một phim có sân khấu riêng, chờ tới khi xong. Trả về chính phim đó.
func show_film(film: Film) -> Film:
	if "sky" in film:
		film.set("sky", far_planets.values())
	await Film.show_on(self, film).over
	return film


## Bản nhìn từ xa của mọi hành tinh. Hành tinh thứ Tám hiện ra giữa lượt chơi thì được thêm vào lúc đó.
func _place_far() -> void:
	for p in PlanetData.open():
		if not far_planets.has(p.id):
			var far := FarPlanet.new()
			far.setup(p)
			add_child(far)
			far_planets[p.id] = far


func _process(_delta: float) -> void:
	_stream()
	_refresh()


func _refresh() -> void:
	planet.sun_dir = orbit.sun_dir
	sky.refresh(planet, orbit)
	for id: String in far_planets:
		var far: FarPlanet = far_planets[id]
		far.visible = id != planet.planet_id or planet.is_filling()
		far.position = orbit.world_of(id)
		far.set_light(orbit.sun_position, sky.air * sky.day)


## Hành tinh gần một điểm nhất: [id, khoảng cách tới mặt đất].
func nearest(pos: Vector3) -> Array:
	var best := ["", INF]
	for p in PlanetData.open():
		var d: float = pos.distance_to(orbit.world_of(p.id)) - p.radius
		if d < best[1]:
			best = [p.id, d]
	return best


## Nhiệt độ (độ C) tại một điểm: theo hành tinh, ngày đêm, độ cao;
## ngoài không gian thì theo khoảng cách tới mặt trời.
func temperature_at(pos: Vector3) -> float:
	var high := pos.length() - planet.radius
	var sunny := smoothstep(-0.35, 0.85, pos.normalized().dot(planet.sun_dir))
	var ground: float = lerpf(planet.data.temp[0], planet.data.temp[1], sunny) - clampf(high, 0.0, 135.0) * 0.12
	var to_sun := pos.distance_to(orbit.sun_position) - orbit.sun.size
	var vacuum := -150.0 + 620.0 * exp(-maxf(to_sun, 0.0) / 2600.0)
	if planet.village:
		ground = lerpf(ground, Village.COSY, planet.village.warm_at(pos, ground))
	return lerpf(ground, vacuum, smoothstep(90.0, 420.0, high))


## Đang ở trong làng hoặc trong một căn nhà: thú dữ và bão không tới.
func safe_place() -> bool:
	return planet.village != null and (planet.village.inside(player.global_position) or planet.village.shelter > 0.5)


## Chỗ đang theo dõi trên bản đồ lớn nếu nó ở hành tinh này: {name, dir}.
func goal_here() -> Dictionary:
	if Progress.goal.get("planet", "") != planet.planet_id or not Progress.goal.has("at"):
		return {}
	return {name = Progress.goal.name, dir = BigMap._dir_of(Progress.goal.at)}


## Trọng lực (g) tại một điểm: mạnh nhất ở mặt đất, yếu dần khi lên cao, bằng 0 ngoài không gian.
func gravity_at(pos: Vector3) -> float:
	return planet.data.gravity * Player.fade(pos.length() - planet.radius)


## Giữ người chơi và tàu trong hệ sao: không ra ngoài ranh giới, không lao vào mặt trời
## hay hành tinh chưa dựng xong. Trả về vận tốc đã chỉnh.
func contain(pos: Vector3, velocity: Vector3, delta: float, gap: float) -> Vector3:
	if pos.length() < planet.radius + 700.0:
		return velocity
	var next := pos + velocity * delta
	var blocks := [[orbit.sun_position, orbit.sun.size * 2.2]]
	for p in PlanetData.open():
		if p.id != planet.planet_id:
			blocks.append([orbit.world_of(p.id), p.radius + gap])
	for b: Array in blocks:
		var off: Vector3 = next - b[0]
		if off.length() < b[1]:
			var n := off.normalized()
			velocity += n * (maxf(-velocity.dot(n), 0.0) + (b[1] - off.length()))
	if pos.distance_to(orbit.sun_position) < orbit.sun.size * 2.6:
		player.say("Nóng quá, không lại gần mặt trời thêm được")
	var out := next - orbit.sun_position
	if out.length() > EDGE:
		var n := out.normalized()
		velocity -= n * (maxf(velocity.dot(n), 0.0) + minf((out.length() - EDGE) * 0.5, 200.0))
	return velocity


## 0 ở trong hệ sao, tăng tới 1 khi chạm ranh giới.
func edge_near(pos: Vector3) -> float:
	return smoothstep(EDGE - 1800.0, EDGE, pos.distance_to(orbit.sun_position))


## Đang đứng trước quầy và rảnh tay để mua bán: cửa hàng ở Verdant hoặc quầy nhỏ trong làng.
func shop_open() -> bool:
	return stall_open() or planet.shop != null and _idle() and planet.shop.in_reach(player.global_position) and not stash_open()


## Đang đứng trước quầy nhỏ của một ngôi làng.
func stall_open() -> bool:
	return planet.village != null and _idle() and not talk.on and planet.village.at_stall(player.global_position)


## Đang đứng sát rương đồ cạnh cửa hàng.
func stash_open() -> bool:
	return planet.shop != null and _idle() and planet.shop.stash.in_reach(player.global_position)


## Đang đứng trước tủ đồ trên đảo mây. Tàu đang chờ thì phím F dành cho tàu.
func closet_open() -> bool:
	var island := planet.nearest_island(player.global_position)
	return island != null and _idle() and ship.state == Ship.State.STOWED and island.by_closet(player.global_position)


## Phím Q: đánh dấu chỗ đang đứng lên bản đồ lớn.
func mark_here() -> void:
	var map: BigMap = $PauseMenu.map
	var here := player.global_position.normalized()
	var pins: Array = Progress.pins.get(planet.planet_id, [])
	for i in pins.size():
		if BigMap._dir_of(pins[i]).distance_to(here) * planet.radius < 4.0:
			player.say("Chỗ này đã có dấu %d rồi" % (i + 1))
			return
	if map.add_pin(here):
		player.say("Đã đặt dấu %d ở đây. Bấm M để xem bản đồ" % Progress.pins[planet.planet_id].size())
	else:
		player.say("Hành tinh này đã đủ %d dấu. Bấm M để xoá bớt" % BigMap.PINS)


func _idle() -> bool:
	return not vitals.dead and not vitals.safe() and not player.fishing.busy() and player.mode == Player.Mode.WALK and player.stun <= 0.0


## Đang chơi một khu khó hay kịch bản có luật riêng: không gọi tàu, không lên tàu được.
func trial() -> bool:
	return planet.zone.showing() or planet.secret.locked()


func is_loading() -> bool:
	return _thread != null


func has_ready(id: String) -> bool:
	return planet.planet_id == id or (_incoming != null and _incoming_id == id)


## Dựng sẵn một hành tinh trong luồng phụ, game vẫn chạy mượt.
func prepare(id: String) -> void:
	if _thread or _quitting or has_ready(id):
		return
	if _incoming:
		_incoming.free()
		_incoming = null
	_incoming_id = id
	_thread = Thread.new()
	_thread.start(Planet.create.bind(id, true), Thread.PRIORITY_LOW)


func _stream() -> void:
	if _thread and not _thread.is_alive():
		_incoming = _thread.wait_to_finish()
		_thread = null
	if planet.is_filling():
		planet.fill(5)
	if _jumping:
		return
	# Bay bằng tàu hay bằng đai tên lửa đều chuyển hành tinh như nhau.
	var pos := player.global_position
	if pos.length() < 600.0:
		return
	var wanted: String = ship.target if ship.state == Ship.State.TRIP else nearest(pos)[0]
	if wanted == planet.planet_id:
		return
	prepare(wanted)
	if _incoming == null or _incoming_id != wanted:
		return
	if pos.distance_to(orbit.world_of(wanted)) < pos.length() and pos.length() > 1000.0:
		enter(_incoming)
		_incoming = null
		_incoming_id = ""


## Đưa người chơi tới chỗ xuất phát của một hành tinh ngay (hồi sinh, bảng admin). Dựng ở luồng phụ nên phải chờ.
func jump_to(id: String) -> void:
	if _jumping or _quitting:
		return
	_jumping = true
	ship.stow()
	while planet.planet_id != id:
		if _quitting:
			return
		if _incoming and _incoming_id == id:
			enter(_incoming)
			_incoming = null
			_incoming_id = ""
			while not planet.fill(40):
				await get_tree().process_frame
			break
		prepare(id)
		await get_tree().process_frame
	player.carried = false
	player.piloting = false
	player.spawn(planet)
	_jumping = false


## Chuyển gốc toạ độ sang hành tinh mới.
func enter(next: Planet) -> void:
	var shift := orbit.world_of(next.planet_id)
	if ship.state == Ship.State.HOVER:
		ship.stow()  # tàu chờ ở hành tinh cũ thì tự về nhẫn
	var old := planet
	remove_child(old)
	old.queue_free()
	planet = next
	add_child(planet)
	Progress.at_home = planet.planet_id == FIRST
	planet.wake(self)
	player.no_fly = false
	player.boxed = false
	player.planet = planet
	player.global_position -= shift
	ship.global_position -= shift
	player.camera.global_position -= shift
	player.reset_physics_interpolation()
	ship.reset_physics_interpolation()
	orbit.change_home(planet.planet_id, planet.spawn_dir)
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


## Thoát game. Nếu đang dựng hành tinh thì để game chạy thêm vài khung hình cho luồng phụ
## xong việc: luồng đó cần luồng chính, chờ cứng bằng wait_to_finish() sẽ treo.
func quit_game(code := 0) -> void:
	_quitting = true
	vitals.settle()
	while _thread and _thread.is_alive():
		await get_tree().process_frame
	get_tree().quit(code)


## Dựng lại cả thế giới từ file lưu (bảng admin vừa đặt lại tiến độ).
func restart() -> void:
	_quitting = true
	while _thread and _thread.is_alive():
		await get_tree().process_frame
	get_tree().paused = false
	get_tree().reload_current_scene()


## Về màn hình chính để đổi thế giới. Cũng phải chờ luồng dựng hành tinh như khi thoát.
func back_to_title() -> void:
	_quitting = true
	vitals.settle()
	while _thread and _thread.is_alive():
		await get_tree().process_frame
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/Title.tscn")


func _exit_tree() -> void:
	if _thread and not _thread.is_alive():
		_incoming = _thread.wait_to_finish()
		_thread = null
	if _incoming:
		_incoming.free()
		_incoming = null
