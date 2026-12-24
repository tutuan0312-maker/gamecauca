extends Node
## Kiểm tra câu cá bằng chuột/phím giả lập, dùng file lưu riêng:
## godot --headless --fixed-fps 60 --path . res://Tests/FishingChecks.tscn

var game: SolarSystem
var p: Player
var f: Fishing
var failed := 0
var last := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	Progress.save_path = "user://test_save.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	f = p.fishing
	f.rng.seed = 5
	seed(5)
	f.message.connect(func(t: String) -> void: last = t)
	await _wait(1.0)

	await _cast(0.5)
	await _until(func() -> bool: return f.state == Fishing.State.IDLE, 8.0)
	_check("câu dưới đất: báo không có cá", "sống trên mây" in last)

	# Bay từ chỗ xuất phát tới đảo rồi đáp, như người chơi.
	var island := game.planet.nearest_island(p.global_position)
	print("đảo gần nhất cách ", roundi(p.global_position.distance_to(island.global_position)), " m")
	p.place_at(island.global_position, island.global_position.length() + 25.0 - game.planet.surface_radius(island.global_position))
	p._set_fly(true)
	_key(KEY_CTRL, true)
	var t := await _until(func() -> bool: return p.mode == Player.Mode.WALK, 20.0)
	_key(KEY_CTRL, false)
	await _wait(1.5)
	_check("đáp lên đảo mây (%.1f giây)" % t, p.is_on_floor() and p.global_position.distance_to(island.global_position) < 8.0)

	_stand_on_pier(island)
	await _wait(1.0)
	_check("đứng được ở đầu cầu gỗ", p.is_on_floor())
	await _cast(0.5)
	await _until(func() -> bool: return f.state != Fishing.State.CAST, 6.0)
	_check("phao nổi trên mặt mây", f.state == Fishing.State.WAIT)
	var spot := p.global_position
	_key(KEY_W, true)
	await _wait(0.5)
	_key(KEY_W, false)
	_check("đang câu thì đứng yên", spot.distance_to(p.global_position) < 0.3)
	var waited := await _until(func() -> bool: return f.state == Fishing.State.BITE, 12.0)
	_check("cá cắn sau 3-10 giây (%.1f)" % waited, waited > 2.0 and waited < 10.2)
	await _until(func() -> bool: return f.state == Fishing.State.REEL, 3.0)
	var low := Vector2.INF
	var high := -Vector2.INF
	var tilt := 0.0
	while f.state == Fishing.State.REEL:
		low = low.min(f._swim)
		high = high.max(f._swim)
		tilt = maxf(tilt, absf(p.body.torso.rotation.x))
		await get_tree().process_frame
	print("cá bơi: ngang %.1f..%.1f m, dọc %.1f..%.1f m, người ngả %.2f rad" % [low.x, high.x, low.y, high.y, tilt])
	_check("cá vùng vẫy đủ bốn phía", low.x < -1.0 and high.x > 1.0 and low.y < -0.4 and high.y > 0.4)
	_check("nhân vật ngả người kéo", tilt > 0.25)
	await _wait(0.6)
	_check("không bấm gì thì cá sổng", "sổng" in last)

	_check("câu báo cá sổng không lộ con số", RegEx.create_from_string("[0-9%]").search(last) == null)
	_balance()
	await _levels()
	var lives := {}
	for mode: String in ["easy", "normal", "hard"]:
		Progress.mode = mode
		lives[mode] = FishCatalog.fight(FishCatalog.FISH[0], f.rng)
	_check("Dễ thì nốt chậm hơn và trượt ít bị phạt hơn, Khó thì ngược lại", lives.easy.life > lives.normal.life and lives.normal.life > lives.hard.life and lives.easy.loss < lives.normal.loss and lives.normal.loss < lives.hard.loss)
	Progress.clear()

	await _hook()
	_tempo()
	await _until(func() -> bool: return f.notes.size() > 0, 3.0)
	var digit: int = f.notes[0].digit
	var before_pull := f.pull
	_number(digit % 2 + 1)
	await _wait(0.05)
	_check("bấm sai phím thì tính trượt, thanh nghiêng về cá", f.misses == 1 and f.hits == 0 and f.pull < before_pull)
	before_pull = f.pull
	await _until(func() -> bool: return f.notes.size() > 0, 3.0)
	_number(f.notes[0].digit)
	await _wait(0.05)
	_check("bấm đúng phím thì tính đúng, thanh nghiêng về mình", f.misses == 1 and f.hits == 1 and f.pull > before_pull)
	await _until(func() -> bool: return f.state != Fishing.State.REEL, 12.0)
	_check("đúng 1 nốt là chưa đủ", f.state == Fishing.State.IDLE)
	_check("câu hụt không được ngọc", _pearl_count("goc") == 0)

	# Bảng admin: không bấm vòng nào vẫn câu được, nhưng chỉ trong thế giới Cheat.
	var mode := Progress.mode
	f.sure = true
	for cheat: bool in [false, true]:
		Progress.mode = "cheat" if cheat else mode
		await _hook()
		await _until(func() -> bool: return f.state != Fishing.State.REEL, 14.0)
		_check("câu chắc chắn được %s" % ("có tác dụng ở thế giới Cheat" if cheat else "không có tác dụng ở chế độ thường"), f.hits == 0 and _pearl_count("goc") == int(cheat))
	f.sure = false
	f.cancel()
	Progress.clear()
	Progress.mode = mode
	await _wait(0.3)

	# Ban ngày: chỉ gặp cá thường. Ban đêm: có Moonmellow, đủ 4 loài thì có huy hiệu.
	game.orbit.set_angle_deg(0.0)
	var won := 0
	for i in 12:
		game.orbit.set_angle_deg(0.0)
		won += int(await _catch_one())
	print("ban ngày bắt được ", won, "/12: ", Progress.catches.keys())
	_check("người chơi khéo bắt được phần lớn", won >= 9)
	_check("ban ngày không có Moonmellow", not Progress.catches.has("ca_trang"))
	for i in 40:
		if not Progress.badges.is_empty():
			break
		game.orbit.set_angle_deg(180.0)
		won += int(await _catch_one())
	print("tổng ", won, " con: ", Progress.catches)
	_check("đủ 4 loài thì nhận huy hiệu", Progress.badges == ["goc"])
	_check("mỗi con cho một ngọc, con đầu đàn cho hai", _pearl_count("goc") >= won)
	for id: String in Progress.catches:
		_check("ngọc của %s khớp số cá" % id, Progress.gem_count(id) == int(Progress.catches[id].count))
	var looks := {}
	for kind in FishCatalog.FISH:
		looks["%s %s" % [kind.gem.shape, kind.gem.color]] = kind.gem.shape
	_check("mỗi loài một hình và màu ngọc riêng", looks.size() == FishCatalog.FISH.size())

	var before := Progress.catches.duplicate(true)
	Progress.load_game()
	_check("lưu và đọc lại đúng", Progress.badges == ["goc"] and _pearl_count("goc") == won and Progress.catches.size() == before.size())

	# File lưu kiểu cũ đếm ngọc chung cho cả hành tinh.
	var kept := Progress.save_path
	Progress.save_path = "user://test_old_save.json"
	var old := FileAccess.open(Progress.save_path, FileAccess.WRITE)
	old.store_string('{"version":1,"badges":[],"catches":{"ca_mua":{"best":52.9,"count":2},"ca_bong":{"best":20,"count":1}},"pearls":{"goc":3}}')
	old.close()
	Progress.load_game()
	_check("đọc được file lưu cũ, không mất ngọc", Progress.gem_count("ca_mua") == 2 and Progress.gem_count("ca_bong") == 1 and _pearl_count("goc") == 3)
	DirAccess.remove_absolute(Progress.save_path)
	Progress.save_path = kept
	Progress.load_game()

	f.cancel()
	_key(KEY_TAB, true)
	_key(KEY_TAB, false)
	await _wait(0.2)
	_check("Tab: mở túi đồ", get_tree().paused and game.get_node("PauseMenu").get_node("%Bag").visible)
	_key(KEY_TAB, true)
	_key(KEY_TAB, false)
	await _wait(0.2)
	_check("Tab lần nữa: chơi tiếp", not get_tree().paused)
	_key(KEY_J, true)
	_key(KEY_J, false)
	await _wait(0.2)
	var menu := game.get_node("PauseMenu")
	_check("J: mở sổ cá", get_tree().paused and menu.get_node("%Journal").visible)
	_key(KEY_J, true)
	_key(KEY_J, false)
	await _wait(0.2)
	_check("J lần nữa: chơi tiếp", not get_tree().paused)
	await _cast(0.5)
	game.get_node("PauseMenu")._go_home()
	await _wait(0.2)
	_check("về chỗ xuất phát thì thu cần", not f.busy())

	DirAccess.remove_absolute("user://test_save.json")
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	get_tree().quit(failed)


func _stand_on_pier(island: CloudIsland) -> void:
	p.place_at(island.to_global(Vector3(0, 0, -11.5)), 0.0)
	p.global_position = island.to_global(Vector3(0, 0.6, -11.5))
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(0, 0, -40)))
	p.reset_physics_interpolation()


func _cast(hold: float) -> void:
	_key(KEY_F, true)
	await _wait(hold)
	_key(KEY_F, false)
	await _wait(0.05)


func _hook() -> void:
	for tries in 5:
		await _cast(0.5)
		await _until(func() -> bool: return f.state in [Fishing.State.REEL, Fishing.State.IDLE], 18.0)
		if f.state == Fishing.State.REEL:
			return


## Nốt nằm đúng lưới nửa phách của bài nhạc ở cả năm mức, nốt giữ và nốt bấm liên tục không đè lên nốt khác.
func _tempo() -> void:
	var kept := f.fish
	for id: String in ["ca_bong", "ca_mua", "ca_trang", "ca_sau", "ca_cuoi"]:
		f.fish = FishCatalog.fish(id)
		var off := 0.0
		var clash := 0
		var kinds := {}
		var long := Vector2(99.0, 0.0)
		for i in 30:
			f._hook()
			f._hooked.queue_free()
			var free := 0.0
			for one in f._score:
				kinds[one.kind] = true
				off = maxf(off, absf(one.t / f._beat() * 2.0 - roundf(one.t / f._beat() * 2.0)))
				clash += int(one.t < free - 0.001)
				free = one.t + one.len
			long = Vector2(minf(long.x, f._score[-1].t), maxf(long.y, f._score[-1].t))
		var level: Dictionary = FishCatalog.LEVELS[f.fish.level - 1]
		_check("%d sao: khớp nhịp %d, một chặng dài %.1f-%.1f giây, kiểu nốt %s" % [f.fish.level, SoundBank.MUSIC[f._song()].bpm, long.x, long.y, kinds.keys()], off < 0.001 and clash == 0 and kinds.size() == level.special.size() + 1 and long.x > 4.0 and long.y < 19.0)
	f.fish = kept
	f._hook()
	f._score.clear()
	f.notes.assign([_note(1, "tap", 0.60), _note(2, "tap", 0.65), _note(3, "tap", 0.1)])
	f.press(1)
	f.press(2)
	var two := f.groove
	f.press(3)
	_check("bấm trúng phách thì tính đúng nhịp, lệch phách vẫn tính là bấm đúng", two == 2 and f.groove == 0 and f.hits == 3 and f.misses == 0)
	f.hits = 0
	f.notes.assign([_note(1, "hold", 0.6, 1.0), _note(2, "hold", 0.6, 1.0), _note(3, "mash", 0.0, 1.5)])
	f.press(1)
	f._sustain(f.notes[0], 1.01)
	var held := f.hits == 1 and f.notes.size() == 2
	f.press(2)
	f._sustain(f.notes[0], 0.3)
	f.release(2)
	_check("nốt giữ: đủ lâu thì được, thả sớm thì trượt", held and f.hits == 1 and f.misses == 1)
	for i in f.fight.mash:
		f.press(3)
	_check("nốt bấm liên tục: đủ số lần thì được", f.hits == 2 and f.notes.is_empty())
	f._hook()


func _note(digit: int, kind: String, age: float, long := 0.0) -> Dictionary:
	f.fight.mash = 6
	return {digit = digit, kind = kind, len = long, at = Vector2(0.5, 0.4), age = age, due = 0.6, held = -1.0, count = 0, goal = 6}


## Người chơi giả lập bấm đúng 100, 80, 70, 60, 45% số nốt thì thắng mấy phần trăm số trận.
func _balance() -> void:
	f.cancel()
	Progress.mode = "normal"
	for id: String in ["ca_bong", "ca_mua", "ca_trang", "ca_sau", "ca_cuoi"]:
		f.fish = FishCatalog.fish(id)
		var rates: Array[int] = []
		for skill: float in [1.0, 0.8, 0.7, 0.6, 0.45]:
			var won := 0
			for i in 60:
				f._hook()
				f._hooked.free()
				f._hooked = null
				var stage := 1
				while stage <= f.fight.stages:
					f._compose(0)
					var pull := Fishing.START
					for one in f._score:
						var share: float = Fishing.WEIGHT[one.kind] / f._load
						pull += share * f.fight.gain * 1.1 if f.rng.randf() < skill else -share * f.fight.loss
						if pull <= 0.0 or pull >= 1.0:
							break
					if pull < 0.5:
						break
					stage += 1
				won += int(stage > f.fight.stages)
			rates.append(roundi(won / 0.6))
		_check("%d sao: bấm đúng 100/80/70/60/45%% số nốt thì thắng %s %% số trận" % [f.fish.level, rates], rates[0] == 100 and rates[1] >= (80 if f.fish.level < 5 else 45) and rates[4] <= 10)
	f.cancel()
	Progress.clear()


## Chơi như người: phản xạ 0,35 giây, thỉnh thoảng bấm nhầm.
func _catch_one() -> bool:
	await _hook()
	await Angler.play(f, 0.93)
	var ok := f.state == Fishing.State.SHOW
	await _wait(1.0)
	if ok:
		_key(KEY_F, true)
		await _wait(0.05)
		_key(KEY_F, false)
		await _wait(0.05)
	return ok


## Mỗi mức đưa ra đúng bộ phím của nó; bấm Space lúc giằng co không làm nhân vật nhảy.
func _levels() -> void:
	f.cancel()
	await _hook()
	var ids := ["ca_bong", "ca_mua", "ca_trang", "ca_sau", "ca_cuoi"]
	for level in 5:
		f.fish = FishCatalog.fish(ids[level])
		f.fight = FishCatalog.fight(f.fish, f.rng)
		var seen := {}
		for i in 400:
			seen[f._next_note()] = true
		var want := {}
		for d in range(1, [2, 3, 4, 4, 4][level] + 1):
			want[d] = true
		if level >= 3:
			want[Fishing.SPACE] = true
		_check("%d sao: phím %s" % [level + 1, FishCatalog.keys_text(f.fish)], seen.size() == want.size() and seen.has_all(want.keys()))
	f.fish = FishCatalog.FISH[0]
	for ok: bool in [true, false]:
		if f.state != Fishing.State.REEL:
			await _hook()
		f._score.clear()
		f.fight.stages = 1
		f.notes.assign([_note(Fishing.SPACE, "tap", 0.0)])
		f.pull = 0.99 if ok else 0.1
		_number(Fishing.SPACE)
		var top := 0.0
		for i in 30:
			await get_tree().physics_frame
			top = maxf(top, p.velocity.dot(p.up_direction))
		_check("Space cuối trận (%s) tính là bấm đúng, không làm nhảy" % ("được cá" if ok else "sổng"), top < 1.0 and f.state == (Fishing.State.SHOW if ok else Fishing.State.IDLE))
		f.cancel()
		await _wait(0.8)
	Progress.clear()


func _number(digit: int) -> void:
	var code := OS.find_keycode_from_string(Fishing.NAMES[digit])
	_key(code, true)
	_key(code, false)


func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _until(done: Callable, limit: float) -> float:
	var t := 0.0
	while t < limit and not done.call():
		await get_tree().physics_frame
		t += 1.0 / 60.0
	return t


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "LỖI", what])
	if not ok:
		failed += 1


## Tổng số ngọc của mọi loài ở một hành tinh.
func _pearl_count(planet_id: String) -> int:
	var sum := 0
	for f in FishCatalog.fish_of(planet_id):
		sum += Progress.gem_count(f.id)
	return sum
