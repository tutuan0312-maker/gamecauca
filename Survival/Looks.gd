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


static func item(id: String) -> Dictionary:
	return PRIZES.get(id, BASICS.get(id, {}))


static func prize_name(id: String) -> String:
	return PRIZES[id].name


static func owned(id: String) -> bool:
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
