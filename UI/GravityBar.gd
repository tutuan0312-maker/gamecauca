class_name GravityBar
extends Control
## Thang đo trọng lực đứng cạnh nhiệt kế. Verdant = 1 g.
## Kim chỉ mức ngay chỗ người chơi; các chấm số 1-7 là mức trên mặt đất của từng hành tinh.
## Bên phải là ý nghĩa của con số đó: nhảy được cao và xa bao nhiêu mét, cú nhảy xa nhất và mốc thưởng.
## Trong tàu, khi đã chọn đích thì thẻ cho biết trước ở nơi sắp tới.

const HEIGHT := 184.0
const TOP := 1.5  ## mức cao nhất trên thang

const PRIZE := 50       ## gemi thưởng khi nhảy qua mốc của một hành tinh, mỗi nơi một lần
const HARD := 1.2       ## mốc xa hơn cú nhảy trên đất phẳng chừng này lần: phải tìm chỗ dốc mà nhảy

var value := 1.0
var leap := 0.0         ## cú nhảy vừa rồi, mét

var _game: SolarSystem
var _from := Vector3.ZERO  ## chỗ giậm nhảy, ZERO nếu không đang nhảy
var _last := Vector3.ZERO  ## vị trí ở khung hình trước
var _cheer := 0.0          ## vừa lập kỷ lục: dòng kỷ lục sáng lên
var _was_down := true
var _label := UiKit.label("", 17, Color.WHITE)


func setup(game: SolarSystem) -> void:
	_game = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 26 + MiniMap.SIZE + 16 + 92
	offset_right = offset_left + 160
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	offset_top = -MiniMap.SIZE - 40
	offset_bottom = -44
	UiKit.rim(_label)
	_label.position = Vector2(-6, HEIGHT + 14.0)
	add_child(_label)


func _process(delta: float) -> void:
	if _game == null:
		return
	modulate.a = 1.0 - _game.player.zoom
	var body: Node3D = _game.ship if _game.player.piloting else _game.player
	value = lerpf(value, _game.gravity_at(body.global_position), 1.0 - exp(-4.0 * delta))
	_label.text = "%.2f g" % value if value > 0.004 else "0 g · trôi"
	_cheer = maxf(_cheer - delta, 0.0)
	_watch_leap()
	queue_redraw()


## Nhảy cao và xa bao nhiêu mét trên đất phẳng khi đang chạy, với trọng lực g.
static func jump(g: float, player: Player) -> Vector2:
	var fall := 18.0 * maxf(g, 0.01)
	return Vector2(player.jump_speed * player.jump_speed * 0.5 / fall, player.run_speed * player.jump_speed * 2.0 / fall)


static func goal(id: String, player: Player) -> int:
	return roundi(jump(PlanetData.find(id).gravity, player).y * HARD)


## Đo cú nhảy từ lúc rời đất tới lúc chạm đất. Bật đai tên lửa, bị gió cuốn hay bị dịch chuyển thì không tính.
func _watch_leap() -> void:
	var p := _game.player
	var down := p.is_on_floor()
	var jumped := p.global_position.distance_to(_last) > 4.0  # dịch chuyển tức thời: hồi sinh, đổi hành tinh
	_last = p.global_position
	if jumped or p.mode != Player.Mode.WALK or p.piloting or p.carried or p.push != Vector3.ZERO or _game.vitals.dead:
		_from = Vector3.ZERO
	elif _was_down and not down and p.velocity.dot(p.up_direction) > p.jump_speed * 0.6:
		_from = p.global_position
	elif down and _from != Vector3.ZERO:
		_land(_from.normalized().angle_to(p.global_position.normalized()) * _game.planet.radius)
		_from = Vector3.ZERO
	_was_down = down


func _land(far: float) -> void:
	leap = far
	var id := _game.planet.planet_id
	var old := float(Progress.leaps.get(id, 0.0))
	if far < 2.0 or far <= old:
		return
	Progress.leaps[id] = snappedf(far, 0.1)
	_cheer = 3.0
	var mark := goal(id, _game.player)
	if old < mark and far >= mark:
		Progress.gemi += PRIZE
		_game.player.say("Nhảy xa %.1f m, qua mốc của %s: +%d gemi" % [far, _game.planet.planet_name, PRIZE])
	Progress.save_game()


static func place(g: float) -> float:
	return lerpf(HEIGHT + 2.0, 8.0, clampf(g / TOP, 0.0, 1.0))


func _draw() -> void:
	var x := 12.0
	var font := get_theme_default_font()
	var white := Color(0.93, 0.96, 1.0, 0.95)
	draw_rect(Rect2(x - 6.5, 1.5, 13.0, HEIGHT + 7.0), white)
	draw_rect(Rect2(x - 4.0, 4.0, 8.0, HEIGHT + 2.0), Color(0.05, 0.08, 0.15, 0.92))
	var at := place(value)
	# Nhẹ: xanh lam, vừa: xanh lá, nặng: cam.
	var color := Color("5cc8ff").lerp(Color("7fe07a"), smoothstep(0.45, 0.85, value)).lerp(Color("ff9a3c"), smoothstep(1.0, 1.25, value))
	draw_rect(Rect2(x - 4.0, at, 8.0, HEIGHT + 6.0 - at), color)
	for i in 4:
		var y := place(i * 0.5)
		draw_line(Vector2(x - 4.0, y), Vector2(x + 1.0, y), Color(1, 1, 1, 0.7), 1.5)
	# Mỗi hành tinh một số thứ tự (1 = gần mặt trời nhất); hành tinh đang ở thì to và vàng.
	var all := PlanetData.open()
	for i in all.size():
		var d := all[i]
		var y := place(d.gravity)
		var here: bool = d.id == _game.planet.planet_id
		var c := UiKit.GOLD if here else Color(0.88, 0.93, 1.0, 0.9)
		var from := Vector2(x + 7.0, y)
		draw_line(from, from + Vector2(9.0 if here else 5.0, 0), c, 2.5 if here else 1.5)
		var spot := from + Vector2(12.0 if here else 8.0, 5.0)
		var size := 16 if here else 12
		draw_string_outline(font, spot, str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0.03, 0.06, 0.12, 0.85))
		draw_string(font, spot, str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)
	# Kim chỉ.
	draw_colored_polygon(PackedVector2Array([Vector2(x - 7.0, at), Vector2(x - 16.0, at - 6.0), Vector2(x - 16.0, at + 6.0)]), white)
	_draw_card(font)


## Thẻ bên phải thang: tên nơi đang xét, nhảy cao, nhảy xa, kỷ lục / mốc thưởng.
func _draw_card(font: Font) -> void:
	var id := _game.planet.planet_id
	var g := value
	var title := ""
	if _game.player.piloting and _game.ship.target != "":
		id = _game.ship.target
		g = PlanetData.find(id).gravity
		title = "Nơi tới"
	elif value < 0.05:
		return
	var reach := jump(g, _game.player)
	var best := float(Progress.leaps.get(id, 0.0))
	var mark := goal(id, _game.player)
	var gold := UiKit.GOLD.lerp(Color.WHITE, 0.5 + 0.5 * sin(_cheer * 12.0)) if _cheer > 0.0 else UiKit.GOLD
	var rows := [["up", "%.1f m" % reach.x, Color("9fe0ff")], ["far", "%.1f m" % reach.y, Color("8ff0b0")],
		["best", "%.1f / %d m" % [best, mark], gold if best < mark else Color("ffd98a")]]
	var left := 60.0
	var top := HEIGHT - 72.0
	if title != "":
		_text(font, Vector2(left, top - 6.0), title, UiKit.SOFT, 13)
	for i in rows.size():
		var y := top + i * 25.0
		draw_texture_rect(Icons.line(rows[i][0], rows[i][2].to_html(false)), Rect2(left, y, 18, 18), false)
		_text(font, Vector2(left + 24.0, y + 15.0), rows[i][1], rows[i][2], 15)


func _text(font: Font, at: Vector2, text: String, color: Color, size: int) -> void:
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0.03, 0.06, 0.12, 0.85))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
