class_name MiniMap
extends Control
## Bản đồ nhỏ góc dưới bên trái.
## Trên hành tinh: địa hình quanh người chơi, tàu, đảo mây. Trong không gian: cả hệ sao nhìn từ trên xuống.

const SIZE := 220.0
const RIM := 0.90  ## vị trí biểu tượng khi vật ở ngoài tầm bản đồ

var signal_lost := 0.0  ## 0..1, nhiễu sóng trong bão sương mù và bão điện từ

var _game: SolarSystem
var _back := ColorRect.new()
var _marks := Control.new()
var _note := UiKit.label("", 14, UiKit.SOFT, true)
var _mat := ShaderMaterial.new()
var _shown := ""
var _reach := 0.6
var _space := 0.0


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 26
	offset_right = 26 + SIZE
	offset_top = -SIZE - 44
	offset_bottom = -44
	_mat.shader = preload("res://Shaders/MiniMapShader.gdshader")
	_back.material = _mat
	for c: Control in [_back, _marks]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_marks.draw.connect(_draw_marks)
	_note.position = Vector2(0, SIZE + 4)
	_note.size.x = SIZE
	UiKit.rim(_note)
	add_child(_note)


## Đang hiện bản đồ hệ sao hay không.
func showing_space() -> bool:
	return _in_space()


func _in_space() -> bool:
	return _game.ship.in_space() if _game.player.piloting else _game.player.in_space()


func _process(delta: float) -> void:
	if _game == null:
		return
	var p := _game.player
	modulate.a = 1.0 - p.zoom
	_mat.set_shader_parameter("lost", signal_lost)
	_marks.modulate.a = 1.0 - signal_lost
	var planet := _game.planet
	if _shown != planet.planet_id:
		_shown = planet.planet_id
		_mat.set_shader_parameter("ground", planet.map_texture)
	# Bay càng cao, bản đồ càng thu nhỏ để thấy rộng hơn.
	var want := lerpf(0.55, 1.75, smoothstep(10.0, 260.0, p.altitude))
	_reach = lerpf(_reach, want, 1.0 - exp(-3.0 * delta))
	_space = move_toward(_space, float(showing_space()), delta * 3.0)
	_mat.set_shader_parameter("up", p.global_position.normalized())
	_mat.set_shader_parameter("ahead", _ahead())
	_mat.set_shader_parameter("sun", planet.sun_dir)
	_mat.set_shader_parameter("reach", _reach)
	_mat.set_shader_parameter("space", _space)
	_note.text = "Hệ sao  ·  M: bản đồ lớn" if showing_space() else "%s  ·  %d m  ·  M: mở to" % [planet.planet_name, roundi(_reach * planet.radius)]
	_marks.queue_redraw()


## Hướng nhìn, nằm ngang trên mặt đất.
func _ahead() -> Vector3:
	var p := _game.player
	var up := p.global_position.normalized()
	var look := p.look_direction()
	if p.piloting:
		look = -_game.ship.global_basis.z
	var flat := look - up * look.dot(up)
	if flat.length() < 0.05:
		flat = _game.ship.global_basis.y if p.piloting else p._forward
		flat -= up * flat.dot(up)
	return flat.normalized()


## Vị trí một điểm trên bản đồ (tính từ tâm, bán kính 1). Ở ngoài tầm thì nằm trên viền.
func locate(at: Vector3) -> Vector2:
	var up := _game.player.global_position.normalized()
	var d := at.normalized()
	var ahead := _ahead()
	var flat := Vector2(d.dot(ahead.cross(up)), -d.dot(ahead))
	if flat.length() < 0.0001:
		return Vector2.ZERO
	return flat.normalized() * minf(up.angle_to(d) / _reach, RIM)


func _draw_marks() -> void:
	if showing_space():
		draw_system(_marks, SIZE)
		return
	var mid := Vector2.ONE * SIZE * 0.5
	for island in _game.planet.islands:
		var at := locate(island.global_position)
		var far := at.length() >= RIM - 0.001
		_dot(mid + at * mid.x, 4.0 if far else 6.0, Color("ff9fc0"))
	if _game.planet.shape.pool != Vector3.ZERO:
		_dot(mid + locate(_game.planet.shape.pool) * mid.x, 6.0, Color(FishCatalog.planet(_game.planet.planet_id).color).lightened(0.25))
	var secret := _game.planet.secret
	if secret.known():
		_dot(mid + locate(secret.center) * mid.x, 6.0, Color("b98cff"))
	if not _game.planet.zone.info.is_empty():
		_dot(mid + locate(_game.planet.zone.center) * mid.x, 6.0, Color("ff5a4a") if not Progress.zones.has(_game.planet.planet_id) else Color("a8736c"))
	if _game.planet.shop:
		_dot(mid + locate(_game.planet.shop_dir) * mid.x, 5.5, Color("4fe0b0"))
	var village := _game.planet.village
	if village and village.seen(-1):
		_dot(mid + locate(_game.planet.shape.village) * mid.x, 6.0, Color("ffb978"))
	if _game.vitals.drop_here():
		_dot(mid + locate(_game.vitals.drop_point()) * mid.x, 5.5, Color("ffb648"))
	for t in _game.planet.shape.turtles:
		var at := mid + locate(t.dir) * mid.x
		var ahead := _ahead()
		var up := _game.player.global_position.normalized()
		var nose := Vector2(t.ahead.dot(ahead.cross(up)), -t.ahead.dot(ahead)).normalized()
		_dot(at + nose * 9.0, 3.0, Color("b9d47c"))
		_dot(at, 7.5, Color("8fb35a"))
	if _game.planet.gale:
		_dot(mid + locate(_game.planet.shape.gale) * mid.x, 6.0, Color("ffe04a"))
	for fun: Vector3 in [_game.ride.at, _game.nest.at]:
		if fun != Vector3.ZERO:
			_dot(mid + locate(fun) * mid.x, 5.0, Color("ff9fd0"))
	for pin: Array in Progress.pins.get(_game.planet.planet_id, []):
		_dot(mid + locate(BigMap._dir_of(pin)) * mid.x, 4.5, Color.WHITE)
	var goal := _game.goal_here()
	if not goal.is_empty():
		_marks.draw_arc(mid + locate(goal.dir) * mid.x, 9.0, 0.0, TAU, 24, Color("7fe8ff"), 2.5, true)
	var ship := _game.ship
	if not _game.player.piloting and ship.state != Ship.State.STOWED:
		var at := mid + locate(ship.global_position) * mid.x
		_arrow(at, -ship.global_basis.z, 9.0, UiKit.GOLD)
	_wedge(mid, 0.0, 10.0, Color.WHITE)


## Cả hệ sao nhìn từ trên xuống, vẽ lên `on` rộng `size`. Bản đồ lớn cũng dùng hàm này.
func draw_system(on: Control, size: float, names := false) -> void:
	var mid := Vector2.ONE * size * 0.5
	var big := size / SIZE
	var orbit := _game.orbit
	var riding := _game.player.piloting
	var body: Node3D = _game.ship if riding else _game.player
	var ship := orbit.to_system(body.global_position)
	on.draw_circle(mid, 8.0 * sqrt(big), Color("ffc860"), true, -1.0, true)
	var all := PlanetData.open()
	for i in all.size():
		var d := all[i]
		var at := _flat(size, orbit.system_position(d.id))
		var color := Color(d.grass)
		if d.id == "lua":
			color = Color("ff7434")
		elif d.id == "nuoc":
			color = Color("3f9fe0")
		# Vòng quỹ đạo, kèm vệt sáng kéo sau lưng hành tinh để thấy chiều quay.
		on.draw_arc(mid, at.length(), 0.0, TAU, 72, Color(color.lightened(0.25), 0.38), 1.2, true)
		for k in 12:
			var from := at.angle() - 1.1 * k / 12.0
			on.draw_arc(mid, at.length(), from - 1.1 / 12.0, from, 6, Color(color.lightened(0.35), 0.95 * (1.0 - k / 12.0)), 2.6, true)
		if riding and d.id == _game.ship.target and _in_space():
			on.draw_dashed_line(mid + _flat(size, ship), mid + at, UiKit.GOLD, 1.5, 5.0)
			on.draw_arc(mid + at, 9.0, 0.0, TAU, 24, UiKit.GOLD, 2.0, true)
		_dot(mid + at, 5.0 * sqrt(big), color, on)
		var font := get_theme_default_font()
		var text: String = "%d. %s" % [i + 1, FishCatalog.planet(d.id).name] if names else str(i + 1)
		var where := mid + at + Vector2(6, -5) * sqrt(big)
		if names:  # sát mép phải thì viết sang bên trái
			var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			if where.x + wide > size - 8.0:
				where = mid + at + Vector2(-wide - 12.0, 20.0)
		on.draw_string(font, where, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if names else 12, Color(1, 1, 1, 0.8))
	if not _in_space():
		var here := mid + _flat(size, orbit.system_position(_game.planet.planet_id))
		on.draw_arc(here, 9.0, 0.0, TAU, 24, Color.WHITE, 2.0, true)
		return
	var heading := -_game.ship.global_basis.z if riding else _game.player.look_direction()
	var nose := orbit.to_system(body.global_position + heading * 100.0) - ship
	_wedge(mid + _flat(size, ship), Vector2(nose.x, nose.z).angle() + PI * 0.5, 8.0, Color.WHITE, on)


## Toạ độ hệ sao -> điểm trên bản đồ. Kéo giãn vùng gần mặt trời cho dễ nhìn.
func _flat(size: float, at: Vector3) -> Vector2:
	var v := Vector2(at.x, at.z)
	return v.normalized() * minf(pow(v.length() / 30000.0, 0.8) * 0.84, 0.92) * size * 0.5


func _dot(at: Vector2, r: float, color: Color, on: Control = _marks) -> void:
	on.draw_circle(at, r + 1.5, Color(0.04, 0.06, 0.12, 0.85), true, -1.0, true)
	on.draw_circle(at, r, color, true, -1.0, true)


func _arrow(at: Vector2, dir: Vector3, size: float, color: Color) -> void:
	var up := _game.player.global_position.normalized()
	var ahead := _ahead()
	_wedge(at, Vector2(dir.dot(ahead.cross(up)), -dir.dot(ahead)).angle() + PI * 0.5, size, color)


## Mũi tên, góc 0 = hướng lên trên.
func _wedge(at: Vector2, angle: float, size: float, color: Color, on: Control = _marks) -> void:
	var pts := PackedVector2Array()
	for v: Vector2 in [Vector2(0, -1.0), Vector2(0.72, 0.8), Vector2(0, 0.4), Vector2(-0.72, 0.8)]:
		pts.append(at + v.rotated(angle) * size)
	on.draw_colored_polygon(pts, color)
	pts.append(pts[0])
	on.draw_polyline(pts, Color(0.04, 0.06, 0.12, 0.9), 1.5, true)
