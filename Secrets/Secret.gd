class_name Secret
extends Site
## Kịch bản ẩn, mỗi hành tinh một cái. Không có nhiệm vụ nào nhắc tới: chỉ có một tấm bia đá gần chỗ xuất phát
## khắc một câu đố và mũi tên chỉ hướng. Đọc bia xong thì trên bản đồ mới có chấm tím.
## Tiến độ lưu trong Progress.secrets[id]; xong thì được một món trang phục (Looks).

const INFO := {
	"goc": {name = "The First Tree", wide = 28.0,
		clue = "Nửa đêm, cây già nhất mơ thấy mặt trăng.\nAi mang một viên ngọc trăng tới gốc, nó sẽ kể lại giấc mơ."},
	"cat": {name = "Mirror Tomb", wide = 26.0,
		clue = "Chỉ bão cát mới cởi được tấm áo của nhà vua.\nBên trong, ba tấm gương chờ nắng."},
	"bang": {name = "Five-Tree Christmas", wide = 27.0,
		clue = "Đêm dài nhất cần năm ngọn cây cùng sáng.\nGió ghen tị sẽ thổi tắt từng cây một."},
	"nuoc": {name = "The Kraken's Share", wide = 60.0,
		clue = "Hãy câu trên lưng cả ba con rùa già.\nKẻ dưới đáy sẽ lên đòi phần của nó, cùng với giông bão."},
	"bun": {name = "Pumpkin Maze", wide = 27.0,
		clue = "Bốn khuôn mặt cười chờ được thắp theo đúng thứ tự.\nNgười chết chỉ đứng im khi có ánh đèn chiếu vào."},
	"lua": {name = "Don't Wake the Dragon", wide = 27.0,
		clue = "Khi nó ngáy, hãy bước. Khi nó nín thở, hãy đứng im.\nBa chiếc vảy là đủ."},
	"tau": {name = "Last Signal", wide = 24.0,
		clue = "…bốn đoạn ghi âm… rơi quanh đây… vẫn đang phát…\nai nghe được… hãy ghép lại…"},
}
const GEMI := 300
const NEAR := 280.0

var active := false   ## đang diễn ra: hiện thanh trạng thái, không có sự kiện ngẫu nhiên
var prompt := ""      ## lời nhắc phím F, để trống nếu không có gì để làm
var clue_at := Vector3.ZERO

var _close := false   ## đang đứng cạnh bia


static func create(id: String) -> Secret:
	match id:
		"goc": return FirstTree.new()
		"cat": return PharaohTomb.new()
		"bang": return Christmas.new()
		"nuoc": return Kraken.new()
		"bun": return PumpkinMaze.new()
		"lua": return SleepingDragon.new()
		"tau": return LastSignal.new()
		_: return Secret.new()


## Chỗ phẳng, khô gần điểm xuất phát để dựng bia. ZERO nếu hành tinh không có kịch bản.
static func find_clue(planet: Planet) -> Vector3:
	if not INFO.has(planet.planet_id):
		return Vector3.ZERO
	var shape := planet.shape
	var look := RandomNumberGenerator.new()
	look.seed = PlanetData.seed_of(planet.data) + 97
	var best := planet.spawn_dir
	var top := -INF
	for i in 500:
		var far := look.randf_range(11.0, 32.0)
		var side := planet.spawn_dir.cross(TerrainShape.random_dir(look)).normalized()
		var d := (planet.spawn_dir + side * far / planet.radius).normalized()
		if shape.liquid_depth(d) > 0.0 or shape.reserved(d, 6.0) or shape.height(d) < 0.9:
			continue
		if planet.shop_dir != Vector3.ZERO and d.distance_to(planet.shop_dir) * planet.radius < Shop.CLEAR + 3.0:
			continue
		if not shape.river.is_empty() and shape.river_nearest(d).x < 8.0:
			continue
		if not shape.turtles.is_empty():
			var at := shape.on_turtle(d)
			if at == Vector2.INF or (at / TerrainShape.SHELL).length() < 0.60 or (at / TerrainShape.SHELL).length() > 0.80:
				continue
		var score := shape.normal(d).dot(d) * 40.0 - absf(far - 17.0) * 0.08
		if score > top:
			top = score
			best = d
	return best


func build(p_planet: Planet) -> void:
	planet = p_planet
	info = INFO.get(planet.planet_id, {})
	if info.is_empty():
		return
	rng.seed = PlanetData.seed_of(planet.data) + 131
	process_priority = 7
	center = planet.shape.yard
	gate = planet.shape.yard_gate
	level = planet.shape.yard_level
	make()
	_add_common()
	_build_clue()


func wake(p_game: SolarSystem) -> void:
	game = p_game
	p = game.player


## Lớp con dựng cảnh ở đây.
func make() -> void:
	pass


## Diễn biến, chạy mỗi khung hình khi người chơi ở gần hoặc khi kịch bản đang diễn ra.
func tick(_delta: float) -> void:
	pass


## Chơi lại từ đầu (bảng admin).
func restart() -> void:
	pass


## Người chơi vừa bấm F khi có `prompt`.
func use() -> void:
	pass


## Việc đã nhớ giữa các lần chơi.
func memo() -> Dictionary:
	return Progress.secrets.get_or_add(planet.planet_id, {})


func done() -> bool:
	return Progress.secrets.get(planet.planet_id, {}).get("done", false)


## Đã đọc bia hoặc đã xong thì bản đồ có chấm tím.
func known() -> bool:
	return not info.is_empty() and center != Vector3.ZERO and (memo().get("read", false) or done())


func showing() -> bool:
	return active


func dangerous() -> bool:
	return active and inside


## Đang ở phần không được gọi tàu.
func locked() -> bool:
	return false


func holds(pos: Vector3) -> bool:
	return pos.normalized().distance_to(center) * ball() < info.wide and high(pos) < 30.0


## Đang đứng trong vòng `r` mét quanh một điểm.
func by(at: Vector3, r: float) -> bool:
	return p.global_position.distance_to(at) < r and p.stun <= 0.0


func say(title: String, hint: String, seconds := 5.0) -> void:
	game.events.fx.say(title, hint, seconds)


func _process(delta: float) -> void:
	if game == null or info.is_empty():
		return
	time += delta
	prompt = ""
	alarm = ""
	p.boxed = false
	_watch_clue()
	inside = not game.vitals.safe() and not game.vitals.dead and holds(p.global_position)
	if p.global_position.distance_to(middle()) > NEAR and not active and center != Vector3.ZERO:
		return
	tick(delta)
	_step_common(delta)


func _input(event: InputEvent) -> void:
	if prompt != "" and event.is_action_pressed("interact") and not event.is_echo() and not p.fishing.busy():
		use()
		get_viewport().set_input_as_handled()


## Hoàn thành kịch bản: lần đầu được gemi và trang phục.
func finish() -> void:
	active = false
	hush()
	Sound.play("secret_done")
	Sound.duck(0.2, 3.0)
	var first := not done()
	memo().done = true
	if first:
		Progress.gemi += GEMI
		Looks.wear(planet.planet_id)
	Progress.save_game()
	Progress.changed.emit()
	say("BÍ MẬT: " + info.name.to_upper(), "+%d gemi   ·   nhận %s, mặc trong túi đồ (Tab)   ·   %d / %d bí mật" % [GEMI, Looks.prize_name(planet.planet_id), Progress.secrets_done(), INFO.size()] if first else "Bạn lại làm được lần nữa", 9.0)


# ---------------------------------------------------------------- bia đá

## Tấm bia có chữ phát sáng, trên đỉnh là mũi tên chỉ về phía kịch bản.
func _build_clue() -> void:
	var d := planet.clue_dir
	clue_at = d * planet.floor_radius(d)
	var to := center - d * center.dot(d) if center != Vector3.ZERO else gate
	to = to.normalized()
	var arrow := Transform3D(Basis(to.cross(d).normalized(), d, -to), clue_at)
	var face := planet.spawn_dir - d * planet.spawn_dir.dot(d)
	face = face.normalized() if face.length() > 0.001 else to
	var at := Transform3D(Basis(face.cross(d).normalized(), d, -face), clue_at)
	var lp := LowPoly.new(23)
	lp.grad = 0.2
	lp.cone(Vector3(0, -0.6, 0), 1.25, 1.0, 0.85, 7, "7a7480", 0.08)
	lp.box(Vector3(0, 1.25, 0), Vector3(1.15, 2.1, 0.34), "8d8794")
	lp.box(Vector3(0, 2.36, 0), Vector3(1.35, 0.20, 0.50), "7a7480")
	solid(lp, at)
	var glyph := LowPoly.new(5)
	for row in 5:
		for s: float in [-1.0, 1.0]:
			glyph.box(Vector3((row % 3 - 1) * 0.12, 1.95 - row * 0.30, s * 0.18), Vector3(0.70 - 0.14 * (row % 2), 0.07, 0.03), "ffffff")
	glowing(glyph, at, Color("c9a4ff"), 1.3)
	# Mũi tên trên đỉnh, hướng -Z là hướng tới kịch bản.
	glyph = LowPoly.new(6)
	glyph.box(Vector3(0, 2.56, 0.10), Vector3(0.12, 0.12, 0.70), "ffffff")
	glyph.tri(Vector3(-0.32, 2.56, -0.20), Vector3(0.32, 2.56, -0.20), Vector3(0, 2.56, -0.72), Color.WHITE, Vector3(0, 0, 0))
	glyph.tri(Vector3(-0.32, 2.54, -0.20), Vector3(0.32, 2.54, -0.20), Vector3(0, 2.54, -0.72), Color.WHITE, Vector3(0, 9, 0))
	glowing(glyph, arrow, Color("ffd98a"), 1.3)
	lamp(at * Vector3(0, 2.2, -1.2), Color("b98cff"), 0.5, 5.0)


func _watch_clue() -> void:
	var far := p.global_position.distance_to(clue_at)
	if far > 7.0:
		_close = false
	elif far < 3.2 and not _close and p.is_on_floor() and not active:
		_close = true
		Sound.at("stone_hum", clue_at)
		if not memo().get("read", false):
			memo().read = true
			Progress.save_game()
		say("BIA ĐÁ CỔ", info.clue, 9.0)
