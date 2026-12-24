class_name Clips
extends FilmFrame
## Các đoạn phim quay ngay trong game: câu được cá và lúc mở mắt ở Verdant.
## Máy quay của người chơi vẫn chạy, đoạn phim chỉ đặt lại chỗ đứng của nó sau cùng.

const NEW := 5.2         ## loài mới
const AGAIN := 1.15      ## loài đã có
const LEGEND := 9.0      ## cá mức 4
const WAKE := 4.7        ## mở mắt sau phim mở đầu
const LIDS := [[0.6, 1.0], [1.2, 0.62], [1.5, 1.0], [2.1, 0.35], [2.35, 0.85], [3.1, 0.0]]  ## [giây, độ khép mí mắt]
## Mỗi con mức 4 một cách xuất hiện riêng.
const STYLES := {
	"ca_sau": {way = "lunge", color = "a8c060", cry = "croc_warn", then = "chomp"},
	"ca_cuc_quang": {way = "ribbon", color = "6ff0c8", cry = "whale", then = "shine"},
	"ca_kiem": {way = "strike", color = "8fd0ff", cry = "leap", then = "bolt"},
	"luon_rong": {way = "coil", color = "ff8a3a", cry = "dragon", then = "fire_fly"},
	"phoi": {way = "float", color = "b48aff", cry = "gasp", then = "core_note"},
	"ca_cuoi": {way = "orbit", color = "d8c8ff", cry = "eighth", then = "whale"},
}

var on := false            ## đang chiếu
var kind := ""             ## "again", "new", "legend", "wake"
var t := 0.0

var _game: SolarSystem
var _fish: Dictionary = {}
var _from := Vector3.ZERO      ## chỗ cá lên khỏi mặt nước
var _aim := Vector3.FORWARD
var _hid: Array[CanvasLayer] = []
var _done := {}                ## việc đã làm trong đoạn đang chiếu
var _trail := CPUParticles3D.new()
var _lamp := OmniLight3D.new()
var _was := false              ## đang ở góc nhìn thứ nhất trước khi chiếu
var _was_front := false
var _held := 1.0               ## cỡ con cá khi nằm trên tay mèo


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 5
	title_drop = 215.0  # đừng che mặt mèo và con cá
	bars = 0.0
	process_priority = 100
	game.player.fishing.caught.connect(_on_caught)
	var puff := LowPoly.new(5)
	puff.glow = 0.9
	puff.blob(Vector3.ZERO, Vector3.ONE * 0.16, "ffffff", 0.2, 6, 4)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	_trail.mesh = puff.mesh(mat)
	_trail.amount = 110
	_trail.lifetime = 1.5
	_trail.local_coords = false
	_trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_trail.emission_sphere_radius = 0.7
	_trail.gravity = Vector3.ZERO
	_trail.initial_velocity_max = 0.8
	_trail.spread = 180.0
	_trail.scale_amount_min = 0.4
	var fade := Curve.new()
	fade.add_point(Vector2(0, 1))
	fade.add_point(Vector2(1, 0))
	_trail.scale_amount_curve = fade
	_trail.emitting = false
	_trail.top_level = true
	_lamp.top_level = true
	_lamp.omni_range = 16.0
	_lamp.visible = false
	game.add_child.call_deferred(_trail)
	game.add_child.call_deferred(_lamp)


func _on_caught(fish: Dictionary, _size: float, result: Dictionary) -> void:
	if not Film.on:
		return
	_fish = fish
	var f := _game.player.fishing
	_from = f._bobber.global_position
	_aim = f._aim
	start("legend" if STYLES.has(fish.id) and result.is_new else "new" if result.is_new else "again")


func start(what: String) -> void:
	kind = what
	on = true
	t = 0.0
	_done = {}
	_was = _game.player.first_person
	_game.player.first_person = false
	_was_front = _game.player.front
	_game.player.front = false
	_game.player.body.set_seen(true)
	if kind == "again":
		return
	bars = 1.0
	hint = "Space: bỏ qua"
	for layer_at: CanvasLayer in [_game.hud, _game.fishing_hud, _game.ship_hud]:
		if layer_at.visible:
			layer_at.visible = false
			_hid.append(layer_at)
	if kind == "legend":
		_held = _game.player.fishing._trophy.scale.x
		_empty_pool(true)
		var style: Dictionary = STYLES[_fish.id]
		_trail.color = Color(style.color).srgb_to_linear()
		_lamp.light_color = Color(style.color)
		Sound.music("danger" if style.way in ["lunge", "strike", "coil"] else "wonder", 0.8)
		Sound.film = true
		Sound.play("riser")
		say("Mặt nước rung lên…" if _fish.planet in ["goc", "nuoc", "bang", "cat", "cuoi"] else "Có gì đó rất lớn đang trồi lên…", 2.0)


func stop() -> void:
	if not on:
		return
	on = false
	bars = 0.0
	hint = ""
	veil = 0.0
	lids = 0.0
	say("", 0.0)
	_title_left = 0.0
	for one in _hid:
		one.visible = true
	_hid.clear()
	_trail.emitting = false
	_lamp.visible = false
	if kind == "legend":
		Sound.film = false
		_empty_pool(false)
	var p := _game.player
	p.first_person = _was
	p.front = _was_front
	p.blend_camera()
	if kind == "wake":
		p.body.set_seen(true)
		p.stun = 0.0
	else:
		p.fishing._clock = 0.7  # thẻ cá hiện đủ lâu sau khi hết phim


## Mở mắt ra ở Verdant sau phim mở đầu: nhìn bằng mắt chú mèo, khung hình sáng dần, ngồi dậy là chơi luôn.
func wake() -> void:
	start("wake")
	_game.player.stun = WAKE
	bars = 0.0
	lids = 1.0
	veil_color = Color.BLACK
	veil = 1.0


func _input(event: InputEvent) -> void:
	if not on or kind == "again" or event is not InputEventKey or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("jump") or event.is_action_pressed("interact") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if t > 0.35:
			stop()


## Làm một việc đúng một lần khi tới giờ.
func _once(when: float, id: String, what: Callable) -> void:
	if t >= when and not _done.has(id):
		_done[id] = true
		what.call()


func _process(delta: float) -> void:
	super(delta)
	if not on:
		return
	t += delta
	var p := _game.player
	if kind == "wake":
		_wake(p)
	elif p.fishing.state != Fishing.State.SHOW or p.fishing._trophy == null or p.piloting or _game.vitals.dead:
		stop()
	elif kind == "again":
		_front(p, smoothstep(0.0, 0.5, t), 3.3)
		if t > AGAIN:
			stop()
	elif kind == "new":
		_new(p)
	else:
		_legend(p)


func _show(from: Vector3, to: Vector3, fov: float) -> void:
	var p := _game.player
	from = from.normalized() * maxf(from.length(), _game.planet.floor_radius(from) + 0.45)
	var cam := p.camera
	cam.global_transform = Transform3D(Basis.looking_at(to - from, p.up_direction), from)
	cam.fov = fov


## Máy quay đứng trước mặt chú mèo đang khoe cá. blend < 1: đang lướt từ chỗ cũ tới.
func _front(p: Player, blend: float, far: float, sway := 0.0, high := 0.0) -> void:
	var up := p.up_direction
	var at := p.get_global_transform_interpolated().origin
	var ahead := (_aim - up * _aim.dot(up)).normalized()
	var side := ahead.cross(up)
	var old := p.camera.global_transform
	var chest := at + up * 1.3
	var from := p._sweep(chest, at + ahead * far + side * (0.9 + sway) + up * 1.35, 1)
	_show(from, at + up * (1.85 + high), 50.0)
	if blend < 1.0:
		p.camera.global_transform = old.interpolate_with(p.camera.global_transform, blend)


## Cá vọt khỏi mặt nước, bay một vòng cung vào tay mèo, rồi chụp ảnh.
func _new(p: Player) -> void:
	var fish := p.fishing._trophy
	var up := p.up_direction
	var hand := fish.global_position
	if t < 1.9:
		var k := t / 1.9
		k = lerpf(k, smoothstep(0.0, 1.0, k), 0.35) + 0.10 * sin(k * TAU)  # chậm lại ở trên cao
		_put(fish, _arc(hand, up, k), _arc(hand, up, k + 0.03), k * TAU)
		var mid := (_from + hand) * 0.5
		var side := (hand - _from).cross(up).normalized()
		_show(mid + side * 7.5 + up * 1.6 + (hand - _from) * 0.15, mid.lerp(fish.global_position, 0.75) + up * 0.4, 52.0)
		_once(0.05, "nhảy", func() -> void: Sound.play("leap"))
		return
	# Chiếc găng cao hơn con cá nên lùi ra và ngước lên một chút.
	var tall := float(_fish.id == FishCatalog.GLOVE.id)
	_front(p, 1.0, lerpf(3.7, 2.9, smoothstep(1.9, NEW, t)) + tall * 0.9, lerpf(-0.8, 0.5, smoothstep(1.9, NEW, t)), tall * 0.35)
	_once(1.9, "bắt", func() -> void: Sound.play("cat_happy"))
	_once(2.7, "chụp", func() -> void:
		flash(0.5)
		Sound.play("shutter")
		title(_fish.name, "..." if _fish.id == FishCatalog.GLOVE.id else "Loài mới cho sổ tay", 2.2))
	if t > NEW:
		stop()


func _arc(hand: Vector3, up: Vector3, k: float) -> Vector3:
	return _from.lerp(hand, clampf(k, 0.0, 1.0)) + up * sin(clampf(k, 0.0, 1.0) * PI) * 3.6


func _put(fish: Node3D, at: Vector3, next: Vector3, roll := 0.0) -> void:
	var way := next - at
	if way.length() < 0.001:
		way = _game.player.up_direction
	var top := _game.player.up_direction
	if absf(way.normalized().dot(top)) > 0.98:
		top = _aim
	fish.global_transform = Transform3D((Basis.looking_at(way.normalized(), top) * Basis(Vector3.FORWARD, roll)).scaled_local(fish.scale), at)


## Cá mức 4: mặt nước sáng lên, con cá trồi lên theo kiểu riêng, tên hiện to, rồi chú mèo khoe cá.
func _legend(p: Player) -> void:
	var style: Dictionary = STYLES[_fish.id]
	var fish := p.fishing._trophy
	var up := _from.normalized()
	var toward := (p.global_position - _from)
	toward = (toward - up * toward.dot(up)).normalized()
	var side := toward.cross(up)
	var rise := t - 1.7
	p.shake = maxf(p.shake, 0.9 * smoothstep(0.2, 1.6, t) * smoothstep(3.0, 1.8, t))
	_lamp.visible = t < 6.0
	_lamp.global_position = _from + up * 1.0 if rise < 0.0 else fish.global_position + up * 0.6
	_lamp.light_energy = 7.0 * smoothstep(0.0, 1.6, t)
	_trail.emitting = t < 5.6
	_trail.global_position = _from if rise < 0.0 else fish.global_position
	if t < 5.6:
		fish.visible = rise > 0.0
		if rise > 0.0:
			var k := rise / 3.9
			_put(fish, _way(style.way, k, up, toward, side), _way(style.way, k + 0.02, up, toward, side), k * TAU if style.way == "strike" else 0.0)
			if style.way == "float":
				fish.scale = fish.scale.normalized() * sqrt(3.0) * (_size() * (1.0 + 0.10 * sin(t * 5.0)))
			else:
				fish.scale = Vector3.ONE * _size()
		var low := smoothstep(0.0, 5.6, t)
		var target := _from + up * 0.8 if rise < 0.0 else (_from + up * 1.5).lerp(fish.global_position, 0.8)
		_show(_from + toward * 5.2 + side * lerpf(3.4, 1.2, low) + up * lerpf(1.3, 1.0, low), target, lerpf(46.0, 62.0, smoothstep(1.5, 2.4, t)))
	else:
		# Lùi đủ xa để thấy trọn con cá trên tay.
		fish.visible = true
		fish.scale = Vector3.ONE * _held
		var near := smoothstep(5.6, LEGEND, t)
		_front(p, 1.0, lerpf(4.4, 3.4, near) + _held * 1.3, lerpf(0.9, -0.4, near), 0.25 + _held * 0.35)
	_once(1.65, "vọt", func() -> void:
		flash(0.35, Color(style.color).lightened(0.4))
		Sound.play("splash_big", 5.0, 0.75)
		Sound.play(style.cry))
	_once(2.7, "kêu", func() -> void:
		Sound.play(style.then)
		if style.way == "strike":
			flash(0.3)
			Sound.play("thunder", -4.0))
	_once(3.0, "tên", func() -> void: title(_fish.name, FishCatalog.stars(_fish), 2.4, Color(style.color).lightened(0.35)))
	_once(5.6, "bắt", func() -> void: Sound.play("cat_happy"))
	_once(6.5, "chụp", func() -> void:
		flash(0.5)
		Sound.play("shutter")
		say(_fish.note, 2.6))
	if t > LEGEND:
		stop()


func _size() -> float:
	return float(_fish.get("big", 2.6))


## Con cá chủ vùng đang bay trên trời thì dưới hồ không còn nó.
func _empty_pool(gone: bool) -> void:
	for den: FishDen in _game.planet.find_children("*", "FishDen", true, false):
		den.away = gone


## Đường đi của con cá mức 4, k: 0..1.
func _way(way: String, k: float, up: Vector3, toward: Vector3, side: Vector3) -> Vector3:
	match way:
		"lunge":  # há miệng chồm tới máy quay rồi rơi xuống
			return _from + up * (sin(clampf(k * 1.15, 0.0, 1.0) * PI) * 3.6 - 0.8 * k) + toward * k * 3.4 + side * k * 0.8
		"ribbon":  # lượn sóng, kéo theo dải sáng
			return _from + up * (0.6 + k * 4.6) + side * sin(k * TAU * 1.3) * 3.6 + toward * (cos(k * TAU * 1.3) * 1.6 - 2.4)
		"strike":  # phóng thẳng lên rồi cắm xuống
			return _from + up * (sin(pow(clampf(k, 0.0, 1.0), 0.6) * PI) * 7.0) - toward * k * 2.2 + side * sin(k * 5.0) * 0.4
		"coil":  # xoắn ốc đi lên
			return _from + up * (0.3 + k * 6.2) + (side * cos(k * TAU * 2.0) + toward * sin(k * TAU * 2.0)) * lerpf(2.6, 1.4, k) - toward * 2.0
		"float":  # nổi lên chậm, lơ lửng
			return _from + up * (0.4 + 3.4 * smoothstep(0.0, 0.8, k)) + side * sin(k * 5.0) * 0.8 + toward * (cos(k * 4.0) * 0.6 - 1.0)
	# "orbit": bơi một vòng lớn trên trời
	return _from + up * (1.0 + 5.0 * sin(clampf(k, 0.0, 1.0) * PI * 0.8)) + side * sin(k * TAU) * 6.0 + toward * (cos(k * TAU) * 3.4 - 5.0)


## Chú mèo nằm trên cỏ, mở mắt, đứng dậy.
func _wake(p: Player) -> void:
	var up := p.up_direction
	var at := p.get_global_transform_interpolated().origin
	var ahead := (p._facing - up * p._facing.dot(up)).normalized()
	veil = 1.0 - smoothstep(0.4, 2.8, t)
	# Hé mắt, chớp hai cái rồi mở hẳn.
	lids = 1.0
	for i in LIDS.size() - 1:
		if t >= LIDS[i][0]:
			lids = lerpf(LIDS[i][1], LIDS[i + 1][1], smoothstep(LIDS[i][0], LIDS[i + 1][0], t))
	p.body.set_seen(false)
	var rise := smoothstep(2.6, 4.4, t)
	var eye := at + up * lerpf(0.45, 1.75, rise)
	var to := (up + ahead * 0.35).normalized().slerp(ahead, rise)
	p.camera.global_transform = Transform3D(Basis.looking_at(to, up).rotated(to, 0.22 * (1.0 - rise)), eye)
	p.camera.fov = 65.0
	_once(1.5, "mèo", func() -> void: Sound.play("cat_meow"))
	_once(3.0, "dậy", func() -> void: Sound.play("land"))
	if t > WAKE:
		stop()
