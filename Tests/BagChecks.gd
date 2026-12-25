extends "res://Tests/Checks.gd"
## Chín ô mang theo, thanh đồ, rương ở Verdant, chuyển file lưu cũ, rơi đồ khi gục.
## godot --headless --fixed-fps 60 --path . res://Tests/BagChecks.tscn

var menu: CanvasLayer
var hot: Hotbar


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.clear()
	_slots()
	_old_save()
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	menu = game.get_node("PauseMenu")
	hot = game.hud.hotbar
	await _wait(1.0)
	await _hotbar()
	await _full_catch()
	await _stash()
	await _death()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _ids() -> Array:
	return Progress.slots().map(func(s: Dictionary) -> String: return "" if s.is_empty() else "%s %d" % [s.id, s.n])


func _slots() -> void:
	Progress.items = {}
	_check("túi rỗng: chín ô trống", _ids().count("") == 9)
	Progress.add("ca_bong", 12)
	Progress.add("health", 7)
	_check("12 ngọc hai ô, 7 bình hai ô", _ids().slice(0, 5) == ["ca_bong 10", "ca_bong 2", "health 5", "health 2", ""])
	Progress.add("ca_bong", 8)
	_check("ngọc dồn cho đầy ô cũ trước", _ids().slice(0, 5) == ["ca_bong 10", "ca_bong 10", "health 5", "health 2", ""])
	Progress.take("ca_bong", 15)
	_check("dùng bớt thì ô trống ra, ô khác không xê dịch", _ids().slice(0, 4) == ["ca_bong 5", "", "health 5", "health 2"])
	_check("nhận tới khi đầy, trả lại phần dư", Progress.room("ca_mua") == 60 and Progress.add("ca_mua", 64) == 4 and Progress.gem_count("ca_mua") == 60 and Progress.room("ca_sau") == 0)
	_check("ô còn dở của loài đó vẫn nhận thêm", Progress.room("ca_bong") == 5 and Progress.room("health") == 3)
	_check("thưởng mà hết chỗ thì vào rương", Progress.give("cloak", 2) == 2 and Progress.item_count("cloak") == 0 and Progress.stored("cloak") == 2)
	Progress.at_home = false
	_check("xa nhà thì không dùng được đồ trong rương", Progress.stock("cloak") == 0 and not Progress.take("cloak", 1))
	Progress.at_home = true
	_check("ở Verdant thì dùng được", Progress.stock("cloak") == 2 and Progress.take("cloak", 1) and Progress.stored("cloak") == 1)
	Progress.at_home = false
	Progress.gemi = 5000
	_check("gemi không chiếm ô", Progress.room("ca_sau") == 0 and Progress.bar.size() == 9)
	var order := _ids()
	Progress.save_game()
	Progress.load_game()
	_check("lưu rồi đọc lại: các ô đúng thứ tự, rương còn nguyên", _ids() == order and Progress.stored("cloak") == 1 and Progress.moved == 0)
	Progress.throw_slot(0)
	_check("bỏ hẳn một ô", Progress.gem_count("ca_bong") == 0 and _ids()[0] == "")
	Progress.put_away(1)
	_check("cất một ô ngọc vào rương", Progress.gem_count("ca_mua") == 50 and Progress.stored("ca_mua") == 10)
	Progress.fetch("ca_mua")
	_check("lấy lại từ rương", Progress.gem_count("ca_mua") == 60 and Progress.stored("ca_mua") == 0)
	Progress.add(FishCatalog.LAST.id, 1)
	_check("Ngọc Thế Giới cũng chiếm một ô", "ca_cuoi 1" in _ids())


## File lưu trước bản 1.1: túi không giới hạn, chưa có rương.
func _old_save() -> void:
	var gems := {}
	var total := 0
	for i in 20:
		gems[FishCatalog.FISH[i].id] = 3 + i
		total += 3 + i
	var old := {version = 3, mode = "hard", gemi = 77, gems = gems, items = {health = 8, thermo = 1, cloak = 0}, catches = {ca_bong = {count = 9, best = 30.0}}, badges = ["goc"], inlay = ["ca_sau"]}
	var file := FileAccess.open(Progress.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	var raw := FileAccess.get_file_as_string(Progress.save_path)
	Progress.load_game()
	var same := true
	for id: String in gems:
		same = same and Progress.gem_count(id) + Progress.stored(id) == int(gems[id])
	_check("file cũ %d viên ngọc: phần dư (%d món) vào rương, không mất viên nào" % [total, Progress.moved], same and Progress.moved > 0 and _ids().count("") == 0)
	_check("thuốc được ở lại túi trước ngọc", Progress.item_count("health") == 8 and Progress.item_count("thermo") == 1 and Progress.stored("health") == 0)
	_check("thứ khác giữ nguyên", Progress.gemi == 77 and Progress.mode == "hard" and Progress.badges == ["goc"] and Progress.inlay == ["ca_sau"])
	_check("có bản sao của file cũ", FileAccess.get_file_as_string(Progress.save_path + ".truoc_1_1") == raw)
	Progress.save_game()
	var ids := _ids()
	Progress.load_game()
	_check("lần sau mở lại không chuyển nữa", Progress.moved == 0 and _ids() == ids)


func _hotbar() -> void:
	Progress.items = {health = 2, cloak = 1}
	Progress.gems = {ca_bong = 6, ca_mua = 4}
	Progress.bar = []
	Progress.changed.emit()
	await _wait(0.1)
	_check("thanh đồ hiện, thứ tự thuốc rồi ngọc", hot.visible and _ids().slice(0, 5) == ["health 2", "cloak 1", "ca_bong 6", "ca_mua 4", ""])
	Progress.hp = 40.0
	await _tap(KEY_1)
	_check("bấm số ở ô thuốc: uống luôn", Progress.hp == 90.0 and Progress.item_count("health") == 1)
	await _tap(KEY_3)
	_check("bấm số ở ô ngọc: chọn, không mất gì", hot.pick == 2 and Progress.gem_count("ca_bong") == 6)
	_wheel(false)
	await _wait(0.05)
	_check("lăn chuột lên: lùi một ô, không uống thuốc", hot.pick == 1 and Progress.item_count("cloak") == 1)
	_wheel(true)
	await _wait(0.05)
	_check("lăn chuột xuống: tiến một ô", hot.pick == 2)
	await _tap(KEY_E)
	_check("E: khảm viên đang chọn", Progress.inlay == ["ca_bong"] and Progress.gem_count("ca_bong") == 1)
	await _tap(KEY_E)
	_check("E lần nữa: tháo ra, ngọc về túi", Progress.inlay.is_empty() and Progress.gem_count("ca_bong") == 6)
	game.planet.zone.inside = true
	var wrong := Perks.change(game, FishCatalog.fish("ca_bong"), true)
	game.planet.zone.inside = false
	_check("trong khu khó thì không đổi ngọc", wrong != "" and Progress.inlay.is_empty())
	# Khảm bằng ngọc trong rương ở Verdant.
	Progress.gems = {ca_bong = 2}
	Progress.store.gems = {ca_bong = 3}
	Progress.changed.emit()
	hot.pick = Progress.bar.find("ca_bong")
	await _tap(KEY_E)
	_check("ở Verdant khảm được cả ngọc trong rương", Progress.inlay == ["ca_bong"] and Progress.gem_count("ca_bong") + Progress.stored("ca_bong") == 0)
	Perks.take("ca_bong")
	p.piloting = true
	await get_tree().process_frame
	await get_tree().process_frame
	_check("lái tàu thì ẩn", not hot.visible)
	p.piloting = false
	for state: Fishing.State in [Fishing.State.REEL, Fishing.State.IDLE]:
		p.fishing.fight = FishCatalog.fight(FishCatalog.FISH[0], p.fishing.rng)
		p.fishing.fish = FishCatalog.FISH[0]
		p.fishing.state = Fishing.State.BITE if state == Fishing.State.REEL else state
		p.fishing._clock = 0.0
		p.fishing._spot = game.planet.fishing_spot(p.global_position)
		await get_tree().process_frame
		_check("cá cắn câu thì ẩn, xong thì hiện lại (%s)" % hot.visible, hot.visible == (state == Fishing.State.IDLE))
	p.fishing.cancel()


func _wheel(down: bool) -> void:
	for on: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
		e.pressed = on
		e.position = get_viewport().get_visible_rect().size * 0.5
		Input.parse_input_event(e)


## Câu được cá mà túi đầy.
func _full_catch() -> void:
	var f := p.fishing
	Progress.catches = {}
	Progress.items = {health = 5}
	Progress.gems = {ca_mua = 40, ca_trang = 30, ca_cuoi = 1}
	Progress.store = {gems = {}, items = {}}
	Progress.bar = []
	Progress.changed.emit()
	f._bobber.global_position = p.global_position
	f.fish = FishCatalog.fish("ca_bong")
	f._land()
	await _wait(1.2)
	_check("túi đầy vẫn tính cá, thẻ cá báo túi đầy", Progress.catches.has("ca_bong") and f.spare >= 1 and Progress.gem_count("ca_bong") == 0 and game.fishing_hud._full.visible and "E" in game.fishing_hud._prompt.text)
	Progress.hp = 40.0
	await _tap(KEY_1)
	_check("lúc đó bấm số chỉ chọn ô, không uống thuốc", Progress.item_count("health") == 5)
	await _tap(OS.find_keycode_from_string(str(Progress.bar.find("ca_cuoi") + 1)))
	await _tap(KEY_E)
	_check("không bỏ được Ngọc Thế Giới", Progress.gem_count("ca_cuoi") == 1 and f.spare >= 1)
	await _tap(KEY_2)
	await _tap(KEY_E)
	_check("E: bỏ ô đang chọn, lấy viên mới", Progress.gem_count("ca_mua") == 30 and Progress.gem_count("ca_bong") >= 1 and f.spare == 0 and Progress.bar[1] == "ca_bong")
	f.cancel()
	Progress.gems.erase("ca_bong")
	Progress.gems.ca_mua = 40
	var had := Progress.gem_count("ca_cuoi")
	Progress.gems.ca_cuoi = 0
	Progress.items.cloak = 1
	Progress.tidy()
	Progress.give("ca_cuoi", had)
	_check("Ngọc Thế Giới hết chỗ thì vào rương chứ không mất", Progress.stored("ca_cuoi") == 1)


func _stash() -> void:
	Progress.items = {health = 3}
	Progress.gems = {ca_bong = 12}
	Progress.store = {gems = {}, items = {}}
	Progress.bar = []
	var chest := game.planet.shop.stash
	var out := (chest.global_position - game.planet.shop.global_position).normalized()
	p.place_at((chest.global_position + out * 1.6).normalized(), 0.3)
	await _wait(0.8)
	_check("rương đứng sát đất (%.2f m), tới được" % (chest.global_position.length() - game.planet.floor_radius(chest.global_position.normalized())), game.stash_open() and not game.shop_open() and p.is_on_floor())
	_check("lời nhắc mở rương", "rương" in game.fishing_hud._prompt.text)
	await _tap(KEY_F)
	_check("F: mở rương", menu.stash.visible and get_tree().paused)
	var all: Array = menu.stash.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Cất hết ngọc")
	all[0].pressed.emit()
	_check("cất hết ngọc, thuốc ở lại", Progress.stored("ca_bong") == 12 and Progress.gem_count("ca_bong") == 0 and Progress.item_count("health") == 3)
	menu.stash._put(Progress.bar.find("health"))
	_check("cất thuốc", Progress.stored("health") == 3)
	menu.stash._fetch("ca_bong")
	_check("mỗi lần lấy ra một ô", Progress.gem_count("ca_bong") == 10 and Progress.stored("ca_bong") == 2)
	await _tap(KEY_ESCAPE)
	_check("đóng rương là chơi tiếp", not get_tree().paused and not menu.visible)
	var shop: ShopPanel = menu.get_node("%Shop")
	Progress.gemi = 0
	shop.refresh()
	shop.sell_all()
	_check("cửa hàng bán được cả ngọc trong rương", Progress.stock("ca_bong") == 0 and Progress.gemi == 12 * Rules.gem_price(FishCatalog.fish("ca_bong")))
	Progress.gems = {ca_mua = 90}
	Progress.items = {}
	Progress.gemi = 100
	shop.buy("thermo")
	_check("mua thuốc mà túi đầy thì vào rương, giá 45", Progress.stored("thermo") == 1 and Progress.gemi == 55 and "rương" in shop._note)


## Gục mà rơi đồ, rồi nhặt lại khi túi không đủ chỗ.
func _death() -> void:
	var v := game.vitals
	v.god = false
	Progress.mode = "hard"
	Progress.gemi = 200
	Progress.items = {health = 4}
	Progress.gems = {ca_bong = 30, ca_mua = 20, ca_cuoi = 1}
	Progress.store = {gems = {ca_trang = 5}, items = {}}
	Progress.bar = []
	var at := p.global_position.normalized().rotated(p.global_basis.x, 0.3)
	p.place_at(at, 0.3)
	await _wait(0.6)
	v.hurt(9999.0, "thử")
	await _wait(0.2)
	var left := 0
	for id: String in Progress.drop.gems:
		left += int(Progress.drop.gems[id])
	_check("50 viên rơi còn %d, 100 gemi rơi còn %d" % [left, int(Progress.drop.gemi)], left == 35 and int(Progress.drop.gemi) == 70 and Progress.gemi == 100)
	_check("Ngọc Thế Giới, thuốc và rương còn nguyên", Progress.gems == {ca_cuoi = 1} and Progress.item_count("health") == 4 and Progress.stored("ca_trang") == 5)
	await _until(func() -> bool: return not v.dead, 60.0)
	_check("tỉnh lại với 70% máu", is_equal_approx(Progress.hp, 70.0))
	# Túi chỉ còn một ô trống: nhặt được một phần, phần kia nằm lại.
	Progress.gems = {ca_trang = 70, ca_cuoi = 1}
	Progress.items = {}
	Progress.bar = []
	Progress.tidy()
	var said := [0]
	var count := func(_t: String) -> void: said[0] += 1
	p.notice.connect(count)
	p.place_at(v.drop_point().normalized(), 0.3)
	await _wait(1.5)
	var rest := 0
	for id: String in Progress.drop.gems:
		rest += int(Progress.drop.gems[id])
	_check("túi thiếu chỗ thì nhặt một phần, còn %d viên nằm lại, chỉ báo một lần (%d)" % [rest, said[0]], rest >= 25 and rest < 35 and Progress.gemi == 170 and int(Progress.drop.gemi) == 0 and said[0] == 1)
	Progress.gems = {}
	Progress.changed.emit()
	await _wait(0.3)
	_check("có chỗ rồi thì nhặt nốt", Progress.drop.is_empty() and Progress.gem_count("ca_bong") + Progress.gem_count("ca_mua") == rest)
	p.notice.disconnect(count)
