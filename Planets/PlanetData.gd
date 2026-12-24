class_name PlanetData
extends RefCounted
## Bảng thông số 7 hành tinh, xếp từ gần mặt trời ra xa. Chỉnh màu, địa hình, đồ vật ở đây.
##
## gravity: trọng lực trên mặt đất, Verdant = 1 g.
## day: một ngày đêm dài bao nhiêu phút.
## temp: nhiệt độ [lúc nửa đêm, lúc giữa trưa], độ C.
## wet: đất thấp hơn mức này (mét) thì ướt và bóng.
## crags: khối đá trên vách núi: count, low (độ cao thấp nhất), moss + cover (rêu/tuyết bám mặt trên), slope, fire (lửa trong khe).
## props: [tên trong Props.gd, số lần thử rải, độ cao thấp nhất, cao nhất, độ phẳng tối thiểu,
##         cỡ nhỏ nhất, cỡ lớn nhất, bán kính va chạm (0 = đi xuyên), 1 = mọc thành rừng,
##         3 = chỉ mọc quanh vùng câu riêng, khi đó hai số độ cao là khoảng cách tới mép nước]

const ALL: Array[Dictionary] = [
	{id = "lua", name = "Emberfall", radius = 175.0, orbit = 6500.0, phase = 1.5, seed = 31,
		gravity = 1.25, day = 10.0, temp = [190.0, 460.0], style = "volcano", land = 0.10, mountain = 26.0, sun = 1.25,
		low = "3a2f33", grass = "4a3a3c", alt = "5b4440", forest = "33292e", rock = "2c2529", snow = "6d5a55", seabed = "7a2410",
		liquid = {shallow = "ff9a24", deep = "e8480c", foam = "ffe07a", glow = 1.25, wave = 0.10, mirror = 0.00, solid = false, name = "dung nham"},
		sky_low = "c26a4a", sky_high = "5a2a35", night = "1a0a10", sunset = "ff5a26", ambient = "8a5a55", fog = 0.0045, air = 0.9,
		cloud = {air = "ff8a5c", cover = 0.40, lit = "a8857c", shade = "4e3a40", puffs = 120}, crags = {count = 420, low = 0.5, moss = "4a3c3e", cover = 0.5, fire = "ff5a14"}, grass_density = 0.0, blade = "",
		props = [["basalt", 2600, 0.8, 30.0, 0.80, 0.8, 2.2, 0.9, 1], ["burnt", 1800, 1.5, 18.0, 0.82, 0.8, 1.5, 0.35, 0],
			["rock_dark", 2200, 0.4, 40.0, 0.5, 0.5, 2.2, 0.8, 0], ["ember", 2600, 0.6, 24.0, 0.7, 0.6, 1.4, 0.0, 0]]},
	{id = "cat", name = "Dunara", radius = 210.0, orbit = 9500.0, phase = 5.4, seed = 42,
		gravity = 0.80, day = 14.0, temp = [4.0, 60.0], style = "dunes", land = 0.22, mountain = 30.0, sun = 1.15,
		low = "cfa566", grass = "d3a45c", alt = "ddb672", forest = "bd8448", rock = "b06a42", snow = "d79a63", seabed = "b98a52",
		liquid = {shallow = "b8573f", deep = "7e2f36", foam = "f2b184", glow = 0.0, wave = 0.10, mirror = 0.00, solid = false, name = "hố cát lún"},
		sky_low = "f2d2a0", sky_high = "4f8fc0", night = "0c0d20", sunset = "ff7a3a", ambient = "7d7a7a", fog = 0.0030, air = 1.0,
		cloud = {air = "ffc98a", cover = 0.28, lit = "fff0d6", shade = "d3b596", puffs = 90}, crags = {count = 260, low = 7.0, moss = "dda868", cover = 0.7, slope = 0.74}, grass_density = 0.0, blade = "",
		props = [["cactus", 2600, 1.0, 14.0, 0.86, 0.7, 1.6, 0.4, 1], ["rock_red", 1700, 0.5, 40.0, 0.4, 0.6, 3.0, 0.8, 0],
			["arch", 130, 1.5, 10.0, 0.90, 0.9, 1.7, 1.0, 0], ["bones", 220, 0.8, 9.0, 0.90, 0.8, 1.8, 0.0, 0], ["dry_bush", 1800, 0.8, 14.0, 0.8, 0.6, 1.3, 0.0, 0],
			["palm", 90, 6.0, 15.0, 0.80, 0.9, 1.5, 0.3, 3], ["bush", 60, 6.0, 15.0, 0.75, 0.6, 1.1, 0.0, 3], ["reed", 110, 0.4, 2.8, 0.4, 0.8, 1.4, 0.0, 3],
			["flower_pink", 90, 2.5, 13.0, 0.7, 1.0, 1.7, 0.0, 3], ["flower_white", 90, 2.5, 13.0, 0.7, 1.0, 1.7, 0.0, 3], ["flower_blue", 60, 2.5, 13.0, 0.7, 1.0, 1.7, 0.0, 3]]},
	{id = "bun", name = "Mudgrave", radius = 185.0, orbit = 13000.0, phase = 3.3, seed = 66,
		gravity = 1.10, day = 18.0, temp = [5.0, 16.0], style = "swamp", land = 0.03, mountain = 17.0, sun = 0.62,
		low = "4d4243", grass = "4c4a4c", alt = "5d5250", forest = "39444a", rock = "4d4653", snow = "6b6474", seabed = "2c2629",
		liquid = {shallow = "5a4d4c", deep = "241f28", foam = "8d8290", glow = 0.0, wave = 0.05, mirror = 0.85, solid = false, name = "bùn lầy"}, wet = 1.3,
		sky_low = "8f7f9c", sky_high = "39344f", night = "0b0d1a", sunset = "a0506a", ambient = "5c5a78", fog = 0.0100, air = 1.0, storm = true,
		cloud = {air = "9d8ac8", cover = 0.85, lit = "9a90a8", shade = "4d475f", puffs = 380}, crags = {count = 130, low = 3.0, moss = "4c5a44", cover = 0.8}, grass_density = 0.5, blade = "6a6256",
		props = [["mangrove", 5200, -0.9, 0.9, 0.80, 0.8, 1.5, 0.5, 0], ["croc", 420, -0.25, 0.45, 0.955, 0.8, 1.35, 0.8, 0],
			["stele_a", 260, 1.0, 9.0, 0.93, 1.1, 2.0, 3.0, 0], ["stele_b", 220, 1.0, 9.0, 0.92, 1.1, 2.0, 3.0, 0], ["stele_c", 220, 1.0, 9.0, 0.93, 1.1, 1.8, 3.0, 0],
			["dead_tree", 1900, 0.7, 14.0, 0.80, 0.8, 1.8, 0.45, 1], ["twisted", 260, 0.5, 9.0, 0.86, 1.0, 1.9, 1.0, 0],
			["grave", 1500, 0.8, 12.0, 0.90, 1.0, 2.1, 0.8, 1], ["cross", 700, 0.8, 12.0, 0.88, 1.5, 3.0, 0.8, 1], ["tomb", 130, 1.2, 9.0, 0.93, 1.5, 2.4, 2.4, 0],
			["mushroom", 4200, 0.3, 12.0, 0.75, 0.6, 1.9, 0.0, 0], ["flower_fire", 3800, 0.6, 12.0, 0.8, 0.7, 1.3, 0.0, 1], ["fence", 420, 0.8, 9.0, 0.93, 0.9, 1.1, 0.0, 1]]},
	{id = "goc", name = "Verdant", radius = 200.0, orbit = 16500.0, phase = 0.0, seed = 7,
		gravity = 1.00, day = 16.0, temp = [12.0, 26.0], style = "rolling", land = 0.14, mountain = 46.0, sun = 1.0, river = true, islands = 6,
		low = "dcc68f", grass = "6b9f45", alt = "8fae50", forest = "4f8a4e", rock = "857c74", snow = "f4f7fa", seabed = "4a8a86",
		liquid = {shallow = "4fc9bf", deep = "124d86", foam = "f0fbff", glow = 0.0, wave = 0.16, mirror = 0.55, solid = false, name = "nước"},
		sky_low = "b4dbf0", sky_high = "2c6fc4", night = "050a1c", sunset = "ff7a3c", ambient = "7f93ad", fog = 0.0024, air = 1.0,
		cloud = {air = "95cdff", cover = 0.78, lit = "fffdf8", shade = "93abd8", puffs = 420}, crags = {count = 460, low = 3.0, moss = "6f9a48", cover = 0.95}, grass_density = 2.4, blade = "",
		props = [["round", 7000, 1.7, 9.0, 0.83, 0.75, 1.5, 0.35, 1], ["birch", 2200, 1.7, 9.0, 0.85, 0.8, 1.3, 0.25, 1], ["pine", 8500, 6.0, 23.0, 0.80, 0.75, 1.5, 0.35, 1],
			["bush", 3400, 1.6, 14.0, 0.8, 0.6, 1.2, 0.0, 1], ["rock", 1700, 0.3, 40.0, 0.4, 0.4, 2.4, 0.8, 0], ["boulder", 420, 1.8, 16.0, 0.86, 1.1, 3.2, 0.9, 0],
			["flower_blue", 5200, 1.6, 15.0, 0.84, 0.9, 1.6, 0.0, 2], ["flower_violet", 5200, 1.6, 15.0, 0.84, 0.9, 1.6, 0.0, 2],
			["flower_white", 5200, 1.6, 14.0, 0.86, 0.8, 1.4, 0.0, 2], ["flower_gold", 5200, 1.6, 14.0, 0.86, 0.8, 1.4, 0.0, 2], ["flower_pink", 5200, 1.6, 14.0, 0.86, 0.8, 1.4, 0.0, 2]]},
	{id = "tau", name = "The Driftwreck", radius = 180.0, orbit = 20500.0, phase = 1.05, seed = 88,
		gravity = 0.35, day = 8.0, temp = [-95.0, -35.0], style = "panels", land = 0.0, mountain = 13.0, sun = 0.85,
		low = "4a4448", grass = "6b6064", alt = "84716c", forest = "524a52", rock = "3c383e", snow = "a08a82", seabed = "15131c",
		liquid = {shallow = "16122a", deep = "05040c", foam = "6a4fd0", glow = 0.10, wave = 0.12, mirror = 0.60, solid = false, name = "nước đen"},
		sky_low = "4a2a30", sky_high = "120c18", night = "07060c", sunset = "c0482a", ambient = "6a5a66", fog = 0.0030, air = 0.45,
		cloud = {air = "5a4460", cover = 0.16, lit = "7a6a8c", shade = "3a3048", puffs = 0}, grass_density = 0.0, blade = "",
		props = [["antenna", 900, 1.5, 30.0, 0.86, 0.9, 2.6, 0.3, 1], ["hull_plate", 1300, 0.6, 30.0, 0.6, 0.8, 2.6, 0.8, 0], ["pipe", 900, 0.8, 30.0, 0.88, 0.8, 1.8, 0.8, 0],
			["vent", 1100, 1.0, 30.0, 0.92, 0.7, 1.7, 0.7, 0], ["egg", 2300, 0.2, 8.0, 0.8, 0.6, 1.7, 0.0, 1], ["dome", 260, 1.5, 30.0, 0.93, 0.9, 2.0, 2.0, 0]]},
	{id = "nuoc", name = "Lilymere", radius = 225.0, orbit = 25000.0, phase = 5.9, seed = 12,
		gravity = 0.90, day = 20.0, temp = [17.0, 30.0], style = "ocean", land = 0.0, mountain = 0.0, sun = 0.95,
		low = "f0dfae", grass = "6fb56a", alt = "8fb85a", forest = "4f8a4c", rock = "a58f5e", snow = "dfeaf0", seabed = "2a7f92",
		liquid = {shallow = "3fd2d6", deep = "0a3f7c", foam = "f2ffff", glow = 0.0, wave = 0.24, mirror = 0.55, solid = false, name = "nước sâu"},
		sky_low = "a9e2ea", sky_high = "1d6fb8", night = "04101f", sunset = "ff8f5a", ambient = "7a9cb0", fog = 0.0030, air = 1.0,
		cloud = {air = "7fe0f0", cover = 0.60, lit = "ffffff", shade = "86b4d6", puffs = 260}, grass_density = 0.0, blade = "",
		props = []},  # rùa và sen nằm trong OceanLife.gd
	{id = "bang", name = "Frostholm", radius = 200.0, orbit = 30000.0, phase = 0.55, seed = 54,
		gravity = 0.65, day = 24.0, temp = [-58.0, -22.0], style = "ice", land = 0.10, mountain = 44.0, sun = 0.85,
		low = "bfd6e6", grass = "d3e2ee", alt = "e4eef6", forest = "b4cfe2", rock = "74879c", snow = "e6f0f8", seabed = "7fb4d0",
		liquid = {shallow = "a9dcee", deep = "4d93bd", foam = "f4fcff", glow = 0.0, wave = 0.0, mirror = 0.30, solid = true, name = "băng"},
		crags = {count = 420, low = 2.0, moss = "eef5fb", cover = 1.0}, sky_low = "d6e8f4", sky_high = "5f93c6", night = "061226", sunset = "e08aa8", ambient = "8fa6c4", fog = 0.0050, air = 1.0, aurora = true,
		cloud = {air = "b4d4ff", cover = 0.66, lit = "ffffff", shade = "9db4d8", puffs = 260}, grass_density = 0.0, blade = "",
		props = [["snow_pine", 9000, 1.0, 22.0, 0.80, 0.75, 1.6, 0.35, 1], ["ice_crystal", 1700, -0.2, 26.0, 0.7, 0.7, 2.6, 0.7, 0], ["rock_snow", 1700, 0.3, 40.0, 0.4, 0.5, 2.6, 0.8, 0]]},
]


## Hành tinh nhỏ ở rìa hệ sao, chỉ hiện ra khi đã khám phá đủ bảy kịch bản ẩn: đồng hoa quanh một cái hồ duy nhất.
const EIGHTH := {id = "cuoi", name = "Hush", radius = 70.0, orbit = 33300.0, phase = 4.3, seed = 8,
	gravity = 0.55, day = 7.0, temp = [14.0, 24.0], style = "garden", land = 0.5, mountain = 0.0, sun = 0.9,
	low = "b9a6d8", grass = "6d74bd", alt = "8f86d2", forest = "4c62a6", rock = "7d7796", snow = "efeaff", seabed = "3a4a9a",
	liquid = {shallow = "7fd8ff", deep = "16205e", foam = "f4f0ff", glow = 0.12, wave = 0.05, mirror = 0.85, solid = false, name = "hồ sao"},
	sky_low = "f0b6cc", sky_high = "3c3f9c", night = "0b0a26", sunset = "ff8a9a", ambient = "8a84c0", fog = 0.0030, air = 0.8, aurora = true,
	cloud = {air = "b8a0ff", cover = 0.22, lit = "ffeaf6", shade = "8f86c8", puffs = 40}, grass_density = 1.3, blade = "",
	props = [["birch", 340, 1.7, 9.0, 0.85, 0.8, 1.4, 0.25, 1], ["flower_white", 2600, 1.4, 9.0, 0.84, 1.5, 2.4, 0.0, 0], ["flower_violet", 2200, 1.4, 9.0, 0.84, 1.5, 2.6, 0.0, 0],
		["flower_blue", 1800, 1.4, 9.0, 0.84, 1.5, 2.4, 0.0, 0], ["flower_pink", 1200, 1.4, 9.0, 0.84, 1.4, 2.2, 0.0, 0], ["ice_crystal", 60, 1.5, 9.0, 0.8, 0.5, 1.3, 0.7, 0]]}


## Hạt giống của thế giới đang chơi. 0 = địa hình gốc.
static var world := 0


## Hạt giống địa hình của một hành tinh trong thế giới đang chơi.
static func seed_of(p: Dictionary) -> int:
	return (int(p.seed) + world * 7919) % 1000000007


static func find(id: String) -> Dictionary:
	for p in ALL:
		if p.id == id:
			return p
	return EIGHTH if id == EIGHTH.id else {}


## Những hành tinh đang có trên bản đồ: bảy, hoặc tám khi hành tinh cuối đã hiện ra.
static func open() -> Array[Dictionary]:
	if not Progress.eighth_open():
		return ALL
	var list := ALL.duplicate()
	list.append(EIGHTH)
	return list


## Vị trí trên quỹ đạo quanh mặt trời (mặt trời ở gốc). Càng xa quay càng chậm,
## nên khoảng cách giữa các hành tinh luôn thay đổi.
static func orbit_position(p: Dictionary, time: float) -> Vector3:
	var period: float = 7200.0 * pow(p.orbit / 16500.0, 1.5)
	var a: float = p.phase + time * TAU / period
	return Vector3(cos(a), sin(a * 1.0 + p.phase * 2.0) * 0.05, sin(a)) * p.orbit
