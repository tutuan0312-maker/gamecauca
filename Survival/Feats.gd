class_name Feats
extends RefCounted
## Mười một thành tựu. Tiến độ tính thẳng từ những gì đã lưu trong Progress, nên thế giới cũ cũng được tính.

const LIST: Array[Dictionary] = [
	{id = "first", name = "First Nibble", text = "Câu được con cá đầu tiên", icon = "rod", goal = 1, gemi = 20},
	{id = "clean", name = "Not a Whisker Wrong", text = "Thắng một trận giằng co mà không trượt nốt nào", icon = "tick", goal = 1, gemi = 50},
	{id = "star", name = "Four-Star Supper", text = "Câu được một loài bốn sao", icon = "best", goal = 1, gemi = 80},
	{id = "heavy", name = "Bigger Than the Boat", text = "Câu được một con nặng hơn 500 kg", icon = "up", goal = 1, gemi = 120},
	{id = "hundred", name = "The Hundred-Fish Club", text = "Câu đủ 100 con cá", icon = "bag", goal = 100, gemi = 150},
	{id = "photos", name = "Smile, Planet!", text = "Chụp ảnh ở cả tám hành tinh", icon = "camera", goal = 8, gemi = 100},
	{id = "zones", name = "Danger Is My Hobby", text = "Mở rương ở cả bảy khu khó", icon = "flag", goal = 7, gemi = 200},
	{id = "secrets", name = "Curiosity Fed the Cat", text = "Khám phá cả bảy bí mật", icon = "eye", goal = 7, gemi = 200},
	{id = "family", name = "A Seat at Every Table", text = "Thành người nhà ở cả bảy ngôi làng", icon = "village", goal = 7, gemi = 250},
	{id = "badges", name = "Seven for the Glove", text = "Có đủ bảy huy hiệu", icon = "planet", goal = 7, gemi = 200},
	{id = "last", name = "One Last Light", text = "Gặp Lastlight ở Hush", icon = "gem", goal = 1, gemi = 300},
]
const HEAVY := 500.0


## Đã làm được bao nhiêu phần của một thành tựu.
static func done(id: String) -> int:
	match id:
		"first":
			return mini(Progress.fish_total(), 1)
		"clean":
			return mini(int(Progress.tally.get("clean", 0)), 1)
		"star":
			return int(FishCatalog.FISH.any(func(f: Dictionary) -> bool: return f.level == 4 and Progress.catches.has(f.id)))
		"heavy":
			return int(Progress.catches.keys().any(func(k: String) -> bool: return FishCatalog.kilos(Progress.catches[k].best) >= HEAVY))
		"hundred":
			return Progress.fish_total()
		"photos":
			return PlanetData.ALL.filter(func(d: Dictionary) -> bool: return Progress.tally.has("photo_" + d.id)).size() + int(Progress.tally.has("photo_cuoi"))
		"zones":
			return Progress.zones.size()
		"secrets":
			return Progress.secrets_done()
		"family":
			return VillageData.families()
		"badges":
			return Progress.badges.size()
	return int(Progress.catches.has(FishCatalog.LAST.id))


## Các thành tựu vừa đủ điều kiện mà chưa trao.
static func fresh() -> Array[Dictionary]:
	return LIST.filter(func(f: Dictionary) -> bool: return f.id not in Progress.feats and done(f.id) >= f.goal)
