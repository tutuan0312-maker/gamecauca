extends "res://Tests/Checks.gd"
## Màn hình mở đầu và các thế giới mới: godot --headless --path . res://Tests/WorldChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	var worlds_before := FileAccess.get_file_as_string("user://worlds.json") if FileAccess.file_exists("user://worlds.json") else ""
	Settings.path = "user://test_settings.cfg"
	Worlds.path = "user://test_worlds.json"
	Settings.world = 0

	var title: Node = load("res://UI/Title.tscn").instantiate()
	add_child(title)
	await _wait(0.3)
	var box: VBoxContainer = title._box
	_check("màn hình đầu có Chơi, Thế giới mới, hai kiểu màn hình", box.get_node_or_null("Play") != null and box.get_node_or_null("New") != null and title._full.text == "Toàn màn hình" and title._window.text == "Cửa sổ")
	title._full.pressed.emit()
	_check("chọn toàn màn hình thì được nhớ lại", Settings.fullscreen and ConfigFile.new().load(Settings.path) == OK)
	title._window.pressed.emit()
	_check("chọn cửa sổ", not Settings.fullscreen)
	title.show_new()
	_check("trang tạo thế giới có ô đặt tên", box.get_node_or_null("NameEdit") != null and box.get_node_or_null("Make") != null)
	var made := Worlds.create("Thử")
	var again := Worlds.create("Thử 2")
	_check("mỗi thế giới một số và một địa hình riêng", made.id != again.id and made.id != 0 and made.seed != again.seed and Worlds.save_file(made.id) != Worlds.save_file(0))
	var hard := Worlds.create("Thử 3", "hard", false)
	Worlds.open(hard.id)
	_check("thế giới mới nhớ chế độ chơi đã chọn", Progress.mode == "hard" and not Progress.keep and Worlds.summary(hard.id).begins_with("Khó"))
	DirAccess.remove_absolute(Worlds.save_file(hard.id))
	Worlds.open(made.id)
	_check("thế giới mới bắt đầu với sổ cá trống", Progress.catches.is_empty() and Progress.save_path == Worlds.save_file(made.id))
	var gone := Worlds.create("Xoá thử")
	var count := Worlds.all().size()
	_check("xoá một thế giới: mất file lưu và mất tên trong danh sách, các thế giới khác còn nguyên", Worlds.remove(gone.id) and not FileAccess.file_exists(Worlds.save_file(gone.id)) and Worlds.all().size() == count - 1 and Worlds.find(made.id).name == "Thử")
	Worlds._loaded = ""
	_check("mở lại game vẫn không còn thế giới đã xoá", Worlds.all().all(func(w: Dictionary) -> bool: return int(w.id) != int(gone.id)))
	Worlds.open(0)
	_check("lượt cũ mở lại được", Progress.save_path == Worlds.save_file(0) and PlanetData.world == 0)
	title.show_list()
	title.queue_free()

	# Địa hình của nhiều thế giới ngẫu nhiên: chỗ xuất phát khô, phẳng; Verdant có suối và đủ đảo.
	var base := _heights()
	var orbits := PlanetData.ALL.map(func(d: Dictionary) -> Vector3: return PlanetData.orbit_position(d, 100.0))
	var arg := OS.get_cmdline_user_args()
	var first := int(arg[0]) if arg.size() > 0 else 1
	for w in range(first, first + 2):
		PlanetData.world = (w * 104729) % 999983
		var same := orbits == PlanetData.ALL.map(func(d: Dictionary) -> Vector3: return PlanetData.orbit_position(d, 100.0))
		var differs := 0.0
		var now := _heights()
		for i in base.size():
			differs += absf(base[i] - now[i]) / base.size()
		_check("thế giới %d: địa hình khác (lệch trung bình %.1f m), quỹ đạo giữ nguyên" % [PlanetData.world, differs], differs > 1.0 and same)
		for d in PlanetData.ALL:
			var pl := Planet.create(d.id)
			var s := pl.spawn_dir
			var ok := pl.shape.liquid_depth(s) <= 0.0 and pl.shape.normal(s).dot(s) > 0.9
			var extra := ""
			if d.id == "goc":
				ok = ok and pl.shape.river.size() > 20 and pl.islands.size() == 6
				var far := pl.shop_dir.distance_to(s) * pl.radius
				ok = ok and far > 13.0 and pl.shape.liquid_depth(pl.shop_dir) <= 0.0 and pl.shape.normal(pl.shop_dir).dot(pl.shop_dir) > 0.9
				extra = ", suối %d điểm, %d đảo, cửa hàng cách %.0f m" % [pl.shape.river.size(), pl.islands.size(), far]
			_check("  %s: xuất phát ở độ cao %.1f m%s" % [d.id, pl.shape.height(s), extra], ok)
			pl.free()
	await _many(first)
	PlanetData.world = 0
	for f in ["user://test_settings.cfg", "user://test_worlds.json", Worlds.save_file(made.id), Worlds.save_file(again.id)]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real and (FileAccess.get_file_as_string("user://worlds.json") if FileAccess.file_exists("user://worlds.json") else "") == worlds_before)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	get_tree().quit(failed)


## Thử nhanh nhiều thế giới: Verdant luôn có suối, mọi hành tinh có chỗ xuất phát khô và phẳng.
func _many(first: int) -> void:
	var bad: Array[String] = []
	var rivers := 99
	for w in range(first * 10, first * 10 + 6):
		PlanetData.world = (w * 7919 + 13) % 999983
		var got: Array = []
		got.resize(PlanetData.ALL.size())
		var job := func(i: int) -> void:
			var d := PlanetData.ALL[i]
			var pl := Planet.new()
			pl.data = d
			pl.radius = d.radius
			pl.shape = TerrainShape.new(d)
			var s := pl._find_spawn()
			got[i] = [d.id, pl.shape.liquid_depth(s), pl.shape.normal(s).dot(s), pl.shape.river.size()]
			pl.free()
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(job, got.size(), 3))
		for g: Array in got:
			if g[1] > 0.0 or g[2] < 0.9:
				bad.append("%s@%d" % [g[0], PlanetData.world])
			if g[0] == "goc":
				rivers = mini(rivers, g[3])
	_check("6 thế giới nữa: chỗ xuất phát khô, phẳng %s; suối ngắn nhất %d điểm" % [bad, rivers], bad.is_empty() and rivers > 20)


func _heights() -> Array[float]:
	var out: Array[float] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var shape := TerrainShape.new(PlanetData.find("goc"))
	for i in 400:
		out.append(shape.height(TerrainShape.random_dir(rng)))
	return out
