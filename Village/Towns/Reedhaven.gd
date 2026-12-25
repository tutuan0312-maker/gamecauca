class_name Reedhaven
extends VillageForms
## Làng rùa ở Lilymere: nhà lau sậy trên bè nổi, bè nối nhau bằng cầu ván, thuyền sậy, tháp canh, hải đăng, đèn hoa sen ở giữa.
## Bè và cầu nằm ở Walkways.decks(). Hình nhấp nhô nhẹ theo sóng, còn chỗ đứng thì yên.

const REED := ["c79f4c", "b68c3f", "d2b062", "bd9546"]
const INNER := ["dcc28a", "cfb274"]
const ROPE := "7d5a34"
const PETAL := ["ffb3cc", "ff9abb", "ffd9e6"]
const LEAF := "5fa85c"
const TEAL := "3f9fa8"

const PLACE := {name = "Reedhaven", hello = "Mùi sậy phơi nắng. Bè khẽ kêu cót két, và ngọn hải đăng quay một vòng chào khách.",
	lamp = "ffd98a", sign = "4f7a5a", plain = true, high = 0.62, gate = -14.6,
	note = "Đợi. Đợi thêm chút nữa. À, với lại đừng ăn một mình.",
	works = [
		{form = "reed_hall", at = Vector2(-15.9, -9.5), r = 3.9, own = "shellby"},
		{form = "reed_cone", at = Vector2(16.4, -9.0), r = 3.9, own = "tilly"},
		{form = "boat_house", at = Vector2(-17.4, 10.0), r = 3.9, own = "puddle"},
		{form = "lily_stall", at = Vector2(0, 17), r = 3.9, counter = true},
		{form = "reed_tower", at = Vector2(17.9, 8.7), r = 2.6},
		{form = "lighthouse", at = Vector2(10.8, 24.2), r = 2.7, face = Vector2(4, 19.7)},
		{form = "lotus_lamp", at = Vector2(0, 0), r = 2.8},
	],
	decks = [
		{a = Vector2(0, 0), half = 7.0}, {a = Vector2(-15, -9), half = 5.6}, {a = Vector2(15.5, -8.5), half = 5.6}, {a = Vector2(-16.5, 9.5), half = 5.6},
		{a = Vector2(0, 17), half = 5.4}, {a = Vector2(17.5, 8.5), half = 4.6}, {a = Vector2(10.5, 24), half = 4.5}, {a = Vector2(0, -21.5), half = 6.6},
		{a = Vector2(0, 0), b = Vector2(-15, -9), half = 1.2}, {a = Vector2(0, 0), b = Vector2(15.5, -8.5), half = 1.2}, {a = Vector2(0, 0), b = Vector2(-16.5, 9.5), half = 1.2},
		{a = Vector2(0, 0), b = Vector2(0, 17), half = 1.2}, {a = Vector2(0, 0), b = Vector2(17.5, 8.5), half = 1.2}, {a = Vector2(0, 17), b = Vector2(10.5, 24), half = 1.2},
		{a = Vector2(0, 0), b = Vector2(0, -21.5), half = 1.4},
	],
	ladders = [Vector2(0, -28.0), Vector2(-19.75, -11.85), Vector2(20.4, -11.2), Vector2(-21.3, 12.3), Vector2(21.6, 10.5)],
	nodes = [Vector2(0, -4.9), Vector2(4.3, -2.36), Vector2(4.41, 2.14), Vector2(0, 4.9), Vector2(-4.25, 2.44), Vector2(-4.2, -2.52),
		Vector2(-11.9, -7.15), Vector2(12.34, -6.77), Vector2(-13.4, 7.7), Vector2(0, 12.6), Vector2(3.6, 14.4), Vector2(4.3, 19.7), Vector2(7.84, 22.2),
		Vector2(14.6, 7.1), Vector2(0, -19.5)],
	links = [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 0], [5, 6], [1, 7], [4, 8], [3, 9], [9, 10], [10, 11], [11, 12], [2, 13], [0, 14]],
	lamps = [Vector2(3.15, -5.45), Vector2(6.3, 0), Vector2(3.3, 5.35), Vector2(-3.15, 5.45), Vector2(-6.3, 0), Vector2(-3.15, -5.45), Vector2(-5.2, -18.8), Vector2(5.2, -18.8)],
	spots = [{form = "diver_raft", near = 235.0, name = "Bè thợ lặn"}, {form = "sunken_mast", name = "Cột buồm chìm"}, {form = "lotus_rack", name = "Giàn phơi sen"},
		{form = "bell_buoy", name = "Phao chuông"}, {form = "great_shell", name = "Vỏ ốc lớn"}],
	stall = {goods = ["health", "cloak"], name = "QUẦY CỦA BROOK", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"shellby": {home = "nuoc", name = "Grandpa Shellby", guest = "Ừm... cứ ngủ. Ta cũng định ngủ... từ hôm qua", form = "turtle", size = 1.04, job = true, wool = "7a8a4f", wear = {glasses = "c9a24a", scarf = "c0593f"},
		day = [Vector2(-11.9, -7.15), Vector2(-4.2, -2.52), Vector2(0, -4.9)], night = Vector2(-11.9, -7.15),
		says = [["Chào… cháu. Khoan, ta chưa nói hết câu chào. …Rồi. Chào cháu.", "Làng này không có bờ. Hôm nào nhớ bờ quá thì ta ngồi giữa bè cho xa mép nước."],
			["Ba cụ rùa lớn ngoài kia là họ hàng của ta. Các cụ quên tên rồi, ai gọi gì cũng ừ.", "Tối tối có con cá voi hát. Tai ta nghễnh ngãng mà vẫn nghe được, là hiểu nó to cỡ nào."],
			["Dạo bà cụ tai nhọn ghé hành tinh này, bão kéo làng trôi sang tận mặt bên kia. Bà ấy chỉ gặp mấy cụ rùa lớn. Các cụ kể lại, mất ba năm mới kể xong."],
			["Ít lâu sau có cái chai trôi tới mép bè. Trong chai có mảnh giấy, chữ của bà ấy. Ta định đọc ngay, mà rồi ta đợi. Đợi cháu đấy."]]},
	"tilly": {home = "nuoc", name = "Captain Tilly", guest = "Võng của thuyền trưởng. Hôm nay cho mượn", form = "turtle", size = 1.0, job = true, wool = "4f8a8f", wear = {hat = "captain", scarf = "e8c050"},
		day = [Vector2(0, -19.5), Vector2(12.34, -6.77), Vector2(4.3, -2.36)], night = Vector2(12.34, -6.77),
		says = [["Bến Reedhaven xin chào! Tàu của bạn đậu ngay bè này được, tôi giữ chỗ cho rồi.", "Cầu ván nối các bè với nhau. Ván nào kêu to nhất là ván chắc nhất, đừng hỏi vì sao."],
			["Cá mập không bén mảng tới bè đâu. Chúng nó sợ mùi trà của Grandpa Shellby.", "Hồi trước tôi chạy nhanh nhất làng đấy. Bốn phút một vòng bè chính."],
			["Tôi vớt được cái chai có thư của một bạn lạc đà nhỏ, thả từ một cái giếng giữa sa mạc. Nước chảy kiểu gì thì tôi chịu, nhưng thư thì tới nơi."],
			["Bạn đi nhiều thế, có khi quen hết bảy làng rồi. Ngày nào mọi người ngồi chung một bàn, tôi xin chân chở bàn."]]},
	"puddle": {home = "nuoc", name = "Puddle", guest = "Bè đu đưa nên ngủ ngon lắm!", form = "turtle", size = 0.70, wool = "8fbf6a", wear = {hat = "bow", tone = "ff8fb0"},
		day = [Vector2(4.41, 2.14), Vector2(-13.4, 7.7), Vector2(0, 4.9), Vector2(14.6, 7.1), Vector2(3.6, 14.4)], night = Vector2(-13.4, 7.7),
		says = [["Chú không có mai à? Thế lúc ngại thì chú chui vào đâu?", "Cháu đang tập đi nhanh. Chú có thấy cháu vừa đi không? Vừa nãy đấy."],
			["Bè nhà cháu có mái làm bằng cái thuyền úp ngược. Lỡ nước dâng thì lật lại là đi được luôn.", "Cháu thả thuyền giấy mỗi sáng. Chưa cái nào quay về, chắc nó thích chỗ mới."],
			["Đêm qua cháu thấy dưới nước có cái gì sáng, dài lắm, đi mãi chưa hết. Ông Shellby bảo cháu nằm mơ, mà ông cũng nhìn theo."],
			["Chú gặp con cá sáng thì chú bảo nó là ở Reedhaven còn một cái bè trống nhé. Cháu quét rồi."]]},
	"brook": {home = "nuoc", name = "Brook", form = "turtle", size = 1.02, keeper = true, wool = "9a7a4f", wear = {hat = "straw", tone = "e2c47a", apron = "ffd9e6"},
		says = [["Bình máu, thuốc che giấu, giao trong ngày. Tôi nói thế chứ chưa hứa là ngày nào."]]},
	"wade": {home = "nuoc", name = "Wade", form = "turtle", size = 1.03, wool = "5f6f9a", wear = {hat = "beanie", tone = "c0453a", apron = "4a5a6a"},
		day = [Vector2(7.84, 22.2), Vector2(4.3, 19.7), Vector2(0, 12.6)], night = Vector2(7.84, 22.2),
		says = [["Tôi giữ hải đăng. Đèn quay một vòng thì tôi cũng đi một vòng. Đèn nhanh hơn.", "Đứng ở đây nhìn được cả vùng bão ngoài kia. Nó xoay hoài một chỗ, chắc cũng đang tìm đường."],
			["Có đêm tôi chiếu đèn trúng con bạch tuộc khổng lồ. Hai bên cùng ngại, cùng tắt đèn."],
			["Thuyền trưởng Pluck ở Mudgrave hứa ghé chơi từ năm kia. Tôi vẫn thắp thêm một ngọn cho anh ấy."],
			["Đèn này chiếu tới đâu tôi không rõ. Nhưng từ hôm quen bạn, tôi quay nó về phía bạn hay bay tới."]]},
	"coral": {home = "nuoc", name = "Coral", form = "turtle", size = 0.98, spot = 0, wool = "c9705a", wear = {hat = "goggles", tone = "3f9fa8", scarf = "e2c47a"},
		day = [Vector2(2.6, -2.8), Vector2(-2.6, -3.0)], night = Vector2(2.2, -1.8),
		says = [["Thợ lặn đây. Tôi nín thở được bốn mươi phút. Nói chuyện thì tôi nín được mười giây thôi.", "Lửa đốt trong chậu đất, đừng lo cháy bè. Tôi lo suốt rồi."],
			["Dưới kia có một cột buồm cũ, đứng thẳng như đang chờ ai kéo lên. Tôi buộc cho nó cái đèn."],
			["Lặn sâu thì nghe nước kể chuyện. Nó kể có một bầy cá nhỏ được thả xuống đây, từ một cái bể kính, lâu lắm rồi."],
			["Tôi tìm được cái bể ấy rồi. Vỡ một góc. Tôi trồng sen vào, trông như chưa từng có ai buồn ở đó."]]},
}

const JOBS := {
	"nuoc_nipper": {by = "shellby", kind = "fish", fish = "tom_sen", n = 2, gemi = 40, title = "Câu Lotus Nipper cho Grandpa Shellby",
		ask = "Mấy cây sen quanh bè lá um tùm quá, che hết cả nắng của ta. Lotus Nipper tỉa lá khéo lắm. Cháu câu cho ta hai con, ta thuê chúng nó một buổi.",
		hint = "Lotus Nipper có ở khắp Biển sen, câu từ lá sen hay mép bè đều được.", wait = "Lotus Nipper, hai con, càng to. Ta không vội. Ta chưa bao giờ vội.",
		done = "Tỉa đẹp quá, tròn vo. Ta trả công chúng nó bằng bánh vụn rồi thả về."},
	"nuoc_whale": {by = "shellby", kind = "photo", what = "whale", gemi = 65, title = "Chụp ảnh cá voi",
		ask = "Đêm nào ta cũng nghe nó hát mà chưa thấy mặt. Lúc ta ngẩng lên thì nó lặn mất rồi. Cháu nhanh hơn ta, chụp cho ta một tấm nhé?",
		hint = "Cá voi nổi lên thở ở ngoài khơi xa. Giữ R phóng to rồi bấm P lúc nó nhô lên.", wait = "Cá voi, chụp lúc nó nổi lên. Nghe tiếng hát thì nhìn về phía đó.",
		done = "To thế này mà hát nhỏ nhẹ vậy. Ta treo ở đầu giường, tối nghe hát thì nhìn ảnh."},
	"nuoc_jelly": {by = "shellby", kind = "fish", fish = "sua_trang", n = 1, gemi = 65, level = 1, title = "Câu một con Lullaby Jelly",
		ask = "Puddle không chịu ngủ, cứ đòi thức canh thuyền giấy. Con Lullaby Jelly sáng lên từng nhịp, nhìn một lúc là díp mắt. Cháu câu giúp ta một con.",
		hint = "Lullaby Jelly chỉ cắn câu khi trời tối. Giữ T để đêm tới nhanh.", wait = "Ban đêm nhé. Đừng nhìn nó lâu quá, cháu ngủ mất thì ai mang về.",
		done = "Puddle ngủ rồi. Ta cũng… ngủ một chút. Tiền ở… trên bàn."},
	"nuoc_shell": {by = "shellby", kind = "deliver", to = "crank", gemi = 95, gift = {thermo = 1}, level = 1, title = "Mang vỏ ốc tới Crank",
		ask = "Có anh robot tên Crank ở The Driftwreck, suốt ngày ngồi nghe ăng-ten rè. Ta gửi cho anh ấy cái vỏ ốc này. Áp vào tai là có biển, khỏi cần điện.",
		hint = "Crank ở trạm Patchwork Station, trên The Driftwreck. Đêm ở đó lạnh, ngoài trạm có robot gác.", wait = "Trạm Patchwork Station, trên The Driftwreck. Đừng nghe hết biển của người ta dọc đường.",
		done = "Có sóng thật… Tôi nghe cả đời toàn sóng khác. Cảm ơn ông cụ. Tôi sẽ nghe mỗi tối, sau giờ quay ăng-ten."},
	"nuoc_pearl": {by = "tilly", kind = "gather", what = "pearl", n = 5, gemi = 45, title = "Nhặt ngọc trai trên lá sen",
		ask = "Đợt sóng vừa rồi hất mấy con trai lên lá sen quanh đây, chúng há miệng thở mà không biết đường xuống. Bạn gom giúp năm con, tôi thả lại, chúng trả bằng ngọc.",
		hint = "Vỏ trai hồng nằm trên những lá sen gần làng. Nhảy hoặc bay từ lá này sang lá kia.", wait = "Năm con trai trên lá sen. Coi chừng lá nhỏ, giẫm lâu là nó chìm.",
		done = "Đủ cả năm! Chúng nó nhả ngọc xong lặn cái vèo. Phần của bạn đây."},
	"nuoc_ferry": {by = "tilly", kind = "deliver", to = "coral", gemi = 50, title = "Chở củi tới bè của Coral",
		ask = "Coral ở một mình ngoài bè thợ lặn, lặn lên lúc nào cũng lạnh run. Cô ấy bảo không cần gì. Tức là cần củi. Bạn chở giúp tôi chuyến này nhé?",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Bay qua mặt nước, hoặc nhảy theo lá sen.", wait = "Bè thợ lặn, đi theo mũi chỉ. Đừng để củi ướt.",
		done = "Tôi bảo Tilly là không cần gì mà. …Để đó đi. Để gần lửa ấy. Cảm ơn nhé."},
	"nuoc_shark": {by = "tilly", kind = "photo", what = "shark", gemi = 75, title = "Chụp ảnh một con cá mập",
		ask = "Tôi vẽ biển báo cá mập, mà vẽ xong ai cũng bảo là cái thìa. Bạn chụp cho tôi một tấm thật, rõ cái vây. Đứng trên cao mà chụp, đừng đứng ở chỗ nó với tới.",
		hint = "Cá mập lượn quanh lá sen nhỏ và táp người đứng sát mép. Uống thuốc che giấu, hoặc bay lên rồi giữ R và bấm P.", wait = "Cá mập, rõ vây. Còn đủ tay chân mà về nhé.",
		done = "Đúng là không giống cái thìa. Tôi dán ngay ở bến. Hình như con thật vừa bơi qua, nhìn, rồi gật đầu."},
	"nuoc_eye": {by = "tilly", kind = "zone", planet = "nuoc", gemi = 95, gift = {health = 1}, level = 1, title = "Vượt Eye of the Storm",
		ask = "Trong Eye of the Storm còn ba ngọn đèn bão, thắp lên thì thuyền ngoài khơi biết đường tránh. Tôi chèo ra đó hai lần, gió thổi về đúng bến hai lần. Bạn thử xem?",
		hint = "Eye of the Storm là khu khó: gió giật, lá sen chìm dưới chân. Mang theo bình máu.", wait = "Ba ngọn đèn trong mắt bão, rồi mở rương. Gió đẩy thì đừng cãi, đi chéo thôi.",
		done = "Wade đứng trên hải đăng hét ầm lên là thấy đủ ba ngọn! Lần đầu tôi nghe anh ấy nói to."},
	"nuoc_bottle": {by = "tilly", kind = "deliver", to = "tamar", gemi = 90, gift = {thermo = 1}, level = 1, title = "Trả lời bức thư trong chai",
		ask = "Thư trong chai là của bạn nhỏ tên Tamar, ở làng Sunbarrow trên Dunara. Bạn ấy hỏi biển có thật không. Cả bè viết thư trả lời rồi, kèm một lọ nước biển. Bạn đưa giúp nhé?",
		hint = "Tamar ở làng Sunbarrow, trên Dunara. Trưa ở đó rất nóng, mang thuốc điều nhiệt.", wait = "Làng Sunbarrow, trên Dunara. Cầm lọ nước thẳng, biển đổ mất.",
		done = "Có người trả lời! Biển có thật! Nó mặn! …Cháu nếm một tí thôi, còn lại cháu để dành."},
}


func draw(form: String, _info := {}) -> void:
	match form:
		"reed_hall": _reed_hall()
		"reed_cone": _reed_cone()
		"boat_house": _boat_house()
		"lily_stall": _lily_stall()
		"reed_tower": _reed_tower()
		"lighthouse": _lighthouse()
		"lotus_lamp": _lotus_lamp()
		"diver_raft": _diver_raft()
		"sunken_mast": _sunken_mast()
		"lotus_rack": _lotus_rack()
		"bell_buoy": _bell_buoy()
		"great_shell": _great_shell()
		"gate": _gate()
		"post": _post()
		_: super(form)
	_things(form)


## Cửa, ghế và những trò nhỏ, xem Handles.gd. Giường thì _cushion() tự khai.
func _things(form: String) -> void:
	match form:
		"reed_hall":
			_door(Vector3(0, 0.0, -2.5), 0.95, 2.24, "roll", "c9a866")
			_switch(Vector3(-1.5, 1.2, -2.1))
			for x: float in [-0.75, 1.15]:
				_seat(Vector3(x, 0.27, 0.2), Vector3(0.2 - x, 0, 0.5).normalized(), {words = "ngồi xuống đệm"})
			_use(Vector3(0.2, 0.6, 0.5), "rót chén trà sen", "drink_warm", ["Thơm mùi sen. Ông Shellby bảo phải uống chậm", "Ngụm thứ hai ngon hơn ngụm đầu"], {sip = true, reach = 1.5})
		"reed_cone":
			_door(Vector3(0, 0.0, -2.62), 1.0, 2.04, "roll", "b9a05a")
			_switch(Vector3(1.6, 1.2, -1.9))
			_rest(Vector3(-1.55, 1.02, 0.95), Vector3(0.46, 0, 0.88).normalized(), {words = "nằm võng"})
			_use(Vector3(1.3, 1.0, 0.9), "xem hải đồ", "ui_page", ["Biển nào cũng có tên. Chỗ này ghi: \"Đừng câu ở đây, cá dữ\"", "Có vết ria mép in trên giấy. Không phải của mình"], {reach = 1.6})
		"boat_house":
			_door(Vector3(0, 0.0, -2.42), 0.95, 2.19, "roll", "a8c08a")
			_switch(Vector3(1.6, 1.2, -2.0))
			_use(Vector3(0, 0.8, 1.95), "gấp một chiếc thuyền giấy", "ui_page", ["Thuyền thứ một trăm lẻ ba. Mũi hơi lệch", "Viết tên bà lên mạn thuyền rồi đặt vào giữa hàng"], {reach = 1.5})
		"reed_tower":
			_climb(Vector3(0, 0, -2.74), Vector3(0, 5.72, -1.9), Vector3(0, 0.1, -1).normalized(), Vector3(0, 5.72, -0.9))
			_use(Vector3(1.2, 6.4, -0.75), "thổi vỏ ốc", "conch", ["Tuuu... ngoài khơi có tiếng gì đáp lại", "Hết hơi. Người ta thổi cái này cả đời cơ đấy", "Mấy con cá voi chắc nghe thấy rồi"], {loud = true, db = 3.0, reach = 1.7})
		"lighthouse":
			_use(Vector3(0, 1.2, -2.0), "gõ cửa hải đăng", "knock", ["Không ai trả lời. Ngọn đèn thì vẫn quay", "Cầu thang bên trong kêu cót két. Chắc là gió"])
		"lotus_lamp":
			for i: int in [0, 3, 5, 8]:
				var out := Vector3(cos(TAU * i / 10.0), 0, sin(TAU * i / 10.0))
				_seat(out * 2.45 + Vector3(0, 0.49, 0), out, {words = "ngồi bên hoa sen"})
		"diver_raft":
			_use(Vector3(0.4, 0.7, -2.4), "hơ tay bên lửa", "fire_hit", ["Lửa trên bè, nước bốn bên. Coral canh kỹ lắm"], {sip = true, pitch = 0.8, db = -6.0})
		"lotus_rack":
			for x: float in [-0.6, 0.6]:
				_seat(Vector3(x, 0.46, -3.2), Vector3.FORWARD)
			_use(Vector3(0, 0.4, 0.8), "lật mẻ hạt sen", "door_reed", ["Lạo xạo như mưa rào", "Ăn vụng một hạt. Bùi"], {db = -3.0, sip = true})
		"bell_buoy":
			_use(Vector3(0, 1.4, 0.6), "lắc chuông phao", "bell", ["Boong. Ai lạc ngoài kia thì cứ theo tiếng này mà về", "Chuông đung đưa theo sóng, tay chỉ phụ thêm"], {loud = true, stir = 1.0, pitch = 1.12, db = 2.0, reach = 2.8})
			_seat(Vector3(-2.6, 0.44, -2.2), Vector3.FORWARD)
		"great_shell":
			_seat(Vector3(0, 0.32, 1.3), Vector3.FORWARD, {words = "ngồi vào trong vỏ ốc", play = "áp tai nghe sóng", sound = "conch", pitch = 0.55, db = -14.0, lines = ["Tiếng biển. Hay là tiếng máu mình chảy", "Có ai đó thì thầm một công thức nấu ăn. Quên mất rồi"]})


# ---------------------------------------------------------------- mảnh ghép

## Bó sậy: ống vàng có mấy vòng dây buộc.
func _bundle(lp: LowPoly, points: Array, r0: float, r1: float, tone := 0) -> void:
	lp.tube(points, r0, r1, 7, REED[tone % REED.size()])
	for i in points.size():
		if i % 2 == 0 or points.size() < 4:
			var a: Vector3 = points[i]
			var b: Vector3 = points[i + 1] if i + 1 < points.size() else a + (a - points[i - 1])
			var r := lerpf(r0, r1, float(i) / (points.size() - 1)) * 1.14
			var way := (b - a).normalized()
			soft.tube([a - way * 0.05, a + way * 0.05], r, r, 7, ROPE)


## Thuyền sậy hai mũi cong, dọc theo z.
func _boat(at: Vector3, turn: float, long: float, sail := "") -> void:
	var b := Transform3D(Basis(Vector3.UP, turn), at)
	for s: float in [-1.0, 1.0]:
		var line: Array = []
		for i in 9:
			var u := lerpf(-1.0, 1.0, i / 8.0)
			line.append(b * Vector3(s * 0.42 * (1.0 - u * u * 0.85), 0.05 + 0.75 * pow(absf(u), 2.6), u * long))
		hard.tube(line, 0.25, 0.25, 7, REED[1])
	var keel: Array = []
	for i in 9:
		var u := lerpf(-1.0, 1.0, i / 8.0)
		keel.append(b * Vector3(0, -0.16 + 0.90 * pow(absf(u), 2.6), u * long * 1.03))
	hard.tube(keel, 0.28, 0.22, 7, REED[0])
	for u: float in [-0.7, -0.35, 0.35, 0.7]:
		soft.tube([b * Vector3(-0.60 * (1.0 - u * u * 0.8), 0.18 + 0.6 * pow(absf(u), 2.6), u * long), b * Vector3(0.60 * (1.0 - u * u * 0.8), 0.18 + 0.6 * pow(absf(u), 2.6), u * long)], 0.05, 0.05, 5, ROPE)
	if sail != "":
		_beam(hard, b * Vector3(0, 0, -0.2 * long), b * Vector3(0, 3.0, -0.2 * long), 0.09, ROPE)
		_gable(soft, b * Vector3(0, 2.9, -0.2 * long), b * Vector3(0, 0.75, -0.2 * long), b * Vector3(0, 0.85, 0.55 * long), b.basis.x * 0.04, sail)
	else:
		_beam(soft, b * Vector3(0.1, 0.32, -0.5 * long), b * Vector3(0.75, 0.42, 0.5 * long), 0.06, ROPE)
		soft.blob(b * Vector3(0.10, 0.32, -0.55 * long), Vector3(0.12, 0.04, 0.24), ROPE, 0.0, 7, 3)


## Hoa sen: ba vòng cánh, `open` 0 là nụ, 1 là nở hết.
func _lotus(lp: LowPoly, at: Vector3, size: float, open: float, tones := PETAL) -> void:
	for ring in 3:
		var n := 6 + ring * 2
		var lean := lerpf(0.12, 0.35 + 0.42 * ring, open)
		for i in n:
			var a := TAU * (i + 0.5 * (ring % 2)) / n
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a))
			var foot := at + out * size * 0.16
			var belly := foot + (out * sin(lean) + Vector3.UP * cos(lean)) * size * 0.55
			var tip := foot + (out * sin(lean * 0.8) + Vector3.UP * cos(lean * 0.8)) * size * (1.0 - 0.10 * ring)
			var color := lp.vary(Color(tones[(ring + i % 2) % tones.size()]).srgb_to_linear())
			var inside := at + Vector3(0, size * 0.5, 0)
			for s: float in [-1.0, 1.0]:
				lp.tri(foot, belly + side * s * size * 0.25, tip, color, inside)
				lp.tri(foot, belly + side * s * size * 0.25, tip, color, inside * 2.0 - at + (belly - inside) * 4.0)


## Lá sen tròn khuyết một góc.
func _pad(lp: LowPoly, at: Vector3, r: float, turn: float, tone := LEAF) -> void:
	var n := 14
	for i in n - 1:
		var a := turn + TAU * (i + 0.5) / n
		var b := turn + TAU * (i + 1.5) / n
		var color := lp.vary(Color(tone).srgb_to_linear())
		var p := at + Vector3(cos(a) * r, 0.05 * r, sin(a) * r)
		var q := at + Vector3(cos(b) * r, 0.05 * r, sin(b) * r)
		lp.tri(at, p, q, color, at - Vector3(0, 1, 0))
		lp.tri(at, p, q, color * 0.7, at + Vector3(0, 1, 0))


## Rèm sậy đan chéo làm vách, từ a tới b, cao từ y0 tới y1.
func _lattice(a: Vector2, b: Vector2, y0: float, y1: float) -> void:
	var n := maxi(int(a.distance_to(b) / 0.42), 1)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_beam(soft, Vector3(p.x, y0, p.y), Vector3(p.x, y1, p.y), 0.06, REED[i % 4])
		if i < n:
			var q := a.lerp(b, float(i + 1) / n)
			var rows := maxi(int((y1 - y0) / 0.42), 1)
			for k in rows:
				var u := lerpf(y0, y1, float(k) / rows)
				var v := lerpf(y0, y1, float(k + 1) / rows)
				_beam(soft, Vector3(p.x, u if (i + k) % 2 else v, p.y), Vector3(q.x, v if (i + k) % 2 else u, q.y), 0.045, "a8843e")


func _mat(at: Vector3, wide: float, long: float, a: String, b: String) -> void:
	soft.box(at + Vector3(0, 0.02, 0), Vector3(wide, 0.04, long), a)
	soft.box(at + Vector3(0, 0.03, 0), Vector3(wide * 0.72, 0.04, long * 0.76), b)


## Đệm ngủ và gối.
func _cushion(at: Vector3, cloth: String) -> void:
	hard.box(at + Vector3(0, 0.14, 0), Vector3(1.15, 0.28, 2.0), REED[1])
	soft.blob(at + Vector3(0, 0.34, 0), Vector3(0.52, 0.13, 0.96), cloth, 0.05, 10, 4)
	soft.blob(at + Vector3(0, 0.46, 0.72), Vector3(0.36, 0.11, 0.18), "fff4e0", 0.05, 8, 4)
	_rest(at + Vector3(0, 0.45, -0.1), Vector3.BACK, {words = "nằm lên đệm"})


# ---------------------------------------------------------------- nhà ở

## Nhà vòm sậy: những bó sậy lớn uốn thành vòm nối nhau, mặt trước đan mắt cáo. Nhà của Grandpa Shellby.
func _reed_hall() -> void:
	step = "wood"
	var r := 2.75
	var cy := 1.35
	_pipe_shell(r + 0.14, cy, -2.6, 3.1, REED, false, -28.0, 208.0, 20, 5)
	_pipe_shell(r, cy, -2.6, 3.1, INNER, true, -28.0, 208.0, 20, 5)
	for z: float in [-2.75, -1.2, 0.3, 1.8, 3.2]:
		var line: Array = []
		for i in 13:
			var a := deg_to_rad(lerpf(-30.0, 210.0, i / 12.0))
			line.append(Vector3(cos(a) * (r + 0.16), cy + sin(a) * (r + 0.16) * 1.03, z))
		_bundle(hard if absf(z) > 2.5 else soft, line, 0.24, 0.24, int(z + 3.0))
	_bulkhead(r + 0.1, cy, 3.0, 0.14, 0.0, 0.0, [REED[1], REED[3]])
	_bulkhead(r + 0.1, cy, -2.7, 0.14, 0.95, 2.25, [REED[0], REED[2]])
	# Mặt trước: hai trụ sậy ngọn xoè, ô mắt cáo sáng đèn trên cửa.
	for s: float in [-1.0, 1.0]:
		_bundle(hard, [Vector3(s * 1.15, -0.1, -2.85), Vector3(s * 1.15, 2.2, -2.85), Vector3(s * 1.10, 4.9, -2.85)], 0.20, 0.13)
		for k in 5:
			soft.blade(Vector3(s * 1.10, 4.8, -2.85), Vector3(s * 1.10 + (k - 2) * 0.16, 5.5, -2.85 + 0.1 * (k % 2)), 0.05, "a8c060")
	soft.glow = 0.62
	soft.box(Vector3(0, 3.0, -2.73), Vector3(1.7, 0.95, 0.10), glow)
	for s: float in [-1.0, 1.0]:
		soft.box(Vector3(s * 1.95, 1.65, -2.73), Vector3(0.62, 0.95, 0.10), glow)
	soft.glow = 0.0
	_lattice(Vector2(-0.9, -2.82), Vector2(0.9, -2.82), 2.5, 3.5)
	for s: float in [-1.0, 1.0]:
		_lattice(Vector2(s * 1.62, -2.82), Vector2(s * 2.28, -2.82), 1.1, 2.2)
	# Bên trong: ấm trà, kệ chén, đệm ngồi, ổ ngủ.
	_mat(Vector3(0, 0, -0.6), 2.6, 2.4, "5f9a6a", "f0dfae")
	hard.cone(Vector3(0.2, 0, 0.5), 0.60, 0.66, 0.36, 10, "8a5f3c")
	soft.blob(Vector3(0.2, 0.52, 0.5), Vector3(0.20, 0.17, 0.20), TEAL, 0.0, 9, 6)
	soft.tube([Vector3(0.36, 0.50, 0.5), Vector3(0.54, 0.64, 0.5)], 0.045, 0.03, 5, TEAL)
	for i in 3:
		soft.cone(Vector3(-0.2 + 0.2 * i, 0.37, 0.18 + 0.05 * (i % 2)), 0.05, 0.07, 0.08, 7, "fff4e0")
	for i in 2:
		soft.blob(Vector3(-0.75 + 1.9 * i, 0.14, 0.2), Vector3(0.36, 0.13, 0.36), ["c0593f", "e8c050"][i], 0.04, 10, 4)
	_cushion(Vector3(-1.55, 0, 1.75), "c0593f")
	hard.box(Vector3(1.75, 0.75, 2.1), Vector3(0.8, 1.5, 1.3), REED[3])
	for k in 2:
		for i in 3:
			soft.cone(Vector3(1.38, 0.55 + 0.6 * k, 1.7 + 0.38 * i), 0.08, 0.11, 0.18, 7, [TEAL, "fff4e0", "ff9abb"][(i + k) % 3])
	_beam(soft, Vector3(0, 4.0, 0.3), Vector3(0, 3.0, 0.3), 0.03, ROPE)
	_lantern(Vector3(0, 2.75, 0.3), 0.23)
	_lantern(Vector3(1.6, 2.35, -3.1), 0.17)
	_light(Vector3(0, 2.5, 0.3), 6.0, 1.6)
	_light(Vector3(1.4, 2.1, -3.7), 6.5, 1.0)
	_boat(Vector3(-5.4, -0.55, 0.8), 0.25, 2.3)
	rooms.append(AABB(Vector3(-2.5, -0.3, -2.55), Vector3(5.0, 4.3, 5.5)))


## Nhà chóp: vách sậy tròn, mái lá nhọn cao có vòng xoắn trên đỉnh. Nhà của Captain Tilly.
func _reed_cone() -> void:
	step = "wood"
	var r := 2.75
	var gate := func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 1.0 and p.y < 2.05
	_round([Vector2(r + 0.14, -0.1), Vector2(r + 0.14, 1.1), Vector2(r + 0.14, 2.1), Vector2(r + 0.10, 2.7)], 26, REED, false, gate)
	_round([Vector2(r, -0.1), Vector2(r, 1.1), Vector2(r, 2.1), Vector2(r, 2.7), Vector2(1.7, 3.8), Vector2(0.05, 4.7)], 26, INNER, true, gate)
	_round([Vector2(r - 0.1, 2.55), Vector2(r + 1.05, 2.25), Vector2(r + 0.85, 2.62), Vector2(2.75, 3.45), Vector2(2.0, 4.5), Vector2(1.25, 5.7), Vector2(0.55, 7.0), Vector2(0.18, 7.8)], 18, ["c9a24e", "a8843e", "d8b45f", "c9a24e", "a8843e", "d8b45f", "b98f4a"], false, Callable(), 0.03)
	soft.tube([Vector3(0, 7.7, 0), Vector3(0.05, 8.3, 0), Vector3(0.35, 8.55, 0), Vector3(0.55, 8.30, 0), Vector3(0.38, 8.12, 0)], 0.16, 0.05, 6, "a8843e")
	for i in 16:
		var a := TAU * i / 16.0
		if absf(angle_difference(a, -PI * 0.5)) < 0.45:
			continue
		_bundle(soft, [Vector3(cos(a) * (r + 0.2), -0.1, sin(a) * (r + 0.2)), Vector3(cos(a) * (r + 0.2), 1.3, sin(a) * (r + 0.2)), Vector3(cos(a) * (r + 0.2), 2.6, sin(a) * (r + 0.2))], 0.13, 0.11, i)
	# Khung cửa: hai bó sậy uốn chụm.
	for s: float in [-1.0, 1.0]:
		_bundle(hard, [Vector3(s * 1.12, -0.1, -2.72), Vector3(s * 1.15, 1.5, -2.78), Vector3(s * 0.75, 2.25, -2.82), Vector3(0, 2.5, -2.85)], 0.17, 0.15)
	for a: float in [0.0, 90.0, 180.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		soft.glow = 0.62
		for side: float in [-0.12, 0.30]:
			soft.blob(n * (r + side) + Vector3(0, 1.45, 0), Vector3(0.42 if absf(n.z) > 0.5 else 0.06, 0.42, 0.42 if absf(n.x) > 0.5 else 0.06), glow, 0.0, 10, 6)
		soft.glow = 0.0
	# Bên trong: bàn hải đồ, võng, la bàn.
	_mat(Vector3(0, 0, -0.4), 2.4, 2.2, "3f7f94", "f0dfae")
	hard.box(Vector3(1.35, 0.40, 1.0), Vector3(1.4, 0.8, 0.9), REED[1])
	soft.box(Vector3(1.35, 0.83, 1.0), Vector3(1.2, 0.03, 0.75), "f3ead0")
	for i in 4:
		soft.blob(Vector3(0.95 + 0.25 * i, 0.85, 0.85 + 0.12 * (i % 3)), Vector3(0.09, 0.012, 0.07), [LEAF, TEAL][i % 2], 0.1, 6, 3)
	soft.tube([Vector3(-2.3, 1.7, -0.6), Vector3(-1.9, 0.95, 0.4), Vector3(-1.6, 0.85, 1.0), Vector3(-1.1, 1.0, 1.6), Vector3(-0.7, 1.75, 2.45)], 0.10, 0.10, 5, ROPE)
	soft.blob(Vector3(-1.6, 0.92, 0.95), Vector3(0.45, 0.16, 0.95), "e8c050", 0.05, 9, 5)
	hard.cone(Vector3(0.1, 0, 2.1), 0.28, 0.32, 0.5, 8, "8a5f3c")
	soft.blob(Vector3(0.1, 0.62, 2.1), Vector3(0.20, 0.16, 0.20), "c98a3c", 0.0, 9, 5)
	_beam(soft, Vector3(0, 4.5, 0), Vector3(0, 2.95, 0), 0.03, ROPE)
	_lantern(Vector3(0, 2.7, 0), 0.23)
	_lantern(Vector3(1.55, 1.95, -3.35), 0.17)
	_light(Vector3(0, 2.4, 0), 6.0, 1.6)
	_light(Vector3(1.4, 1.9, -3.9), 6.5, 1.0)
	_boat(Vector3(5.3, -0.55, 0.6), -0.2, 2.2, "f3ead0")
	rooms.append(AABB(Vector3(-2.6, -0.3, -2.6), Vector3(5.2, 4.6, 5.2)))


## Nhà thuyền: bốn vách sậy, mái là một chiếc thuyền lớn úp ngược. Nhà của Puddle.
func _boat_house() -> void:
	step = "wood"
	var x := 2.55
	var z := 2.6
	var h := 2.7
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * x, -0.1, -z), Vector3(s * x, -0.1, z), Vector3(s * x, h, z), Vector3(s * x, h, -z)], Vector3(-s * 0.14, 0, 0), INNER[0], REED[1])
		_slab(hard, [Vector3(s * 0.95, -0.1, -z), Vector3(s * x, -0.1, -z), Vector3(s * x, h, -z), Vector3(s * 0.95, h, -z)], Vector3(0, 0, 0.14), INNER[0], REED[0])
		for i in 5:
			_bundle(soft, [Vector3(s * (x + 0.05), -0.1, -z + 1.3 * i), Vector3(s * (x + 0.05), 1.3, -z + 1.3 * i), Vector3(s * (x + 0.05), h, -z + 1.3 * i)], 0.14, 0.12, i)
		soft.glow = 0.62
		for side: float in [0.03, -0.17]:
			soft.box(Vector3(s * (x + side), 1.5, 0.0), Vector3(0.05, 0.85, 1.0), glow)
		soft.box(Vector3(s * 1.75, 1.6, -z - 0.03), Vector3(0.75, 0.8, 0.05), glow)
		soft.glow = 0.0
		_lattice(Vector2(s * 1.35, -z - 0.09), Vector2(s * 2.15, -z - 0.09), 1.2, 2.0)
	_slab(hard, [Vector3(-x, -0.1, z), Vector3(x, -0.1, z), Vector3(x, h, z), Vector3(-x, h, z)], Vector3(0, 0, -0.14), INNER[0], REED[3])
	_slab(hard, [Vector3(-0.95, 2.2, -z), Vector3(0.95, 2.2, -z), Vector3(0.95, h, -z), Vector3(-0.95, h, -z)], Vector3(0, 0, 0.14), INNER[0], REED[0])
	hard.box(Vector3(0, h + 0.04, 0), Vector3(x * 2.0, 0.08, z * 2.0), INNER[1])
	# Mái thuyền: thân cong hai đầu vểnh, sống thuyền trên cùng.
	var rows: Array = []
	for i in 11:
		var u := lerpf(-1.0, 1.0, i / 10.0)
		var wide := 3.15 * pow(maxf(1.0 - pow(absf(u), 2.6), 0.0), 0.6) + 0.04
		var row: Array[Vector3] = []
		for k in 9:
			var a := PI * k / 8.0
			row.append(Vector3(cos(a) * wide, h - 0.05 + sin(a) * 1.75 * (0.35 + 0.65 * wide / 3.19) - 0.55 * pow(absf(u), 3.0), u * 4.5))
		rows.append(row)
	for i in 10:
		for k in 8:
			var color := hard.vary(Color(["3f8f98", "4a9ea6", "e8dcc0"][2 if k in [0, 7] else (i / 2 + k) % 2]).srgb_to_linear())
			var mid := Vector3(0, h - 0.4, (rows[i][0].z + rows[i + 1][0].z) * 0.5)
			hard.tri(rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], color, mid)
			hard.tri(rows[i][k], rows[i + 1][k + 1], rows[i + 1][k], color, mid)
			hard.tri(rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], color * 0.6, mid + Vector3(0, 9, 0))
			hard.tri(rows[i][k], rows[i + 1][k + 1], rows[i + 1][k], color * 0.6, mid + Vector3(0, 9, 0))
	var keel: Array = []
	for i in 11:
		keel.append(rows[i][4] + Vector3(0, 0.06, 0))
	soft.tube(keel, 0.13, 0.13, 6, "7a4f34")
	soft.box(Vector3(2.35, h + 0.62, -0.6), Vector3(0.6, 0.5, 0.7), "c0593f")  # miếng vá
	for s: float in [-1.0, 1.0]:
		_bundle(hard, [Vector3(s * 1.05, -0.1, -z - 0.12), Vector3(s * 1.05, 2.25, -z - 0.12)], 0.14, 0.14)
	_beam(soft, Vector3(-1.15, 2.28, -z - 0.12), Vector3(1.15, 2.28, -z - 0.12), 0.18, "7a4f34")
	# Dây treo thuyền giấy trước hiên.
	for i in 4:
		var at := Vector3(-2.2 + 0.32 * i, 2.0 - 0.10 * (i % 2), -z - 0.75)
		_beam(soft, at + Vector3(0, 0.6, 0.2), at, 0.015, ROPE)
		_gable(soft, at + Vector3(-0.12, 0, 0), at + Vector3(0.12, 0, 0), at + Vector3(0, 0.16, 0), Vector3(0, 0, 0.05), ["fff4e0", "ff9abb", "9fe0e8", "ffe07a"][i])
	# Bên trong.
	_mat(Vector3(0, 0, -0.6), 2.4, 2.2, "ff9abb", "fff4e0")
	_cushion(Vector3(-1.6, 0, 1.3), "8fbf6a")
	_cushion(Vector3(1.6, 0, 1.3), "9fe0e8")
	hard.box(Vector3(0, 0.28, 2.05), Vector3(1.0, 0.56, 0.6), REED[1])
	for i in 3:
		_gable(soft, Vector3(-0.42 + 0.30 * i, 0.57, 2.05), Vector3(-0.18 + 0.30 * i, 0.57, 2.05), Vector3(-0.30 + 0.30 * i, 0.75, 2.05), Vector3(0, 0, 0.06), ["ffe07a", "fff4e0", "ff9abb"][i])
	_beam(soft, Vector3(0, h, 0), Vector3(0, 2.35, 0), 0.03, ROPE)
	_lantern(Vector3(0, 2.15, 0), 0.20)
	_lantern(Vector3(1.6, 2.2, -z - 0.4), 0.17)
	_light(Vector3(0, 1.95, 0), 6.0, 1.5)
	_light(Vector3(1.4, 2.0, -z - 0.9), 6.5, 1.0)
	_boat(Vector3(-5.2, -0.55, -0.2), -0.15, 1.9)
	rooms.append(AABB(Vector3(-x + 0.1, -0.3, -z + 0.05), Vector3(x * 2.0 - 0.2, h + 0.2, z * 2.0 - 0.1)))


# ---------------------------------------------------------------- công trình chung

## Quầy thuốc dưới một chiếc lá sen khổng lồ.
func _lily_stall() -> void:
	step = "wood"
	sign_at = Vector3(0, 2.72, -1.92)
	hard.box(Vector3(0, 0.50, -1.0), Vector3(3.0, 1.0, 0.75), REED[1])
	hard.box(Vector3(0, 1.06, -1.0), Vector3(3.3, 0.12, 1.0), "8a5f3c")
	for i in 13:
		_beam(soft, Vector3(-1.44 + 0.24 * i, 0.02, -1.40), Vector3(-1.44 + 0.24 * i, 1.0, -1.40), 0.13, REED[i % 4])
	for i in 5:
		soft.cone(Vector3(-1.15 + i * 0.34, 1.12, -0.95), 0.10, 0.10, 0.24, 7, "ff5a5f" if i % 2 == 0 else "b48cff")
		soft.cone(Vector3(-1.15 + i * 0.34, 1.36, -0.95), 0.05, 0.04, 0.09, 6, "e8dcc0")
	for v: Vector3 in [Vector3(-1.75, 2.9, -1.5), Vector3(1.75, 2.9, -1.5), Vector3(-1.9, 3.4, 1.7), Vector3(1.9, 3.4, 1.7)]:
		_bundle(hard, [Vector3(v.x, -0.1, v.z), Vector3(v.x, 1.6, v.z), Vector3(v.x, v.y, v.z)], 0.13, 0.11)
	# Lá sen làm mái, mép cong lên, gân toả ra từ giữa.
	var n := 18
	var mid := Vector3(0, 3.05, 0.1)
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var at := func(ang: float, r: float, y: float) -> Vector3: return Vector3(cos(ang) * r, 3.05 + y + 0.13 * sin(ang) * r * 0.35, 0.1 + sin(ang) * r)
		var tone: String = [LEAF, "6fb868"][i % 2]
		var color := hard.vary(Color(tone).srgb_to_linear())
		var p: Array = [at.call(a, 2.9, 0.18), at.call(b, 2.9, 0.18), at.call(b, 3.25, 0.62), at.call(a, 3.25, 0.62)]
		for down in 2:
			var ref: Vector3 = mid + Vector3(0, 6.0 if down else -6.0, 0)
			var shade := color if down == 0 else color * 0.72
			hard.tri(mid, p[0], p[1], shade, ref)
			hard.tri(p[0], p[1], p[2], shade, ref)
			hard.tri(p[0], p[2], p[3], shade, ref)
		if i % 2 == 0:
			_beam(soft, mid + Vector3(0, 0.04, 0), p[0] + Vector3(0, 0.05, 0), 0.07, "8fd07a")
	_lotus(soft, Vector3(1.9, 3.35, -1.1), 0.75, 0.9)
	soft.box(Vector3(0, 2.72, -1.82), Vector3(2.5, 0.60, 0.10), "3d5a48")
	for x: float in [-1.0, 1.0]:
		_beam(soft, Vector3(x, 3.1, -1.82), Vector3(x, 2.95, -1.82), 0.03, ROPE)
	hard.box(Vector3(0, 0.75, 1.75), Vector3(3.2, 1.5, 0.55), REED[3])
	for k in 2:
		for i in 6:
			soft.blob(Vector3(-1.3 + 0.52 * i, 0.55 + 0.62 * k, 1.44), Vector3(0.14, 0.17, 0.14), ["ff9abb", TEAL, "e8c050", "b48cff"][(i + k) % 4], 0.03, 8, 5)
	for i in 2:
		hard.cone(Vector3(-2.55, 0, 0.1 + 0.8 * i), 0.30, 0.40, 0.48, 10, REED[i])
		for k in 5:
			soft.blob(Vector3(-2.55 + 0.17 * cos(k * 1.3), 0.52, 0.1 + 0.8 * i + 0.17 * sin(k * 1.3)), Vector3.ONE * 0.13, ["7fb85a", "ff9abb"][i], 0.05, 6, 4)
	_lantern(Vector3(1.45, 2.2, -1.75), 0.18)
	_lantern(Vector3(-1.45, 2.2, -1.75), 0.18)
	_light(Vector3(0.3, 2.1, -2.1), 8.0, 1.4)


## Tháp canh sậy: bốn bó sậy chụm lại, trên có tổ canh tròn như cái giỏ.
func _reed_tower() -> void:
	step = "wood"
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		_bundle(hard, [out * 2.0 + Vector3(0, -0.4, 0), out * 1.75 + Vector3(0, 1.6, 0), out * 1.5 + Vector3(0, 3.6, 0), out * 1.3 + Vector3(0, 5.6, 0), out * 1.2 + Vector3(0, 8.0, 0)], 0.22, 0.14, k)
		var next := Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5))
		for i in 3:
			_beam(soft, out * (1.85 - 0.22 * i) + Vector3(0, 0.5 + 1.7 * i, 0), next * (1.70 - 0.22 * i) + Vector3(0, 2.1 + 1.7 * i, 0), 0.10, ROPE)
	hard.cone(Vector3(0, 5.45, 0), 1.75, 1.95, 0.25, 14, REED[1])
	# Thành giỏ đan, chừa lối lên phía trước.
	for i in 16:
		var a := TAU * (i + 0.5) / 16.0
		if absf(angle_difference(a, -PI * 0.5)) < 0.35:
			continue
		var out := Vector3(cos(a), 0, sin(a))
		hard.box(out * 1.90 + Vector3(0, 6.1, 0), Vector3(0.62 if absf(out.z) > 0.7 else 0.32, 0.85, 0.62 if absf(out.x) > 0.7 else 0.32), REED[i % 4])
	_round([Vector2(2.35, 7.55), Vector2(1.7, 8.2), Vector2(0.9, 9.0), Vector2(0.12, 10.1)], 14, ["c9a24e", "a8843e", "d8b45f"], false, Callable(), 0.03)
	_round([Vector2(2.3, 7.5), Vector2(0.1, 8.9)], 14, ["a8843e"], true)
	# Thang trước mặt, cờ đuôi nheo, vỏ ốc để thổi báo hiệu.
	for s: float in [-0.34, 0.34]:
		_beam(hard, Vector3(s, -0.1, -2.75), Vector3(s, 5.9, -1.85), 0.11, ROPE)
	for i in 13:
		var u := (i + 1) / 14.0
		_beam(soft, Vector3(-0.34, 5.8 * u, lerpf(-2.75, -1.87, u)), Vector3(0.34, 5.8 * u, lerpf(-2.75, -1.87, u)), 0.08, REED[1])
	_beam(soft, Vector3(0, 10.0, 0), Vector3(0, 11.2, 0), 0.05, ROPE)
	_gable(soft, Vector3(0, 11.15, 0), Vector3(0, 10.65, 0), Vector3(1.2, 10.85, 0), Vector3(0, 0, 0.04), "ff8fb0")
	soft.cone(Vector3(1.45, 6.6, -0.9), 0.20, 0.02, 0.42, 7, "ffd9c0")
	_lantern(Vector3(0, 7.2, 0), 0.22)
	_lantern(Vector3(1.35, 2.2, -1.6), 0.17)
	_light(Vector3(0, 7.0, 0), 11.0, 1.3)
	_light(Vector3(1.4, 2.1, -2.2), 7.0, 1.0)


## Hải đăng đan bằng sậy, sọc hồng trắng, đèn pha quay suốt đêm.
func _lighthouse() -> void:
	step = "wood"
	hard.cone(Vector3(0, -0.4, 0), 2.45, 2.3, 0.6, 16, "8a5f3c")
	_round([Vector2(1.95, 0.0), Vector2(1.80, 1.7), Vector2(1.62, 3.4), Vector2(1.46, 5.1), Vector2(1.32, 6.8), Vector2(1.20, 8.4)], 18, ["f3e6c8", "e07a7a", "f3e6c8", "e07a7a", "f3e6c8"], false, Callable(), 0.0)
	for j in 11:
		var y := 0.75 * j + 0.4
		var r := lerpf(1.98, 1.24, y / 8.4)
		soft.tube([Vector3(0, y, 0), Vector3(0, y + 0.07, 0)], r, r, 18, "c9a24e")
	hard.cone(Vector3(0, 8.35, 0), 1.35, 1.95, 0.35, 16, "8a5f3c")
	for i in 10:
		var a := TAU * i / 10.0
		_beam(soft, Vector3(cos(a) * 1.85, 8.65, sin(a) * 1.85), Vector3(cos(a) * 1.85, 9.35, sin(a) * 1.85), 0.08, ROPE)
		_beam(soft, Vector3(cos(a) * 1.85, 9.35, sin(a) * 1.85), Vector3(cos(a + TAU / 10.0) * 1.85, 9.35, sin(a + TAU / 10.0) * 1.85), 0.08, ROPE)
	for i in 6:
		var a := TAU * i / 6.0
		_beam(hard, Vector3(cos(a) * 1.0, 8.6, sin(a) * 1.0), Vector3(cos(a) * 1.0, 10.6, sin(a) * 1.0), 0.12, "8a5f3c")
	_round([Vector2(1.55, 10.5), Vector2(1.25, 11.1), Vector2(0.7, 11.7), Vector2(0.10, 12.5)], 14, ["3f8f98", "4a9ea6"], false)
	hard.cone(Vector3(0, 10.45, 0), 1.45, 1.45, 0.12, 14, "8a5f3c")
	soft.blob(Vector3(0, 12.6, 0), Vector3.ONE * 0.20, "e8c050", 0.0, 8, 6)
	# Thấu kính quay cùng đèn pha.
	moving = LowPoly.new(5)
	pivot = Vector3(0, 9.6, 0)
	spin = Vector3.UP * 0.5
	beam = true
	moving.cone(Vector3(0, -0.95, 0), 0.40, 0.28, 0.5, 9, "c98a3c")
	moving.glow = 0.85
	moving.blob(Vector3.ZERO, Vector3(0.52, 0.55, 0.52), "fff0b8", 0.0, 10, 7)
	moving.glow = 0.0
	for s: float in [-1.0, 1.0]:
		moving.tube([Vector3(0, 0, s * 0.45), Vector3(0, 0, s * 0.62)], 0.42, 0.50, 12, "c98a3c")
	# Cửa, cửa sổ, phao cứu sinh treo trên tường.
	soft.box(Vector3(0, 1.0, -1.88), Vector3(1.05, 2.0, 0.16), "3f8f98")
	soft.blob(Vector3(0, 2.02, -1.80), Vector3(0.52, 0.42, 0.14), "3f8f98", 0.0, 10, 5)
	soft.blob(Vector3(0.32, 1.0, -1.98), Vector3.ONE * 0.05, "e8c050", 0.0, 6, 4)
	soft.glow = 0.65
	for y: float in [3.6, 6.0]:
		soft.blob(Vector3(0, y, -lerpf(1.95, 1.20, y / 8.4)), Vector3(0.26, 0.36, 0.10), glow, 0.0, 9, 6)
	soft.glow = 0.0
	var ring: Array = []
	for i in 13:
		var a := TAU * i / 12.0
		ring.append(Vector3(1.15 + cos(a) * 0.32, 1.6 + sin(a) * 0.32, -1.62))
	soft.tube(ring, 0.09, 0.09, 6, "ff8f6a")
	_lantern(Vector3(-0.85, 2.3, -1.85), 0.18)
	_light(Vector3(-0.8, 2.2, -2.5), 7.5, 1.1)
	_light(Vector3(0, 9.6, 0), 9.0, 1.2)


## Hoa sen khổng lồ giữa bè chính, nhuỵ là ngọn đèn của cả làng.
func _lotus_lamp() -> void:
	step = "wood"
	hard.cone(Vector3(0, -0.1, 0), 2.6, 2.45, 0.42, 16, "8a5f3c")
	soft.cone(Vector3(0, 0.30, 0), 2.2, 2.2, 0.04, 16, "4fb8c4")
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		_pad(soft, Vector3(cos(a) * 1.55, 0.36, sin(a) * 1.55), 0.55 + 0.08 * (i % 2), a)
	for i in 3:
		var a := TAU * i / 3.0 + 0.9
		_lotus(soft, Vector3(cos(a) * 1.6, 0.38, sin(a) * 1.6), 0.45, 0.7)
	hard.tube([Vector3(0, 0.2, 0), Vector3(0.08, 1.2, 0.04), Vector3(0, 2.2, 0)], 0.24, 0.20, 9, "5f9a58")
	hard.cone(Vector3(0, 2.0, 0), 0.25, 0.75, 0.45, 10, "7fb85a")
	_lotus(soft, Vector3(0, 2.25, 0), 2.1, 1.0)
	soft.glow = 0.82
	soft.blob(Vector3(0, 2.95, 0), Vector3(0.48, 0.55, 0.48), "ffe49a", 0.0, 10, 7)
	soft.glow = 0.5
	for i in 9:
		var a := TAU * i / 9.0
		soft.tube([Vector3(cos(a) * 0.4, 2.6, sin(a) * 0.4), Vector3(cos(a) * 0.72, 3.15, sin(a) * 0.72)], 0.035, 0.05, 5, "ffd060")
	soft.glow = 0.0
	for i in 10:
		var a := TAU * i / 10.0
		hard.blob(Vector3(cos(a) * 2.45, 0.32, sin(a) * 2.45), Vector3(0.36, 0.20, 0.34), ["d8c8a8", "c9b898"][i % 2], 0.10, 7, 4)
	_light(Vector3(0, 3.6, 0), 13.0, 2.1)


# ---------------------------------------------------------------- điểm nhỏ (mỗi điểm một bè riêng)

## Bè thợ lặn của Coral: lều sậy hở trước, chậu lửa, giỏ trai, bình dưỡng khí bằng quả bầu.
func _diver_raft() -> void:
	step = "wood"
	_pipe_shell(2.1, 0.7, 0.6, 3.9, REED, false, -20.0, 200.0, 14, 4)
	_pipe_shell(1.98, 0.7, 0.6, 3.9, INNER, true, -20.0, 200.0, 14, 4)
	_bulkhead(2.1, 0.7, 3.8, 0.12, 0.0, 0.0, [REED[1], REED[3]])
	for z: float in [0.55, 3.95]:
		var line: Array = []
		for i in 11:
			var a := deg_to_rad(lerpf(-22.0, 202.0, i / 10.0))
			line.append(Vector3(cos(a) * 2.12, 0.7 + sin(a) * 2.12, z))
		_bundle(hard, line, 0.17, 0.17)
	_cushion(Vector3(-1.05, 0, 2.5), "c9705a")
	hard.cone(Vector3(1.1, 0, 2.9), 0.42, 0.50, 0.55, 10, REED[1])
	for i in 5:
		soft.blob(Vector3(1.1 + 0.2 * cos(i * 1.3), 0.60, 2.9 + 0.2 * sin(i * 1.3)), Vector3(0.18, 0.08, 0.15), ["d9a0b8", "c98aa6"][i % 2], 0.08, 8, 4)
	hard.cone(Vector3(0.4, -0.02, -2.4), 0.45, 0.70, 0.32, 11, "a8603c")
	_fire(Vector3(0.4, 0.22, -2.4), 0.5)
	for i in 2:
		soft.blob(Vector3(-3.4, 0.36 + 0.5 * i, 0.4), Vector3(0.30, 0.34, 0.30) * (1.0 - 0.3 * i), "e0a050", 0.03, 9, 6)
	soft.tube([Vector3(-3.4, 1.05, 0.4), Vector3(-3.1, 1.4, 0.2), Vector3(-2.8, 0.9, 0.0)], 0.04, 0.04, 5, TEAL)
	# Giàn dây phơi lưới.
	for x: float in [2.6, 4.4]:
		_beam(hard, Vector3(x, -0.2, 1.4), Vector3(x, 2.1, 1.4), 0.11, ROPE)
	_beam(soft, Vector3(2.4, 2.05, 1.4), Vector3(4.6, 2.05, 1.4), 0.09, ROPE)
	for i in 7:
		_beam(soft, Vector3(2.6 + 0.3 * i, 2.0, 1.4), Vector3(2.75 + 0.25 * i, 0.5, 1.5), 0.03, "cfe0d0")
	for i in 4:
		_beam(soft, Vector3(2.6, 1.7 - 0.35 * i, 1.42), Vector3(4.4, 1.7 - 0.35 * i, 1.46), 0.03, "cfe0d0")
	_lantern(Vector3(0, 2.45, 0.45), 0.17)
	_light(Vector3(0.4, 1.1, -2.4), 8.5, 1.6, true)
	_light(Vector3(0, 1.9, 1.8), 5.5, 1.1)
	heat = 5.0
	smokes.append(Vector3(0.4, 1.0, -2.4))
	rooms.append(AABB(Vector3(-1.9, -0.3, 0.6), Vector3(3.8, 3.0, 3.3)))


## Cột buồm của con thuyền đắm nhô lên khỏi mặt nước, người ta kết bè quanh nó.
func _sunken_mast() -> void:
	step = "wood"
	hard.tube([Vector3(0.3, -1.6, 1.2), Vector3(0.1, 3.5, 0.9), Vector3(-0.3, 9.2, 0.4)], 0.32, 0.16, 9, "7a5a40")
	_beam(hard, Vector3(-3.0, 6.7, 0.3), Vector3(2.5, 7.3, 0.8), 0.20, "7a5a40")
	_beam(hard, Vector3(-1.9, 8.5, 0.3), Vector3(1.3, 8.8, 0.6), 0.15, "7a5a40")
	# Buồm rách còn vướng lại.
	_slab(soft, [Vector3(-2.7, 6.65, 0.3), Vector3(0.0, 6.95, 0.5), Vector3(-0.3, 4.1, -0.1), Vector3(-2.3, 4.9, -0.2)], Vector3(0, 0, 0.05), "e8dcc0", "d8c8a8")
	_gable(soft, Vector3(0.4, 7.0, 0.55), Vector3(2.2, 7.2, 0.75), Vector3(1.0, 5.3, 0.2), Vector3(0, 0, 0.05), "d8c8a8")
	hard.cone(Vector3(-0.15, 5.5, 0.62), 0.62, 0.72, 0.5, 9, "8a6a4a")  # chòi quan sát
	for s: Vector3 in [Vector3(-3.6, 0, -1.2), Vector3(3.6, 0, 0.8), Vector3(0.4, 0, 4.4)]:
		soft.tube([Vector3(-0.2, 7.6, 0.5), s], 0.035, 0.035, 4, ROPE)
		hard.cone(s + Vector3(0, -0.1, 0), 0.16, 0.12, 0.42, 6, "7a5a40")
	# Mũi thuyền chúi xuống, tượng đầu con cá.
	hard.tube([Vector3(2.8, -0.9, 3.6), Vector3(3.4, 0.5, 3.0), Vector3(4.2, 1.9, 2.1)], 0.45, 0.20, 8, "6a4c38")
	hard.blob(Vector3(4.4, 2.15, 1.9), Vector3(0.34, 0.34, 0.55), "e8c050", 0.05, 9, 6)
	hard.cone(Vector3(-2.6, 0, 2.2), 0.55, 0.55, 0.9, 11, "8a5f3c")
	hard.box(Vector3(-1.4, 0.35, 3.0), Vector3(1.0, 0.7, 0.7), "8a5f3c")
	_lantern(Vector3(-0.15, 6.4, 0.0), 0.22)
	_lantern(Vector3(1.0, 1.7, 0.2), 0.18)
	_beam(soft, Vector3(0.2, 2.0, 0.9), Vector3(1.0, 1.95, 0.2), 0.05, ROPE)
	_light(Vector3(0.9, 1.7, -0.4), 8.0, 1.2)
	_light(Vector3(-0.1, 6.3, -0.4), 9.0, 1.0)


## Giàn phơi hoa sen và hạt sen.
func _lotus_rack() -> void:
	step = "wood"
	for z: float in [-0.6, 2.4]:
		for s: float in [-1.0, 1.0]:
			_bundle(hard, [Vector3(s * 3.0, -0.1, z - 0.7), Vector3(s * 3.0, 1.2, z - 0.35), Vector3(s * 3.0, 2.6, z)], 0.11, 0.09)
			_bundle(hard, [Vector3(s * 3.0, -0.1, z + 0.7), Vector3(s * 3.0, 1.2, z + 0.35), Vector3(s * 3.0, 2.6, z)], 0.11, 0.09)
		_beam(hard, Vector3(-3.4, 2.55, z), Vector3(3.4, 2.55, z), 0.13, ROPE)
		for i in 11:
			var x := -2.8 + 0.56 * i
			var y := 1.75 - 0.25 * (i % 3)
			_beam(soft, Vector3(x, 2.5, z), Vector3(x, y, z), 0.02, ROPE)
			if i % 3 == 2:
				soft.cone(Vector3(x, y - 0.12, z), 0.05, 0.17, 0.16, 8, "8fbf5a")
			else:
				_lotus(soft, Vector3(x, y - 0.32, z), 0.38, 0.45)
	for i in 3:
		var at := Vector3(-1.9 + 1.9 * i, 0, 0.9)
		soft.cone(at + Vector3(0, 0.05, 0), 0.72, 0.76, 0.08, 14, REED[i])
		for k in 14:
			soft.blob(at + Vector3(0.5 * cos(k * 2.4) * sqrt(k / 14.0), 0.16, 0.5 * sin(k * 2.4) * sqrt(k / 14.0)), Vector3.ONE * 0.075, ["7fa85a", "ffd9e6", "e8d8a0"][i], 0.05, 6, 4)
	hard.box(Vector3(0, 0.40, -3.2), Vector3(2.4, 0.12, 0.6), "8a5f3c")
	for x: float in [-0.9, 0.9]:
		hard.box(Vector3(x, 0.17, -3.2), Vector3(0.14, 0.4, 0.5), ROPE)
	_lantern(Vector3(0, 2.25, 0.9), 0.20)
	_beam(soft, Vector3(0, 2.55, -0.6), Vector3(0, 2.55, 2.4), 0.05, ROPE)
	_light(Vector3(0, 2.1, 0.6), 9.0, 1.4)


## Phao chuông: sóng lay thì chuông tự kêu, để người đi lạc biết đường về.
func _bell_buoy() -> void:
	step = "wood"
	hard.cone(Vector3(0, -0.2, 0.6), 2.0, 1.6, 0.75, 14, "c0593f")
	soft.tube([Vector3(0, 0.12, 0.6), Vector3(0, 0.30, 0.6)], 1.93, 1.85, 14, "f3ead0")
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_beam(hard, Vector3(cos(a) * 1.3, 0.5, 0.6 + sin(a) * 1.3), Vector3(cos(a) * 0.35, 4.6, 0.6 + sin(a) * 0.35), 0.15, "f3ead0" if k % 2 else "c0593f")
	for y: float in [1.8, 3.2]:
		var r := lerpf(1.3, 0.35, (y - 0.5) / 4.1)
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			_beam(soft, Vector3(cos(a) * r, y, 0.6 + sin(a) * r), Vector3(cos(a + PI * 0.5) * r, y, 0.6 + sin(a + PI * 0.5) * r), 0.09, "f3ead0")
	hard.cone(Vector3(0, 4.5, 0.6), 0.55, 0.45, 0.25, 10, "8a5f3c")
	soft.glow = 0.85
	soft.blob(Vector3(0, 5.05, 0.6), Vector3(0.28, 0.34, 0.28), "ffd98a", 0.0, 9, 6)
	soft.glow = 0.0
	soft.cone(Vector3(0, 5.35, 0.6), 0.42, 0.02, 0.35, 8, "3f8f98")
	moving = LowPoly.new(5)
	pivot = Vector3(0, 3.1, 0.6)
	swing = true
	moving.tube([Vector3(0, 0, 0), Vector3(0, -0.25, 0)], 0.04, 0.04, 5, ROPE)
	moving.cone(Vector3(0, -0.95, 0), 0.52, 0.22, 0.72, 11, "d8a840")
	moving.tube([Vector3(0, -0.98, 0), Vector3(0, -0.88, 0)], 0.56, 0.54, 11, "b98a30")
	moving.blob(Vector3(0, -1.05, 0), Vector3.ONE * 0.12, "8a6a30", 0.0, 7, 5)
	hard.box(Vector3(-2.6, 0.38, -2.2), Vector3(2.0, 0.12, 0.6), "8a5f3c")
	for x: float in [-3.3, -1.9]:
		hard.box(Vector3(x, 0.16, -2.2), Vector3(0.14, 0.36, 0.5), ROPE)
	_light(Vector3(0, 5.0, 0.2), 11.0, 1.5)


## Vỏ ốc lớn dạt vào bè, chui vào trong ngồi được, nghe tiếng sóng vọng.
func _great_shell() -> void:
	step = "stone"
	# Thân ốc bụng phệ, miệng mở ra phía trước.
	var gate := func(p: Vector3) -> bool: return p.z < 0.8 and absf(p.x) < 1.30 and p.y < 2.35
	_round([Vector2(2.35, -0.2), Vector2(2.70, 0.6), Vector2(2.78, 1.3), Vector2(2.60, 2.0), Vector2(2.15, 2.7), Vector2(1.5, 3.2), Vector2(0.7, 3.5)], 24, ["e8b48c", "f3dcc0", "e8a088", "f3dcc0", "e8b48c", "f3dcc0"], false, gate, 0.02, Vector3(0, 0, 0.8))
	_round([Vector2(2.2, -0.1), Vector2(2.5, 0.6), Vector2(2.58, 1.3), Vector2(2.38, 2.0), Vector2(1.9, 2.6), Vector2(1.1, 3.0), Vector2(0.05, 3.15)], 24, ["f3b8c0", "f8ccd0"], true, gate, 0.0, Vector3(0, 0, 0.8))
	# Chóp xoắn ngả về sau, mỗi vòng nhỏ hơn một chút.
	for i in 6:
		var u := i / 5.0
		var at := Vector3(0.25 + 1.35 * u, 3.25 + 1.75 * u, 1.3 + 0.9 * u)
		hard.blob(at, Vector3(1.55, 0.62, 1.5) * lerpf(1.0, 0.24, u), ["e8a088", "f3dcc0"][i % 2], 0.03, 13, 6)
	for i in 8:
		var a := lerpf(-0.35, PI + 0.35, i / 7.0)
		soft.cone(Vector3(cos(a) * 2.35, 2.25, 0.8 + sin(a) * 2.35), 0.24, 0.0, 0.70, 6, "d98a72")
	# Mép miệng ốc loe ra, hồng đậm.
	var lip: Array = []
	for i in 13:
		var a := lerpf(-0.12, PI + 0.12, i / 12.0)
		lip.append(Vector3(cos(a) * 1.55, 0.35 + sin(a) * 2.25, -1.55 + 0.45 * maxf(sin(a), 0.0)))
	hard.tube(lip, 0.36, 0.36, 8, "e87a8a")
	soft.blob(Vector3(0, 0.16, 1.4), Vector3(1.2, 0.16, 0.8), "9fe0e8", 0.05, 11, 4)
	for i in 3:
		soft.blob(Vector3(-0.8 + 0.8 * i, 0.36, 1.9), Vector3(0.32, 0.20, 0.16), ["ff9abb", "fff4e0", "e8c050"][i], 0.05, 8, 4)
	for i in 6:
		var a := i * 2.4
		soft.blob(Vector3(cos(a) * 3.6, 0.10, -1.6 + sin(a) * 1.6), Vector3(0.20, 0.10, 0.16), ["ffd9c0", "f3dcc0", "ffb8a8"][i % 3], 0.1, 7, 4)
	_lantern(Vector3(0, 2.6, 0.7), 0.19)
	_beam(soft, Vector3(0, 3.3, 0.7), Vector3(0, 2.8, 0.7), 0.03, ROPE)
	_light(Vector3(0, 2.2, 0.6), 6.0, 1.4)
	_light(Vector3(0, 2.0, -2.4), 7.0, 1.0)
	rooms.append(AABB(Vector3(-2.2, -0.3, -1.2), Vector3(4.4, 3.4, 4.1)))


# ---------------------------------------------------------------- cổng, cột đèn

## Cổng: hai mũi thuyền sậy dựng đứng chụm đầu, bảng gỗ xanh, hai bông sen.
func _gate() -> void:
	sign_at = Vector3(0, 3.55, -0.18)
	for s: float in [-1.0, 1.0]:
		_bundle(hard, [Vector3(s * 2.0, -1.6, 0), Vector3(s * 2.25, 0.6, 0), Vector3(s * 2.25, 2.4, 0), Vector3(s * 1.8, 4.2, 0), Vector3(s * 0.9, 5.4, 0), Vector3(s * 0.55, 6.3, 0)], 0.32, 0.12)
		_bundle(soft, [Vector3(s * 2.5, -1.6, 0.25), Vector3(s * 2.7, 0.8, 0.22), Vector3(s * 2.5, 3.0, 0.15), Vector3(s * 1.7, 4.7, 0.05)], 0.22, 0.10, 2)
		_lantern(Vector3(s * 1.55, 2.45, -0.05), 0.20)
		_beam(soft, Vector3(s * 1.55, 3.2, 0), Vector3(s * 1.55, 2.65, 0), 0.025, ROPE)
		_lotus(soft, Vector3(s * 1.95, 3.75, -0.15), 0.55, 0.9)
	soft.box(Vector3(0, 3.55, 0), Vector3(3.3, 0.76, 0.16), "3d5a48")
	for y: float in [3.13, 3.97]:
		_beam(soft, Vector3(-1.95, y, 0), Vector3(1.95, y, 0), 0.12, REED[0])
	_light(Vector3(-1.6, 2.3, -0.6), 7.5, 1.0)
	_light(Vector3(1.6, 2.3, -0.6), 7.5, 1.0)


func _post() -> void:
	_bundle(hard, [Vector3(0, -0.6, 0), Vector3(0, 1.0, 0), Vector3(0, 2.2, 0)], 0.12, 0.10)
	soft.tube([Vector3(0, 2.15, 0), Vector3(0, 2.6, -0.12), Vector3(0, 2.7, -0.42), Vector3(0, 2.48, -0.64)], 0.05, 0.035, 5, "5f9a58")
	_lotus(soft, Vector3(0, 2.02, -0.64), 0.42, 0.55)
	soft.glow = 0.78
	soft.blob(Vector3(0, 2.14, -0.64), Vector3(0.12, 0.14, 0.12), glow, 0.0, 7, 5)
	soft.glow = 0.0
