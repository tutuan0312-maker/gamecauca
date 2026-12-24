class_name Guide
extends VBoxContainer
## Trang hướng dẫn trong menu tạm dừng: danh sách mục bên trái, nội dung mục đang chọn bên phải.

signal closed
signal lesson  ## bấm nút làm lại hướng dẫn từng bước

const KEYS := [
	["WASD", "Di chuyển"], ["Shift", "Chạy, hoặc bay nhanh hơn"], ["Space", "Nhảy. Bấm lần nữa trên không rồi giữ: bay lên"], ["Ctrl", "Khi bay: rơi nhanh"],
	["F", "Câu cá, lên xuống tàu, vào cửa hàng, vuốt thú, mở rương"], ["Q W E R, Space", "Lúc giằng co với cá: bấm khi vòng ngoài khép lại"], ["G", "Gọi tàu / cất tàu vào nhẫn"],
	["Giữ G", "Vòng chọn: ghế nghỉ, đèn, túi đồ, sổ tay, thuốc"], ["1 đến 8", "Trong tàu: chọn hành tinh"], ["C", "Đổi góc nhìn: sau lưng, qua mắt mèo, trước mặt"], ["Giữ R", "Ống nhòm, ở góc nhìn qua mắt mèo"],
	["P", "Chụp ảnh, lưu vào thư mục Ảnh của máy"], ["M", "Bản đồ lớn, đánh dấu và theo dõi một chỗ"], ["Giữ T", "Thời gian trôi nhanh"], ["H", "Ẩn hiện bảng phím"], ["F11", "Toàn màn hình / cửa sổ"],
	["Z", "Phím tắt: ghế nghỉ, ngồi rồi thì F để ăn vặt"], ["V", "Phím tắt: đèn pin / đèn pha tàu"], ["Tab, J", "Phím tắt: túi đồ, sổ tay"], ["Q, E, X", "Phím tắt: bình máu, thuốc điều nhiệt, thuốc che giấu"],
	["B", "Bảng admin (thế giới Cheat)"],
]
const TIPS := [
	["Câu cá", "Tới chỗ câu theo chữ chỉ đường trên màn hình. Giữ F lấy đà, thả để quăng, chờ phao chìm hẳn. Vòng ngoài khép lại chạm vòng trong thì bấm phím ghi ở giữa. Có cung vàng thì giữ phím tới khi cung đầy. Vòng răng cưa thì bấm liên tục cho hết số. Đúng nhịp thì kéo cá về phía mình, trượt thì cá kéo lại. Lúc giằng co chân đứng yên. Đủ mọi loài của một hành tinh thì được huy hiệu, đủ bảy huy hiệu thì Hush hiện ra."],
	["Đi hành tinh khác", "G gọi tàu, F để lên. Chỗ bằng phẳng thì tàu đậu trên đất, chỗ khác thì lơ lửng trên đầu. Bay ra không gian, ngắm vào một hành tinh rồi bấm F. Tới nơi giữ Ctrl hạ xuống, F để xuống tàu."],
	["Bản đồ", "M mở bản đồ lớn. Kéo chuột để xoay, lăn chuột để phóng to. Bấm chỗ trống để đánh dấu, tối đa mười dấu ở mỗi hành tinh. Bấm một biểu tượng thì có mũi chỉ xanh dẫn tới đó. Hàng nút bên phải để hiện hoặc ẩn từng loại."],
	["Sổ tay", "J mở sổ tay. Trong đó có mọi loài cá, độ khó của từng hành tinh, cách giữ thân nhiệt, thú nào hiền thú nào dữ, mười thành tựu và những trang nhật ký giấu trong găng."],
	["Khu khó", "Mỗi hành tinh có một khu, là chấm đỏ trên bản đồ. Trong khu, đai tên lửa bị khoá. Thắp ba cột đèn theo thứ tự rồi bấm F mở rương ở giữa. Đèn xanh là đã thắp, đèn đỏ là chưa. Rơi thì mất máu và quay lại đèn vừa thắp. Rương đầy lại sau ba phút."],
	["Cưỡi thú lớn", "Ở Dunara và Frostholm có cây cọc gọi. Bấm F để gọi, thắng được thì nó kéo bạn đi một vòng. A D để lạng, Space để nhảy qua đá, phím nào hiện lên thì bấm để ghì dây. Hụt ba lần là ngã."],
	["Ổ của Granny Silk", "Trong rừng ở Mudgrave có ba cái kén. Bấm F nhiều lần để gỡ, bà ấy lắng tai thì dừng tay và đứng im. Bị dính tơ thì bấm Space thật nhanh. Gỡ xong cả ba thì thử lại gần chân bà ấy xem."],
	["Trang phục", "Tủ đồ có mái sọc tím trên các đảo mây ở Verdant. Bấm F để thử và thay áo, mũ, đèn, cần câu, sơn tàu. Mỗi bí mật tìm được mở thêm một món."],
	["Cửa hàng", "Ngôi nhà mái đỏ gần chỗ xuất phát ở Verdant. Bán ngọc lấy gemi, mua thuốc và nâng vòng điều nhiệt. Nhớ chừa lại vài viên ngọc để khảm."],
	["Bia đá cổ", "Gần chỗ xuất phát của mỗi hành tinh có một tấm bia khắc câu đố. Giải được thì có gemi và trang phục. Đây là phần thêm, không cần để đi tới cuối game."],
	["Thang trọng lực", "Cạnh nhiệt kế, kim chỉ sức hút ngay chỗ bạn, số 1 đến 7 là các hành tinh. Bên cạnh là độ cao, độ xa của một cú nhảy ở đây và kỷ lục của bạn. Hành tinh nhẹ thì nhảy xa, đai cũng đỡ tốn năng lượng."],
	["Sự kiện", "Ở một hành tinh quá ba phút sẽ có bão, lốc, tuyết lở và những thứ khác. Nấp sau đá cho đỡ gió, bay lên để tránh tuyết lở, đừng đứng trong vòng đỏ."],
]

var back: Button
var _page := PanelContainer.new()
var _tabs: Array[Button] = []


func _ready() -> void:
	add_theme_constant_override("separation", 18)
	add_child(UiKit.label("HƯỚNG DẪN", 30, Color.WHITE, true))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	add_child(columns)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 7)
	columns.add_child(names)
	var group := ButtonGroup.new()
	for i in TIPS.size() + 1:
		var b := UiKit.button("Phím bấm" if i == 0 else TIPS[i - 1][0], "", "Chosen", 44)
		b.toggle_mode = true
		b.button_group = group
		b.custom_minimum_size.x = 230
		b.set_pressed_no_signal(i == 0)
		b.pressed.connect(_open.bind(i))
		names.add_child(b)
		_tabs.append(b)
	_page.add_theme_stylebox_override("panel", UiKit.card(26))
	_page.custom_minimum_size.x = 800
	columns.add_child(_page)
	var again := UiKit.button("Làm lại hướng dẫn từng bước", "play", "Quiet", 44)
	again.name = "Again"
	again.pressed.connect(lesson.emit)
	var low := HBoxContainer.new()
	low.add_theme_constant_override("separation", 14)
	add_child(low)
	low.add_child(again)
	back = UiKit.back_button()
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(closed.emit)
	low.add_child(back)
	_open(0)


func _open(index: int) -> void:
	for c in _page.get_children():
		c.queue_free()
	_page.add_child(_keys() if index == 0 else _tip(TIPS[index - 1]))


func _keys() -> Control:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 8)
	var half := ceili(KEYS.size() * 0.5)
	for i in half:
		for k: int in [i, i + half]:
			if k >= KEYS.size():
				continue
			var cap := PanelContainer.new()
			var face := UiKit.panel(1.0, 8, 0)
			face.bg_color = Color("ffc873")
			face.border_color = Color("8f5418")
			face.border_width_bottom = 4
			face.content_margin_left = 11
			face.content_margin_right = 11
			face.content_margin_top = 2
			face.content_margin_bottom = 6
			cap.add_theme_stylebox_override("panel", face)
			cap.size_flags_horizontal = Control.SIZE_SHRINK_END
			cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			cap.add_child(UiKit.label(KEYS[k][0], 15, Color("3a2106"), true))
			grid.add_child(cap)
			var what := UiKit.label(KEYS[k][1], 15)
			what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			what.custom_minimum_size = Vector2(250, 40)
			what.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			grid.add_child(what)
	return grid


func _tip(t: Array) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.add_child(UiKit.label(t[0], 26, UiKit.GOLD))
	# Mỗi câu một dòng cho dễ đọc.
	for part: String in t[1].split(". "):
		var l := UiKit.label(part.trim_suffix(".") + ".", 19, Color(0.90, 0.94, 1.0))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 740
		box.add_child(l)
	return box
