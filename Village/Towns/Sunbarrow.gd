class_name Sunbarrow
extends VillageForms
## Làng lạc đà ở Dunara: nhà tổ ong bằng gạch bùn, tháp gió, chợ căng vải màu, cổng đất có hai tháp góc.

const MUD := ["c98d5c", "bd8152", "d39a68"]
const INNER := ["e9c79a", "e2bd8e"]
const TRIM := "2f9a9a"

const PLACE := {name = "Sunbarrow", hello = "Những mái vòm chụm vào nhau trong nắng. Trong bóng râm có tiếng ai rót nước.",
	lamp = "ffc070", sign = "9a5a30", tone = "9c6c42", trees = "palm", many = 7,
	note = "Đường thì thắng cho tới khi có màu của cồn cát lúc gần tối. Sớm hơn thì nhạt, muộn hơn thì khét.",
	works = [
		{form = "beehive", at = Vector2(-14.5, -10), r = 5.6, own = "sahra"},
		{form = "beehive", at = Vector2(14.5, -10.5), r = 5.6, own = "dromo"},
		{form = "beehive", at = Vector2(-19.5, 7), r = 5.6, own = "tamar"},
		{form = "wind_tower", at = Vector2(18.5, 7), r = 3.4},
		{form = "bazaar", at = Vector2(6.5, 19), r = 5.4, counter = true},
		{form = "kiln", at = Vector2(-7.5, 19.5), r = 4.2},
		{form = "well_dome", at = Vector2(0, 0), r = 2.6},
	],
	lamps = [Vector2(-7.5, -7), Vector2(7.5, -7), Vector2(-9, 5.5), Vector2(10, 4), Vector2(-0.5, 12), Vector2(-3.4, -20), Vector2(3.4, -20)],
	spots = [{form = "nomad_tent", near = 235.0, name = "Lều du mục"}, {form = "shade_sail", name = "Mái che nắng"}, {form = "worm_ribs", name = "Bộ xương sâu cát"},
		{form = "fallen_king", name = "Tượng vua vùi cát"}, {form = "cistern", name = "Bể nước mưa"}],
	stall = {goods = ["thermo", "health"], name = "QUẦY CỦA ZAZA", markup = 1.3, cut = 0.7},
}

const FOLK := {
	"sahra": {home = "cat", name = "Mother Sahra", guest = "Trưa nắng thì phải ngủ. Đúng luật ở đây rồi", form = "camel", size = 0.98, job = true, wool = "c99a5b", wear = {shawl = "2f8a8a", glasses = "c9a24a"},
		day = [Vector2(-9.5, -6.5), Vector2(-4.5, -8.5), Vector2(-10, 0)], night = Vector2(-9, -8.8),
		says = [["Uống nước trước, nói chuyện sau. Ở đây ai cũng làm theo thứ tự đó.", "Nhà không có cửa sổ. Cái lỗ trên nóc là để hơi nóng bay đi, còn chuyện buồn thì ở lại."],
			["Đi nhẹ thôi cháu. Cát ở đây nhớ dai lắm, ai từng chạy qua nó cũng biết.", "Có một bà cụ tai nhọn từng đứng trên lưng sâu cát, vừa phóng vừa la. Cả làng nghe thấy, không ai dám ra xem."],
			["Lúc xuống được, bà ấy rung cả hai đầu gối mà cứ đòi đi lượt nữa. Ta cản. Tối đó bà ấy vẫn đi.", "Dưới cát có một ông vua nằm trong mộ gương. Ngày xưa ông ấy cũng ngắm một vì sao biết bơi, ngắm tới quên ngủ."],
			["Bà ấy ở lại ba ngày, dạy ta thắng đường. Lúc đi có gửi mảnh giấy, dặn đưa cho đứa nào ngồi nghe hết chuyện. Cháu ngồi nghe hết rồi đấy."]]},
	"dromo": {home = "cat", name = "Dromo", guest = "Coi chừng cát trong chăn. Ngày nào cũng có", form = "camel", size = 1.06, job = true, wool = "b8874a", wear = {hat = "turban", tone = "c0453a", scarf = "e8dcc0"},
		day = [Vector2(9.5, -7), Vector2(5, -5), Vector2(11, 0.5)], night = Vector2(9, -8.8),
		says = [["Tôi dẫn đường. Đường thì đêm nào cũng đổi chỗ, nên lúc nào cũng có việc.", "Bướu của tôi đựng nước. Đùa đấy. Đựng bánh."],
			["Thấy cát sôi thì đừng đứng xem. Chạy khỏi chỗ đó, rồi đi bộ. Chạy tiếp là nó theo tiếp.", "Bọ cạp không vào làng. Zaza từng bán cho chúng nó một món hàng lỗi, từ đó tụi nó ngại."],
			["Có năm một con tàu lớn hạ xuống đây lấy nước. Họ trả bằng đèn pha. Đèn thì sáng, mà nước thì chẳng ai trả lại được."],
			["Đoàn của tôi ngày trước có mười hai người. Giờ còn mình tôi, với mười hai cái cốc. Bạn lấy một cái đi."]]},
	"tamar": {home = "cat", name = "Tamar", guest = "Đừng ngáy to quá, bình gốm nứt mất", form = "camel", size = 0.70, wool = "e0bb82", wear = {hat = "bow", tone = "ff8f5a", basket = "a8703c"},
		day = [Vector2(-3.5, 4.5), Vector2(4, -4), Vector2(-13, 3), Vector2(-5, 13), Vector2(4, 13)], night = Vector2(-13.5, 4),
		says = [["Chú có biết đi rón rén không? Cháu đi rón rén giỏi nhất làng đấy.", "Cháu nhặt được một mảnh gốm có hình con mèo. Hay là con cá có tai. Cháu chưa chắc."],
			["Mẹ Sahra bảo ngày xưa ở đây toàn là biển. Cháu đào thử rồi, chỉ có thêm cát.", "Con sâu to lắm mà nó hiền. Nó chỉ không thích bị giẫm lên đầu thôi."],
			["Cháu thả một cái chai xuống giếng, trong đó có thư. Nếu chú câu được thì trả lời nhé."],
			["Hôm nào chú về nhà thì cho cháu gửi lời hỏi thăm bà của chú. Mẹ Sahra dặn cháu nói thế."]]},
	"zaza": {home = "cat", name = "Zaza", form = "camel", size = 1.02, keeper = true, wool = "d8a868", wear = {hat = "turban", tone = "7a4fc0", apron = "f0d9a8"},
		says = [["Giá này là giá người nhà. Giá người lạ cũng thế, nhưng tôi nói giọng khác."]]},
	"hump": {home = "cat", name = "Old Hump", form = "camel", size = 1.04, wool = "a87a42", wear = {hat = "straw", tone = "e8c878", apron = "8a5a3c"},
		day = [Vector2(-6.5, 14), Vector2(-2, 9), Vector2(-10, 12.5)], night = Vector2(-4.5, 14),
		says = [["Tôi nặn bình. Nặn xong để ngoài nắng, một trưa là chín. Lò kia để cho đẹp thôi.", "Bình này đựng nước không rò. Bình kia rò, nên tôi bán làm chậu cây."],
			["Mấy mảnh gốm ngoài cồn cát là của người xưa. Nét vẽ nào cũng có một con cá, mà ở đây làm gì có biển."],
			["Tôi ghép được gần đủ một cái bình cổ. Trên đó con cá to bơi qua bảy chấm tròn. Thiếu đúng mảnh có cái đầu."],
			["Bạn ngồi đây nặn thử một cái đi. Méo cũng được. Méo mới biết là của ai."]]},
	"sirocco": {home = "cat", name = "Sirocco", form = "camel", size = 1.00, spot = 0, wool = "c4925a", wear = {hat = "turban", tone = "3f5f9a", scarf = "c9a45c"},
		day = [Vector2(2.6, -2.4), Vector2(-2.4, -2.8)], night = Vector2(2.0, -1.5),
		says = [["Tôi dựng lều ở đây vì gió ở đây kể chuyện hay hơn.", "Ngồi xuống sưởi đi. Ban đêm sa mạc lạnh, ban ngày thì… thôi, đừng ra ban ngày."],
			["Người trong làng tưởng tôi lạc. Tôi có lạc đâu, tôi chỉ chưa về."],
			["Đêm nào trong, tôi nhìn thấy một vệt sáng rất mờ vắt qua bảy hành tinh. Như ai đi ngang mà quên kéo rèm."],
			["Nếu bạn đi hết vệt sáng ấy thì về kể tôi nghe. Tôi để phần bạn một chỗ cạnh lửa."]]},
}

const JOBS := {
	"cat_dune": {by = "dromo", kind = "fish", fish = "ca_con", n = 2, gemi = 40, title = "Câu Dunefin cho Dromo",
		ask = "Trưa nào tôi cũng ăn chà là. Tôi bắt đầu nhìn cái gì cũng ra chà là. Câu cho tôi hai con Dunefin đi, làm ơn.",
		hint = "Dunefin có ở mọi hố cát lún đỏ.", wait = "Dunefin, lưng gợn sóng như cồn cát. Hai con. Đừng mang chà là về.",
		done = "Cá thật! Có vảy, có đuôi, không có hạt. Tôi xúc động quá."},
	"cat_water": {by = "dromo", kind = "deliver", to = "sirocco", gemi = 50, title = "Chở nước tới lều của Sirocco",
		ask = "Sirocco cắm lều ngoài cồn cát, cứ bảo không khát. Lần nào tôi mang nước tới anh ấy cũng uống một hơi hết sạch. Bạn đi giúp tôi chuyến này nhé?",
		hint = "Gói hàng chiếm một ô trong thanh đồ. Đi bộ thôi, chạy trên cát là gọi sâu cát.", wait = "Lều du mục, đi theo mũi chỉ. Đi bộ nhé, đừng chạy.",
		done = "Tôi có khát đâu. …Còn nữa không?"},
	"cat_worm": {by = "dromo", kind = "photo", what = "worm", gemi = 75, title = "Chụp sâu cát lúc trồi lên",
		ask = "Khách hay hỏi tôi con sâu cát trông thế nào. Tôi vẽ ra thì họ bảo là cái ống nước. Bạn chụp cho tôi một tấm lúc nó phóng lên được không?",
		hint = "Cứ chừng một phút nó lại trồi lên ở đằng xa. Giữ R phóng to rồi bấm P. Muốn nó tới gần thì chạy thật lâu trên cát.", wait = "Lúc nó đang ở trên trời ấy. Lúc nó ở dưới đất thì chỉ là ảnh chụp cát.",
		done = "Trời đất! Tôi dẫn đường hai mươi năm mà toàn đi bên trên cái này à?"},
	"cat_ride": {by = "dromo", kind = "ride", planet = "cat", gemi = 85, level = 1, title = "Cưỡi sâu cát trọn một quãng",
		ask = "Từ hồi bà cụ kia, chưa ai đứng được trên lưng nó tới cuối đường. Tôi cá với Zaza là bạn làm được. Cá to lắm, nên đừng ngã.",
		hint = "Tìm cọc gọi sâu cát trên bản đồ, bấm Q E R đúng lúc để bám dây tới cuối.", wait = "Bám dây tới cuối đường nhé. Zaza đang nhìn tôi cười kìa.",
		done = "Thấy chưa Zaza! Thấy chưa! Đây, tiền thắng cược, chia đôi."},
	"cat_shards": {by = "sahra", kind = "gather", what = "shard_pot", n = 5, gemi = 45, title = "Nhặt mảnh gốm cổ",
		ask = "Bão cát tối qua thổi bật lên mấy mảnh gốm xưa. Để ngoài đó thêm một trận nữa là mòn hết hình vẽ. Cháu nhặt về cho ta năm mảnh nhé?",
		hint = "Mảnh gốm men xanh, ánh lên trong nắng. Đi bộ thì sâu cát không để ý.", wait = "Năm mảnh, men xanh. Mảnh nào có hình con cá thì cầm nhẹ tay.",
		done = "Nhìn này, ghép lại thành cái vây. Người xưa vẽ nó đẹp hơn ta kể nhiều."},
	"cat_star": {by = "sahra", kind = "fish", fish = "ca_sao", n = 1, gemi = 75, level = 1, title = "Câu một con Starsnooze",
		ask = "Tamar hỏi ta sao trên trời rơi xuống thì đi đâu. Ta bảo xuống ốc đảo ngủ. Cháu câu lên một con cho nó xem, không thì ta thành người nói dối.",
		hint = "Starsnooze chỉ có ở Starwell Oasis, chỉ ra khi trời tối. Giữ T để đêm tới nhanh.", wait = "Ốc đảo Starwell, ban đêm. Nó năm cánh, dễ nhận lắm.",
		done = "Đấy, ta đã bảo mà. Tamar đang ngồi kể chuyện cho nó ngủ. Lát nữa ta thả nó về."},
	"cat_gulch": {by = "sahra", kind = "zone", planet = "cat", gemi = 90, gift = {health = 1}, level = 1, title = "Vượt Worm Gulch",
		ask = "Trong Worm Gulch có ba ngọn đèn dẫn đường cho đoàn buôn. Tắt lâu rồi, mà đoàn buôn thì vẫn có thể về. Cháu thắp giúp ta nhé?",
		hint = "Worm Gulch là khu khó: chạy nhảy trên cát là gọi sâu cát. Đứng trên đá thì an toàn. Mang theo bình máu.", wait = "Ba ngọn đèn, rồi mở rương. Đi như đi ăn trộm ấy.",
		done = "Tối qua từ đây nhìn thấy cả ba. Dromo đứng ngoài cổng tới khuya. Nó bảo hóng gió."},
	"cat_salt": {by = "sahra", kind = "deliver", to = "ember", gemi = 85, gift = {thermo = 1}, level = 1, title = "Mang muối tới Smith Ember",
		ask = "Ở Emberfall có ông thợ rèn tên Ember, rèn suốt ngày nên toát mồ hôi suốt ngày. Năm nào ta cũng gửi cho ông ấy một túi muối. Cháu bay ngang đó thì cầm hộ ta.",
		hint = "Smith Ember ở làng Cinderhollow, trên Emberfall. Ở đó nóng mấy trăm độ: mang theo thuốc điều nhiệt, vào nhà thì mát.", wait = "Làng Cinderhollow, trên Emberfall. Cẩn thận kẻo cháy ria.",
		done = "Muối của Sahra! Bà ấy vẫn nhớ. Tôi rèn cho bà ấy một cái thìa, mà quên gửi ba năm rồi."},
}


func draw(form: String, _info := {}) -> void:
	match form:
		"beehive": _beehive()
		"wind_tower": _wind_tower()
		"bazaar": _bazaar()
		"kiln": _kiln()
		"well_dome": _well_dome()
		"nomad_tent": _nomad_tent()
		"shade_sail": _shade_sail()
		"worm_ribs": _worm_ribs()
		"fallen_king": _fallen_king()
		"cistern": _cistern()
		"gate": _gate()
		"post": _post()
		"fence": _wall()
		"stone": hard.cone(Vector3(0, -0.10, 0), 0.58, 0.50, 0.14, 6, "d2a873", 0.10)
		_: super(form)
	_things(form)


## Cửa, giường, ghế và những trò nhỏ, xem Handles.gd.
func _things(form: String) -> void:
	match form:
		"beehive":
			_door(Vector3(0, 0.04, -3.8), 1.0, 2.04, "cloth", TRIM, {trim = "e8b04a"})
			_switch(Vector3(1.7, 1.1, -2.3))
			_rest(Vector3(-2.05, 0.58, 0.65), Vector3.BACK)
			for i in 3:
				var a := 0.5 + i * 0.75
				var at := Vector3(cos(a) * 1.55, 0.30, 0.5 + sin(a) * 1.35)
				_seat(at, (Vector3(0.1, 0.30, 0.5) - at).normalized(), {words = "ngồi xuống đệm"})
			_use(Vector3(0.1, 0.5, 0.45), "rót chén trà bạc hà", "drink_warm", ["Trà nóng giữa sa mạc nóng. Lạ là lại thấy mát", "Rót từ trên cao cho nổi bọt, đúng kiểu ở đây"], {sip = true, reach = 1.5})
			_use(Vector3(4.95, 1.0, 0.1), "gõ cửa kho", "knock", ["Trong kho toàn bình gốm. Tiếng vọng nghe tròn vo", "Có tiếng chuột chạy. Mèo quay đi, coi như không nghe"])
		"wind_tower":
			_use(Vector3(0, 1.2, -1.85), "áp tai nghe gió", "door_cloth", ["Gió luồn từ đỉnh tháp xuống, hát như ai huýt sáo", "Mát rượi. Cả làng thở nhờ cái tháp này"], {pitch = 0.6, db = 3.0})
		"kiln":
			_seat(Vector3(2.2, 0.48, -0.2), Vector3.FORWARD, {words = "ngồi vào bàn xoay", play = "xoay bàn gốm", sound = "ratchet", pitch = 0.7, lines = ["Cái bình méo một bên. Trông có duyên", "Đất sét ướt mát tay. Dính cả vào ria", "Lần này ra hình con cá. Chắc vậy"]})
		"well_dome":
			_use(Vector3(0, 1.0, 0), "kéo gàu nước", "ratchet", ["Nước mát quý hơn vàng. Uống từng ngụm nhỏ thôi", "Thả gàu xuống, đếm tới ba mới nghe tiếng nước"], {sip = true, reach = 2.4})
		"nomad_tent":
			for i in 3:
				_seat(Vector3(-1.3 + i * 1.3, 0.36, 2.45), Vector3.FORWARD, {words = "ngồi xuống đệm"})
			_seat(Vector3(3.6, 0.85, -1.2), Vector3.FORWARD, {words = "trèo lên yên lạc đà", play = "nhún nhún", sound = "door_cloth", lines = ["Đi nào! Yên vẫn ở nguyên chỗ cũ", "Nhấp nhô y như cưỡi thật, trừ mùi"]})
			_use(Vector3(0.4, 0.6, -2.4), "hơ tay bên lửa", "fire_hit", ["Đêm sa mạc lạnh hơn người ta tưởng"], {sip = true, pitch = 0.8, db = -6.0})
		"shade_sail":
			for x: float in [-0.9, 0.9]:
				_seat(Vector3(x, 0.57, 1.25), Vector3.FORWARD)
			_use(Vector3(1.9, 0.8, -0.4), "uống nước trong bình", "drink", ["Ai đó châm đầy bình cho người đi đường. Uống xong nhớ đậy nắp"], {sip = true, reach = 1.6})
		"worm_ribs":
			for s: float in [-1.0, 1.0]:
				_use(Vector3(s * 2.2, 1.0, 0.75), "gõ vào xương", "knock", ["Kêu bộp bộp. May là nó không trả lời", "Rỗng bên trong. Gió thổi qua nghe như thở dài"], {pitch = 0.6, reach = 1.7})
		"fallen_king":
			_use(Vector3(0, 1.3, -1.6), "xoa mũi vua mèo", "cat_happy", ["Mũi nhẵn bóng: ai đi qua cũng xoa lấy may", "Vua không nói gì, nhưng trông có vẻ hài lòng", "Hôm nay cá sẽ cắn câu. Linh cảm thế"])
		"cistern":
			_use(Vector3(0, 0.5, -0.5), "vốc nước mát", "swim", ["Lạnh buốt tới khuỷu tay. Mèo ghét nước, trừ lúc này"], {sip = true})


## Đường cong của mái tổ ong: chân rộng `r`, ngọn cao `h`, dốc đứng ở dưới rồi thon dần.
static func _hive(r: float, h: float, rows: int, top := 0.97) -> Array:
	var out: Array = [Vector2(r, -0.8)]
	for j in rows + 1:
		var y := h * top * j / rows
		out.append(Vector2(r * pow(1.0 - pow(y / h, 1.75), 0.72), y))
	return out


## Nhà tổ ong: vòm lớn để ở, vòm nhỏ để kho. Đỉnh vòm lớn để hở cho hơi nóng bay đi.
func _beehive() -> void:
	step = "stone"
	var r := 3.45
	var h := 6.9
	var gate := func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 1.05 and p.y < 2.1
	_round(_hive(r + 0.42, h + 0.55, 15, 0.955), 34, MUD, false, gate, 0.008)
	_round(_hive(r, h, 15), 34, INNER, true, gate)
	_arch_way(1.0, 0.72, -(r - 0.75), -(r + 0.95), 2, ["cf9462", "c08655"])
	# Viền xanh quanh cửa.
	for i in 9:
		var a := PI * i / 8.0
		var b := PI * (i + 1) / 8.0
		if i < 8:
			_beam(soft, Vector3(cos(a) * 1.16, 1.05 + sin(a) * 1.16, -(r + 1.0)), Vector3(cos(b) * 1.16, 1.05 + sin(b) * 1.16, -(r + 1.0)), 0.17, TRIM)
	for s: float in [-1.0, 1.0]:
		_beam(soft, Vector3(s * 1.16, 0, -(r + 1.0)), Vector3(s * 1.16, 1.05, -(r + 1.0)), 0.17, TRIM)
	hard.cone(Vector3(0, -0.9, 0), r + 0.2, r + 0.2, 0.95, 24, "cda16c")
	hard.box(Vector3(0, -0.45, -r - 0.7), Vector3(2.3, 0.98, 2.4), "cda16c")
	# Những hàng gờ nhô ra ngoài vòm, để trèo lên trát lại bùn.
	for k in 5:
		var y := 1.7 + k * 0.95
		var wide := (r + 0.42) * pow(1.0 - pow(y / (h + 0.55), 1.75), 0.72)
		var n := 13 - k
		for i in n:
			var a := TAU * (i + 0.5 * (k % 2)) / n - PI * 0.5
			if k < 2 and absf(angle_difference(a, -PI * 0.5)) < 0.6:
				continue
			var out := Vector3(cos(a), 0, sin(a))
			_beam(soft, out * (wide - 0.15) + Vector3(0, y, 0), out * (wide + 0.24) + Vector3(0, y + 0.10, 0), 0.17, "a86e42")
	# Dải hoa văn trắng và mấy khe thông hơi hắt sáng.
	for i in 22:
		var a := TAU * i / 22.0
		if absf(angle_difference(a, -PI * 0.5)) < 0.45:
			continue
		var wide := (r + 0.44) * pow(1.0 - pow(1.05 / (h + 0.55), 1.75), 0.72)
		soft.blob(Vector3(cos(a) * wide, 1.05, sin(a) * wide), Vector3(0.17, 0.17, 0.17), "f3e4c4" if i % 2 else TRIM, 0.0, 4, 2)
	soft.glow = 0.62
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0 - PI * 0.5
		for wide: float in [(r + 0.44) * pow(1.0 - pow(3.1 / (h + 0.55), 1.75), 0.72), r * pow(1.0 - pow(3.1 / h, 1.75), 0.72)]:
			soft.blob(Vector3(cos(a) * wide, 3.1, sin(a) * wide), Vector3(0.14, 0.24, 0.14), glow, 0.0, 6, 4)
	soft.glow = 0.0
	# Vòm kho bên cạnh.
	_round(_hive(1.65, 3.6, 8), 20, MUD, false, Callable(), 0.012, Vector3(4.95, 0, 1.9))
	soft.box(Vector3(4.95, 0.70, 0.24), Vector3(0.85, 1.45, 0.16), TRIM)
	for i in 3:
		soft.cone(Vector3(5.9 - i * 0.55, 0, -0.35 - 0.25 * i), 0.20, 0.30, 0.5, 9, ["b0603a", "d8a05a", "3f9a94"][i])
	# Bên trong: thảm, bàn thấp, đệm ngồi, bình nước, chỗ ngủ.
	soft.cone(Vector3(0, 0.05, 0), 2.1, 2.05, 0.03, 16, "a8403a")
	soft.cone(Vector3(0, 0.06, 0), 1.55, 1.50, 0.03, 16, "e8b04a")
	soft.cone(Vector3(0, 0.07, 0), 0.95, 0.90, 0.03, 16, "2f7f86")
	hard.cone(Vector3(0.1, 0.1, 0.5), 0.55, 0.60, 0.32, 12, "9a6238")
	soft.cone(Vector3(0.05, 0.42, 0.45), 0.10, 0.15, 0.26, 9, "d9a441")
	soft.tube([Vector3(0.18, 0.56, 0.45), Vector3(0.34, 0.68, 0.45)], 0.03, 0.02, 5, "d9a441")
	for i in 3:
		soft.cone(Vector3(0.35 - i * 0.17, 0.42, 0.72 - 0.06 * i), 0.045, 0.06, 0.08, 7, "f3ead6")
	for i in 4:
		var a := 0.5 + i * 0.75
		soft.blob(Vector3(cos(a) * 1.55, 0.18, 0.5 + sin(a) * 1.35), Vector3(0.42, 0.15, 0.36), ["c0453a", "e0a040", "3f8f94", "8a5aa0"][i], 0.05, 9, 5)
	hard.box(Vector3(-2.05, 0.22, 0.75), Vector3(1.1, 0.40, 2.3), "c99a68")
	soft.blob(Vector3(-2.05, 0.48, 0.75), Vector3(0.52, 0.12, 1.10), "d8c49a", 0.06, 9, 4)
	soft.blob(Vector3(-2.05, 0.55, 1.55), Vector3(0.36, 0.12, 0.22), "c0453a", 0.05, 8, 4)
	for i in 3:
		hard.blob(Vector3(2.35 - i * 0.12, 0.42, -0.6 + i * 0.68), Vector3(0.30, 0.44, 0.30), ["b0603a", "d8a05a", "c07a48"][i], 0.03, 10, 7)
		soft.cone(Vector3(2.35 - i * 0.12, 0.80, -0.6 + i * 0.68), 0.12, 0.16, 0.12, 9, "8a4a2c")
	_beam(soft, Vector3(0, 5.6, 0), Vector3(0, 3.3, 0), 0.03, DARK)
	_lantern(Vector3(0, 3.0, 0), 0.24)
	_lantern(Vector3(1.55, 2.0, -(r + 1.05)))
	_light(Vector3(0, 2.7, 0), 6.0, 1.6)
	_light(Vector3(1.4, 2.0, -(r + 1.7)), 6.0, 0.9)
	rooms.append(AABB(Vector3(-r + 0.1, -0.3, -r + 0.1), Vector3(r * 2.0 - 0.2, 6.4, r * 2.0 - 0.2)))
	rooms.append(AABB(Vector3(-0.95, -0.3, -(r + 0.8)), Vector3(1.9, 2.4, 1.0)))


## Tháp gió: hứng gió trên cao, dẫn xuống cho cả làng mát.
func _wind_tower() -> void:
	var rows := [[-0.8, 1.75], [2.6, 1.55], [6.4, 1.32], [6.9, 1.50], [9.4, 1.50], [9.9, 1.72], [10.2, 1.72]]
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		var tone: String = MUD[i % 3]
		for s in 4:
			var turn := Basis(Vector3.UP, s * PI * 0.5)
			_slab(hard, [turn * Vector3(-a[1], a[0], -a[1]), turn * Vector3(a[1], a[0], -a[1]), turn * Vector3(b[1], b[0], -b[1]), turn * Vector3(-b[1], b[0], -b[1])], turn * Vector3(0, 0, 0.2), tone, tone)
	hard.box(Vector3(0, 10.15, 0), Vector3(3.3, 0.12, 3.3), "d39a68")
	for s in 4:
		var turn := Basis(Vector3.UP, s * PI * 0.5)
		for i in 4:
			var x := -0.99 + i * 0.66
			soft.tube([turn * Vector3(x, 7.1, -1.53), turn * Vector3(x, 9.2, -1.53)], 0.17, 0.17, 5, "4a2c1c")
		for y: float in [3.4, 5.4]:
			for x: float in [-0.8, 0.0, 0.8]:
				_beam(soft, turn * Vector3(x, y, -1.2), turn * Vector3(x, y + 0.05, -1.95), 0.15, "7a4a2c")
		soft.box(turn * Vector3(0, 6.62, -1.48), Vector3(2.8 if s % 2 == 0 else 0.12, 0.22, 0.12 if s % 2 == 0 else 2.8), TRIM)
		hard.cone(turn * Vector3(1.55, 10.2, -1.55), 0.28, 0.0, 0.75, 4, "d9a878")
	soft.box(Vector3(0, 1.0, -1.72), Vector3(1.15, 2.1, 0.22), TRIM)
	soft.box(Vector3(0, 1.0, -1.80), Vector3(0.85, 1.85, 0.16), "6d4028")
	soft.glow = 0.62
	for y: float in [3.0, 5.0]:
		soft.box(Vector3(0, y, -1.56 + 0.035 * y), Vector3(0.32, 0.52, 0.2), glow)
	soft.glow = 0.0
	# Dây phơi vải nhuộm từ tháp xuống.
	soft.tube([Vector3(-1.4, 5.2, -1.4), Vector3(-2.6, 3.7, -2.4), Vector3(-3.4, 2.9, -3.0)], 0.02, 0.02, 4, DARK)
	hard.tube([Vector3(-3.4, -0.3, -3.0), Vector3(-3.4, 3.0, -3.0)], 0.09, 0.07, 6, DARK)
	for i in 3:
		var at := Vector3(-1.9, 4.45, -1.75).lerp(Vector3(-3.1, 3.05, -2.75), i / 2.0)
		soft.box(at + Vector3(0, -0.45, 0), Vector3(0.42, 0.85, 0.04), ["c0453a", "e8b04a", "7a4fc0"][i])
	_lantern(Vector3(0.95, 2.3, -1.95), 0.18)
	_light(Vector3(0.9, 2.2, -2.5), 7.0, 1.0)


## Chợ: quầy thuốc, sạp vải, sạp gia vị, trên đầu căng những tấm vải màu.
func _bazaar() -> void:
	step = "stone"
	sign_at = Vector3(0, 2.86, -1.86)
	_awning(0, -1.0, 3.0, "2f8a8a", "f3e4c4")
	for i in 5:
		soft.cone(Vector3(-1.15 + i * 0.34, 1.14, -0.95), 0.10, 0.10, 0.24, 7, "5cc8ff" if i % 2 == 0 else "ff5a5f")
		soft.cone(Vector3(-1.15 + i * 0.34, 1.38, -0.95), 0.05, 0.04, 0.09, 6, "e8dcc0")
	_awning(-3.7, 0.3, 2.2, "c0453a", "e8b04a")
	for i in 4:
		soft.cone(Vector3(-4.4 + i * 0.48, 1.13, 0.3), 0.24, 0.26, 0.08, 9, "a8703c")
		soft.cone(Vector3(-4.4 + i * 0.48, 1.21, 0.3), 0.21, 0.0, 0.30, 9, ["e07a2a", "d8b030", "8a2f24", "6f8f3a"][i])
	# Sạp thảm.
	for x: float in [2.7, 4.7]:
		_beam(hard, Vector3(x, 0, 0.6), Vector3(x, 2.5, 0.6), 0.12, DARK)
	_beam(hard, Vector3(2.5, 2.4, 0.6), Vector3(4.9, 2.4, 0.6), 0.10, DARK)
	for i in 2:
		var x := 3.2 + i * 1.0
		soft.box(Vector3(x, 1.45, 0.6), Vector3(0.88, 1.8, 0.05), ["a8403a", "2f6f86"][i])
		soft.box(Vector3(x, 1.45, 0.56), Vector3(0.56, 1.4, 0.05), ["e8b04a", "f0d9a8"][i])
		soft.box(Vector3(x, 1.45, 0.52), Vector3(0.24, 0.9, 0.05), ["2f8a8a", "c0453a"][i])
	for i in 4:
		hard.tube([Vector3(3.1 + i * 0.42, 0.18 + 0.30 * (i % 2), -0.5), Vector3(3.1 + i * 0.42, 0.18 + 0.30 * (i % 2), 0.0)], 0.18, 0.18, 8, ["c0453a", "3f8f94", "e0a040", "8a5aa0"][i])
	# Vải căng cao: ba cánh buồm tam giác bắt chéo nhau.
	var poles := [Vector3(-5.0, 0, -2.4), Vector3(5.2, 0, -2.2), Vector3(5.0, 0, 3.4), Vector3(-4.8, 0, 3.6)]
	for i in 4:
		_beam(hard, poles[i] + Vector3(0, -0.4, 0), poles[i] + Vector3(0, [4.6, 5.3, 4.5, 5.4][i], 0), 0.16, DARK)
	var tips: Array = []
	for i in 4:
		tips.append(poles[i] + Vector3(0, [4.55, 5.25, 4.45, 5.35][i], 0))
	_gable(soft, tips[0], tips[1], (tips[2] + tips[3]) * 0.5 + Vector3(0, -0.8, 0), Vector3(0, 0.05, 0), "e8b04a")
	_gable(soft, tips[1] + Vector3(0, -0.4, 0.4), tips[2], (tips[0] + tips[3]) * 0.5 + Vector3(0, -0.4, 0), Vector3(0, 0.05, 0), "c0453a")
	_gable(soft, tips[2] + Vector3(-0.4, -0.3, 0), tips[3], Vector3(-1.0, 3.9, -1.6), Vector3(0, 0.05, 0), "2f8a8a")
	hard.box(Vector3(0.3, 0.35, 1.7), Vector3(0.9, 0.7, 0.7), "a87a4c")
	for i in 3:
		hard.blob(Vector3(-1.9 + i * 0.62, 0.36, 2.2), Vector3(0.28, 0.38, 0.28), ["b0603a", "d8a05a", "c07a48"][i], 0.03, 9, 6)
	_lantern(Vector3(1.35, 2.2, -1.5), 0.18)
	_lantern(Vector3(-2.7, 2.2, -0.25), 0.18)
	_light(Vector3(0.6, 2.1, -1.9), 8.0, 1.4)


## Lò gốm và sân phơi bình.
func _kiln() -> void:
	step = "stone"
	_round(_hive(1.75, 2.9, 8, 0.93), 18, ["a8603c", "b56c46", "9c5636"], false, Callable(), 0.02, Vector3(0, 0, 1.0))
	soft.glow = 0.7
	soft.blob(Vector3(0, 0.55, -0.66), Vector3(0.42, 0.50, 0.20), "ff8a3a", 0.0, 8, 5)
	soft.glow = 0.0
	for i in 7:
		var a := PI * i / 6.0
		soft.blob(Vector3(cos(a) * 0.58, 0.40 + sin(a) * 0.66, -0.72), Vector3(0.17, 0.15, 0.16), "8a4a30", 0.05, 6, 4)
	smokes.append(Vector3(0, 2.9, 1.0))
	for i in 9:
		var at := Vector3(-3.1 + 0.75 * (i % 3), 0, -1.5 + 0.8 * (i / 3))
		hard.blob(at + Vector3(0, 0.30, 0), Vector3(0.24, 0.31, 0.24), ["c97a4c", "b86a40", "d89a68"][i % 3], 0.03, 9, 6)
		soft.cone(at + Vector3(0, 0.54, 0), 0.10, 0.15, 0.12, 9, "8a4a2c")
	hard.cone(Vector3(2.2, 0, -1.1), 0.45, 0.45, 0.55, 12, "8a5f3c")
	soft.cone(Vector3(2.2, 0.55, -1.1), 0.36, 0.36, 0.08, 14, "a0a0a0")
	soft.blob(Vector3(2.2, 0.80, -1.1), Vector3(0.18, 0.22, 0.18), "b0704a", 0.02, 10, 6)
	hard.box(Vector3(2.2, 0.25, -0.2), Vector3(0.6, 0.45, 0.4), PALE)
	hard.box(Vector3(3.0, 0.55, 1.2), Vector3(0.6, 1.1, 2.2), "c99a68")
	for i in 5:
		soft.blob(Vector3(3.0, 1.28, 0.35 + i * 0.42), Vector3(0.14, 0.19, 0.14), [TRIM, "f3e4c4", "c0453a", "e8b04a", TRIM][i], 0.03, 8, 6)
	_lantern(Vector3(3.0, 1.75, 0.15), 0.17)
	_light(Vector3(0, 0.9, -1.4), 7.0, 1.4, true)


## Giếng giữa làng có mái vòm trên bốn cột.
func _well_dome() -> void:
	for i in 14:
		var a := TAU * i / 14.0
		for y in 2:
			hard.blob(Vector3(cos(a + 0.22 * y) * 0.95, 0.20 + y * 0.36, sin(a + 0.22 * y) * 0.95), Vector3(0.28, 0.22, 0.26), ["d9ae7a", "c99a68"][(i + y) % 2], 0.08, 6, 4)
	soft.cone(Vector3(0, 0.50, 0), 0.86, 0.86, 0.04, 14, "3fb4b4")
	hard.cone(Vector3(0, -0.5, 0), 2.75, 2.6, 0.62, 18, "d2a873")
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var at := Vector3(cos(a) * 1.95, 0, sin(a) * 1.95)
		hard.cone(at, 0.30, 0.22, 2.9, 8, MUD[i % 3])
		soft.cone(at + Vector3(0, 2.55, 0), 0.25, 0.42, 0.35, 8, TRIM)
	hard.cone(Vector3(0, 2.85, 0), 2.45, 2.45, 0.28, 16, "d39a68")
	_round([Vector2(2.2, 3.1), Vector2(2.05, 3.7), Vector2(1.6, 4.35), Vector2(0.9, 4.85), Vector2(0.12, 5.1)], 16, [TRIM, "3aa8a6"], false)
	soft.cone(Vector3(0, 5.0, 0), 0.12, 0.0, 0.7, 6, "f0c04a")
	_beam(soft, Vector3(0, 2.9, 0), Vector3(0, 1.45, 0), 0.03, "d9c9a0")
	soft.cone(Vector3(0, 1.10, 0), 0.16, 0.21, 0.33, 8, WOOD)
	for i in 4:
		_lantern(Vector3(cos(TAU * i / 4.0) * 1.9, 2.45, sin(TAU * i / 4.0) * 1.9), 0.17)
	for i in 3:
		hard.blob(Vector3(2.0 - 0.2 * i, 0.40, 1.95 + 0.5 * i - 0.6), Vector3(0.26, 0.34, 0.26), ["b0603a", "d8a05a", "c07a48"][i], 0.03, 9, 6)
	_light(Vector3(0, 2.3, 0), 11.0, 1.8)


func _nomad_tent() -> void:
	# Lều lông dê mở mặt trước, đống lửa, yên lạc đà và mấy bình nước.
	step = "stone"
	var tops := [Vector3(-3.0, 1.5, 0.2), Vector3(-1.0, 2.7, 0.4), Vector3(1.2, 2.7, 0.4), Vector3(3.1, 1.5, 0.2)]
	var backs := [Vector3(-3.3, 0.0, 3.4), Vector3(-1.0, 0.9, 3.6), Vector3(1.2, 0.9, 3.6), Vector3(3.4, 0.0, 3.4)]
	for i in 3:
		_slab(hard, [tops[i], tops[i + 1], backs[i + 1], backs[i]], Vector3(0, 0.07, 0), ["4a3428", "6d4a34", "4a3428"][i], "3a2a22")
		for k in 2:
			_beam(soft, tops[i].lerp(tops[i + 1], 0.3 + 0.4 * k) + Vector3(0, 0.12, 0), backs[i].lerp(backs[i + 1], 0.3 + 0.4 * k) + Vector3(0, 0.12, 0), 0.10, "d9a45a")
	for t: Vector3 in tops:
		_beam(hard, Vector3(t.x, -0.2, t.z), t, 0.10, DARK)
	soft.cone(Vector3(0.1, 0.03, 1.8), 2.0, 1.95, 0.03, 4, "a8403a")
	soft.cone(Vector3(0.1, 0.04, 1.8), 1.3, 1.25, 0.03, 4, "e8b04a")
	for i in 3:
		soft.blob(Vector3(-1.3 + i * 1.3, 0.20, 2.5), Vector3(0.46, 0.18, 0.30), ["3f8f94", "c0453a", "8a5aa0"][i], 0.05, 9, 5)
	for i in 8:
		var a := i * TAU / 8.0
		hard.blob(Vector3(0.4 + cos(a) * 0.6, 0.12, -2.4 + sin(a) * 0.6), Vector3(0.22, 0.17, 0.20), "a87a52", 0.14, 6, 4)
	_fire(Vector3(0.4, 0.02, -2.4), 0.5)
	hard.blob(Vector3(3.6, 0.45, -1.2), Vector3(0.55, 0.42, 0.42), "8a4a2c", 0.05, 9, 6)
	soft.blob(Vector3(3.6, 0.72, -1.2), Vector3(0.60, 0.14, 0.46), "c0453a", 0.05, 9, 4)
	for i in 2:
		hard.blob(Vector3(-3.6, 0.40, -0.9 + i * 0.7), Vector3(0.28, 0.40, 0.28), "b0603a", 0.03, 9, 6)
	_lantern(Vector3(-1.0, 2.35, 0.35), 0.17)
	_light(Vector3(0.4, 1.0, -2.4), 8.5, 1.6, true)
	heat = 5.5
	smokes.append(Vector3(0.4, 1.0, -2.4))
	rooms.append(AABB(Vector3(-3.0, -0.3, 0.3), Vector3(6.0, 2.8, 3.2)))


func _shade_sail() -> void:
	var tips := [Vector3(-3.2, 2.7, -2.2), Vector3(3.2, 3.5, -2.4), Vector3(3.0, 2.6, 2.6), Vector3(-3.0, 3.4, 2.4)]
	for t: Vector3 in tips:
		_beam(hard, Vector3(t.x * 1.1, -0.4, t.z * 1.1), t, 0.15, DARK)
	var mid := Vector3(0, 2.55, 0)
	for i in 4:
		_gable(soft, tips[i], tips[(i + 1) % 4], mid, Vector3(0, 0.05, 0), ["e8b04a", "f3e4c4", "e8b04a", "c0453a"][i])
	hard.box(Vector3(0, 0.25, 1.3), Vector3(3.4, 0.46, 0.7), "c99a68")
	soft.box(Vector3(0, 0.52, 1.3), Vector3(3.2, 0.10, 0.6), "3f8f94")
	hard.blob(Vector3(1.9, 0.42, -0.4), Vector3(0.32, 0.44, 0.32), "b0603a", 0.03, 10, 7)
	soft.cone(Vector3(1.9, 0.82, -0.4), 0.13, 0.18, 0.13, 9, "8a4a2c")
	_lantern(Vector3(0, 2.2, 0), 0.19)
	_light(Vector3(0, 2.0, 0), 8.0, 1.1)
	rooms.append(AABB(Vector3(-2.8, -0.3, -2.0), Vector3(5.6, 2.9, 4.3)))


## Bộ xương một con sâu cát già: những vòng xương nhô lên khỏi cát, đi xuyên qua được.
func _worm_ribs() -> void:
	for i in 6:
		var z := -4.2 + i * 1.65
		var r := 2.5 - 0.16 * absf(i - 1.5)
		var line: Array = []
		for k in 13:
			var a := deg_to_rad(-22.0) + deg_to_rad(224.0) * k / 12.0
			line.append(Vector3(cos(a) * r, 0.5 + sin(a) * r, z + 0.15 * sin(a * 2.0)))
		hard.tube(line, 0.21, 0.21, 7, ["efe2c4", "e2d2ae"][i % 2])
		for s in 5:
			var a := deg_to_rad(10.0) + deg_to_rad(160.0) * s / 4.0
			soft.cone(Vector3(cos(a) * (r - 0.12), 0.5 + sin(a) * (r - 0.12), z), 0.10, 0.0, 0.01, 5, "d0bd92")
	for i in 7:
		hard.blob(Vector3(0.15 * (i % 2), 3.05 - 0.05 * absf(i - 3.0), -4.4 + i * 1.5), Vector3(0.32, 0.26, 0.52), "e9dab8", 0.08, 7, 5)
	# Vòm răng ở đầu.
	for i in 9:
		var a := deg_to_rad(200.0) * i / 8.0 - deg_to_rad(10.0)
		hard.tube([Vector3(cos(a) * 2.2, 0.5 + sin(a) * 2.2, -4.6), Vector3(cos(a) * 1.5, 0.5 + sin(a) * 1.5, -5.2)], 0.14, 0.02, 5, "f6ecd2")
	_lantern(Vector3(0, 2.45, 0.4), 0.20)
	_beam(soft, Vector3(0, 2.9, 0.4), Vector3(0, 2.6, 0.4), 0.03, DARK)
	_light(Vector3(0, 2.2, 0.4), 8.0, 1.1)


## Tượng vua mèo cổ đại vùi trong cát, chỉ còn cái đầu.
func _fallen_king() -> void:
	var rock := "c9955e"
	hard.blob(Vector3(0, 1.3, 0.5), Vector3(1.75, 1.75, 1.65), rock, 0.04, 12, 8)
	hard.blob(Vector3(0, 0.95, -0.95), Vector3(0.95, 0.75, 0.55), "d6a46c", 0.04, 10, 6)
	for s: float in [-1.0, 1.0]:
		_gable(hard, Vector3(s * 0.55, 2.7, 0.2), Vector3(s * 1.65, 2.2, 0.2), Vector3(s * 1.35, 3.8, 0.3), Vector3(0, 0, 0.6), rock)
		soft.blob(Vector3(s * 0.72, 1.75, -0.92), Vector3(0.36, 0.16, 0.16), "5a3420", 0.0, 8, 4)
		soft.tube([Vector3(s * 0.4, 1.95, -1.05), Vector3(s * 0.75, 2.05, -0.98), Vector3(s * 1.15, 1.85, -0.72)], 0.07, 0.04, 5, TRIM)
		for k in 6:
			hard.box(Vector3(s * (1.75 + 0.05 * k), 2.1 - 0.42 * k, 0.75), Vector3(0.55, 0.36, 1.3), "2f7f94" if k % 2 else "e0b04a")
	soft.blob(Vector3(0, 1.25, -1.5), Vector3(0.20, 0.13, 0.12), "7a4a2c", 0.0, 7, 4)
	hard.box(Vector3(0, 2.95, 0.55), Vector3(2.3, 0.35, 1.6), "e0b04a")
	soft.cone(Vector3(0, 3.0, -0.25), 0.16, 0.05, 0.6, 7, "e0b04a")
	hard.cone(Vector3(-3.5, -0.5, -0.8), 0.60, 0.52, 2.4, 9, "d2a06a")
	hard.tube([Vector3(2.7, 0.35, -2.6), Vector3(4.4, 0.55, -0.9)], 0.50, 0.50, 9, "d2a06a")
	_lantern(Vector3(-3.5, 2.25, -0.8), 0.20)
	_light(Vector3(-3.2, 2.2, -1.2), 8.0, 1.1)


func _cistern() -> void:
	hard.cone(Vector3(0, -0.6, 0.6), 3.2, 3.0, 0.85, 20, "c99a68")
	var gate := func(p: Vector3) -> bool: return p.z < 0.0 and absf(p.x) < 0.8 and p.y < 1.7
	_round([Vector2(2.6, 0.0), Vector2(2.6, 0.7), Vector2(2.5, 1.3), Vector2(2.2, 1.9), Vector2(1.6, 2.4), Vector2(0.8, 2.7), Vector2(0.05, 2.8)], 22, MUD, false, gate, 0.008, Vector3(0, 0, 0.6))
	_round([Vector2(2.35, 0.0), Vector2(2.35, 0.7), Vector2(2.25, 1.3), Vector2(1.95, 1.8), Vector2(1.4, 2.2), Vector2(0.05, 2.5)], 22, INNER, true, gate, 0.0, Vector3(0, 0, 0.6))
	for s: float in [-1.0, 1.0]:
		hard.box(Vector3(s * 1.05, 0.9, -1.95), Vector3(0.36, 1.9, 0.75), "cf9462")
	hard.box(Vector3(0, 2.0, -1.95), Vector3(2.5, 0.36, 0.75), "cf9462")
	soft.cone(Vector3(0, 0.27, 0.9), 1.75, 1.75, 0.03, 18, "3fb4b4")
	for i in 10:
		var a := TAU * i / 10.0
		soft.blob(Vector3(cos(a) * 1.8, 0.32, 0.9 + sin(a) * 1.8), Vector3(0.28, 0.12, 0.22), "d9ae7a", 0.08, 6, 4)
	for i in 2:
		hard.box(Vector3(0, -0.02 - 0.18 * i, -2.7 - 0.42 * i), Vector3(1.9, 0.36, 0.5), "c99a68")
	_lantern(Vector3(0, 2.15, 0.6), 0.18)
	_lantern(Vector3(1.4, 1.75, -2.4), 0.17)
	_light(Vector3(0, 1.8, 0.6), 5.0, 1.0)
	_light(Vector3(1.2, 1.7, -2.9), 7.0, 0.9)
	rooms.append(AABB(Vector3(-2.0, -0.3, -1.5), Vector3(4.0, 2.8, 4.1)))


## Cổng thành đất, hai bên là hai tháp góc có lỗ châu mai.
func _gate() -> void:
	sign_at = Vector3(0, 3.95, -0.86)
	for s: float in [-1.0, 1.0]:
		var x := s * 3.9
		for k in 4:
			var turn := Basis(Vector3.UP, k * PI * 0.5)
			for part: Array in [[-0.8, 1.55, 3.0, 1.35, 0], [3.0, 1.35, 5.4, 1.20, 1], [5.4, 1.42, 6.0, 1.42, 2]]:
				_slab(hard, [Vector3(x, part[0], 0) + turn * Vector3(-part[1], 0, -part[1]), Vector3(x, part[0], 0) + turn * Vector3(part[1], 0, -part[1]), Vector3(x, part[2], 0) + turn * Vector3(part[3], 0, -part[3]), Vector3(x, part[2], 0) + turn * Vector3(-part[3], 0, -part[3])], turn * Vector3(0, 0, 0.2), MUD[part[4]], MUD[part[4]])
			for i in 3:
				hard.box(Vector3(x, 6.25, 0) + turn * Vector3(-0.98 + i * 0.98, 0, -1.28), Vector3(0.52, 0.56, 0.30) if k % 2 == 0 else Vector3(0.30, 0.56, 0.52), "d39a68")
		hard.box(Vector3(x, 5.75, 0), Vector3(2.7, 0.2, 2.7), "cda16c")
		soft.box(Vector3(x, 4.6, -1.34), Vector3(0.34, 0.9, 0.12), "4a2c1c")
		soft.box(Vector3(x, 3.02, -1.38), Vector3(2.7, 0.26, 0.14), TRIM)
		_lantern(Vector3(s * 2.15, 2.5, -1.15), 0.20)
	# Tường nối trên đầu cổng.
	for z: float in [-0.62, 0.62]:
		_slab(hard, [Vector3(-2.7, 3.3, z), Vector3(2.7, 3.3, z), Vector3(2.7, 4.7, z), Vector3(-2.7, 4.7, z)], Vector3(0, 0, -signf(z) * 0.2), "c98d5c", "bd8152")
	hard.box(Vector3(0, 3.25, 0), Vector3(5.4, 0.22, 1.44), "a8703c")
	hard.box(Vector3(0, 4.72, 0), Vector3(5.4, 0.16, 1.44), "d39a68")
	for i in 5:
		hard.box(Vector3(-2.0 + i * 1.0, 5.02, 0), Vector3(0.52, 0.5, 1.3), "d39a68")
	for i in 7:
		_beam(soft, Vector3(-2.1 + i * 0.7, 3.42, 0.9), Vector3(-2.1 + i * 0.7, 3.42, -0.92), 0.14, "7a4a2c")
	_light(Vector3(-2.0, 2.4, -1.7), 7.0, 0.9)
	_light(Vector3(2.0, 2.4, -1.7), 7.0, 0.9)


func _post() -> void:
	hard.cone(Vector3(0, -0.2, 0), 0.24, 0.17, 0.75, 7, "c08655")
	_beam(hard, Vector3.ZERO, Vector3(0, 2.6, 0), 0.12, DARK)
	_beam(soft, Vector3(0, 2.45, 0.1), Vector3(0, 2.45, -0.65), 0.08, DARK)
	soft.box(Vector3(0, 2.05, 0.10), Vector3(0.05, 0.75, 0.34), "c0453a")
	_lantern(Vector3(0, 2.05, -0.55), 0.20)


## Tường đất thấp quanh làng.
func _wall() -> void:
	hard.box(Vector3(0, 0.35, 0), Vector3(4.55, 1.3, 0.42), "c4895a")
	for i in 4:
		hard.blob(Vector3(-1.65 + i * 1.1, 1.05, 0), Vector3(0.40, 0.30, 0.26), "d39a68", 0.06, 7, 4)
