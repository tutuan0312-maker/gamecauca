extends Node
## Kiểm tra trang phục, hành tinh thứ Tám, Lastlight, màn hình chiến thắng, cú nhảy và lời nhắc phím:
## godot --headless --fixed-fps 60 --path . res://Tests/EndChecks.tscn

var fails := 0
var game: SolarSystem
var p: Player


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "LỖI", what])
	fails += int(not ok)


func _wait(seconds: float) -> void:
	for i in roundi(seconds * 60.0):
		await get_tree().process_frame


func _press(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.save_path = "user://test_end.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	await _outfits()
	await _leaps()
	await _win()
	await _eighth()
	DirAccess.remove_absolute("user://test_end.json")
	print("XONG: %d lỗi" % fails)
	game.quit_game(int(fails > 0))


func _outfits() -> void:
	var menu := game.get_node("PauseMenu")
	menu._set_paused(true)
	menu._show_page(menu.get_node("%Bag"))
	var locked := menu.get_node("%Bag").find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "? ? ?" and b.disabled)
	_check("chưa có bí mật nào: 8 món trang phục đều khoá", locked.size() == 8)
	Progress.secrets["bang"] = {done = true}
	menu.get_node("%Bag").refresh()
	for b: Button in menu.get_node("%Bag").find_children("*", "Button", true, false):
		if b.text == "Mũ Noel":
			b.pressed.emit()
			break
	_check("bấm Mũ Noel trong túi thì mặc vào", Looks.worn("hat").get("name", "") == "Mũ Noel")
	Looks.toggle("bang")
	_check("bấm lần nữa thì cởi ra", Looks.worn("hat").is_empty())
	menu._set_paused(false)
	await _wait(0.2)
	# Tủ đồ trên đảo mây.
	var island: CloudIsland = game.planet.islands[0]
	p.put(island.to_global(CloudIsland.CLOSET + Vector3(0, 0.4, 0)))
	await _wait(0.6)
	_check("đứng trước tủ đồ trên đảo mây", p.is_on_floor() and game.closet_open())
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	menu._input(press)
	var closet: WardrobePanel = menu.get_node("%Wardrobe")
	_check("F mở tủ đồ", menu.visible and closet.visible)
	var names := {}
	for b: Button in closet.find_children("*", "Button", true, false):
		names[b.text] = b
	_check("đồ có sẵn thì chọn được, đồ thưởng chưa có thì khoá kèm cách lấy", not names["Mũ Rơm"].disabled and names["Bí mật ở Verdant"].disabled and not names["Mũ Noel"].disabled)
	names["Mũ Rơm"].pressed.emit()
	_check("bấm Mũ Rơm thì đội", Looks.worn("hat").name == "Mũ Rơm" and p.body._dressed == closet._cat._dressed)
	Looks.choose("hat", "")
	_check("chọn đồ ban đầu thì trở lại mũ lông vũ", Looks.worn("hat").is_empty())
	menu._set_paused(false)
	p.spawn(game.planet)
	await _wait(1.5)


func _leaps() -> void:
	var g := game.hud.gravity
	var want := GravityBar.jump(1.0, p)
	_check("Verdant: nhảy cao 2 m, xa 8 m (tính ra %.1f, %.1f)" % [want.x, want.y], absf(want.x - 2.0) < 0.1 and absf(want.y - 7.9) < 0.2)
	_check("càng nhẹ nhảy càng xa", GravityBar.jump(0.35, p).y > 2.5 * want.y)
	var top := 0.0
	var ground := p.altitude
	_press(KEY_SPACE, true)
	await _wait(0.05)
	_press(KEY_SPACE, false)
	for i in 90:
		await get_tree().process_frame
		top = maxf(top, p.altitude - ground)
	_check("nhảy thật cũng cao gần đúng số trên thang (%.2f m)" % top, absf(top - want.x) < 0.35)
	_press(KEY_W, true)
	_press(KEY_SHIFT, true)
	for tries in 4:
		await _wait(0.8)
		_press(KEY_SPACE, true)
		await _wait(0.05)
		_press(KEY_SPACE, false)
		await _wait(1.4)
	_press(KEY_W, false)
	_press(KEY_SHIFT, false)
	var best := float(Progress.leaps.get("goc", 0.0))
	_check("chạy rồi nhảy: ghi lại cú xa nhất (%.1f m)" % best, best > 5.0 and best < 20.0)
	var before := Progress.gemi
	g._land(GravityBar.goal("goc", p) + 5.0)
	_check("qua mốc thì được %d gemi, chỉ một lần" % GravityBar.PRIZE, Progress.gemi == before + GravityBar.PRIZE)
	g._land(GravityBar.goal("goc", p) + 6.0)
	_check("lần sau không thưởng nữa", Progress.gemi == before + GravityBar.PRIZE)
	Progress.leaps = {}
	_press(KEY_SPACE, true)
	await _wait(0.1)
	_press(KEY_SPACE, false)
	p.place_at(game.planet.spawn_dir.rotated(game.planet.spawn_dir.cross(Vector3.UP).normalized(), 0.6), 0.3)
	await _wait(1.0)
	_check("đang nhảy mà bị dịch chuyển thì không tính là nhảy xa", Progress.leaps.is_empty())
	var prompt := KeyPrompt.new()
	add_child(prompt)
	prompt.text = "F: lên tàu   ·   Giữ Shift: nhanh hơn"
	var keys := prompt._parts.filter(func(k: Dictionary) -> bool: return k.key).map(func(k: Dictionary) -> String: return k.text)
	_check("lời nhắc tách đúng phím bấm", keys == ["F", "Shift"])
	prompt.queue_free()


func _win() -> void:
	for f in FishCatalog.FISH:
		if f.id != "phoi":
			Progress.add_catch(f, 30.0)
	await _wait(0.3)
	_check("sáu huy hiệu: chưa thắng", Progress.badges.size() == 6 and game.finale.kind == "")
	_check("hệ sao vẫn chỉ có 7 hành tinh", PlanetData.open().size() == 7 and not game.far_planets.has("cuoi"))
	Progress.add_catch(FishCatalog.fish("phoi"), 90.0)
	await _wait(0.3)
	_check("đủ bảy huy hiệu: màn hình chiến thắng hiện ra, game dừng", game.finale.kind == "win" and get_tree().paused and game.finale.visible)
	_press(KEY_TAB, true)
	_press(KEY_TAB, false)
	await _wait(0.1)
	_check("Tab không mở túi đồ đè lên", not game.get_node("PauseMenu").visible)
	_press(KEY_ESCAPE, true)
	_press(KEY_ESCAPE, false)
	await _wait(0.3)
	_check("Esc: chơi tiếp, không mở menu tạm dừng", game.finale.kind == "" and not get_tree().paused and not game.get_node("PauseMenu").visible)
	Progress.load_game()
	await _wait(0.3)
	_check("mở lại game thì không hiện lần nữa", Progress.won and game.finale.kind == "")


func _eighth() -> void:
	_check("đủ bảy huy hiệu: hành tinh thứ Tám hiện ra, không cần bí mật nào", PlanetData.open().size() == 8 and game.far_planets.has("cuoi") and Progress.secrets_done() < 7)
	await _wait(7.0)
	_check("có báo cho người chơi", "RÌA HỆ SAO" in game.events.fx._title.text)
	var home := PlanetData.orbit_position(PlanetData.EIGHTH, 0.0)
	_check("nằm trong ranh giới hệ sao", home.length() + 1000.0 < SolarSystem.EDGE)
	game.jump_to("cuoi")
	for i in 3000:
		if game.planet.planet_id == "cuoi" and not game._jumping:
			break
		await get_tree().process_frame
		OS.delay_msec(4)
	await _wait(1.5)
	var pl := game.planet
	_check("tới nơi, đứng trên đất", pl.planet_id == "cuoi" and p.is_on_floor())
	_check("không có khu khó, kịch bản, sự kiện", pl.zone.info.is_empty() and pl.secret.info.is_empty() and not EventDirector.KINDS.has("cuoi"))
	# Nhìn từ trên mini map, thang trọng lực, bảng admin không được lỗi ở đây.
	var menu := game.get_node("PauseMenu")
	for page: String in ["Bag", "Journal", "Admin"]:
		menu._set_paused(true)
		menu._show_page(menu.get_node("%" + page))
		await _wait(0.1)
	menu._set_paused(false)
	var d := pl.shape.pool
	var side := d.cross(pl.spawn_dir).cross(d).normalized()
	var shore := (d + side * (TerrainShape.POOL + 3.0) / pl.radius).normalized()
	p.put(shore * (pl.floor_radius(shore) + 0.3))
	p.look_toward(d * pl.radius)
	await _wait(0.8)
	_check("bờ hồ: hiện lời nhắc quăng câu", KeyPrompt.CLICK in game.fishing_hud._prompt.text and pl.at_spot(p.global_position))
	var f := p.fishing
	f._begin()
	f.power = 0.6
	f._throw()
	await _wait(3.0)
	_check("phao đậu trên hồ", f.state in [Fishing.State.WAIT, Fishing.State.BITE])
	f._turn = 0.0
	await _wait(0.3)
	_check("cá cắn câu là Lastlight", f.fish.get("id", "") == "ca_cuoi")
	await _wait(f.bite_time + 0.2)
	var deep: Array[int] = []
	f.deeper.connect(func(stage: int, _all: int) -> void: deep.append(stage))
	await Angler.play(f)
	_check("cá 5 sao phải thắng ba chặng %s" % [deep], deep == [2, 3] and f.state == Fishing.State.SHOW)
	await _wait(0.8)
	_check("câu được, đội vương miện", Progress.catches.has("ca_cuoi") and Looks.worn("hat").get("name", "") == "Vương miện Biển Sao")
	_check("không tính vào huy hiệu", Progress.badges.size() == 7)
	f.cancel()
	await _wait(0.3)
	_check("cất thẻ cá thì hiện lời kết", game.finale.kind == "end" and get_tree().paused)
	game.finale.close()
	_check("Ngọc Thế Giới nằm trong túi (túi đầy thì trong rương) và bán được", FishCatalog.shelf().size() == FishCatalog.FISH.size() + 1 and Progress.gem_count("ca_cuoi") + Progress.stored("ca_cuoi") == 1)
	await _wait(0.2)
