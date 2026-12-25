class_name Handbook
extends RefCounted
## Các trang của sổ tay ngoài phần cá: xếp hạng hành tinh, sinh tồn, động vật, thành tựu, nhật ký.

const HIGH := 590.0

## Xếp từ dễ tới khó. danger: 1-7. stay: vòng cấp mấy thì ở được cả ngày đêm, 0 là chưa cấp nào đủ.
const PLANETS: Array[Dictionary] = [
	{id = "goc", danger = 1, stay = 1, sky = "Mưa phùn, mưa giông có sét", tip = "Cỏ mềm, không có thú dữ. Cửa hàng, tủ đồ và làng Woolwick của đàn cừu đều ở đây. Chỗ câu là các đảo mây."},
	{id = "cat", danger = 2, stay = 3, sky = "Bão cát, lốc xoáy, sâu cát trồi lên", tip = "Trưa nóng tới 60 °C. Chạy lâu là gọi sâu cát. Có cọc gọi Old Grumble để cưỡi. Trong làng Sunbarrow có bóng râm và nước."},
	{id = "nuoc", danger = 3, stay = 1, sky = "Mưa giông, sóng lớn, The Rumble lúc nào cũng có sét", tip = "Chỉ đứng được trên mai rùa và lá sen. Dưới nước có cá mập. Đi tới mép lá là tự bước sang lá bên cạnh. Làng bè Reedhaven là chỗ yên nhất."},
	{id = "bun", danger = 4, stay = 1, sky = "Mưa axit, sương mù đặc", tip = "Cá sấu nằm im giữa bùn, nghe tiếng chân là lao tới. Trong rừng có ổ của Granny Silk. Làng Lanternstilt sáng đèn trên đầm."},
	{id = "bang", danger = 5, stay = 4, sky = "Bão tuyết, tuyết rơi, tuyết lở", tip = "Đêm lạnh dưới -50 °C. Gấu trắng nhìn rất xa. Có cọc gọi Big Shiver, và làng Huddlestead để vào sưởi."},
	{id = "tau", danger = 6, stay = 4, sky = "Bão điện từ làm đai tên lửa chập chờn", tip = "Sức hút yếu, nhảy một cái là đi rất xa. Robot gác bắn tia từ xa, nấp sau vách tàu là an toàn. Patchwork Station vẫn sáng đèn và có lò sưởi."},
	{id = "lua", danger = 7, stay = 0, sky = "Núi lửa phun, bão lửa", tip = "Vòng cấp 5 vẫn chưa đủ lúc trưa. Mang thuốc điều nhiệt, khảm thêm ngọc chịu nóng, hoặc đi ban đêm. Nhà đá ở Cinderhollow thì mát."},
]

const SURVIVAL: Array = [
	["heart", "ff6b6b", "Máu", "Tối đa 100, khảm ngọc của Mudgrave thì thêm tới 20. Máu không tự hồi, uống bình máu được 50. Hết máu thì tỉnh lại ở Verdant. Nếu chọn rơi đồ thì ngọc và nửa số gemi rơi lại, ba phần mười mất hẳn, phần còn lại nằm ở chỗ ngã chờ bạn quay lại nhặt."],
	["up", "5cc8ff", "Năng lượng đai", "Bay lên thì tốn, đứng dưới đất thì tự đầy. Sức hút càng yếu càng đỡ tốn. Hết năng lượng vẫn rơi chậm được."],
	["ring", "ffb648", "Thân nhiệt", "Bình thường là 38 °C. Trời nóng hoặc lạnh làm nó trôi dần. Trên 40 °C hoặc dưới 35 °C là mất máu, càng lệch càng nhanh. Vào tàu thì hồi lại."],
	["gear", "ffd98a", "Vòng điều nhiệt", "Chặn một phần nóng và lạnh, hai chiều như nhau: 15, 30, 45, 60, 75% theo cấp. Khảm ngọc cũng không quá 80%, nên chỗ khắc nghiệt nhất vẫn phải cẩn thận."],
	["drop", "5cc8ff", "Thuốc điều nhiệt", "Đưa thân nhiệt về 38 °C ngay và giữ nguyên trong 45 giây. Uống trước khi vào chỗ nóng là hợp nhất."],
	["ghost", "b89cff", "Thuốc che giấu", "Thú dữ không thấy bạn trong 45 giây. Đang bị đuổi mà uống thì chúng mất dấu ngay."],
	["gem", "7fe8c4", "Khảm ngọc", "Chọn viên ngọc trên thanh đồ rồi bấm E để khảm vào vòng, bấm E lần nữa để tháo. Có một ổ, đủ 2 và 5 huy hiệu thì thêm ổ. Ngọc hiếm thì mạnh hơn và tốn ít viên hơn. Tháo ra được trả lại đủ."],
	["bag", "ffc84a", "Chín ô mang theo", "Mỗi ô chứa 10 viên ngọc hoặc 5 bình thuốc cùng loại, gemi không chiếm ô. Đồ dư cất vào rương cạnh cửa hàng ở Verdant, trong đó không bao giờ rơi."],
	["best", "ffd257", "Con đầu đàn", "Con cá to gần mức lớn nhất của loài cho hai viên ngọc. Số sao cho biết độ khó: càng nhiều sao thì bấm trượt càng bị giật mạnh. Chỉ Lastlight có năm sao."],
]

const ANIMALS: Array = [
	["Cừu mây", "goc", 0, "Đứng cạnh bấm F để vuốt. Đến gần quá nhanh thì chúng chạy."],
	["Lạc đà", "cat", 0, "Không sợ ai. Bấm F để vỗ cổ nó."],
	["Cánh cụt", "bang", 0, "Đi theo đàn. Bấm F để đập tay."],
	["Quạ", "bun", 0, "Nhát lắm. Ngồi ghế nghỉ (Z) một lúc chúng mới lại gần, bấm F cho ăn."],
	["Cá voi", "nuoc", 0, "Bơi quanh ba con rùa. Không câu được đâu."],
	["Granny Silk", "bun", 1, "Nhện khổng lồ, tai thính, tính hiền. Gỡ kén lúc bà ấy không nghe."],
	["Bọ cạp", "cat", 2, "Dang càng là kẹp, ngửa đuôi là chích độc, nằm rạp là quét cả vòng."],
	["Thằn lằn magma", "lua", 2, "Ngẩng đầu là khạc lửa. Đứng sau nó thì bị quất đuôi, để lại vệt lửa."],
	["Robot gác", "tau", 2, "Mắt phồng to là bắn, quay mặt đi là quét ngang, hạ thấp xoay tít là giật điện."],
	["Cá mập", "nuoc", 3, "Dựng đầu lên là sắp phóng, quẫy đuôi là húc. Có khi lượn vòng rồi mới lao."],
	["Gấu trắng", "bang", 3, "Giơ một tay là cào, thu mình là vồ, đứng dậy là đập quanh mình."],
	["Cá sấu", "bun", 3, "Mắt kém, tai thính. Đi bộ thì qua được, chạy là nó lao ra. Đứng sau thì bị quất đuôi."],
	["Sâu cát", "cat", 4, "Bò theo tiếng chân chạy. Cát sôi dưới chân là nó sắp lên. Đứng trên đá thì yên."],
]
const DANGERS: Array = [["Hiền", "8fe0a0"], ["Cẩn thận", "ffe08a"], ["Dữ", "ffb060"], ["Rất dữ", "ff8060"], ["Tránh xa", "ff5a5a"]]


static func scroll(inside: Control, wide := 1290.0) -> ScrollContainer:
	var box := ScrollContainer.new()
	box.custom_minimum_size = Vector2(wide, HIGH)
	box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(inside)
	return box


static func _wrapped(text: String, size: int, color: Color, wide := 0.0) -> Label:
	var l := UiKit.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = wide
	return l


static func _rows(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func planets() -> Control:
	var list := _rows()
	for row in PLANETS:
		var info := FishCatalog.planet(row.id)
		var data := PlanetData.find(row.id)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.card(10, Color(info.color, 0.35)))
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 18)
		card.add_child(line)
		line.add_child(UiKit.picture(Icons.medal(row.id, true), 56))
		var name_box := _rows(1)
		name_box.custom_minimum_size.x = 210
		name_box.add_child(UiKit.label(info.name, 20, Color(info.color).lightened(0.35)))
		name_box.add_child(UiKit.label(info.kind.left(1).to_upper() + info.kind.substr(1), 14, UiKit.SOFT))
		var bar := HBoxContainer.new()
		bar.add_theme_constant_override("separation", 3)
		for i in PLANETS.size():
			var dot := ColorRect.new()
			dot.custom_minimum_size = Vector2(16, 6)
			dot.color = Color("7fe08a").lerp(Color("ff5a4a"), i / 6.0) if i < row.danger else Color(1, 1, 1, 0.12)
			bar.add_child(dot)
		name_box.add_child(bar)
		line.add_child(name_box)
		var facts := UiKit.label("%d đến %d °C   ·   %.2f g\n%s" % [data.temp[0], data.temp[1], data.gravity, "Vòng cấp %d là ở lâu được" % row.stay if row.stay > 0 else "Chưa vòng nào ở lâu được"], 14, UiKit.GOLD)
		facts.custom_minimum_size.x = 210
		facts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(facts)
		var tip := _wrapped("%s\nThời tiết: %s" % [row.tip, row.sky], 14, Color(0.9, 0.94, 1.0))
		tip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(tip)
		list.add_child(card)
	return scroll(list)


static func survival() -> Control:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for s: Array in SURVIVAL:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.card(14))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 14)
		card.add_child(line)
		var pic := UiKit.picture(Icons.line(s[0], s[1], 34), 34)
		pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		line.add_child(pic)
		var words := _rows(3)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(UiKit.label(s[2], 18, Color(s[1]).lightened(0.25)))
		words.add_child(_wrapped(s[3], 15, Color(0.9, 0.94, 1.0), 520))
		line.add_child(words)
		grid.add_child(card)
	return scroll(grid)


static func animals() -> Control:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	for a: Array in ANIMALS:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.card(10, Color(DANGERS[a[2]][1], 0.3)))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var words := _rows(2)
		card.add_child(words)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 12)
		top.add_child(UiKit.label(a[0], 18))
		top.add_child(UiKit.label(FishCatalog.planet(a[1]).name, 14, UiKit.SOFT))
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(gap)
		top.add_child(UiKit.label(DANGERS[a[2]][0], 14, Color(DANGERS[a[2]][1])))
		words.add_child(top)
		words.add_child(_wrapped(a[3], 14, Color(0.9, 0.94, 1.0), 560))
		grid.add_child(card)
	return scroll(grid)


static func feats() -> Control:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	for f in Feats.LIST:
		var now := mini(Feats.done(f.id), f.goal)
		var won: bool = f.id in Progress.feats or now >= f.goal
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.card(12, Color(UiKit.GOLD, 0.55) if won else Color(1, 1, 1, 0.07)))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 16)
		card.add_child(line)
		var pic := UiKit.picture(Icons.line(f.icon if won else "lock", "ffd98a" if won else "5a6884", 42), 42)
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(pic)
		var words := _rows(2)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(UiKit.label(f.name, 19, UiKit.GOLD if won else Color(0.82, 0.87, 0.95)))
		words.add_child(_wrapped(f.text, 14, UiKit.SOFT, 380))
		line.add_child(words)
		var side := _rows(2)
		side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		side.add_child(UiKit.gemi(str(f.gemi), 16))
		side.add_child(UiKit.label("Xong" if won else "%d / %d" % [now, f.goal], 14, Color("8fe0a0") if won else UiKit.SOFT, true))
		line.add_child(side)
		grid.add_child(card)
	return scroll(grid)


## Danh sách trang bên trái, trang đang đọc bên phải.
static func diary() -> Control:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 20)
	columns.custom_minimum_size = Vector2(1290, HIGH)
	var names := _rows(6)
	names.custom_minimum_size.x = 330
	columns.add_child(names)
	var paper := PanelContainer.new()
	var face := UiKit.panel(1.0, 8, 44)
	face.bg_color = Color("efe3c6")
	face.border_color = Color("b59a68")
	paper.add_theme_stylebox_override("panel", face)
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(paper)
	var read := func(page: Dictionary) -> void:
		for c in paper.get_children():
			c.queue_free()
		var words := _rows(12)
		paper.add_child(words)
		if page.is_empty():
			words.add_child(_wrapped("Chưa có trang nào. Câu lần đầu tiên đi đã.", 20, Color("7a6440")))
			return
		words.add_child(UiKit.label(page.title, 28, Color("5a3d1a")))
		words.add_child(UiKit.label(page.when, 16, Color("94784a")))
		words.add_child(_wrapped(Tales.words(page), 20, Color("3f2f1a")))
	var group := ButtonGroup.new()
	var newest := {}
	var lit: Button = null
	for i in Tales.PAGES.size():
		var page := Tales.PAGES[i]
		var got := Tales.has(page.id)
		var b := UiKit.button(page.title if got else "Trang %d, chưa tìm thấy" % (i + 1), "book" if got else "lock", "Chosen", 44)
		b.toggle_mode = true
		b.button_group = group
		b.disabled = not got
		b.pressed.connect(read.bind(page))
		names.add_child(b)
		if got and (page.id != "kho" or newest.is_empty()):
			newest = page
			lit = b
	if lit:
		lit.set_pressed_no_signal(true)
	read.call(newest)
	return columns
