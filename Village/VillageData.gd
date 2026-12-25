class_name VillageData
extends RefCounted
## Gom bảng dữ liệu của các làng và những hàm tra cứu chung.
## Thêm làng cho một hành tinh: viết một file trong Village/Towns/ (xem Woolwick.gd) rồi thêm vào TOWNS và GIFTS.
##
## PLACE: toạ độ `at` tính bằng mét trong làng: x sang phải, y ra sau, cổng ở phía y âm.
##   works: {form: tên hình trong draw(), at, r: bán kính chiếm đất, face: quay mặt về đâu, mặc định là tâm làng, counter: người bán đứng sau quầy này}
##   spots: điểm nhỏ rải quanh hành tinh. near: không xa làng quá chừng này mét, dành cho chỗ có người nhận hàng.
##   tone: màu nền đất. trees, flowers: cây và hoa trồng quanh làng (tên trong Props.gd). plain: không lát đường.
##   decks: sàn gỗ hoặc bè {a, b, half}, làng nào có thì cả làng đứng trên sàn cao `high` mét so với mặt nước, xem Walkways.gd.
##   nodes, links: chỗ dân làng đi lại trên sàn; `day` và `night` của họ phải trùng một nút.
##   note: mảnh giấy bà để lại, ghép đủ bảy làng thành công thức nồi cá kho, xem Survival/Tales.gd.
## FOLK: keeper: người bán, đứng sau quầy cả ngày lẫn đêm. job: có giao việc. day: những chỗ hay lui tới ban ngày. night: chỗ đứng khi trời tối.
##   guest: câu nói khi có khách nằm lên giường nhà mình.
##   spot: ở điểm nhỏ thứ mấy, không ở làng. says: lời nói theo độ thân 0, 1, 2, 3.
## JOBS: by: ai giao. level: độ thân tối thiểu. gemi, gift: thưởng. title: dòng hiện trên màn hình.
##   fish: loài và số con, hoặc nặng hơn mấy kg. gather: nhặt mấy món. deliver: mang gói hàng tới ai.
##   photo: chụp thứ gì. zone: vượt khu khó của hành tinh nào. ride: cưỡi thú trọn quãng ở hành tinh nào.

const TOWNS := {
	"goc": preload("res://Village/Towns/Woolwick.gd"),
	"bang": preload("res://Village/Towns/Huddlestead.gd"),
	"cat": preload("res://Village/Towns/Sunbarrow.gd"),
	"bun": preload("res://Village/Towns/Lanternstilt.gd"),
	"tau": preload("res://Village/Towns/Patchwork.gd"),
	"lua": preload("res://Village/Towns/Cinderhollow.gd"),
	"nuoc": preload("res://Village/Towns/Reedhaven.gd"),
}

static var PLACES := _places()
static var FOLK := _gather("FOLK")
static var JOBS := _gather("JOBS")

const LEVELS: Array[int] = [0, 1, 3, 6]  ## xong bấy nhiêu việc thì lên độ thân 0, 1, 2, 3
const LEVEL_NAMES: Array[String] = ["người lạ", "người quen", "bạn thân", "người nhà"]
const REST := 300.0   ## xong một việc thì người giao nghỉ chừng này giây, tính theo đồng hồ máy
const GIFTS := {"goc": "v_goc", "cat": "v_cat", "bang": "v_bang", "nuoc": "v_nuoc", "bun": "v_bun", "lua": "v_lua", "tau": "v_tau"}  ## trang phục tặng khi thành người nhà, xem Survival/Looks.gd
const PARCEL := "goi"  ## id của gói hàng trong thanh đồ


static func _places() -> Dictionary:
	var out := {}
	for id: String in TOWNS:
		out[id] = TOWNS[id].PLACE
	return out


static func _gather(what: String) -> Dictionary:
	var out := {}
	for id: String in TOWNS:
		out.merge(TOWNS[id].FOLK if what == "FOLK" else TOWNS[id].JOBS)
	return out


## Dựng hình một công trình của làng ở hành tinh này.
static func form(planet: String, name: String, info := {}) -> VillageForms:
	var kit: VillageForms = TOWNS[planet].new()
	kit.glow = PLACES[planet].lamp
	kit.draw(name, info)
	return kit


## Độ thân với làng của một hành tinh, 0-3.
static func level(planet: String) -> int:
	var done := int(Progress.friends.get(planet, 0))
	var out := 0
	for i in LEVELS.size():
		if done >= LEVELS[i]:
			out = i
	return out


static func village_of(job: Dictionary) -> String:
	return FOLK[job.by].home


## Người giao này còn nghỉ bao nhiêu giây nữa mới có việc mới.
static func rest(who: String) -> float:
	var past := Time.get_unix_time_from_system() - float(Progress.rests.get(who, 0.0))
	return 0.0 if past < 0.0 else maxf(REST - past, 0.0)


## Việc tiếp theo của một người giao: việc ít làm nhất trong các việc `can` cho phép. "" nếu đang nghỉ hoặc hết việc.
static func next_job(who: String, can: Callable) -> String:
	if rest(who) > 0.0:
		return ""
	var best := ""
	var least := 1 << 30
	for id: String in JOBS:
		var job: Dictionary = JOBS[id]
		if job.by != who or int(job.get("level", 0)) > level(FOLK[who].home) or not can.call(job):
			continue
		var times := int(Progress.done_jobs.get(id, 0))
		if times < least:
			least = times
			best = id
	return best


## Đã thành người nhà ở bao nhiêu làng.
static func families() -> int:
	return GIFTS.keys().filter(func(id: String) -> bool: return level(id) >= LEVELS.size() - 1).size()
