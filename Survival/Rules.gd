class_name Rules
extends RefCounted
## Bảng số của phần sinh tồn: chế độ chơi, vật phẩm, vòng điều nhiệt, giá ngọc. Chỉnh cân bằng ở đây.

## damage: nhân sát thương. wear: nhân tốc độ nóng lên, lạnh đi của cơ thể.
## life: nhân thời gian sống của mỗi nốt lúc giằng co. loss: trượt hết thì thanh kéo co tụt bao nhiêu.
## warn: khu khó và sâu cát báo trước đòn đánh bao nhiêu giây. hunt: thú dữ báo trước bao nhiêu giây. sell: nhân giá bán ngọc.
const MODES := {
	"easy": {name = "Dễ", damage = 0.4, wear = 0.5, life = 1.35, loss = 1.1, warn = 3.0, hunt = 2.2, sell = 1.0,
		note = "Sát thương nhẹ, nốt nhạc chậm, chết vẫn giữ đồ."},
	"normal": {name = "Trung bình", damage = 1.0, wear = 1.0, life = 1.1, loss = 1.4, warn = 2.0, hunt = 1.4, sell = 1.0,
		note = "Cân bằng. Tự chọn chết có giữ đồ hay không."},
	"hard": {name = "Khó", damage = 1.6, wear = 1.5, life = 0.92, loss = 1.6, warn = 1.2, hunt = 0.9, sell = 1.3,
		note = "Đau hơn, nốt nhạc nhanh hơn, chết thì rơi đồ. Bán ngọc được giá hơn."},
	"cheat": {name = "Cheat", damage = 1.0, wear = 1.0, life = 1.1, loss = 1.4, warn = 2.0, hunt = 1.4, sell = 1.0,
		note = "Bấm B mở bảng admin. Không đổi về chế độ thường được."},
}

const ITEMS := {
	"health": {name = "Bình máu", price = 30, gives = 50.0, color = "ff5a5f", note = "Hồi 50 máu"},
	"thermo": {name = "Thuốc điều nhiệt", price = 45, gives = 45.0, color = "5cc8ff", note = "Đưa thân nhiệt về 38 °C và giữ trong 45 giây"},
	"cloak": {name = "Thuốc che giấu", price = 40, gives = 45.0, color = "b79bff", note = "Thú dữ không thấy bạn trong 45 giây"},
}

## Vòng điều nhiệt cấp 1-5: chặn được bao nhiêu phần nóng và lạnh (hai chiều như nhau), và giá để lên cấp đó.
const RINGS: Array[Dictionary] = [
	{block = 0.15, price = 0},
	{block = 0.30, price = 150},
	{block = 0.45, price = 400},
	{block = 0.60, price = 900},
	{block = 0.75, price = 2000},
]
const BLOCK_MAX := 0.80  ## vòng cộng ngọc khảm cũng không chặn quá mức này

## Thân nhiệt của mèo, độ C. Ra ngoài khoảng COLD..HOT thì mất máu.
const NORMAL := 38.0
const HOT := 40.0
const COLD := 35.0
const COMFY := Vector2(8.0, 34.0)  ## trời trong khoảng này thì thân nhiệt giữ nguyên

const GEM_PRICE: Array[int] = [10, 25, 60, 150, 500]  ## theo số sao của cá

const ROD_COLOR := "e8793e"  ## màu cần câu mặc định, đổi được trong tủ đồ


static func now() -> Dictionary:
	return MODES[Progress.mode]


## Khu khó và sự kiện dồn dập thêm mấy bậc: Dễ 0, Trung bình 1, Khó 2.
static func crowd() -> int:
	return {"easy": 0, "hard": 2}.get(Progress.mode, 1)


static func block() -> float:
	return minf(RINGS[Progress.ring_level - 1].block + Perks.share("thermo"), BLOCK_MAX)


static func ring_text(level: int) -> String:
	return "chặn %d%% nóng lạnh" % roundi(RINGS[level - 1].block * 100.0)


## Đứng lâu ở nơi có nhiệt độ này thì thân nhiệt sẽ dừng ở đâu. Trời càng khắc nghiệt thì mỗi độ thêm càng bớt tác dụng.
static func body_goal(air: float, blocked: float) -> float:
	var over := maxf(air - COMFY.y, 0.0) + minf(air - COMFY.x, 0.0)
	var far := absf(over)
	if far > 40.0:
		far = 40.0 + 28.0 * log(1.0 + (far - 40.0) / 100.0)
	return NORMAL + signf(over) * far * (1.0 - blocked) * 0.125


## Các hành tinh mà vòng cấp này chịu được cả ngày lẫn đêm.
static func ring_good(level: int) -> String:
	var names: Array[String] = []
	for d in PlanetData.ALL:
		var ends := [body_goal(d.temp[0], RINGS[level - 1].block), body_goal(d.temp[1], RINGS[level - 1].block)]
		if ends.min() >= COLD and ends.max() <= HOT:
			names.append(FishCatalog.planet(d.id).name)
	return ", ".join(names)


static func max_hp() -> float:
	return 100.0 + Perks.value("hp")


static func gem_price(fish: Dictionary) -> int:
	return roundi(GEM_PRICE[fish.level - 1] * now().sell)


## Chết thì có giữ đồ không: Dễ và Cheat luôn giữ, Khó luôn rơi, Trung bình do người chơi chọn.
static func keeps_items() -> bool:
	return Progress.keep if Progress.mode == "normal" else Progress.mode != "hard"
