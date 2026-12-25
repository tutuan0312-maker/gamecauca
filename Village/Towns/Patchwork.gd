class_name Patchwork
extends VillageForms
## Trạm robot ở The Driftwreck: nhà ghép từ vỏ tàu cũ, cửa sổ tròn sáng vàng, dây đèn nhấp nháy, ăng-ten lớn quay chậm.
## Trọng lực ở đây chỉ bằng một phần ba nên trần nhà cao hơn các làng khác.

const HULL := ["8f8a92", "a39a94", "7a7682", "b0765a", "8a8f9c"]   ## những mảnh vỏ tàu vá vào nhau
const LINING := ["d9cbb4", "cfc0a8"]
const PIPE := "5a5865"
const RUST := "b0653f"
const TEAL := "3f9a9e"

const PLACE := {name = "Patchwork Station", hello = "Dây đèn chớp tắt, cái ăng-ten to quay rất chậm. Có ai đó vừa vẫy một cánh tay sắt.",
	lamp = "ffc96a", sign = "4a4a5c", tone = "57515c", trees = "antenna", many = 5,
	note = "Đậy vung lại. Vung méo thì lấy miếng vỏ tàu úp lên, còn kín hơn vung thật.",
	works = [
		{form = "barrel", at = Vector2(-14.5, -10), r = 5.2, own = "dot"},
		{form = "rocket", at = Vector2(14.5, -10.5), r = 4.8, own = "rivet"},
		{form = "stack", at = Vector2(-19, 7), r = 4.8, own = "beep"},
		{form = "repair_bay", at = Vector2(18.5, 7), r = 5.2},
		{form = "parts_shop", at = Vector2(7, 19), r = 4.8, counter = true},
		{form = "dish", at = Vector2(-7, 20), r = 3.6},
		{form = "core", at = Vector2(0, 0), r = 2.6},
	],
	lamps = [Vector2(-7.5, -7), Vector2(7.5, -7), Vector2(-9.5, 5), Vector2(10, 4), Vector2(-0.5, 12), Vector2(-3.4, -20), Vector2(3.4, -20)],
	spots = [{form = "relay", near = 235.0, name = "Trạm chuyển tiếp"}, {form = "escape_pod", name = "Xuồng cứu sinh cũ"}, {form = "greenhouse", name = "Nhà kính cuối cùng"},
		{form = "scrap_heap", name = "Đống sắt vụn"}, {form = "waiting", name = "Bến chờ xuồng"}],
	stall = {goods = ["health", "thermo"], name = "QUẦY CỦA GASKET", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"rivet": {home = "tau", name = "Rivet", guest = "Giường sạc đấy. Mèo thì... chắc cũng sạc được", form = "robot", size = 1.06, job = true, wool = "d98a4a", wear = {hat = "goggles", tone = "3f9a9e", scarf = "c0453a"},
		day = [Vector2(9.5, -7), Vector2(12.5, 4), Vector2(5, -5)], night = Vector2(9, -8.5),
		says = [["Trạm trưởng Rivet. Tôi sửa mọi thứ, trừ những thứ tôi vừa sửa xong.", "Nhảy vừa phải thôi nhé. Ở đây nhảy mạnh quá là phải chờ rất lâu mới được xuống."],
			["Mấy anh bay bay mắt đỏ ngoài kia là họ hàng xa. Tắt máy lâu quá, quên mất phần lịch sự.", "Trạm này ghép từ sáu trăm mảnh vỏ tàu. Tôi đếm thừa ra hai mảnh, nên có hai chỗ dột."],
			["Lúc bà cụ tai nhọn tới, cả trạm đang tắt điện, tưởng đâu không còn ai. Bà ấy đi rồi tôi mới sáng đèn. Chắc bà ấy dựa nhầm vào cầu dao."],
			["Tôi có làm cho bạn một cái ghế. Ba chân. Chân thứ tư đang chờ linh kiện, mà bạn ngồi khéo là được."]]},
	"dot": {home = "tau", name = "Auntie Dot", guest = "Ngủ dậy là có súp nóng ngay", form = "robot", size = 1.0, job = true, wool = "e4d6bc", wear = {shawl = "8a5a8f", glasses = "d8c070"},
		day = [Vector2(-9.5, -6.5), Vector2(-4.5, -8), Vector2(-9.5, 0.5)], night = Vector2(-9, -8.6),
		says = [["Vào nhà cho ấm. Ngoài đó lạnh tới mức dầu trong khớp cũng đông.", "Trước đây tôi nấu cho bảy trăm người ăn. Giờ tôi vẫn quen tay, nên thừa sáu trăm chín mươi tư suất."],
			["Bọn trẻ trên tàu đặt tên cho từng con cá trong bể. Tôi còn giữ danh sách. Con nào cũng tên là Mập.", "Lúc xuồng rời đi, họ thả cá xuống bảy hành tinh quanh đây rồi nhờ chúng tôi trông hộ."],
			["Bà cụ có vào bếp tôi một lần, lúc tôi còn tắt. Trên bàn có mảnh giấy, với một nồi cá đã rửa sạch. Tôi nấu một nghìn món mà chưa ai rửa nồi cho tôi cả."],
			["Mảnh giấy đó tôi để ở ngăn trên cùng, cạnh danh sách cá. Cháu đọc đi. Tôi thuộc rồi."]]},
	"beep": {home = "tau", name = "Beep", guest = "Bíp! Chế độ ngủ: bật", form = "robot", size = 0.72, wool = "7fc4c8", wear = {hat = "bow", tone = "ff9a4a"},
		day = [Vector2(-3.5, 4.5), Vector2(4, 5), Vector2(-13, 3), Vector2(3.5, -12), Vector2(-3, 13)], night = Vector2(-13.5, 4.5),
		says = [["Bíp! Nghĩa là xin chào. Bíp bíp nghĩa là cháu đang bận.", "Cháu được bốn tuổi. Bác Rivet bảo pin của cháu mới hai tuổi, nên tính trung bình là ba."],
			["Cháu nhảy tới được nóc nhà đấy. Xuống thì hơi lâu, cháu ngắm cảnh luôn.", "Chuỗi đèn là cháu mắc. Có hai bóng nháy sai nhịp, cháu để thế cho vui."],
			["Con cá to biết phát sáng có chạy bằng pin không chú? Nếu có thì chắc là pin xịn lắm."],
			["Cháu ghi tiếng chú cười vào bộ nhớ rồi. Hôm nào chú đi vắng cháu bật lên nghe."]]},
	"gasket": {home = "tau", name = "Gasket", form = "robot", size = 1.03, keeper = true, wool = "9a8f7c", wear = {hat = "pot", tone = "8f98a8", apron = "c0653f"},
		says = [["Thuốc cho người, dầu cho máy. Đừng lấy nhầm. Lần trước có người lấy nhầm, giờ ông ấy chạy êm lắm."]]},
	"crank": {home = "tau", name = "Crank", form = "robot", size = 1.04, wool = "7f9a72", wear = {hat = "beanie", tone = "c0453a", apron = "6a5a4c"},
		day = [Vector2(-3.8, 15.5), Vector2(-11.5, 15), Vector2(1, 9.5)], night = Vector2(-3.8, 16),
		says = [["Tôi quay ăng-ten. Nó tự quay được, nhưng tôi thích đứng cạnh cho nó đỡ buồn.", "Nghe thấy tiếng rè không? Đó là tiếng các vì sao đang ăn sáng."],
			["Có bốn đoạn băng thất lạc đâu đó trên tàu. Tôi mở đi mở lại đoạn đầu, tới chỗ người ta cười thì tôi cười theo."],
			["Đêm nọ ăng-ten bắt được một tín hiệu rất trầm, chậm như ai đang thở. Nó đi qua bảy hành tinh rồi tắt ở chỗ thứ tám."],
			["Tôi đã gửi lại một câu: ở đây vẫn có người nghe. Chưa thấy trả lời. Không sao, tôi có pin dự phòng."]]},
	"echo": {home = "tau", name = "Echo", form = "robot", size = 1.02, spot = 0, wool = "6f86a8", wear = {hat = "earmuffs", tone = "d8a04a", scarf = "e4d6bc"},
		day = [Vector2(2.6, -2.8), Vector2(-2.6, -3.0)], night = Vector2(2.2, -1.6),
		says = [["Chào. Chào. Tôi có thói quen nhắc lại. Nhắc lại.", "Trạm này chuyển lời từ ăng-ten lớn ra xa. Bữa giờ chưa có ai để chuyển lời tới."],
			["Lửa này tôi đốt trong thùng dầu. Tôi không lạnh, nhưng khách thì hay lạnh."],
			["Tôi đọc tên các ngôi làng mỗi tối cho khỏi quên. Woolwick, Huddlestead, Sunbarrow… Bảy cái. Đọc hết là vừa một vòng ăng-ten."],
			["Bảy làng giữ bảy dòng chữ của cùng một người. Tôi nghe lỏm trên sóng đấy. Bạn đi gom cho đủ đi. Cho đủ đi."]]},
}

const JOBS := {
	"tau_split": {by = "rivet", kind = "fish", fish = "te_bao", n = 2, gemi = 50, title = "Câu Splitling cho Rivet",
		ask = "Tôi có hai cái đèn hỏng mà chỉ còn một bóng. Nghe nói con Splitling cắt đôi ra vẫn sáng cả hai. Đùa đấy, tôi không cắt đâu. Câu cho tôi hai con để thắp đỡ nhé?",
		hint = "Splitling có ở mọi khoang nước đen.", wait = "Splitling, trong suốt, tròn như bong bóng. Hai con.",
		done = "Sáng cả hai! Mai tôi tìm bóng thật rồi thả chúng về."},
	"tau_parts": {by = "rivet", kind = "gather", what = "part", n = 5, gemi = 55, title = "Nhặt linh kiện rơi",
		ask = "Đợt bão từ vừa rồi rung cho trạm rơi mất năm linh kiện, lăn đi khắp nơi. Tôi chưa biết là của máy nào. Cứ nhặt về, máy nào im thì là của máy đó.",
		hint = "Linh kiện có đèn nháy, tới gần là nhặt được. Ngoài trạm có robot gác, nấp sau vách tàu.", wait = "Năm linh kiện. Nghe tiếng bíp nhỏ là gần rồi.",
		done = "Đủ năm. À, của cái máy pha trà. Thảo nào mấy hôm nay ai cũng cáu."},
	"tau_guard": {by = "rivet", kind = "photo", what = "guard", gemi = 85, title = "Chụp ảnh một robot gác",
		ask = "Tôi muốn sửa mấy anh mắt đỏ cho hiền lại, mà phải xem số hiệu ở bụng trước đã. Tôi tới gần thì họ bắn. Bạn chụp hộ tôi một tấm nhé?",
		hint = "Robot gác bắn tia từ xa. Uống thuốc che giấu, hoặc giữ R soi ống nhòm rồi bấm P.", wait = "Robot gác, chụp cho rõ. Thấy mắt nó phồng lên thì chạy.",
		done = "Rõ quá! Số hiệu có đây… tài liệu hướng dẫn thì cháy rồi. Thôi, treo tạm lên tường."},
	"tau_heart": {by = "rivet", kind = "zone", planet = "tau", gemi = 100, gift = {health = 1}, level = 1, title = "Vượt Engine Heart",
		ask = "Trong Engine Heart còn ba ngọn đèn chưa ai bật từ ngày tàu hỏng. Đêm nào tôi cũng nhìn về phía đó. Tôi nặng quá không nhảy được, còn bạn thì nhẹ. Đi giúp tôi nhé?",
		hint = "Engine Heart là khu khó: phải canh nhịp mà nhảy. Mang theo bình máu.", wait = "Ba ngọn đèn trong Engine Heart, rồi mở rương.",
		done = "Tôi thấy rồi! Cả ba! Nó sáng như ngày đầu chạy thử. Hôm đó tôi còn mới tinh."},
	"tau_battery": {by = "dot", kind = "deliver", to = "echo", gemi = 60, title = "Mang pin tới Echo",
		ask = "Echo ở trạm chuyển tiếp, pin sắp cạn nên nói câu nào cũng nhắc lại hai lần cho chắc. Cháu mang cục pin này cho nó nhé?",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Ngoài trạm có robot gác.", wait = "Trạm chuyển tiếp, đi theo mũi chỉ. Cầm pin đúng chiều nhé.",
		done = "Pin mới! Pin mới! …Hoá ra không phải tại pin. Cảm ơn. Cảm ơn."},
	"tau_wire": {by = "dot", kind = "fish", fish = "ca_day", n = 2, gemi = 55, title = "Câu Livewire cho Auntie Dot",
		ask = "Bếp tôi thiếu dây điện. Con Livewire vừa dài vừa có điện, quấn hai vòng là đun được nước. Cháu câu cho tôi hai con đi, nhớ đừng cầm cả hai đầu.",
		hint = "Livewire có ở mọi khoang nước đen.", wait = "Livewire, dài như sợi dây. Đừng cầm hai đầu cùng lúc.",
		done = "Nước sôi rồi! Nào, uống trà. Uống xong ta đem hai đứa về nước."},
	"tau_null": {by = "dot", kind = "fish", fish = "phoi", n = 1, gemi = 100, level = 1, title = "Câu một con Nullborn",
		ask = "Trong danh sách cá của bọn trẻ có một dòng để trống tên. Tôi nghĩ là con Nullborn. Cháu câu lên một con cho tôi nhìn, để tôi điền nốt.",
		hint = "Nullborn chỉ có ở hồ riêng, xem chấm hồ câu trên bản đồ.", wait = "Nullborn ấy, con cá chưa quyết định mình là gì.",
		done = "Chào con. Tôi điền tên rồi: Mập. Giờ thì đủ danh sách."},
	"tau_bulb": {by = "dot", kind = "deliver", to = "corva", gemi = 95, gift = {cloak = 1}, level = 1, title = "Mang bóng đèn tới Granny Corva",
		ask = "Ăng-ten bắt được tiếng một bà cụ ở Mudgrave, cứ gõ chuông rồi hỏi có ai nghe không. Tôi nghe mà. Cháu mang cho bà ấy cái bóng đèn này, bảo là có người nghe.",
		hint = "Granny Corva ở làng Lanternstilt, trên Mudgrave. Ngoài làng có cá sấu.", wait = "Làng Lanternstilt, trên Mudgrave. Bà cụ quạ đeo kính.",
		done = "Có người nghe à? Xa thế mà nghe được. Tối nay ta gõ hai tiếng, một tiếng cho ngoài đó."},
	"tau_tea": {by = "dot", kind = "deliver", to = "shellby", gemi = 105, gift = {health = 1}, level = 2, title = "Mang ấm trà tới Grandpa Shellby",
		ask = "Ở Lilymere có ông cụ rùa uống trà rất chậm, chậm tới mức trà nguội từ hôm qua. Tôi gò cho ông ấy cái ấm giữ nóng một tuần. Cháu bay ngang thì đưa giúp.",
		hint = "Grandpa Shellby ở làng bè Reedhaven, trên Lilymere. Gọi tàu xuống được ngay bến của làng.", wait = "Làng Reedhaven, trên Lilymere. Đi nhanh nhé, ông ấy thì không vội.",
		done = "Ấm giữ nóng một tuần à? Vừa đủ cho ta uống một chén. Cảm ơn cháu, ngồi xuống đây."},
}


func draw(form: String, _info := {}) -> void:
	match form:
		"barrel": _barrel_home()
		"rocket": _rocket_home()
		"stack": _stack_home()
		"repair_bay": _repair_bay()
		"parts_shop": _parts_shop()
		"dish": _dish()
		"core": _core()
		"relay": _relay()
		"escape_pod": _escape_pod()
		"greenhouse": _greenhouse()
		"scrap_heap": _scrap_heap()
		"waiting": _waiting()
		"gate": _gate()
		"post": _post()
		"fence": _rail()
		"stone": hard.cone(Vector3(0, -0.10, 0), 0.60, 0.55, 0.14, 8, "7d7884", 0.0)
		_: super(form)
	_things(form)


## Cửa, giường, ghế và những trò nhỏ, xem Handles.gd.
func _things(form: String) -> void:
	match form:
		"barrel":
			_door(Vector3(0, 0.0, -2.86), 0.95, 2.44, "slide", "8a9aa8")
			_switch(Vector3(-1.5, 1.2, -2.5))
			for i in 3:
				_seat(Vector3(2.15, 0.48, 0.2 + i * 0.9), Vector3.LEFT)
			_use(Vector3(-1.9, 1.2, 1.8), "nếm thử nồi súp", "drink_warm", ["Nồi này là súp bí. Nồi bên cạnh là... dầu máy. Suýt nhầm", "Thiếu chút muối. À không, vừa rồi"], {sip = true})
		"rocket":
			_door(Vector3(0, 0.02, -3.0), 1.0, 2.05, "iron", RUST, {arch = true})
			_switch(Vector3(1.6, 1.2, -1.9))
			_rest(Vector3(-1.85, 0.61, 0.6), Vector3.BACK, {words = "nằm lên giường sạc"})
			_seat(Vector3(0.1, 0.50, 2.15), Vector3.FORWARD, {words = "ngồi lên thùng đồ nghề"})
			_use(Vector3(1.7, 1.0, 1.1), "vặn thử con ốc", "ratchet", ["Vặn ra dễ hơn vặn vào", "Thừa một con. Bỏ lại chỗ cũ, coi như không biết"], {reach = 1.7})
		"stack":
			_door(Vector3(0, 0.0, -2.24), 0.95, 2.48, "slide", "e0a040")
			_switch(Vector3(1.5, 1.2, -2.0))
			for s: float in [-1.0, 1.0]:
				_rest(Vector3(s * 1.95, 0.56, 1.1), Vector3.BACK, {words = "nằm lên giường sạc"})
			_use(Vector3(0, 0.9, 1.8), "cắm thử dây bóng đèn", "shock", ["Xẹt! Lông dựng hết lên, nhưng bóng sáng rồi", "Bóng xanh, bóng hồng, bóng vàng. Thiếu mỗi bóng cá"], {db = -10.0, reach = 1.5})
			var top := Transform3D(Basis(Vector3.UP, 0.32), Vector3(0.5, 3.8, 0.3))
			_climb(Vector3(3.49, 0, 0.26), Vector3(3.49, 6.72, 0.26), top.basis.x, Vector3(2.35, 6.72, 0.62), {step = "step_metal"})
			_seat(top * Vector3(1.3, 2.9, -1.72), top.basis * Vector3.FORWARD, {words = "ngồi thả chân trên nóc"})
		"repair_bay":
			_use(Vector3(0, 1.4, -1.2), "siết con ốc trên xuồng", "ratchet", ["Chiếc xuồng rung nhẹ, như gật đầu", "Còn khoảng ba trăm con nữa là xong"], {reach = 1.9})
		"dish":
			_use(Vector3(0, 1.2, -2.2), "bấm bảng điều khiển", "ring_beep", ["Ăng-ten quay nhanh hơn. Rè rè... rồi lại im", "Tín hiệu: \"...nhớ mang cá...\". Chắc nghe nhầm"], {stir = 2.0})
		"core":
			_use(Vector3(0, 1.2, 0), "hơ tay bên lõi nhiệt", "steam", ["Tim cũ của con tàu, vẫn còn ấm", "Ấm đều cả người, không cần xoay"], {sip = true, reach = 3.0, db = -6.0, pitch = 0.7})
		"relay":
			_rest(Vector3(1.4, 0.57, 2.3), Vector3.BACK, {words = "nằm lên giường sạc"})
			_use(Vector3(-1.4, 1.1, 2.7), "vặn máy phát sóng", "ring_beep", ["Alô? ...Alô? Chỉ có tiếng mình vọng lại", "Có ai đó huýt sáo ở đầu bên kia. Rồi tắt"], {pitch = 0.8})
			_use(Vector3(0.4, 0.9, -2.4), "hơ tay trên thùng lửa", "fire_hit", ["Thùng phuy cũ, lửa mới"], {sip = true, pitch = 0.8, db = -6.0})
			_seat(Vector3(2.0, 0.48, -3.4), Vector3(-0.85, 0, 0.53))
		"escape_pod":
			for s: float in [-0.7, 0.7]:
				_seat(Vector3(s, 0.55, 1.42), Vector3.FORWARD, {words = "ngồi vào ghế lái", play = "bấm mấy cái nút", sound = "ring_beep", lines = ["Đếm ngược: ba, hai, một... một... một...", "Đèn báo: \"Hết xăng từ bốn mươi năm trước\"", "Bíp. Bể cá vẫn không có cá"]})
		"greenhouse":
			for s: float in [-1.0, 1.0]:
				_use(Vector3(s * 1.7, 0.8, 0.6), "tưới luống rau", "swim", ["Mấy cái lá vươn thẳng lên ngay", "Khu vườn cuối cùng của con tàu. Ai đi qua cũng tưới một chút"], {pitch = 1.3, db = -4.0})
		"scrap_heap":
			_seat(Vector3(0, 2.78, 0.45), Vector3.FORWARD, {words = "ngồi trên đỉnh đống sắt"})
		"waiting":
			for x: float in [-1.3, 0.1]:
				_seat(Vector3(x, 0.58, 1.42), Vector3.FORWARD, {words = "ngồi chờ xuồng"})
			_use(Vector3(-2.2, 0.9, 1.4), "ôm con gấu bông", "cat_happy", ["Gấu cũng đang chờ. Chờ lâu hơn mình nhiều", "Nó hơi bụi, nhưng ôm vẫn ấm"], {reach = 1.5})
			_use(Vector3(1.6, 1.4, -0.6), "lên dây đồng hồ", "ratchet", ["Kim nhích một cái, rồi lại đứng", "Mỗi ngày đúng giờ hai lần. Cũng được"], {reach = 1.6})


# ---------------------------------------------------------------- mảnh ghép

## Hình tròn phẳng quay mặt theo `n`.
func _plate(lp: LowPoly, at: Vector3, n: Vector3, r: float, hex: String, segs := 14) -> void:
	var x := n.cross(Vector3(0.31, 0.93, 0.17)).normalized()
	var y := n.cross(x).normalized()
	var color := Color(hex).srgb_to_linear()
	for i in segs:
		var a := TAU * i / segs
		var b := TAU * (i + 1) / segs
		lp.tri(at, at + (x * cos(a) + y * sin(a)) * r, at + (x * cos(b) + y * sin(b)) * r, color, at - n)


## Cửa sổ tròn: vành thép bắt đinh, kính sáng vàng, song chữ thập.
func _porthole(at: Vector3, n: Vector3, r: float) -> void:
	n = n.normalized()
	var x := n.cross(Vector3(0.31, 0.93, 0.17)).normalized()
	var y := n.cross(x).normalized()
	soft.tube([at - n * 0.05, at + n * 0.10], r * 1.28, r * 1.20, 14, PIPE)
	_plate(soft, at + n * 0.09, n, r * 1.21, "8d8a98")
	soft.glow = 0.72
	_plate(soft, at + n * 0.11, n, r, glow)
	soft.glow = 0.0
	for i in 8:
		var a := TAU * i / 8.0
		soft.blob(at + n * 0.11 + (x * cos(a) + y * sin(a)) * r * 1.11, Vector3.ONE * 0.035, "c9c4cc", 0.0, 5, 3)


## Thùng hàng đặc, đặt theo `at`, có gân dọc.
func _crate(at: Transform3D, size: Vector3, hex: String, rib: String) -> void:
	var h := size * 0.5
	_slab(hard, [at * Vector3(-h.x, 0, -h.z), at * Vector3(h.x, 0, -h.z), at * Vector3(h.x, 0, h.z), at * Vector3(-h.x, 0, h.z)], at.basis.y * size.y, rib, hex)
	var n := int(size.x / 0.55)
	for i in n:
		var x := lerpf(-h.x, h.x, (i + 0.5) / n)
		for s: float in [-1.0, 1.0]:
			_beam(soft, at * Vector3(x, 0.10, s * h.z), at * Vector3(x, size.y - 0.10, s * h.z), 0.12, rib)
	for x: float in [-h.x, h.x]:
		for z: float in [-h.z, h.z]:
			_beam(soft, at * Vector3(x, 0, z), at * Vector3(x, size.y, z), 0.20, PIPE)


# ---------------------------------------------------------------- nhà ở

## Nhà ống: một khúc thân tàu nằm ngang, hai đầu bịt tôn. Bếp của Auntie Dot.
func _barrel_home() -> void:
	step = "metal"
	var r := 3.25
	var cy := 1.55
	_pipe_shell(r + 0.22, cy, -3.0, 3.6, HULL, false)
	_pipe_shell(r, cy, -3.0, 3.6, LINING, true)
	_bulkhead(r + 0.22, cy, -3.15, 0.18, 0.95, 2.45, ["9a7a68", "8f8a92"])
	_bulkhead(r + 0.22, cy, 3.5, 0.18, 0.0, 0.0, ["8a8f9c", "9a9490"])
	hard.box(Vector3(0, -0.12, 0.1), Vector3(5.7, 0.24, 7.0), "6d6874")
	hard.box(Vector3(0, -0.14, -3.7), Vector3(2.4, 0.22, 1.2), "6d6874")
	# Đai thép quấn quanh ống và những mảnh vá.
	for z: float in [-2.2, 0.3, 2.8]:
		var line: Array = []
		for i in 15:
			var a := deg_to_rad(lerpf(-35.0, 215.0, i / 14.0))
			line.append(Vector3(cos(a) * (r + 0.26), cy + sin(a) * (r + 0.26), z))
		soft.tube(line, 0.10, 0.10, 5, PIPE)
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.6]:
			var n := Vector3(s * cos(0.22), sin(0.22), 0)
			_porthole(Vector3(0, cy, z) + n * (r + 0.24), n, 0.48)
			_porthole(Vector3(0, cy, z) + n * (r - 0.05), -n, 0.48)
	_porthole(Vector3(0, 3.62, -3.18), Vector3.FORWARD, 0.52)
	_porthole(Vector3(0, 2.4, 3.70), Vector3.BACK, 0.85)
	_porthole(Vector3(0, 2.4, 3.47), Vector3.FORWARD, 0.85)
	# Khung cửa bo tròn.
	for s: float in [-1.0, 1.0]:
		_beam(soft, Vector3(s * 1.02, 0, -3.22), Vector3(s * 1.02, 2.35, -3.22), 0.20, RUST)
	_beam(soft, Vector3(-1.1, 2.48, -3.22), Vector3(1.1, 2.48, -3.22), 0.22, RUST)
	# Ống khói cong và bồn nước trên nóc.
	hard.tube([Vector3(1.4, 4.2, 1.8), Vector3(1.4, 5.7, 1.8), Vector3(1.7, 6.1, 1.8), Vector3(2.2, 6.1, 1.8)], 0.20, 0.20, 8, RUST)
	smokes.append(Vector3(2.4, 6.1, 1.8))
	hard.tube([Vector3(-0.9, 5.2, 0.2), Vector3(-0.9, 5.2, 2.4)], 0.62, 0.62, 10, "c9a24a")
	_plate(soft, Vector3(-0.9, 5.2, 0.2), Vector3.FORWARD, 0.62, "b08a3a")
	_plate(soft, Vector3(-0.9, 5.2, 2.4), Vector3.BACK, 0.62, "b08a3a")
	# Bên trong: bếp nhiều nồi, bàn ăn dài, giá đĩa.
	hard.box(Vector3(-2.0, 0.45, 1.9), Vector3(1.1, 0.9, 2.6), "6f7a86")
	soft.box(Vector3(-2.0, 0.93, 1.9), Vector3(1.2, 0.08, 2.7), "c9c4cc")
	for i in 3:
		soft.cone(Vector3(-2.0, 0.97, 1.0 + i * 0.85), 0.27, 0.30, 0.34, 10, ["b0653f", "8f98a8", "3f9a9e"][i])
		soft.blob(Vector3(-2.0, 1.33, 1.0 + i * 0.85), Vector3(0.30, 0.05, 0.30), "d8d2c8", 0.0, 10, 3)
	soft.glow = 0.7
	soft.box(Vector3(-1.44, 0.45, 1.9), Vector3(0.03, 0.30, 0.8), "ff8a3a")
	soft.glow = 0.0
	hard.box(Vector3(1.15, 0.80, 1.1), Vector3(1.0, 0.10, 3.0), "a8763f")
	for z: float in [-0.1, 2.3]:
		hard.box(Vector3(1.15, 0.38, z), Vector3(0.16, 0.76, 0.16), PIPE)
	for i in 3:
		soft.cone(Vector3(1.15, 0.86, 0.2 + i * 0.9), 0.14, 0.19, 0.05, 9, "f0ead8")
		hard.cone(Vector3(2.15, 0, 0.2 + i * 0.9), 0.22, 0.22, 0.48, 8, TEAL)
	soft.box(Vector3(0, 0.02, -0.9), Vector3(2.2, 0.04, 2.0), "a8483a")
	soft.box(Vector3(0, 0.03, -0.9), Vector3(1.7, 0.04, 1.5), "e0b45a")
	_beam(soft, Vector3(0, 4.7, 0.6), Vector3(0, 3.5, 0.6), 0.03, PIPE)
	_lantern(Vector3(0, 3.2, 0.6), 0.24)
	_lantern(Vector3(1.55, 2.2, -3.45), 0.17)
	_light(Vector3(0, 2.9, 0.6), 6.5, 1.6)
	_light(Vector3(1.4, 2.1, -4.0), 6.0, 0.9)
	rooms.append(AABB(Vector3(-2.9, -0.3, -3.0), Vector3(5.8, 4.9, 6.4)))


## Nhà tên lửa: một tầng đẩy cũ dựng đứng, còn nguyên vây đuôi. Nhà của Rivet.
func _rocket_home() -> void:
	step = "metal"
	var gate := func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 1.05 and p.y < 2.1
	var skin: Array = []
	var lining: Array = []
	for j in 17:
		var y := 8.2 * j / 16.0
		var r := 3.1 if y < 3.6 else 3.1 * sqrt(maxf(1.0 - pow((y - 3.6) / 4.75, 2.0), 0.0))
		skin.append(Vector2(r + 0.24, y))
	for j in 12:
		var y := 5.4 * j / 11.0
		lining.append(Vector2(3.1 if y < 3.0 else 3.1 * sqrt(maxf(1.0 - pow((y - 3.0) / 2.45, 2.0), 0.0)), y))
	skin.push_front(Vector2(3.34, -0.8))
	lining.push_front(Vector2(3.1, -0.4))
	_round(skin, 30, ["c9c2b8", "c9c2b8", "b9b2aa", "c9c2b8", "b0653f", "b0653f", "c9c2b8"], false, gate)
	_round(lining, 30, LINING, true, gate)
	_arch_way(1.0, 0.45, -2.6, -4.0, 2, ["7a7682", "6a6672"])
	hard.cone(Vector3(0, -0.9, 0), 3.4, 3.4, 0.92, 24, "6d6874")
	hard.box(Vector3(0, -0.45, -3.8), Vector3(2.3, 0.96, 2.2), "6d6874")
	# Vây đuôi và chóp nhọn có đèn.
	for a: float in [35.0, 145.0, 215.0, 325.0]:
		var out := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		var side := out.cross(Vector3.UP) * 0.10
		_slab(hard, [out * 3.2 + Vector3(0, -0.4, 0) - side, out * 4.7 + Vector3(0, -0.4, 0) - side, out * 4.5 + Vector3(0, 1.6, 0) - side, out * 3.2 + Vector3(0, 3.6, 0) - side], side * 2.0, RUST, RUST)
	hard.cone(Vector3(0, 7.9, 0), 0.75, 0.08, 1.9, 10, RUST)
	soft.glow = 0.85
	soft.blob(Vector3(0, 9.9, 0), Vector3.ONE * 0.20, "ff7a5a", 0.0, 8, 6)
	soft.glow = 0.0
	for y: float in [3.45, 0.5]:
		soft.tube([Vector3(0, y, 0), Vector3(0, y + 0.14, 0)], 3.42, 3.42, 26, PIPE)
	for a: float in [0.0, 45.0, 135.0, 180.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_porthole(Vector3(0, 2.4, 0) + n * 3.34, n, 0.52)
		_porthole(Vector3(0, 2.4, 0) + n * 3.02, -n, 0.52)
	for a: float in [240.0, 270.0, 300.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0.35, sin(deg_to_rad(a))).normalized()
		_porthole(Vector3(n.x * 3.05, 5.1, n.z * 3.05), n, 0.42)
	# Bên trong: bàn thợ, bản vẽ, giường sạc, thùng đồ nghề.
	hard.box(Vector3(1.7, 0.45, 1.25), Vector3(1.5, 0.9, 0.9), "7a6a58")
	soft.box(Vector3(1.7, 0.92, 1.25), Vector3(1.6, 0.07, 1.0), "a8763f")
	for i in 4:
		soft.cone(Vector3(1.2 + 0.32 * i, 0.96, 1.15 + 0.12 * (i % 2)), 0.09, 0.07, 0.16 + 0.05 * (i % 3), 6, [TEAL, RUST, "c9a24a", "8f98a8"][i])
	hard.box(Vector3(-1.85, 0.25, 0.7), Vector3(1.2, 0.50, 2.1), PIPE)
	soft.box(Vector3(-1.85, 0.55, 0.7), Vector3(1.05, 0.12, 1.95), TEAL)
	soft.box(Vector3(-1.85, 1.25, 1.85), Vector3(1.0, 1.4, 0.14), "6f7a86")
	soft.glow = 0.75
	for i in 3:
		soft.box(Vector3(-2.15 + 0.3 * i, 1.55, 1.76), Vector3(0.18, 0.12, 0.04), ["7dffcf", "ffc96a", "ff7a5a"][i])
	soft.glow = 0.0
	soft.box(Vector3(0.1, 2.2, 2.93), Vector3(1.4, 0.9, 0.05), "3a5a8a")
	for i in 3:
		soft.box(Vector3(0.1, 1.95 + 0.25 * i, 2.89), Vector3(1.1 - 0.25 * i, 0.03, 0.03), "e8f0fa")
	hard.box(Vector3(0.1, 0.25, 2.2), Vector3(0.9, 0.5, 0.5), RUST)
	soft.cone(Vector3(0, 0.02, -0.4), 1.4, 1.4, 0.03, 16, "3a5a6a")
	_beam(soft, Vector3(0, 5.2, 0), Vector3(0, 3.6, 0), 0.03, PIPE)
	_lantern(Vector3(0, 3.3, 0), 0.24)
	_lantern(Vector3(1.6, 2.1, -3.95), 0.17)
	_light(Vector3(0, 2.9, 0), 6.5, 1.6)
	_light(Vector3(1.5, 2.0, -4.5), 6.0, 0.9)
	rooms.append(AABB(Vector3(-2.8, -0.3, -2.8), Vector3(5.6, 5.4, 5.6)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -3.9), Vector3(1.9, 2.4, 1.2)))


## Nhà thùng: thùng hàng chồng lên nhau, tầng trên lệch một góc. Nhà của Beep và Crank.
func _stack_home() -> void:
	step = "metal"
	var x := 2.9
	var z := 2.5
	var h := 3.6
	hard.box(Vector3(0, -0.2, 0), Vector3(x * 2.0, 0.4, z * 2.0), "6d6874")
	hard.box(Vector3(0, -0.2, -z - 0.5), Vector3(2.4, 0.34, 1.1), "6d6874")
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * x, 0, -z), Vector3(s * x, 0, z), Vector3(s * x, h, z), Vector3(s * x, h, -z)], Vector3(-s * 0.16, 0, 0), "d9cbb4", "4f8f94")
		_slab(hard, [Vector3(s * 0.95, 0, -z), Vector3(s * x, 0, -z), Vector3(s * x, h, -z), Vector3(s * 0.95, h, -z)], Vector3(0, 0, 0.16), "d9cbb4", "4f8f94")
		for i in 8:
			_beam(soft, Vector3(s * (x + 0.02), 0.1, -z + 0.35 + 0.62 * i), Vector3(s * (x + 0.02), h - 0.1, -z + 0.35 + 0.62 * i), 0.12, "3f7a80")
		_porthole(Vector3(s * (x + 0.06), 1.9, 0.0), Vector3(s, 0, 0), 0.50)
		_porthole(Vector3(s * (x - 0.17), 1.9, 0.0), Vector3(-s, 0, 0), 0.50)
		_porthole(Vector3(s * 1.95, 1.9, -z - 0.04), Vector3.FORWARD, 0.42)
	_slab(hard, [Vector3(-x, 0, z), Vector3(x, 0, z), Vector3(x, h, z), Vector3(-x, h, z)], Vector3(0, 0, -0.16), "d9cbb4", "4f8f94")
	_slab(hard, [Vector3(-0.95, 2.5, -z), Vector3(0.95, 2.5, -z), Vector3(0.95, h, -z), Vector3(-0.95, h, -z)], Vector3(0, 0, 0.16), "d9cbb4", "4f8f94")
	hard.box(Vector3(0, h + 0.10, 0), Vector3(x * 2.0 + 0.2, 0.2, z * 2.0 + 0.2), PIPE)
	for s: float in [-1.0, 1.0]:
		_beam(soft, Vector3(s * 1.0, 0, -z - 0.06), Vector3(s * 1.0, 2.5, -z - 0.06), 0.18, "e0a040")
	_beam(soft, Vector3(-1.1, 2.55, -z - 0.06), Vector3(1.1, 2.55, -z - 0.06), 0.20, "e0a040")
	# Tầng trên: thùng cam lệch góc, có ban công và cửa sổ nhìn xuống sân.
	var top := Transform3D(Basis(Vector3.UP, 0.32), Vector3(0.5, h + 0.2, 0.3))
	_crate(top, Vector3(5.0, 2.9, 3.8), "c9793f", "a85f30")
	_porthole(top * Vector3(-1.2, 1.5, -1.96), top.basis * Vector3.FORWARD, 0.52)
	_porthole(top * Vector3(1.0, 1.5, -1.96), top.basis * Vector3.FORWARD, 0.52)
	_porthole(top * Vector3(-2.56, 1.5, 0.2), top.basis * Vector3.LEFT, 0.46)
	_porthole(top * Vector3(2.56, 1.5, 0.2), top.basis * Vector3.RIGHT, 0.46)
	var third := Transform3D(Basis(Vector3.UP, -0.25), Vector3(-0.3, h + 3.1, 0.6))
	_crate(third, Vector3(2.6, 1.9, 2.4), "b9b2aa", "8d8a98")
	_porthole(third * Vector3(0, 1.0, -1.26), third.basis * Vector3.FORWARD, 0.42)
	soft.tube([Vector3(-0.9, h + 4.9, 0.6), Vector3(-0.9, h + 6.8, 0.6)], 0.05, 0.03, 5, PIPE)
	for i in 3:
		_beam(soft, Vector3(-1.35 + 0.12 * i, h + 5.6 + 0.4 * i, 0.6), Vector3(-0.45 - 0.12 * i, h + 5.6 + 0.4 * i, 0.6), 0.05, "b0b4c0")
	# Thang sắt dựng đứng, ốp vào thùng cam, leo được lên nóc.
	var rail := top.basis.z * 0.32
	var foot := Vector3(3.49, 0, 0.26)
	for k: float in [-1.0, 1.0]:
		_beam(hard, foot + rail * k, foot + rail * k + Vector3(0, 7.5, 0), 0.08, "e0a040")
		for y: float in [4.6, 6.3]:
			_beam(soft, foot + rail * k + Vector3(0, y, 0), foot + rail * k + Vector3(0, y, 0) - top.basis.x * 0.4, 0.06, "e0a040")
	for i in 17:
		_beam(soft, foot - rail + Vector3(0, 0.35 + 0.38 * i, 0), foot + rail + Vector3(0, 0.35 + 0.38 * i, 0), 0.06, "e0a040")
	# Bên trong: hai giường sạc, đồ chơi, đống bóng đèn đang mắc dở.
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.95, 0.22, 1.2), Vector3(1.2, 0.44, 2.0), PIPE)
		soft.box(Vector3(s * 1.95, 0.50, 1.2), Vector3(1.05, 0.12, 1.85), "ff9a4a" if s < 0.0 else "7f9a72")
		soft.box(Vector3(s * 1.95, 0.62, 1.9), Vector3(0.8, 0.14, 0.4), "f0ead8")
	hard.box(Vector3(0, 0.35, 1.9), Vector3(1.2, 0.70, 0.6), "a8763f")
	soft.glow = 0.7
	for i in 7:
		soft.blob(Vector3(-0.45 + 0.15 * i, 0.78 + 0.04 * (i % 2), 1.85 + 0.08 * (i % 3)), Vector3.ONE * 0.06, ["ffc96a", "7dffcf", "ff8fb0"][i % 3], 0.0, 6, 4)
	soft.glow = 0.0
	soft.box(Vector3(0, 0.02, -0.7), Vector3(2.6, 0.04, 2.0), "3a5a6a")
	hard.box(Vector3(-2.2, 0.20, -1.2), Vector3(0.5, 0.4, 0.5), RUST)
	soft.blob(Vector3(-2.2, 0.55, -1.2), Vector3(0.20, 0.18, 0.20), TEAL, 0.0, 8, 5)
	_beam(soft, Vector3(0, h, 0), Vector3(0, 2.9, 0), 0.03, PIPE)
	_lantern(Vector3(0, 2.65, 0), 0.22)
	_lantern(Vector3(-1.45, 2.3, -z - 0.35), 0.17)
	_light(Vector3(0, 2.4, 0), 6.0, 1.5)
	_light(Vector3(-1.4, 2.2, -z - 0.9), 6.0, 0.9)
	rooms.append(AABB(Vector3(-x + 0.1, -0.3, -z + 0.05), Vector3(x * 2.0 - 0.2, h + 0.2, z * 2.0 - 0.1)))


# ---------------------------------------------------------------- công trình chung

## Trạm sửa chữa: nửa ống vỏ tàu làm mái, bên dưới là chiếc xuồng nhỏ đang sửa dở.
func _repair_bay() -> void:
	step = "metal"
	hard.box(Vector3(0, -0.16, 0.4), Vector3(8.4, 0.32, 8.0), "6d6874")
	_pipe_shell(4.2, 1.6, -2.6, 4.2, HULL, false, 0.0, 180.0, 16, 4)
	_pipe_shell(4.0, 1.6, -2.6, 4.2, LINING, true, 0.0, 180.0, 16, 4)
	for z: float in [-2.6, 4.2]:
		var line: Array = []
		for i in 17:
			var a := PI * i / 16.0
			line.append(Vector3(cos(a) * 4.1, 1.6 + sin(a) * 4.1, z))
		hard.tube(line, 0.20, 0.20, 6, RUST)
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * 4.2, -0.4, -2.6), Vector3(s * 4.2, -0.4, 4.2), Vector3(s * 4.2, 1.7, 4.2), Vector3(s * 4.2, 1.7, -2.6)], Vector3(-s * 0.2, 0, 0), "a39a94", "8a8f9c")
	# Xuồng nhỏ trên giá.
	for z: float in [-0.6, 2.0]:
		_beam(hard, Vector3(-1.1, 0, z), Vector3(-0.6, 0.95, z), 0.16, "e0a040")
		_beam(hard, Vector3(1.1, 0, z), Vector3(0.6, 0.95, z), 0.16, "e0a040")
		_beam(hard, Vector3(-0.8, 0.95, z), Vector3(0.8, 0.95, z), 0.16, "e0a040")
	hard.blob(Vector3(0, 1.75, 0.8), Vector3(0.95, 0.78, 2.3), "c9c2b8", 0.02, 12, 8)
	soft.glow = 0.4
	soft.blob(Vector3(0, 2.15, -0.35), Vector3(0.58, 0.48, 0.75), "8fd8e8", 0.0, 10, 6)
	soft.glow = 0.0
	soft.tube([Vector3(0, 1.75, 1.2), Vector3(0, 1.75, 1.6)], 0.93, 0.90, 14, RUST)
	for s: float in [-1.0, 1.0]:
		_slab(hard, [Vector3(s * 0.8, 1.6, 0.9), Vector3(s * 2.0, 1.45, 1.7), Vector3(s * 2.0, 1.45, 2.3), Vector3(s * 0.8, 1.6, 2.4)], Vector3(0, 0.12, 0), TEAL, TEAL)
	hard.tube([Vector3(0, 1.75, 2.8), Vector3(0, 1.75, 3.4)], 0.42, 0.55, 10, PIPE)
	# Cẩu treo động cơ, bàn đồ nghề, thùng dầu.
	_beam(hard, Vector3(-3.5, 4.55, 0.6), Vector3(3.5, 4.55, 0.6), 0.20, "e0a040")
	soft.tube([Vector3(-2.3, 4.5, 0.6), Vector3(-2.3, 2.6, 0.6)], 0.03, 0.03, 4, PIPE)
	soft.cone(Vector3(-2.3, 1.9, 0.6), 0.35, 0.28, 0.7, 9, "8f98a8")
	hard.box(Vector3(3.3, 0.5, 2.4), Vector3(0.9, 1.0, 2.6), "7a6a58")
	for i in 5:
		soft.cone(Vector3(3.3, 1.0, 1.4 + 0.45 * i), 0.12, 0.09, 0.18 + 0.07 * (i % 3), 7, [TEAL, RUST, "c9a24a", "8f98a8", "e4d6bc"][i])
	for i in 3:
		hard.cone(Vector3(-3.3, 0, 1.6 + 0.85 * i), 0.36, 0.36, 0.95, 10, [RUST, TEAL, "c9a24a"][i])
	for i in 4:
		soft.glow = 0.8
		soft.blob(Vector3(1.2 + 0.12 * i, 1.35 + 0.09 * (i % 2), -0.9 - 0.10 * i), Vector3.ONE * 0.05, "ffe9a0", 0.0, 5, 3)
	soft.glow = 0.0
	_lantern(Vector3(-2.6, 3.7, -2.8), 0.22)
	_lantern(Vector3(2.6, 3.7, -2.8), 0.22)
	_light(Vector3(0, 3.7, -1.2), 9.5, 1.7)


## Quầy phụ tùng và thuốc, mái là một mảnh cánh tàu.
func _parts_shop() -> void:
	step = "metal"
	sign_at = Vector3(0, 3.02, -1.93)
	hard.box(Vector3(0, 0.52, -1.0), Vector3(3.2, 1.04, 0.75), "6f7a86")
	hard.box(Vector3(0, 1.08, -1.0), Vector3(3.45, 0.10, 0.98), "c9c4cc")
	for i in 5:
		soft.box(Vector3(-1.28 + 0.64 * i, 0.55, -1.40), Vector3(0.50, 0.72, 0.05), [TEAL, "e4d6bc", RUST, "e4d6bc", TEAL][i])
	for i in 5:
		soft.cone(Vector3(-1.2 + i * 0.36, 1.14, -0.95), 0.10, 0.10, 0.24, 7, "ff5a5f" if i % 2 == 0 else "5cc8ff")
		soft.cone(Vector3(-1.2 + i * 0.36, 1.38, -0.95), 0.05, 0.04, 0.09, 6, "e8dcc0")
	for s: float in [-1.0, 1.0]:
		hard.tube([Vector3(s * 2.2, -0.2, -1.5), Vector3(s * 2.2, 3.5, -1.5)], 0.12, 0.12, 7, PIPE)
		hard.tube([Vector3(s * 2.2, -0.2, 2.4), Vector3(s * 2.2, 4.1, 2.4)], 0.12, 0.12, 7, PIPE)
		_slab(hard, [Vector3(s * 2.2, 0, 0.4), Vector3(s * 2.2, 0, 2.4), Vector3(s * 2.2, 3.2, 2.4), Vector3(s * 2.2, 3.2, 0.4)], Vector3(-s * 0.12, 0, 0), "8a8f9c", "a39a94")
	_slab(hard, [Vector3(-2.2, 0, 2.4), Vector3(2.2, 0, 2.4), Vector3(2.2, 3.8, 2.4), Vector3(-2.2, 3.8, 2.4)], Vector3(0, 0, -0.12), "8f8a92", "7a7682")
	# Cánh tàu lợp mái, sơn sọc còn sót lại.
	_slab(hard, [Vector3(-4.3, 3.38, -1.6), Vector3(3.0, 3.46, -2.1), Vector3(2.7, 4.45, 3.0), Vector3(-2.6, 4.35, 3.0)], Vector3(0, 0.18, 0), "c9c2b8", "8d8a98")
	_slab(soft, [Vector3(-3.3, 3.57, -1.60), Vector3(-2.6, 3.58, -1.66), Vector3(-1.5, 4.55, 2.95), Vector3(-2.0, 4.55, 2.95)], Vector3(0, 0.05, 0), RUST, RUST)
	soft.box(Vector3(0, 3.02, -1.82), Vector3(3.0, 0.62, 0.10), "3d3d4e")
	# Kệ linh kiện phía sau.
	for k in 3:
		hard.box(Vector3(0, 0.7 + 0.8 * k, 2.05), Vector3(3.8, 0.08, 0.55), PIPE)
		for i in 6:
			var at := Vector3(-1.6 + 0.64 * i, 0.86 + 0.8 * k, 2.05)
			if (i + k) % 3 == 0:
				soft.box(at + Vector3(0, 0.06, 0), Vector3(0.36, 0.34, 0.34), [TEAL, RUST, "c9a24a"][(i + k) / 3 % 3])
			elif (i + k) % 3 == 1:
				soft.cone(at + Vector3(0, -0.12, 0), 0.15, 0.15, 0.36, 8, "8f98a8")
			else:
				soft.blob(at + Vector3(0, 0.02, 0), Vector3.ONE * 0.15, "b0653f", 0.0, 7, 5)
	# Thùng hàng và chồng lốp ngoài quầy.
	for i in 3:
		hard.tube([Vector3(3.5, 0.02 + 0.30 * i, -0.4), Vector3(3.5, 0.28 + 0.30 * i, -0.4)], 0.52, 0.52, 12, ["3d3a46", "4a4652", "3d3a46"][i])
	_plate(soft, Vector3(3.5, 0.88, -0.4), Vector3.UP, 0.52, "4a4652")
	hard.box(Vector3(-3.4, 0.42, 0.3), Vector3(1.1, 0.84, 1.1), RUST)
	hard.box(Vector3(-3.3, 1.12, 0.35), Vector3(0.75, 0.56, 0.75), "c9a24a")
	_lantern(Vector3(1.6, 2.35, -1.7), 0.18)
	_lantern(Vector3(-1.6, 2.35, -1.7), 0.18)
	_light(Vector3(0.4, 2.2, -2.1), 8.0, 1.4)


## Ăng-ten lớn quay chậm, đứng từ xa đã thấy.
func _dish() -> void:
	step = "metal"
	hard.cone(Vector3(0, -0.8, 0), 2.6, 2.2, 1.1, 8, "6d6874")
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		_beam(hard, out * 2.0 + Vector3(0, 0.2, 0), out * 0.75 + Vector3(0, 9.0, 0), 0.22, "c9c2b8" if k % 2 else RUST)
		var next := Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5))
		for i in 4:
			var u := i / 4.0
			var v := (i + 1) / 4.0
			_beam(soft, out * lerpf(2.0, 0.75, u) + Vector3(0, 0.2 + 8.8 * u, 0), next * lerpf(2.0, 0.75, v) + Vector3(0, 0.2 + 8.8 * v, 0), 0.10, PIPE)
	hard.cone(Vector3(0, 8.9, 0), 1.15, 1.0, 0.45, 12, PIPE)
	hard.box(Vector3(0.0, 1.0, -1.9), Vector3(1.3, 1.5, 0.6), "6f7a86")
	soft.glow = 0.75
	for i in 6:
		soft.box(Vector3(-0.4 + 0.4 * (i % 3), 1.2 + 0.3 * (i / 3), -2.22), Vector3(0.20, 0.14, 0.04), ["7dffcf", "ffc96a", "ff7a5a"][(i * 2 + i / 3) % 3])
	soft.glow = 0.0
	# Chảo: bốn vòng tôn, ngửa lên trời chừng 40 độ.
	moving = LowPoly.new(5)
	moving.grad = 0.14
	pivot = Vector3(0, 9.4, 0)
	spin = Vector3.UP * 0.12
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-50.0))
	var middle := Vector3(0, 1.9, 0)
	var rows := [[0.35, 0.0], [1.5, 0.22], [2.7, 0.75], [3.8, 1.55]]
	for side in 2:
		for j in rows.size() - 1:
			for i in 20:
				var a := TAU * i / 20.0
				var b := TAU * (i + 1) / 20.0
				var q: Array[Vector3] = []
				for p: Array in [[a, j], [b, j], [b, j + 1], [a, j + 1]]:
					var r: float = rows[p[1]][0]
					q.append(middle + lean * Vector3(cos(p[0]) * r, rows[p[1]][1] - 0.10 * side, sin(p[0]) * r))
				var mid := (q[0] + q[2]) * 0.5 + lean * Vector3(0, -1.0 if side == 0 else 1.0, 0)
				var hex: String = ["d9d2c8", "c9c2b8"][(i / 2 + j) % 2] if side == 0 else ["8a8f9c", "a0705a"][int((i / 4 + j) % 3 == 0)]
				var color := moving.vary(Color(hex).srgb_to_linear())
				moving.tri(q[0], q[1], q[2], color, mid)
				moving.tri(q[0], q[2], q[3], color, mid)
	var ring: Array = []
	for i in 21:
		var a := TAU * i / 20.0
		ring.append(middle + lean * Vector3(cos(a) * 3.82, 1.52, sin(a) * 3.82))
	moving.tube(ring, 0.12, 0.12, 5, RUST)
	var focus := middle + lean * Vector3(0, 3.6, 0)
	for i in 3:
		var a := TAU * i / 3.0
		_beam(moving, middle + lean * Vector3(cos(a) * 2.7, 0.8, sin(a) * 2.7), focus, 0.10, PIPE)
	moving.blob(focus, Vector3.ONE * 0.34, PIPE, 0.0, 8, 6)
	moving.glow = 0.9
	moving.blob(focus + lean * Vector3(0, 0.36, 0), Vector3.ONE * 0.22, "ff7a5a", 0.0, 8, 6)
	moving.glow = 0.0
	for s: float in [-0.7, 0.7]:
		_beam(moving, Vector3(s, -0.1, 0), middle + lean * Vector3(s, -0.1, 0), 0.24, "c9a24a")
	moving.cone(Vector3(0, -0.1, 0), 0.95, 0.85, 0.3, 12, PIPE)
	_lantern(Vector3(0.9, 2.2, -2.1), 0.18)
	_light(Vector3(0.8, 2.1, -2.7), 7.0, 1.0)


## Lõi nhiệt giữa sân, trên đỉnh cột kéo năm dây đèn ra các cột đèn quanh sân.
func _core() -> void:
	step = "metal"
	hard.cone(Vector3(0, -0.5, 0), 2.75, 2.55, 0.62, 16, "6d6874")
	hard.cone(Vector3(0, 0.1, 0), 1.55, 1.35, 0.55, 12, PIPE)
	soft.glow = 0.8
	soft.tube([Vector3(0, 0.6, 0), Vector3(0, 2.5, 0)], 0.62, 0.62, 12, "ffa04a")
	soft.glow = 0.55
	soft.tube([Vector3(0, 0.6, 0), Vector3(0, 2.5, 0)], 0.40, 0.40, 8, "ffe0a0")
	soft.glow = 0.0
	for i in 6:
		var a := TAU * i / 6.0
		_beam(hard, Vector3(cos(a) * 0.95, 0.5, sin(a) * 0.95), Vector3(cos(a) * 0.95, 2.6, sin(a) * 0.95), 0.16, RUST if i % 2 else "c9c2b8")
	for y: float in [1.1, 1.9]:
		soft.tube([Vector3(0, y, 0), Vector3(0, y + 0.10, 0)], 1.06, 1.06, 14, PIPE)
	hard.cone(Vector3(0, 2.5, 0), 1.35, 1.10, 0.45, 12, PIPE)
	hard.tube([Vector3(0, 2.9, 0), Vector3(0, 7.6, 0)], 0.24, 0.14, 8, "c9c2b8")
	hard.cone(Vector3(0, 7.4, 0), 0.40, 0.30, 0.35, 8, RUST)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		hard.tube([out * 1.2 + Vector3(0, 0.3, 0), out * 1.8 + Vector3(0, 0.55, 0), out * 2.2 + Vector3(0, 0.35, 0), out * 2.3 + Vector3(0, -0.2, 0)], 0.15, 0.15, 7, [TEAL, "c9a24a"][i % 2])
	# Dây đèn: bóng chẵn và bóng lẻ thay nhau sáng.
	blink = [LowPoly.new(6), LowPoly.new(7)]
	for lp in blink:
		lp.glow = 0.9
	var n := 0
	for v: Vector2 in PLACE.lamps.slice(0, 5):
		var from := Vector3(0, 7.45, 0)
		var to := Vector3(v.x, 2.65, v.y)
		var line: Array = []
		for i in 13:
			var u := i / 12.0
			line.append(from.lerp(to, u) + Vector3(0, -1.5 * sin(u * PI), 0))
		soft.tube(line, 0.022, 0.022, 4, "3d3a46")
		for i in 11:
			var at: Vector3 = line[i + 1] + Vector3(0, -0.13, 0)
			soft.cone(at + Vector3(0, 0.05, 0), 0.05, 0.05, 0.08, 5, PIPE)
			soft.glow = 0.12
			soft.blob(at, Vector3.ONE * 0.075, "a08a68", 0.0, 6, 4)
			soft.glow = 0.0
			blink[n % 2].blob(at, Vector3.ONE * 0.10, ["ffc96a", "ff8f6a", "7dffcf", "ffc96a", "ff9fc0"][n % 5], 0.0, 7, 5)
			n += 1
	_light(Vector3(0, 2.0, 0), 13.0, 2.2, true)
	heat = 7.0


# ---------------------------------------------------------------- điểm nhỏ

func _barrel_fire(at: Vector3) -> void:
	hard.cone(at, 0.42, 0.42, 0.85, 10, RUST)
	for i in 5:
		var a := TAU * i / 5.0
		soft.glow = 0.6
		soft.box(at + Vector3(cos(a) * 0.41, 0.35, sin(a) * 0.41), Vector3(0.12, 0.16, 0.12), "ff8a3a")
		soft.glow = 0.0
	_fire(at + Vector3(0, 0.72, 0), 0.42)


## Trạm chuyển tiếp: lều tôn, cột phát sóng, thùng lửa. Nhà của Echo.
func _relay() -> void:
	step = "metal"
	_pipe_shell(2.5, 0.6, 0.4, 3.8, HULL, false, -15.0, 195.0, 14, 3)
	_pipe_shell(2.32, 0.6, 0.4, 3.8, LINING, true, -15.0, 195.0, 14, 3)
	_bulkhead(2.5, 0.6, 3.7, 0.12, 0.0, 0.0, ["8a8f9c", "a39a94"])
	hard.box(Vector3(0, -0.10, 2.0), Vector3(4.8, 0.2, 3.6), "6d6874")
	_porthole(Vector3(0, 1.7, 3.66), Vector3.FORWARD, 0.5)
	_porthole(Vector3(0, 1.7, 3.86), Vector3.BACK, 0.5)
	hard.box(Vector3(-1.4, 0.55, 3.1), Vector3(1.2, 1.1, 0.7), "6f7a86")
	soft.glow = 0.75
	for i in 4:
		soft.box(Vector3(-1.75 + 0.24 * i, 0.85, 2.73), Vector3(0.14, 0.12, 0.03), ["7dffcf", "ffc96a", "7dffcf", "ff7a5a"][i])
	soft.glow = 0.0
	hard.box(Vector3(1.4, 0.22, 2.4), Vector3(1.1, 0.44, 1.9), PIPE)
	soft.box(Vector3(1.4, 0.50, 2.4), Vector3(0.95, 0.12, 1.75), "6f86a8")
	# Cột phát sóng.
	for k in 3:
		var a := TAU * k / 3.0
		var out := Vector3(cos(a), 0, sin(a))
		var next := Vector3(cos(a + TAU / 3.0), 0, sin(a + TAU / 3.0))
		var foot := Vector3(-3.6, -0.3, -0.6)
		_beam(hard, foot + out * 0.8, foot + out * 0.15 + Vector3(0, 9.0, 0), 0.13, RUST if k == 0 else "c9c2b8")
		for i in 5:
			_beam(soft, foot + out * lerpf(0.8, 0.15, i / 5.0) + Vector3(0, 9.0 * i / 5.0, 0), foot + next * lerpf(0.8, 0.15, (i + 1) / 5.0) + Vector3(0, 9.0 * (i + 1) / 5.0, 0), 0.07, PIPE)
	blink = [LowPoly.new(6), LowPoly.new(7)]
	blink[0].glow = 0.95
	blink[1].glow = 0.95
	blink[0].blob(Vector3(-3.6, 8.9, -0.6), Vector3.ONE * 0.24, "ff5a4a", 0.0, 8, 6)
	blink[1].blob(Vector3(-3.6, 5.2, -0.6), Vector3.ONE * 0.16, "ffc96a", 0.0, 8, 6)
	soft.tube([Vector3(-3.6, 8.4, -0.6), Vector3(-1.8, 4.4, 0.6), Vector3(-1.2, 3.0, 1.0)], 0.03, 0.03, 4, "3d3a46")
	_barrel_fire(Vector3(0.4, -0.05, -2.4))
	hard.box(Vector3(2.0, 0.24, -3.4), Vector3(0.9, 0.48, 0.5), "c9a24a")
	_lantern(Vector3(0.9, 2.45, 0.3), 0.17)
	_light(Vector3(0.4, 1.7, -2.4), 8.5, 1.7, true)
	_light(Vector3(0, 2.0, 1.8), 5.5, 1.1)
	heat = 5.5
	smokes.append(Vector3(0.4, 1.6, -2.4))
	rooms.append(AABB(Vector3(-2.2, -0.3, 0.5), Vector3(4.4, 3.2, 3.2)))


## Chiếc xuồng cứu sinh hạ cánh lệch, cửa vẫn mở, trong có hai cái ghế.
func _escape_pod() -> void:
	step = "metal"
	var gate := func(p: Vector3) -> bool: return p.z < 0.6 and absf(p.x) < 0.95 and p.y < 2.0
	_round([Vector2(2.3, -0.5), Vector2(2.55, 0.5), Vector2(2.5, 1.4), Vector2(2.2, 2.3), Vector2(1.6, 3.1), Vector2(0.8, 3.6), Vector2(0.05, 3.75)], 22, ["e0dcd4", "d2ccc4", "d9793f", "e0dcd4"], false, gate, 0.0, Vector3(0, 0, 0.6))
	_round([Vector2(2.3, 0.0), Vector2(2.32, 0.7), Vector2(2.25, 1.4), Vector2(1.95, 2.2), Vector2(1.35, 2.85), Vector2(0.05, 3.3)], 22, LINING, true, gate, 0.0, Vector3(0, 0, 0.6))
	hard.cone(Vector3(0, -0.6, 0.6), 2.5, 2.5, 0.68, 20, "6d6874")
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.12, 0.95, -1.75), Vector3(0.34, 2.2, 0.8), RUST)
	hard.box(Vector3(0, 2.15, -1.75), Vector3(2.6, 0.32, 0.8), RUST)
	# Nắp cửa thả xuống làm cầu bước.
	_slab(hard, [Vector3(-0.9, 0.0, -2.0), Vector3(0.9, 0.0, -2.0), Vector3(0.9, -0.35, -3.9), Vector3(-0.9, -0.35, -3.9)], Vector3(0, 0.12, 0), "8d8a98", PIPE)
	for a: float in [0.0, 90.0, 180.0]:
		var n := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		_porthole(Vector3(0, 1.5, 0.6) + n * 2.5, n, 0.40)
	for s: float in [-0.7, 0.7]:
		hard.box(Vector3(s, 0.42, 1.5), Vector3(0.85, 0.24, 0.8), TEAL)
		hard.box(Vector3(s, 0.95, 1.92), Vector3(0.85, 1.0, 0.2), TEAL)
	# Bể cá rỗng đặt giữa hai ghế.
	soft.glow = 0.35
	soft.box(Vector3(0, 0.75, 2.35), Vector3(0.7, 0.5, 0.4), "9fe3f0")
	soft.glow = 0.0
	# Dù hãm đã xẹp vắt bên cạnh.
	for i in 5:
		soft.blob(Vector3(3.4 + 0.35 * (i % 3), 0.12, -0.8 + 0.7 * i), Vector3(0.75, 0.22, 0.6), "ff9a4a" if i % 2 else "f0ead8", 0.12, 8, 4)
	soft.tube([Vector3(0.5, 3.7, 0.6), Vector3(2.2, 2.4, 0.2), Vector3(3.3, 0.4, 0.2)], 0.03, 0.03, 4, "e4d6bc")
	_lantern(Vector3(0, 2.6, 0.6), 0.17)
	_lantern(Vector3(1.5, 1.9, -2.2), 0.16)
	_light(Vector3(0, 2.2, 0.6), 5.0, 1.1)
	_light(Vector3(1.4, 1.8, -2.8), 7.0, 0.9)
	rooms.append(AABB(Vector3(-1.9, -0.3, -1.3), Vector3(3.8, 3.3, 3.8)))


## Nhà kính: mảnh vườn cuối cùng của con tàu, vẫn có người tưới.
func _greenhouse() -> void:
	step = "metal"
	hard.cone(Vector3(0, -0.6, 0.4), 3.7, 3.6, 0.7, 12, "6d6874")
	var n := 12
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(b), 0, sin(b))
		var mid := (p + q).normalized()
		var door := mid.z < -0.9
		if not door:
			_slab(hard, [p * 3.3 + Vector3(0, 0, 0.4), q * 3.3 + Vector3(0, 0, 0.4), q * 3.3 + Vector3(0, 0.7, 0.4), p * 3.3 + Vector3(0, 0.7, 0.4)], -mid * 0.14, "a39a94", "8a8f9c")
		for k in 4:
			var ang0 := PI * 0.5 * k / 4.0
			var ang1 := PI * 0.5 * (k + 1) / 4.0
			_beam(hard if k < 2 and not door else soft, p * cos(ang0) * 3.3 + Vector3(0, 0.7 + sin(ang0) * 3.3, 0.4), p * cos(ang1) * 3.3 + Vector3(0, 0.7 + sin(ang1) * 3.3, 0.4), 0.11, "d9d2c8")
			if k > 0 and not (door and k == 1):
				_beam(soft, p * cos(ang0) * 3.3 + Vector3(0, 0.7 + sin(ang0) * 3.3, 0.4), q * cos(ang0) * 3.3 + Vector3(0, 0.7 + sin(ang0) * 3.3, 0.4), 0.08, "d9d2c8")
			if k == 3 or k == 2 and i % 2 == 0:  # ô kính còn lại, mấy ô kia vỡ lâu rồi
				soft.glow = 0.10
				_slab(soft, [p * cos(ang0) * 3.26 + Vector3(0, 0.7 + sin(ang0) * 3.26, 0.4), q * cos(ang0) * 3.26 + Vector3(0, 0.7 + sin(ang0) * 3.26, 0.4), q * cos(ang1) * 3.26 + Vector3(0, 0.7 + sin(ang1) * 3.26, 0.4), p * cos(ang1) * 3.26 + Vector3(0, 0.7 + sin(ang1) * 3.26, 0.4)], -mid * 0.02, "a9dbe0", "b9e6ea")
				soft.glow = 0.0
	# Luống rau, cây con, bình tưới.
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.75, 0.30, 0.7), Vector3(1.0, 0.5, 3.2), RUST)
		soft.box(Vector3(s * 1.75, 0.56, 0.7), Vector3(0.9, 0.06, 3.0), "4a3a30")
		for i in 7:
			var at := Vector3(s * 1.75 + 0.2 * (i % 2 * 2 - 1), 0.58, -0.6 + 0.44 * i)
			if i % 3 == 0:
				soft.blob(at + Vector3(0, 0.16, 0), Vector3(0.20, 0.20, 0.20), "7fc060", 0.16, 7, 5)
			else:
				for k in 5:
					var a := TAU * k / 5.0
					soft.blade(at, at + Vector3(cos(a) * 0.20, 0.36 + 0.08 * (k % 2), sin(a) * 0.20), 0.05, "6fb85a" if k % 2 else "8fcf6a")
				if i % 3 == 1:
					soft.blob(at + Vector3(0, 0.40, 0), Vector3.ONE * 0.09, "ff8f7a", 0.0, 6, 4)
	hard.cone(Vector3(0, 0.1, 2.6), 0.55, 0.65, 0.6, 10, TEAL)
	hard.tube([Vector3(0, 0.6, 2.6), Vector3(0.08, 1.5, 2.55), Vector3(-0.05, 2.3, 2.5)], 0.12, 0.08, 6, "7a5a40")
	for i in 6:
		var a := TAU * i / 6.0
		soft.blob(Vector3(cos(a) * 0.5, 2.5 + 0.16 * (i % 2), 2.4 + sin(a) * 0.45), Vector3(0.42, 0.30, 0.42), ["6fae5c", "83c06a"][i % 2], 0.14, 7, 5)
	soft.cone(Vector3(0.6, 0.1, 1.3), 0.16, 0.14, 0.26, 8, "c9a24a")
	_beam(soft, Vector3(0, 3.95, 0.4), Vector3(0, 3.0, 0.4), 0.03, PIPE)
	_lantern(Vector3(0, 2.75, 0.4), 0.22)
	_light(Vector3(0, 2.5, 0.4), 9.0, 1.7)
	rooms.append(AABB(Vector3(-2.7, -0.3, -2.4), Vector3(5.4, 3.8, 5.6)))


## Đống sắt vụn, trọng lực yếu nên nhảy lên đỉnh ngồi ngắm trời được.
func _scrap_heap() -> void:
	step = "metal"
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 22:
		var ring := 1.0 if i < 12 else 0.55 if i < 18 else 0.15
		var a := i * 2.4
		var high := 0.15 if i < 12 else 0.95 if i < 18 else 1.7
		var at := Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.22, 0.22)), Vector3(cos(a) * 2.6 * ring, high - 0.4, 0.5 + sin(a) * 2.6 * ring))
		var size := Vector3(rng.randf_range(1.1, 1.9), rng.randf_range(0.7, 1.1), rng.randf_range(0.8, 1.4))
		var h := size * 0.5
		var hex: String = HULL[i % 5] if i % 4 else RUST
		_slab(hard, [at * Vector3(-h.x, 0, -h.z), at * Vector3(h.x, 0, -h.z), at * Vector3(h.x, 0, h.z), at * Vector3(-h.x, 0, h.z)], at.basis.y * size.y, hex, HULL[(i + 2) % 5])
	for i in 4:
		var a := i * 1.7 + 0.4
		hard.tube([Vector3(cos(a) * 2.3, 0.1, 0.5 + sin(a) * 2.3), Vector3(cos(a) * 3.2, 1.5 + 0.3 * i, 0.5 + sin(a) * 3.2)], 0.14, 0.12, 6, [TEAL, "c9a24a", PIPE, RUST][i])
	hard.box(Vector3(0, 2.62, 0.5), Vector3(1.5, 0.12, 0.9), "c9c2b8")
	soft.box(Vector3(0, 2.72, 0.5), Vector3(1.2, 0.10, 0.7), "a8483a")
	hard.tube([Vector3(1.0, 2.2, 0.9), Vector3(1.0, 4.4, 0.9), Vector3(0.6, 4.7, 0.7)], 0.06, 0.05, 5, PIPE)
	_lantern(Vector3(0.5, 4.4, 0.65), 0.18)
	_light(Vector3(0.5, 4.2, 0.3), 9.0, 1.2)
	_light(Vector3(0, 1.0, -3.2), 6.0, 0.8)
	_lantern(Vector3(0, 0.95, -2.6), 0.16)


## Bến chờ xuồng: mái che, ghế dài, cái đồng hồ đã đứng. Ngày xưa người ta xếp hàng ở đây để về nhà.
func _waiting() -> void:
	step = "metal"
	hard.box(Vector3(0, -0.10, 0.6), Vector3(7.0, 0.24, 3.6), "6d6874")
	for x: float in [-3.0, 0.0, 3.0]:
		hard.tube([Vector3(x, 0, 2.1), Vector3(x, 2.7, 2.1), Vector3(x, 3.4, 1.5), Vector3(x, 3.6, 0.2), Vector3(x, 3.5, -1.0)], 0.10, 0.08, 6, "c9c2b8")
	_slab(hard, [Vector3(-3.5, 3.55, -1.2), Vector3(3.5, 3.55, -1.2), Vector3(3.5, 3.62, 1.6), Vector3(-3.5, 3.62, 1.6)], Vector3(0, 0.10, 0), "c9793f", "a85f30")
	_slab(hard, [Vector3(-3.3, 0.6, 2.15), Vector3(3.3, 0.6, 2.15), Vector3(3.3, 2.6, 2.15), Vector3(-3.3, 2.6, 2.15)], Vector3(0, 0, 0.08), "8a8f9c", "a39a94")
	hard.box(Vector3(-0.9, 0.52, 1.5), Vector3(4.2, 0.12, 0.62), "a8763f")
	hard.box(Vector3(-0.9, 1.02, 1.82), Vector3(4.2, 0.42, 0.08), "a8763f")
	for x: float in [-2.6, 0.8]:
		hard.box(Vector3(x, 0.24, 1.5), Vector3(0.12, 0.5, 0.5), PIPE)
	# Một chiếc va li, một con gấu bông ai để quên.
	hard.box(Vector3(2.3, 0.35, 1.3), Vector3(0.85, 0.62, 0.32), "8a4a3a")
	soft.box(Vector3(2.3, 0.70, 1.3), Vector3(0.28, 0.08, 0.08), DARK)
	soft.blob(Vector3(-2.2, 0.74, 1.45), Vector3(0.15, 0.17, 0.13), "c99a5b", 0.03, 8, 5)
	soft.blob(Vector3(-2.2, 0.98, 1.43), Vector3(0.12, 0.11, 0.11), "c99a5b", 0.03, 8, 5)
	for s: float in [-1.0, 1.0]:
		soft.blob(Vector3(-2.2 + s * 0.10, 1.08, 1.45), Vector3.ONE * 0.045, "a87a42", 0.0, 6, 4)
	# Đồng hồ.
	_beam(soft, Vector3(1.6, 3.5, -0.6), Vector3(1.6, 3.1, -0.6), 0.05, PIPE)
	for s: float in [-1.0, 1.0]:
		_porthole(Vector3(1.6, 2.75, -0.6 + s * 0.05), Vector3(0, 0, s), 0.34)
		_beam(soft, Vector3(1.6, 2.75, -0.6 + s * 0.18), Vector3(1.6, 3.0, -0.6 + s * 0.18), 0.035, "2a2a34")
		_beam(soft, Vector3(1.6, 2.75, -0.6 + s * 0.18), Vector3(1.78, 2.68, -0.6 + s * 0.18), 0.035, "2a2a34")
	_lantern(Vector3(-1.6, 3.15, -0.4), 0.19)
	_light(Vector3(-0.6, 2.8, -0.2), 9.0, 1.3)
	rooms.append(AABB(Vector3(-3.2, -0.3, -0.6), Vector3(6.4, 3.8, 2.7)))


# ---------------------------------------------------------------- cổng, cột đèn, rào

## Cổng: hai nửa vành vỏ tàu chống vào nhau, bảng tên bằng tôn.
func _gate() -> void:
	sign_at = Vector3(0, 3.75, -0.24)
	for s: float in [-1.0, 1.0]:
		hard.tube([Vector3(s * 3.1, -0.6, 0), Vector3(s * 3.2, 1.8, 0), Vector3(s * 2.8, 3.6, 0), Vector3(s * 1.8, 4.9, 0), Vector3(s * 0.2, 5.5, 0)], 0.34, 0.24, 8, "c9c2b8" if s < 0.0 else RUST)
		for y: float in [0.4, 1.8]:
			soft.tube([Vector3(s * 3.16, y, 0), Vector3(s * 3.18, y + 0.22, 0)], 0.44, 0.44, 9, PIPE)
		_beam(hard, Vector3(s * 4.3, -0.4, 0.8), Vector3(s * 3.1, 2.6, 0.05), 0.14, PIPE)
		_beam(soft, Vector3(s * 2.2, 4.5, 0), Vector3(s * 2.2, 2.9, 0), 0.03, "3d3a46")
		_lantern(Vector3(s * 2.2, 2.7, 0), 0.22)
	soft.box(Vector3(0, 3.75, 0), Vector3(3.7, 0.86, 0.34), "3d3d4e")
	for y: float in [3.28, 4.22]:
		soft.box(Vector3(0, y, 0), Vector3(3.9, 0.10, 0.42), "e0a040")
	for x: float in [-1.7, 1.7]:
		_beam(soft, Vector3(x, 4.2, 0), Vector3(x * 0.9, 5.0, 0), 0.07, PIPE)
	soft.glow = 0.85
	soft.blob(Vector3(0, 5.85, 0), Vector3.ONE * 0.24, "7dffcf", 0.0, 8, 6)
	soft.glow = 0.0
	soft.tube([Vector3(0, 5.45, 0), Vector3(0, 5.7, 0)], 0.20, 0.16, 8, PIPE)
	_light(Vector3(-2.2, 2.5, -0.8), 7.0, 0.9)
	_light(Vector3(2.2, 2.5, -0.8), 7.0, 0.9)


func _post() -> void:
	hard.cone(Vector3(0, -0.2, 0), 0.26, 0.20, 0.45, 8, RUST)
	hard.tube([Vector3(0, 0, 0), Vector3(0, 2.3, 0), Vector3(0, 2.6, -0.15), Vector3(0, 2.65, -0.45), Vector3(0, 2.45, -0.65)], 0.08, 0.06, 6, PIPE)
	soft.cone(Vector3(0, 2.18, -0.65), 0.30, 0.08, 0.24, 9, TEAL)
	soft.glow = 0.75
	soft.blob(Vector3(0, 2.10, -0.65), Vector3(0.15, 0.17, 0.15), glow, 0.0, 8, 5)
	soft.glow = 0.0


## Rào bằng ống nước cũ.
func _rail() -> void:
	for x: float in [-2.0, 0.0, 2.0]:
		_beam(hard, Vector3(x, -0.4, 0), Vector3(x, 1.0, 0), 0.13, PIPE)
	hard.tube([Vector3(-2.25, 0.92, 0), Vector3(2.25, 0.92, 0)], 0.08, 0.08, 6, "c9a24a")
	hard.tube([Vector3(-2.25, 0.45, 0), Vector3(2.25, 0.45, 0)], 0.07, 0.07, 6, "8d8a98")
	soft.box(Vector3(-0.9, 0.62, 0), Vector3(0.95, 0.60, 0.06), "8f8a92")
