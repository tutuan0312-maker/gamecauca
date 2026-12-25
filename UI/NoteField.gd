class_name NoteField
extends Control
## Lúc giằng co: thanh kéo co giữa mèo và cá ở trên cùng, các nốt Q W E R Space ở giữa màn hình.
## Nốt bấm: một vòng khép lại. Nốt giữ: to, màu tím, nằm giữa màn hình, cung vàng chạy đầy dần.
## Đoạn kéo lên bờ: một nút Space lớn giữa màn hình, bấm liên tục cho thanh qua vạch đích.

const COLORS: Array[Color] = [Color("f4f1e6"), Color("59c3ff"), Color("ffb648"), Color("8fdc6a"), Color("f07ab0")]
const RADIUS := 46.0
const HOLD := Color("a45cff")   ## nốt giữ, không trùng màu phím nào
const HAUL := Color("2fe0c4")   ## nút Space của đoạn kéo lên bờ
const BIG := 82.0         ## bán kính nốt giữ
const WIDE := 64.0        ## vòng Space kéo dài thêm sang mỗi bên
const BAR := Vector2(520, 22)

var fishing: Fishing
var _flashes: Array[Dictionary] = []
var _pull := 0.4
var _kick := 0.0          ## thanh rung lên khi vừa bấm: >0 đúng, <0 trượt


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func flash(note: Dictionary, ok: bool) -> void:
	_flashes.append({at = note.at, digit = note.digit, ok = ok, t = 0.0, groove = note.get("groove", 0), r = BIG if note.kind == "hold" else RADIUS})
	_kick = 1.0 if ok else -1.0


func _process(delta: float) -> void:
	for f in _flashes:
		f.t += delta * 2.6
	_flashes = _flashes.filter(func(f: Dictionary) -> bool: return f.t < 1.0)
	_kick = move_toward(_kick, 0.0, delta * 3.5)
	if fishing:
		_pull = lerpf(_pull, fishing.pull, 1.0 - exp(-10.0 * delta))
	queue_redraw()


func _draw() -> void:
	if fishing == null:
		return
	if fishing.state == Fishing.State.REEL:
		_tug()
	for f in _flashes:
		var c := UiKit.GOLD if f.groove > 0 else Color(0.45, 1.0, 0.55) if f.ok else Color(1.0, 0.32, 0.26)
		c.a = 1.0 - f.t
		var at: Vector2 = f.at * size
		_ring(at, f.r * (1.0 + f.t * 0.7), f.digit, c, 7.0)
		_letter(at, f.digit, c)
		if f.groove > 0:
			_ring(at, f.r * (1.0 + f.t * 1.5), f.digit, Color(c, c.a * 0.5), 4.0)
			_word(at - Vector2(0, f.r + 24.0 + f.t * 26.0), "Đúng nhịp" if f.groove < 2 else "Đúng nhịp ×%d" % f.groove, c)
	if fishing.state != Fishing.State.REEL:
		return
	if fishing.haul >= 0.0:
		_space()
		return
	# Vẽ từ mới đến cũ để nốt cần bấm trước nằm trên cùng. Đang tới lượt nốt giữ thì các nốt khác mờ hẳn đi.
	var holding: bool = not fishing.notes.is_empty() and fishing.notes[0].kind == "hold"
	for i in range(fishing.notes.size() - 1, -1, -1):
		_note(fishing.notes[i], i == 0, 0.25 if holding else 0.55)


## Nút Space lớn của đoạn kéo lên bờ, lún xuống theo từng cú bấm.
func _space() -> void:
	var t := fishing.haul
	var at := Fishing.CENTER * size + Vector2(0, 7.0 * fishing.thump)
	var show := clampf(t * 6.0, 0.0, 1.0)
	var low := smoothstep(0.3, 0.1, _pull)
	var c := HAUL.lerp(Color("ff5a4a"), low * (0.55 + 0.45 * sin(t * 16.0)))
	var half := Vector2(230, 50) * (1.0 + 0.04 * sin(t * 9.0) - 0.06 * fishing.thump)
	# Vạch toả ra hai bên cho thấy phải bấm thật nhanh.
	for i in 3:
		var far := fposmod(t * 1.8 + i / 3.0, 1.0)
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_border_width_all(4)
		ring.set_corner_radius_all(roundi(half.y + 60.0 * far))
		ring.border_color = Color(c, (1.0 - far) * 0.55 * show)
		draw_style_box(ring, Rect2(at - half - Vector2.ONE * 60.0 * far, half * 2.0 + Vector2.ONE * 120.0 * far))
	var key := StyleBoxFlat.new()
	key.set_corner_radius_all(28)
	key.set_border_width_all(6)
	key.bg_color = Color(c.darkened(0.62 - 0.35 * fishing.thump), 0.94 * show)
	key.border_color = Color(Color.WHITE.lerp(c, 0.35), show)
	key.shadow_color = Color(0, 0, 0, 0.35 * show)
	key.shadow_size = roundi(12.0 * (1.0 - fishing.thump))
	draw_style_box(key, Rect2(at - half, half * 2.0))
	_type(at, "SPACE", 58, Color(1, 1, 1, show))
	_word(Fishing.CENTER * size - Vector2(0, 104), "Cá đuối sức rồi, kéo lên!", Color(UiKit.GOLD, show), 28)
	_word(Fishing.CENTER * size + Vector2(0, 122), "GIỮ SPACE" if Settings.hold_mash else "BẤM LIÊN TỤC", Color(HAUL.lightened(0.45), show), 28)


## dim: nốt chưa tới lượt thì mờ cỡ nào.
func _note(note: Dictionary, first: bool, dim: float) -> void:
	var at: Vector2 = note.at * size
	var c := HOLD if note.kind == "hold" else COLORS[note.digit]
	var r := BIG if note.kind == "hold" else RADIUS
	# Vòng ngoài khép lại đúng vào phách nhạc; quá phách thì đỏ dần cho tới lúc hết giờ.
	var near := clampf(1.0 - note.age / note.due, 0.0, 1.0)
	var late := clampf((note.age - note.due) / maxf(fishing.fight.life - note.due, 0.1), 0.0, 1.0)
	var fade := (1.0 if first else dim) * clampf(note.age * 8.0, 0.0, 1.0)
	draw_colored_polygon(_outline(at, r, note.digit), Color(c.darkened(0.6), 0.88 * fade))
	if note.kind != "hold":
		_ring(at, r, note.digit, Color(Color.WHITE if first else c, fade), 6.0 if first else 3.0)
		_ring(at, r * (1.0 + near * 1.1), note.digit, Color(c.lerp(Color(1.0, 0.3, 0.25), late), fade), 4.0 + 3.0 * late)
		_letter(at, note.digit, Color(1, 1, 1, fade))
		return
	var on: bool = note.held >= 0.0
	_ring(at, r, note.digit, Color(c.lightened(0.45) if first else c, fade), 8.0 if first else 4.0)
	if not on:
		_ring(at, r * (1.0 + near * 0.8), note.digit, Color(c.lerp(Color(1.0, 0.3, 0.25), late), fade), 5.0 + 3.0 * late)
	_ring(at, r + 18.0, note.digit, Color(0.05, 0.08, 0.15, 0.75 * fade), 16.0)
	_ring(at, r + 18.0, note.digit, Color(UiKit.GOLD, fade), 13.0, clampf(note.held / note.len, 0.0, 1.0))
	_letter(at, note.digit, Color(1, 1, 1, fade), 1.6)
	_word(at + Vector2(0, r + 62.0), "GIỮ…" if on else "GIỮ PHÍM", Color(c.lightened(0.55), fade), 28)


## Thanh kéo co: phần xanh là của mèo, phần đỏ là của cá. Vạch trắng ở giữa là mốc thắng khi hết nhạc;
## chặng cuối thì là vạch đích có cờ, phải kéo qua nó mới bắt được.
func _tug() -> void:
	var shake := Vector2(sin(fishing._clock * 70.0) * 5.0 * maxf(-_kick, 0.0), 0)
	var box := Rect2(Vector2((size.x - BAR.x) * 0.5, 24.0) + shake, BAR)
	var back := UiKit.panel(0.82, 16, 0)
	draw_style_box(back, box.grow_individual(62.0, 10.0, 62.0, 10.0))
	draw_rect(box, Color("8c2f36"))
	var mine := box
	mine.size.x *= clampf(_pull, 0.0, 1.0)
	var low := smoothstep(0.32, 0.12, _pull) * (0.5 + 0.5 * sin(fishing._clock * 12.0))
	draw_rect(mine, Color("3fcf9a").lerp(Color("ffb03a"), low).lightened(0.35 * maxf(_kick, 0.0)))
	draw_rect(Rect2(mine.position, Vector2(mine.size.x, 6.0)), Color(1, 1, 1, 0.22))
	if fishing._last_stage():
		var x := box.position.x + box.size.x * Fishing.LINE
		var lit := HAUL.lightened(0.3) if fishing.haul >= 0.0 else Color(1, 1, 1, 0.75)
		draw_line(Vector2(x, box.position.y - 12.0), Vector2(x, box.end.y + 5.0), lit, 4.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x, box.position.y - 13.0), Vector2(x + 15.0, box.position.y - 8.0), Vector2(x, box.position.y - 2.0)]), lit)
	else:
		draw_line(Vector2(box.get_center().x, box.position.y - 3.0), Vector2(box.get_center().x, box.end.y + 3.0), Color(1, 1, 1, 0.65), 2.0)
	var knot := Vector2(mine.end.x, box.get_center().y)
	draw_circle(knot, 15.0, Color("1a2338"), true, -1.0, true)
	draw_circle(knot, 11.0, UiKit.GOLD, true, -1.0, true)
	_cat(Vector2(box.position.x - 32.0, box.get_center().y))
	_fish(Vector2(box.end.x + 32.0, box.get_center().y))
	for i in fishing.fight.stages if fishing.fight.stages > 1 else 0:
		var at := Vector2(size.x * 0.5 + (i - (fishing.fight.stages - 1) * 0.5) * 24.0, box.end.y + 26.0)
		draw_circle(at, 7.0, Color(0.03, 0.06, 0.12, 0.8), true, -1.0, true)
		draw_circle(at, 5.0, UiKit.GOLD if i < fishing.stage - 1 else Color.WHITE if i == fishing.stage - 1 else Color(0.4, 0.42, 0.5), true, -1.0, true)


func _cat(at: Vector2) -> void:
	var c := Color("f4b06a")
	for s: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([at + Vector2(s * 13, -3), at + Vector2(s * 12, -17), at + Vector2(s * 3, -10)]), c)
		draw_circle(at + Vector2(s * 5, -1), 2.0, Color("2a1c14"), true, -1.0, true)
	draw_circle(at, 13.0, c, true, -1.0, true)
	for s: float in [-1.0, 1.0]:
		draw_circle(at + Vector2(s * 5, -1), 2.2, Color("2a1c14"), true, -1.0, true)
	draw_circle(at + Vector2(0, 4), 1.8, Color("d0605a"), true, -1.0, true)


func _fish(at: Vector2) -> void:
	var c := Color(fishing.fish.get("body", "8fd0ff")).lightened(0.15)
	var wag := sin(fishing._clock * 14.0) * 3.0
	draw_colored_polygon(PackedVector2Array([at + Vector2(7, 0), at + Vector2(18, -9 + wag), at + Vector2(18, 9 + wag)]), c.darkened(0.15))
	draw_colored_polygon(_oval(at - Vector2(2, 0), Vector2(14, 9)), c)
	draw_circle(at + Vector2(-9, -2), 2.2, Color.WHITE, true, -1.0, true)
	draw_circle(at + Vector2(-9.5, -2), 1.2, Color("10131c"), true, -1.0, true)


func _oval(at: Vector2, r: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 20:
		points.append(at + Vector2.from_angle(i * TAU / 20.0) * r)
	return points


func _outline(at: Vector2, r: float, digit: int) -> PackedVector2Array:
	var wide := WIDE if digit == Fishing.SPACE else 0.0
	var points := PackedVector2Array()
	for i in 48:
		var d := Vector2.from_angle((i + 0.5) * TAU / 48.0 - PI * 0.5)
		points.append(at + d * r + Vector2(signf(d.x) * wide, 0))
	return points


## part < 1: chỉ vẽ một cung, bắt đầu từ đỉnh theo chiều kim đồng hồ.
func _ring(at: Vector2, r: float, digit: int, color: Color, width: float, part := 1.0) -> void:
	var points := _outline(at, r, digit)
	points.append(points[0])
	if part < 1.0:
		points = points.slice(0, roundi(part * 48.0) + 1)
	if points.size() > 1:
		draw_polyline(points, color, width, true)


func _letter(at: Vector2, digit: int, color: Color, big := 1.0) -> void:
	_type(at, Fishing.NAMES[digit], roundi((36 if digit == Fishing.SPACE else 50) * big), color)


## Viết chữ có tâm ở đúng `at`.
func _type(at: Vector2, text: String, fs: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, at + Vector2(-w * 0.5, (font.get_ascent(fs) - font.get_descent(fs)) * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)


func _word(at: Vector2, text: String, color: Color, fs := 22) -> void:
	var font := ThemeDB.fallback_font
	var from := at - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, 0)
	draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0.03, 0.06, 0.12, 0.85 * color.a))
	draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
