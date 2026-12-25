class_name ShipHud
extends CanvasLayer
## Giao diện khi lái tàu: bản đồ hệ sao, tên hành tinh, tâm ngắm, vệt tốc độ.

var _game: SolarSystem
var _streaks := ColorRect.new()
var _aim := Label.new()
var _panel := PanelContainer.new()
var _list := VBoxContainer.new()
var _speed := UiKit.label("", 18, Color.WHITE)
var _prompt := KeyPrompt.new()
var _rows: Dictionary = {}
var _tags: Dictionary = {}


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 2
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/SpeedShader.gdshader")
	_streaks.material = mat
	_streaks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_streaks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_streaks)
	_aim.text = "+"
	_aim.add_theme_font_size_override("font_size", 26)
	_aim.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_aim.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_aim.grow_vertical = Control.GROW_DIRECTION_BOTH
	_aim.modulate.a = 0.65
	add_child(_aim)

	_panel.add_theme_stylebox_override("panel", UiKit.panel(0.62, 12, 16))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -28
	_panel.offset_right = -28
	_panel.offset_top = 24
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_list.add_theme_constant_override("separation", 5)
	_panel.add_child(_list)
	_list.add_child(_speed)
	add_child(_panel)

	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_bottom = -112
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_prompt)


## Một dòng trong bảng bên phải và một nhãn nổi ngoài không gian cho mỗi hành tinh.
func _add_planet(id: String) -> void:
	var row := UiKit.label("", 16)
	row.custom_minimum_size.x = 300
	_list.add_child(row)
	_rows[id] = row
	var tag := UiKit.label("", 15, Color(1, 1, 1, 0.9), true)
	tag.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	add_child(tag)
	_tags[id] = tag


func _process(_delta: float) -> void:
	if _game == null:
		return
	var ship := _game.ship
	var riding := _game.player.piloting
	var outside := ship.in_space() if riding else _game.player.in_space()
	visible = riding or (outside and not _game.player.carried)
	if not visible:
		return
	var view := get_viewport().get_visible_rect().size
	var mat: ShaderMaterial = _streaks.material
	mat.set_shader_parameter("amount", (smoothstep(500.0, 2200.0, ship.speed) if riding else 0.0) * (1.0 - _game.player.zoom))
	mat.set_shader_parameter("aspect", view.x / view.y)
	_speed.text = "Tốc độ  %d m/s" % roundi(ship.speed if riding else _game.player.velocity.length())
	_aim.visible = outside and ship.state != Ship.State.TRIP

	var cam := get_viewport().get_camera_3d()
	var all := PlanetData.open()
	for i in all.size():
		var p := all[i]
		if not _rows.has(p.id):
			_add_planet(p.id)
		var here: bool = p.id == _game.planet.planet_id
		var picked: bool = p.id == ship.target
		var far := ship.distance_to(p.id)
		var row: Label = _rows[p.id]
		row.text = "%d   %s   %s" % [i + 1, p.name, "đang ở đây" if here and far < 1500.0 else "%.1f km" % (far / 1000.0)]
		row.add_theme_color_override("font_color", UiKit.GOLD if picked else UiKit.SOFT if here else Color.WHITE)
		var tag: Label = _tags[p.id]
		var at := _game.orbit.world_of(p.id)
		tag.visible = not here and outside and cam != null and not cam.is_position_behind(at)
		if tag.visible:
			tag.text = "%s\n%.1f km" % [p.name, far / 1000.0]
			tag.add_theme_color_override("font_color", UiKit.GOLD if picked else Color(1, 1, 1, 0.85))
			tag.reset_size()
			var size := atan(p.radius / maxf(cam.global_position.distance_to(at), 1.0)) / deg_to_rad(cam.fov) * view.y
			tag.position = cam.unproject_position(at) + Vector2(-tag.size.x * 0.5, minf(size, 300.0) + 14.0)

	if not riding:
		_prompt.text = "F: lên tàu   ·   G: cất tàu" if ship.can_board() else "W: bay tới   ·   Giữ Shift: nhanh hơn   ·   G: gọi tàu"
		return
	match ship.state:
		Ship.State.FLYING:
			if not ship.in_space():
				_prompt.text = "F: xuống tàu   ·   W: bay tới   ·   Space / Ctrl: lên / xuống"
			elif ship.target == "":
				_prompt.text = "Ngắm vào một hành tinh hoặc bấm 1-%d để chọn   ·   G: ra khỏi tàu" % PlanetData.open().size()
			else:
				_prompt.text = "F: bay tới %s, %d giây" % [PlanetData.find(ship.target).name, roundi(ship.trip_time(ship.target))]
		Ship.State.TRIP:
			_prompt.text = "Đang bay tới %s   ·   còn %d giây   ·   S: dừng lại" % [PlanetData.find(ship.target).name, ceili(ship.trip_left)]
		Ship.State.GLIDING:
			_prompt.text = "Đang tới chỗ xuống…"
