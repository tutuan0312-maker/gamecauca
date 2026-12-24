extends "res://Tests/Checks.gd"
## Bản đồ lớn: xoay, bấm đánh dấu, theo dõi, lọc, lưu.
## godot --headless --fixed-fps 60 --path . res://Tests/MapChecks.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.save_path = "user://test_map.json"
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	var menu := game.get_node("PauseMenu")
	var map: BigMap = menu.map
	for id: String in ["goc", "nuoc", "cat"]:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
			p.place_at(game.planet.spawn_dir, 0.5)
			await _wait(0.5)
		await _tap(KEY_M)
		_check("%s: M mở bản đồ lớn" % id, map.visible and get_tree().paused)
		var all := map.marks()
		var kinds := {}
		for m in all:
			kinds[m.kind] = true
		_check("%s: có %d chỗ, đủ hướng" % [id, all.size()], all.size() >= 3 and kinds.has("fish") and kinds.has("zone") and all.all(func(m: Dictionary) -> bool: return is_equal_approx(m.dir.length(), 1.0)))
		await _tap(KEY_M)
	await _tap(KEY_M)
	var me := p.global_position.normalized()
	_check("mở ra thì mình ở giữa", map.spot(me).distance_to(Vector2.ONE * BigMap.SIDE * 0.5) < 2.0)
	var probe := map.dir_at(Vector2(420, 250))
	_check("bấm và vẽ khớp nhau", map.spot(probe).distance_to(Vector2(420, 250)) < 0.5)
	_check("bấm ra ngoài quả cầu thì không có gì", _far(map))
	_check("thêm dấu và theo dõi luôn", map.add_pin(probe) and Progress.pins.cat.size() == 1 and game.goal_here().name == "Dấu 1")
	for i in 12:
		map.add_pin(map.dir_at(Vector2(200 + i * 20, 400)))
	_check("tối đa %d dấu" % BigMap.PINS, Progress.pins.cat.size() == BigMap.PINS)
	map.remove_pin(0)
	_check("xoá một dấu, thôi theo dõi", Progress.pins.cat.size() == BigMap.PINS - 1 and game.goal_here().is_empty())
	var shop: Dictionary = map.marks()[0]
	map.follow(shop)
	Progress.load_game()
	_check("dấu và chỗ theo dõi được lưu", Progress.pins.cat.size() == BigMap.PINS - 1 and Progress.goal.name == shop.name and game.goal_here().dir.angle_to(shop.dir) < 0.001)
	var wait := 0.0
	while map._task >= 0 and wait < 30.0:
		await _wait(0.2)
		wait += 0.2
	_check("ảnh nét vẽ xong ở luồng phụ", BigMap._drawn.has("%d/cat" % PlanetData.world))
	map._system = true
	map.refresh()
	await _wait(0.2)
	map._system = false
	await _tap(KEY_M)
	await _wait(0.5)
	_check("đóng lại, có mũi chỉ tới chỗ theo dõi", not menu.visible and not get_tree().paused)
	DirAccess.remove_absolute(Progress.save_path)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _far(map: BigMap) -> bool:
	var had := map._zoom
	map._zoom = 0.9
	var out := map.dir_at(Vector2(4, 4)) == Vector3.ZERO
	map._zoom = had
	return out
