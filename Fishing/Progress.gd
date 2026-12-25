extends Node
## Autoload "Progress": mọi thứ được lưu của một thế giới: chế độ chơi, cá, ngọc, huy hiệu, máu, vật phẩm, gemi.

signal changed

const SLOTS := 9        ## số ô mang theo người
const GEMS := 10        ## mỗi ô chứa được mấy viên ngọc cùng loại
const FLASKS := 5       ## hoặc mấy bình thuốc cùng loại

var save_path := "user://save.json"
var catches := {}  ## id cá -> { count, best }
var gems := {}     ## id cá -> số ngọc của loài đó đang mang theo
var bar: Array = []       ## chín ô mang theo: id ngọc hay id thuốc, "" là ô trống. Số lượng nằm ở gems và items, xem slots()
var store := {gems = {}, items = {}}  ## rương cạnh cửa hàng ở Verdant, chứa bao nhiêu cũng được
var badges: Array = []
var mode := "normal"      ## xem Rules.MODES
var keep := true          ## chế độ Trung bình: chết có giữ đồ không
var hp := 100.0
var gemi := 0
var items := {}           ## id vật phẩm -> số lượng đang mang theo, xem Rules.ITEMS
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
var drop := {}            ## túi đồ rơi khi chết: {planet, at, gems, gemi, items, parcel}
var quest := {}           ## việc đang nhận: {id, n: đã xong mấy phần, ...}, xem Village/Errands.gd
var friends := {}         ## id hành tinh -> số việc đã làm cho làng ở đó
var rests := {}           ## id dân làng -> lúc xong việc gần nhất, giây theo đồng hồ máy
var done_jobs := {}       ## id nhiệm vụ -> số lần đã làm
var seen := {}            ## id hành tinh -> những nơi đã tới: -1 là làng, 0 trở đi là điểm nhỏ, xem Village/Village.gd

var at_home := false      ## đang ở Verdant: cửa hàng và khảm ngọc dùng được cả đồ trong rương
var moved := 0            ## vừa đọc file lưu cũ: bấy nhiêu món dư đã được chuyển vào rương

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
	result.gems = 2 if result.boss else 1
	# Túi đầy thì phần dư nằm ngoài, thẻ cá cho đổi lấy một ô; riêng Ngọc Thế Giới thì vào rương.
	result.left = 0
	if fish.id == FishCatalog.LAST.id:
		give(fish.id, result.gems)
	else:
		result.left = add(fish.id, result.gems)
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


# ---------------------------------------------------------------- chín ô mang theo và rương

func _bag(id: String) -> Dictionary:
	return items if Rules.ITEMS.has(id) or id == VillageData.PARCEL else gems


func _chest(id: String) -> Dictionary:
	return store.items if Rules.ITEMS.has(id) else store.gems


func _put(home: Dictionary, id: String, n: int) -> void:
	if n > 0:
		home[id] = n
	else:
		home.erase(id)


## Một ô chứa được mấy món loại này.
func stack_of(id: String) -> int:
	if id == VillageData.PARCEL:
		return 1
	return FLASKS if Rules.ITEMS.has(id) else GEMS


## Đang mang theo bao nhiêu.
func count(id: String) -> int:
	return int(_bag(id).get(id, 0))


## Trong rương có bao nhiêu.
func stored(id: String) -> int:
	return int(_chest(id).get(id, 0))


## Dùng được bao nhiêu ở đây: ở Verdant thì tính cả rương.
func stock(id: String) -> int:
	return count(id) + (stored(id) if at_home else 0)


## Xếp lại các ô cho khớp với số món đang có, ô nào đang ở đâu thì ở yên đó. Không đủ ô thì phần dư vào rương.
## Trả về số món đã vào rương.
func tidy() -> int:
	bar.resize(SLOTS)
	var need := {}
	for id: String in items.keys() + gems.keys():
		if count(id) > 0:
			need[id] = ceili(float(count(id)) / stack_of(id))
	for i in SLOTS:
		var id: String = bar[i] if bar[i] is String else ""
		bar[i] = id if int(need.get(id, 0)) > 0 else ""
		if bar[i] != "":
			need[id] -= 1
	var out := 0
	for id: String in need:
		while need[id] > 0 and bar.has(""):
			bar[bar.find("")] = id
			need[id] -= 1
		if need[id] > 0:
			var fits := bar.count(id) * stack_of(id)
			out += count(id) - fits
			_put(_chest(id), id, stored(id) + count(id) - fits)
			_put(_bag(id), id, fits)
	return out


## Chín ô để vẽ và chọn: {id, n}, ô trống là {}.
func slots() -> Array[Dictionary]:
	tidy()
	var left := {}
	var list: Array[Dictionary] = []
	for id: String in bar:
		if id == "":
			list.append({})
			continue
		var n := mini(int(left.get(id, count(id))), stack_of(id))
		left[id] = int(left.get(id, count(id))) - n
		list.append({id = id, n = n})
	return list


## Còn nhét thêm được mấy món loại này.
func room(id: String) -> int:
	tidy()
	return (bar.count("") + bar.count(id)) * stack_of(id) - count(id)


## Bỏ vào túi, trả về số món không còn chỗ.
func add(id: String, n: int) -> int:
	var fits := clampi(room(id), 0, n)
	_put(_bag(id), id, count(id) + fits)
	tidy()
	return n - fits


## Bỏ vào túi, hết chỗ thì phần dư vào rương. Trả về số món đã vào rương.
func give(id: String, n: int) -> int:
	var left := add(id, n)
	_put(_chest(id), id, stored(id) + left)
	return left


## Lấy ra để dùng hay bán: trong túi trước, ở Verdant thì lấy tiếp trong rương. Không đủ thì không lấy gì.
func take(id: String, n: int) -> bool:
	if stock(id) < n:
		return false
	var own := mini(count(id), n)
	_put(_bag(id), id, count(id) - own)
	_put(_chest(id), id, stored(id) - (n - own))
	tidy()
	return true


## Bỏ hẳn một ô.
func throw_slot(i: int) -> void:
	var one := slots()[i]
	if not one.is_empty():
		bar[i] = ""
		_put(_bag(one.id), one.id, count(one.id) - one.n)
		tidy()


## Cất một ô vào rương.
func put_away(i: int) -> void:
	var one := slots()[i]
	if not one.is_empty() and one.id != VillageData.PARCEL:
		_put(_chest(one.id), one.id, stored(one.id) + one.n)
		throw_slot(i)


## Lấy từ rương ra nhiều nhất một ô. Trả về số món lấy được.
func fetch(id: String) -> int:
	var n := mini(stored(id), stack_of(id))
	var got := n - add(id, n)
	_put(_chest(id), id, stored(id) - got)
	return got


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
	bar = []
	store = {gems = {}, items = {}}
	moved = 0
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
	quest = {}
	friends = {}
	rests = {}
	done_jobs = {}
	seen = {}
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
	tidy()
	# Ghi ra file tạm trước, để mất điện giữa chừng không hỏng file lưu cũ.
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Không lưu được game: " + error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({version = 4, mode = mode, keep = keep, catches = catches, gems = gems, bar = bar, store = store, badges = badges,
		hp = hp, gemi = gemi, items = items, ring_level = ring_level, warmth = warmth, inlay = inlay, drop = drop, pins = pins, goal = goal, zones = zones, chests = chests, tally = tally, feats = feats, secrets = secrets, looks = looks, won = won, intro = intro, glove = glove, taught = taught, leaps = leaps,
		quest = quest, friends = friends, rests = rests, done_jobs = done_jobs, seen = seen}, "\t", false))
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
	quest = data.get("quest", {})
	friends = data.get("friends", {})
	rests = data.get("rests", {})
	done_jobs = data.get("done_jobs", {})
	seen = data.get("seen", {})
	bar = data.get("bar", [])
	var kept: Dictionary = data.get("store", {})
	store = {gems = kept.get("gems", {}), items = kept.get("items", {})}
	if int(data.get("version", 0)) < 4:
		# Trước bản 1.1 túi không giới hạn. Giữ một bản sao file cũ rồi chuyển phần dư vào rương, không mất viên nào.
		DirAccess.copy_absolute(save_path, save_path + ".truoc_1_1")
	moved = tidy()
	changed.emit()
