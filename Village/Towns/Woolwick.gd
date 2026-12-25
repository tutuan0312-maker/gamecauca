class_name Woolwick
extends VillageForms
## Làng cừu ở Verdant: nhà gỗ mái cỏ, cối xay gió, khu chợ.

const TURF := "6f9f48"

const PLACE := {name = "Woolwick", hello = "Cỏ mọc cả trên mái nhà. Có ai đó vừa nhóm bếp.",
	lamp = "ffc476", sign = "8a5a34", trees = "birch", flowers = ["flower_white", "flower_gold", "flower_pink", "flower_violet"],
	note = "Cá phải tươi, và để nguyên cả đầu. Cắt đầu đi là nó giận, nước kho sẽ đắng.",
	works = [
		{form = "cottage", at = Vector2(-14, -10), r = 5.4, tone = "e6d3ae", own = "tansy"},
		{form = "cottage", at = Vector2(14.5, -10.5), r = 5.4, tone = "d9c3a4", own = "fennel"},
		{form = "cottage", at = Vector2(-19.5, 6.5), r = 5.4, tone = "ead9bd", own = "clover"},
		{form = "windmill", at = Vector2(17, 8.5), r = 4.2},
		{form = "wool_barn", at = Vector2(-7.5, 19.5), r = 5.6},
		{form = "market", at = Vector2(7.5, 19), r = 4.8, counter = true},
		{form = "lantern_tree", at = Vector2(0, 0), r = 1.4},
	],
	lamps = [Vector2(-7, -7.5), Vector2(7, -7.5), Vector2(-8.5, 6), Vector2(8.5, 5), Vector2(0, 10.5), Vector2(-3, -20), Vector2(3, -20)],
	spots = [{form = "tower", near = 235.0, name = "Tháp canh"}, {form = "rest_hut", name = "Chòi nghỉ"}, {form = "well", name = "Giếng cũ"},
		{form = "camp", name = "Trại bỏ không"}, {form = "swing", name = "Cây xích đu"}],
}

const FOLK := {
	"tansy": {home = "goc", name = "Old Tansy", guest = "Cứ nằm đi cháu. Chăn vừa phơi nắng đấy", form = "sheep", size = 1.02, job = true, wool = "e9e4f0", wear = {glasses = "c9a24a", shawl = "8a5f9e"},
		day = [Vector2(-9.5, -6.5), Vector2(-4, -9), Vector2(-10.5, -1)], night = Vector2(-9, -8.5),
		says = [["Ngồi xuống đây cháu. Cỏ mềm mà, ai rơi xuống cũng bảo thế.", "Hành tinh này đi một vòng là về lại chỗ cũ. Nên chẳng ai ở đây lạc được lâu."],
			["Hồi trước cũng có một bà cụ rơi xuống đây, tai nhọn như cháu. Rơi bằng mông.", "Bà ấy hỏi chúng ta có thấy con cá nào sáng như ngọn đèn không. Chúng ta bảo có, ngày xưa. Bà ấy cười suốt."],
			["Bà cụ ấy đeo một chiếc găng có bảy cái ổ. Cái găng của cháu… ừ, thôi, mắt ta dạo này kém.", "Người ta bảo cỏ ở đây mọc lên từ một hạt sáng. Đêm rằm nằm áp tai xuống vẫn nghe nó thở."],
			["Bà ấy đi rồi có dặn: đứa nào tới sau thì cho nó ăn no. Nên ta cứ nấu dư ra một phần, nấu mãi thành quen."]]},
	"barley": {home = "goc", name = "Barley", form = "sheep", size = 1.10, job = true, wool = "f4ecd8", wear = {hat = "cap", tone = "7a6248", apron = "c9b48a"},
		day = [Vector2(11.5, 6), Vector2(10, 11.5), Vector2(4.5, 6.5)], night = Vector2(9.5, 6.5),
		says = [["Cối xay này xay gió thôi. Gió ở đây nhiều, bột thì ít.", "Cửa hàng với cái rương ở gần chỗ bạn rơi xuống. Con robot ấy bán đúng giá, tôi thử mặc cả rồi."],
			["Mấy con cừu ngoài đồng là họ hàng xa. Chúng không nói chuyện, chắc giận nhau từ đời nào.", "Có đêm cánh quạt tự quay ngược. Tôi không hỏi, nó cũng không nói."],
			["Hồi bé tôi thấy một con tàu to đi ngang trời, che hết cả buổi chiều. Họ xuống xin nước, hỏi đường tới con cá sáng.", "Họ đông lắm, cả nghìn người, mang theo lưới. Tôi cứ nhớ mãi mấy cái lưới."],
			["Chưa thấy ai trong số họ quay lại trả cái xô. Tôi vẫn để sẵn cái móc treo."]]},
	"clover": {home = "goc", name = "Clover", guest = "Giường em đấy! Chừa cho em một nửa nhé", form = "sheep", size = 0.72, wool = "fff4f6", wear = {hat = "flowers", basket = "b98a4e"},
		day = [Vector2(-3, 4), Vector2(3.5, -4), Vector2(-13, 2), Vector2(4, 13), Vector2(-5, -13)], night = Vector2(-13.5, 3.5),
		says = [["Chú rơi từ trên trời xuống thật hả? Có đau không?", "Cháu đếm được bốn mươi hai cây nấm rồi. Có thể là đếm trùng."],
			["Bà Tansy kể chuyện hay lắm, mà cứ tới đoạn con cá là bà dừng.", "Cháu cũng muốn có đuôi giống chú. Đuôi cháu ngắn ngủn."],
			["Cháu hỏi sao đêm nào bà cũng để đèn. Bà bảo lỡ có ai về muộn."],
			["Hôm nào chú đi xa thì nhớ gửi ảnh về nhé. Cháu chưa đi đâu bao giờ."]]},
	"fennel": {home = "goc", name = "Fennel", guest = "Ơ kìa, giày! Thôi, nằm đi, ta giặt sau", form = "sheep", size = 1.06, wool = "dcd3c4", wear = {hat = "straw", tone = "d9b05c", scarf = "5f8f5a"},
		day = [Vector2(9.5, -7), Vector2(2.5, 14), Vector2(6, 2), Vector2(-3, 13.5)], night = Vector2(9, -8.5),
		says = [["Trời này câu mây được đấy. Mây dày, cá lười.", "Tối nhớ thắp đèn. Không có thú dữ đâu, nhưng vấp thì vẫn đau."],
			["Giữa đêm, dưới gốc cây già có tiếng ai kể chuyện. Tôi chưa dám lại gần.", "Mái nhà tôi trồng cỏ để cho ấm. Với lại đói thì ăn được."],
			["Trên trời thỉnh thoảng có một chỗ tối hơn chỗ khác. Nó há ra, rồi khép lại, rồi có người rơi xuống. Vậy thôi."],
			["Tôi định đi xem các hành tinh khác từ mười năm trước. Hành lý vẫn để cạnh cửa."]]},
	"bramble": {home = "goc", name = "Bramble", form = "sheep", size = 1.0, wool = "cfc6da", keeper = true, wear = {hat = "cap", tone = "a8503f", apron = "f0e6d2"},
		says = [["Quầy của tôi bày cho đẹp thôi. Muốn mua thuốc hay bán ngọc thì ra cửa hàng của con robot, gần chỗ bạn rơi xuống.", "Len đấy, sờ đi. Của tôi cả."],
			["Con robot ấy tới đây trước tất cả chúng tôi. Hỏi nó từ đâu tới thì nó bảo: cảm ơn quý khách.", "Ngày trước tàu ghé liên tục. Giờ mỗi năm một lần, có năm không."],
			["Bà cụ tai nhọn đổi cho tôi một cuộn len lấy hai con Puffling. Con thứ hai bay mất giữa đường."],
			["Tôi vẫn mở quầy mỗi sáng. Đóng lại thì buồn hơn."]]},
	"juniper": {home = "goc", name = "Juniper", form = "sheep", size = 1.04, wool = "e4ded0", spot = 0, wear = {hat = "straw", tone = "8a7a5a", scarf = "3f6f9a"},
		day = [Vector2(3.4, -1.4), Vector2(3.2, 1.8)], night = Vector2(3.4, -1.4),
		says = [["Tôi gác ở đây. Gác cái gì thì chưa ai nói.", "Đứng trên tháp thấy được cả đường cong của mặt đất. Nhìn lâu hơi chóng mặt."],
			["Đêm nào trong tôi cũng đếm sao. Có một ngôi ở tít ngoài rìa, lúc có lúc không."],
			["Ngôi sao ngoài rìa ấy yên lắm. Nhìn vào nó là tự nhiên nói nhỏ lại."],
			["Nếu có ngày bạn tới được đó thì vẫy tay về phía này nhé. Tôi vẫn đang gác."]]},
}

const JOBS := {
	"goc_puffling": {by = "barley", kind = "fish", fish = "ca_bong", n = 2, gemi = 45, title = "Câu Puffling cho Barley",
		ask = "Kho tôi thủng một lỗ, gió lùa buốt cả lưng. Nhét hai con Puffling vào là vừa khít. Câu giúp tôi nhé?",
		hint = "Puffling có ở mọi đảo mây.", wait = "Puffling ấy, tròn tròn, nhẹ tênh. Câu ở rìa đảo mây.",
		done = "Vừa khít thật. Nó còn ngủ luôn trong đó, chắc thấy ấm."},
	"goc_wool": {by = "barley", kind = "gather", what = "wool", n = 5, gemi = 45, title = "Nhặt búi len bay",
		ask = "Gió tối qua cuốn mất năm búi len của làng, vướng khắp ngoài đồng. Bạn nhặt về giúp được không?",
		hint = "Búi len phát sáng nhẹ, tới gần là nhặt được.", wait = "Năm búi len, trắng trắng. Đừng nhặt nhầm họ hàng tôi.",
		done = "Đủ năm búi. Mùa đông này Clover có áo mới rồi."},
	"goc_tower": {by = "barley", kind = "deliver", to = "juniper", gemi = 45, title = "Mang bánh mì tới Juniper",
		ask = "Juniper gác trên tháp canh, gác tới quên ăn. Bạn cầm hộ tôi ổ bánh mì này tới đó nhé?",
		hint = "Gói hàng chiếm một ô trong thanh đồ.", wait = "Tháp canh ngoài kia, đi theo mũi chỉ. Bánh nguội mất.",
		done = "Bánh của Barley! Vẫn còn ấm. Vậy là vẫn có người nhớ tôi ở đây."},
	"goc_big": {by = "barley", kind = "fish", kilos = 2.0, home = "goc", n = 1, gemi = 65, level = 1, title = "Câu một con nặng hơn 2 kg ở Verdant",
		ask = "Tôi khoe với Bramble là mây quanh đây có cá hơn hai ký. Giờ phải có con cá thật. Giúp tôi giữ thể diện với.",
		hint = "Kitefin to, hoặc Moonmellow ban đêm.", wait = "Hơn hai ký nhé. Một ký chín thì Bramble cười tôi chết.",
		done = "Trời, to thật! Bramble im luôn. Đây, tiền cá cược chia đôi."},
	"goc_flock": {by = "tansy", kind = "photo", what = "sheep", gemi = 40, title = "Chụp ảnh cừu mây ngoài đồng",
		ask = "Mấy đứa cháu họ ngoài đồng lớn tới đâu rồi, chân ta không ra tới đó được. Cháu chụp cho ta tấm ảnh nhé?",
		hint = "Bấm P để chụp. Đứng gần cho nhìn rõ mặt.", wait = "Chỉ cần thấy rõ một đứa là ta vui rồi.",
		done = "Béo ra rồi này. Ta treo cạnh lò sưởi, chỗ mấy tấm cũ."},
	"goc_shawl": {by = "tansy", kind = "deliver", to = "floe", gemi = 100, gift = {thermo = 1}, title = "Mang khăn len tới Nana Floe",
		ask = "Ta có bà bạn tên Floe ở Frostholm, mỗi năm viết cho nhau một lá thư. Năm nay ta đan cho bà ấy cái khăn. Cháu có tàu, đi giúp ta được không?",
		hint = "Đêm ở Frostholm dưới -50 °C: mang theo thuốc điều nhiệt, hoặc chui vào lều băng cho ấm.", wait = "Nana Floe, làng Huddlestead, trên Frostholm. Lạnh lắm, mặc ấm vào.",
		done = "Tansy vẫn còn đan được cơ à! Ấm quá… Cháu cầm lấy, đường xa thế cơ mà."},
	"goc_moon": {by = "tansy", kind = "fish", fish = "ca_trang", n = 1, gemi = 80, level = 1, title = "Câu một con Moonmellow",
		ask = "Đêm ta khó ngủ. Hồi trẻ, nhà có con Moonmellow bơi trong chậu, nhìn nó một lúc là ngủ được. Cháu tìm cho ta một con nhé?",
		hint = "Moonmellow chỉ cắn câu khi trời tối. Giữ T để đêm tới nhanh.", wait = "Nó ngủ cả ngày trong mây. Đợi trời tối hẵng câu.",
		done = "Đúng nó rồi. Tối nay ta thả nó về, ngắm một đêm là đủ."},
	"goc_storm": {by = "tansy", kind = "zone", planet = "goc", gemi = 90, gift = {health = 1}, level = 1, title = "Vượt Stormcloud Isle",
		ask = "Có đám mây đen cứ gầm gừ trên kia, tụi nhỏ sợ không dám ngủ. Ta biết trong đó có ba cái đèn. Cháu lên thắp giúp ta nhé?",
		hint = "Stormcloud Isle là khu khó: mây tan dưới chân, sét đánh. Mang theo bình máu.", wait = "Ba cái đèn, rồi mở cái rương ở giữa. Cẩn thận sét.",
		done = "Tối qua yên hẳn. Clover ngủ một mạch tới sáng."},
}


func draw(form: String, info := {}) -> void:
	match form:
		"cottage": _cottage(info.get("tone", "e6d3ae"))
		"windmill": _windmill()
		"wool_barn": _wool_barn()
		"market": _market()
		"stand": _stand()
		"lantern_tree": _lantern_tree()
		"tower": _tower(WOOD, DARK, "c9a45c")
		"rest_hut": _rest_hut()
		"well": _well()
		"camp": _camp()
		"swing": _swing()
		"gate": _gate()
		"post": _post()
		"fence": _fence()
		"stone": hard.cone(Vector3(0, -0.10, 0), 0.56, 0.47, 0.15, 7, "a8a096", 0.10)
		_: super(form)
	_things(form)


## Cửa, giường, ghế và những trò nhỏ, xem Handles.gd.
func _things(form: String) -> void:
	match form:
		"cottage":
			_door(Vector3(0, 0.06, -3.1), 0.89, 2.36, "hinge", WOOD)
			_switch(Vector3(1.4, 1.2, -2.7))
			_rest(Vector3(2.45, 0.84, 1.55), Vector3.BACK)
			_seat(Vector3(-1.15, 0.51, 0.75), Vector3.LEFT)
			_use(Vector3(0, 0.7, 2.1), "hơ tay bên lò sưởi", "fire_hit", ["Củi nổ lách tách. Ấm từ chân lên tới tai", "Hơ mãi mới thấy ria hết cứng"], {sip = true, pitch = 0.8, db = -6.0})
		"windmill":
			_use(Vector3(0, 1.2, -2.7), "gõ cửa cối xay", "knock", ["Bên trong chỉ có tiếng đá nghiến lúa ù ù", "Bột mì rơi xuống đầy mũi. Hắt xì!", "Cửa cài then rồi. Chắc cối đang chạy"])
		"wool_barn":
			_seat(Vector3(1.95, 0.50, 0.55), Vector3.BACK, {words = "ngồi vào khung cửi", play = "dệt vài nhịp", sound = "loom", lines = ["Lạch cạch. Thêm được một gang vải tím", "Nhầm một sợi. Thôi, coi như hoa văn", "Sắp thành cái khăn rồi. Cho một con kiến"]})
			_use(Vector3(-2.0, 0.8, 1.0), "vùi mặt vào đống len", "door_cloth", ["Mềm như mây, mùi cỏ khô", "Len dính đầy ria. Đáng"], {reach = 1.6})
		"lantern_tree":
			for i in 6:
				var out := Vector3(cos(i * TAU / 6.0), 0, sin(i * TAU / 6.0))
				_seat(out * 2.6 + Vector3(0, 0.38, 0), out, {words = "ngồi lên gốc cây"})
		"rest_hut":
			for x: float in [-0.9, 0.9]:
				_seat(Vector3(x, 0.52, 1.3), Vector3.FORWARD)
			_use(Vector3(0, 0.6, -2.6), "hơ tay bên lửa", "fire_hit", ["Lửa nhỏ mà ấm", "Tàn lửa bay lên lẫn vào sao"], {sip = true, pitch = 0.8, db = -6.0})
		"well":
			_use(Vector3(0, 1.1, 0), "quay gàu, uống ngụm nước", "ratchet", ["Nước giếng ngọt và lạnh buốt răng", "Dưới đáy có hai con mắt nhìn lên. À, là mình"], {sip = true, reach = 2.5})
			_seat(Vector3(2.3, 0.48, 0.8), Vector3.FORWARD)
		"camp":
			for at: Vector3 in [Vector3(-2.2, 0.20, 1.25), Vector3(2.3, 0.20, 1.65)]:
				_rest(at, Vector3.BACK, {words = "chui vào lều nằm"})
			_use(Vector3(0, 0.05, -1.6), "nhóm lại đống lửa", "fire_hit", ["Than nguội từ đời nào mà vẫn bén. Lửa sẽ cháy được một lúc"], {blaze = true})
			_use(Vector3(-2.6, 1.3, -3.0), "xem tấm lưới phơi quên", "rope", ["Lưới còn chắc. Chủ nó chắc định quay lại", "Nút thắt này giống hệt nút của bà"])
		"swing":
			_seat(Vector3(1.35, 0.71, -0.1), Vector3.FORWARD, {words = "ngồi lên xích đu", ride = true, stir = 1.0, play = "đu mạnh hơn", sound = "rope", lines = ["Cao nữa! Thấy cả nóc làng rồi", "Gió lùa qua tai. Suýt bay mất mũ", "Cành cây kêu cót két. Chắc nó chịu được"]})
			_seat(Vector3(-2.9, 0.53, -1.3), Vector3.FORWARD)


func _gate() -> void:
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 2.3, -0.5, 0), Vector3(s * 2.1, 3.4, 0), 0.30, DARK)
		soft.blob(Vector3(s * 2.12, 3.45, 0), Vector3(0.45, 0.32, 0.40), "7fae4e", 0.15, 7, 5)
		_beam(soft, Vector3(s * 1.2, 3.05, 0), Vector3(s * 1.2, 2.9, 0), 0.05, DARK)
	_beam(hard, Vector3(-2.7, 3.15, 0), Vector3(2.7, 3.15, 0), 0.26, DARK)
	soft.box(Vector3(0, 2.55, 0), Vector3(2.9, 0.72, 0.12), WOOD)


func _post() -> void:
	hard.cone(Vector3(0, -0.2, 0), 0.16, 0.12, 0.45, 7, STONE)
	_beam(hard, Vector3(0, 0, 0), Vector3(0, 2.45, 0), 0.13, DARK)
	_beam(soft, Vector3(0, 2.35, 0), Vector3(0, 2.45, -0.55), 0.09, DARK)
	_lantern(Vector3(0, 2.05, -0.5), 0.19)


func _fence() -> void:
	for x: float in [-1.2, 0.0]:
		hard.box(Vector3(x, 0.45, 0), Vector3(0.13, 1.05, 0.13), DARK)
	for y: float in [0.42, 0.78]:
		hard.box(Vector3(0, y, 0.02), Vector3(2.45, 0.11, 0.07), PALE)


func _cottage(tone: String) -> void:
	step = "wood"
	var w := 3.5
	var d := 3.1
	var h := 2.75
	hard.box(Vector3(0, -0.60, 0), Vector3(w * 2.0 + 0.5, 1.32, d * 2.0 + 0.5), STONE)
	hard.box(Vector3(0, -0.60, -d - 0.75), Vector3(3.2, 1.26, 1.4), "a39c93")
	# Tường có cửa ra vào ở mặt trước.
	hard.box(Vector3(0, h * 0.5, d), Vector3(w * 2.0, h, 0.24), tone)
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * w, h * 0.5, 0), Vector3(0.24, h, d * 2.0), tone)
		hard.box(Vector3(s * (w + 0.9) * 0.5, h * 0.5, -d), Vector3(w - 0.9, h, 0.24), tone)
		hard.box(Vector3(s * 0.98, 1.2, -d), Vector3(0.18, 2.4, 0.34), DARK)
		_gable(hard, Vector3(s * w - 0.12, h, -d), Vector3(s * w - 0.12, h, d), Vector3(s * w - 0.12, 4.75, 0), Vector3(0.24, 0, 0), tone)
		for z: float in [-d, d]:
			hard.box(Vector3(s * w, h * 0.5, z), Vector3(0.36, h, 0.36), DARK)
		_beam(soft, Vector3(s * (w + 0.13), 0.95, -d), Vector3(s * (w + 0.13), 0.95, d), 0.14, WOOD)
	hard.box(Vector3(0, 2.58, -d), Vector3(2.1, 0.36, 0.30), WOOD)
	_turf_roof(w + 0.75, d + 0.85, h - 0.38, 4.85)
	# Cửa sổ nhìn thấy từ cả hai phía.
	for at: Vector3 in [Vector3(-2.3, 1.55, -d), Vector3(2.3, 1.55, -d), Vector3(-w, 1.55, 0.2), Vector3(w, 1.55, -0.6)]:
		var along := absf(at.z) < d
		soft.box(at, Vector3(0.34, 1.02, 1.12) if along else Vector3(1.12, 1.02, 0.34), DARK)
		soft.glow = 0.62
		soft.box(at, Vector3(0.38, 0.80, 0.90) if along else Vector3(0.90, 0.80, 0.38), glow)
		soft.glow = 0.0
		soft.box(at, Vector3(0.42, 0.80, 0.07) if along else Vector3(0.07, 0.80, 0.42), DARK)
		soft.box(at, Vector3(0.42, 0.07, 0.90) if along else Vector3(0.90, 0.07, 0.42), DARK)
	# Bậu cửa sổ trồng hoa.
	for s: float in [-1.0, 1.0]:
		soft.box(Vector3(s * 2.3, 0.94, -d - 0.26), Vector3(1.2, 0.22, 0.30), PALE)
		for i in 5:
			soft.blob(Vector3(s * 2.3 - 0.44 + i * 0.22, 1.12, -d - 0.26), Vector3.ONE * 0.10, ["f3b3c8", "ffd257", "fff3f3", "b9a8ff", "ff8f7a"][i], 0.1, 6, 4)
	# Bên trong: lò sưởi, giường, bàn, kệ, thảm.
	hard.box(Vector3(0, 0.75, d - 0.45), Vector3(1.7, 1.5, 0.66), STONE)
	hard.box(Vector3(0, 3.1, d - 0.30), Vector3(0.9, 5.4, 0.62), STONE)
	hard.box(Vector3(0, 5.75, d - 0.30), Vector3(1.1, 0.22, 0.82), "6f6a66")
	soft.box(Vector3(0, 0.62, d - 0.80), Vector3(0.95, 0.80, 0.06), "2a211d")
	_fire(Vector3(0, 0.26, d - 0.92), 0.36)
	hard.box(Vector3(2.45, 0.32, 1.75), Vector3(1.6, 0.52, 2.3), WOOD)
	soft.box(Vector3(2.45, 0.66, 1.75), Vector3(1.5, 0.22, 2.2), "f4efe2")
	soft.box(Vector3(2.45, 0.74, 1.35), Vector3(1.56, 0.20, 1.45), "a8596a")
	soft.blob(Vector3(2.45, 0.86, 2.55), Vector3(0.52, 0.16, 0.26), "ffffff", 0.05, 8, 5)
	hard.box(Vector3(-2.25, 0.86, 0.75), Vector3(1.3, 0.10, 1.7), PALE)
	for x: float in [-2.75, -1.75]:
		for z: float in [0.05, 1.45]:
			soft.box(Vector3(x, 0.45, z), Vector3(0.11, 0.80, 0.11), WOOD)
	soft.cone(Vector3(-2.3, 0.91, 0.55), 0.10, 0.12, 0.20, 8, "c9d8e6")
	soft.blob(Vector3(-2.1, 1.0, 1.05), Vector3(0.22, 0.12, 0.15), "d9a45c", 0.05, 7, 4)
	hard.box(Vector3(-1.15, 0.28, 0.75), Vector3(0.5, 0.45, 0.5), WOOD)
	soft.box(Vector3(-2.2, 1.95, d - 0.30), Vector3(1.7, 0.08, 0.36), WOOD)
	for i in 5:
		soft.box(Vector3(-2.85 + i * 0.30, 2.15, d - 0.30), Vector3(0.18, 0.34 - 0.05 * (i % 3), 0.22), ["8a5f9e", "c0593f", "4f7f9a", "d9b05c", "6f9f58"][i])
	soft.cone(Vector3(0.1, 0.065, 0.2), 1.35, 1.30, 0.03, 14, "b5545c")
	soft.cone(Vector3(0.1, 0.075, 0.2), 0.90, 0.86, 0.03, 14, "f0dfc0")
	_lantern(Vector3(0, 2.55, -0.4), 0.17)
	_lantern(Vector3(1.28, 2.15, -d - 0.30))
	_light(Vector3(0, 2.2, 0.4), 6.2, 1.5)
	_light(Vector3(1.2, 2.2, -d - 0.8), 6.0, 0.9)
	smokes.append(Vector3(0, 5.95, 2.8))
	rooms.append(AABB(Vector3(-w, -0.3, -d), Vector3(w * 2.0, 5.0, d * 2.0)))


## Mái phủ cỏ hai dốc, sống mái dọc theo x.
func _turf_roof(wide: float, deep: float, low: float, ridge: float, thick := 0.32) -> void:
	for s: float in [-1.0, 1.0]:
		var a := Vector3(-wide, low, s * deep)
		var b := Vector3(wide, low, s * deep)
		var c := Vector3(wide, ridge, 0)
		var d := Vector3(-wide, ridge, 0)
		var lift := Vector3(0, deep, s * (ridge - low)).normalized() * thick
		_slab(hard, [a, b, c, d], lift, TURF, WOOD)
		_beam(hard, a + Vector3(0, 0.06, 0), b + Vector3(0, 0.06, 0), 0.20, DARK)
		for i in 58:
			var u := soft.rng.randf()
			var v := soft.rng.randf()
			var at := a.lerp(b, u).lerp(d.lerp(c, u), v) + lift
			var tall := soft.rng.randf_range(0.18, 0.40)
			soft.blade(at, at + Vector3(soft.rng.randf_range(-0.10, 0.10), tall, s * 0.08), 0.05, ["7fae4e", "5f9440", "93b957"][i % 3])
			if i % 7 == 0:
				soft.blob(at + Vector3(0, tall, 0), Vector3.ONE * 0.07, ["fff3d0", "f3b3c8", "ffd257", "b9a8ff"][i / 7 % 4], 0.0, 5, 3)
	_beam(hard, Vector3(-wide - 0.05, ridge + thick * 0.7, 0), Vector3(wide + 0.05, ridge + thick * 0.7, 0), 0.24, DARK)


func _windmill() -> void:
	step = "wood"
	hard.cone(Vector3(0, -1.2, 0), 2.75, 2.05, 5.6, 10, "b7aea2")
	hard.cone(Vector3(0, 4.35, 0), 2.20, 2.20, 0.20, 10, DARK)
	hard.cone(Vector3(0, 4.5, 0), 1.95, 1.45, 2.4, 10, "e6d3ae")
	hard.cone(Vector3(0, 6.85, 0), 1.75, 0.15, 1.5, 10, TURF)
	for i in 10:
		var a := i * TAU / 10.0
		_beam(soft, Vector3(cos(a) * 2.45, 4.5, sin(a) * 2.45), Vector3(cos(a) * 2.45, 5.2, sin(a) * 2.45), 0.09, DARK)
		var b := (i + 1) * TAU / 10.0
		_beam(soft, Vector3(cos(a) * 2.45, 5.15, sin(a) * 2.45), Vector3(cos(b) * 2.45, 5.15, sin(b) * 2.45), 0.09, WOOD)
	hard.cone(Vector3(0, 4.40, 0), 2.60, 2.60, 0.12, 10, WOOD)
	hard.box(Vector3(0, 1.0, -2.42), Vector3(1.3, 2.3, 0.45), DARK)
	soft.box(Vector3(0, 1.0, -2.66), Vector3(1.05, 2.05, 0.06), PALE)
	soft.blob(Vector3(0.36, 1.0, -2.72), Vector3.ONE * 0.07, "ffd257", 0.0, 6, 4)
	soft.glow = 0.62
	for a: float in [0.9, 2.4, 3.9, 5.4]:
		# Đặt giữa một mặt phẳng của thân cối, dựa nghiêng theo tường.
		var turn := (floorf(a / (TAU / 10.0)) + 0.5) * TAU / 10.0
		var out := Vector3(cos(turn), 0, sin(turn))
		var side := out.cross(Vector3.UP) * 0.3
		_slab(soft, [out * 2.17 - side + Vector3.UP * 2.55, out * 2.17 + side + Vector3.UP * 2.55, out * 2.08 + side + Vector3.UP * 3.25, out * 2.08 - side + Vector3.UP * 3.25], out * 0.07, glow, glow)
	soft.box(Vector3(0, 5.75, -1.62), Vector3(0.55, 0.5, 0.2), glow)
	soft.glow = 0.0
	for i in 3:
		hard.blob(Vector3(2.5 + 0.35 * (i % 2), 0.36, -1.7 + i * 0.72), Vector3(0.42, 0.42, 0.36), "e8d9b8", 0.06, 8, 5)
	_beam(hard, Vector3(0, 6.35, -0.5), Vector3(0, 6.35, -2.1), 0.36, DARK)
	_lantern(Vector3(-0.9, 2.3, -2.55))
	_light(Vector3(-0.9, 2.3, -3.1), 7.0, 1.0)
	pivot = Vector3(0, 6.35, -2.2)
	moving = LowPoly.new(13)
	moving.grad = 0.10
	moving.blob(Vector3.ZERO, Vector3(0.32, 0.32, 0.30), DARK, 0.0, 8, 5)
	for i in 4:
		var turn := Basis(Vector3.BACK, i * TAU / 4.0)
		_beam(moving, Vector3.ZERO, turn * Vector3(0, 4.3, 0), 0.15, DARK)
		var q: Array = []
		for c: Vector3 in [Vector3(0.08, 0.9, 0.02), Vector3(1.05, 1.0, -0.12), Vector3(1.05, 4.15, -0.12), Vector3(0.08, 4.2, 0.02)]:
			q.append(turn * c)
		_slab(moving, q, Vector3(0, 0, 0.03), "f6ecd6", "e6d6b6")
		for y: float in [1.7, 2.5, 3.3]:
			_beam(moving, turn * Vector3(0, y, -0.08), turn * Vector3(1.08, y, -0.14), 0.06, WOOD)


func _wool_barn() -> void:
	step = "wood"
	var w := 3.9
	var d := 2.7
	hard.box(Vector3(0, -0.60, 0), Vector3(w * 2.0 + 0.4, 1.30, d * 2.0 + 0.4), "a38a68")
	hard.box(Vector3(0, 1.35, d), Vector3(w * 2.0, 2.7, 0.22), "a06a48")
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * w, 1.35, 0), Vector3(0.22, 2.7, d * 2.0), "a06a48")
		_gable(hard, Vector3(s * w - 0.11, 2.7, -d), Vector3(s * w - 0.11, 2.7, d), Vector3(s * w - 0.11, 4.35, 0), Vector3(0.22, 0, 0), "96603f")
		for z: float in [-d, d]:
			hard.box(Vector3(s * w, 1.35, z), Vector3(0.34, 2.7, 0.34), DARK)
	hard.box(Vector3(0, 2.62, -d), Vector3(w * 2.0, 0.28, 0.28), DARK)
	_turf_roof(w + 0.55, d + 0.75, 2.38, 4.45)
	# Những cuộn len và chiếc khung cửi.
	for i in 9:
		var at := Vector3(-3.0 + (i % 3) * 0.95, 0.52 + 0.80 * (i / 3 % 2), 1.9 - 0.85 * float(i / 6))
		hard.blob(at, Vector3(0.50, 0.44, 0.46), ["fbf6ee", "f3dfe6", "dfe8f6", "f6ecc8"][i % 4], 0.07, 9, 6)
	for x: float in [1.0, 2.9]:
		_beam(hard, Vector3(x, 0.05, 1.5), Vector3(x, 2.0, 1.5), 0.14, WOOD)
	for y: float in [0.6, 1.95]:
		_beam(hard, Vector3(0.95, y, 1.5), Vector3(2.95, y, 1.5), 0.14, WOOD)
	for i in 9:
		soft.box(Vector3(1.18 + i * 0.19, 1.27, 1.5), Vector3(0.09, 1.25, 0.04), ["8a5f9e", "f4efe2", "c0593f"][i % 3])
	hard.box(Vector3(1.95, 0.30, 0.55), Vector3(1.1, 0.40, 0.42), PALE)
	for i in 3:
		soft.cone(Vector3(-2.9 + i * 0.85, 0.06, -1.6), 0.24, 0.34, 0.42, 9, "b98a4e")
		soft.blob(Vector3(-2.9 + i * 0.85, 0.52, -1.6), Vector3(0.28, 0.16, 0.28), ["c0593f", "8a5f9e", "ffd257"][i], 0.08, 7, 4)
	_lantern(Vector3(0, 2.25, -d + 0.1), 0.18)
	_light(Vector3(0, 2.1, -1.4), 7.5, 1.3)
	rooms.append(AABB(Vector3(-w, -0.3, -d + 0.2), Vector3(w * 2.0, 4.5, d * 2.0 - 0.2)))


func _market() -> void:
	step = "wood"
	_awning(0, -1.0, 3.0, "a8503f", "f6efe0")
	for i in 4:
		soft.blob(Vector3(-1.1 + i * 0.72, 1.30, -1.0), Vector3(0.24, 0.22, 0.24), ["f3b3c8", "fff6e8", "b9d6f6", "ffe39a"][i], 0.06, 8, 6)
	_awning(-3.4, -0.2, 2.2, "4f7f58", "f6efe0")
	for i in 9:
		soft.blob(Vector3(-4.1 + (i % 5) * 0.34, 1.24 + 0.16 * (i / 5), -0.2 + 0.1 * (i % 2)), Vector3.ONE * 0.12, "d9483c" if i % 3 else "f0b040", 0.05, 7, 5)
	# Xe đẩy chở rau củ.
	hard.box(Vector3(3.5, 0.72, -0.4), Vector3(1.9, 0.42, 1.1), PALE)
	for s: float in [-1.0, 1.0]:
		soft.tube([Vector3(3.5, 0.42, -0.4 + s * 0.62), Vector3(3.5, 0.42, -0.4 + s * 0.70)], 0.42, 0.42, 10, DARK)
	_beam(soft, Vector3(2.6, 0.75, -0.8), Vector3(1.9, 0.95, -0.8), 0.08, DARK)
	_beam(soft, Vector3(2.6, 0.75, 0.0), Vector3(1.9, 0.95, 0.0), 0.08, DARK)
	for i in 7:
		soft.blob(Vector3(2.85 + (i % 4) * 0.42, 1.02, -0.65 + 0.42 * (i / 4)), Vector3(0.22, 0.18, 0.22), ["e8873a", "8fb85a", "c86a9a"][i % 3], 0.10, 7, 5)
	hard.box(Vector3(0.4, 0.35, 1.6), Vector3(0.8, 0.7, 0.7), "a87a4c")
	hard.box(Vector3(-0.6, 0.30, 1.7), Vector3(0.7, 0.6, 0.6), "8f653e")
	_lantern(Vector3(1.5, 2.25, -1.5))
	_lantern(Vector3(-2.4, 2.25, -0.75))
	_light(Vector3(0.2, 2.1, -1.8), 7.5, 1.3)


## Khu chợ nhỏ cạnh cửa hàng: một quầy len và mấy thùng hàng.
func _stand() -> void:
	step = "wood"
	_awning(0, -0.6, 2.6, "8a5f9e", "f6efe0")
	for i in 5:
		soft.blob(Vector3(-0.95 + i * 0.48, 1.29, -0.6), Vector3(0.20, 0.18, 0.20), ["f3b3c8", "fff6e8", "b9d6f6", "ffe39a", "c8e6a8"][i], 0.06, 8, 6)
	hard.box(Vector3(2.1, 0.40, 0.2), Vector3(0.8, 0.8, 0.8), "a87a4c")
	hard.box(Vector3(2.2, 0.32, -0.75), Vector3(0.64, 0.64, 0.64), "8f653e")
	soft.cone(Vector3(-2.0, 0, -0.5), 0.30, 0.42, 0.55, 9, "b98a4e")
	soft.blob(Vector3(-2.0, 0.58, -0.5), Vector3(0.36, 0.20, 0.36), "fbf6ee", 0.08, 8, 5)
	_lantern(Vector3(1.3, 2.2, -1.05))
	_light(Vector3(0.9, 2.0, -1.4), 6.0, 0.9)


func _lantern_tree() -> void:
	hard.tube([Vector3(0, -0.5, 0), Vector3(0.10, 1.5, 0.05), Vector3(-0.12, 3.2, 0), Vector3(0.05, 5.0, 0.1)], 0.55, 0.26, 9, "7a5a40")
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		var out := Vector3(cos(a), 0, sin(a))
		hard.tube([out * 0.35 + Vector3(0, 0.45, 0), out * 0.95 + Vector3(0, -0.15, 0)], 0.24, 0.10, 6, "6d5038")
		var tip := out * 2.5 + Vector3(0, 4.5 + 0.4 * (i % 2), 0)
		soft.tube([Vector3(0, 3.4, 0), out * 1.3 + Vector3(0, 4.3, 0), tip], 0.17, 0.07, 6, "7a5a40")
		soft.blob(tip + Vector3(0, 0.75, 0), Vector3(1.35, 0.95, 1.35), ["7fae4e", "8fbb58", "6f9f48"][i % 3], 0.16, 9, 6)
		var low := 2.7 + 0.45 * (i * 2 % 3)
		_beam(soft, tip * Vector3(0.86, 1, 0.86), Vector3(tip.x * 0.86, low, tip.z * 0.86), 0.025, DARK)
		_lantern(Vector3(tip.x * 0.86, low - 0.18, tip.z * 0.86), 0.19)
	soft.blob(Vector3(0, 6.2, 0), Vector3(1.9, 1.35, 1.9), "8fbb58", 0.16, 10, 7)
	for i in 6:
		var a := i * TAU / 6.0
		hard.cone(Vector3(cos(a) * 2.6, -0.1, sin(a) * 2.6), 0.30, 0.34, 0.48, 9, PALE)
	_light(Vector3(0, 3.0, 0), 11.0, 1.7)


func _rest_hut() -> void:
	step = "wood"
	hard.box(Vector3(0, -0.55, 0.3), Vector3(4.6, 1.20, 3.6), "a39c93")
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.2, 1.8]:
			_beam(hard, Vector3(s * 2.05, 0, z), Vector3(s * 2.05, 2.5, z), 0.20, DARK)
	hard.box(Vector3(0, 1.2, 1.9), Vector3(4.2, 2.4, 0.16), "c9b08a")
	_turf_roof(2.75, 2.35, 2.25, 3.55)
	hard.box(Vector3(0, 0.45, 1.35), Vector3(3.6, 0.14, 0.62), PALE)
	for x: float in [-1.5, 1.5]:
		hard.box(Vector3(x, 0.24, 1.35), Vector3(0.14, 0.42, 0.5), DARK)
	for i in 8:
		var a := i * TAU / 8.0
		hard.blob(Vector3(cos(a) * 0.55, 0.12, -2.6 + sin(a) * 0.55), Vector3(0.20, 0.15, 0.18), STONE, 0.15, 6, 4)
	_fire(Vector3(0, 0.02, -2.6), 0.45)
	_lantern(Vector3(0, 2.15, -1.2))
	_light(Vector3(0, 0.9, -2.6), 8.5, 1.5, true)
	heat = 5.5
	smokes.append(Vector3(0, 0.9, -2.6))
	rooms.append(AABB(Vector3(-2.0, -0.3, -1.2), Vector3(4.0, 3.6, 3.0)))


func _well() -> void:
	for i in 12:
		var a := i * TAU / 12.0
		for y in 3:
			hard.blob(Vector3(cos(a + 0.26 * (y % 2)) * 1.05, 0.15 + y * 0.32, sin(a + 0.26 * (y % 2)) * 1.05), Vector3(0.34, 0.20, 0.30), ["8d8781", "9c958d", "7d7771"][(i + y) % 3], 0.10, 7, 4)
	soft.cone(Vector3(0, 0.55, 0), 0.95, 0.95, 0.04, 12, "2f6f8a")
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 1.25, 0, 0), Vector3(s * 1.25, 2.6, 0), 0.18, DARK)
	_beam(hard, Vector3(-1.35, 2.0, 0), Vector3(1.35, 2.0, 0), 0.16, WOOD)
	_beam(soft, Vector3(0.15, 2.0, 0), Vector3(0.15, 1.2, 0), 0.03, "d9c9a0")
	soft.cone(Vector3(0.15, 0.90, 0), 0.15, 0.20, 0.32, 8, WOOD)
	_turf_roof(1.7, 1.15, 2.45, 3.25, 0.20)
	hard.box(Vector3(2.3, 0.25, 0.8), Vector3(1.5, 0.45, 0.5), PALE)
	_lantern(Vector3(1.25, 2.0, -0.35))
	_light(Vector3(1.0, 1.9, -0.9), 7.0, 1.0)


## Trại bỏ không: hai cái lều bạt cũ, đống củi nguội và một tấm lưới đánh cá phơi quên từ đời nào.
func _camp() -> void:
	for t: Array in [[Vector3(-2.3, 0, 1.1), "c9b48a"], [Vector3(2.2, 0, 1.5), "9aa886"]]:
		var o: Vector3 = t[0]
		for s: float in [-1.0, 1.0]:
			_slab(hard, [o + Vector3(s * 1.25, 0, -1.3), o + Vector3(s * 1.25, 0, 1.3), o + Vector3(0, 1.85, 1.3), o + Vector3(0, 1.85, -1.3)], Vector3(s * 0.05, 0.04, 0), t[1], t[1])
		_gable(hard, o + Vector3(-1.25, 0, 1.25), o + Vector3(1.25, 0, 1.25), o + Vector3(0, 1.85, 1.25), Vector3(0, 0, 0.06), t[1])
		_beam(hard, o + Vector3(0, 0, -1.35), o + Vector3(0, 2.05, -1.35), 0.09, DARK)
		soft.box(o + Vector3(0.1, 0.12, 0.2), Vector3(0.8, 0.16, 1.7), "7a6a8a")
	for i in 7:
		var a := i * TAU / 7.0
		hard.blob(Vector3(cos(a) * 0.6, 0.10, -1.6 + sin(a) * 0.6), Vector3(0.20, 0.15, 0.18), STONE, 0.15, 6, 4)
	for i in 3:
		soft.tube([Vector3(cos(i * 2.1) * 0.4, 0.08, -1.6 + sin(i * 2.1) * 0.4), Vector3(0, 0.25, -1.6)], 0.07, 0.05, 5, "3a332f")
	for x: float in [-3.6, -1.6]:
		_beam(hard, Vector3(x, 0, -3.0), Vector3(x, 2.1, -3.0), 0.11, DARK)
	for i in 7:
		_beam(soft, Vector3(-3.55 + i * 0.31, 2.0 - 0.12 * sin(i * PI / 6.0), -3.0), Vector3(-3.55 + i * 0.31, 0.75, -3.0), 0.025, "d9cfb4")
	for y: float in [0.85, 1.2, 1.55, 1.9]:
		_beam(soft, Vector3(-3.55, y, -3.0), Vector3(-1.65, y, -3.0), 0.025, "d9cfb4")
	hard.box(Vector3(2.5, 0.35, -1.6), Vector3(0.8, 0.7, 0.8), "6f7f8f")
	soft.box(Vector3(2.5, 0.45, -2.02), Vector3(0.5, 0.18, 0.04), "e8e2d0")
	_lantern(Vector3(2.5, 0.90, -1.6), 0.17)
	_light(Vector3(2.5, 1.2, -1.8), 6.5, 0.9)


func _swing() -> void:
	hard.tube([Vector3(-1.6, -0.5, 0.6), Vector3(-1.5, 1.8, 0.6), Vector3(-1.2, 3.6, 0.4), Vector3(-1.3, 5.2, 0.4)], 0.42, 0.22, 8, "7a5a40")
	hard.tube([Vector3(-1.25, 3.5, 0.45), Vector3(0.6, 4.2, 0), Vector3(2.4, 4.35, -0.2)], 0.20, 0.10, 7, "7a5a40")
	for b: Array in [[Vector3(-1.6, 5.6, 0.4), 1.9], [Vector3(0.6, 5.2, 0.1), 1.5], [Vector3(2.2, 5.0, -0.2), 1.1]]:
		soft.blob(b[0], Vector3(b[1], b[1] * 0.75, b[1]), ["8fbb58", "7fae4e", "a3c766"][int(b[1]) % 3], 0.16, 10, 6)
	_lantern(Vector3(-0.3, 3.35, 0.2), 0.17)
	_beam(soft, Vector3(-0.3, 3.95, 0.2), Vector3(-0.3, 3.5, 0.2), 0.025, DARK)
	_light(Vector3(-0.3, 3.0, -0.2), 8.0, 1.1)
	hard.box(Vector3(-2.9, 0.30, -1.3), Vector3(1.4, 0.46, 0.5), PALE)
	pivot = Vector3(1.35, 4.15, -0.1)
	swing = true
	moving = LowPoly.new(14)
	for s: float in [-0.38, 0.38]:
		_beam(moving, Vector3(s, 0, 0), Vector3(s, -3.45, 0), 0.035, "d9c9a0")
	moving.box(Vector3(0, -3.48, 0), Vector3(1.0, 0.08, 0.36), PALE)
