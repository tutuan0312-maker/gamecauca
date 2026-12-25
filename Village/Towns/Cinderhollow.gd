class_name Cinderhollow
extends VillageForms
## Làng thằn lằn ở Emberfall: nhà khoét trong cột đá đội mũ sẫm, lò rèn bên suối dung nham, cầu đá, tượng rồng ngủ giữa sân.
## Trong nhà mát. Suối dung nham và cầu nằm ở Walkways.stream() và hình "stone_bridge".

const ROCK := ["7a564a", "8c6654", "6a4a46", "9a7560", "74524a"]   ## những lớp đá của cột
const CAVE := ["b08a70", "a57f68"]
const CAP := ["332a2f", "3f3439", "2b2328"]
const IRON := "3b3438"
const BRASS := "c98a3c"
const HOT := "ff8a3a"

const PLACE := {name = "Cinderhollow", hello = "Những cột đá đội mũ, cửa sổ hắt ánh lửa. Đằng sau có tiếng búa, đều như nhịp tim.",
	lamp = "ff9c50", sign = "7a3a24", tone = "3d3337", trees = "burnt", many = 6,
	note = "Ớt. Nhiều hơn mình nghĩ một chút. Rồi thêm một trái nữa cho người hay nói là không cay.",
	works = [
		{form = "tall_column", at = Vector2(-14.5, -9.5), r = 5.0, own = "cinder"},
		{form = "twin_column", at = Vector2(14.5, -10.5), r = 5.2, own = "ash"},
		{form = "squat_column", at = Vector2(-19, 3), r = 4.8, own = "spark"},
		{form = "stone_stall", at = Vector2(17.5, 3), r = 4.4, counter = true},
		{form = "forge", at = Vector2(-1, 21), r = 4.6, face = Vector2(0, 12)},
		{form = "stone_bridge", at = Vector2(0, 12.5), r = 1.3},
		{form = "sleeper", at = Vector2(0, 0), r = 3.2},
	],
	stream = [Vector2(-27, 9), Vector2(-12, 13.2), Vector2(0, 12.5), Vector2(12, 13.6), Vector2(27, 10)], gap = Vector2(0, 12.5),
	lamps = [Vector2(-7.5, -7), Vector2(7.5, -7), Vector2(-10, 5.5), Vector2(9.5, 6), Vector2(-3.4, 9.4), Vector2(3.6, 16.6), Vector2(-3.4, -20), Vector2(3.4, -20)],
	spots = [{form = "cool_shelter", near = 235.0, name = "Chòi đá mát"}, {form = "ore_cart", name = "Xe quặng bỏ quên"}, {form = "fire_watch", name = "Tháp canh núi lửa"},
		{form = "stone_lizard", name = "Thằn lằn đá"}, {form = "steam_vent", name = "Vòi hơi nước"}],
	stall = {goods = ["thermo"], name = "QUẦY CỦA FLINT", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"cinder": {home = "lua", name = "Granny Cinder", guest = "Giường đá mà ấm, vì bên dưới là dung nham", form = "lizard", size = 0.98, job = true, wool = "5fae9a", wear = {shawl = "d9793f", glasses = "d8c070"},
		day = [Vector2(-9.5, -6), Vector2(-5, -5.5), Vector2(-9.5, 0.5)], night = Vector2(-9, -8.2),
		says = [["Nhìn mặt cháu đỏ như hòn than kìa. Vào nhà ngồi cho mát đã, chuyện gì cũng để sau.", "Ngoài kia hòn đá nào cũng nên gõ thử trước khi ngồi. Gõ ba cái, nó không chạy thì là đá."],
			["Có bà cụ tai nhọn đi khắp nơi vác theo cái ghế. Hỏi thì bà ấy bảo từng ngồi nhầm.", "Dưới chân núi có ông rồng nằm ngủ. Tượng giữa sân là tạc theo ông ấy, để tụi nhỏ quen mà nói khẽ."],
			["Bà cụ ấy ngồi nghe rồng ngáy cả đêm. Sáng ra bà ấy khóc một chút, rồi xin ta trái ớt."],
			["Ta hỏi xin ớt làm gì. Bà ấy bảo có đứa cháu cứ khoe là ăn cay được. Mảnh giấy đây, ta giữ trong hũ ớt, nên hơi cay mắt."]]},
	"ember": {home = "lua", name = "Smith Ember", form = "lizard", size = 1.08, job = true, wool = "d9a24a", wear = {hat = "goggles", tone = "c98a3c", apron = "5a4038"},
		day = [Vector2(3.6, 19.2), Vector2(2.2, 17.2), Vector2(4.6, 21.5)], night = Vector2(3.4, 18.6),
		says = [["Đứng xa cái đe một chút! Rồi. Giờ thì chào bạn.", "Suối kia là dung nham thật. Có rào, có cầu. Ai cũng tưởng mình là người đầu tiên muốn thử thò chân."],
			["Tôi rèn mọi thứ: móc cửa, xoong nồi, lưỡi câu. Kiếm thì không. Ở đây chưa ai cần đánh ai cả.", "Mấy con thằn lằn đỏ rực ngoài đồng không phải họ hàng gì đâu. Chúng tôi chỉ giống nhau cái đuôi."],
			["Năm xưa có con tàu lớn đặt tôi một nghìn cái lưỡi câu. Rèn xong thì họ nhắn thôi, không câu nữa, họ thả cá đi hết rồi. Tôi treo cả nghìn cái lên xà nhà, gió vào kêu leng keng."],
			["Cái nồi bà cụ mang theo là tay tôi rèn đấy. Nồi thì khéo, mà vung thì méo. Bà ấy cười, bảo méo thì mới nhớ được ai làm."]]},
	"spark": {home = "lua", name = "Spark", guest = "Nhảy lên giường trước rồi mới nằm! Luật đấy", form = "lizard", size = 0.70, wool = "f0a86a", wear = {hat = "bow", tone = "5fc4c8"},
		day = [Vector2(-3.8, 5), Vector2(4.5, 4), Vector2(-13, 0), Vector2(4, -10), Vector2(5.2, 7.5)], night = Vector2(-13, 3),
		says = [["Chú có mang nước đá không? Cháu nghe nói nó là nước mà đứng yên.", "Sàn nhà là dung nham! À mà ở đây nói câu đó không vui lắm."],
			["Cháu rụng đuôi một lần rồi. Bà Cinder bảo mọc lại cái mới là lớn thêm một tuổi.", "Tối cháu ra ngoài cổng nghe ông rồng ngáy. Cháu ngáy theo cho ông ấy đỡ ngại."],
			["Chú Ember rèn cho cháu con cá bằng sắt. Nó chìm. Cháu vẫn thả xuống chậu mỗi tối cho nó đỡ khô."],
			["Khi nào chú gặp con cá biết phát sáng thật thì đừng nói là cháu có con cá sắt nhé. Cháu sợ nó buồn."]]},
	"flint": {home = "lua", name = "Flint", form = "lizard", size = 1.04, keeper = true, wool = "8a9ab8", wear = {hat = "cap", tone = "8a3a2c", apron = "d8c8a8"},
		says = [["Thuốc mát đây. Đắt à? Bạn bước ra khỏi bóng râm mười bước rồi quay lại hỏi giá lần nữa đi."]]},
	"ash": {home = "lua", name = "Ash", guest = "Nằm yên thì tro sẽ kể chuyện cho nghe", form = "lizard", size = 1.02, wool = "a8788f", wear = {hat = "straw", tone = "8a7a5c", scarf = "4f6f8f"},
		day = [Vector2(9.5, -6.5), Vector2(8.5, 8.6), Vector2(4, -4.6), Vector2(-7, 8.4)], night = Vector2(9, -8.5),
		says = [["Tôi quét tro. Núi lửa bên kia rắc xuống, tôi quét lên. Hai bên làm việc rất đều.", "Nhà khoét trong đá, tường dày hai sải tay. Trưa nào ngoài kia bốn trăm độ thì trong nhà vẫn ngủ được."],
			["Bom lửa không rơi vào làng đâu. Mấy cái mũ đá trên nóc là để đỡ đấy, mà lâu rồi chưa phải đỡ lần nào."],
			["Tro ở đây có khi lấp lánh như vảy cá. Tôi gom được một hũ. Người già bảo có con cá sáng từng bơi qua, sát ngọn núi."],
			["Hũ tro ấy tôi để dành cho người nào gặp được nó. Tôi nghĩ là bạn. Nhưng để tôi giữ hộ cho, tay bạn hay vung lắm."]]},
	"slate": {home = "lua", name = "Slate", form = "lizard", size = 1.06, spot = 0, wool = "7f9a5f", wear = {hat = "pot", tone = "6a6470", scarf = "d9793f"},
		day = [Vector2(2.6, -2.8), Vector2(-2.6, -3.0)], night = Vector2(2.2, -1.8),
		says = [["Đào quặng một mình cho yên. Trong chòi mát, cứ vào mà nghỉ.", "Gõ vào đá thì nghe tiếng đặc. Gõ vào thứ khác thì chạy."],
			["Tôi đào được một mảnh gì cong cong, sáng cả đêm. Đưa cho Ember nung chảy, nó không chảy. Tôi chôn lại chỗ cũ rồi."],
			["Bà cụ có cái ghế từng ngồi nghỉ ở đây. Bà ấy hỏi tôi có buồn không. Tôi bảo không. Bà ấy vẫn ngồi thêm một lúc."],
			["Từ đợt đó tôi kê thêm một cái ghế trong chòi. Của bạn đấy, nếu không có ai tai nhọn hơn tới ngồi."]]},
}

const JOBS := {
	"lua_cinder": {by = "ember", kind = "fish", fish = "ca_than", n = 2, gemi = 50, title = "Câu Cindergill cho Smith Ember",
		ask = "Bễ lò của tôi hôm nay yếu hơi. Thả hai con Cindergill vào gầm lò, chúng nó thở một cái là than hồng lên ngay. Câu giúp tôi nhé?",
		hint = "Cindergill có ở mọi hồ dung nham. Ban ngày nóng mấy trăm độ: uống thuốc điều nhiệt hoặc đeo vòng chịu nóng.", wait = "Hai con Cindergill. Đi buổi tối cho đỡ nóng, nếu bạn không vội.",
		done = "Phù một cái là đỏ rực! Xong mẻ này tôi thả chúng về hồ, kèm lời cảm ơn."},
	"lua_coal": {by = "ember", kind = "gather", what = "coal", n = 5, gemi = 60, title = "Nhặt than hồng cho lò rèn",
		ask = "Than tốt nhất là than núi lửa vừa nhả, còn đỏ bên trong. Quanh làng có rơi mấy cục. Nhặt cho tôi năm cục, cầm nhanh tay lên.",
		hint = "Than hồng đỏ rực, tới gần là nhặt được. Mang thuốc điều nhiệt, ngoài làng có thằn lằn magma.", wait = "Năm cục than còn đỏ. Cục nào chớp mắt với bạn thì để nó đi.",
		done = "Đúng loại này! Nghe tiếng nổ lách tách chưa? Tôi nghe cả đời vẫn thích."},
	"lua_pick": {by = "ember", kind = "deliver", to = "slate", gemi = 65, title = "Mang cuốc chim tới Slate",
		ask = "Slate đào quặng ngoài kia, cuốc cùn tới mức đào bằng đuôi còn nhanh hơn. Tôi rèn cho anh ấy cái mới. Bạn mang tới giúp nhé?",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Đường xa và nóng: mang thuốc điều nhiệt hoặc đeo vòng, tới chòi đá là mát.", wait = "Chòi đá mát, đi theo mũi chỉ. Đừng chống cuốc xuống mấy hòn đá lạ.",
		done = "Cuốc mới! Cán còn ấm. Nói với Ember là tôi không khóc nhé, bụi thôi."},
	"lua_maw": {by = "ember", kind = "zone", planet = "lua", gemi = 110, gift = {thermo = 1}, level = 1, title = "Vượt The Crater's Maw",
		ask = "Trong The Crater's Maw có ba ngọn đèn đá, ngày trước ông nội tôi thắp để thợ mỏ biết giờ dung nham lên. Giờ tắt cả rồi. Bạn dám vào đó thắp lại không?",
		hint = "The Crater's Maw là khu khó: dung nham dâng theo nhịp, nghe còi thì trèo lên cao. Bắt buộc có thuốc điều nhiệt, thêm bình máu càng tốt.", wait = "Ba ngọn đèn trong miệng núi lửa, rồi mở rương. Uống thuốc trước khi bước vào.",
		done = "Tối qua tôi thấy ánh đèn hắt lên mây! Ông nội mà còn thì ông mắng bạn liều, rồi ông đãi bạn ăn."},
	"lua_pot": {by = "ember", kind = "deliver", to = "dot", gemi = 105, gift = {health = 1}, level = 1, title = "Mang cái nồi tới Auntie Dot",
		ask = "Trên con tàu hỏng ở The Driftwreck có cô robot nấu ăn, nồi thủng còn nhiều hơn nồi lành. Tôi rèn cho cô ấy một cái mới. Lần này vung không méo. Hơi méo thôi.",
		hint = "Auntie Dot ở trạm Patchwork Station, trên The Driftwreck. Đêm ở đó lạnh, vào nhà là ấm.", wait = "Trạm Patchwork Station, trên The Driftwreck. Đừng đội nồi đi đường, trông kỳ lắm.",
		done = "Nồi mới! Cái này nấu đủ cho bảy trăm người. Tôi vui quá, tôi nấu ngay đây. Ai ăn thì… tính sau."},
	"lua_lizard": {by = "cinder", kind = "photo", what = "lizard", gemi = 85, title = "Chụp ảnh một con thằn lằn magma",
		ask = "Spark cứ đòi ra ngoài làm quen với mấy con thằn lằn magma. Ta cần tấm ảnh cho nó thấy cái miệng khạc lửa. Cháu chụp giúp ta, đứng thật xa vào.",
		hint = "Thằn lằn magma khạc lửa từ xa. Uống thuốc che giấu, hoặc giữ R soi ống nhòm rồi bấm P.", wait = "Thằn lằn magma, chụp lúc nó há miệng thì càng tốt. Đừng để nó há miệng vì cháu.",
		done = "Trời đất. Spark xem xong hỏi ta, thế nó đánh răng bằng gì. Thôi, ít ra nó hết đòi ra ngoài."},
	"lua_crab": {by = "cinder", kind = "fish", fish = "cua_da", n = 1, gemi = 60, title = "Câu một con Hotseat Crab",
		ask = "Nhà ta thiếu cái ghế. Có con Hotseat Crab trông y như hòn đá, lại còn ấm lưng. Cháu câu cho ta một con, ta hỏi xem nó có chịu ở lại không.",
		hint = "Hotseat Crab có ở mọi hồ dung nham. Nhớ thuốc điều nhiệt hoặc vòng chịu nóng.", wait = "Hotseat Crab, giống hòn đá có chân. Câu lên rồi thì đừng ngồi thử.",
		done = "Ta hỏi rồi, nó bảo không thích bị ngồi. Lịch sự lắm. Ta đưa nó về hồ, rồi ta đi mua ghế."},
	"lua_wyrm": {by = "cinder", kind = "fish", fish = "luon_rong", n = 1, gemi = 100, level = 1, title = "Câu một con Wyrmling",
		ask = "Người ta đồn con Wyrmling là con của ông rồng dưới chân núi. Ta muốn nhìn xem nó có giống không. Cháu câu lên cho ta một con, nhìn xong ta thả.",
		hint = "Wyrmling chỉ có ở hồ riêng, xem chấm hồ câu trên bản đồ. Mang thuốc điều nhiệt.", wait = "Wyrmling ấy, dài, có râu, hay ngáp.",
		done = "Giống cái mũi. Mà nó cũng ngáy nữa! Thôi về đi con, ngủ với ông đi."},
	"lua_warm": {by = "cinder", kind = "deliver", to = "floe", gemi = 100, gift = {thermo = 1}, level = 1, title = "Mang hộp than ấm tới Nana Floe",
		ask = "Ở Frostholm có bà Floe than lạnh chân suốt sáu mươi năm nay. Ta thì thừa nóng. Cháu mang cho bà ấy hộp than này, để dưới gầm giường là ấm cả mùa.",
		hint = "Nana Floe ở làng Huddlestead, trên Frostholm. Đêm ở đó dưới -50 °C.", wait = "Làng Huddlestead, trên Frostholm. Đừng mở nắp hộp giữa đường.",
		done = "Ấm quá… Chân ta quên mất cảm giác này rồi. Nóng với lạnh mà chia nhau được thì hay nhỉ."},
}


func draw(form: String, _info := {}) -> void:
	match form:
		"tall_column": _tall_column()
		"twin_column": _twin_column()
		"squat_column": _squat_column()
		"stone_stall": _stone_stall()
		"forge": _forge()
		"stone_bridge": _stone_bridge()
		"sleeper": _sleeper()
		"cool_shelter": _cool_shelter()
		"ore_cart": _ore_cart()
		"fire_watch": _fire_watch()
		"stone_lizard": _stone_lizard()
		"steam_vent": _steam_vent()
		"gate": _gate()
		"post": _post()
		"fence": _chain()
		"stone": hard.cone(Vector3(0, -0.10, 0), 0.58, 0.55, 0.15, 6, "6a5a5e", 0.0)
		_: super(form)
	_things(form)


## Cửa, ghế và những trò nhỏ, xem Handles.gd. Giường thì _bed() tự khai.
func _things(form: String) -> void:
	match form:
		"tall_column":
			_door(Vector3(0, 0.02, -3.7), 1.0, 2.05, "hinge", "7a4a3c", {arch = true})
			_switch(Vector3(1.6, 1.2, -1.8))
			_use(Vector3(1.75, 1.1, 1.0), "nếm nồi ớt", "fire_hit", ["Cay xé lưỡi! Khói xì ra hai bên tai", "Lần này chỉ liếm mép thìa. Vẫn cay"], {sip = true, reach = 1.7, db = -4.0, pitch = 1.2})
		"twin_column":
			_door(Vector3(0, 0.02, -3.4), 1.0, 2.05, "hinge", "5f6a7a", {arch = true})
			_switch(Vector3(1.2, 1.2, -1.6))
			_use(Vector3(1.05, 1.0, 1.2), "nhìn vào hũ tro sáng", "ui_page", ["Tro của những đốm sáng cũ. Mỗi hũ một màu", "Lắc nhẹ, một chấm sáng bay lên rồi tắt"], {reach = 1.5})
		"squat_column":
			_door(Vector3(0, 0.02, -3.65), 1.0, 2.05, "hinge", "8a5a3c", {arch = true})
			_switch(Vector3(1.6, 1.2, -1.8))
			_seat(Vector3(3.4, 0.61, -3.4), Vector3.FORWARD, {words = "ngồi lên xích đu", ride = true, stir = 1.0, play = "đu mạnh hơn", sound = "rope", lines = ["Xích kêu leng keng. Ghế đồng ấm sẵn", "Cao nữa là chạm mũ đá"]})
			_use(Vector3(-2.4, 0.6, -3.3), "vớt thử con cá sắt", "swim", ["Nặng trịch. Không cắn câu, không cãi lại", "Thả nó về chậu. Nó chìm một mạch"], {reach = 1.6})
		"forge":
			_use(Vector3(1.6, 1.0, -1.2), "gõ búa lên đe", "anvil", ["Keng! Tia lửa bắn ra như pháo hoa", "Thanh sắt cong thêm một chút. Hình như là lưỡi câu", "Keng, keng. Tay còn tê"], {loud = true, own = "ember", says = "Gõ đều tay vào. Được đấy, mèo con!"})
			_use(Vector3(2.3, 0.8, 1.4), "đạp bễ", "steam", ["Lò phừng lên, nóng hừng hực"], {pitch = 0.6, db = -4.0, reach = 1.6})
		"sleeper":
			_use(Vector3(1.1, 0.9, -2.4), "xoa đầu rồng đá", "cat_happy", ["Ngủ ngon nhé. Hình như nó vừa phì ra chút khói", "Ấm như thật. Chắc tại chậu lửa"], {reach = 1.7})
		"cool_shelter":
			for i in 2:
				_seat(Vector3(0.2 + 1.2 * i, 0.50, 2.2 - 0.4 * i), Vector3.FORWARD)
			_use(Vector3(-1.6, 1.0, 1.8), "uống nước mát trong chum", "drink", ["Mát lịm. Ở đây nước quý hơn vàng", "Hắt chút nước lên mặt. Tỉnh cả người"], {sip = true})
		"ore_cart":
			_use(Vector3(0, 1.0, -1.4), "đẩy xe quặng", "door_metal", ["Bánh xe kêu ken két, nhích được nửa gang tay", "Đẩy tiếp thì phải ăn thêm cá"], {pitch = 0.7})
		"fire_watch":
			_use(Vector3(0, 7.0, 0.35), "đánh chiêng", "gong", ["Boong... tiếng chiêng lăn dài xuống thung lũng", "Hai tiếng là báo động, một tiếng là chào nhau"], {loud = true, db = 3.0, reach = 2.2})
			_seat(Vector3(0, 5.92, -1.6), Vector3.FORWARD, {words = "ngồi mép đài ngắm núi lửa"})
		"stone_lizard":
			_use(Vector3(2.3, 1.0, -2.4), "chỉnh lại khăn cho thằn lằn", "door_cloth", ["Gọn gàng rồi. Nó có vẻ đỡ lạnh", "Ai đan cái khăn này khéo thật"])
		"steam_vent":
			for x: float in [-0.7, 0.7]:
				_seat(Vector3(x, 0.49, -3.15), Vector3.BACK)
			_use(Vector3(1.6, 1.0, -0.9), "bịt thử miệng ống", "steam", ["Phì! Ria mép xoăn tít", "Ấm như tắm hơi. Mà mèo không tắm"], {reach = 1.8})


# ---------------------------------------------------------------- cột đá

## Cột đá nhiều lớp, thắt lại ở cổ rồi đội một phiến mũ sẫm. room: bán kính phòng khoét bên trong, 0 là cột đặc.
func _hoodoo(at: Vector3, r: float, high: float, cap: float, room := 0.0) -> void:
	var line: Array = [Vector2(r * 1.12, -0.8)]
	var n := 11
	for j in n + 1:
		var u := float(j) / n
		var wide := r * lerpf(1.06, 0.60, smoothstep(0.30, 1.0, u)) * (1.0 + (0.045 if j % 3 == 0 else -0.02))
		line.append(Vector2(wide, high * u))
	var gate := func(p: Vector3) -> bool: return room > 0.0 and p.z < at.z and absf(p.x - at.x) < 1.05 and p.y < 2.1
	_round(line, 20, ROCK, false, gate, 0.035, at)
	# Mũ đá: phiến dày, mép sứt, nghiêng nhẹ.
	var top := at + Vector3(0.12, high, 0.08)
	_round([Vector2(r * 0.55, -0.15), Vector2(cap * 0.92, 0.10), Vector2(cap, 0.42), Vector2(cap * 0.90, 0.86), Vector2(cap * 0.62, 1.18), Vector2(0.05, 1.32)], 14, CAP, false, Callable(), 0.07, top)
	if room > 0.0:
		_round([Vector2(room, -0.3), Vector2(room, 1.2), Vector2(room * 0.98, 2.2), Vector2(room * 0.86, 3.0), Vector2(room * 0.58, 3.55), Vector2(0.05, 3.8)], 24, CAVE, true, gate, 0.0, at)
		hard.cone(at + Vector3(0, -0.9, 0), room + 0.3, room + 0.3, 0.92, 20, "8a6a58")


## Cửa sổ trên vỏ ngoài của cột vừa dựng bằng _hoodoo(at, r, high), ở góc `deg` và độ cao `y`.
func _window_on(at: Vector3, r: float, high: float, deg: float, y: float, size: Vector2) -> void:
	var n := Vector3(cos(deg_to_rad(deg)), 0, sin(deg_to_rad(deg)))
	_glow_hole(at + n * (r * lerpf(1.06, 0.60, smoothstep(0.30, 1.0, (y - size.y * 0.5) / high)) * 1.03 + 0.06) + Vector3(0, y, 0), n, size)


## Cửa vòm khoét vào chân cột, viền đá sẫm, bậc thềm.
func _doorway(from: float, to: float) -> void:
	_arch_way(1.0, 0.5, from, to, 3, ["5a4246", "4b363a"])
	hard.box(Vector3(0, -0.45, (from + to) * 0.5 - 0.3), Vector3(2.3, 0.94, absf(to - from) + 1.2), "8a6a58")


## Ô cửa sổ khoét sâu, bên trong có ánh lửa. `n` là hướng ra ngoài.
func _glow_hole(at: Vector3, n: Vector3, size: Vector2) -> void:
	n = n.normalized()
	var x := n.cross(Vector3.UP).normalized()
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		_beam(soft, at + x * cos(a) * size.x * 1.15 + Vector3.UP * sin(a) * size.y * 1.12, at + x * cos(b) * size.x * 1.15 + Vector3.UP * sin(b) * size.y * 1.12, 0.26, "3a2c30")
	soft.glow = 0.70
	var color := Color(glow).srgb_to_linear()
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		soft.tri(at + n * 0.03, at + n * 0.03 + x * cos(a) * size.x + Vector3.UP * sin(a) * size.y, at + n * 0.03 + x * cos(b) * size.x + Vector3.UP * sin(b) * size.y, color, at - n)
	soft.glow = 0.0


## Đèn treo bằng xích trên trần.
func _hang(at: Vector3, top: float) -> void:
	_beam(soft, Vector3(at.x, top, at.z), at, 0.03, IRON)
	_lantern(at, 0.22)


func _bed(at: Vector3, cloth: String) -> void:
	hard.box(at + Vector3(0, 0.20, 0), Vector3(1.15, 0.42, 2.0), "6a4c44")
	soft.box(at + Vector3(0, 0.46, 0), Vector3(1.02, 0.14, 1.85), cloth)
	soft.blob(at + Vector3(0, 0.58, 0.72), Vector3(0.38, 0.11, 0.20), "f0dcc0", 0.05, 8, 4)
	_rest(at + Vector3(0, 0.53, -0.1), Vector3.BACK)


## Nhà cao nhất làng: cột đá có cầu thang vòng quanh, bên trong là bếp ớt của Granny Cinder.
func _tall_column() -> void:
	step = "stone"
	_hoodoo(Vector3.ZERO, 3.75, 10.2, 4.1, 2.9)
	_doorway(-2.7, -4.35)
	for a: float in [15.0, 165.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_window_on(Vector3.ZERO, 3.75, 10.2, a, 1.8, Vector2(0.36, 0.50))
		_glow_hole(n * 2.72 + Vector3(0, 1.8, 0), -n, Vector2(0.36, 0.50))
	for part: Vector2 in [Vector2(250, 4.4), Vector2(292, 5.6), Vector2(60, 6.6), Vector2(205, 7.4), Vector2(330, 8.2), Vector2(262, 8.0)]:
		_window_on(Vector3.ZERO, 3.75, 10.2, part.x, part.y, Vector2(0.30, 0.44))
	# Bậc đá vòng quanh cột lên tới cổ.
	for i in 22:
		var a := deg_to_rad(-35.0 + i * 13.0)
		var y := 0.25 + i * 0.36
		var wide := 3.75 * lerpf(1.06, 0.60, smoothstep(0.30, 1.0, y / 10.2))
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.48
		_slab(hard, [out * (wide - 0.3) - side + Vector3(0, y, 0), out * (wide + 0.85) - side + Vector3(0, y, 0), out * (wide + 0.85) + side + Vector3(0, y, 0), out * (wide - 0.3) + side + Vector3(0, y, 0)], Vector3(0, 0.18, 0), "a5806a", "5a4246")
	# Dây ớt phơi trước cửa.
	for s: float in [-1.0, 1.0]:
		_beam(soft, Vector3(s * 1.5, 2.9, -4.0), Vector3(s * 2.6, 2.7, -3.5), 0.05, IRON)
		for i in 5:
			soft.cone(Vector3(s * (1.6 + 0.22 * i), 2.35 - 0.05 * (i % 2), -4.0 + 0.09 * i), 0.0, 0.055, 0.42, 5, ["d8382a", "e0562a"][i % 2])
	# Bên trong.
	hard.box(Vector3(1.75, 0.45, 1.1), Vector3(1.4, 0.9, 1.0), "6a4c44")
	soft.box(Vector3(1.75, 0.92, 1.1), Vector3(1.55, 0.08, 1.15), "4a383a")
	for i in 3:
		soft.cone(Vector3(1.35 + 0.42 * i, 0.96, 1.15 + 0.1 * (i % 2)), 0.17, 0.20, 0.30, 9, [BRASS, "8a4a3a", "5fae9a"][i])
	_bed(Vector3(-1.75, 0, 0.8), "d9793f")
	for i in 5:
		soft.cone(Vector3(-0.6 + 0.3 * i, 1.75 - 0.04 * (i % 2), 2.45), 0.0, 0.06, 0.45, 5, "d8382a")
	hard.cone(Vector3(0.1, 0, 0.4), 0.55, 0.62, 0.42, 9, "7a5a4c")
	soft.cone(Vector3(0.1, 0.42, 0.4), 0.13, 0.17, 0.12, 8, "f0dcc0")
	soft.cone(Vector3(0, 0.02, -0.5), 1.5, 1.5, 0.03, 14, "a8483a")
	soft.cone(Vector3(0, 0.03, -0.5), 1.0, 1.0, 0.03, 14, "5fae9a")
	_hang(Vector3(0, 2.55, 0.2), 3.7)
	_lantern(Vector3(1.55, 2.25, -4.35), 0.17)
	_light(Vector3(0, 2.3, 0.2), 6.0, 1.6)
	_light(Vector3(1.4, 2.0, -4.9), 6.5, 1.0)
	rooms.append(AABB(Vector3(-2.7, -0.3, -2.7), Vector3(5.4, 3.9, 5.4)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -4.2), Vector3(1.9, 2.4, 1.6)))


## Nhà đôi: hai cột đá nối nhau bằng một nhịp cầu trên cao. Nhà của Ash.
func _twin_column() -> void:
	step = "stone"
	_hoodoo(Vector3(-0.4, 0, 0), 3.35, 7.0, 3.6, 2.65)
	_hoodoo(Vector3(4.5, 0, 1.8), 1.55, 5.4, 2.0)
	_arch_way(1.0, 0.5, -2.4, -3.95, 3, ["5a4246", "4b363a"])
	hard.box(Vector3(0, -0.45, -3.5), Vector3(2.3, 0.94, 2.8), "8a6a58")
	var a0 := Vector3(1.7, 4.2, 0.7)
	var b0 := Vector3(3.6, 4.0, 1.5)
	for i in 5:
		var p := a0.lerp(b0, i / 5.0) + Vector3(0, 0.22 * sin(i / 5.0 * PI), 0)
		var q := a0.lerp(b0, (i + 1) / 5.0) + Vector3(0, 0.22 * sin((i + 1) / 5.0 * PI), 0)
		var z := Vector3(-0.2, 0, 0.55)
		_slab(hard, [p - z, q - z, q + z, p + z], Vector3(0, 0.24, 0), "a5806a", "5a4246")
	for a: float in [90.0, 175.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_window_on(Vector3(-0.4, 0, 0), 3.35, 7.0, a, 1.8, Vector2(0.36, 0.50))
		_glow_hole(Vector3(-0.4, 1.8, 0) + n * 2.48, -n, Vector2(0.36, 0.50))
	for part: Vector2 in [Vector2(248, 4.5), Vector2(292, 5.2), Vector2(200, 5.0)]:
		_window_on(Vector3(-0.4, 0, 0), 3.35, 7.0, part.x, part.y, Vector2(0.28, 0.42))
	for part: Vector2 in [Vector2(265, 2.2), Vector2(240, 3.6)]:
		_window_on(Vector3(4.5, 0, 1.8), 1.55, 5.4, part.x, part.y, Vector2(0.24, 0.36))
	# Chổi quét tro và mấy hũ tro trước cửa.
	for i in 2:
		_beam(soft, Vector3(2.0 + 0.3 * i, 0, -3.6), Vector3(2.15 + 0.3 * i, 1.7, -3.2), 0.06, "7a5a40")
		soft.cone(Vector3(2.0 + 0.3 * i, 0, -3.6), 0.20, 0.06, 0.42, 7, "c9a45c")
	for i in 3:
		hard.blob(Vector3(-2.3 - 0.55 * i, 0.32, -3.0 + 0.3 * i), Vector3(0.26, 0.34, 0.26), ["5a5058", "8a7a78", "6a5a5e"][i], 0.03, 9, 6)
	# Bên trong.
	_bed(Vector3(-1.95, 0, 0.6), "4f6f8f")
	hard.box(Vector3(1.05, 0.35, 1.3), Vector3(1.1, 0.7, 0.8), "6a4c44")
	for i in 3:
		soft.blob(Vector3(0.75 + 0.3 * i, 0.86, 1.3), Vector3(0.12, 0.16, 0.12), ["d8c8a8", "8a9ab8", "f0c070"][i], 0.02, 8, 5)
	soft.glow = 0.55
	soft.blob(Vector3(1.05, 1.02, 1.3), Vector3(0.10, 0.03, 0.10), "e8f4ff", 0.0, 7, 3)
	soft.glow = 0.0
	soft.cone(Vector3(-0.3, 0.02, -0.4), 1.3, 1.3, 0.03, 14, "4f6f8f")
	soft.cone(Vector3(-0.3, 0.03, -0.4), 0.8, 0.8, 0.03, 14, "d8c8a8")
	_hang(Vector3(-0.4, 2.5, 0.1), 3.7)
	_lantern(Vector3(-1.55, 2.25, -3.95), 0.17)
	_light(Vector3(-0.4, 2.2, 0.1), 6.0, 1.5)
	_light(Vector3(-1.4, 2.0, -4.5), 6.5, 1.0)
	rooms.append(AABB(Vector3(-2.9, -0.3, -2.5), Vector3(5.0, 3.9, 5.0)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -3.8), Vector3(1.9, 2.4, 1.5)))


## Nhà lùn: tảng đá bè như cây nấm, chân có bộ đồ chơi của Spark.
func _squat_column() -> void:
	step = "stone"
	_hoodoo(Vector3.ZERO, 3.7, 4.9, 4.7, 2.85)
	_hoodoo(Vector3(-3.9, 0, 2.2), 1.0, 2.6, 1.35)
	_doorway(-2.6, -4.3)
	for a: float in [0.0, 60.0, 180.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_window_on(Vector3.ZERO, 3.7, 4.9, a, 1.8, Vector2(0.40, 0.44))
		_glow_hole(n * 2.66 + Vector3(0, 1.8, 0), -n, Vector2(0.40, 0.44))
	for a: float in [238.0, 270.0, 302.0]:
		_window_on(Vector3.ZERO, 3.7, 4.9, a, 3.35, Vector2(0.32, 0.36))
	# Xích đu, con cá sắt trong chậu.
	for x: float in [2.6, 4.2]:
		_beam(hard, Vector3(x, 0, -3.4), Vector3(x, 2.2, -3.4), 0.12, IRON)
	_beam(hard, Vector3(2.5, 2.2, -3.4), Vector3(4.3, 2.2, -3.4), 0.12, IRON)
	moving = LowPoly.new(5)
	pivot = Vector3(3.4, 2.15, -3.4)
	swing = true
	for x: float in [-0.4, 0.4]:
		_beam(moving, Vector3(x, 0, 0), Vector3(x, -1.55, 0), 0.04, "8a7a70")
	moving.box(Vector3(0, -1.58, 0), Vector3(1.0, 0.08, 0.38), BRASS)
	hard.cone(Vector3(-2.4, 0, -3.3), 0.50, 0.58, 0.36, 12, BRASS)
	soft.cone(Vector3(-2.4, 0.28, -3.3), 0.50, 0.50, 0.03, 12, "4fb0b8")
	soft.blob(Vector3(-2.4, 0.34, -3.3), Vector3(0.24, 0.09, 0.08), "8a8f9c", 0.0, 8, 5)
	# Bên trong.
	_bed(Vector3(-1.8, 0, 0.9), "5fc4c8")
	_bed(Vector3(1.8, 0, 0.9), "f0a86a")
	hard.box(Vector3(0, 0.30, 2.1), Vector3(1.1, 0.6, 0.6), "6a4c44")
	for i in 3:
		soft.cone(Vector3(-0.3 + 0.3 * i, 0.60, 2.1), 0.11, 0.0, 0.34, 4, [HOT, "5fc4c8", "f0dcc0"][i])
	soft.cone(Vector3(0, 0.02, -0.4), 1.5, 1.5, 0.03, 14, "c9793f")
	soft.cone(Vector3(0, 0.03, -0.4), 0.95, 0.95, 0.03, 14, "f0dcc0")
	_hang(Vector3(0, 2.5, 0.2), 3.7)
	_lantern(Vector3(1.55, 2.25, -4.3), 0.17)
	_light(Vector3(0, 2.2, 0.2), 6.0, 1.5)
	_light(Vector3(1.4, 2.0, -4.9), 6.5, 1.0)
	rooms.append(AABB(Vector3(-2.6, -0.3, -2.6), Vector3(5.2, 3.9, 5.2)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -4.1), Vector3(1.9, 2.4, 1.6)))


# ---------------------------------------------------------------- công trình chung

## Lò rèn bên suối: vòm lò đỏ rực, đe, bễ, dưới mái mũ đá treo những chiếc lưỡi câu chưa ai lấy.
func _forge() -> void:
	step = "stone"
	hard.cone(Vector3(0, -0.6, 0), 4.7, 4.5, 0.68, 14, "5a4a4e")
	for v: Vector2 in [Vector2(-3.4, -2.3), Vector2(3.4, -2.3), Vector2(-3.4, 2.7), Vector2(3.4, 2.7)]:
		_round([Vector2(0.62, -0.4), Vector2(0.55, 0.8), Vector2(0.40, 2.2), Vector2(0.44, 3.4), Vector2(0.62, 4.1)], 9, ROCK, false, Callable(), 0.06, Vector3(v.x, 0, v.y))
	_round([Vector2(0.4, 4.0), Vector2(4.6, 4.15), Vector2(5.0, 4.55), Vector2(4.4, 5.05), Vector2(2.6, 5.5), Vector2(1.0, 5.75)], 16, CAP, false, Callable(), 0.05)
	# Vòm lò.
	var gate := func(p: Vector3) -> bool: return p.z < 1.2 and absf(p.x) < 0.75 and p.y < 1.55 and p.y > 0.5
	_round([Vector2(1.75, -0.2), Vector2(1.75, 0.6), Vector2(1.68, 1.2), Vector2(1.45, 1.8), Vector2(0.95, 2.4), Vector2(0.62, 3.0), Vector2(0.58, 6.6), Vector2(0.72, 6.9)], 18, ["6a4038", "7a4a3c", "5a363a"], false, gate, 0.02, Vector3(0, 0, 1.7))
	hard.box(Vector3(0, 0.30, 0.25), Vector3(2.4, 0.6, 0.8), "4b363a")
	soft.glow = 0.75
	soft.blob(Vector3(0, 0.85, 1.4), Vector3(0.95, 0.62, 0.9), "ff7a22", 0.10, 10, 6)
	soft.glow = 0.9
	soft.blob(Vector3(0, 0.75, 0.75), Vector3(0.55, 0.30, 0.35), "ffc060", 0.12, 8, 5)
	soft.glow = 0.0
	smokes.append(Vector3(0, 7.0, 1.7))
	# Máng dẫn dung nham từ lò ra bể.
	hard.box(Vector3(-2.3, 0.22, 0.2), Vector3(1.5, 0.45, 1.5), "3a2c30")
	soft.glow = 0.78
	soft.box(Vector3(-2.3, 0.45, 0.2), Vector3(1.15, 0.05, 1.15), "ff8a2a")
	soft.glow = 0.0
	# Đe trên khúc đá, búa và thanh sắt đỏ.
	hard.cone(Vector3(1.6, 0, -1.2), 0.45, 0.38, 0.62, 9, "6a4c44")
	hard.box(Vector3(1.6, 0.72, -1.2), Vector3(0.42, 0.22, 0.42), IRON)
	hard.box(Vector3(1.6, 0.92, -1.2), Vector3(1.05, 0.20, 0.40), "55505a")
	soft.cone(Vector3(2.13, 0.92, -1.2), 0.10, 0.02, 0.01, 6, "55505a")
	soft.glow = 0.7
	soft.box(Vector3(1.5, 1.05, -1.2), Vector3(0.7, 0.05, 0.10), "ff9a3a")
	soft.glow = 0.0
	_beam(soft, Vector3(1.95, 1.05, -1.05), Vector3(2.3, 1.18, -0.7), 0.05, "7a5a40")
	soft.box(Vector3(1.92, 1.08, -1.08), Vector3(0.16, 0.14, 0.26), "55505a")
	# Bễ da, thùng nước nguội, giá đồ nghề.
	hard.blob(Vector3(2.3, 0.6, 1.5), Vector3(0.55, 0.42, 0.85), "8a5a3c", 0.03, 9, 6)
	soft.tube([Vector3(2.0, 0.55, 1.4), Vector3(1.4, 0.5, 1.4)], 0.14, 0.08, 7, IRON)
	hard.cone(Vector3(-2.6, 0, -1.6), 0.50, 0.56, 0.75, 11, "7a5a40")
	soft.cone(Vector3(-2.6, 0.68, -1.6), 0.48, 0.48, 0.03, 11, "4fb0b8")
	_beam(soft, Vector3(-3.4, 2.4, 0.9), Vector3(-3.4, 2.4, 2.6), 0.07, IRON)
	for i in 4:
		_beam(soft, Vector3(-3.4, 2.4, 1.1 + 0.4 * i), Vector3(-3.4, 1.6, 1.1 + 0.4 * i), 0.05, "7a5a40")
		soft.box(Vector3(-3.4, 1.55, 1.1 + 0.4 * i), Vector3(0.10, 0.20, 0.26), "55505a")
	# Lưỡi câu treo thành hàng dưới mái.
	for i in 13:
		var a := TAU * i / 13.0
		var top := Vector3(cos(a) * 3.0, 4.12, sin(a) * 2.6)
		var low := top + Vector3(0, -0.85 - 0.15 * (i % 3), 0)
		_beam(soft, top, low, 0.02, "8a7a70")
		soft.tube([low, low + Vector3(0, -0.22, 0), low + Vector3(0.07, -0.32, 0), low + Vector3(0.15, -0.28, 0), low + Vector3(0.16, -0.18, 0)], 0.025, 0.012, 5, "c9c4cc")
	_light(Vector3(0, 1.5, -0.4), 10.0, 2.0, true)
	_lantern(Vector3(3.4, 3.1, -2.9), 0.19)
	_light(Vector3(3.0, 2.8, -3.2), 7.0, 1.0)


## Cầu đá cong qua suối dung nham. Lòng cầu cao hơn suối nên đi qua không bỏng.
func _stone_bridge() -> void:
	step = "stone"
	var n := 12
	var long := 3.5
	for i in n:
		var z0 := lerpf(-long, long, float(i) / n)
		var z1 := lerpf(-long, long, (i + 0.97) / n)
		var y0 := 0.92 * pow(cos(z0 / long * PI * 0.5), 0.8) - 0.02
		var y1 := 0.92 * pow(cos(z1 / long * PI * 0.5), 0.8) - 0.02
		_slab(hard, [Vector3(-1.5, y0 - 0.42, z0), Vector3(1.5, y0 - 0.42, z0), Vector3(1.5, y1 - 0.42, z1), Vector3(-1.5, y1 - 0.42, z1)], Vector3(0, 0.42, 0), ["a5806a", "967262"][i % 2], "5a4246")
		for s: float in [-1.0, 1.0]:
			if i % 2 == 0:
				hard.blob(Vector3(s * 1.45, (y0 + y1) * 0.5 + 0.32, (z0 + z1) * 0.5), Vector3(0.26, 0.42, 0.34), ["6a4a46", "7a564a"][i / 2 % 2], 0.10, 7, 5)
	for s: float in [-1.0, 1.0]:
		for z: float in [-2.9, 2.9]:
			hard.cone(Vector3(s * 1.5, -0.2, z), 0.36, 0.26, 1.35, 7, "4b363a")
			_lantern(Vector3(s * 1.5, 1.42, z), 0.17)
	_light(Vector3(0, 2.0, 0), 9.0, 1.4)


## Tượng rồng ngủ cuộn tròn quanh chậu lửa giữa sân.
func _sleeper() -> void:
	hard.cone(Vector3(0, -0.5, 0), 3.3, 3.15, 0.62, 18, "5a4a4e")
	var skin := "8c6654"
	var line: Array = []
	for i in 19:
		var u := i / 18.0
		var a := deg_to_rad(-60.0 - 312.0 * u)
		line.append(Vector3(cos(a) * lerpf(1.95, 2.25, u), lerpf(0.62, 0.28, u), sin(a) * lerpf(1.95, 2.25, u)))
	hard.tube(line.slice(0, 10), 0.60, 0.62, 10, skin)
	hard.tube(line.slice(9), 0.62, 0.08, 10, skin)
	for i in 15:
		var at: Vector3 = line[i + 1]
		var thick := 0.60 if i < 9 else lerpf(0.60, 0.12, (i - 8) / 7.0)
		soft.cone(at + Vector3(0, thick * 0.85, 0), 0.16 + 0.10 * thick, 0.0, 0.22 + 0.25 * thick, 4, "4b363a")
	# Đầu gối lên đuôi, mắt nhắm, sừng cong.
	var head := Vector3(1.55, 0.72, -1.95)
	hard.blob(head, Vector3(0.62, 0.48, 0.56), skin, 0.04, 11, 7)
	hard.blob(head + Vector3(-0.62, -0.10, -0.22), Vector3(0.52, 0.32, 0.38), "9a7560", 0.04, 10, 6)
	for s: float in [-1.0, 1.0]:
		var side := Vector3(0.33, 0, -0.94) * s
		soft.tube([head + Vector3(-0.22, 0.24, 0) + side * 0.36, head + Vector3(-0.36, 0.14, 0) + side * 0.48, head + Vector3(-0.50, 0.18, 0) + side * 0.42], 0.035, 0.025, 5, "2b2328")
		soft.blob(head + Vector3(-1.05, 0.02, -0.36) + side * 0.14, Vector3(0.05, 0.05, 0.05), "2b2328", 0.0, 6, 4)
		hard.tube([head + Vector3(0.18, 0.36, 0) + side * 0.26, head + Vector3(0.52, 0.72, 0.12) + side * 0.40, head + Vector3(0.95, 0.82, 0.22) + side * 0.34], 0.12, 0.02, 6, "d8c8a8")
	smokes.append(head + Vector3(-1.1, 0.1, -0.4))
	# Cánh gập trên lưng.
	for i in 3:
		_gable(hard, Vector3(-1.75, 0.95, -0.9 + 0.65 * i), Vector3(-2.55, 0.35, -0.5 + 0.65 * i), Vector3(-1.35, 1.65 - 0.2 * i, 0.4 + 0.6 * i), Vector3(0.08, 0.05, 0), ["74524a", "6a4a46", "7a564a"][i])
	# Chậu lửa ở giữa vòng cuộn.
	hard.cone(Vector3(0, 0.1, 0), 0.55, 0.85, 0.55, 11, IRON)
	soft.tube([Vector3(0, 0.62, 0), Vector3(0, 0.70, 0)], 0.88, 0.88, 14, BRASS)
	_fire(Vector3(0, 0.55, 0), 0.85)
	_light(Vector3(0, 2.0, 0), 13.0, 2.1, true)


## Quầy thuốc trong hốc đá, mái là phiến đá mũ.
func _stone_stall() -> void:
	step = "stone"
	sign_at = Vector3(0, 2.98, -1.98)
	hard.box(Vector3(0, 0.52, -1.0), Vector3(3.2, 1.04, 0.75), "6a4a46")
	hard.box(Vector3(0, 1.08, -1.0), Vector3(3.5, 0.12, 1.0), "a5806a")
	for i in 5:
		hard.blob(Vector3(-1.28 + 0.64 * i, 0.45, -1.42), Vector3(0.36, 0.42, 0.16), ROCK[i], 0.10, 7, 5)
	for i in 5:
		soft.cone(Vector3(-1.2 + i * 0.36, 1.15, -0.95), 0.10, 0.10, 0.24, 7, "5cc8ff")
		soft.cone(Vector3(-1.2 + i * 0.36, 1.39, -0.95), 0.05, 0.04, 0.09, 6, "e8dcc0")
	for s: float in [-1.0, 1.0]:
		_round([Vector2(0.60, -0.4), Vector2(0.52, 1.0), Vector2(0.40, 2.3), Vector2(0.55, 3.4)], 9, ROCK, false, Callable(), 0.06, Vector3(s * 2.4, 0, -1.3))
		_round([Vector2(0.75, -0.4), Vector2(0.62, 1.2), Vector2(0.50, 2.6), Vector2(0.62, 3.7)], 9, ROCK, false, Callable(), 0.06, Vector3(s * 2.3, 0, 2.2))
	_slab(hard, [Vector3(-2.3, 0, 2.3), Vector3(2.3, 0, 2.3), Vector3(2.3, 3.5, 2.3), Vector3(-2.3, 3.5, 2.3)], Vector3(0, 0, 0.4), "8c6654", "74524a")
	_round([Vector2(0.4, 3.42), Vector2(3.4, 3.50), Vector2(3.75, 3.85), Vector2(3.2, 4.30), Vector2(1.8, 4.60), Vector2(0.05, 4.72)], 14, CAP, false, Callable(), 0.05, Vector3(0, 0, 0.35))
	soft.box(Vector3(0, 2.98, -1.86), Vector3(2.7, 0.66, 0.14), "2b2328")
	for x: float in [-1.1, 1.1]:
		_beam(soft, Vector3(x, 3.5, -1.86), Vector3(x, 3.25, -1.86), 0.05, IRON)
	for k in 2:
		hard.box(Vector3(0, 0.9 + 0.9 * k, 2.0), Vector3(3.4, 0.10, 0.50), "4b363a")
		for i in 6:
			soft.blob(Vector3(-1.4 + 0.56 * i, 1.14 + 0.9 * k, 2.0), Vector3(0.14, 0.18, 0.14), ["5cc8ff", BRASS, "5fae9a", "d9793f"][(i + k) % 4], 0.03, 8, 5)
	# Tảng băng quấn vải ướt để hàng khỏi chảy.
	hard.box(Vector3(-3.5, 0.40, 0.2), Vector3(0.95, 0.8, 0.95), "9fd8e8")
	soft.box(Vector3(-3.5, 0.62, 0.2), Vector3(1.02, 0.45, 1.02), "8a4a3a")
	hard.blob(Vector3(3.5, 0.36, -0.1), Vector3(0.36, 0.40, 0.36), BRASS, 0.03, 9, 6)
	_lantern(Vector3(1.65, 2.35, -1.75), 0.18)
	_lantern(Vector3(-1.65, 2.35, -1.75), 0.18)
	_light(Vector3(0.3, 2.2, -2.2), 8.0, 1.4)


# ---------------------------------------------------------------- điểm nhỏ

## Chòi đá mát của Slate: khoét trong một tảng đá, cửa rộng, có chum nước và hai cái ghế.
func _cool_shelter() -> void:
	step = "stone"
	var gate := func(p: Vector3) -> bool: return p.z < 1.2 and absf(p.x) < 1.35 and p.y < 2.3
	_round([Vector2(3.4, -0.8), Vector2(3.3, 0.6), Vector2(3.0, 1.6), Vector2(2.5, 2.6), Vector2(2.0, 3.4)], 22, ROCK, false, gate, 0.03, Vector3(0, 0, 1.2))
	_round([Vector2(2.75, -0.3), Vector2(2.7, 0.9), Vector2(2.4, 1.9), Vector2(1.7, 2.7), Vector2(0.05, 3.1)], 22, CAVE, true, gate, 0.0, Vector3(0, 0, 1.2))
	_round([Vector2(1.6, 3.2), Vector2(3.3, 3.45), Vector2(3.6, 3.85), Vector2(2.9, 4.35), Vector2(0.05, 4.65)], 14, CAP, false, Callable(), 0.06, Vector3(0.1, 0, 1.2))
	for s: float in [-1.0, 1.0]:
		hard.blob(Vector3(s * 1.55, 0.9, -1.55), Vector3(0.55, 1.6, 0.65), "6a4a46", 0.10, 8, 6)
	hard.blob(Vector3(0, 2.75, -1.35), Vector3(1.9, 0.60, 0.75), "74524a", 0.10, 9, 5)
	hard.cone(Vector3(0, -0.9, 1.2), 3.0, 3.0, 0.92, 20, "8a6a58")
	hard.blob(Vector3(-1.7, 0.50, 1.9), Vector3(0.42, 0.55, 0.42), "5f8f9a", 0.03, 10, 7)
	soft.cone(Vector3(-1.7, 0.98, 1.9), 0.30, 0.30, 0.04, 10, "8fe0ea")
	for i in 2:
		hard.cone(Vector3(0.2 + 1.2 * i, 0, 2.2 - 0.4 * i), 0.30, 0.34, 0.50, 8, "7a5a40")
	hard.cone(Vector3(0.6, 0, 3.0), 0.42, 0.48, 0.62, 9, "6a4c44")
	soft.blob(Vector3(0.6, 0.76, 3.0), Vector3(0.20, 0.14, 0.18), "e0b05a", 0.20, 6, 4)
	for i in 6:
		hard.blob(Vector3(-3.5 + 0.35 * (i % 3), 0.18 + 0.28 * (i / 3), -1.6 + 0.4 * (i % 2)), Vector3(0.30, 0.26, 0.28), ["5a4a4e", BRASS, "4b3f43"][i % 3], 0.2, 6, 4)
	_beam(soft, Vector3(3.2, 0, -1.4), Vector3(3.0, 1.5, -1.1), 0.07, "7a5a40")
	soft.tube([Vector3(2.55, 1.42, -1.05), Vector3(3.0, 1.55, -1.1), Vector3(3.45, 1.40, -1.15)], 0.07, 0.02, 5, "55505a")
	_hang(Vector3(0, 2.2, 1.2), 3.0)
	_lantern(Vector3(1.0, 2.05, -2.05), 0.17)
	_light(Vector3(0, 1.9, 1.2), 6.0, 1.4)
	_light(Vector3(0.9, 1.9, -2.6), 7.0, 1.0)
	rooms.append(AABB(Vector3(-2.4, -0.3, -1.3), Vector3(4.8, 3.2, 4.8)))


## Đường ray cụt và chiếc xe quặng chất đầy đá sáng.
func _ore_cart() -> void:
	step = "stone"
	for i in 11:
		hard.box(Vector3(0, 0.03, -4.4 + 0.85 * i), Vector3(2.0, 0.12, 0.32), "5a4038")
	for s: float in [-0.62, 0.62]:
		_beam(hard, Vector3(s, 0.16, -4.8), Vector3(s, 0.16, 4.2), 0.12, "6a6470")
	_slab(hard, [Vector3(-0.75, 0.55, -1.1), Vector3(0.75, 0.55, -1.1), Vector3(0.75, 0.55, 1.1), Vector3(-0.75, 0.55, 1.1)], Vector3(0, 0.1, 0), IRON, IRON)
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * 0.75, 0.55, -1.1), Vector3(s * 0.75, 0.55, 1.1), Vector3(s * 1.05, 1.45, 1.35), Vector3(s * 1.05, 1.45, -1.35)], Vector3(-s * 0.08, 0, 0), "6a4c44", "8a5a3c")
		_slab(hard, [Vector3(-0.75, 0.55, s * 1.1), Vector3(0.75, 0.55, s * 1.1), Vector3(1.05, 1.45, s * 1.35), Vector3(-1.05, 1.45, s * 1.35)], Vector3(0, 0, -s * 0.08), "6a4c44", "8a5a3c")
		for z: float in [-0.7, 0.7]:
			soft.tube([Vector3(s * 0.55, 0.40, z), Vector3(s * 0.72, 0.40, z)], 0.30, 0.30, 10, "55505a")
	for i in 11:
		var a := i * 2.4
		soft.glow = 0.55 if i % 3 == 0 else 0.0
		soft.blob(Vector3(cos(a) * 0.55, 1.38 + 0.14 * (i % 3), sin(a) * 0.8), Vector3(0.32, 0.26, 0.30), "ffb04a" if i % 3 == 0 else ["5a4a4e", BRASS][i % 2], 0.2, 6, 4)
	soft.glow = 0.0
	# Cửa hầm đã lấp.
	for s: float in [-1.0, 1.0]:
		_beam(hard, Vector3(s * 1.5, -0.3, 4.0), Vector3(s * 1.3, 2.8, 4.0), 0.32, "5a4038")
	_beam(hard, Vector3(-1.8, 2.85, 4.0), Vector3(1.8, 2.85, 4.0), 0.34, "5a4038")
	for i in 14:
		var a := i * 2.4
		hard.blob(Vector3(cos(a) * 1.3 * sqrt(i / 14.0), 0.5 + 0.17 * i * 0.75, 4.35 + 0.2 * sin(a)), Vector3(0.75, 0.60, 0.65), ROCK[i % 5], 0.2, 7, 5)
	_lantern(Vector3(1.15, 2.35, 3.65), 0.19)
	_beam(soft, Vector3(1.15, 2.7, 3.7), Vector3(1.15, 2.5, 3.65), 0.03, IRON)
	_light(Vector3(1.0, 2.2, 3.0), 8.0, 1.2)


## Tháp canh núi lửa: cột đá có bậc vòng quanh, trên đỉnh treo chiếc chiêng báo động.
func _fire_watch() -> void:
	step = "stone"
	_round([Vector2(2.2, -0.8), Vector2(2.1, 0.4), Vector2(1.75, 1.8), Vector2(1.55, 3.4), Vector2(1.7, 4.8), Vector2(2.0, 5.6)], 16, ROCK, false, Callable(), 0.04)
	hard.cone(Vector3(0, 5.55, 0), 2.35, 2.45, 0.35, 14, "4b363a")
	for i in 17:
		var a := deg_to_rad(-90.0 + i * 25.0)
		var y := 0.12 + i * 0.34
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.46
		_slab(hard, [out * 1.35 - side * 0.8 + Vector3(0, y, 0), out * 3.0 - side + Vector3(0, y, 0), out * 3.0 + side + Vector3(0, y, 0), out * 1.35 + side * 0.8 + Vector3(0, y, 0)], Vector3(0, 0.18, 0), "a5806a", "5a4246")
	for i in 9:
		var a := deg_to_rad(60.0 + i * 27.0)
		hard.box(Vector3(cos(a) * 2.2, 6.25, sin(a) * 2.2), Vector3(0.28, 0.75, 0.28), "6a4a46")
	# Chiêng đồng trên khung.
	for s: float in [-0.9, 0.9]:
		_beam(hard, Vector3(s, 5.9, 0.5), Vector3(s, 8.1, 0.5), 0.14, IRON)
	_beam(hard, Vector3(-1.1, 8.1, 0.5), Vector3(1.1, 8.1, 0.5), 0.16, IRON)
	soft.tube([Vector3(0, 7.2, 0.46), Vector3(0, 7.2, 0.56)], 0.68, 0.68, 16, BRASS)
	for z: float in [0.45, 0.57]:
		soft.blob(Vector3(0, 7.2, z), Vector3(0.66, 0.66, 0.04), "e0a850", 0.0, 14, 5)
	soft.blob(Vector3(0, 7.2, 0.40), Vector3(0.18, 0.18, 0.06), BRASS, 0.0, 9, 5)
	_lantern(Vector3(0.9, 7.6, 0.2), 0.20)
	_lantern(Vector3(0.0, 1.5, -2.2), 0.17)
	_light(Vector3(0.7, 7.4, -0.3), 10.0, 1.3)
	_light(Vector3(0, 1.5, -2.8), 7.0, 1.0)


## Con thằn lằn đá khổng lồ nằm phơi nắng, lâu quá nên hoá đá. Leo lên lưng được.
func _stone_lizard() -> void:
	step = "stone"
	var skin := "6a5a5e"
	hard.tube([Vector3(1.9, 0.75, -2.6), Vector3(1.0, 0.95, -1.2), Vector3(0.1, 1.05, 0.4), Vector3(0.3, 0.75, 2.0), Vector3(1.4, 0.40, 3.2), Vector3(2.9, 0.22, 3.6), Vector3(4.0, 0.12, 3.0)], 0.85, 0.10, 10, skin)
	hard.blob(Vector3(0.4, 0.95, -0.2), Vector3(1.25, 0.95, 1.6), skin, 0.06, 12, 7)
	hard.blob(Vector3(2.3, 0.85, -3.2), Vector3(0.85, 0.62, 1.0), "74646a", 0.05, 11, 7)
	for s: float in [-1.0, 1.0]:
		soft.blob(Vector3(2.3 + s * 0.55, 1.25, -3.3), Vector3(0.20, 0.16, 0.24), "4b3f43", 0.0, 8, 5)
		soft.tube([Vector3(2.3 + s * 0.55, 1.30, -3.52), Vector3(2.3 + s * 0.70, 1.28, -3.36)], 0.03, 0.03, 4, "2b2328")
		hard.tube([Vector3(1.0 + s * 0.9, 0.7, -1.3), Vector3(1.0 + s * 1.9, 0.55, -1.8), Vector3(1.0 + s * 2.1, 0.1, -2.4)], 0.32, 0.22, 7, skin)
		hard.tube([Vector3(0.1 + s * 0.9, 0.7, 1.0), Vector3(0.1 + s * 1.9, 0.55, 1.3), Vector3(0.1 + s * 2.0, 0.1, 0.6)], 0.34, 0.22, 7, skin)
	for i in 8:
		var u := i / 7.0
		soft.cone(Vector3(lerpf(1.4, 0.35, u), 1.62 + 0.22 * sin(u * PI), lerpf(-2.0, 1.8, u)), 0.20, 0.0, 0.45, 4, "4b3f43")
	# Ai đó buộc cho nó một chiếc khăn.
	soft.tube([Vector3(1.75, 0.80, -2.35), Vector3(1.90, 0.80, -2.62)], 0.92, 0.88, 12, "d9793f")
	soft.box(Vector3(2.65, 0.75, -2.25), Vector3(0.35, 0.95, 0.08), "d9793f")
	hard.cone(Vector3(-1.9, 0, -2.4), 0.30, 0.24, 1.0, 7, "4b363a")
	_lantern(Vector3(-1.9, 1.25, -2.4), 0.19)
	_light(Vector3(-1.7, 1.4, -2.9), 8.0, 1.2)


## Vòi hơi nước: ba miệng ống đá phì hơi, cạnh đó là băng ghế để ngồi chờ.
func _steam_vent() -> void:
	step = "stone"
	for part: Array in [[Vector3(0, 0, 0.8), 1.5, 1.9], [Vector3(2.0, 0, -0.3), 0.9, 1.1], [Vector3(-1.9, 0, -0.2), 0.75, 0.8]]:
		var at: Vector3 = part[0]
		var r: float = part[1]
		var h: float = part[2]
		_round([Vector2(r * 1.5, -0.5), Vector2(r * 1.2, h * 0.35), Vector2(r * 0.75, h * 0.8), Vector2(r * 0.6, h), Vector2(r * 0.42, h * 0.98), Vector2(r * 0.36, h * 0.6)], 14, ["c9a88a", "b8957a", "d8bc9a", "a88470"], false, Callable(), 0.06, at)
		soft.glow = 0.5
		soft.cone(at + Vector3(0, h * 0.62, 0), r * 0.40, r * 0.40, 0.04, 10, "8fe8e0")
		soft.glow = 0.0
		smokes.append(at + Vector3(0, h + 0.2, 0))
	for i in 9:
		var a := TAU * i / 9.0
		soft.cone(Vector3(cos(a) * 2.9, 0.01, 0.4 + sin(a) * 2.6), 0.42, 0.40, 0.05, 9, ["8fd8d0", "e0c070", "d9956a"][i % 3], 0.05)
	hard.box(Vector3(0, 0.42, -3.2), Vector3(2.8, 0.14, 0.65), "7a5a40")
	for x: float in [-1.1, 1.1]:
		hard.cone(Vector3(x, -0.2, -3.2), 0.28, 0.24, 0.56, 7, "4b363a")
	hard.cone(Vector3(2.4, 0, -3.0), 0.26, 0.20, 1.3, 7, "4b363a")
	_lantern(Vector3(2.4, 1.55, -3.0), 0.19)
	_light(Vector3(2.0, 1.7, -3.2), 8.0, 1.2)


# ---------------------------------------------------------------- cổng, cột đèn, rào

## Cổng: hai cột đá đội mũ, ở giữa treo bảng sắt.
func _gate() -> void:
	sign_at = Vector3(0, 3.55, -0.20)
	_hoodoo(Vector3(-3.6, 0, 0), 1.25, 4.9, 1.7)
	_hoodoo(Vector3(3.6, 0, 0), 1.15, 5.7, 1.6)
	_beam(hard, Vector3(-3.0, 4.35, 0), Vector3(3.0, 4.55, 0), 0.26, IRON)
	soft.box(Vector3(0, 3.55, 0), Vector3(4.0, 0.90, 0.20), "2b2328")
	for y: float in [3.06, 4.04]:
		soft.box(Vector3(0, y, 0), Vector3(4.15, 0.09, 0.26), BRASS)
	for x: float in [-1.6, 1.6]:
		_beam(soft, Vector3(x, 4.5, 0), Vector3(x, 4.0, 0), 0.05, IRON)
	for s: float in [-1.0, 1.0]:
		_glow_hole(Vector3(s * 3.6, 1.7, -1.42), Vector3.FORWARD, Vector2(0.24, 0.38))
		_glow_hole(Vector3(s * 3.6, 1.7, 1.42), Vector3.BACK, Vector2(0.24, 0.38))
		_lantern(Vector3(s * 2.25, 2.55, 0), 0.21)
		_beam(soft, Vector3(s * 2.25, 4.4, 0), Vector3(s * 2.25, 2.75, 0), 0.03, IRON)
	_light(Vector3(-2.2, 2.4, -0.8), 7.5, 1.0)
	_light(Vector3(2.2, 2.4, -0.8), 7.5, 1.0)


func _post() -> void:
	hard.cone(Vector3(0, -0.3, 0), 0.34, 0.20, 0.8, 6, "5a4246")
	_beam(hard, Vector3(0, 0.3, 0), Vector3(0, 2.6, 0), 0.10, IRON)
	soft.tube([Vector3(0, 2.55, 0), Vector3(0, 2.72, -0.25), Vector3(0, 2.62, -0.55), Vector3(0, 2.42, -0.62)], 0.04, 0.03, 5, IRON)
	_lantern(Vector3(0, 2.12, -0.62), 0.21)


## Cọc đá thô nối bằng xích.
func _chain() -> void:
	for x: float in [-2.1, 0.0, 2.1]:
		hard.cone(Vector3(x, -0.4, 0), 0.30, 0.20, 1.45, 6, ["6a4a46", "5a4246", "7a564a"][int(x) % 3], 0.05)
	for x: float in [-2.1, 0.0]:
		hard.tube([Vector3(x, 0.88, 0), Vector3(x + 1.05, 0.62, 0), Vector3(x + 2.1, 0.88, 0)], 0.045, 0.045, 5, "55505a")
