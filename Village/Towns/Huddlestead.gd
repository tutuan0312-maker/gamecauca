class_name Huddlestead
extends VillageForms
## Làng cánh cụt ở Frostholm: lều băng, đại sảnh băng, đài ngắm cực quang.

const ICE := "bcd9ea"
const DEEP := "7fb0cf"

const PLACE := {name = "Huddlestead", hello = "Khói bay lên từ mấy lỗ tròn trên nóc. Họ đứng sát vào nhau cho ấm.",
	lamp = "ffb85c", sign = "8fb9d6", trees = "snow_pine",
	note = "Nước thì lấy tuyết mà đun. Lấy tuyết mới rơi, đừng lấy chỗ có dấu chân.",
	works = [
		{form = "igloo", at = Vector2(-14, -10), r = 6.2, own = "floe"},
		{form = "igloo", at = Vector2(15, -10), r = 6.2, own = "brine"},
		{form = "igloo", at = Vector2(-20, 6.5), r = 6.2, own = "sleet"},
		{form = "ice_hall", at = Vector2(1, 19), r = 7.2},
		{form = "sky_deck", at = Vector2(18.5, 8), r = 5.0, face = Vector2(4, 8)},
		{form = "ice_stall", at = Vector2(-11.5, 15.5), r = 2.8, counter = true},
		{form = "fire_ring", at = Vector2(0, 0), r = 1.6},
	],
	lamps = [Vector2(-7, -7.5), Vector2(7, -7.5), Vector2(-9, 5.5), Vector2(9.5, 3), Vector2(-3, -20), Vector2(3, -20)],
	spots = [{form = "ice_camp", near = 235.0, name = "Trại băng"}, {form = "snow_hut", name = "Lều băng nghỉ chân"}, {form = "cairn", name = "Người đá"},
		{form = "ice_tower", name = "Tháp canh"}, {form = "fish_rack", name = "Giàn phơi cá"}],
	stall = {goods = ["thermo", "health"], name = "QUẦY CỦA AUK", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"brine": {home = "bang", name = "Captain Brine", guest = "Thuỷ thủ thì ngủ đâu cũng được. Nằm đi", form = "penguin", size = 1.50, job = true, wear = {hat = "captain", scarf = "b8433f"},
		day = [Vector2(10, -6), Vector2(5, -10), Vector2(11, 0.5)], night = Vector2(2.6, -2.2),
		says = [["Thuyền trưởng Brine đây. Thuyền thì đóng băng từ hồi ông nội tôi rồi.", "Lạnh thì chui vào lều nào cũng được. Trong đó ấm như thường."],
			["Gấu trắng không vào làng. Chúng tôi có thoả thuận: chúng nó không vào, chúng tôi không ra.", "Dưới lớp băng này có một con cá to kéo được cả ván trượt. Bà con gọi nó là Big Shiver."],
			["Có con tàu cả nghìn người từng neo trên trời này một đêm. Sáng ra họ đi, đèn còn quên tắt.", "Họ hỏi đường. Tôi chỉ đại về phía lạnh nhất."],
			["Tôi vẫn ghi sổ hải trình mỗi tối. Hôm nay: không đi đâu. Có khách."]]},
	"floe": {home = "bang", name = "Nana Floe", guest = "Đắp thêm tấm lông vào, kẻo cảm lạnh", form = "penguin", size = 1.34, job = true, wear = {glasses = "e0c070", shawl = "6f86b8"},
		day = [Vector2(-9.5, -6), Vector2(-4, -8), Vector2(-9, 1)], night = Vector2(-2.6, -2.0),
		says = [["Vào đi cháu, đứng ngoài đó râu đóng băng hết bây giờ.", "Đêm có dải sáng trên trời thì đừng ngủ vội. Nằm ngửa mà nhìn."],
			["Bà cụ nào đó từng ngồi đúng chỗ cháu đứng, xé vở nhóm lửa. Bà ấy bảo trang này dở, đốt đi không tiếc.", "Dải sáng ấy có vảy đấy. Nói ra thì tụi nhỏ cười ta."],
			["Trong đại sảnh có con cá bằng băng. Cụ của cụ ta đẽo theo trí nhớ. Người thấy nó thật thì chẳng ai còn.", "Nó bơi ngang đây một lần thôi. Mà cả làng dựng ở chỗ này là để chờ nó về."],
			["Bà cụ đi rồi có gửi lại một câu: con cá ấy không cần ai bắt, nó cần có người ngồi cùng. Ta nghĩ mãi mới hiểu."]]},
	"pip": {home = "bang", name = "Pip", form = "penguin", size = 0.98, wear = {hat = "earmuffs", tone = "e2589c"},
		day = [Vector2(3, 5), Vector2(-5, 8), Vector2(12, 3), Vector2(-3, -12), Vector2(5, -5)], night = Vector2(1.5, 3.0),
		says = [["Chú là mèo à? Nana bảo mèo sợ nước. Đây toàn nước, nhưng cứng.", "Cháu trượt bằng bụng nhanh hơn chú chạy đấy. Thử không?"],
			["Cháu nghe dưới băng có tiếng gõ. Cháu gõ lại. Giờ hai bên quen nhau rồi.", "Trên đài ngắm sao nhìn được xa lắm, mà nhìn mãi vẫn chỉ thấy tuyết."],
			["Lớn lên cháu sẽ đi tìm con cá sáng. Nana bảo ừ, rồi quay mặt đi."],
			["Chú đi rồi có quay lại không? Ai cũng nói có hết."]]},
	"auk": {home = "bang", name = "Auk", form = "penguin", size = 1.40, keeper = true, wear = {hat = "beanie", tone = "3f8f8a", apron = "e8dcc0"},
		says = [["Hàng chở từ Verdant tới nên đắt hơn. Tiền công lạnh."]]},
	"sleet": {home = "bang", name = "Sleet", guest = "Suỵt. Ngủ ở đây nghe được tuyết thở", form = "penguin", size = 1.42, wear = {hat = "beanie", tone = "8a5fa8", scarf = "e0b84a"},
		day = [Vector2(-14, 3.5), Vector2(-6, 12), Vector2(7, 11), Vector2(-8, -3)], night = Vector2(-1.2, 3.2),
		says = [["Tôi quét tuyết. Quét xong lại rơi. Nghề này không lo thất nghiệp.", "Bão tuyết tới thì cứ vào nhà. Nó gào chán rồi nó đi."],
			["Hồi trước có năm cái cây sáng đèn giữa đêm dài nhất. Giờ không ai thắp nữa.", "Có hôm quét ra được dấu chân lớn lắm. Tôi quét tiếp, coi như chưa thấy."],
			["Cả hệ này chắc từng ấm hơn. Trong băng có một chiếc lá xanh, tôi vẫn giữ."],
			["Bạn ghé hoài, thành ra tôi quét kỹ hơn trước cổng."]]},
	"skerry": {home = "bang", name = "Skerry", form = "penguin", size = 1.44, spot = 0, wear = {hat = "hood", tone = "7a5a44", scarf = "4f8f6a"},
		day = [Vector2(2.4, -2.6), Vector2(-2.6, -2.8)], night = Vector2(1.9, -1.6),
		says = [["Tôi ở đây vì trong làng ồn quá. Có tới năm người.", "Lửa đấy, hơ tay đi. Khách không phải trả tiền."],
			["Tôi theo dấu một vệt sáng trong băng. Đi mười năm rồi, vệt ấy vẫn dài thêm."],
			["Vệt sáng dẫn ra ngoài trời, bạn ạ. Tôi thì không có tàu."],
			["Bạn có tàu mà. Khi nào thấy cuối vệt sáng thì kể tôi nghe."]]},
}

const JOBS := {
	"bang_beard": {by = "brine", kind = "fish", fish = "ca_tuyet", n = 2, gemi = 50, title = "Câu Frostbeard cho Captain Brine",
		ask = "Thuỷ thủ đoàn đói. Thuỷ thủ đoàn là tôi. Hai con Frostbeard là đủ một bữa, đi không?",
		hint = "Có ở mọi lỗ băng cắm cờ cam.", wait = "Hai con, có râu. Không râu là con khác.",
		done = "Bữa tối của cả hạm đội! Mời bạn, à mà bạn vừa đi câu về, chắc no rồi."},
	"bang_bear": {by = "brine", kind = "photo", what = "bear", gemi = 80, title = "Chụp ảnh một con gấu trắng",
		ask = "Trong sổ hải trình thiếu mục gấu trắng. Tôi vẽ thì tụi nhỏ bảo là cái gối. Bạn chụp giúp một tấm rõ mặt được không?",
		hint = "Gấu rất dữ. Uống thuốc che giấu, hoặc giữ R soi ống nhòm rồi bấm P từ xa.", wait = "Gấu trắng, rõ mặt. Đứng xa mà chụp, tôi không giục.",
		done = "Đây, nhìn là biết không phải cái gối. Cảm ơn thuỷ thủ."},
	"bang_shiver": {by = "brine", kind = "ride", planet = "bang", gemi = 85, level = 1, title = "Để Big Shiver kéo trọn một quãng",
		ask = "Ông nội tôi từng đứng trên ván cho Big Shiver kéo đi hết cả buổi sáng. Tôi thì… đau lưng. Bạn làm thử một lần cho tôi xem với.",
		hint = "Tìm cọc gọi Big Shiver, bấm Q E R đúng lúc để bám dây tới cuối.", wait = "Cọc gọi có trên bản đồ. Đừng buông dây giữa chừng.",
		done = "Tôi đứng trên đài nhìn hết! Ông nội mà thấy chắc cũng gật đầu."},
	"bang_lake": {by = "brine", kind = "zone", planet = "bang", gemi = 110, gift = {health = 1}, level = 1, title = "Vượt Crackle Lake",
		ask = "Ba ngọn hải đăng trên Crackle Lake tắt từ mùa đông trước. Không có đèn thì chẳng thuyền nào dám về. Bạn thắp lại giúp tôi?",
		hint = "Crackle Lake là khu khó: băng giẫm lên là vỡ. Đêm rất lạnh, mang thuốc điều nhiệt.", wait = "Ba ngọn đèn ở Crackle Lake. Bước nhanh, đừng đứng lại ngắm.",
		done = "Sáng rồi! Giờ chỉ thiếu mỗi con thuyền thôi."},
	"bang_shard": {by = "floe", kind = "gather", what = "shard", n = 5, gemi = 60, title = "Nhặt mảnh băng sáng",
		ask = "Đêm nào có dải sáng, sáng hôm sau trên tuyết rơi lại mấy mảnh băng lấp lánh. Ta gom để làm đèn. Cháu nhặt cho ta năm mảnh nhé?",
		hint = "Mảnh băng phát sáng xanh. Lạnh quá thì quay về lều băng sưởi.", wait = "Năm mảnh, cứ chỗ nào lấp lánh là nó.",
		done = "Nhìn này, trong mảnh nào cũng có một vệt cong cong. Giống cái vảy, cháu nhỉ."},
	"bang_scales": {by = "floe", kind = "photo", what = "aurora", gemi = 60, title = "Chụp ảnh cực quang ban đêm",
		ask = "Mắt ta mờ rồi, nhìn lên chỉ thấy một vệt xanh. Cháu chụp dải sáng ấy cho ta, ta gí sát mắt vào xem có vảy thật không.",
		hint = "Cực quang chỉ hiện ban đêm, giữ T để đêm tới nhanh. Đêm rất lạnh, nhớ mang thuốc điều nhiệt.", wait = "Đợi trời tối, ngẩng lên mà chụp.",
		done = "Có vảy thật! Ta đã bảo mà. Ta đã bảo từ sáu mươi năm trước rồi."},
	"bang_camp": {by = "floe", kind = "deliver", to = "skerry", gemi = 55, title = "Mang súp nóng tới Skerry",
		ask = "Skerry ở một mình ngoài trại băng, ngại về làng. Cháu mang cho nó bình súp này, bảo là ta nấu dư.",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Ngoài làng có gấu trắng.", wait = "Trại băng, đi theo mũi chỉ. Nhớ bảo là nấu dư nhé.",
		done = "Nấu dư à. Năm nào bà ấy cũng nấu dư đúng một bình. …Ngon."},
	"bang_letter": {by = "floe", kind = "deliver", to = "tansy", gemi = 100, gift = {health = 1}, level = 1, title = "Mang thư tới Old Tansy",
		ask = "Ta viết thư cho Tansy ở Verdant, kẹp thêm mảnh băng sáng làm quà. Bưu điện thì đóng băng rồi. Cháu có tàu mà, nhỉ?",
		hint = "Old Tansy ở làng Woolwick, trên Verdant.", wait = "Làng Woolwick, trên Verdant. Tansy, bà cụ đeo kính ấy.",
		done = "Thư của Floe! Chữ bà ấy vẫn xiêu như cũ. Mảnh băng này để lên bệ cửa, tối nó sáng cả bếp."},
	"bang_lamp": {by = "floe", kind = "fish", fish = "ca_cuc_quang", n = 1, gemi = 100, level = 2, title = "Câu một con Borealis",
		ask = "Ta muốn nhìn con Borealis một lần nữa, xem vây nó có giống vảy trên trời không. Nhìn xong ta thả.",
		hint = "Borealis chỉ ở Aurora Mere, chỉ cắn câu ban đêm. Mang thuốc điều nhiệt.", wait = "Aurora Mere, ban đêm. Có hai điều kiện mà ai cũng quên một.",
		done = "Giống. Giống y như thế. Chắc nó là con cháu xa của con cá kia. Thôi, thả nó về nhé."},
}


func draw(form: String, _info := {}) -> void:
	match form:
		"igloo": _igloo(3.4, 5.3)
		"snow_hut": _igloo(3.0, 4.6)
		"ice_hall": _ice_hall()
		"sky_deck": _sky_deck()
		"ice_stall": _ice_stall()
		"fire_ring": _fire_ring()
		"ice_camp": _ice_camp()
		"cairn": _cairn()
		"ice_tower": _tower("9fb4c4", "6d8295", SNOW)
		"fish_rack": _fish_rack()
		"gate": _gate()
		"post": _post()
		"fence": _fence()
		"stone": hard.cone(Vector3(0, -0.10, 0), 0.56, 0.47, 0.15, 7, "cfdfea", 0.10)
		_: super(form)
	_things(form)


## Cửa, giường, ghế và những trò nhỏ, xem Handles.gd.
func _things(form: String) -> void:
	match form:
		"igloo", "snow_hut":
			_door(Vector3(0, 0.02, -5.02 if form == "igloo" else -4.32), 0.98, 2.03, "cloth", "8a6a52", {trim = "f6f1e6"})
			for x: float in [-1.2, 1.15]:
				_rest(Vector3(x, 0.68, 1.62 if form == "igloo" else 1.5), Vector3.BACK, {words = "nằm lên đống lông thú"})
			_seat(Vector3(0, 0.52, 0.85), Vector3.FORWARD, {words = "ngồi lên bệ tuyết"})
			_switch(Vector3(1.55, 0.9, -0.55))
			_use(Vector3(-1.55, 0.8, -0.45), "hơ tay trên đèn dầu", "fire_hit", ["Ấm nước reo khe khẽ", "Tay ấm rồi. Mũi thì chưa"], {sip = true, pitch = 0.9, db = -8.0, reach = 1.5})
		"ice_hall":
			for s: float in [-1.0, 1.0]:
				for i in 3:
					_seat(Vector3(s * 2.4, 0.59, -2.6 + i * 1.75), Vector3.BACK, {words = "ngồi xuống ghế băng"})
			_use(Vector3(0, 1.2, 2.8), "chạm vào con cá băng", "knock", ["Tiếng ngân trong vắt. Con cá này đẽo theo trí nhớ của ai đó", "Lạnh dính cả đệm tay. Đừng liếm thử"], {pitch = 1.7, db = -4.0})
		"sky_deck":
			_spyglass(Vector3(0.3, 4.4, 0.75), Vector3.FORWARD)
			_seat(Vector3(-1.2, 3.82, 0.9), Vector3.FORWARD, {words = "ngồi ngắm trời"})
		"fire_ring":
			for i in 5:
				var a := i * TAU / 5.0 + 0.6
				var out := Vector3(cos(a), 0, sin(a))
				_seat(out * 3.3 + Vector3(0, 0.55, 0), -out, {words = "ngồi bên bếp lửa"})
			_use(Vector3(0, 0.8, 0), "hơ tay bên lửa", "fire_hit", ["Cả làng góp củi, ai cũng được hơ", "Tuyết trên vai tan thành từng giọt"], {sip = true, pitch = 0.8, db = -5.0, reach = 2.4})
		"ice_camp":
			_rest(Vector3(-0.6, 0.24, 1.75), Vector3.BACK, {words = "chui vào lều nằm"})
			_seat(Vector3(3.0, 0.40, -0.55), Vector3.FORWARD, {words = "ngồi lên xe trượt", play = "giả vờ đang trượt", sound = "step_snow", lines = ["Vèo vèo! Xe không nhúc nhích, nhưng vẫn vui", "Rẽ trái! Rẽ phải! Tránh con gấu!"]})
			_use(Vector3(0.4, 0.6, -2.4), "hơ tay bên lửa", "fire_hit", ["Lửa liu riu, gió rít bên ngoài"], {sip = true, pitch = 0.8, db = -6.0})
		"cairn":
			_use(Vector3(0, 1.0, -0.5), "đặt thêm một viên đá", "step_stone", ["Người đá có thêm một cái cúc áo", "Đặt cho người đi sau biết đường", "Chắc chắn. Gió cỡ nào cũng không đổ"])
		"fish_rack":
			_use(Vector3(0, 1.4, 0), "xé một miếng cá khô", "step_wood", ["Dai, mặn, nhai mãi mới hết", "Lật mấy con còn lại cho khô đều, coi như trả công"], {sip = true, reach = 1.7})


func _gate() -> void:
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 2.3, 1.5, 0), Vector3(0.55, 3.6, 0.55), "cfe5f1")
		hard.cone(Vector3(s * 2.3, 3.3, 0), 0.42, 0.0, 0.8, 5, SNOW)
		_beam(soft, Vector3(s * 1.2, 3.05, 0), Vector3(s * 1.2, 2.9, 0), 0.05, "a9cbe0")
	_beam(hard, Vector3(-2.7, 3.15, 0), Vector3(2.7, 3.15, 0), 0.26, "a9cbe0")
	soft.box(Vector3(0, 2.55, 0), Vector3(2.9, 0.72, 0.12), "4f6f8a")


func _post() -> void:
	hard.cone(Vector3(0, -0.2, 0), 0.16, 0.12, 0.45, 7, "a9c6d8")
	_beam(hard, Vector3(0, 0, 0), Vector3(0, 2.45, 0), 0.13, "7f95a8")
	_beam(soft, Vector3(0, 2.35, 0), Vector3(0, 2.45, -0.55), 0.09, "7f95a8")
	_lantern(Vector3(0, 2.05, -0.5), 0.19)


func _fence() -> void:
	for i in 4:
		hard.box(Vector3(-0.94 + i * 0.62, 0.34, 0), Vector3(0.60, 0.72 + 0.16 * (i % 2), 0.36), ["e8f2f9", "d6e6f1", "f4f9fd"][i % 3])


## Lều băng: các khối tuyết xếp xoắn ốc, hầm vào thấp, lỗ thoát khí trên đỉnh, bệ ngủ cao, đèn dầu bên trong.
## Ánh đèn lọt qua các khe giữa những khối tuyết nên ban đêm cả vòm hồng lên.
func _igloo(r: float, reach: float) -> void:
	step = "snow"
	var flat := 0.94
	var wall := 0.30
	var gate := func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 1.12 and p.y < 2.18
	var dome := func(a: float, lat: float, out: float) -> Vector3: return Vector3(cos(a) * cos(lat), sin(lat) * flat, sin(a) * cos(lat)) * (r + out)
	var warm := Color("ffd2a0").srgb_to_linear()
	var inner := Color("e6eaf2").srgb_to_linear()
	var top := deg_to_rad(80.0)
	var rows := 12
	var segs := 34
	for j in rows:
		for i in segs:
			var a0 := TAU * i / segs
			var a1 := TAU * (i + 1) / segs
			var l0 := top * j / rows
			var l1 := top * (j + 1) / rows
			var q: Array[Vector3] = [dome.call(a0, l0, 0.0), dome.call(a1, l0, 0.0), dome.call(a1, l1, 0.0), dome.call(a0, l1, 0.0)]
			if q.any(gate):
				continue
			# Mặt trong quay vào giữa phòng.
			var c := hard.vary(inner)
			hard.tri(q[0], q[1], q[2], c, q[0] * 2.0)
			hard.tri(q[0], q[2], q[3], c, q[0] * 2.0)
			# Lớp nền sau các khe: màu lửa. Chỗ giáp hầm vào không có khối tuyết che thì là tuyết trơn.
			var bare: bool = q.any(func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 1.75 and p.y < 2.6)
			soft.glow = 0.0 if bare else 0.30
			for k in 4:
				q[k] *= (r + wall - 0.07) / r
			soft.tri(q[0], q[1], q[2], inner if bare else warm, Vector3.ZERO)
			soft.tri(q[0], q[2], q[3], inner if bare else warm, Vector3.ZERO)
			soft.glow = 0.0
	# Các khối tuyết, mỗi vòng leo cao thêm một hàng.
	var a := -PI * 0.5
	var tall := deg_to_rad(11.5)
	var lat := -tall  # vòng đầu nằm nửa dưới tuyết, nên chân tường kín
	while lat < top:
		var wide := 0.98 / (maxf(cos(lat), 0.25) * r)
		var next := lat + tall * wide / TAU
		var q: Array[Vector3] = []
		for c: Vector2 in [Vector2(0.02, 0.035), Vector2(0.965, 0.035), Vector2(0.965, 0.95), Vector2(0.02, 0.95)]:
			q.append(dome.call(a + wide * c.x, clampf(lerpf(lat, next, c.x) + tall * c.y, -0.01, top + 0.02), wall + hard.rng.randf_range(0.0, 0.04)))
		if not q.any(gate) and next + tall > 0.03:
			var color := hard.vary(Color(["f4f9fd", "e4eff7", "d6e6f1"][hard.rng.randi() % 3]).srgb_to_linear())
			hard.tri(q[0], q[1], q[2], color, Vector3.ZERO)
			hard.tri(q[0], q[2], q[3], color, Vector3.ZERO)
			for k in 4:
				var u := q[k]
				var v := q[(k + 1) % 4]
				var mid := (q[0] + q[2]) * 0.5
				soft.tri(u, v, v * 0.965, color * 0.86, mid)
				soft.tri(u, v * 0.965, u * 0.965, color * 0.86, mid)
		a += wide
		lat = next
	# Lỗ thoát khí.
	var rim: Array = []
	for i in 13:
		rim.append(dome.call(TAU * i / 12.0, top, wall * 0.5))
	hard.tube(rim, 0.20, 0.20, 6, SNOW)
	# Hầm vào: vòm bằng khối tuyết, thụt vào trong tới chỗ vòm đủ thấp.
	var from := -(sqrt(r * r - 2.55 * 2.55 / (flat * flat)) - 0.15)
	_arch_way(0.98, 0.52, from, -reach, 4)
	hard.box(Vector3(0, -0.55, 0), Vector3(1.9, 1.14, reach * 2.0 - 0.1), "dbe7f1")
	hard.cone(Vector3(0, -1.0, 0), r - 0.05, r - 0.05, 1.03, 22, "dfe9f2")
	# Bệ ngủ cao ở phía sau, trải lông thú.
	var ledge := PackedVector3Array()
	for i in 13:
		var b := deg_to_rad(12.0) + deg_to_rad(156.0) * i / 12.0
		ledge.append(Vector3(cos(b), 0, sin(b)) * (r - 0.08))
	var bed := Color("d3e2ee").srgb_to_linear()
	for i in 12:
		for y: float in [0.52]:
			hard.tri(ledge[i] + Vector3(0, y, 0), ledge[i + 1] + Vector3(0, y, 0), Vector3(0, y, ledge[0].z), bed, Vector3.ZERO)
	_slab(hard, [Vector3(ledge[0].x, 0, ledge[0].z), Vector3(ledge[12].x, 0, ledge[12].z), Vector3(ledge[12].x, 0.52, ledge[12].z), Vector3(ledge[0].x, 0.52, ledge[0].z)], Vector3(0, 0, 0.1), "c6d9e8", "eaf2f8")
	for f: Array in [[Vector3(-1.2, 0.58, 1.65), "8a6a52"], [Vector3(1.15, 0.58, 1.60), "a8879a"], [Vector3(0.0, 0.57, 2.2), "e8dcc8"]]:
		soft.blob(f[0], Vector3(0.95, 0.13, 0.62), f[1], 0.10, 10, 4)
		soft.blob(f[0] + Vector3(0.0, 0.14, 0.45), Vector3(0.36, 0.13, 0.20), "f6f1e6", 0.05, 8, 4)
	# Đèn dầu trên bệ đá, ấm nước treo phía trên.
	hard.cone(Vector3(-1.55, 0, -0.45), 0.34, 0.28, 0.44, 8, "8b97a3")
	soft.cone(Vector3(-1.55, 0.44, -0.45), 0.20, 0.30, 0.10, 10, "5c6570")
	soft.glow = 0.85
	for i in 5:
		soft.cone(Vector3(-1.72 + i * 0.085, 0.53, -0.45), 0.045, 0.0, 0.22 - 0.03 * absf(i - 2.0), 5, "ffc060")
	soft.glow = 0.0
	soft.blob(Vector3(-1.55, 1.10, -0.45), Vector3(0.20, 0.16, 0.20), "4b525c", 0.0, 9, 5)
	hard.box(Vector3(1.55, 0.26, -0.55), Vector3(0.8, 0.46, 0.55), "9a7a5c")
	soft.cone(Vector3(1.42, 0.49, -0.55), 0.09, 0.11, 0.18, 8, "d9e6f0")
	soft.blob(Vector3(1.75, 0.55, -0.5), Vector3(0.16, 0.07, 0.10), "e8a06a", 0.05, 7, 4)
	_light(Vector3(-0.5, 1.5, -0.1), r + 1.6, 1.9)
	_light(Vector3(0, 1.3, -reach - 0.3), 4.5, 0.8)
	smokes.append(Vector3(0, 3.4, 0))
	rooms.append(AABB(Vector3(-r, -0.3, -r + 0.4), Vector3(r * 2.0, r + 0.2, r * 2.0 - 0.4)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -reach), Vector3(1.9, 2.4, reach - r + 0.4)))


## Đại sảnh băng: mái vòm nhọn có gân như bộ xương cá lớn, cuối phòng là con cá bằng băng.
func _ice_hall() -> void:
	step = "stone"
	var shell := [Vector2(-4.5, -0.6), Vector2(-4.45, 1.6), Vector2(-3.9, 3.5), Vector2(-2.6, 5.2), Vector2(0, 6.7), Vector2(2.6, 5.2), Vector2(3.9, 3.5), Vector2(4.45, 1.6), Vector2(4.5, -0.6)]
	var door := [Vector2(-1.35, -0.6), Vector2(-1.35, 0.9), Vector2(-1.30, 1.9), Vector2(-0.85, 2.9), Vector2(0, 3.6), Vector2(0.85, 2.9), Vector2(1.30, 1.9), Vector2(1.35, 0.9), Vector2(1.35, -0.6)]
	var front := -5.2
	var back := 5.2
	hard.box(Vector3(0, -0.55, 0), Vector3(9.0, 1.20, 10.6), "cfe2ee")
	var bays := 6
	for k in bays:
		var z0 := lerpf(front, back, float(k) / bays)
		var z1 := lerpf(front, back, float(k + 1) / bays)
		for i in shell.size() - 1:
			var a: Vector2 = shell[i]
			var b: Vector2 = shell[i + 1]
			var ice := hard.vary(Color([ICE, "cfe5f1", "a9cde2"][(i + k) % 3]).srgb_to_linear())
			var mid := Vector3(0, 2.0, (z0 + z1) * 0.5)
			var q := [Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1)]
			hard.tri(q[0], q[1], q[2], ice, q[0] * 3.0 - mid * 2.0)
			hard.tri(q[0], q[2], q[3], ice, q[0] * 3.0 - mid * 2.0)
			for n in 4:
				q[n] = Vector3(q[n].x * 1.075, q[n].y * 1.055, q[n].z)
			hard.tri(q[0], q[1], q[2], ice, mid)
			hard.tri(q[0], q[2], q[3], ice, mid)
	# Gân vòm, từng nhịp một.
	for k in bays + 1:
		var z := lerpf(front, back, float(k) / bays)
		for i in shell.size() - 1:
			var a := Vector3(shell[i].x * 1.02, shell[i].y * 1.02, z)
			var b := Vector3(shell[i + 1].x * 1.02, shell[i + 1].y * 1.02, z)
			_beam(hard, a, b, 0.46, SNOW)
		if k < bays:
			soft.glow = 0.35
			for s: float in [-1.0, 1.0]:
				soft.box(Vector3(s * 4.32, 1.0, z + 0.87), Vector3(0.10, 1.3, 0.16), "9fe3ff")
			soft.glow = 0.0
	_gable(hard, Vector3(-4.5, -0.6, back - 0.15), Vector3(4.5, -0.6, back - 0.15), Vector3(0, 2.0, back - 0.15), Vector3(0, 0, 0.3), "b2d2e5")
	for z: float in [front, back]:
		for i in shell.size() - 1:
			var lift := Vector3(0, 0, 0.3)
			var a: Vector2 = shell[i]
			var b: Vector2 = shell[i + 1]
			if z == back:
				_gable(hard, Vector3(a.x, a.y, z - 0.15), Vector3(b.x, b.y, z - 0.15), Vector3(0, 2.0, z - 0.15), lift, "b2d2e5")
				continue
			var c: Vector2 = door[i]
			var d: Vector2 = door[i + 1]
			_slab(hard, [Vector3(a.x, a.y, z - 0.15), Vector3(b.x, b.y, z - 0.15), Vector3(d.x, d.y, z - 0.15), Vector3(c.x, c.y, z - 0.15)], lift, "c4deec", "c4deec")
			_beam(hard, Vector3(c.x, c.y, z), Vector3(d.x, d.y, z), 0.36, SNOW)
	# Hai hàng ghế và lối đi giữa.
	for s: float in [-1.0, 1.0]:
		for i in 3:
			hard.box(Vector3(s * 2.6, 0.30, -2.6 + i * 1.75), Vector3(2.3, 0.46, 0.62), "9cc4db")
			soft.box(Vector3(s * 2.6, 0.55, -2.6 + i * 1.75), Vector3(2.1, 0.08, 0.56), ["6f86b8", "a8596a", "c9a45c"][i])
	soft.box(Vector3(0, 0.06, -0.6), Vector3(1.5, 0.03, 8.0), "4a6a9a")
	# Con cá bằng băng, đẽo theo trí nhớ.
	hard.box(Vector3(0, 0.42, 3.55), Vector3(3.4, 0.80, 1.3), "8fb9d2")
	soft.glow = 0.16
	var spine := [Vector3(-1.9, 1.9, 3.6), Vector3(-1.1, 2.15, 3.55), Vector3(0.0, 2.55, 3.5), Vector3(1.0, 2.75, 3.55), Vector3(1.7, 2.65, 3.6)]
	var thick := [0.14, 0.40, 0.66, 0.60, 0.26]
	for i in 4:
		soft.tube([spine[i], spine[i + 1]], thick[i], thick[i + 1], 9, "cdeeff")
	soft.glow = 0.40
	for i in 16:
		var u := 0.18 + 0.045 * i
		var at := (spine[int(u * 4.0)] as Vector3).lerp(spine[int(u * 4.0) + 1], fposmod(u * 4.0, 1.0))
		soft.blob(at + Vector3(0, 0.12 * ((i % 3) - 1), -0.52), Vector3(0.13, 0.11, 0.05), "ffe9b0", 0.0, 6, 4)
	soft.glow = 0.16
	for s: float in [-1.0, 1.0]:
		_slab(soft, [Vector3(-1.85, 1.9, 3.6), Vector3(-2.7, 1.9 + s * 0.85, 3.6), Vector3(-2.3, 1.9 + s * 0.25, 3.6), Vector3(-1.8, 1.9 + s * 0.1, 3.6)], Vector3(0, 0, 0.08), "a9dcf6", "a9dcf6")
		_slab(soft, [Vector3(-0.3, 2.5 + s * 0.5, 3.55), Vector3(-0.8, 2.5 + s * 1.35, 3.55), Vector3(0.5, 2.6 + s * 1.05, 3.55), Vector3(0.7, 2.7 + s * 0.5, 3.55)], Vector3(0, 0, 0.08), "a9dcf6", "a9dcf6")
	soft.glow = 0.0
	soft.blob(Vector3(1.42, 2.82, 3.12), Vector3.ONE * 0.09, "20304a", 0.0, 7, 5)
	_beam(hard, Vector3(-0.6, 0.8, 3.55), Vector3(-0.3, 2.1, 3.55), 0.18, ICE)
	_beam(hard, Vector3(0.8, 0.8, 3.55), Vector3(0.7, 2.3, 3.55), 0.18, ICE)
	# Đèn chùm bằng băng.
	_beam(soft, Vector3(0, 6.4, -1.0), Vector3(0, 4.5, -1.0), 0.05, DEEP)
	for i in 8:
		var a := i * TAU / 8.0
		var out := Vector3(cos(a) * 0.95, 4.35, -1.0 + sin(a) * 0.95)
		soft.cone(out + Vector3(0, -0.55, 0), 0.0, 0.10, 0.5, 5, "dff4ff")
		soft.glow = 0.75
		soft.blob(out + Vector3(0, 0.10, 0), Vector3(0.07, 0.13, 0.07), glow, 0.0, 6, 4)
		soft.glow = 0.0
		_beam(soft, Vector3(0, 4.5, -1.0), out, 0.05, ICE)
	_light(Vector3(0, 3.8, -1.0), 8.5, 1.9)
	_light(Vector3(0, 2.4, 1.9), 6.0, 1.3)
	_light(Vector3(0, 2.6, front - 1.2), 6.5, 0.9)
	_lantern(Vector3(-1.75, 2.4, front - 0.35), 0.18)
	_lantern(Vector3(1.75, 2.4, front - 0.35), 0.18)
	rooms.append(AABB(Vector3(-4.4, -0.3, front), Vector3(8.8, 6.8, back - front)))


## Đài ngắm cực quang: tháp tròn bằng khối băng, dốc xoắn quanh thân, trên mặt đài có ống nhòm.
func _sky_deck() -> void:
	step = "snow"
	var high := 3.4
	for y in 6:
		for i in 14:
			var a := (i + 0.5 * (y % 2)) * TAU / 14.0
			var b := a + TAU / 14.0 * 0.96
			var r := 2.45 + hard.rng.randf_range(0.0, 0.05)
			var q := [Vector3(cos(a) * r, -0.5 + y * 0.64, sin(a) * r), Vector3(cos(b) * r, -0.5 + y * 0.64, sin(b) * r)]
			_slab(hard, [q[0], q[1], q[1] + Vector3(0, 0.61, 0), q[0] + Vector3(0, 0.61, 0)], Vector3(-cos((a + b) * 0.5), 0, -sin((a + b) * 0.5)) * 0.25, "a9cbe0", ["dcebf5", "c9dfed", "eaf4fb"][(i + y) % 3])
	hard.cone(Vector3(0, high - 0.15, 0), 2.75, 2.75, 0.15, 14, "e6f1f8")
	var n := 22
	var total := deg_to_rad(285.0)
	for i in n:
		var a := -PI * 0.5 + total * i / n
		var b := -PI * 0.5 + total * (i + 1) / n
		var y0 := high * i / n
		var y1 := high * (i + 1) / n
		var q := [Vector3(cos(a) * 2.35, y0 - 0.5, sin(a) * 2.35), Vector3(cos(a) * 3.85, y0 - 0.5, sin(a) * 3.85), Vector3(cos(b) * 3.85, y1 - 0.5, sin(b) * 3.85), Vector3(cos(b) * 2.35, y1 - 0.5, sin(b) * 2.35)]
		_slab(hard, q, Vector3(0, 0.5, 0), "f2f8fc", "b9d5e6")
		if i % 3 == 2:
			_beam(soft, Vector3(cos(b) * 3.75, y1 - 0.1, sin(b) * 3.75), Vector3(cos(b) * 3.75, y1 + 0.75, sin(b) * 3.75), 0.12, "9fc3d9")
	# Lan can chừa lối vào ở cuối dốc.
	var gap := -PI * 0.5 + total
	for i in 14:
		var a := gap + 0.25 + (TAU - 0.95) * i / 13.0
		hard.box(Vector3(cos(a) * 2.6, high + 0.40, sin(a) * 2.6), Vector3(0.22, 0.80, 0.22), "cfe5f1")
	for i in 13:
		var a := gap + 0.25 + (TAU - 0.95) * i / 13.0
		var b := gap + 0.25 + (TAU - 0.95) * (i + 1) / 13.0
		_beam(hard, Vector3(cos(a) * 2.6, high + 0.82, sin(a) * 2.6), Vector3(cos(b) * 2.6, high + 0.82, sin(b) * 2.6), 0.16, SNOW)
	hard.cone(Vector3(0.3, high, 0.3), 0.20, 0.10, 1.05, 7, "5c6b7a")
	soft.tube([Vector3(0.3, high + 1.0, 0.75), Vector3(0.3, high + 1.35, 0.1), Vector3(0.3, high + 1.75, -0.7)], 0.12, 0.19, 9, "c9a45c")
	hard.box(Vector3(-1.2, high + 0.22, 0.9), Vector3(1.4, 0.40, 0.45), "9cc4db")
	_lantern(Vector3(cos(gap + 0.25) * 2.6, high + 1.12, sin(gap + 0.25) * 2.6), 0.18)
	_lantern(Vector3(1.4, 1.75, -2.9), 0.18)
	_beam(soft, Vector3(1.4, 0, -2.95), Vector3(1.4, 2.1, -2.95), 0.10, DARK)
	_light(Vector3(0, high + 1.3, 0), 6.0, 0.8)
	_light(Vector3(1.4, 1.7, -3.4), 6.5, 1.0)


func _ice_stall() -> void:
	step = "snow"
	sign_at = Vector3(0, 2.62, -1.62)
	for i in 4:
		hard.box(Vector3(-1.2 + i * 0.8, 0.50, -0.85), Vector3(0.77, 1.05, 0.62), ["cfe5f1", "b5d5e7", "dcebf5"][i % 3])
	hard.box(Vector3(0, 1.08, -0.88), Vector3(3.5, 0.12, 0.92), "9a7a5c")
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 1.65, 0, -1.0), Vector3(s * 1.65, 2.35, -1.0), 0.12, DARK)
		_beam(hard, Vector3(s * 1.65, 0, 1.1), Vector3(s * 1.65, 2.85, 1.1), 0.12, DARK)
	_slab(soft, [Vector3(-2.0, 2.30, -1.5), Vector3(2.0, 2.30, -1.5), Vector3(2.0, 2.90, 1.4), Vector3(-2.0, 2.90, 1.4)], Vector3(0, 0.10, 0), "b0705a", "8a5240")
	for i in 6:
		soft.blob(Vector3(-1.7 + i * 0.68, 2.33, -1.52), Vector3(0.36, 0.10, 0.12), "fbfdff", 0.10, 7, 4)
	hard.box(Vector3(0, 0.85, 1.25), Vector3(3.2, 1.7, 0.30), "8a6a4c")
	for i in 6:
		soft.cone(Vector3(-1.2 + i * 0.48, 1.72, 1.25), 0.10, 0.10, 0.24, 7, ["5cc8ff", "ff5a5f"][i % 2])
		soft.cone(Vector3(-1.2 + i * 0.48, 1.96, 1.25), 0.05, 0.04, 0.10, 6, "e8dcc0")
	for i in 3:
		soft.cone(Vector3(-1.1 + i * 0.4, 1.14, -0.9), 0.10, 0.10, 0.24, 7, "5cc8ff" if i % 2 == 0 else "ff5a5f")
	_lantern(Vector3(1.35, 2.0, -1.1), 0.18)
	_light(Vector3(0.9, 1.9, -1.6), 6.5, 1.2)


func _fire_ring() -> void:
	for i in 11:
		var a := i * TAU / 11.0
		hard.blob(Vector3(cos(a) * 1.05, 0.14, sin(a) * 1.05), Vector3(0.30, 0.24, 0.26), ["74879c", "8496a8", "667a8e"][i % 3], 0.14, 7, 5)
	_fire(Vector3(0, 0.03, 0), 0.85)
	for i in 5:
		var a := i * TAU / 5.0 + 0.6
		var mid := Vector3(cos(a), 0, sin(a)) * 3.3
		var side := Vector3(-sin(a), 0, cos(a)) * 0.75
		hard.tube([mid - side + Vector3(0, 0.24, 0), mid + side + Vector3(0, 0.24, 0)], 0.25, 0.25, 8, "8a6a52")
		soft.blob(mid + Vector3(0, 0.50, 0), Vector3(0.62, 0.07, 0.26), "f6fafd", 0.10, 8, 4)
	_light(Vector3(0, 1.2, 0), 12.0, 2.2, true)
	heat = 5.0
	smokes.append(Vector3(0, 1.2, 0))


func _ice_camp() -> void:
	# Lều da thú hình nón, đống lửa và cái xe trượt.
	var hide := "a8866a"
	for i in 9:
		var a := deg_to_rad(-90.0 + 26.0) + deg_to_rad(308.0) * i / 9.0
		var b := deg_to_rad(-90.0 + 26.0) + deg_to_rad(308.0) * (i + 1) / 9.0
		var o := Vector3(-0.6, 0, 1.5)
		_slab(hard, [o + Vector3(cos(a) * 1.9, 0, sin(a) * 1.9), o + Vector3(cos(b) * 1.9, 0, sin(b) * 1.9), o + Vector3(cos(b) * 0.12, 3.3, sin(b) * 0.12), o + Vector3(cos(a) * 0.12, 3.3, sin(a) * 0.12)], Vector3(cos((a + b) * 0.5), 0.3, sin((a + b) * 0.5)) * 0.06, hide if i % 2 else "96765c", "7a5a44")
	for i in 5:
		var a := i * TAU / 5.0
		_beam(soft, Vector3(-0.6, 3.1, 1.5), Vector3(-0.6 + cos(a) * 0.35, 4.0, 1.5 + sin(a) * 0.35), 0.07, DARK)
	soft.blob(Vector3(-0.6, 0.12, 1.9), Vector3(1.1, 0.12, 0.7), "e8dcc8", 0.1, 9, 4)
	for i in 8:
		var a := i * TAU / 8.0
		hard.blob(Vector3(0.4 + cos(a) * 0.6, 0.12, -2.4 + sin(a) * 0.6), Vector3(0.22, 0.17, 0.20), "74879c", 0.14, 6, 4)
	_fire(Vector3(0.4, 0.02, -2.4), 0.5)
	for s: float in [-0.35, 0.35]:
		hard.tube([Vector3(3.0 + s, 0.42, -1.5), Vector3(3.0 + s, 0.08, -1.1), Vector3(3.0 + s, 0.06, 1.0)], 0.05, 0.05, 5, DARK)
	hard.box(Vector3(3.0, 0.34, 0.0), Vector3(0.9, 0.10, 1.9), PALE)
	soft.blob(Vector3(3.0, 0.62, 0.2), Vector3(0.40, 0.28, 0.62), "6f86b8", 0.08, 8, 5)
	_lantern(Vector3(-0.6, 2.35, -0.35), 0.17)
	_light(Vector3(0.4, 1.0, -2.4), 8.5, 1.6, true)
	heat = 5.5
	smokes.append(Vector3(0.4, 1.0, -2.4))


## Người đá: chồng đá xếp thành hình người giang tay chỉ về phía làng.
func _cairn() -> void:
	var tone := ["74879c", "8a9bab", "64788c"]
	for b: Array in [[Vector3(-0.62, 0.45, 0), Vector3(0.42, 0.55, 0.42)], [Vector3(0.62, 0.45, 0), Vector3(0.42, 0.55, 0.42)], [Vector3(-0.58, 1.30, 0), Vector3(0.40, 0.42, 0.40)], [Vector3(0.58, 1.30, 0), Vector3(0.40, 0.42, 0.40)],
			[Vector3(0, 1.95, 0), Vector3(1.15, 0.30, 0.52)], [Vector3(0, 2.55, 0), Vector3(0.62, 0.42, 0.45)], [Vector3(0, 3.12, 0), Vector3(1.75, 0.24, 0.42)], [Vector3(0, 3.70, 0), Vector3(0.42, 0.42, 0.40)]]:
		hard.blob(b[0], b[1], tone[int(b[0].y * 3.0) % 3], 0.10, 8, 5)
		soft.blob(b[0] + Vector3(0, b[1].y * 0.82, 0), b[1] * Vector3(0.82, 0.25, 0.82), "f4f9fd", 0.10, 8, 4)
	_beam(soft, Vector3(1.55, 3.0, 0), Vector3(1.55, 2.45, 0), 0.03, DARK)
	_lantern(Vector3(1.55, 2.25, 0), 0.20)
	_light(Vector3(1.4, 2.1, -0.5), 8.0, 1.1)


func _fish_rack() -> void:
	for x: float in [-2.2, 0.0, 2.2]:
		for s: float in [-1.0, 1.0]:
			_beam(hard, Vector3(x, 0, s * 0.9), Vector3(x, 2.5, -s * 0.12), 0.12, DARK)
	for y: float in [1.55, 2.25]:
		_beam(hard, Vector3(-2.6, y, 0), Vector3(2.6, y, 0), 0.09, WOOD)
		for i in 9:
			var at := Vector3(-2.3 + i * 0.56, y - 0.34, 0)
			soft.blob(at, Vector3(0.10, 0.27, 0.05), ["9fb8c9", "c9a08a", "b0c4a8"][i % 3], 0.05, 6, 5)
			soft.cone(at + Vector3(0, -0.36, 0), 0.10, 0.02, 0.14, 4, "8aa2b4")
	hard.box(Vector3(2.9, 0.32, -1.6), Vector3(0.9, 0.64, 0.7), "9a7a5c")
	soft.blob(Vector3(2.9, 0.70, -1.6), Vector3(0.38, 0.12, 0.28), "9fb8c9", 0.12, 7, 4)
	_beam(hard, Vector3(-3.0, 0, -1.6), Vector3(-3.0, 2.1, -1.6), 0.10, DARK)
	_lantern(Vector3(-3.0, 2.25, -1.6), 0.20)
	_light(Vector3(-2.7, 2.1, -1.9), 7.5, 1.0)
