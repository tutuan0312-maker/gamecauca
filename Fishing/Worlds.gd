class_name Worlds
extends RefCounted
## Danh sách thế giới (mỗi thế giới là một lượt chơi: địa hình riêng, sổ cá và túi ngọc riêng).
## Thế giới số 0 dùng file lưu có từ trước, nên lượt chơi cũ luôn được giữ.

static var folder := "user://"         ## nơi để mọi file lưu
static var path := "user://worlds.json"
static var first := "user://save.json"  ## file lưu của thế giới số 0
static var _list: Array = []
static var _loaded := ""


## Đang chạy một bài trong Tests/: mọi file lưu và tuỳ chọn nằm ở một thư mục riêng, không bao giờ chạm vào lượt chơi thật.
static func isolate() -> bool:
	for arg in OS.get_cmdline_args():
		if "Tests/" in arg:
			folder = "user://tests/%d/" % OS.get_process_id()
			DirAccess.make_dir_recursive_absolute(folder)
			for old in DirAccess.get_files_at(folder):
				DirAccess.remove_absolute(folder + old)  # máy có thể cấp lại đúng số tiến trình của một lần thử trước
			path = folder + "worlds.json"
			first = folder + "save.json"
			return true
	return false


static func all() -> Array:
	if _loaded != path:
		_loaded = path
		_list = []
		if FileAccess.file_exists(path):
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary:
				_list = data.get("worlds", [])
			else:
				DirAccess.copy_absolute(path, path + ".hong")
		if _list.is_empty():
			_list = [{id = 0, name = "Thế giới 1", seed = 0}]
	return _list


static func find(id: int) -> Dictionary:
	for w: Dictionary in all():
		if int(w.id) == id:
			return w
	return all()[0]


static func save_file(id: int) -> String:
	return first if id == 0 else folder + "world_%d.json" % id


## Tạo thế giới mới với địa hình ngẫu nhiên. Vị trí các hành tinh trong hệ sao không đổi.
static func create(name: String, mode := "normal", keep := true) -> Dictionary:
	var next := 0
	for w: Dictionary in all():
		next = maxi(next, int(w.id) + 1)
	while FileAccess.file_exists(save_file(next)):
		next += 1  # không bao giờ ghi đè một file lưu đang có
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var made := {id = next, name = name.strip_edges() if name.strip_edges() != "" else "Thế giới %d" % (next + 1), seed = rng.randi_range(1, 999999)}
	_list.append(made)
	_store()
	var save := FileAccess.open(save_file(next), FileAccess.WRITE)
	if save:
		save.store_string(JSON.stringify({version = 3, mode = mode, keep = keep}))
	return made


static func _store() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({version = 1, worlds = _list}, "\t"))
	else:
		push_warning("Không lưu được danh sách thế giới: " + error_string(FileAccess.get_open_error()))


## Xoá một thế giới. File lưu được đưa vào Thùng rác của máy nên lỡ tay vẫn lấy lại được.
## Trả về false nếu không xoá được; khi đó thế giới vẫn còn nguyên trong danh sách.
static func remove(id: int) -> bool:
	var file := save_file(id)
	if FileAccess.file_exists(file):
		var error := DirAccess.remove_absolute(file) if folder != "user://" else OS.move_to_trash(ProjectSettings.globalize_path(file))
		if error != OK:
			return false
	_list = all().filter(func(w: Dictionary) -> bool: return int(w.id) != id)
	if _list.is_empty():
		_list = [{id = 0, name = "Thế giới 1", seed = 0}]
	_store()
	return true


## Chọn thế giới sẽ chơi: đặt hạt giống địa hình và mở đúng file lưu.
static func open(id: int) -> void:
	var w := find(id)
	PlanetData.world = int(w.seed)
	Progress.save_path = save_file(int(w.id))
	Progress.load_game()


## Vài chữ tóm tắt tiến độ của một thế giới, không làm thay đổi lượt đang mở.
static func summary(id: int) -> String:
	var file := save_file(id)
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
	if data is not Dictionary:
		return "Trung bình   ·   chưa câu con nào"
	var fish := 0
	for c: Dictionary in data.get("catches", {}).values():
		fish += int(c.count)
	return "%s   ·   %d / 7 huy hiệu   ·   đã câu %d con" % [Rules.MODES.get(data.get("mode", "normal"), Rules.MODES.normal).name, data.get("badges", []).size(), fish]
