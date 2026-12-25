extends "res://Tests/Checks.gd"
## Vòng chọn của nhẫn (bấm G, giữ G) và ghế nghỉ, kính râm.
## godot --headless --fixed-fps 60 --path . res://Tests/RingChecks.tscn

var wheel: RingWheel
var chair: Chair


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	wheel = game.wheel
	chair = p.chair
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(1.0)

	await _tap(KEY_G)
	await _wait(0.1)
	_check("bấm nhanh G: gọi tàu, không mở vòng chọn", game.ship.state == Ship.State.GROWING and not wheel.open)
	await _wait(4.0)
	await _tap(KEY_G)
	await _wait(4.0)
	_check("bấm G lần nữa: cất tàu", game.ship.state == Ship.State.STOWED)

	_key(KEY_G, true)
	await _wait(0.3)
	_check("giữ chưa đủ 0,4 giây thì vòng chưa mở", not wheel.open)
	await _wait(0.2)
	_check("giữ G: vòng chọn hiện ra", wheel.open and wheel._face.visible)
	_key(KEY_G, false)
	await _wait(0.3)
	_check("thả G khi chưa chọn gì: không có gì xảy ra", not wheel.open and not chair.used and game.ship.state == Ship.State.STOWED)

	var turned: float = p._forward.dot(p._forward)
	var face: Vector3 = p._forward
	await _choose("torch")
	_check("chọn đèn: đèn bật", p.torch_on())
	_check("rê chuột trong vòng chọn không làm xoay camera", face.dot(p._forward) > 0.999 * turned)
	await _choose("torch")
	Progress.hp = 40.0
	Progress.items.health = 2
	_check("vòng G còn sáu ô, không còn thuốc", RingWheel.ITEMS.size() == 6 and not RingWheel.ITEMS.any(func(i: Array) -> bool: return Rules.ITEMS.has(i[0])))
	await _choose("health", KEY_QUOTELEFT)
	_check("giữ ~ chọn bình máu: máu tăng, bớt một bình", Progress.hp > 41.0 and Progress.item_count("health") == 1)
	Progress.items.cloak = 2
	await _choose("cloak", KEY_QUOTELEFT)
	game.vitals.cloak = 0.0
	await _tap(KEY_QUOTELEFT)
	await _wait(0.1)
	_check("bấm nhanh ~: uống lại loại vừa dùng", game.vitals.cloak > 40.0 and Progress.item_count("cloak") == 0 and Progress.item_count("health") == 1)
	game.vitals.cloak = 0.0
	Progress.hp = 40.0
	for key: Key in [KEY_Q, KEY_E, KEY_X]:
		await _tap(key)
	_check("Q, E, X không còn uống thuốc", Progress.hp < 41.0 and game.vitals.cloak == 0.0 and Progress.item_count("health") == 1)
	var menu := game.get_node("PauseMenu")
	for page: String in ["bag", "journal"]:
		await _choose(page)
		_check("chọn %s: mở đúng trang" % page, menu.visible and menu.get_node("%" + page.capitalize()).visible and not wheel.open)
		menu._set_paused(false)
		await _wait(0.2)

	await _choose("chair")
	await _wait(0.2)
	_check("chọn ghế: ghế đang bay ra từ nhẫn", chair.used and chair.visible and chair.out < 1.0)
	await _wait(2.0)
	_check("ngồi xuống và đeo kính", p.body.sit > 0.99 and p.body._glasses.visible and p.body.shades > 0.99)
	_check("ghế đứng dưới người (lệch %.2f m)" % chair.global_position.distance_to(p.global_position), chair.global_position.distance_to(p.global_position) < 0.2)
	_check("nhìn từ sau lưng thì màn hình không tối", game.events.fx.levels.shades < 0.01)
	await _tap(KEY_C)
	await _wait(0.8)
	_check("góc nhìn thứ nhất: thấy qua kính râm", game.events.fx.shown.shades > 0.9)
	var low: float = p.camera.global_position.length() - p.global_position.length()
	_check("mắt thấp xuống khi ngồi (%.2f m)" % low, low > 1.1 and low < 1.45)
	await _tap(KEY_C)
	await _tap(KEY_C)
	var at := p.global_position
	_key(KEY_W, true)
	await _wait(0.8)
	_check("bấm W: đứng dậy, cất ghế và đi luôn", not chair.used and not chair.visible and p.body.sit < 0.01 and p.global_position.distance_to(at) > 1.5 and not p.body._glasses.visible)
	# Lấy ghế ra trong lúc còn giữ phím đi thì vẫn ngồi được.
	await _tap(KEY_Z)
	await _wait(1.6)
	_check("đang giữ W mà bấm Z thì vẫn ngồi xuống", chair.used and p.body.sit > 0.99)
	_key(KEY_W, false)
	await _wait(0.1)
	await _tap(KEY_SPACE)
	await _wait(0.1)
	_check("bấm Space: đứng dậy", not chair.used)
	await _wait(1.2)
	await _tap(KEY_Z)
	await _wait(1.6)
	game.vitals.hurt(5.0, "thử")
	p.stun = 0.4
	await _wait(0.2)
	_check("bị choáng thì ghế tự cất", not chair.used)
	await _wait(1.2)
	p.put(p.global_position + p.up_direction * 12.0)
	await _wait(0.1)
	await _tap(KEY_Z)
	await _wait(0.1)
	_check("trên không thì không ngồi được", not chair.used)
	await _into_zone(game.planet.zone, game.planet.zone.lamps[0].at * 1.001)
	await _wait(0.8)
	p.stun = 0.0
	await _tap(KEY_Z)
	await _wait(0.1)
	_check("trong khu cấm bay thì không ngồi được", p.no_fly and not chair.used)

	var shots: PhotoCam = game.find_children("*", "PhotoCam", true, false)[0]
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(1.0)
	for view in 3:
		await _tap(KEY_P)
		var lit := shots._flash.color.a
		await _wait(0.6)
		_check("bấm P ở góc nhìn %s: chụp ảnh, bảng điều khiển hiện lại" % ["thứ ba", "thứ nhất", "thứ hai"][view], lit > 0.1 and game.hud.visible and p.zoom < 0.05)
		_key(KEY_R, true)
		await _wait(0.8)
		var quiet := shots._flash.color.a == 0.0 and p.zoom > 0.9
		await _tap(KEY_P)
		_check("giữ R chỉ zoom, không chụp; đang zoom bấm P vẫn chụp được", quiet and shots._flash.color.a > 0.1)
		_key(KEY_R, false)
		await _wait(0.8)
		await _tap(KEY_C)
		await _wait(0.4)
	_check("ảnh của bài kiểm tra để chỗ riêng", PhotoCam.home().begins_with("user://tests/"))
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Giữ G (hoặc ~), rê chuột về phía món `id` rồi thả.
func _choose(id: String, key := KEY_G) -> void:
	var list: Array = RingWheel.ITEMS if key == KEY_G else RingWheel.FLASKS
	_key(key, true)
	await _wait(0.5)
	for i in list.size():
		if list[i][0] == id:
			var move := InputEventMouseMotion.new()
			move.relative = Vector2.UP.rotated(TAU * i / list.size()) * 90.0
			Input.parse_input_event(move)
	await _wait(0.1)
	_key(key, false)
	await _wait(0.15)
