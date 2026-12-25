class_name FishCatalog
extends RefCounted
## Dữ liệu các hành tinh và loài cá. Thêm hành tinh hay cá mới chỉ cần sửa file này.
## Ngọc cá đem bán lấy gemi, giá theo mức cá (Rules.GEM_PRICE).

const PLANETS: Array[Dictionary] = [
	{id = "goc", name = "Verdant", kind = "hành tinh xanh", badge = "Huy hiệu Mây", color = "bfe3ff", water = "Đảo mây", splash = "ffffff"},
	{id = "cat", name = "Dunara", kind = "hành tinh cát", badge = "Huy hiệu Cát", color = "e9b65f", water = "Hố cát lún đỏ", pool = "Starwell Oasis", splash = "d9b272"},
	{id = "bang", name = "Frostholm", kind = "hành tinh băng", badge = "Huy hiệu Băng", color = "8fd6f2", water = "Lỗ băng", pool = "Aurora Mere", splash = "d8f2ff"},
	{id = "nuoc", name = "Lilymere", kind = "hành tinh nước", badge = "Huy hiệu Nước", color = "3f8fd8", water = "Biển sen", pool = "Parasol Deep", splash = "f2ffff"},
	{id = "bun", name = "Mudgrave", kind = "nghĩa địa bùn", badge = "Huy hiệu Bùn", color = "93a05a", water = "Kênh bùn", pool = "Snaggletooth Bog", splash = "8a7a78"},
	{id = "lua", name = "Emberfall", kind = "hành tinh lửa", badge = "Huy hiệu Lửa", color = "f0683a", water = "Hồ dung nham", pool = "Wyrm Cauldron", splash = "ff9340"},
	{id = "tau", name = "The Driftwreck", kind = "xác con tàu trôi", badge = "Huy hiệu Hư Không", color = "8a6fd0", water = "Hồ nước đen", pool = "Cradle Tank", splash = "8a78d8"},
]

## Hành tinh thứ Tám và con cá duy nhất ở đó. Không tính vào sổ cá và huy hiệu.
const LAST_HOME := {id = "cuoi", name = "Hush", kind = "hành tinh thứ Tám", badge = "", color = "b9a8ff", water = "Hushwater", pool = "Hushwater", splash = "e8e0ff"}
const LAST := {id = "ca_cuoi", planet = "cuoi", name = "Lastlight", weight = 1.0, zone = "pool", night = false, wag = 0.16, big = 4.2,
	size = Vector2(505, 505), level = 5, form = "ancient",
	body = "f3e6c8", belly = "fffaf0", fin = "f0a83c",
	gem = {name = "Ngọc Thế Giới", shape = "world", color = "6fc7ff", color2 = "8fe07a", sheen = "ffffff"},
	hint = "Bảy huy hiệu chỉ đường tới nó.", note = "Chỉ có một con. Nó già hơn cả những hành tinh nó mang trên mình."}

## Thứ đầu tiên câu được ở mỗi thế giới: chiếc găng để gắn bảy huy hiệu. Không phải cá, không có ngọc.
const GLOVE := {id = "gang_tay", planet = "", name = "Threadbare Gauntlet", size = Vector2(26, 26), level = 1}

const BOSS := 0.92  ## to từ mức này trở lên là con đầu đàn, cho thêm một viên ngọc

## Cách giằng co theo số sao. digits: dùng mấy phím đầu của Q W E R. space: có thêm Space hay không.
## beats: một chặng nặng chừng mấy nốt bấm (lấy ngẫu nhiên trong khoảng). special: các kiểu nốt đặc biệt.
## life: mỗi nốt tồn tại bao nhiêu giây trước khi bị tính là trượt.
## stages: số chặng phải thắng. wild: cá bơi loạn cỡ nào.
## fierce: bấm trượt thì cá giật lại mạnh gấp mấy lần. Trận càng dài càng dễ gỡ, nên cá nhiều sao phải giật mạnh hơn mới khó thật.
## Đoạn bấm Space cuối trận: drag là phải bấm mấy lần mỗi giây mới giữ được thanh đứng yên, push là mỗi lần bấm đẩy thanh lên bao nhiêu.
## Sửa số nào cũng chạy lại _balance() trong Tests/FishingChecks.gd: người chơi trung bình phải câu được 60-80% số trận.
const LEVELS: Array[Dictionary] = [
	{digits = 2, space = false, beats = Vector2(9, 12), special = [], life = 1.6, stages = 1, wild = 1.2, fierce = 1.15, drag = 3.8, push = 0.034},
	{digits = 3, space = false, beats = Vector2(14, 18), special = ["hold"], life = 1.45, stages = 1, wild = 1.45, fierce = 1.05, drag = 4.0, push = 0.038},
	{digits = 4, space = false, beats = Vector2(19, 24), special = ["hold"], life = 1.35, stages = 1, wild = 1.7, fierce = 0.95, drag = 4.25, push = 0.043},
	{digits = 4, space = true, beats = Vector2(24, 29), special = ["hold"], life = 1.2, stages = 1, wild = 1.9, fierce = 0.8, drag = 4.45, push = 0.048},
	{digits = 4, space = true, beats = Vector2(17, 20), special = ["hold"], life = 1.2, stages = 3, wild = 2.0, fierce = 0.36, drag = 4.75, push = 0.055},
]

## zone = "pool": loài này một mình chiếm vùng câu riêng của hành tinh (PLANETS.pool).
## zone = "gale": loài này ở vùng bão (Planets/Gale.gd). pose: góc nghiêng trong sổ cá. wag: độ quẫy đuôi.
## weight: độ dễ gặp. level: số sao, càng nhiều sao giằng co càng khó, xem LEVELS.
## gem: ngọc của loài đó; shape là tên hình trong PearlModel.gd.
const FISH: Array[Dictionary] = [
	{id = "ca_bong", planet = "goc", name = "Puffling", weight = 5.0, night = false,
		size = Vector2(18, 34), level = 1, form = "round",
		body = "f7f4ee", belly = "ffd9d2", fin = "ffb9a8",
		gem = {name = "Ngọc Bông", shape = "puff", color = "fff3ee", color2 = "ffc7bd", sheen = "ffe0f0"},
		hint = "Có mặt ở khắp các đảo mây.", note = "Nhẹ như cục bông, gió to là bay mất."},
	{id = "ca_dieu", planet = "goc", name = "Kitefin", weight = 4.0, night = false,
		size = Vector2(40, 85), level = 1, form = "flat", pose = Vector3(0.75, 0.9, 0),
		body = "5fb7c9", belly = "e8f6f4", fin = "f29a4a",
		gem = {name = "Ngọc Diều", shape = "kite", color = "3fc4d6", color2 = "ffa04a", sheen = "c8fff4"},
		hint = "Hay lượn trên mặt mây.", note = "Dang vây ra là lượn được cả ngày."},
	{id = "ca_mua", planet = "goc", name = "Drizzler", weight = 3.0, night = false,
		size = Vector2(30, 62), level = 2, form = "slim",
		body = "3f74c4", belly = "bfe0ff", fin = "8fc4f5",
		gem = {name = "Ngọc Mưa", shape = "drop", color = "2f62d8", color2 = "8fd0ff", sheen = "bfe4ff"},
		hint = "Bơi rất nhanh, quẫy cũng khoẻ.", note = "Cả đàn quẫy đuôi thì bên dưới có mưa."},
	{id = "ca_trang", planet = "goc", name = "Moonmellow", weight = 4.0, night = true,
		size = Vector2(55, 120), level = 3, form = "moon",
		body = "ffe9a3", belly = "fff8dc", fin = "b79bea",
		gem = {name = "Ngọc Trăng", shape = "moon", color = "ffdc7a", color2 = "b48cff", sheen = "fff2c0"},
		hint = "Chỉ cắn câu khi trời tối. Giữ T để đêm tới nhanh.", note = "Ban ngày nó ngủ sâu trong mây."},
	{id = "ca_tre", planet = "bun", name = "Gravewhisker", weight = 5.0, night = false,
		size = Vector2(30, 80), level = 1, form = "catfish",
		body = "4f4a42", belly = "b8a888", fin = "6f7f4a",
		gem = {name = "Ngọc Bia Mộ", shape = "tomb", color = "9aa08a", color2 = "6f8f4a", sheen = "e0f0c0"},
		hint = "Có ở mọi kênh bùn.", note = "Thích nằm dưới bia mộ vì ở đó mát."},
	{id = "luon_re", planet = "bun", name = "Rootwriggle", weight = 3.5, night = false,
		size = Vector2(70, 160), level = 2, form = "eel",
		body = "5a4630", belly = "a89060", fin = "3f5a34",
		gem = {name = "Ngọc Rễ", shape = "knot", color = "8f6a3f", color2 = "6f9a4a", sheen = "f0d8a0"},
		hint = "Quấn quanh rễ đước ven kênh.", note = "Nhổ nhầm một cái rễ là gặp nó."},
	{id = "ca_xuong", planet = "bun", name = "Barebones", weight = 3.5, night = true,
		size = Vector2(35, 90), level = 3, form = "bone",
		body = "e8e2d0", belly = "c8bfa0", fin = "7fe8d0",
		gem = {name = "Ngọc Xương", shape = "bone", color = "f4eedc", color2 = "7fe8d0", sheen = "d8fff4"},
		hint = "Chỉ bơi khi trời tối.", note = "Ăn hết sạch rồi mà nó vẫn bơi."},
	{id = "ca_sau", planet = "bun", name = "Old Snaggletooth", weight = 1.0, night = false, zone = "pool",
		size = Vector2(190, 460), level = 4, form = "croc", big = 3.9,
		body = "4d5042", belly = "8d8a6a", fin = "3d4035",
		gem = {name = "Ngọc Nanh", shape = "fang", color = "f1e4c0", color2 = "6f8f3a", sheen = "e8ffb0"},
		hint = "Một mình chiếm cả vũng bùn riêng, chấm xanh rêu trên bản đồ.", note = "Nằm im cả ngàn năm, chỉ chờ có người thả câu."},
	{id = "ca_con", planet = "cat", name = "Dunefin", weight = 5.0, night = false,
		size = Vector2(20, 42), level = 1, form = "dune",
		body = "e0b066", belly = "f6e2b4", fin = "b9743a",
		gem = {name = "Ngọc Cồn", shape = "pyramid", color = "f0c060", color2 = "c98a3a", sheen = "fff0b8"},
		hint = "Bơi dưới mọi hố cát lún.", note = "Lưng nó gợn sóng y như cồn cát."},
	{id = "luon_lun", planet = "cat", name = "Sinkwinder", weight = 3.5, night = false,
		size = Vector2(60, 130), level = 2, form = "eel",
		body = "a8763f", belly = "e8c890", fin = "7a4a28",
		gem = {name = "Ngọc Xoáy", shape = "coil", color = "c98242", color2 = "f2cf8c", sheen = "ffe2b0"},
		hint = "Chui lên từ đáy hố lún.", note = "Cát lún là do cả nhà nó cùng ngọ nguậy."},
	{id = "tom_sa", planet = "cat", name = "Grit Shrimp", weight = 3.5, night = false,
		size = Vector2(12, 28), level = 2, form = "shrimp",
		body = "d0704a", belly = "f0b888", fin = "8f3f2c",
		gem = {name = "Ngọc Đồng Hồ", shape = "hourglass", color = "e0855a", color2 = "ffe0a0", sheen = "ffd0b0"},
		hint = "Hay bám vào vách đá ven hố.", note = "Vỏ cứng như đá, luộc cả ngày chưa chín."},
	{id = "ca_sao", planet = "cat", name = "Starsnooze", weight = 4.0, zone = "pool", night = true, pose = Vector3(1.05, 0.3, 0), wag = 0.0,
		size = Vector2(25, 55), level = 3, form = "star",
		body = "f2a04a", belly = "ffe2a8", fin = "7a4fc0",
		gem = {name = "Ngọc Sao", shape = "star", color = "ffd65a", color2 = "ff9a3c", sheen = "fff6c0"},
		hint = "Một mình ở Starwell Oasis, chỉ ra khi trời tối.", note = "Ban ngày vùi mình trong cát, đêm ra ngắm họ hàng trên trời."},
	{id = "ca_tuyet", planet = "bang", name = "Frostbeard", weight = 5.0, night = false,
		size = Vector2(30, 75), level = 1, form = "cod",
		body = "9fb8c8", belly = "f2f8fc", fin = "6f8ea6",
		gem = {name = "Ngọc Tuyết", shape = "flake", color = "eaf8ff", color2 = "a8dcf8", sheen = "ffffff"},
		hint = "Có ở mọi lỗ băng cắm cờ cam.", note = "Râu cằm của nó đóng băng quanh năm."},
	{id = "cua_tuyet", planet = "bang", name = "Snowcap Crab", weight = 3.5, night = false, pose = Vector3(-0.6, 2.7, 0), wag = 0.0, deco = "snow",
		size = Vector2(15, 40), level = 2, form = "crab",
		body = "c8dcec", belly = "ffffff", fin = "6fa8d0",
		gem = {name = "Ngọc Khối Băng", shape = "cube", color = "9fdcff", color2 = "e8faff", sheen = "ffffff"},
		hint = "Bò dưới mép lỗ băng.", note = "Đội cả đống tuyết trên lưng để trốn gấu."},
	{id = "ca_kim", planet = "bang", name = "Icepick", weight = 2.5, night = false,
		size = Vector2(40, 95), level = 3, form = "needle",
		body = "a8e4f8", belly = "eafcff", fin = "5cb8e8",
		gem = {name = "Ngọc Băng Nhọn", shape = "shard", color = "7fdcff", color2 = "d8f8ff", sheen = "e8ffff"},
		hint = "Lao rất nhanh, giữ phím cho chắc tay.", note = "Mũi nhọn tới mức tự khoan thủng băng."},
	{id = "ca_cuc_quang", planet = "bang", name = "Borealis", weight = 3.0, zone = "pool", night = true,
		size = Vector2(60, 140), level = 3, form = "aurora",
		body = "2c4a8c", belly = "8ff0d0", fin = "5cf0b0",
		gem = {name = "Ngọc Cực Quang", shape = "rainbow", color = "5cf0b0", color2 = "b07cff", sheen = "c8ffe8"},
		hint = "Một mình ở Aurora Mere, chỉ lên khi trời tối.", note = "Vây nó phát sáng, người ta tưởng là cực quang."},
	{id = "tom_sen", planet = "nuoc", name = "Lotus Nipper", weight = 4.5, night = false,
		size = Vector2(8, 22), level = 1, form = "shrimp",
		body = "f59ab8", belly = "ffe0ea", fin = "6fb86a",
		gem = {name = "Ngọc Sen", shape = "lotus", color = "ff9ac0", color2 = "ffe6a0", sheen = "ffe0f0"},
		hint = "Sống dưới các lá sen.", note = "Ngủ trong nụ sen, sáng ra thơm phức."},
	{id = "cua_reu", planet = "nuoc", name = "Mossback", weight = 4.5, night = false, pose = Vector3(-0.6, 2.7, 0), wag = 0.0, deco = "moss",
		size = Vector2(14, 36), level = 1, form = "crab",
		body = "6f7a4a", belly = "d8cfa0", fin = "4f9a4a",
		gem = {name = "Ngọc Vỏ Sò", shape = "clam", color = "8fd06a", color2 = "e8e0b0", sheen = "e0ffc0"},
		hint = "Hay ở ven mai rùa cổ đại.", note = "Rêu trên lưng là khu vườn nó tự trồng."},
	{id = "ca_chuon", planet = "nuoc", name = "Skyskipper", weight = 3.5, night = false,
		size = Vector2(22, 45), level = 2, form = "flying", pose = Vector3(0.8, 0.9, 0),
		body = "2f7fd0", belly = "e6f6ff", fin = "8fd8ff",
		gem = {name = "Ngọc Cánh", shape = "wing", color = "5cb8ff", color2 = "ffffff", sheen = "d8f4ff"},
		hint = "Thấy con nào bay khỏi mặt nước là nó.", note = "Bay được nửa vòng hành tinh nếu thuận gió."},
	{id = "sua_trang", planet = "nuoc", name = "Lullaby Jelly", weight = 3.5, night = true, wag = 0.03,
		size = Vector2(20, 60), level = 3, form = "jelly",
		body = "b8a8ff", belly = "f0e8ff", fin = "7fd8ff",
		gem = {name = "Ngọc Chuông", shape = "bell", color = "c8b8ff", color2 = "7fe0ff", sheen = "f0e8ff"},
		hint = "Nổi lên khi trời tối.", note = "Nó sáng lên mỗi khi có người hát."},
	{id = "ca_duoi", planet = "nuoc", name = "Parasol Ray", weight = 2.5, zone = "pool", night = false, pose = Vector3(0.85, 0.7, 0),
		size = Vector2(80, 210), level = 3, form = "ray",
		body = "35507a", belly = "f0f4f8", fin = "5f86b8",
		gem = {name = "Ngọc Vòng", shape = "ring", color = "3f6fc0", color2 = "a0d8ff", sheen = "c0e4ff"},
		hint = "Một mình ở Parasol Deep, giữa vòng lá sen lớn.", note = "Hai con chồng lên nhau là thành cái ô."},
	{id = "ca_kiem", planet = "nuoc", name = "Thunderbill", weight = 1.0, night = false, zone = "gale",
		size = Vector2(150, 340), level = 4, form = "sword",
		body = "2a3f78", belly = "c8d8ec", fin = "f0c83c",
		gem = {name = "Ngọc Sét", shape = "bolt", color = "ffe04a", color2 = "6fa8ff", sheen = "fffac0"},
		hint = "Chỉ sống ở The Rumble, chỗ biển lúc nào cũng có sét.", note = "Mỗi cú quất đuôi là một tiếng sấm."},
	{id = "ca_than", planet = "lua", name = "Cindergill", weight = 4.5, night = false,
		size = Vector2(18, 40), level = 2, form = "ember",
		body = "2e2624", belly = "ff7a2a", fin = "ff9a3a",
		gem = {name = "Ngọc Than Hồng", shape = "ember", color = "3a2c2a", color2 = "ff6a20", sheen = "ffb060"},
		hint = "Nổi lềnh bềnh trên dung nham.", note = "Đừng thổi, nó cháy to hơn đấy."},
	{id = "tom_magma", planet = "lua", name = "Sizzler", weight = 3.5, night = false, hot = true,
		size = Vector2(15, 35), level = 2, form = "shrimp",
		body = "e8481e", belly = "ffc040", fin = "7a1c10",
		gem = {name = "Ngọc Lửa", shape = "flame", color = "ff5a1e", color2 = "ffd040", sheen = "ffe080"},
		hint = "Búng tanh tách ven hồ dung nham.", note = "Lúc nào câu lên cũng chín sẵn."},
	{id = "cua_da", planet = "lua", name = "Hotseat Crab", weight = 2.5, night = false, pose = Vector3(-0.6, 2.7, 0), wag = 0.0, deco = "lava",
		size = Vector2(25, 65), level = 3, form = "crab",
		body = "4a3f3c", belly = "ff8a30", fin = "2f2826",
		gem = {name = "Ngọc Hốc Đá", shape = "geode", color = "5a4a48", color2 = "ff8ad0", sheen = "ffd0f0"},
		hint = "Trông như hòn đá có chân.", note = "Ngồi nhầm lên nó là nhớ cả đời."},
	{id = "luon_rong", planet = "lua", name = "Wyrmling", weight = 1.6, zone = "pool", night = false,
		size = Vector2(160, 380), level = 4, form = "dragon",
		body = "a8261c", belly = "ffb030", fin = "ffd24a",
		gem = {name = "Ngọc Mắt Rồng", shape = "eye", color = "ffb020", color2 = "2a0f0c", sheen = "ffe070"},
		hint = "Một mình ở Wyrm Cauldron, giữa vòng xương rồng.", note = "Cháu nhiều đời của con rồng ngủ dưới núi lửa."},
	{id = "te_bao", planet = "tau", name = "Splitling", weight = 4.5, night = false, wag = 0.03,
		size = Vector2(10, 30), level = 2, form = "cell",
		body = "8a4fd0", belly = "e0b0ff", fin = "4fe0c0",
		gem = {name = "Ngọc Tế Bào", shape = "morula", color = "b878ff", color2 = "6ff0d0", sheen = "f0d8ff"},
		hint = "Trôi khắp các hồ nước đen.", note = "Chia đôi mỗi khi bạn quay lưng."},
	{id = "ca_day", planet = "tau", name = "Livewire", weight = 3.0, night = false,
		size = Vector2(35, 90), level = 3, form = "wire",
		body = "5f6a78", belly = "ffb040", fin = "4fc8ff",
		gem = {name = "Ngọc Lò Xo", shape = "spring", color = "8fa0b8", color2 = "4fd8ff", sheen = "d0f4ff"},
		hint = "Hay ở khe giữa hai tấm vỏ tàu.", note = "Cắm đuôi vào ổ là sáng cả khoang."},
	{id = "phoi", planet = "tau", name = "Nullborn", weight = 1.6, zone = "pool", night = false, wag = 0.05,
		size = Vector2(60, 180), level = 3, form = "embryo",
		body = "d8a8c8", belly = "ffe0f0", fin = "7a3fd0",
		gem = {name = "Ngọc Hư Không", shape = "void", color = "1c1030", color2 = "a060ff", sheen = "d0a0ff"},
		hint = "Một mình ở Cradle Tank, giữa các bình ấp vỡ.", note = "Chưa ai biết nó sẽ lớn thành con gì."},
]


## Một lượt giằng co với loài cá này, xem LEVELS. gain, loss: thanh kéo co nghiêng bao nhiêu nếu đúng hết hay trượt hết.
static func fight(f: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var l: Dictionary = LEVELS[f.level - 1]
	var one := l.duplicate()
	one.beats = roundi(rng.randf_range(l.beats.x, l.beats.y))
	one.life = l.life * Rules.now().life
	one.gain = 0.8
	one.loss = Rules.now().loss * l.fierce
	return one


## Các phím phải dùng, để nhắc người chơi: "Q W E và Space".
static func keys_text(f: Dictionary) -> String:
	var l: Dictionary = LEVELS[f.level - 1]
	return " ".join(Fishing.NAMES.slice(1, l.digits + 1)) + (" và Space" if l.space else "")


## Số sao viết thành chữ, dùng ở thẻ cá và sổ cá.
static func stars(f: Dictionary) -> String:
	return "★".repeat(f.level) + "☆".repeat(5 - f.level)


static func fish(id: String) -> Dictionary:
	for f in FISH:
		if f.id == id:
			return f
	return LAST if id == LAST.id else {}


## Loài chiếm vùng câu riêng của một hành tinh.
static func pool_fish(planet_id: String) -> Dictionary:
	return LAST if planet_id == LAST.planet else zone_fish(planet_id, "pool")


static func zone_fish(planet_id: String, zone: String) -> Dictionary:
	for f in FISH:
		if f.planet == planet_id and f.get("zone", "") == zone:
			return f
	return {}


## Cỡ của con vừa câu, cm. Phần lớn là con nhỏ và vừa; loài càng nhiều sao thì càng dễ gặp con to.
static func grow(f: Dictionary, rng: RandomNumberGenerator) -> float:
	return roundf(lerpf(f.size.x, f.size.y, pow(rng.randf(), 2.3 - 0.25 * f.level)) * 10.0) / 10.0


## Cân nặng theo chiều dài. Cá Bông to nhất gần 0.4 kg, Cá Sấu Cổ to nhất gần một tấn.
static func kilos(cm: float) -> float:
	return cm * cm * cm * 0.00001


static func weight_text(cm: float) -> String:
	var kg := kilos(cm)
	return "%.2f kg" % maxf(kg, 0.01) if kg < 10.0 else "%.1f kg" % kg if kg < 100.0 else "%d kg" % roundi(kg)


## Con này to cỡ nào so với đồng loại.
static func build_text(f: Dictionary, cm: float) -> String:
	var k := inverse_lerp(f.size.x, f.size.y, cm)
	return "con non" if k < 0.12 else "con nhỏ" if k < 0.35 else "con vừa" if k < 0.65 else "con to" if k < BOSS else "CON ĐẦU ĐÀN"


static func planet(id: String) -> Dictionary:
	for p in PLANETS:
		if p.id == id:
			return p
	return LAST_HOME if id == LAST_HOME.id else {}


## Các loài có ngọc trong túi: mọi loài trong sổ cá, thêm con cá cuối nếu đã câu được.
static func shelf() -> Array[Dictionary]:
	var list := FISH.duplicate()
	if Progress.catches.has(LAST.id):
		list.append(LAST)
	return list


static func fish_of(planet_id: String) -> Array[Dictionary]:
	if planet_id == LAST.planet:
		return [LAST]
	return FISH.filter(func(f: Dictionary) -> bool: return f.planet == planet_id)


## Chọn con cá sẽ cắn câu. Trả về {} nếu lúc này không có con nào.
static func pick(planet_id: String, is_night: bool, rng: RandomNumberGenerator, zone := "") -> Dictionary:
	var pool := fish_of(planet_id).filter(func(f: Dictionary) -> bool: return (is_night or not f.night) and f.get("zone", "") == zone)
	# Ngọc của Hành tinh Băng khảm trên vòng: cá từ hai sao trở lên dễ gặp hơn.
	var luck := Perks.share("rare")
	var odds := func(f: Dictionary) -> float: return f.weight * (1.0 + luck * (f.level - 1))
	var total := 0.0
	for f: Dictionary in pool:
		total += odds.call(f)
	var roll := rng.randf() * total
	for f: Dictionary in pool:
		roll -= odds.call(f)
		if roll <= 0.0:
			return f
	return pool.back() if not pool.is_empty() else {}
