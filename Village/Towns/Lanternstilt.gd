class_name Lanternstilt
extends VillageForms
## Làng quạ ở Mudgrave: nhà sàn trên bùn, cầu ván nối nhau, mái nhọn vẹo, đèn lồng xanh lam, tháp chuông ở giữa.

const WALL := ["6f6272", "7b6d7c", "655968"]
const ROOF := ["433a5e", "4c4269", "3b3354"]
const LOG := "4d4047"
const WAX := "efe6d2"
const BONE := "cfc8c0"

const PLACE := {name = "Lanternstilt", hello = "Đèn xanh treo dọc cầu ván. Đằng xa có tiếng chuông, rồi tiếng ai chào.",
	lamp = "7fe8d8", sign = "4a4a72", trees = "dead_tree", many = 9, plain = true, high = 1.0, gate = -24.0,
	note = "Vặn lửa nhỏ. Nhỏ nữa. Nhỏ như nói chuyện trong nghĩa địa, chỉ vừa đủ cho người bên cạnh nghe.",
	works = [
		{form = "stilt_house", at = Vector2(-14, -9), r = 3.6, own = "corva"},
		{form = "stilt_house", at = Vector2(14.5, -8.5), r = 3.6, own = "pluck"},
		{form = "stilt_house", at = Vector2(-17, 8), r = 3.6, own = "wick"},
		{form = "potion_shop", at = Vector2(8.5, 13), r = 3.6, counter = true},
		{form = "candle_shrine", at = Vector2(-3.5, 17.5), r = 3.4},
		{form = "dock", at = Vector2(18.5, 6), r = 2.8},
		{form = "bell_tower", at = Vector2(0, 0), r = 2.4},
	],
	decks = [
		{a = Vector2(0, 0), half = 6.5}, {a = Vector2(-14, -9), half = 5.0}, {a = Vector2(14.5, -8.5), half = 5.0}, {a = Vector2(-17, 8), half = 5.0},
		{a = Vector2(8.5, 13), half = 4.5}, {a = Vector2(-3.5, 17.5), half = 4.6}, {a = Vector2(18.5, 6), half = 5.0},
		{a = Vector2(0, 0), b = Vector2(-14, -9), half = 1.1}, {a = Vector2(0, 0), b = Vector2(14.5, -8.5), half = 1.1}, {a = Vector2(0, 0), b = Vector2(-17, 8), half = 1.1},
		{a = Vector2(0, 0), b = Vector2(8.5, 13), half = 1.1}, {a = Vector2(0, 0), b = Vector2(-3.5, 17.5), half = 1.1}, {a = Vector2(0, 0), b = Vector2(18.5, 6), half = 1.1},
		{a = Vector2(0, 0), b = Vector2(0, -25), half = 1.3},
	],
	ramps = [[Vector2(0, -24.9), Vector2(0, -29), 1.3], [Vector2(-21.3, 10.0), Vector2(-24.9, 11.7), 1.1], [Vector2(18.7, -10.9), Vector2(22.2, -13.0), 1.1], [Vector2(-4.4, 21.9), Vector2(-5.2, 25.8), 1.1], [Vector2(23.1, 7.5), Vector2(26.9, 8.7), 1.1]],
	nodes = [Vector2(4.66, 1.51), Vector2(2.68, 4.10), Vector2(-0.96, 4.80), Vector2(-4.43, 2.09), Vector2(-4.12, -2.65), Vector2(0, -4.9), Vector2(4.23, -2.48),
		Vector2(16.1, 5.22), Vector2(6.64, 10.15), Vector2(-2.87, 14.36), Vector2(-13.47, 6.34), Vector2(-10.72, -6.89), Vector2(0, -19), Vector2(11.14, -6.53)],
	links = [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 0], [0, 7], [1, 8], [2, 9], [3, 10], [4, 11], [5, 12], [6, 13]],
	lamps = [Vector2(4.75, 3.6), Vector2(-3.65, 4.7), Vector2(-5.95, -0.3), Vector2(-2.9, -5.2), Vector2(3.0, -5.15), Vector2(1.22, -12), Vector2(-1.22, -18)],
	spots = [{form = "old_grave", near = 235.0, name = "Khu mộ xa"}, {form = "marsh_hut", name = "Chòi đầm lầy"}, {form = "beached_boat", name = "Thuyền mắc cạn"},
		{form = "lantern_tree", name = "Cây treo đèn"}, {form = "moon_gate", name = "Cổng trăng"}],
	stall = {goods = ["cloak"], name = "QUẦY CỦA MAGS", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"corva": {home = "bun", name = "Granny Corva", guest = "Ổ rơm mới đấy. Lông quạ là của ta, đừng lấy", form = "crow", size = 1.02, job = true, wool = "3a3550", wear = {glasses = "d8c070", shawl = "7a5a8f"},
		day = [Vector2(-10.72, -6.89), Vector2(-4.12, -2.65), Vector2(-2.87, 14.36)], night = Vector2(-10.72, -6.89),
		says = [["Vào đi, lau chân ở thảm. Bùn ngoài kia dai lắm, dai hơn cả chuyện cũ.", "Đèn xanh là để người lạc biết lối về. Người chết biết lối rồi, họ chỉ mượn để đọc sách."],
			["Đêm nào ta cũng gõ chuông một tiếng. Ai nghe thấy thì biết mình chưa bị quên.", "Cá sấu không lên cầu được. Chúng nó thử một lần, trơn quá, ngượng nên thôi."],
			["Có bà cụ tai nhọn từng đi dọc dãy mộ, đọc to những cái tên bà ấy nhớ. Mấy tấm bia đứng thẳng lên hẳn.", "Trong rừng có một bà nhện. Bà ấy cứ hỏi thăm người bạn đã bắt tay mình mãi."],
			["Bà cụ ấy ngồi đây sưởi chân, nhờ ta giữ hộ mảnh giấy. Bà ấy dặn: đưa cho đứa nào biết nói khẽ. Cháu nói khẽ được rồi."]]},
	"pluck": {home = "bun", name = "Captain Pluck", guest = "Ngủ đi, ta gác cho. Quạ không ngủ gật bao giờ", form = "crow", size = 1.08, job = true, wool = "2c3040", wear = {hat = "captain", scarf = "a8483a"},
		day = [Vector2(16.1, 5.22), Vector2(11.14, -6.53), Vector2(4.66, 1.51)], night = Vector2(11.14, -6.53),
		says = [["Đội thuyền Mudgrave xin chào. Đội có một thuyền. Thuyền có một lỗ.", "Đứng sát mép cầu thì nhìn xuống trước đã. Có những khúc gỗ biết chớp mắt."],
			["Tôi đuổi theo Old Snaggletooth ba mươi năm rồi. Có hôm nó đuổi theo tôi, coi như hoà.", "Quạ biết bay chứ. Nhưng đi thuyền thì mới gọi là thuyền trưởng được."],
			["Hồi xưa có đoàn tàu ghé hỏi mua thuyền tôi để đi bắt một con cá sáng. Tôi bảo thuyền thủng. Họ bảo cá cũng to lắm."],
			["Bao giờ vá xong thuyền, tôi chở bạn đi một vòng quanh đầm. Vá từ năm ngoái rồi, sắp xong."]]},
	"wick": {home = "bun", name = "Wick", guest = "Em để lại một ngọn nến cho đỡ sợ nhé", form = "crow", size = 0.98, wool = "453c4c", wear = {hat = "tophat", tone = "2a2636", apron = "8a7a5c"},
		day = [Vector2(-13.47, 6.34), Vector2(-0.96, 4.80), Vector2(0, -19), Vector2(4.23, -2.48)], night = Vector2(-13.47, 6.34),
		says = [["Tôi thắp đèn. Tắt thì thắp lại. Gió với tôi chơi trò này từ bé.", "Bốn mươi hai ngọn. Đếm hộ tôi đi, hôm nào đếm cũng ra số khác."],
			["Có mấy quả bí ngoài mê cung biết cười. Tôi không thắp tụi nó, tụi nó cười to quá."],
			["Dầu đèn này nấu từ nấm sáng. Mùi hơi giống tất cũ, mà ánh sáng thì đẹp."],
			["Tôi chừa cho bạn một ngọn ở đầu cầu. Bạn đi vắng thì nó sáng hơn một chút."]]},
	"nib": {home = "bun", name = "Nib", form = "crow", size = 0.70, wool = "544a66", wear = {hat = "bow", tone = "7fe8d8"},
		day = [Vector2(-4.43, 2.09), Vector2(2.68, 4.10), Vector2(0, -4.9), Vector2(-2.87, 14.36), Vector2(16.1, 5.22)], night = Vector2(-0.96, 4.80),
		says = [["Cháu chào chú bằng tiếng người nhé. Tiếng quạ nghe như đang mắng.", "Cháu nhặt được nhiều thứ lấp lánh lắm. Chú đừng để hở túi."],
			["Buổi tối có người vỗ tay ở dãy mộ. Cháu hát, họ vỗ tay. Khán giả ngoan nhất đấy."],
			["Cháu bay chưa giỏi. Cháu rơi thì giỏi. Rơi xuống bùn không đau đâu, chỉ bị giặt."],
			["Cháu cho chú cái cúc áo này. Nó không lấp lánh, nhưng cháu thích nó nhất."]]},
	"mags": {home = "bun", name = "Mags", form = "crow", size = 1.0, keeper = true, wool = "2a2a34", wear = {hat = "hood", tone = "4a3a6a", apron = "b8a8c8"},
		says = [["Thuốc che giấu đây. Uống vào thì cá sấu tưởng bạn là gió. Gió có mùi cá, nhưng nó không để ý đâu."]]},
	"hollow": {home = "bun", name = "Hollow", form = "crow", size = 1.10, spot = 0, wool = "3c3a3e", wear = {hat = "tophat", tone = "1f1d26", scarf = "7fae9a"},
		day = [Vector2(2.6, -2.6), Vector2(-2.6, -2.8)], night = Vector2(2.0, -1.5),
		says = [["Tôi trông mộ. Việc nhẹ. Chưa ai đứng dậy phàn nàn.", "Nói khẽ thôi nhé. Không phải họ ngủ, họ đang nghe."],
			["Bia ở đây không có tên. Tôi gọi đại: ông Cao, bà Nghiêng, cậu Nứt. Họ có vẻ thích."],
			["Có một tối, cả dãy mộ cùng sáng lên một lát. Trên trời có cái gì đó rất dài bơi qua, chậm lắm."],
			["Khi nào bạn tìm thấy nó thì nói với nó là chỗ này vẫn ổn. Có người trông."]]},
}

const JOBS := {
	"bun_whisker": {by = "pluck", kind = "fish", fish = "ca_tre", n = 2, gemi = 45, title = "Câu Gravewhisker cho Captain Pluck",
		ask = "Thuỷ thủ đoàn phải ăn thì mới vá thuyền được. Cho tôi hai con Gravewhisker, tôi hứa vá thêm nửa cái lỗ.",
		hint = "Có ở mọi kênh bùn. Canh chừng cá sấu, chúng tấn công cả lúc bạn đang câu.", wait = "Gravewhisker, có râu, nằm dưới bia mộ cho mát.",
		done = "Ăn xong là vá. Chắc là vá. Ngày mai vá."},
	"bun_croc": {by = "pluck", kind = "photo", what = "croc", gemi = 70, title = "Chụp ảnh một con cá sấu",
		ask = "Tôi cần treo ảnh cá sấu ở bến thuyền, ghi là cấm vào. Nó không biết đọc nên phải có hình. Bạn chụp giúp tôi một con thật dữ nhé?",
		hint = "Cá sấu rất dữ. Uống thuốc che giấu, hoặc giữ R soi ống nhòm rồi bấm P từ xa.", wait = "Cá sấu, rõ hàm răng. Đứng xa mà chụp, tôi còn cần bạn.",
		done = "Tuyệt! Treo lên một cái là hai con quay đầu. Chắc tụi nó tưởng là gương."},
	"bun_snag": {by = "pluck", kind = "fish", fish = "ca_sau", n = 1, gemi = 100, level = 1, title = "Câu Old Snaggletooth",
		ask = "Ba mươi năm, tôi với nó. Giờ lưng tôi đau rồi. Bạn câu nó lên một lần đi, chỉ để tôi nhìn thẳng vào mắt nó.",
		hint = "Nó ở Snaggletooth Bog, chấm xanh rêu trên bản đồ. Quanh hồ có cá sấu.", wait = "Snaggletooth Bog. Răng nó mọc ngang, gặp là biết.",
		done = "Chúng tôi nhìn nhau một lúc. Nó già hơn tôi tưởng. Tôi thả nó đi. Mai đuổi tiếp."},
	"bun_marsh": {by = "pluck", kind = "zone", planet = "bun", gemi = 95, gift = {cloak = 1}, level = 1, title = "Vượt Snoozing Croc Marsh",
		ask = "Trong Snoozing Croc Marsh có ba ngọn đèn báo cho thuyền về. Hai chục con cá sấu nằm ngủ quanh đó. Bạn đi khẽ hơn tôi, tôi có cái chân gỗ. Đùa đấy, chân thật, nhưng kêu.",
		hint = "Snoozing Croc Marsh là khu khó: đừng chạy, đừng giẫm cành khô. Mang theo bình máu.", wait = "Ba ngọn đèn, rồi mở rương. Rón rén thôi.",
		done = "Từ bến nhìn thấy cả ba! Giờ chỉ cần một con thuyền không thủng."},
	"bun_glow": {by = "corva", kind = "gather", what = "glowcap", n = 5, gemi = 50, title = "Hái nấm sáng",
		ask = "Đèn của làng thắp bằng dầu nấm sáng, mà hũ dầu thì cạn rồi. Cháu hái cho ta năm cây nhé? Hái xong đừng liếm tay.",
		hint = "Nấm phát sáng xanh trên các gò đất. Ngoài làng có cá sấu.", wait = "Năm cây nấm sáng. Ban đêm dễ thấy hơn, mà cá sấu cũng dễ thấy cháu hơn.",
		done = "Tươi quá. Tối nay đèn đầu cầu sẽ sáng tới tận ngoài đầm."},
	"bun_candle": {by = "corva", kind = "deliver", to = "hollow", gemi = 55, title = "Mang nến tới khu mộ xa",
		ask = "Hollow trông khu mộ xa, một mình với một ngọn nến. Ngọn đó sắp hết rồi. Cháu mang cho nó bó này, kẻo nó phải kể chuyện trong bóng tối.",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Đi trên gò cao thì ít gặp cá sấu.", wait = "Khu mộ xa, đi theo mũi chỉ. Tới nơi thì nói khẽ.",
		done = "Vừa kịp. Ngọn cũ mới tắt lúc bạn bước tới. Mọi người ở đây gửi lời cảm ơn."},
	"bun_bones": {by = "corva", kind = "fish", fish = "ca_xuong", n = 1, gemi = 75, level = 1, title = "Câu một con Barebones",
		ask = "Nib nhà ta sợ bộ xương. Ta định cho nó xem con Barebones bơi, để nó biết xương cũng biết vẫy đuôi. Cháu câu lên một con nhé?",
		hint = "Barebones chỉ cắn câu khi trời tối. Giữ T để đêm tới nhanh.", wait = "Ban đêm, kênh nào cũng có. Nhẹ tay, nó dễ rụng.",
		done = "Nib đặt tên cho nó là Lách Cách, rồi thả nó đi. Từ giờ hết sợ nhé."},
	"bun_oil": {by = "corva", kind = "deliver", to = "barley", gemi = 100, gift = {health = 1}, level = 1, title = "Mang dầu đèn tới Barley",
		ask = "Ở Verdant có anh Barley, kho lúc nào cũng tối om. Ta gửi cho anh ấy một hũ dầu nấm. Cháu bay ngang thì ghé giúp ta. Dặn là đừng nếm.",
		hint = "Barley ở làng Woolwick, trên Verdant.", wait = "Làng Woolwick, trên Verdant. Anh cừu đội mũ, đeo tạp dề ấy.",
		done = "Dầu của bà Corva! Mùi thì… thôi, sáng là được. Mà bà ấy dặn đừng nếm phải không? Hơi muộn."},
}


func draw(form: String, _info := {}) -> void:
	step = "wood"
	match form:
		"stilt_house": _house()
		"potion_shop": _shop()
		"candle_shrine": _shrine()
		"dock": _dock()
		"bell_tower": _bell_tower()
		"old_grave": _old_grave()
		"marsh_hut": _hut()
		"beached_boat": _boat()
		"lantern_tree": _lantern_tree()
		"moon_gate": _moon_gate()
		"gate": _gate()
		"post": _post()
		_: super(form)
	_things(form)


## Cửa, giường, ghế và những trò nhỏ, xem Handles.gd.
func _things(form: String) -> void:
	match form:
		"stilt_house":
			_door(Vector3(0, 0.0, -1.42), 0.71, 2.08, "hinge", "6d4a5a")
			_rest(Vector3(-1.05, 0.47, 2.0), Vector3.BACK, {words = "cuộn mình vào ổ rơm"})
			_seat(Vector3(0.75, 0.45, 0.35), Vector3.RIGHT)
			_use(Vector3(1.6, 1.0, 0.75), "thổi nến, tắt đèn", "door_cloth", [], {lamp = true, reach = 1.6, db = -6.0})
			_use(Vector3(-1.75, 0.8, -2.05), "gõ vào quả bí", "knock", ["Bộp bộp. Chín rồi, nấu súp được", "Quả bí nhìn lại. Chắc tại ánh đèn"], {pitch = 1.3, reach = 1.5})
		"shrine":
			_use(Vector3(0, 0.5, -0.5), "thắp thêm một ngọn nến", "fire_hit", ["Một ngọn cho bà. Bà chỉ đi câu chưa về thôi", "Một ngọn cho con cá đã đi", "Một ngọn cho người chưa kịp gặp"], {pitch = 1.5, db = -8.0})
			for s: float in [-1.0, 1.0]:
				_seat(Vector3(s * 2.7, 0.47, -0.4), Vector3(-s, 0, 0))
		"dock":
			_seat(Vector3(6.4, -0.56, 1.35), Vector3.FORWARD, {words = "bước xuống thuyền", reach = 2.5, play = "khua mái chèo", sound = "swim", lines = ["Thuyền còn buộc dây. Chèo cho đỡ buồn chân", "Bùn sủi bọt. Có con gì vừa lặn xuống"]})
			_use(Vector3(-3.0, 1.3, 2.2), "quay cần cẩu", "ratchet", ["Thùng hàng nhích lên một gang, rồi lại tụt xuống", "Cót két. Dây này sắp phải thay rồi"])
		"bell_tower":
			_beam(soft, Vector3(0, 7.05, 0), Vector3(0, 1.5, 0), 0.04, "b3a48c")
			soft.blob(Vector3(0, 1.42, 0), Vector3(0.09, 0.14, 0.09), "b3a48c", 0.0, 7, 5)
			_use(Vector3(0, 1.4, 0), "giật dây chuông", "bell", ["Boong. Đàn quạ trên mái bay lên rồi lại đậu xuống", "Tiếng chuông đi xa trên mặt đầm lầy", "Ai cũng ngẩng lên xem có ai lạc đường không"], {loud = true, stir = 1.0, pitch = 0.72, db = 4.0, reach = 2.9})
		"old_grave":
			_seat(Vector3(0, 0.41, 2.25), Vector3.FORWARD)
			_use(Vector3(3.5, 0.9, 1.65), "đọc chữ trên bia", "ui_page", ["\"Ở đây nằm người câu giỏi thứ nhì làng\"", "\"Đi trước một bước, giữ chỗ cho cả nhà\"", "\"Đừng khóc. Mang cá tới là được\""])
			_use(Vector3(0.4, 0.9, -2.4), "hơ tay bên lửa", "fire_hit", ["Lửa xanh lè ở rìa, nhưng vẫn ấm"], {sip = true, pitch = 0.8, db = -6.0})
		"hut":
			_seat(Vector3(0.6, 0.78, 1.75), Vector3.FORWARD)
		"boat":
			_seat(Vector3(2.2, 0.46, 1.85), Vector3.FORWARD)
		"lantern_tree":
			for x: float in [-0.55, 0.55]:
				_seat(Vector3(x, 0.48, -2.6), Vector3.FORWARD)
		"moon_gate":
			_use(Vector3(0, 1.2, 0), "chạm vòng đá và ước", "bell", ["Ước gì hôm nay câu được con cá to", "Ước gì bà vẫn khoẻ, dù bà đang ở đâu", "Nói ra thì mất thiêng. Giữ trong lòng thôi"], {pitch = 1.6, db = -8.0, reach = 1.6})


## Mái nhọn gãy khúc, chóp ngả về một bên. Dốc dọc theo z từ `front` tới `back`.
func _crooked_roof(half: float, eave: float, top: float, front: float, back: float, lean: float) -> void:
	for s: float in [-1.0, 1.0]:
		var line := [Vector2(s * (half + 0.95), eave - 0.45), Vector2(s * half * 0.72, lerpf(eave, top, 0.30)), Vector2(s * half * 0.30 + lean * 0.5, lerpf(eave, top, 0.66)), Vector2(lean, top)]
		for i in 3:
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			for k in 3:
				var z0 := lerpf(front, back, k / 3.0) - (0.25 * i if k == 0 else 0.0)
				var z1 := lerpf(front, back, (k + 1) / 3.0)
				_slab(hard, [Vector3(a.x, a.y, z0), Vector3(a.x, a.y, z1), Vector3(b.x, b.y, z1), Vector3(b.x, b.y, z0)], Vector3(s * 0.10, 0.14, 0), ROOF[(i + k) % 3], "2c2640")
			_beam(soft, Vector3(a.x, a.y, front - 0.25 * i), Vector3(b.x, b.y, front - 0.25 * i - 0.05), 0.13, LOG)


## Đầu hồi khít theo mái của _crooked_roof, từ chỗ cao `low` trở lên.
func _end_wall(half: float, low: float, eave: float, top: float, z: float, lean: float) -> void:
	var rows := [[-half, half, low], [-half, half, eave + 0.55], [-half * 0.70, half * 0.70, lerpf(eave, top, 0.30)], [-half * 0.28 + lean * 0.5, half * 0.28 + lean * 0.5, lerpf(eave, top, 0.66)], [lean - 0.05, lean + 0.05, top - 0.1]]
	for i in 4:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		_slab(hard, [Vector3(a[0], a[2], z), Vector3(a[1], a[2], z), Vector3(b[1], b[2], z), Vector3(b[0], b[2], z)], Vector3(0, 0, 0.16), WALL[i % 3], WALL[1])


func _window(at: Vector3, wide: float, tall: float, side := false) -> void:
	var size := Vector3(wide, tall, 0.10) if not side else Vector3(0.10, tall, wide)
	soft.glow = 0.66
	soft.box(at, size, glow)
	soft.glow = 0.0
	soft.box(at, Vector3(size.x * (1.0 if not side else 1.5), 0.07, size.z * (1.0 if side else 1.5)), LOG)
	soft.box(at, Vector3(0.07 if not side else 0.15, tall, 0.07 if side else 0.15), LOG)


## Nhà sàn mái nhọn. Nhà lùi về sau sàn, phía trước chừa hiên đứng.
func _house() -> void:
	var z0 := -1.5
	var z1 := 3.3
	var w := 2.3
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * w, 0, z0), Vector3(s * w, 0, z1), Vector3(s * w, 3.12, z1), Vector3(s * w, 3.12, z0)], Vector3(-s * 0.16, 0, 0), WALL[0], WALL[1])
		_slab(hard, [Vector3(s * 0.72, 0, z0), Vector3(s * w, 0, z0), Vector3(s * w, 2.45, z0), Vector3(s * 0.72, 2.45, z0)], Vector3(0, 0, 0.16), WALL[1], WALL[2])
		for z: float in [z0, z1]:
			_beam(hard, Vector3(s * w, 0, z), Vector3(s * w, 2.6, z), 0.24, LOG)
		_beam(soft, Vector3(s * 0.76, 0, z0 - 0.04), Vector3(s * 0.76, 2.15, z0 - 0.04), 0.14, LOG)
		_window(Vector3(s * (w - 0.08), 1.45, 1.3), 0.85, 0.9, true)
	_slab(hard, [Vector3(-0.72, 2.1, z0), Vector3(0.72, 2.1, z0), Vector3(0.72, 2.45, z0), Vector3(-0.72, 2.45, z0)], Vector3(0, 0, 0.16), WALL[0], WALL[2])
	_beam(soft, Vector3(-0.85, 2.12, z0 - 0.04), Vector3(0.85, 2.12, z0 - 0.04), 0.14, LOG)
	_slab(hard, [Vector3(-w, 0, z1), Vector3(w, 0, z1), Vector3(w, 2.45, z1), Vector3(-w, 2.45, z1)], Vector3(0, 0, -0.16), WALL[2], WALL[0])
	for z: float in [z0 + 0.02, z1 - 0.18]:
		_end_wall(w, 2.4, 2.55, 7.1, z, 0.35)
	_crooked_roof(w, 2.55, 7.1, z0 - 0.75, z1 + 0.45, 0.35)
	soft.glow = 0.66
	soft.blob(Vector3(0.12, 3.75, z0), Vector3(0.44, 0.44, 0.07), glow, 0.0, 10, 5)
	soft.glow = 0.0
	soft.box(Vector3(0.12, 3.75, z0 - 0.07), Vector3(0.90, 0.07, 0.06), LOG)
	soft.box(Vector3(0.12, 3.75, z0 - 0.07), Vector3(0.07, 0.90, 0.06), LOG)
	# Chong chóng hình quạ trên nóc, ống khói vẹo.
	_beam(soft, Vector3(0.35, 7.0, z0 - 0.9), Vector3(0.35, 7.9, z0 - 0.9), 0.06, "2c2640")
	soft.blob(Vector3(0.35, 7.95, z0 - 0.85), Vector3(0.10, 0.12, 0.26), "2c2640", 0.0, 7, 4)
	soft.cone(Vector3(0.35, 7.95, z0 - 1.25), 0.05, 0.0, 0.02, 4, "2c2640")
	hard.tube([Vector3(-1.5, 3.4, 2.1), Vector3(-1.55, 4.9, 2.1), Vector3(-1.75, 5.7, 2.05)], 0.27, 0.23, 7, "57505c")
	soft.cone(Vector3(-1.77, 5.68, 2.05), 0.34, 0.30, 0.18, 7, "443e4a")
	smokes.append(Vector3(-1.77, 5.9, 2.05))
	# Bên trong: ổ rơm có chăn, bàn sách, kệ hũ, thảm.
	for i in 11:
		var a := TAU * i / 11.0
		soft.tube([Vector3(-1.05 + cos(a) * 0.80, 0.18 + 0.05 * (i % 2), 2.15 + sin(a) * 0.80), Vector3(-1.05 + cos(a + 0.75) * 0.80, 0.26, 2.15 + sin(a + 0.75) * 0.80)], 0.13, 0.11, 5, ["8a6d4a", "9c7d56", "7a5f40"][i % 3])
	hard.cone(Vector3(-1.05, 0, 2.15), 0.80, 0.86, 0.28, 11, "7a5f40")
	soft.blob(Vector3(-1.05, 0.33, 2.15), Vector3(0.66, 0.14, 0.66), "6f5a9a", 0.06, 9, 4)
	soft.blob(Vector3(-1.25, 0.46, 2.55), Vector3(0.32, 0.12, 0.22), WAX, 0.04, 8, 4)
	hard.box(Vector3(1.55, 0.72, 0.3), Vector3(0.95, 0.09, 1.3), PALE)
	for v: Vector2 in [Vector2(1.18, -0.25), Vector2(1.92, -0.25), Vector2(1.18, 0.85), Vector2(1.92, 0.85)]:
		_beam(soft, Vector3(v.x, 0, v.y), Vector3(v.x, 0.70, v.y), 0.09, LOG)
	soft.box(Vector3(1.5, 0.80, 0.35), Vector3(0.42, 0.05, 0.55), WAX)
	soft.box(Vector3(1.7, 0.82, -0.12), Vector3(0.30, 0.12, 0.24), "8a3f4a")
	_candle(Vector3(1.75, 0.77, 0.75), 0.26)
	hard.cone(Vector3(0.75, 0, 0.35), 0.24, 0.28, 0.45, 8, WOOD)
	for y: float in [0.6, 1.25, 1.9]:
		hard.box(Vector3(1.0, y, 3.0), Vector3(1.9, 0.07, 0.36), WOOD)
		for i in 5:
			soft.cone(Vector3(0.30 + i * 0.35, y + 0.04, 3.0), 0.10, 0.08, 0.20 + 0.05 * ((i + int(y * 3.0)) % 3), 7, ["7fe8d8", "b79bff", "c0593f", "d8b84a", "6f8f5a"][(i + int(y * 4.0)) % 5])
	soft.cone(Vector3(0, 0.02, 0.9), 1.0, 0.95, 0.03, 14, "5a4a86")
	soft.cone(Vector3(0, 0.035, 0.9), 0.62, 0.58, 0.03, 14, "8a78b8")
	_beam(soft, Vector3(0.2, 6.0, 1.0), Vector3(0.2, 2.95, 1.0), 0.03, LOG)
	_lantern(Vector3(0.2, 2.7, 1.0), 0.24)
	_lantern(Vector3(1.35, 2.0, z0 - 0.45), 0.19)
	_beam(soft, Vector3(1.35, 2.35, z0), Vector3(1.35, 2.35, z0 - 0.6), 0.07, LOG)
	hard.cone(Vector3(-1.75, 0, z0 - 0.55), 0.32, 0.30, 0.65, 8, WOOD)
	soft.blob(Vector3(-1.75, 0.72, z0 - 0.55), Vector3(0.30, 0.16, 0.30), "e07a2a", 0.05, 8, 5)
	_light(Vector3(0.2, 2.4, 1.0), 6.0, 1.7)
	_light(Vector3(1.35, 1.9, z0 - 1.0), 6.5, 1.0)
	rooms.append(AABB(Vector3(-w + 0.05, -0.3, z0 + 0.05), Vector3(w * 2.0 - 0.1, 5.0, z1 - z0 - 0.1)))


func _candle(at: Vector3, tall: float) -> void:
	soft.cone(at, 0.055, 0.045, tall, 6, WAX)
	soft.glow = 0.85
	soft.cone(at + Vector3(0, tall, 0), 0.030, 0.0, 0.12, 5, "ffd070")
	soft.glow = 0.0


## Quầy thuốc che giấu dưới mái nhọn, treo bó lá và lọ thuỷ tinh.
func _shop() -> void:
	sign_at = Vector3(0, 2.55, -1.62)
	hard.box(Vector3(0, 0.52, -0.9), Vector3(3.2, 1.04, 0.72), WALL[0])
	hard.box(Vector3(0, 1.08, -0.9), Vector3(3.5, 0.10, 0.95), "8c7a6e")
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 1.75, 0, -1.25), Vector3(s * 1.75, 2.7, -1.25), 0.18, LOG)
		_beam(hard, Vector3(s * 1.75, 0, 1.75), Vector3(s * 1.75, 2.7, 1.75), 0.18, LOG)
	hard.box(Vector3(0, 2.55, -1.45), Vector3(2.6, 0.62, 0.10), "3b3354")
	_crooked_roof(1.75, 2.85, 6.0, -1.55, 2.1, -0.4)
	_slab(hard, [Vector3(-1.75, 0, 1.75), Vector3(1.75, 0, 1.75), Vector3(1.75, 2.6, 1.75), Vector3(-1.75, 2.6, 1.75)], Vector3(0, 0, 0.12), WALL[2], WALL[1])
	_end_wall(1.75, 2.5, 2.85, 6.0, 1.75, -0.4)
	for y: float in [1.0, 1.65, 2.25]:
		soft.box(Vector3(0, y, 1.55), Vector3(3.1, 0.07, 0.34), WOOD)
		for i in 7:
			soft.glow = 0.30 if (i + int(y * 2.0)) % 3 == 0 else 0.0
			soft.cone(Vector3(-1.3 + i * 0.43, y + 0.04, 1.55), 0.12, 0.08, 0.26, 7, ["b79bff", "7fe8d8", "9a86d8", "5a4a86"][(i + int(y * 3.0)) % 4])
	soft.glow = 0.35
	for i in 4:
		soft.cone(Vector3(-1.2 + i * 0.42, 1.14, -0.95), 0.11, 0.09, 0.24, 7, "b79bff")
	soft.glow = 0.0
	for i in 4:
		soft.cone(Vector3(-1.2 + i * 0.42, 1.38, -0.95), 0.05, 0.04, 0.09, 6, "e8dcc0")
	hard.cone(Vector3(1.05, 1.13, -0.9), 0.26, 0.32, 0.30, 9, "2f2c36")
	soft.glow = 0.5
	soft.cone(Vector3(1.05, 1.42, -0.9), 0.27, 0.27, 0.02, 9, "8fffc8")
	soft.glow = 0.0
	for i in 5:
		var x := -1.4 + i * 0.7
		_beam(soft, Vector3(x, 2.7, -1.2), Vector3(x, 2.45, -1.2), 0.02, LOG)
	for i in 3:
		hard.cone(Vector3(2.5, 0, -0.9 + i * 0.85), 0.34, 0.30, 0.62 + 0.1 * (i % 2), 8, WOOD)
		soft.blob(Vector3(2.5, 0.68 + 0.1 * (i % 2), -0.9 + i * 0.85), Vector3(0.28, 0.16, 0.28), ["7fd8c0", "e07a2a", "8a6fc0"][i], 0.08, 7, 4)
	_lantern(Vector3(-1.95, 2.1, -1.55), 0.20)
	_lantern(Vector3(1.95, 2.1, -1.55), 0.20)
	_light(Vector3(0, 2.1, -1.8), 8.0, 1.5)


## Đền nến: tượng quạ giữa hàng trăm ngọn nến, cả làng góp mỗi người một ngọn.
func _shrine() -> void:
	hard.cone(Vector3(0, 0, 1.4), 1.75, 1.60, 0.40, 8, "6a6370")
	hard.cone(Vector3(0, 0.40, 1.4), 1.20, 1.10, 0.40, 8, "777080")
	hard.cone(Vector3(0, 0.80, 1.4), 0.45, 0.32, 0.9, 7, "5f5866")
	hard.blob(Vector3(0, 2.05, 1.4), Vector3(0.36, 0.50, 0.42), "4a4452", 0.05, 9, 7)
	hard.blob(Vector3(0, 2.62, 1.22), Vector3(0.25, 0.25, 0.27), "4a4452", 0.04, 9, 6)
	soft.tube([Vector3(0, 2.62, 1.0), Vector3(0, 2.52, 0.55)], 0.10, 0.015, 6, "8a8490")
	for s: float in [-1.0, 1.0]:
		hard.blob(Vector3(s * 0.42, 2.0, 1.5), Vector3(0.12, 0.55, 0.36), "3f3947", 0.05, 7, 5)
		soft.glow = 0.8
		soft.blob(Vector3(s * 0.12, 2.68, 1.0), Vector3(0.045, 0.045, 0.03), glow, 0.0, 6, 4)
		soft.glow = 0.0
		# Hai cây cột cong chụm lại thành vòm, treo đèn.
		hard.tube([Vector3(s * 2.5, 0, 1.5), Vector3(s * 2.65, 1.9, 1.5), Vector3(s * 1.9, 3.7, 1.5), Vector3(s * 0.4, 4.7, 1.5), Vector3(-s * 0.5, 4.9, 1.5)], 0.22, 0.08, 7, "5a4a52")
		for i in 2:
			var at := Vector3(s * (1.95 - i * 1.0), 3.0 + i * 0.75, 1.5)
			_beam(soft, at + Vector3(0, 0.75, 0), at, 0.03, LOG)
			_lantern(at + Vector3(0, -0.15, 0), 0.19)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 34:
		var a := PI + PI * (i + rng.randf()) / 34.0
		var far := [1.42, 1.0, 2.0][i % 3] as float
		_candle(Vector3(cos(a) * far, [0.40, 0.80, 0.0][i % 3], 1.4 + sin(a) * far), rng.randf_range(0.12, 0.38))
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 2.7, 0.42, -0.4), Vector3(0.45, 0.10, 1.7), "8c7a6e")
		for z: float in [-1.0, 0.2]:
			_beam(hard, Vector3(s * 2.7, 0, z), Vector3(s * 2.7, 0.4, z), 0.14, LOG)
	_light(Vector3(0, 1.3, -0.1), 9.0, 1.6, true)
	_light(Vector3(0, 3.0, 0.9), 8.0, 1.1)


## Bến nhỏ: cần cẩu, thùng hàng, con thuyền buộc cạnh sàn. Giữa sàn để trống làm lối ra ván dốc.
func _dock() -> void:
	_beam(hard, Vector3(-3.0, 0, 2.4), Vector3(-3.0, 3.6, 2.4), 0.26, LOG)
	_beam(hard, Vector3(-3.0, 3.5, 2.4), Vector3(-5.6, 4.2, 3.4), 0.20, LOG)
	_beam(soft, Vector3(-3.0, 2.2, 2.4), Vector3(-4.4, 3.8, 2.95), 0.12, LOG)
	_beam(soft, Vector3(-5.5, 4.1, 3.36), Vector3(-5.5, 1.3, 3.36), 0.035, "b3a48c")
	hard.box(Vector3(-5.5, 0.95, 3.36), Vector3(0.7, 0.6, 0.7), WOOD)
	for b: Array in [[Vector3(-3.3, 0.38, 0.2), 0.76], [Vector3(-3.0, 0.32, -0.9), 0.64], [Vector3(-3.25, 1.05, 0.1), 0.58]]:
		hard.box(b[0], Vector3.ONE * b[1], [WOOD, PALE, "7a5a48"][int(b[1] * 10.0) % 3])
	for i in 2:
		hard.cone(Vector3(3.1, 0, -0.8 + i * 0.95), 0.38, 0.35, 0.85, 9, "6f5a4a")
		soft.cone(Vector3(3.1, 0.30, -0.8 + i * 0.95), 0.40, 0.40, 0.08, 9, "3a3338")
	# Giá phơi lưới.
	for z: float in [1.6, 3.2]:
		_beam(hard, Vector3(3.2, 0, z), Vector3(3.2, 2.0, z), 0.13, LOG)
	_beam(soft, Vector3(3.2, 1.95, 1.5), Vector3(3.2, 1.95, 3.3), 0.08, LOG)
	for i in 7:
		soft.tube([Vector3(3.2, 1.95, 1.65 + i * 0.24), Vector3(3.25, 0.6 + 0.15 * (i % 2), 1.65 + i * 0.24)], 0.018, 0.018, 4, "9fb0a0")
	for i in 5:
		soft.tube([Vector3(3.2, 1.7 - i * 0.24, 1.6), Vector3(3.2, 1.7 - i * 0.24, 3.15)], 0.018, 0.018, 4, "9fb0a0")
	_hull(Vector3(6.4, -1.15, 0.6), 0.0, "5f4a56")
	soft.tube([Vector3(4.7, 0.6, -0.5), Vector3(5.2, 0.1, -0.8), Vector3(5.7, -0.35, -0.9)], 0.03, 0.03, 4, "b3a48c")
	_lantern(Vector3(-3.0, 3.1, 2.05), 0.20)
	_lantern(Vector3(6.4, 0.55, -1.9), 0.18)
	_beam(soft, Vector3(6.4, -0.8, -1.9), Vector3(6.4, 0.35, -1.9), 0.07, LOG)
	_light(Vector3(-2.7, 2.9, 1.6), 8.0, 1.2)


## Thuyền gỗ dài 4,6 m, mũi quay về -z.
func _hull(at: Vector3, tilt: float, hex: String) -> void:
	var turn := Basis(Vector3.BACK, tilt)
	var rows: Array = []
	for i in 7:
		var k := i / 6.0
		var w := 0.95 * sqrt(sin(PI * clampf(k * 0.86 + 0.06, 0.0, 1.0)))
		var z := lerpf(-2.3, 2.3, k)
		var rise := 0.35 * pow(absf(k * 2.0 - 1.0), 2.0)
		rows.append([Vector3(-w, 0.75 + rise, z), Vector3(-w * 0.62, 0.18, z), Vector3(w * 0.62, 0.18, z), Vector3(w, 0.75 + rise, z)])
	for i in 6:
		for k in 3:
			var q: Array = [rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]]
			q = q.map(func(p: Vector3) -> Vector3: return at + turn * p)
			_slab(hard, q, turn * Vector3(0, 0.07, 0), [hex, "6d5562", hex][(i + k) % 3], "473842")
	for z: float in [-0.9, 0.8]:
		hard.box(at + turn * Vector3(0, 0.55, z), Vector3(1.5, 0.07, 0.34), PALE)


## Tháp chuông ở giữa làng: bốn chân chụm, chuông đung đưa, mái nhọn, đèn treo khắp các tầng.
func _bell_tower() -> void:
	hard.cone(Vector3(0, 0, 0), 2.35, 2.25, 0.34, 8, "6a5a62")
	soft.cone(Vector3(0, 0.34, 0), 2.05, 2.0, 0.05, 8, "8c7a6e")
	var foot := func(i: int, y: float) -> Vector3:
		var a := TAU * (i + 0.5) / 4.0
		var r := lerpf(1.95, 0.95, y / 8.6)
		return Vector3(cos(a) * r, y, sin(a) * r)
	for i in 4:
		_beam(hard, foot.call(i, 0.0), foot.call(i, 8.6), 0.30, LOG)
		for y: float in [1.9, 4.1, 6.3]:
			_beam(soft, foot.call(i, y), foot.call(i + 1, y), 0.17, "6a5a62")
			_beam(soft, foot.call(i, y), foot.call(i + 1, y + 2.0), 0.10, "5a4c54")
			var at: Vector3 = foot.call(i, y + 0.1)
			var out := Vector3(at.x, 0, at.z).normalized()
			_beam(soft, at, at + out * 0.6, 0.08, LOG)
			_lantern(at + out * 0.55 + Vector3(0, -0.35, 0), 0.20 - 0.012 * y)
	hard.box(Vector3(0, 6.6, 0), Vector3(1.9, 0.14, 1.9), "8c7a6e")
	hard.box(Vector3(0, 8.62, 0), Vector3(2.1, 0.22, 2.1), LOG)
	for part: Array in [[8.7, 1.95, 9.5, 1.05, 0], [9.5, 1.05, 11.2, 0.42, 1], [11.2, 0.42, 13.4, 0.02, 2]]:
		for k in 4:
			var turn := Basis(Vector3.UP, k * PI * 0.5)
			var lean: Vector3 = Vector3(0.10, 0, 0) * (part[0] - 8.7)
			var next: Vector3 = Vector3(0.10, 0, 0) * (part[2] - 8.7)
			_slab(hard, [lean + turn * Vector3(-part[1], part[0], -part[1]), lean + turn * Vector3(part[1], part[0], -part[1]), next + turn * Vector3(part[3], part[2], -part[3]), next + turn * Vector3(-part[3], part[2], -part[3])], turn * Vector3(0, 0.05, 0.12), ROOF[part[4]], ROOF[part[4]])
	soft.glow = 0.8
	soft.blob(Vector3(0.47, 13.6, 0), Vector3.ONE * 0.34, glow, 0.0, 8, 6)
	soft.glow = 0.0
	# Chuông.
	moving = LowPoly.new(5)
	pivot = Vector3(0, 8.45, 0)
	swing = true
	moving.tube([Vector3.ZERO, Vector3(0, -0.35, 0)], 0.05, 0.05, 5, LOG)
	moving.tube([Vector3(0, -0.32, 0), Vector3(0, -0.55, 0), Vector3(0, -1.0, 0), Vector3(0, -1.22, 0)], 0.20, 0.56, 12, "c89a4a")
	moving.tube([Vector3(0, -1.18, 0), Vector3(0, -1.30, 0)], 0.62, 0.66, 12, "a87a38")
	moving.blob(Vector3(0, -1.38, 0), Vector3.ONE * 0.13, "5a4630", 0.0, 7, 5)
	_light(Vector3(0, 3.0, 0), 13.0, 1.7)
	_light(Vector3(0, 7.2, 0), 10.0, 1.2)


func _old_grave() -> void:
	step = "wet"
	for i in 7:
		var a := deg_to_rad(28.0 + i * 21.0)
		var at := Vector3(cos(a) * 4.3, 0, sin(a) * 4.0)
		var tilt := 0.18 * sin(i * 2.4)
		var side := Vector3(-sin(a), 0, cos(a))
		_slab(hard, [at - side * 0.42 + Vector3(0, -0.3, 0), at + side * 0.42 + Vector3(0, -0.3, 0), at + side * (0.40 + tilt) + Vector3(0, 1.05, 0), at - side * (0.40 - tilt) + Vector3(0, 1.05, 0)], Vector3(cos(a), 0, sin(a)) * 0.2, ["8b8792", "7a7682", "9a96a0"][i % 3], "6c6874")
		hard.blob(at + side * tilt + Vector3(cos(a) * 0.1, 1.05, sin(a) * 0.1), Vector3(0.38, 0.28, 0.16) if absf(cos(a)) < 0.7 else Vector3(0.16, 0.28, 0.38), "8b8792", 0.03, 8, 5)
		_candle(at - Vector3(cos(a), 0, sin(a)) * 0.45, 0.16 + 0.05 * (i % 3))
	# Nhà mồ nhỏ có mái, làm chỗ trú.
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.15, 1.05, 1.9), Vector3(0.28, 2.2, 1.7), "7a7682")
	hard.box(Vector3(0, 1.05, 2.68), Vector3(2.3, 2.2, 0.24), "6c6874")
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * 1.7, 1.95, 0.75), Vector3(s * 1.7, 1.95, 3.0), Vector3(0, 3.35, 3.0), Vector3(0, 3.35, 0.75)], Vector3(0, 0.16, 0), ROOF[0], ROOF[2])
	_gable(hard, Vector3(-1.2, 2.1, 1.05), Vector3(1.2, 2.1, 1.05), Vector3(0, 3.2, 1.05), Vector3(0, 0, 0.16), "8b8792")
	soft.blob(Vector3(0, 2.6, 0.98), Vector3(0.22, 0.22, 0.05), "4a4452", 0.0, 8, 4)
	hard.box(Vector3(0, 0.35, 2.3), Vector3(1.7, 0.12, 0.5), WOOD)
	# Chậu lửa giữa sân.
	hard.cone(Vector3(0.4, 0, -2.4), 0.24, 0.16, 0.5, 7, "4a4452")
	hard.cone(Vector3(0.4, 0.45, -2.4), 0.30, 0.62, 0.32, 9, "3b3742")
	_fire(Vector3(0.4, 0.62, -2.4), 0.42)
	_lantern(Vector3(0, 1.85, 1.5), 0.18)
	_light(Vector3(0.4, 1.3, -2.4), 8.5, 1.6, true)
	heat = 5.0
	rooms.append(AABB(Vector3(-1.0, -0.3, 1.1), Vector3(2.0, 2.9, 1.45)))


func _hut() -> void:
	for v: Vector2 in [Vector2(-1.7, -1.2), Vector2(1.7, -1.2), Vector2(-1.7, 2.2), Vector2(1.7, 2.2)]:
		_beam(hard, Vector3(v.x, -0.6, v.y), Vector3(v.x, 2.9, v.y), 0.20, LOG)
	hard.box(Vector3(0, 0.30, 0.5), Vector3(3.7, 0.16, 3.7), "8c7a6e")
	for i in 2:
		hard.box(Vector3(0, 0.06 - 0.16 * i, -1.6 - 0.40 * i), Vector3(1.5, 0.16, 0.42), "7d6c62")
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * 1.7, 0.35, -0.2), Vector3(s * 1.7, 0.35, 2.2), Vector3(s * 1.7, 3.2, 2.2), Vector3(s * 1.7, 3.2, -0.2)], Vector3(-s * 0.12, 0, 0), WALL[1], WALL[2])
		_window(Vector3(s * 1.65, 1.5, 1.0), 0.7, 0.7, true)
	_slab(hard, [Vector3(-1.7, 0.35, 2.2), Vector3(1.7, 0.35, 2.2), Vector3(1.7, 2.7, 2.2), Vector3(-1.7, 2.7, 2.2)], Vector3(0, 0, -0.12), WALL[0], WALL[2])
	_end_wall(1.7, 2.6, 2.8, 5.6, 2.05, 0.3)
	_crooked_roof(1.8, 2.8, 5.6, -1.7, 2.7, 0.3)
	hard.box(Vector3(0, 0.72, 1.8), Vector3(2.8, 0.12, 0.55), WOOD)
	soft.blob(Vector3(-0.9, 0.86, 1.8), Vector3(0.42, 0.12, 0.24), "6f5a9a", 0.05, 8, 4)
	_lantern(Vector3(0, 2.4, 0.4), 0.20)
	_lantern(Vector3(-1.7, 2.1, -1.5), 0.17)
	_light(Vector3(0, 2.1, 0.5), 6.0, 1.3)
	_light(Vector3(-1.5, 1.9, -2.0), 6.0, 0.9)
	rooms.append(AABB(Vector3(-1.6, 0.0, -1.0), Vector3(3.2, 3.2, 3.1)))


func _boat() -> void:
	_hull(Vector3(-1.2, -0.25, 0.4), 0.35, "5f4a56")
	# Thuyền nữa úp ngược kê trên cọc, thành mái che.
	for v: Vector2 in [Vector2(1.0, -1.0), Vector2(3.4, -1.0), Vector2(1.0, 2.6), Vector2(3.4, 2.6)]:
		_beam(hard, Vector3(v.x, -0.4, v.y), Vector3(v.x, 2.0, v.y), 0.17, LOG)
	_hull(Vector3(2.2, 3.05, 0.8), PI, "6b5560")
	hard.box(Vector3(2.2, 0.40, 1.9), Vector3(1.9, 0.12, 0.5), PALE)
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(2.2 + s * 0.7, 0, 1.9), Vector3(2.2 + s * 0.7, 0.36, 1.9), 0.14, LOG)
	_beam(hard, Vector3(-1.2, 0.2, 0.2), Vector3(-0.5, 4.2, 0.4), 0.17, LOG)
	soft.box(Vector3(-0.15, 3.3, 0.36), Vector3(0.9, 0.9, 0.05), "8a7a9a")
	soft.tube([Vector3(2.2, 2.2, 0.6), Vector3(2.2, 2.0, 0.6)], 0.02, 0.02, 4, LOG)
	_lantern(Vector3(2.2, 1.85, 0.6), 0.19)
	_light(Vector3(2.2, 1.8, 0.4), 8.0, 1.2)


func _lantern_tree() -> void:
	hard.tube([Vector3(0, -0.5, 0), Vector3(0.15, 1.6, 0), Vector3(-0.2, 3.4, 0.1), Vector3(0.1, 5.2, 0)], 0.46, 0.16, 8, "4a4250")
	var tips := [Vector3(2.6, 4.4, 0.4), Vector3(-2.5, 4.1, 0.8), Vector3(0.6, 5.2, -2.3), Vector3(-0.8, 5.7, 2.2), Vector3(1.7, 6.4, 1.3), Vector3(-1.6, 6.5, -1.2)]
	for i in tips.size():
		var from := Vector3(-0.1, 2.6 + 0.42 * i, 0.05)
		var tip: Vector3 = tips[i]
		hard.tube([from, from.lerp(tip, 0.55) + Vector3(0, 0.45, 0), tip], 0.16, 0.05, 6, "4a4250")
		for k: float in [0.62, 1.0]:
			var at := from.lerp(tip, k) + Vector3(0, 0.25 * (1.0 - k), 0)
			var low := 0.7 + 0.35 * ((i + int(k)) % 3)
			_beam(soft, at, at - Vector3(0, low, 0), 0.025, LOG)
			_lantern(at - Vector3(0, low + 0.2, 0), 0.18)
	for i in 5:
		var a := i * TAU / 5.0
		hard.tube([Vector3(0, 0.5, 0), Vector3(cos(a) * 0.8, 0.1, sin(a) * 0.8), Vector3(cos(a) * 1.5, -0.3, sin(a) * 1.5)], 0.22, 0.08, 5, "4a4250")
	hard.box(Vector3(0, 0.42, -2.6), Vector3(2.2, 0.12, 0.5), "8c7a6e")
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 0.85, -0.2, -2.6), Vector3(s * 0.85, 0.4, -2.6), 0.15, LOG)
	_light(Vector3(0, 3.0, -0.8), 11.0, 1.6)


## Vòng đá tròn như mặt trăng dựng đứng, bước qua được.
func _moon_gate() -> void:
	step = "stone"
	var n := 18
	for i in n:
		var a := TAU * i / n
		if sin(a) < -0.86:
			continue
		hard.blob(Vector3(cos(a) * 2.35, 1.75 + sin(a) * 2.35, 0), Vector3(0.52, 0.52, 0.48), ["8b8792", "7a7682", "9a96a0"][i % 3], 0.10, 8, 6)
	soft.glow = 0.7
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		if sin(a) > -0.7:
			soft.blob(Vector3(cos(a) * 1.93, 1.75 + sin(a) * 1.93, 0), Vector3(0.05, 0.05, 0.30), glow, 0.0, 5, 3)
	soft.glow = 0.0
	hard.box(Vector3(0, -0.22, 0), Vector3(3.0, 0.4, 2.0), "6c6874")
	for s: float in [-1.0, 1.0]:
		hard.cone(Vector3(s * 3.5, -0.4, -1.6), 0.40, 0.30, 1.5, 7, "7a7682")
		_candle(Vector3(s * 3.5, 1.1, -1.6), 0.3)
		hard.blob(Vector3(s * 2.9, 0.1, 1.3), Vector3(0.6, 0.4, 0.5), "8b8792", 0.14, 7, 5)
	_light(Vector3(0, 1.8, -0.6), 8.0, 1.2)


## Cổng ở đầu cầu ván: hai cọc cong chụm vào nhau, treo biển tên và đèn.
func _gate() -> void:
	sign_at = Vector3(0, 3.55, -0.16)
	for s: float in [-1.0, 1.0]:
		hard.tube([Vector3(s * 1.95, -1.6, 0), Vector3(s * 2.0, 1.6, 0), Vector3(s * 1.75, 3.6, 0), Vector3(s * 0.9, 5.0, 0), Vector3(s * 0.1, 5.6, 0)], 0.24, 0.10, 7, "5a4a52")
		_beam(soft, Vector3(s * 1.9, 2.7, 0), Vector3(s * 2.9, 2.95, 0), 0.11, LOG)
		_beam(soft, Vector3(s * 2.8, 2.9, 0), Vector3(s * 2.8, 2.45, 0), 0.03, LOG)
		_lantern(Vector3(s * 2.8, 2.25, 0), 0.24)
	soft.box(Vector3(0, 3.55, 0), Vector3(3.3, 0.72, 0.16), "3b3354")
	soft.box(Vector3(0, 3.95, 0), Vector3(3.5, 0.10, 0.22), LOG)
	soft.box(Vector3(0, 3.16, 0), Vector3(3.5, 0.10, 0.22), LOG)
	soft.blob(Vector3(0.1, 5.75, 0), Vector3(0.16, 0.22, 0.30), "2c2640", 0.03, 8, 5)
	soft.blob(Vector3(0.1, 6.0, -0.16), Vector3(0.12, 0.12, 0.13), "2c2640", 0.0, 7, 5)
	soft.tube([Vector3(0.1, 6.0, -0.26), Vector3(0.1, 5.95, -0.46)], 0.04, 0.01, 4, "8a8490")
	_light(Vector3(-2.3, 2.3, -0.5), 7.0, 0.9)
	_light(Vector3(2.3, 2.3, -0.5), 7.0, 0.9)


func _post() -> void:
	hard.tube([Vector3(0, -0.6, 0), Vector3(0.04, 1.4, 0), Vector3(0, 2.5, -0.05), Vector3(0, 2.75, -0.35), Vector3(0, 2.6, -0.62)], 0.10, 0.05, 6, "5a4a52")
	_beam(soft, Vector3(0, 2.6, -0.6), Vector3(0, 2.25, -0.6), 0.025, LOG)
	_lantern(Vector3(0, 2.02, -0.6), 0.20)
