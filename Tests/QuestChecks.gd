extends "res://Tests/Checks.gd"
## Mọi việc dân làng nhờ, từ lúc nhận tới lúc lấy quà; lưu rồi mở lại giữa chừng, túi đầy, rơi gói hàng, bỏ việc, file lưu cũ, gemi mỗi phút:
## godot --headless --fixed-fps 60 --path . res://Tests/QuestChecks.tscn
## Thêm mã hành tinh để chỉ làm các việc của làng đó, "giu" để chỉ kiểm tra phần rơi gói, lưu và mở lại.

## Gemi mỗi phút khi câu cá ban ngày. Verdant và Frostholm đo bằng người máy; nơi khác lấy giá ngọc trung bình nhân 1,45 con mỗi phút.
const FISHING := {"goc": 20.0, "bang": 39.0, "cat": 27.0, "bun": 23.5, "tau": 56.0, "lua": 48.0, "nuoc": 20.6}

var e: Errands
var said := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.clear()
	_table()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	e = game.errands
	game.vitals.god = true
	game.calm_beasts = true
	game.hud._help_time = 0.0
	p.notice.connect(func(t: String) -> void: said = t)
	await _wait(0.6)
	var only := OS.get_cmdline_user_args()
	if only.is_empty() or "goc" in only:
		await _by_hand()
	for id: String in VillageData.JOBS:
		if only.is_empty() or VillageData.village_of(VillageData.JOBS[id]) in only:
			await _do(id)
	if only.is_empty():
		await _friends()
	if only.is_empty() or "giu" in only:
		await _keep_parcel()
		await _reload()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Bảng việc phải đủ mục, thưởng vừa phải, không lời hơn câu cá.
func _table() -> void:
	var kinds := {}
	for id: String in VillageData.JOBS:
		var j: Dictionary = VillageData.JOBS[id]
		kinds[j.kind] = true
		var ok: bool = VillageData.FOLK[j.by].get("job", false) and j.gemi >= 40 and j.gemi <= 120 and j.ask != "" and j.done != "" and j.wait != "" and j.hint != ""
		if j.has("fish"):
			ok = ok and FishCatalog.fish(j.fish).name in j.title + j.ask + j.wait
		if not ok:
			_check("bảng việc: %s" % id, false)
	_check("%d việc, đủ %d loại: %s" % [VillageData.JOBS.size(), kinds.size(), kinds.keys()], VillageData.TOWNS.keys().all(func(t: String) -> bool: return VillageData.JOBS.values().filter(func(j: Dictionary) -> bool: return VillageData.village_of(j) == t).size() >= 8) and kinds.size() == 6)
	for home: String in FISHING:
		var mean := {}
		for id: String in VillageData.JOBS:
			var j: Dictionary = VillageData.JOBS[id]
			if VillageData.village_of(j) == home:
				mean.get_or_add(j.by, []).append(j.gemi)
		var rate := 0.0
		for by: String in mean:
			# Mỗi việc làm nhanh nhất cũng hai phút, rồi người giao nghỉ năm phút.
			rate += float(mean[by].reduce(func(a: float, b: float) -> float: return a + b, 0.0)) / mean[by].size() / (2.0 + VillageData.REST / 60.0)
		_check("%s: làm việc liên tục được %.0f gemi mỗi phút, câu cá %.0f" % [home, rate, FISHING[home]], rate <= FISHING[home])


func _go(id: String) -> void:
	if game.planet.planet_id != id:
		game.enter(Planet.create(id))
		await _wait(0.6)


## Đứng cạnh một người dân.
func _beside(id: String) -> Villager:
	await _go(VillageData.FOLK[id].home)
	var one := game.planet.village.villager(id)
	for i in 4:
		var d := (one.global_position.normalized() + one.global_basis.z.normalized().rotated(one.global_position.normalized(), i * 1.57) * 1.7 / game.planet.radius).normalized()
		p.place_at(d, 0.15)
		await _wait(0.35)
		if game.talk.near() == one:
			break
	return one


## Lần đầu làm bằng phím thật: F bắt chuyện, F nghe tiếp, F nhận; tới nơi thì F trả hàng.
func _by_hand() -> void:
	Progress.rests.clear()
	var one := await _beside("barley")
	_check("lời nhắc khi đứng cạnh Barley: " + game.touch.prompt, "Barley" in game.touch.prompt)
	_check("có dấu ! trên đầu", e.sign_of("barley") == "!")
	await _tap(KEY_F)
	await _wait(0.2)
	_check("F mở hộp thoại, dân làng quay lại nhìn", game.talk.on and one.talking)
	for i in 12:
		if not game.talk.on:
			break
		await _tap(KEY_F)
	_check("F tới hết thì nhận việc: " + e.line(), not game.talk.on and not e.job().is_empty() and e.line() != "")
	await _wait(0.5)
	_check("dòng việc hiện trên màn hình", game.talk.quest_shown())
	await _beside("barley")
	await _tap(KEY_F)
	await _wait(0.2)
	_key(KEY_E, true)
	await _wait(0.05)
	_key(KEY_E, false)
	await _wait(0.1)
	_check("nói chuyện lại rồi bấm E: bỏ việc, không mất gì", e.job().is_empty() and not game.talk.on and Progress.gemi == 0)
	await _beside("barley")
	await _tap(KEY_F)
	await _wait(0.2)
	p.place_at(game.planet.fauna.beside(one.global_position.normalized(), 0.3, 9.0), 0.2)
	await _wait(0.4)
	_check("đi xa thì hộp thoại tự đóng", not game.talk.on)


func _do(id: String) -> void:
	var j: Dictionary = VillageData.JOBS[id]
	Progress.quest = {}
	Progress.goal = {}
	Progress.items = {}  # quà và ngọc của những việc trước, để lại thì đầy túi
	Progress.gems = {}
	Progress.tidy()
	await _go(VillageData.village_of(j))
	var wrong := e.accept(id)
	await _wait(0.5)
	var before := Progress.gemi
	var why := ""
	match j.kind:
		"fish":
			why = await _fish(j)
		"gather":
			why = await _gather(j)
		"photo":
			why = await _photo(j)
		"deliver":
			await _go(VillageData.FOLK[j.to].home)
			if e.sign_of(j.to) != "?":
				why = "người nhận không có dấu ?"
		"zone":
			await _go(j.planet)
			game.planet.zone.opened = false
			Progress.zones[j.planet] = int(Progress.zones.get(j.planet, 0)) + 1
		"ride":
			await _go(j.planet)
			Progress.note("ride_" + j.planet)
	await _wait(0.6)
	var to: String = j.get("to", j.by)
	if j.kind != "deliver" and not e.ready():
		why += " chưa xong: %s" % Progress.quest
	await _go(VillageData.FOLK[to].home)
	await _wait(0.5)
	var goal_ok: bool = Progress.goal.get("job", false) and Progress.goal.name == VillageData.FOLK[to].name
	await _beside(to)
	await _tap(KEY_F)
	await _wait(0.2)
	var spoke: bool = game.talk.on and game.talk._pages[0] == j.done
	game.talk.close()
	_check("%s (%s): nhận, làm, được %d gemi %s%s" % [j.title, j.kind, Progress.gemi - before, wrong, why], wrong == "" and why == "" and spoke and goal_ok and Progress.gemi - before == j.gemi and Progress.quest.is_empty() and Progress.count(VillageData.PARCEL) == 0 and VillageData.rest(j.by) > 290.0)


func _fish(j: Dictionary) -> String:
	var small := 5.0
	var big := 5.0
	while FishCatalog.kilos(big) < j.get("kilos", 0.0):
		big += 1.0
	var good: Dictionary = FishCatalog.fish(j.fish) if j.has("fish") else FishCatalog.FISH.filter(func(f: Dictionary) -> bool: return f.planet == j.home)[0]
	var other: Dictionary = FishCatalog.FISH.filter(func(f: Dictionary) -> bool: return f.id != good.id and f.planet != good.planet)[0]
	_catch(other, big)
	if j.has("kilos"):
		_catch(good, small)
	if int(Progress.quest.n) != 0:
		return "cá khác cũng tính"
	for i in e.need():
		_catch(good, big)
	return ""


func _catch(fish: Dictionary, size: float) -> void:
	p.fishing.caught.emit(fish, size, Progress.add_catch(fish, size))


func _gather(j: Dictionary) -> String:
	if e._items.size() != e.need() + Errands.EXTRA:
		return "chỉ rải được %d món" % e._items.size()
	var first := e.need()
	while not e.ready() and first > 0:
		first -= 1
		var at: Vector3 = e._items.values()[0].global_position
		p.place_at(at.normalized(), 0.2)
		await _wait(0.4)
		if first == e.need() - 2:
			# Bay sang hành tinh khác rồi về: vẫn còn đúng các món chưa nhặt.
			var left: Array = e._items.keys()
			await _go("goc" if VillageData.village_of(j) != "goc" else "cat")
			await _go(VillageData.village_of(j))
			await _wait(0.5)
			if e._items.keys() != left or int(Progress.quest.n) != 2:
				return "đi rồi về thì sai món"
	return ""


func _photo(j: Dictionary) -> String:
	var cam := p.camera
	p.set_process(false)
	p.set_physics_process(false)
	var why := ""
	if j.what == "aurora":
		var up := game.planet.shape.village
		game.orbit.set_local_time(up, -40.0)
		await _wait(0.4)
		var by_day := e.judge(cam)
		game.orbit.set_local_time(up, 175.0)
		await _wait(0.6)
		# Đứng giữa làng, ngước nhìn khúc cực quang gần nhất.
		var near := Vector3.ZERO
		for band in 3:
			for i in 120:
				var d := Landmarks.aurora_dir(band, TAU * i / 120.0)
				if near == Vector3.ZERO or d.distance_to(up) < near.distance_to(up):
					near = d
		var eye := up * (game.planet.floor_radius(up) + 2.0)
		cam.look_at_from_position(eye, near * (game.planet.radius + 48.0), up)
		print("  cực quang cách làng %.0f m" % eye.distance_to(near * (game.planet.radius + 48.0)))
		var at_night := e.judge(cam)
		why = "" if by_day != "" and e.ready() else "ban ngày: %s, đêm: %s" % [by_day, at_night]
	elif j.what in ["worm", "whale"]:
		# Sâu cát chỉ chụp được lúc đang vồng lên khỏi cát, cá voi lúc đang nổi.
		var up := game.planet.shape.village
		var at := game.planet.fauna.beside(up, 0.3, 90.0)
		p.place_at(at, 0.4)
		if j.what == "worm":
			game.planet.zone.worm.attack(game.planet.fauna.beside(at, 1.0, 60.0) * game.planet.floor_radius(at), 0.5, true)
		for i in 1200:
			await get_tree().process_frame
			var list := e._subjects(j.what, true)
			if list.is_empty():
				continue
			var from := list[0] + list[0].normalized() * 9.0 + list[0].normalized().cross(Vector3.UP).normalized() * 55.0
			cam.look_at_from_position(from, list[0] + (from - list[0]) * 2.0, up)
			e.judge(cam)
			if e.ready():
				return "chụp ngược hướng mà vẫn tính"
			cam.fov = Player.ZOOM_FOV if j.what == "whale" else Player.VIEW_FOV  # cá voi ở xa, phải giữ R
			cam.look_at_from_position(from, list[0] + list[0].normalized() * 4.0, up)
			why = e.judge(cam)
			if e.ready():
				break
	else:
		var one: Animal
		for a: Node3D in game.planet.fauna.animals:
			if a is Animal and a.kind == j.what:
				one = a
		var up := one.dir
		p.place_at(game.planet.fauna.beside(up, 0.3, 14.0), 0.2)
		await get_tree().process_frame
		var way := up.cross(Vector3(0.31, 0.83, 0.47)).normalized()
		var saw := ""
		for i in 16:
			var at := one.global_position + way.rotated(up, i * 0.4) * 5.0 + up * 2.5
			cam.look_at_from_position(at, at + (at - one.global_position), up)
			saw = e.judge(cam)
			if e.ready():
				return "chụp ngược hướng mà vẫn tính"
			cam.look_at_from_position(at, one.global_position + up, up)
			await get_tree().process_frame
			await get_tree().process_frame
			cam.look_at_from_position(at, one.global_position + up, up)
			saw = e.judge(cam)
			if e.ready():
				break
		why = saw
	p.set_process(true)
	p.set_physics_process(true)
	await _wait(0.2)
	return why


## Độ thân: đủ việc thì mở hết, được trang phục; người vừa nhờ thì nghỉ; việc xoay vòng.
func _friends() -> void:
	for home: String in VillageData.GIFTS:
		_check("%s: độ thân %d, có quà %s" % [home, VillageData.level(home), Looks.item(VillageData.GIFTS[home]).name], VillageData.level(home) == 3 and Looks.owned(VillageData.GIFTS[home]))
	for by: String in ["barley", "tansy", "brine", "floe"]:
		Progress.rests[by] = Time.get_unix_time_from_system()
	_check("vừa xong việc thì chưa nhờ tiếp", e.offer("barley") == "" and e.offer("floe") == "")
	Progress.rests.clear()
	var first := e.offer("barley")
	Progress.done_jobs[first] = 5
	_check("việc làm nhiều rồi thì đổi việc khác (%s, %s)" % [first, e.offer("barley")], first != "" and e.offer("barley") != first)
	Progress.friends.clear()
	_check("người lạ thì chưa có việc khó", VillageData.JOBS[e.offer("tansy")].get("level", 0) == 0)


func _keep_parcel() -> void:
	await _go("goc")
	Progress.quest = {}
	Progress.gems = {}
	Progress.items = {}
	var i := 0
	for f: Dictionary in FishCatalog.FISH:
		if i < 9:
			Progress.gems[f.id] = 1
			i += 1
	Progress.tidy()
	var wrong := e.accept("goc_tower")
	_check("túi đầy thì không nhận gói hàng: " + wrong, wrong != "" and e.job().is_empty())
	Progress.gems.erase(Progress.gems.keys()[0])
	Progress.tidy()
	_check("còn một ô thì nhận được, gói chiếm ô đó", e.accept("goc_tower") == "" and Progress.count(VillageData.PARCEL) == 1 and Progress.room(VillageData.PARCEL) == 0)
	# Gục giữa đường: gói nằm trong túi rơi, nhặt lại thì giao tiếp.
	Progress.mode = "hard"
	Progress.gems = {}
	Progress.tidy()
	p.place_at(game.planet.fauna.beside(game.planet.shape.village, 0.5, 70.0), 0.2)
	await _wait(0.5)
	game.vitals._drop_items()
	_check("gục: gói nằm trong túi rơi, dòng việc: " + e.line(), Progress.count(VillageData.PARCEL) == 0 and Progress.drop.get("parcel", false) and "túi rơi" in e.line())
	Progress.save_game()
	Progress.load_game()
	var at := game.vitals.drop_point().normalized()
	p.place_at(game.planet.spawn_dir, 0.2)
	await _wait(1.0)
	_check("mũi chỉ dẫn tới túi rơi, đang là %s" % Progress.goal, Progress.goal.get("name", "") == "Túi đồ bị rơi")
	p.place_at(at, 0.2)
	await _wait(0.6)
	_check("nhặt lại được gói: " + said, Progress.count(VillageData.PARCEL) == 1 and Progress.drop.is_empty())
	Progress.mode = "normal"
	e.give_up()
	_check("bỏ việc thì gói biến mất", Progress.count(VillageData.PARCEL) == 0 and Progress.quest.is_empty())
	# Bỏ việc lúc gói đang nằm trong túi rơi cùng ngọc: ngọc còn nguyên.
	e.accept("goc_tower")
	Progress.items.erase(VillageData.PARCEL)
	Progress.drop = {planet = "goc", at = [0, 120, 0], gems = {"ca_bong": 3}, gemi = 5, parcel = true}
	e.give_up()
	_check("bỏ việc không đụng tới ngọc trong túi rơi", Progress.drop.gems == {"ca_bong": 3} and not Progress.drop.has("parcel"))
	Progress.drop = {}


## Thoát giữa chừng rồi vào lại; mở file lưu của bản 1.0 và 1.1.
func _reload() -> void:
	Progress.quest = {}
	e.accept("goc_wool")
	await _wait(0.6)
	p.place_at(e._items.values()[0].global_position.normalized(), 0.2)
	await _wait(0.5)
	var left: Array = e._items.keys()
	Progress.save_game()
	await _again()
	_check("vào lại: còn việc, đã nhặt %d, còn %d món ngoài đồng" % [Progress.quest.get("n", -1), e._items.size()], e.job() == VillageData.JOBS.goc_wool and int(Progress.quest.n) == 1 and e._items.keys() == left)
	Progress.quest = {}
	Progress.done_jobs = {"goc_wool": 2}
	Progress.friends = {"goc": 6}
	e.accept("goc_shawl")
	Progress.save_game()
	await _again()
	_check("vào lại: còn gói hàng và độ thân", Progress.count(VillageData.PARCEL) == 1 and VillageData.level("goc") == 3 and "Nana Floe" in e.line() + e.job().title)
	for old: Array in [["1.0", ["quest", "friends", "rests", "done_jobs", "seen", "bar", "store"]], ["1.1", ["quest", "friends", "rests", "done_jobs", "seen"]]]:
		Progress.clear()
		Progress.gemi = 77
		Progress.gems = {"ca_bong": 3}
		Progress.tidy()
		Progress.save_game()
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Progress.save_path))
		var had := data.size()
		for key: String in old[1]:
			data.erase(key)
		var file := FileAccess.open(Progress.save_path, FileAccess.WRITE)
		file.store_string(JSON.stringify(data))
		file.close()
		Progress.friends = {"goc": 4}
		await _again()
		_check("mở file lưu bản %s (thiếu %d mục): giữ tiền, ngọc; làng bắt đầu từ đầu" % [old[0], had - data.size()], had - data.size() == old[1].size() and Progress.gemi == 77 and Progress.gem_count("ca_bong") == 3 and Progress.quest.is_empty() and VillageData.level("goc") == 0 and e.sign_of("barley") == "!")


func _again() -> void:
	game.free()
	Progress.load_game()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	e = game.errands
	game.vitals.god = true
	await _wait(1.0)
