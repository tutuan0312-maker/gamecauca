extends Node
## Autoload "Progress": mọi thứ được lưu của một thế giới: chế độ chơi, cá, ngọc, huy hiệu, máu, vật phẩm, gemi.

signal changed

var save_path := "user://save.json"
var catches := {}  ## id cá -> { count, best }
var gems := {}     ## id cá -> số ngọc của loài đó
var badges: Array = []
var mode := "normal"      ## xem Rules.MODES
var keep := true          ## chế độ Trung bình: chết có giữ đồ không
var hp := 100.0
var gemi := 0
var items := {}           ## id vật phẩm -> số lượng, xem Rules.ITEMS
var ring_level := 1       ## cấp vòng điều nhiệt 1-5
var warmth := 38.0        ## thân nhiệt, độ C, xem Rules.NORMAL
var inlay: Array = []     ## id các loài cá có ngọc đang khảm trên vòng, xem Survival/Perks.gd
var chests := {}          ## id hành tinh -> lúc mở rương gần nhất, giây theo đồng hồ máy
var tally := {}           ## đếm những việc lặt vặt đã làm (vuốt ve thú, chụp ảnh...), dùng cho thành tựu
var zones := {}           ## id hành tinh -> số lần đã mở rương ở khu khó
var secrets := {}         ## id hành tinh -> {read, done, ...}: kịch bản ẩn, xem Secrets/Secret.gd
var looks := {}           ## loại trang phục -> món đang mặc, xem Survival/Looks.gd
var glove := false        ## đã câu được chiếc găng bảy ổ
var taught := false       ## đã xong hoặc bỏ qua hướng dẫn cho người mới, xem UI/Lesson.gd
var leaps := {}           ## id hành tinh -> cú nhảy xa nhất, mét (không tính khi bật đai), xem UI/GravityBar.gd
var won := false          ## đã xem màn hình chiến thắng
var intro := false        ## đã xem phim mở đầu
var feats: Array = []     ## thành tựu đã trao và các trang nhật ký đã báo, xem Survival/Feats.gd, Tales.gd
var pins := {}            ## id hành tinh -> các dấu tự đặt trên bản đồ lớn, mỗi dấu là hướng [x, y, z]
var goal := {}            ## chỗ đang theo dõi: {planet, name, at}, xem UI/BigMap.gd
var drop := {}            ## túi đồ rơi khi chết: {planet, at, gems, gemi}

## Đang chạy một bài kiểm tra trong Tests/: dùng file lưu riêng để không đụng lượt chơi thật.
var testing := false


func _ready() -> void:
	testing = Worlds.folder != "user://"
	Film.on = not testing
	save_path = Worlds.first
	load_game()


## Ghi nhận một con cá. Trả về {is_new, is_record, badge}.
func add_catch(fish: Dictionary, size_cm: float) -> Dictionary:
	var old: Dictionary = catches.get(fish.id, {count = 0, best = 0.0})
	var result := {is_new = old.count == 0, is_record = old.count > 0 and size_cm > old.best, badge = false}
	catches[fish.id] = {count = old.count + 1, best = maxf(old.best, size_cm)}
	result.boss = fish.size.y > fish.size.x and inverse_lerp(fish.size.x, fish.size.y, size_cm) >= FishCatalog.BOSS
	gems[fish.id] = gem_count(fish.id) + (2 if result.boss else 1)
	if fish.id == FishCatalog.LAST.id:
		secrets[fish.planet] = {done = true}
		Looks.wear(fish.planet)
	elif fish.planet not in badges and caught_kinds(fish.planet) == FishCatalog.fish_of(fish.planet).size():
		badges.append(fish.planet)
		result.badge = true
	save_game()
	changed.emit()
	return result


## Ghi lại một việc vừa làm.
func note(what: String) -> void:
	tally[what] = int(tally.get(what, 0)) + 1
	changed.emit()


## Lần câu đầu tiên luôn được chiếc găng.
func find_glove() -> Dictionary:
	glove = true
	save_game()
	changed.emit()
	return {is_new = true, is_record = false, badge = false}


func gem_count(fish_id: String) -> int:
	return int(gems.get(fish_id, 0))


## Tổng số cá đã câu được, mọi loài.
func fish_total() -> int:
	var sum := 0
	for id: String in catches:
		sum += int(catches[id].count)
	return sum


## Đã khám phá xong mấy kịch bản ẩn (không tính hành tinh thứ Tám).
func secrets_done() -> int:
	return Secret.INFO.keys().filter(func(id: String) -> bool: return secrets.get(id, {}).get("done", false)).size()


## Đủ bảy huy hiệu thì hành tinh thứ Tám hiện ra. Các bí mật chỉ là phần thêm.
func eighth_open() -> bool:
	return badges.size() >= FishCatalog.PLANETS.size() or catches.has(FishCatalog.LAST.id)


func item_count(id: String) -> int:
	return int(items.get(id, 0))


func caught_kinds(planet_id: String) -> int:
	return FishCatalog.fish_of(planet_id).filter(func(f: Dictionary) -> bool: return catches.has(f.id)).size()


func clear() -> void:
	catches = {}
	gems = {}
	badges = []
	mode = "normal"
	keep = true
	hp = 100.0
	gemi = 0
	items = {health = 2, thermo = 1}
	ring_level = 1
	warmth = 38.0
	inlay = []
	drop = {}
	pins = {}
	goal = {}
	zones = {}
	chests = {}
	tally = {}
	feats = []
	secrets = {}
	looks = {}
	won = false
	intro = false
	glove = testing  # bài kiểm tra nào cần thì tự tắt
	taught = testing
	leaps = {}
	changed.emit()


## Chơi lại từ đầu ở đúng thế giới này, giữ nguyên chế độ chơi (bảng admin).
func reset() -> void:
	var kind := mode
	var kept := keep
	clear()
	mode = kind
	keep = kept
	save_game()


func save_game() -> void:
	# Ghi ra file tạm trước, để mất điện giữa chừng không hỏng file lưu cũ.
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Không lưu được game: " + error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({version = 3, mode = mode, keep = keep, catches = catches, gems = gems, badges = badges,
		hp = hp, gemi = gemi, items = items, ring_level = ring_level, warmth = warmth, inlay = inlay, drop = drop, pins = pins, goal = goal, zones = zones, chests = chests, tally = tally, feats = feats, secrets = secrets, looks = looks, won = won, intro = intro, glove = glove, taught = taught, leaps = leaps}, "\t"))
	f.close()
	DirAccess.rename_absolute(tmp, save_path)


func load_game() -> void:
	clear()
	if not FileAccess.file_exists(save_path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if data is not Dictionary:
		push_warning("File lưu bị hỏng, bắt đầu lại từ đầu")
		DirAccess.copy_absolute(save_path, save_path + ".hong")
		return
	catches = data.get("catches", {})
	if data.has("gems"):
		gems = data.gems
	else:
		# File lưu cũ chỉ đếm ngọc chung; mỗi con đã câu cho đúng một viên nên chia lại được.
		for id: String in catches:
			gems[id] = int(catches[id].count)
	badges = data.get("badges", [])
	mode = data.get("mode", mode)
	if not Rules.MODES.has(mode):
		mode = "normal"
	keep = data.get("keep", keep)
	hp = data.get("hp", hp)
	gemi = int(data.get("gemi", gemi))
	items = data.get("items", items)
	ring_level = clampi(int(data.get("ring_level", ring_level)), 1, Rules.RINGS.size())
	warmth = data.get("warmth", warmth)
	inlay = data.get("inlay", [])
	drop = data.get("drop", drop)
	pins = data.get("pins", {})
	goal = data.get("goal", {})
	zones = data.get("zones", zones)
	chests = data.get("chests", chests)
	tally = data.get("tally", tally)
	feats = data.get("feats", [])
	secrets = data.get("secrets", secrets)
	looks = data.get("looks", looks)
	won = data.get("won", won)
	intro = data.get("intro", not catches.is_empty())  # lượt chơi có từ trước thì không chiếu lại
	glove = data.get("glove", not catches.is_empty())
	taught = data.get("taught", not catches.is_empty())
	leaps = data.get("leaps", leaps)
	changed.emit()
