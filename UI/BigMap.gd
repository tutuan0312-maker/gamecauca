class_name BigMap
extends VBoxContainer
## Bản đồ lớn (phím M): quả cầu xoay được, các chỗ đáng tới có chú thích và lọc được, bấm để đánh dấu.
## Chỗ đang theo dõi hiện mũi chỉ và khoảng cách trên màn hình lúc chơi.

signal closed

const SIDE := 660.0
const DETAIL := Vector2i(1536, 768)  ## ảnh nét hơn bản đồ nhỏ ba lần, chỉ vẽ khi mở bản đồ lần đầu ở một hành tinh
const PINS := 10
const KINDS := {
	"fish": {name = "Chỗ câu", icon = "rod", color = "ffd257"},
	"zone": {name = "Khu khó", icon = "flag", color = "ff6a5a"},
	"fun": {name = "Cưỡi thú, ổ nhện", icon = "best", color = "ff9fd0"},
	"secret": {name = "Bia đá và bí mật", icon = "eye", color = "c9a4ff"},
	"place": {name = "Cửa hàng, tàu, đồ rơi", icon = "home", color = "5ff0c4"},
	"village": {name = "Làng và điểm nghỉ", icon = "village", color = "ffb978"},
	"pin": {name = "Dấu của bạn", icon = "pin", color = "ffffff"},
}

static var _drawn := {}  ## "thế giới/hành tinh" -> ảnh nét

var game: SolarSystem
var back: Button

var _globe := ColorRect.new()
var _marks := Control.new()
var _mat := ShaderMaterial.new()
var _side := VBoxContainer.new()
var _title := UiKit.label("", 26, Color.WHITE, true)
var _tip := UiKit.label("", 15, UiKit.SOFT, true)
var _center := Vector3.UP
var _north := Vector3.FORWARD
var _zoom := 0.92
var _hidden := {}        ## loại nào đang tắt
var _system := false
var _drag := Vector2.INF
var _moved := 0.0
var _hover := {}
var _task := -1
var _rows: Array = []
var _task_key := ""


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	add_child(_title)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	add_child(columns)
	_mat.shader = preload("res://Shaders/GlobeShader.gdshader")
	_globe.material = _mat
	_globe.custom_minimum_size = Vector2.ONE * SIDE
	_globe.clip_contents = true
	columns.add_child(_globe)
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_globe.add_child(_marks)
	_marks.draw.connect(_draw_marks)
	_globe.gui_input.connect(_on_globe)
	_globe.mouse_exited.connect(func() -> void: _hover = {})
	_side.custom_minimum_size.x = 400
	_side.add_theme_constant_override("separation", 8)
	columns.add_child(_side)
	add_child(_tip)
	back = UiKit.back_button()
	back.pressed.connect(closed.emit)
	add_child(back)
	visibility_changed.connect(func() -> void:
		if visible:
			open())


func open() -> void:
	var p := game.player
	_center = p.global_position.normalized()
	_north = game.hud.minimap._ahead()
	_zoom = 1.35
	_system = p.in_space() or p.piloting and game.ship.in_space()
	_sharpen()
	refresh()


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_task)
		_task = -1


## Vẽ ảnh nét ở luồng phụ, trong lúc chờ thì dùng tạm ảnh của bản đồ nhỏ.
func _sharpen() -> void:
	var planet := game.planet
	var key := "%d/%s" % [PlanetData.world, planet.planet_id]
	_mat.set_shader_parameter("ground", _drawn.get(key, planet.map_texture))
	_mat.set_shader_parameter("halo", Color(planet.data.sky_high))
	if _drawn.has(key) or _task >= 0:
		return
	_task_key = key
	_rows = []
	_rows.resize(DETAIL.y)
	var rows := _rows
	var shape := planet.shape
	var data := planet.data
	_task = WorkerThreadPool.add_group_task(func(y: int) -> void: rows[y] = Planet.map_row(shape, data, y, DETAIL), DETAIL.y, 3, false, "Bản đồ lớn")


func _process(_delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_group_task_completed(_task):
		WorkerThreadPool.wait_for_group_task_completion(_task)
		_task = -1
		var bytes := PackedByteArray()
		for row: PackedByteArray in _rows:
			bytes.append_array(row)
		_rows = []
		if _drawn.size() > 3:
			_drawn.clear()  # giữ vài ảnh gần nhất thôi cho nhẹ bộ nhớ
		_drawn[_task_key] = ImageTexture.create_from_image(Image.create_from_data(DETAIL.x, DETAIL.y, false, Image.FORMAT_RGB8, bytes))
		_sharpen()
	if not is_visible_in_tree():
		return
	_mat.set_shader_parameter("center", _center)
	_mat.set_shader_parameter("north", _north)
	_mat.set_shader_parameter("zoom", _zoom)
	_mat.set_shader_parameter("sun", game.planet.sun_dir)
	_mat.set_shader_parameter("space", float(_system))
	_marks.queue_redraw()


# ---------------------------------------------------------------- bảng bên phải

func refresh() -> void:
	_title.text = "BẢN ĐỒ  ·  %s" % ("Hệ sao" if _system else game.planet.planet_name)
	_tip.text = "Kéo chuột để xoay, lăn chuột để phóng to. Bấm vào chỗ trống để đánh dấu, bấm vào biểu tượng để theo dõi, chuột phải để xoá dấu" if not _system else "Số là thứ tự các hành tinh. Vào tàu bấm số đó để chọn điểm đến"
	for c in _side.get_children():
		_side.remove_child(c)
		c.queue_free()
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	_side.add_child(tabs)
	for on: bool in [false, true]:
		var b := UiKit.button("Hệ sao" if on else "Hành tinh", "planet" if on else "map", "Chosen", 44)
		b.toggle_mode = true
		b.set_pressed_no_signal(_system == on)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			_system = on
			refresh())
		tabs.add_child(b)
	if _system:
		_planet_list()
		if game.errands.line() != "":
			_side.add_child(_quest_row())
		return
	var all := marks()
	for id: String in KINDS:
		var kind: Dictionary = KINDS[id]
		var count := all.filter(func(m: Dictionary) -> bool: return m.kind == id).size()
		var b := UiKit.button("%s  (%d)" % [kind.name, count], "", "Chosen", 38)
		b.icon = Icons.line(kind.icon, kind.color, 22)
		UiKit.plain_icon(b)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 15)
		b.toggle_mode = true
		b.set_pressed_no_signal(not _hidden.has(id))
		b.tooltip_text = "Bấm để hiện hoặc ẩn"
		b.toggled.connect(func(on: bool) -> void:
			if on:
				_hidden.erase(id)
			else:
				_hidden[id] = true)
		_side.add_child(b)
	if game.errands.line() != "":
		_side.add_child(_quest_row())
	var goal := game.goal_here()
	if not goal.is_empty():
		var row := HBoxContainer.new()
		var name_at := UiKit.line("pin", "Đang theo dõi: %s" % goal.name, Color("7fe8ff"), 15)
		name_at.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_at)
		var off := UiKit.button("Thôi", "", "Quiet", 34)
		off.pressed.connect(func() -> void:
			follow({})
			refresh())
		row.add_child(off)
		_side.add_child(row)
	var pins: Array = Progress.pins.get(game.planet.planet_id, [])
	_side.add_child(UiKit.label("Dấu của bạn: %d / %d" % [pins.size(), PINS], 15, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	_side.add_child(grid)
	for i in pins.size():
		var at := _dir_of(pins[i])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		var b := UiKit.button("Dấu %d  ·  %d m" % [i + 1, _meters(at)], "", "", 34)
		b.add_theme_font_size_override("font_size", 14)
		b.custom_minimum_size.x = 150
		b.pressed.connect(func() -> void:
			_turn_to(at)
			follow({name = "Dấu %d" % (i + 1), dir = at})
			refresh())
		row.add_child(b)
		var gone := UiKit.button("", "trash", "Quiet", 34)
		gone.tooltip_text = "Xoá dấu này"
		gone.pressed.connect(remove_pin.bind(i))
		row.add_child(gone)
		grid.add_child(row)


## Việc đang nhận của dân làng, kèm nút bỏ việc.
func _quest_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var text := UiKit.label("Việc đang làm: " + game.errands.line(), 15, Color("ffd9a8"))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var off := UiKit.button("Bỏ việc", "", "Quiet", 34)
	off.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	off.tooltip_text = "Bỏ lúc nào cũng được, không mất gì"
	off.pressed.connect(func() -> void:
		game.errands.give_up(true)
		refresh())
	row.add_child(off)
	return row


func _planet_list() -> void:
	var all := PlanetData.open()
	for i in all.size():
		var d := all[i]
		var info := FishCatalog.planet(d.id)
		var here: bool = d.id == game.planet.planet_id
		var text := "%d. %s%s" % [i + 1, info.name, "  ·  bạn ở đây" if here else ""]
		var kinds := FishCatalog.fish_of(d.id)
		if d.id != FishCatalog.LAST.planet:
			text += "  ·  %d/%d loài" % [Progress.caught_kinds(d.id), kinds.size()]
		_side.add_child(UiKit.line("planet", text, Color(info.color).lightened(0.3), 16))


# ---------------------------------------------------------------- các chỗ trên bản đồ

## Mọi biểu tượng của hành tinh này: {kind, name, dir, icon, color}.
func marks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var planet := game.planet
	var shape := planet.shape
	var info := FishCatalog.planet(planet.planet_id)
	var near := planet.water.nearest(game.player.global_position.normalized()) if planet.water else Vector3.ZERO
	if near != Vector3.ZERO:
		_mark(out, "fish", "%s gần nhất" % info.water, near)
	for hole in shape.holes:
		if hole != near:
			_mark(out, "fish", info.water, hole)
	for island in planet.islands:
		_mark(out, "fish", "Đảo mây", island.global_position)
	if shape.pool != Vector3.ZERO:
		var fish := FishCatalog.pool_fish(planet.planet_id)
		_mark(out, "fish", "%s: %s" % [info.pool, _fish_text(fish)], shape.pool, "", info.color)
	if planet.gale:
		_mark(out, "fish", "The Rumble: %s" % _fish_text(FishCatalog.zone_fish(planet.planet_id, "gale")), shape.gale, "", "ffe04a")
	if not planet.zone.info.is_empty():
		var done := Progress.zones.has(planet.planet_id)
		var rest := planet.zone.rest()
		_mark(out, "zone", "Khu khó: %s%s" % [planet.zone.info.name, "" if not done else ", đã vượt" if rest <= 0.0 else ", rương đầy lại sau %d giây" % ceili(rest)], planet.zone.center, "", "5fe08a" if done else "")
	if game.ride.at != Vector3.ZERO:
		_mark(out, "fun", "Cọc gọi %s" % game.ride.info.foe, game.ride.at)
	if game.nest.at != Vector3.ZERO:
		_mark(out, "fun", "Ổ của Granny Silk", game.nest.at)
	if planet.secret.known():
		_mark(out, "secret", planet.secret.info.get("name", "Bí mật"), planet.secret.center)
	if planet.shop:
		_mark(out, "place", "Cửa hàng", planet.shop_dir, "bag")
	if planet.village:
		if planet.village.seen(-1):
			_mark(out, "village", "Làng %s" % planet.village.info.name, shape.village)
		for i in shape.spots.size():
			if planet.village.seen(i):
				_mark(out, "village", planet.village.spot_name(i), shape.spots[i].dir, "tent")
	for i in shape.turtles.size():
		_mark(out, "place", "Rùa cổ đại", shape.turtles[i].dir)
	if not game.player.piloting and game.ship.state != Ship.State.STOWED:
		_mark(out, "place", "Tàu của bạn", game.ship.global_position, "ship", "ffd257")
	if game.vitals.drop_here():
		_mark(out, "place", "Túi đồ bị rơi", game.vitals.drop_point(), "bag", "ffb648")
	var pins: Array = Progress.pins.get(planet.planet_id, [])
	for i in pins.size():
		_mark(out, "pin", "Dấu %d" % (i + 1), _dir_of(pins[i]))
		out[-1].pin = i
	return out


func _fish_text(f: Dictionary) -> String:
	return "%s %s" % [f.name if Progress.catches.has(f.id) else "loài chưa biết", "★".repeat(f.level)]


func _mark(out: Array[Dictionary], kind: String, text: String, at: Vector3, icon := "", color := "") -> void:
	out.append({kind = kind, name = text, dir = at.normalized(), icon = icon if icon != "" else KINDS[kind].icon, color = color if color != "" else KINDS[kind].color})


static func _dir_of(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2]).normalized()


func _meters(d: Vector3) -> int:
	return roundi(game.player.global_position.normalized().angle_to(d) * game.planet.radius)


## Theo dõi một chỗ: {name, dir}. {} là thôi.
func follow(what: Dictionary) -> void:
	Progress.goal = {} if what.is_empty() else {planet = game.planet.planet_id, name = what.name, at = [what.dir.x, what.dir.y, what.dir.z]}
	Progress.save_game()


func add_pin(d: Vector3) -> bool:
	var pins: Array = Progress.pins.get_or_add(game.planet.planet_id, [])
	if pins.size() >= PINS:
		Sound.ui("ui_deny")
		_tip.text = "Đã đủ %d dấu ở hành tinh này. Xoá bớt một dấu rồi thêm" % PINS
		return false
	pins.append([d.x, d.y, d.z])
	Sound.ui("ui_toggle")
	follow({name = "Dấu %d" % pins.size(), dir = d})
	refresh()
	return true


func remove_pin(i: int) -> void:
	var pins: Array = Progress.pins.get(game.planet.planet_id, [])
	if i >= pins.size():
		return
	pins.remove_at(i)
	if String(Progress.goal.get("name", "")).begins_with("Dấu "):
		Progress.goal = {}  # số thứ tự các dấu đã đổi
	Progress.save_game()
	Sound.ui("ui_back")
	refresh()


# ---------------------------------------------------------------- quả cầu

func _turn_to(d: Vector3) -> void:
	_center = d
	_north = (_north - d * _north.dot(d)).normalized()
	if _north.length() < 0.5:
		_north = d.cross(Vector3(0.31, 0.83, 0.47)).normalized()


## Điểm trên khung, tính bằng pixel. INF nếu ở mặt sau quả cầu.
func spot(d: Vector3) -> Vector2:
	if d.dot(_center) < 0.03:
		return Vector2.INF
	var half := SIDE * 0.5
	return Vector2.ONE * half + Vector2(d.dot(_north.cross(_center)), -d.dot(_north)) * half * _zoom


## Ngược lại với spot(): bấm vào đâu trên quả cầu. ZERO nếu bấm ra ngoài.
func dir_at(at: Vector2) -> Vector3:
	var q := (at / (SIDE * 0.5) - Vector2.ONE) / _zoom
	if q.length() >= 0.99:
		return Vector3.ZERO
	return (_north.cross(_center) * q.x - _north * q.y + _center * sqrt(1.0 - q.length_squared())).normalized()


func _find(at: Vector2) -> Dictionary:
	var best := {}
	var gap := 20.0
	for m in marks():
		if _hidden.has(m.kind):
			continue
		var where := spot(m.dir)
		if where != Vector2.INF and where.distance_to(at) < gap:
			gap = where.distance_to(at)
			best = m
	return best


func _on_globe(event: InputEvent) -> void:
	if _system:
		return
	if event is InputEventMouseMotion:
		if _drag == Vector2.INF:
			_hover = _find(event.position)
			return
		var step: Vector2 = event.position - _drag
		_drag = event.position
		_moved += step.length()
		if _moved > 6.0:
			var turn := step / (SIDE * 0.5 * _zoom)
			var right := _north.cross(_center)
			var spin := Basis(_north, -turn.x) * Basis(right, -turn.y)
			_center = (spin * _center).normalized()
			_north = spin * _north
			_north = (_north - _center * _north.dot(_center)).normalized()
		return
	if event is not InputEventMouseButton:
		return
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			_zoom = minf(_zoom * 1.12, 5.0)
		MOUSE_BUTTON_WHEEL_DOWN:
			_zoom = maxf(_zoom / 1.12, 0.85)
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				_drag = event.position
				_moved = 0.0
			else:
				_drag = Vector2.INF
				if _moved <= 6.0:
					_click(event.position)
		MOUSE_BUTTON_RIGHT:
			var m := _find(event.position) if event.pressed else {}
			if m.has("pin"):
				remove_pin(m.pin)


func _click(at: Vector2) -> void:
	var m := _find(at)
	if not m.is_empty():
		follow(m)
		Sound.ui("ui_toggle")
		refresh()
		return
	var d := dir_at(at)
	if d != Vector3.ZERO:
		add_pin(d)


func _draw_marks() -> void:
	if _system:
		game.hud.minimap.draw_system(_marks, SIDE, true)
		return
	var goal := game.goal_here()
	for m in marks():
		if _hidden.has(m.kind):
			continue
		var at := spot(m.dir)
		if at == Vector2.INF:
			continue
		var big := 1.25 if m == _hover else 1.0
		_marks.draw_circle(at, 15.0 * big, Color(0.03, 0.05, 0.11, 0.88), true, -1.0, true)
		_marks.draw_arc(at, 15.0 * big, 0, TAU, 28, Color(m.color), 2.0, true)
		_marks.draw_texture_rect(Icons.line(m.icon, m.color, 20), Rect2(at - Vector2.ONE * 10.0 * big, Vector2.ONE * 20.0 * big), false)
		if not goal.is_empty() and goal.dir.angle_to(m.dir) < 0.002:
			_marks.draw_arc(at, 21.0 + 2.0 * sin(Time.get_ticks_msec() * 0.005), 0, TAU, 32, Color("7fe8ff"), 3.0, true)
	var p := game.player
	var me := spot(p.global_position.normalized())
	if me != Vector2.INF:
		var ahead := game.hud.minimap._ahead()
		var way := Vector2(ahead.dot(_north.cross(_center)), -ahead.dot(_north)).normalized()
		var side := way.orthogonal()
		for look: Array in [[17.0, Color(0.03, 0.05, 0.11)], [13.0, Color.WHITE]]:
			var s: float = look[0]
			_marks.draw_colored_polygon(PackedVector2Array([me + way * s, me - way * s * 0.7 + side * s * 0.72, me - way * s * 0.3, me - way * s * 0.7 - side * s * 0.72]), look[1])
	if not _hover.is_empty():
		var at := spot(_hover.dir)
		if at != Vector2.INF:
			var font := get_theme_default_font()
			var text := "%s  ·  %d m" % [_hover.name, _meters(_hover.dir)]
			var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			var from := Vector2(clampf(at.x - wide * 0.5, 14.0, SIDE - wide - 14.0), at.y - 34.0 if at.y > 60.0 else at.y + 44.0)
			_marks.draw_rect(Rect2(from + Vector2(-9, -18), Vector2(wide + 18, 26)), Color(0.03, 0.05, 0.11, 0.92))
			_marks.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
