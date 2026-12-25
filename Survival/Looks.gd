class_name Looks
extends RefCounted
## Trang phục, chỉ để ngắm. Mỗi kịch bản ẩn thưởng một món (PRIZES), vài món có sẵn từ đầu (BASICS).
## Thay ở tủ đồ trên đảo mây (UI/WardrobePanel.gd) hoặc trong túi đồ. Progress.looks[loại] = id của món đang mặc.

const SLOTS := {suit = "Áo", hat = "Mũ", lamp = "Đèn đeo", rod = "Cần câu", ship = "Sơn tàu"}
const PRIZES := {
	"goc": {slot = "suit", name = "Áo Ánh Trăng", main = "d3d9f7", accent = "6f5fd0"},
	"cat": {slot = "ship", name = "Sơn tàu Hoàng Kim", main = "f2cd6e", accent = "2f5fb0"},
	"bang": {slot = "hat", name = "Mũ Noel", main = "d42c38", accent = "ffffff"},
	"nuoc": {slot = "rod", name = "Cần câu Kraken", main = "a24ad0", accent = "e6a8d0"},
	"bun": {slot = "lamp", name = "Đèn bí ngô", main = "e07a2a", accent = "ffd24a"},
	"lua": {slot = "suit", name = "Áo Vảy Rồng", main = "8e2a24", accent = "ffb030"},
	"tau": {slot = "ship", name = "Sơn tàu Tín Hiệu", main = "dbe7f7", accent = "22a7c8"},
	"cuoi": {slot = "hat", name = "Vương miện Biển Sao", main = "ffd24a", accent = "7fe8ff"},
}

const BASICS := {
	"k_bien": {slot = "suit", name = "Áo Thuỷ Thủ", main = "3f6fb0", accent = "f4f1e8"},
	"k_hong": {slot = "suit", name = "Áo Kẹo Hồng", main = "f3b3c8", accent = "b8487a"},
	"k_rung": {slot = "suit", name = "Áo Kiểm Lâm", main = "6f8f4e", accent = "d08f3c"},
	"k_dem": {slot = "suit", name = "Áo Bóng Đêm", main = "3b3f57", accent = "5cc8ff"},
	"k_rom": {slot = "hat", name = "Mũ Rơm", main = "e3bd68", accent = "c0453a"},
	"k_len": {slot = "hat", name = "Mũ Len", main = "3f8f8a", accent = "f4f1e8"},
	"k_khong": {slot = "hat", name = "Không đội mũ", main = "e8954a", accent = "e8954a"},
}

## Quà của các ngôi làng, có khi đã thành người nhà ở đó, xem VillageData.GIFTS.
const GIFTS := {
	"v_goc": {slot = "hat", name = "Vòng hoa Woolwick", main = "ff9fc0", accent = "ffd257"},
	"v_bang": {slot = "hat", name = "Mũ lông Huddlestead", main = "7a5a44", accent = "f3ead8"},
	"v_cat": {slot = "hat", name = "Khăn quấn Sunbarrow", main = "2f9a9a", accent = "f0c04a"},
	"v_bun": {slot = "hat", name = "Mũ chóp Lanternstilt", main = "433a5e", accent = "7fe8d8"},
	"v_tau": {slot = "hat", name = "Kính thợ Patchwork Station", main = "8a5a42", accent = "9fe3ff"},
	"v_lua": {slot = "hat", name = "Mũ thợ rèn Cinderhollow", main = "4b4048", accent = "ff8a3a"},
	"v_nuoc": {slot = "hat", name = "Mũ lá sen Reedhaven", main = "6fae5c", accent = "ffb3cc"},
}


static func item(id: String) -> Dictionary:
	return PRIZES.get(id, BASICS.get(id, GIFTS.get(id, {})))


static func prize_name(id: String) -> String:
	return PRIZES[id].name


static func owned(id: String) -> bool:
	if GIFTS.has(id):
		return VillageData.level(VillageData.GIFTS.find_key(id)) >= VillageData.LEVELS.size() - 1
	return BASICS.has(id) or Progress.secrets.get(id, {}).get("done", false)


## Món đang mặc ở một loại, {} nếu để mặc định.
static func worn(slot: String) -> Dictionary:
	return item(Progress.looks.get(slot, ""))


static func wear(id: String) -> void:
	Progress.looks[item(id).slot] = id


## Đang mặc thì cởi ra, chưa mặc thì mặc vào.
static func toggle(id: String) -> void:
	var slot: String = item(id).slot
	choose(slot, "" if Progress.looks.get(slot, "") == id else id)


## Mặc món `id` ở một loại; "" là trở về đồ ban đầu.
static func choose(slot: String, id: String) -> void:
	if id == "":
		Progress.looks.erase(slot)
	else:
		wear(id)
	Progress.save_game()
	Progress.changed.emit()
