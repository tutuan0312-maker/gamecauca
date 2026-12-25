extends "res://Tests/Checks.gd"
## Thành tựu, nhật ký, sổ tay, tên riêng: godot --headless --fixed-fps 60 --path . res://Tests/BookChecks.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.save_path = "user://test_book.json"
	Progress.clear()
	Progress.glove = false
	Chronicle.forced = true
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(0.5)
	_check("mới vào: chưa có thành tựu, chưa có trang nào", Progress.feats.is_empty() and Tales.count() == 0 and Feats.LIST.size() == 11 and Tales.PAGES.size() == 11)
	Progress.find_glove()
	_check("câu được găng thì có trang đầu", Tales.has("gang") and "trang_gang" in Progress.feats)
	var gemi := Progress.gemi
	Progress.add_catch(FishCatalog.fish("ca_bong"), 30.0)
	_check("con cá đầu tiên: có thành tựu, +20 gemi", "first" in Progress.feats and Progress.gemi == gemi + 20)
	Progress.add_catch(FishCatalog.fish("ca_bong"), 30.0)
	_check("không trao hai lần", Progress.gemi == gemi + 20)
	await _wait(0.3)
	_check("thẻ báo đang hiện", game.chronicle._card.visible)
	Progress.note("clean")
	Progress.add_catch(FishCatalog.fish("ca_sau"), 455.0)
	_check("bốn sao, không trượt nốt nào, trên 500 kg", ["clean", "star", "heavy"].all(func(id: String) -> bool: return id in Progress.feats))
	game.enter(Planet.create("bun"))
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(2.5)
	_check("lần đầu tới Mudgrave có câu dẫn", Progress.tally.has("tham_bun"))
	Progress.catches.ca_bong.count = 99
	for f in FishCatalog.FISH:
		Progress.add_catch(f, f.size.x)
	for d in PlanetData.ALL:
		Progress.zones[d.id] = 1
		Progress.secrets[d.id] = {done = true}
		Progress.note("photo_" + d.id)
	_check("bảy hành tinh chưa đủ cho Smile, Planet!", "photos" not in Progress.feats)
	Progress.note("photo_cuoi")
	_check("có trang thứ chín khi đủ bảy huy hiệu, chưa có trang cuối", Tales.count() == 9 and not Tales.has("cuoi"))
	Progress.add_catch(FishCatalog.LAST, 505.0)
	_check("có trang cuối, chưa có trang công thức", Tales.count() == 10 and not Tales.has("kho") and "family" not in Progress.feats)
	for i in Tales.RECIPE.size():
		Progress.friends[Tales.RECIPE[i]] = VillageData.LEVELS[-1]
		Progress.changed.emit()
		var text := Tales.words(Tales.PAGES[-1])
		_check("thân với %d làng: đọc được đúng %d dòng" % [i + 1, i + 1], text.count("…") == 6 - i and text.contains(VillageData.PLACES[Tales.RECIPE[i]].note) and text.contains(Tales.WHOLE) == (i == 6))
	_check("đủ mười một thành tựu, đủ mười một trang", Feats.LIST.all(func(f: Dictionary) -> bool: return f.id in Progress.feats) and Tales.count() == 11)
	var had := Progress.feats.duplicate()
	Progress.save_game()
	Progress.load_game()
	_check("thành tựu được lưu", Progress.feats == had)
	await _wait(1.0)
	var menu := game.get_node("PauseMenu")
	await _tap(KEY_J)
	var book: Journal = menu.get_node("%Journal")
	for part: Array in Journal.PARTS:
		book.open_part(part[0])
		await _wait(0.1)
		_check("sổ tay mở mục %s" % part[2], book.part == part[0] and book.get_child_count() >= 4 and book.back.has_focus())
	await _tap(KEY_J)
	for page in Handbook.PLANETS:
		_check("%s: vòng cấp %d đúng như sổ ghi" % [FishCatalog.planet(page.id).name, page.stay], _stay(page.id) == page.stay)
	for d in PlanetData.ALL:
		_check("%s: tên trong hai bảng khớp nhau" % d.name, FishCatalog.planet(d.id).name == d.name and FishCatalog.planet(d.id).kind != "")
	DirAccess.remove_absolute(Progress.save_path)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Vòng thấp nhất chịu được cả nóng nhất lẫn lạnh nhất, tính từ công thức thật.
func _stay(id: String) -> int:
	var t: Array = PlanetData.find(id).temp
	for level in Rules.RINGS.size():
		var goals := [Rules.body_goal(t[0], Rules.RINGS[level].block), Rules.body_goal(t[1], Rules.RINGS[level].block)]
		if goals.min() >= Rules.COLD and goals.max() <= Rules.HOT:
			return level + 1
	return 0
