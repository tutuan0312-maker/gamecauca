class_name WardrobePanel
extends VBoxContainer
## Tủ đồ trên đảo mây: chú mèo xoay được ở bên trái, các món theo từng loại ở bên phải.
## Món chưa có hiện mờ kèm cách lấy.

signal closed

const PLAIN := {suit = "Áo du hành", hat = "Mũ lông vũ", lamp = "Không đeo", rod = "Cần câu gỗ", ship = "Sơn trắng cam"}

var back: Button
var game: SolarSystem

var _cat: CatModel
var _view: SubViewport
var _stage := Node3D.new()  ## sân khấu của hình xem trước, đặt ở phía ban ngày
var _racks := VBoxContainer.new()
var _drag := false


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	add_child(UiKit.label("TỦ ĐỒ", 30, Color.WHITE, true))
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 26)
	add_child(columns)
	var left := VBoxContainer.new()
	columns.add_child(left)
	left.add_child(_mirror())
	left.add_child(UiKit.label("Kéo chuột để xoay", 14, UiKit.SOFT, true))
	_racks.add_theme_constant_override("separation", 7)
	columns.add_child(_racks)
	back = UiKit.back_button("Đóng tủ đồ")
	back.pressed.connect(closed.emit)
	add_child(back)
	visibility_changed.connect(func() -> void:
		_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if is_visible_in_tree() else SubViewport.UPDATE_DISABLED
		if is_visible_in_tree():
			# Shader của nhân vật tính nắng theo chỗ đứng trên hành tinh, nên đưa sân khấu tới nơi mặt trời lên cao.
			var up := (game.orbit.sun_dir + game.orbit.sun_dir.cross(Vector3(0.31, 0.83, 0.47)).normalized() * 0.6).normalized()
			_stage.transform = Transform3D(Basis(Quaternion(Vector3.UP, up)), up * game.planet.radius)
			_cat.rotation.y = PI - 0.45
			refresh())


## Khung có chú mèo, dùng một thế giới 3D riêng.
func _mirror() -> Control:
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiKit.card(4, Color(UiKit.GOLD, 0.55)))
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = Vector2(330, 500)
	holder.stretch = true
	holder.mouse_default_cursor_shape = Control.CURSOR_DRAG
	plate.add_child(holder)
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	holder.add_child(_view)
	_view.add_child(_stage)
	_cat = CatModel.new()
	_stage.add_child(_cat)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.25, 5.2)
	cam.rotation.x = -0.03
	cam.fov = 30.0
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1c2a48")
	cam.environment = env
	_stage.add_child(cam)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, 0.6, 0)
	sun.light_energy = 1.9
	_stage.add_child(sun)
	holder.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_drag = event.pressed
		elif event is InputEventMouseMotion and _drag:
			_cat.rotation.y += event.relative.x * 0.012)
	return plate


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_cat.pose()
	if not _drag:
		_cat.rotation.y += delta * 0.35


func refresh() -> void:
	for c in _racks.get_children():
		_racks.remove_child(c)
		c.queue_free()
	for slot: String in Looks.SLOTS:
		_racks.add_child(UiKit.label(Looks.SLOTS[slot], 16, UiKit.GOLD))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		_racks.add_child(grid)
		grid.add_child(_item(slot, "", {name = PLAIN[slot], main = "f3efe6"}))
		for source: Dictionary in [Looks.BASICS, Looks.PRIZES, Looks.GIFTS]:
			for id: String in source:
				if source[id].slot == slot:
					grid.add_child(_item(slot, id, source[id]))


func _item(slot: String, id: String, what: Dictionary) -> Button:
	var owned := id == "" or Looks.owned(id)
	var b := UiKit.button(what.name if owned else _how(id), "", "Chosen", 48)
	b.custom_minimum_size.x = 186
	b.icon = Icons.line(slot if owned else "lock", what.main if owned else "7a869c", 28)
	b.add_theme_font_size_override("font_size", 14 if owned else 12)
	b.add_theme_constant_override("h_separation", 7)
	b.toggle_mode = true
	b.disabled = not owned
	b.set_pressed_no_signal(Progress.looks.get(slot, "") == id)
	if owned:
		UiKit.plain_icon(b)
		UiKit.noisy(b, "ui_wear").pressed.connect(func() -> void:
			Looks.choose(slot, id)
			refresh()
			back.grab_focus())
	return b


static func _how(id: String) -> String:
	if Looks.GIFTS.has(id):
		return "Thân với làng %s" % VillageData.PLACES[VillageData.GIFTS.find_key(id)].name
	return "Câu con cá cuối cùng" if id == "cuoi" else "Bí mật ở %s" % FishCatalog.planet(id).name
