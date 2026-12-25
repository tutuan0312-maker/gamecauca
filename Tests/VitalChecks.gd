extends "res://Tests/Checks.gd"
## Máu, năng lượng, vòng điều nhiệt, sát thương, hồi sinh, mua bán, chế độ chơi, bảng admin.
## Tham số: body, death, shop. godot --headless --fixed-fps 60 --path . res://Tests/VitalChecks.tscn -- body

var v: Vitals
var menu: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	var parts := OS.get_cmdline_user_args()
	Progress.save_path = "user://test_vital_%s.json" % "_".join(parts)
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	v = game.vitals
	v.god = false
	v.endless = false
	menu = game.get_node("PauseMenu")
	await _wait(1.0)
	for part in parts:
		await call("_" + part)
	DirAccess.remove_absolute(Progress.save_path)
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _press(code: Key) -> void:
	_key(code, true)
	_key(code, false)
	await _wait(0.1)


func _body() -> void:
	_check("bắt đầu: máu 100, vòng cấp 1, có 2 bình máu và 1 thuốc nhiệt", Progress.hp == 100.0 and Progress.ring_level == 1 and Progress.item_count("health") == 2 and Progress.item_count("thermo") == 1)
	v.hurt(40.0, "thử")
	_check("trúng đòn 40: còn 60 máu, người giật, màn hình chớp đỏ", is_equal_approx(Progress.hp, 60.0) and p.body.flinch > 0.9)
	await _wait(6.0)
	_check("máu không tự hồi", is_equal_approx(Progress.hp, 60.0))
	await _press(KEY_QUOTELEFT)
	_check("~: uống bình máu", Progress.hp == 100.0 and Progress.item_count("health") == 1)
	await _press(KEY_QUOTELEFT)
	_check("máu đầy thì không phí bình", Progress.item_count("health") == 1)
	Progress.hp = 10.0
	await _wait(1.5)
	_check("thấp máu: đỏ (%.2f) và tối dần (%.2f)" % [game.events.fx.shown.hurt, game.events.fx.shown.dim], game.events.fx.shown.hurt > 0.4 and game.events.fx.shown.dim > 0.2)
	Progress.hp = 100.0

	# Năng lượng: giữ Space tới khi cạn, rồi rơi chậm và hồi lại.
	var low := 100.0
	var top := 0.0
	p.place_at(game.planet.spawn_dir, 4.0)
	_key(KEY_SPACE, true)
	var t := await _until(func() -> bool: return p.in_space(), 40.0)
	top = p.altitude
	low = v.energy
	_key(KEY_SPACE, false)
	_check("đủ năng lượng bay từ mặt đất ra không gian (%.0f giây, còn %.0f)" % [t, low], top > 300.0 and low > 5.0)
	p.place_at(game.planet.spawn_dir, 25.0)
	v.energy = 6.0
	_key(KEY_SPACE, true)
	await _wait(2.5)
	_check("cạn năng lượng thì đai không đẩy lên nữa (mức %d)" % p.jet, p.jet == 1 and v.energy < Vitals.RESTART)
	var fall := p.velocity.dot(p.up_direction)
	_check("nhưng vẫn rơi chậm (%.1f m/s)" % fall, fall < 0.0 and fall > -10.0)
	_key(KEY_SPACE, false)
	await _until(func() -> bool: return p.is_on_floor() and p.mode == Player.Mode.WALK, 30.0)
	await _wait(5.0)
	_check("đứng dưới đất thì năng lượng hồi đầy", v.energy >= 100.0)

	# Thân nhiệt trên từng hành tinh: vòng đủ cấp thì ở lâu được cả ngày đêm, thấp hơn một cấp thì có lúc nguy hiểm.
	var need := {"goc": 1, "nuoc": 1, "bun": 1, "cat": 3, "bang": 4, "tau": 4, "lua": 0}
	for id: String in need:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		var at := game.planet.spawn_dir
		v.endless = true
		p.place_at(at, 0.3)
		var goals: Array[Vector2] = []
		for hour: float in [0.0, 180.0]:
			game.orbit.set_local_time(at, hour)
			await _wait(0.4)
			var air := game.temperature_at(at * game.planet.floor_radius(at))
			var line := "   %s %s %4.0f°C:" % [id, "trưa" if hour == 0.0 else "đêm", air]
			for level in 5:
				var goal := Rules.body_goal(air, Rules.RINGS[level].block)
				line += "  v%d %.1f" % [level + 1, goal]
				if goals.size() <= level:
					goals.append(Vector2(goal, goal))
				goals[level] = Vector2(minf(goals[level].x, goal), maxf(goals[level].y, goal))
			print(line)
		var fine := func(level: int) -> bool: return goals[level - 1].x >= Rules.COLD and goals[level - 1].y <= Rules.HOT
		if need[id] == 0:
			_check("%s: vòng cấp 5 vẫn chưa đủ lúc trưa" % id, not fine.call(5))
			continue
		_check("%s: vòng cấp %d là đủ" % [id, need[id]], fine.call(need[id]) and (need[id] == 1 or not fine.call(need[id] - 1)))
	_check("vòng cộng ngọc không chặn quá 80%", Rules.BLOCK_MAX == 0.8)
	# Đứng thật ở Hành tinh Lửa với vòng cấp 1.
	p.place_at(game.planet.spawn_dir, 0.3)
	game.orbit.set_local_time(game.planet.spawn_dir, 0.0)
	Progress.ring_level = 1
	Progress.warmth = 38.0
	Progress.hp = 100.0
	v.endless = false
	var wait := 0.0
	while not v.burning and wait < 40.0:
		await _wait(0.25)
		wait += 0.25
	_check("đứng ở Lửa buổi trưa với vòng cấp 1: %.0f giây thì bắt đầu mất máu, thân nhiệt %.1f" % [wait, Progress.warmth], wait > 4.0 and wait < 20.0)
	await _wait(3.0)
	_check("quá nóng thì mất máu (còn %.0f)" % Progress.hp, Progress.hp < 98.0 and Progress.hp > 60.0)
	v.use("thermo")
	_check("thuốc điều nhiệt đưa về 38 độ", Progress.warmth < 38.3 and Progress.item_count("thermo") == 0 and v.soothe > 40.0)
	var before := Progress.hp
	await _wait(2.0)
	_check("thuốc còn tác dụng thì không mất máu", Progress.hp == before and Progress.warmth < 38.3)
	v.soothe = 0.0
	Progress.warmth = 41.0
	p.piloting = true
	await _wait(6.0)
	p.piloting = false
	_check("ngồi trong tàu thì thân nhiệt hồi lại (%.1f)" % Progress.warmth, Progress.warmth < 39.8 and Progress.hp == before)
	Progress.warmth = 38.0
	_gems()


## Khảm ngọc: số ổ, giá, thay viên cùng chỉ số, tháo ra trả lại, tác dụng.
func _gems() -> void:
	Progress.badges = []
	Progress.inlay = []
	Progress.gems = {ca_bong = 6, ca_mua = 4, ca_sau = 2, ca_than = 9, ca_sao = 3, te_bao = 4}
	_check("chưa có huy hiệu thì một ổ, thiếu ngọc thì không khảm được", Perks.sockets() == 1 and Perks.put(FishCatalog.fish("tom_sen")) != "")
	_check("khảm Ngọc Bông tốn 5 viên", Perks.put(FishCatalog.fish("ca_bong")) == "" and Progress.gem_count("ca_bong") == 1 and Perks.value("jet") == 5.0)
	_check("viên cùng chỉ số thì thay chỗ, viên cũ về túi", Perks.put(FishCatalog.fish("ca_mua")) == "" and Progress.gem_count("ca_bong") == 6 and Progress.inlay == ["ca_mua"] and Perks.value("jet") == 10.0)
	_check("hết ổ thì báo", "Hết ổ" in Perks.put(FishCatalog.fish("ca_sau")))
	Progress.badges = ["goc", "cat", "bun", "nuoc", "lua"]
	_check("5 huy hiệu thì ba ổ", Perks.sockets() == 3 and Perks.put(FishCatalog.fish("ca_sau")) == "" and Perks.put(FishCatalog.fish("te_bao")) == "")
	_check("Ngọc Nanh cho 120 máu tối đa, ngọc Xác Tàu cho kháng hiệu ứng", Rules.max_hp() == 120.0 and is_equal_approx(p.ward(), 0.15))
	Progress.hp = 120.0
	Perks.take("ca_sau")
	_check("tháo ra thì máu tối đa về 100, ngọc về túi", Progress.hp == 100.0 and Progress.gem_count("ca_sau") == 2)
	Progress.save_game()
	var had := Progress.inlay.duplicate()
	Progress.load_game()
	_check("ngọc khảm được lưu", Progress.inlay == had)
	var text := ""
	for f in FishCatalog.shelf():
		text += "%s: %s\n" % [f.gem.name, Perks.about(f)]
	_check("viên nào cũng có tác dụng", not text.contains("%d"))
	Progress.inlay = []
	Progress.badges = []


func _death() -> void:
	Progress.keep = false
	Progress.gemi = 101
	Progress.gems = {ca_bong = 3, ca_mua = 1}
	Progress.badges = ["goc"]
	Progress.ring_level = 5
	game.enter(Planet.create("bang"))
	var at := game.planet.spawn_dir.rotated(game.planet.spawn_dir.cross(Vector3.UP).normalized(), 0.05)
	p.place_at(at, 0.3)
	await _wait(0.6)
	# Một sự kiện không giết được người đầy máu, kể cả chế độ Khó.
	Progress.mode = "hard"
	game.events.start("blizzard")
	for i in 12:
		game.events.harm(25.0, "thử")
	_check("một sự kiện lấy nhiều nhất 80 máu (còn %.0f)" % Progress.hp, is_equal_approx(Progress.hp, 20.0))
	Progress.mode = "normal"
	game.events.stop()
	v.hurt(500.0, "thử gục")
	await _wait(0.8)
	_check("gục: nằm ngửa, không cử động, sự kiện dừng", v.dead and p.stun > 0.0 and p.body._down > 0.9 and game.events.state == EventDirector.State.IDLE)
	var kept := 0
	for id: String in Progress.drop.gems:
		kept += int(Progress.drop.gems[id])
	_check("rơi hết ngọc và nửa số gemi, 30%% mất hẳn, túi rơi giữ %d viên và %d gemi" % [kept, int(Progress.drop.gemi)], Progress.gems.is_empty() and Progress.gemi == 51 and int(Progress.drop.gemi) == 35 and kept == 3)
	_check("thuốc không rơi", Progress.item_count("health") == 2)
	var t := 0.0
	while v.dead and t < 60.0:
		await get_tree().process_frame
		OS.delay_msec(4)
		t += 1.0 / 60.0
	await _wait(1.0)
	_check("tỉnh lại ở Verdant, 70% máu, đứng trên đất", game.planet.planet_id == "goc" and is_equal_approx(Progress.hp, 70.0) and p.is_on_floor() and p.stun <= 0.0 and not game.planet.is_filling())
	_check("huy hiệu và vòng không mất", Progress.badges == ["goc"] and Progress.ring_level == 5)
	Progress.load_game()
	_check("túi rơi được lưu lại", int(Progress.drop.get("gemi", 0)) == 35 and Progress.drop.planet == "bang")
	game.enter(Planet.create("bang"))
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(0.5)
	_check("quay lại: thấy túi trên bản đồ, chưa nhặt khi còn xa", v.drop_here() and v._bag != null)
	p.place_at(at, 0.3)
	await _wait(0.5)
	_check("lại gần thì nhặt lại đủ phần còn lại", Progress.drop.is_empty() and Progress.gemi == 86 and Progress.gem_count("ca_bong") + Progress.gem_count("ca_mua") == 3)
	Progress.keep = true
	v.hurt(500.0, "thử gục")
	await _wait(0.3)
	_check("bật giữ đồ thì không rơi gì", v.dead and Progress.gemi == 86 and Progress.drop.is_empty())
	await _until(func() -> bool: return not v.dead, 60.0)
	_check("không rơi đồ thì tỉnh lại đầy máu", Progress.hp == 100.0)


func _shop() -> void:
	var shop := game.planet.shop
	_check("cửa hàng cách chỗ xuất phát %.0f m, trên nền phẳng" % shop.global_position.distance_to(p.global_position), shop.global_position.distance_to(p.global_position) < 36.0)
	p.place_at((shop.global_transform * Vector3(0, 0, -3.6)).normalized(), 0.3)
	p.look_toward(shop.global_position)
	await _wait(0.8)
	_check("đứng được trước quầy", p.is_on_floor() and game.shop_open())
	await _press(KEY_F)
	var panel: ShopPanel = menu.get_node("%Shop")
	_check("F: mở cửa hàng, không quăng câu", get_tree().paused and panel.visible and not p.fishing.busy())
	Progress.gems = {ca_bong = 2, ca_mua = 1, ca_trang = 1, ca_sau = 1}
	panel.sell("ca_bong", 1)
	_check("bán ngọc mức 1 được 10 gemi", Progress.gemi == 10 and Progress.gem_count("ca_bong") == 1)
	panel.sell_all()
	_check("bán tất cả: 10 + 10 + 25 + 60 + 150", Progress.gemi == 255 and Progress.gem_count("ca_sau") == 0)
	panel.buy("health")
	panel.upgrade()
	_check("mua bình máu và nâng vòng cấp 2", Progress.gemi == 75 and Progress.item_count("health") == 3 and Progress.ring_level == 2)
	panel.upgrade()
	_check("thiếu tiền thì không nâng được", Progress.gemi == 75 and Progress.ring_level == 2)
	Progress.load_game()
	_check("mua bán được lưu ngay", Progress.gemi == 75 and Progress.ring_level == 2)
	await _press(KEY_ESCAPE)
	_check("Esc: rời cửa hàng là chơi tiếp luôn", not get_tree().paused and not menu.visible)
	await _press(KEY_TAB)
	_check("Tab: túi đồ", get_tree().paused and menu.get_node("%Bag").visible)
	await _press(KEY_TAB)
	_check("Tab lần nữa: chơi tiếp", not get_tree().paused)
	await _press(KEY_B)
	_check("B ở thế giới thường: không mở bảng admin", not get_tree().paused)

	# Chế độ chơi.
	var bong := FishCatalog.fish("ca_bong")
	var seen := {}
	for id: String in ["easy", "normal", "hard"]:
		Progress.mode = id
		Progress.hp = 100.0
		v.hurt(20.0, "thử")
		seen[id] = [Progress.hp, FishCatalog.fight(bong, p.fishing.rng).life, Rules.gem_price(bong), Rules.keeps_items()]
	print("chế độ: ", seen)
	_check("sát thương 8 / 20 / 32", is_equal_approx(seen.easy[0], 92.0) and is_equal_approx(seen.normal[0], 80.0) and is_equal_approx(seen.hard[0], 68.0))
	_check("vòng số chậm hơn ở Dễ, nhanh hơn ở Khó; Khó bán được giá và rơi đồ", seen.easy[1] > seen.normal[1] and seen.hard[1] < seen.normal[1] and seen.hard[2] == 13 and seen.easy[3] and not seen.hard[3])
	menu._set_paused(true)
	var pick: OptionButton = menu.get_node("%Mode")
	pick.item_selected.emit(0)
	_check("đổi chế độ trong menu", Progress.mode == "easy" and pick.item_count == 3)

	# Thế giới Cheat.
	Progress.mode = "cheat"
	menu._set_paused(false)
	await _press(KEY_B)
	var admin: AdminPanel = menu.get_node("%Admin")
	_check("B ở thế giới Cheat: mở bảng admin", get_tree().paused and admin.visible)
	menu._show_page(menu.get_node("%List"))
	_check("thế giới Cheat không đổi chế độ được", pick.disabled and pick.item_count == 1)
	menu._show_page(admin)
	_button(admin, "+1000 gemi").pressed.emit()
	_button(admin, "Bất tử").button_pressed = true
	_check("nút admin: thêm gemi, bất tử", Progress.gemi == 1075 and v.god and v.hurt(50.0, "thử") == 0.0)
	_button(admin, "Moonmellow").pressed.emit()
	_check("nút admin: chọn cá cắn câu", p.fishing.wish == "ca_trang")
	_button(admin, "Đêm").pressed.emit()
	await _wait(0.2)
	_check("nút admin: đổi sang đêm", game.planet.is_night(p.global_position))
	_button(admin, "Frostholm").pressed.emit()
	for i in 3000:
		if game.planet.planet_id == "bang" and not game._jumping:
			break
		await get_tree().process_frame
		OS.delay_msec(4)
	await _wait(1.0)
	_check("nút admin: dịch chuyển sang Frostholm, đứng trên đất", game.planet.planet_id == "bang" and p.is_on_floor() and not get_tree().paused)


func _button(root: Node, text: String) -> Button:
	for b: Button in root.find_children("*", "Button", true, false):
		if b.text == text:
			return b
	push_error("không có nút " + text)
	return Button.new()
