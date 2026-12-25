class_name Perks
extends RefCounted
## Khảm ngọc cá vào vòng điều nhiệt. Vòng có ba ổ, ổ thứ hai và thứ ba mở khi có 2 và 5 huy hiệu.
## Ngọc của mỗi hành tinh tăng một chỉ số, càng nhiều sao càng mạnh. Hai viên cùng chỉ số không cộng dồn.
## Tháo ra thì ngọc về lại túi, túi đầy thì vào rương. Ở Verdant khảm được cả ngọc trong rương.

const STATS := {
	"jet": {name = "Năng lượng đai", text = "Đai tên lửa đỡ tốn %d%% năng lượng", by = [5, 10, 15, 20, 20]},
	"run": {name = "Tốc độ chạy", text = "Chạy bộ nhanh hơn %d%%", by = [2, 4, 6, 8, 8]},
	"bite": {name = "Cá cắn nhanh", text = "Chờ cá cắn câu ít hơn %d%%", by = [5, 10, 15, 20, 20]},
	"hp": {name = "Máu tối đa", text = "Máu tối đa thêm %d", by = [5, 10, 15, 20, 20]},
	"rare": {name = "Cá nhiều sao", text = "Gặp cá nhiều sao thường hơn %d%%", by = [5, 10, 15, 20, 20]},
	"thermo": {name = "Chịu nóng lạnh", text = "Vòng chặn thêm %d%% nóng lạnh", by = [2, 4, 6, 8, 8]},
	"ward": {name = "Kháng hiệu ứng", text = "Choáng, gió, độc nhẹ bớt %d%%", by = [8, 15, 22, 30, 30]},
	"pull": {name = "Sức kéo", text = "Mỗi nốt đúng kéo mạnh hơn %d%%", by = [3, 4, 6, 8, 10]},
}
const HOMES := {"goc": "jet", "cat": "run", "nuoc": "bite", "bun": "hp", "bang": "rare", "lua": "thermo", "tau": "ward"}
## Những viên không theo hành tinh: ngọc của trời và sao giúp tay kéo khoẻ hơn.
const SKY: Array[String] = ["ca_trang", "ca_sao", "ca_cuc_quang", "ca_kiem", "ca_cuoi"]
const COST: Array[int] = [5, 4, 3, 1, 1]   ## cần mấy viên, theo số sao
const OPENS: Array[int] = [0, 2, 5]        ## ổ thứ mấy cần bao nhiêu huy hiệu


static func stat_of(f: Dictionary) -> String:
	return "pull" if f.id in SKY else HOMES[f.planet]


static func power_of(f: Dictionary) -> int:
	return STATS[stat_of(f)].by[f.level - 1]


static func about(f: Dictionary) -> String:
	return STATS[stat_of(f)].text % power_of(f)


static func cost(f: Dictionary) -> int:
	return COST[f.level - 1]


static func sockets() -> int:
	return OPENS.filter(func(n: int) -> bool: return Progress.badges.size() >= n).size()


## Giá trị một chỉ số đang có, 0 nếu không khảm viên nào.
static func value(stat: String) -> float:
	for id: String in Progress.inlay:
		var f := FishCatalog.fish(id)
		if not f.is_empty() and stat_of(f) == stat:
			return power_of(f)
	return 0.0


## Như value() nhưng tính thành phần của 1: 20% là 0.2.
static func share(stat: String) -> float:
	return value(stat) * 0.01


## Khảm một viên. Đang có viên cùng chỉ số thì thay viên đó. Trả về câu báo lỗi, "" là xong.
static func put(f: Dictionary) -> String:
	if f.id in Progress.inlay:
		return "Viên này đang khảm rồi"
	if Progress.stock(f.id) < cost(f):
		return "Cần %d viên %s, mới có %d" % [cost(f), f.gem.name, Progress.stock(f.id)]
	for id: String in Progress.inlay.duplicate():
		if stat_of(FishCatalog.fish(id)) == stat_of(f):
			_give_back(id)
	if Progress.inlay.size() >= sockets():
		return "Hết ổ trống. Bấm một viên đang khảm để tháo ra"
	Progress.take(f.id, cost(f))
	Progress.inlay.append(f.id)
	_done()
	return ""


## Khảm vào hoặc tháo ra theo ý người chơi. Trong khu khó thì không đổi được. Trả về câu báo lỗi, "" là xong.
static func change(game: SolarSystem, f: Dictionary, on: bool) -> String:
	if game.planet.zone.inside:
		return "Đang ở khu khó, ra ngoài rồi hãy đổi ngọc"
	if on:
		return put(f)
	take(f.id)
	return ""


static func take(id: String) -> void:
	_give_back(id)
	_done()


static func _give_back(id: String) -> void:
	Progress.inlay.erase(id)
	Progress.give(id, cost(FishCatalog.fish(id)))


static func _done() -> void:
	Progress.hp = minf(Progress.hp, Rules.max_hp())
	Progress.save_game()
	Progress.changed.emit()
