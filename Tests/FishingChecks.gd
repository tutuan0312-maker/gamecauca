extends Node
## Kiểm tra câu cá bằng chuột/phím giả lập, dùng file lưu riêng:
## godot --headless --fixed-fps 60 --path . res://Tests/FishingChecks.tscn -- luat
## Bài dài nên tách làm hai, chạy cùng lúc được: "luat" (nốt nhạc, tỉ lệ thắng, đoạn cuối) và "choi" (chơi thật từ đầu). Bỏ trống thì chạy cả hai.

var game: SolarSystem
var p: Player
var f: Fishing
var failed := 0
var last := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var part: String = (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]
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
	if part != "choi":
		await _rules()
	if part != "luat":
		await _play()
	DirAccess.remove_absolute("user://test_save.json")
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	get_tree().quit(failed)


func _rules() -> void:
	_balance()
	await _haul()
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


## Câu thật từ lúc quăng tới lúc đủ huy hiệu, lưu lại, mở túi và sổ.
func _play() -> void:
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
		_check("ngọc của %s khớp số cá" % id, Progress.gem_count(id) >= int(Progress.catches[id].count) and Progress.gem_count(id) <= 2 * int(Progress.catches[id].count))
	var looks := {}
	for kind in FishCatalog.FISH:
		looks["%s %s" % [kind.gem.shape, kind.gem.color]] = kind.gem.shape
	_check("mỗi loài một hình và màu ngọc riêng", looks.size() == FishCatalog.FISH.size())

	var before := Progress.catches.duplicate(true)
	var gems := _pearl_count("goc")
	Progress.load_game()
	_check("lưu và đọc lại đúng", Progress.badges == ["goc"] and _pearl_count("goc") == gems and Progress.catches.size() == before.size())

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


func _stand_on_pier(island: CloudIsland) -> void:
	p.place_at(island.to_global(Vector3(0, 0, -11.5)), 0.0)
	p.global_position = island.to_global(Vector3(0, 0.6, -11.5))
	p.mode = Player.Mode.WALK
	p.look_toward(island.to_global(Vector3(0, 0, -40)))
	p.reset_physics_interpolation()


func _cast(hold: float) -> void:
	_click(true)
	await _wait(hold)
	_click(false)
	await _wait(0.05)


func _hook() -> void:
	for tries in 5:
		await _cast(0.5)
		await _until(func() -> bool: return f.state in [Fishing.State.REEL, Fishing.State.IDLE], 18.0)
		if f.state == Fishing.State.REEL:
			return


## Nốt nằm đúng lưới nửa phách của bài nhạc ở cả năm mức, nốt giữ không đè lên nốt khác.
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
	f.notes.assign([_note(1, "hold", 0.6, 1.0), _note(2, "hold", 0.6, 1.0)])
	f.press(1)
	f._sustain(f.notes[0], 1.01)
	var held := f.hits == 1 and f.notes.size() == 1
	f.press(2)
	f._sustain(f.notes[0], 0.3)
	f.release(2)
	_check("nốt giữ: đủ lâu thì được, thả sớm thì trượt", held and f.hits == 1 and f.misses == 1)
	f._hook()


func _note(digit: int, kind: String, age: float, long := 0.0) -> Dictionary:
	return {digit = digit, kind = kind, len = long, at = Vector2(0.5, 0.4), age = age, due = 0.6, held = -1.0}


## Người chơi giả lập: đúng chừng 75% số nốt (mỗi người một khác), bấm Space chừng 6,3 lần mỗi giây.
## Phải câu được 60-80% ở mọi mức sao và mọi chế độ; bấm đúng hết thì luôn được, bấm bừa hay bỏ đoạn cuối thì hỏng.
func _balance() -> void:
	f.cancel()
	f.rng.seed = 11
	var all: Array[int] = []
	for id: String in ["ca_bong", "ca_mua", "ca_trang", "ca_sau", "ca_cuoi"]:
		f.fish = FishCatalog.fish(id)
		var rates: Array[int] = []
		var long: Array[float] = []
		for mode: String in ["easy", "normal", "hard"]:
			Progress.mode = mode
			rates.append(_win_rate(0.75, 6.3, 300, long))
		all.append_array(rates)
		long.sort()
		var clean := _win_rate(1.0, 7.0, 200)
		var clumsy := _win_rate(0.4, 6.3, 60)
		var idle := _win_rate(1.0, 0.5, 60)
		_check("%d sao: Dễ/Trung bình/Khó câu được %s %%, đoạn cuối %.1f giây; đúng hết %d %%, bấm bừa %d %%, không bấm Space %d %%" % [
			f.fish.level, rates, long[long.size() / 2], clean, clumsy, idle],
			rates.min() >= 60 and rates.max() <= 84 and clean >= 90 and clumsy <= 40 and idle == 0 and long[long.size() / 2] > 2.0 and long[long.size() / 2] < 5.5)
	print("trung bình mọi loài: %d %%" % (all.reduce(func(a: int, b: int) -> int: return a + b) / all.size()))
	f.cancel()
	Progress.clear()


## Thắng bao nhiêu phần trăm số trận. `long` nhận thời gian của các đoạn kéo lên bờ thắng được.
func _win_rate(skill: float, fast: float, times: int, long: Array[float] = []) -> int:
	var won := 0
	for i in times:
		f.stage = 1
		f.fight = FishCatalog.fight(f.fish, f.rng)
		var spread := 0.0 if skill >= 1.0 else 0.07
		var right := f.rng.randfn(skill, spread)
		var speed := maxf(f.rng.randfn(fast, 0.8 * minf(fast / 6.0, 1.0)), 0.3)
		var ok := true
		while ok:
			var last := f._last_stage()
			f._compose(0)
			var pull := Fishing.START
			for one in f._score:
				var share: float = Fishing.WEIGHT[one.kind] / f._load
				pull += share * f.fight.gain * 1.08 if f.rng.randf() < right else -share * f.fight.loss
				if last:
					pull = minf(pull, Fishing.TOP)
				if pull <= 0.0 or pull >= 1.0:
					break
			if not last:
				ok = pull >= 0.5
				f.stage += 1
				continue
			var t := 0.0
			var next := f.rng.randf_range(0.25, 0.55)
			while pull > 0.0 and pull < Fishing.LINE:
				t += 1.0 / 60.0
				pull -= f.slip(t) / 60.0
				if t >= next:
					pull += f.heft()
					next += f.rng.randf_range(0.75, 1.25) / speed
			ok = pull >= Fishing.LINE
			if ok:
				won += 1
				long.append(t)
			break
	return roundi(100.0 * won / times)


## Đoạn kéo lên bờ chơi thật từng khung hình: tụt dần, bấm mới lên, qua vạch là được, cạn là sổng.
func _haul() -> void:
	for id: String in ["ca_bong", "ca_cuoi"]:
		for fast: float in [0.0, 8.0]:
			f.cancel()
			f.fish = FishCatalog.fish(id)
			f._hook()
			var stages: int = f.fight.stages
			if stages > 1:
				f._score.clear()
				f._reel(0.01)
				_check("5 sao: hết chặng đầu dưới nửa thanh thì sổng, chưa có đoạn cuối", f.state == Fishing.State.IDLE and f.haul < 0.0)
				f.fish = FishCatalog.fish(id)
				f._hook()
				f.stage = stages
			f._score.clear()
			f.pull = 0.6
			await _wait(0.1)
			var begun := f.state == Fishing.State.REEL and f.haul >= 0.0
			f.press(1)
			var still := is_equal_approx(f.pull, 0.6)
			await Angler.play(f, 1.0, 0.35, 12.0, maxf(fast, 0.01)) if fast > 0.0 else await _until(func() -> bool: return f.state != Fishing.State.REEL, 12.0)
			_check("%s: hết nhạc chặng cuối thì %s" % [f.fish.get("name", id), "bấm Space nhanh là bắt được" if fast > 0.0 else "không bấm là sổng"], begun and still and f.state == (Fishing.State.SHOW if fast > 0.0 else Fishing.State.IDLE))
	f.cancel()
	# Giữ Space: chỉ có tác dụng khi bật trong Cài đặt.
	for on: bool in [false, true]:
		Settings.hold_mash = on
		f.fish = FishCatalog.fish("ca_bong")
		f._hook()
		f._score.clear()
		f.pull = 0.6
		_key(KEY_SPACE, true)
		await _until(func() -> bool: return f.state != Fishing.State.REEL, 12.0)
		_key(KEY_SPACE, false)
		_check("giữ Space khi %s công tắc trong Cài đặt" % ("bật" if on else "tắt"), f.state == (Fishing.State.SHOW if on else Fishing.State.IDLE))
		var top := 0.0
		for i in 40:
			_key(KEY_SPACE, i % 8 < 4)
			await get_tree().physics_frame
			top = maxf(top, p.velocity.dot(p.up_direction))
		_check("vừa xong trận bấm Space thừa không làm nhảy", top < 1.0)
		f.cancel()
		await _wait(1.1)
	Settings.hold_mash = false
	Progress.clear()


## Chơi như người: phản xạ 0,35 giây, thỉnh thoảng bấm nhầm.
func _catch_one() -> bool:
	await _hook()
	await Angler.play(f, 0.93)
	var ok := f.state == Fishing.State.SHOW
	await _wait(1.0)
	if ok:
		_click(true)
		await _wait(0.05)
		_click(false)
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
		f.haul = 1.0
		f.pull = Fishing.LINE - 0.01 if ok else 0.001
		if not ok:
			await get_tree().physics_frame
		_number(Fishing.SPACE)
		var top := 0.0
		for i in 30:
			await get_tree().physics_frame
			top = maxf(top, p.velocity.dot(p.up_direction))
		_check("Space cuối trận (%s) tính là bấm đúng, không làm nhảy" % ("được cá" if ok else "sổng"), top < 1.0 and f.state == (Fishing.State.SHOW if ok else Fishing.State.IDLE))
		f.cancel()
		await _wait(1.1)
	Progress.clear()


func _number(digit: int) -> void:
	var code := OS.find_keycode_from_string(Fishing.NAMES[digit])
	_key(code, true)
	_key(code, false)


## Bấm hoặc thả chuột trái ở giữa màn hình.
func _click(down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = get_viewport().get_visible_rect().size * 0.5
	e.global_position = e.position
	Input.parse_input_event(e)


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
