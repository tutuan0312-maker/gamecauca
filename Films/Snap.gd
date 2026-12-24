class_name Snap
extends Film
## Phim kết: trong khoang tàu, chú mèo lắp từng huy hiệu vào găng câu cá; người chơi tự chọn lúc búng tay;
## hố đen mở ra trước mũi tàu rồi nuốt cả màn hình; lời cảm ơn.

const FIT := 3.4       ## huy hiệu đầu tiên bay vào
const STEP := 1.15
const READY := 13.2    ## tới đây thì đứng chờ người chơi
const BANG := 0.65     ## im lặng chừng này rồi mới búng
const CUT := 1.25      ## búng xong bao lâu thì ra ngoài vũ trụ
const BLACK := 9.0     ## từ lúc quyết định tới lúc tối đen
const THANKS := 10.6
const INSIDE := Vector3(300, 0, 0)  ## chỗ đặt khoang tàu trong sân khấu
const HOLE := Vector3(30, 3, -8)

var sky: Array = []
var snapped := false   ## người chơi đã búng tay

var _glove := Glove.new()
var _worn := Glove.new()
var _cat := CatModel.new()
var _hole: MeshInstance3D
var _worlds: Array[Node3D] = []
var _cabin := Cabin.new()
var _ship := ShipModel.new()
var _swallow := ColorRect.new()
var _key: DirectionalLight3D


func _build() -> void:
	length = 9999.0
	stars()
	_key = sun(Vector3(-0.5, 0.5, 0), Color("ffe6c0"), 1.5)
	_worlds = planets(sky)
	for i in _worlds.size():
		var a := lerpf(-0.80, 0.80, i / maxf(_worlds.size() - 1, 1.0))
		_worlds[i].position = Vector3(sin(a) * 2900.0, 330.0 + cos(a * 2.0) * 380.0 - 300.0 * (i % 2), -cos(a) * 2900.0)
	stage.add_child(_cabin)
	_cabin.position = INSIDE
	_cabin.setup(self)
	stage.add_child(_ship)
	stage.add_child(_cat)
	_cat.position = INSIDE + Vector3(0, 0, -0.05)
	_cat.rotation.y = PI
	stage.add_child(_glove)
	_glove.setup()
	_glove.position = INSIDE + Cabin.BENCH + Vector3(-0.42, 0.58, 0.0)
	_glove.rotation = Vector3(-0.10, 0.16, 0)
	_glove.scale = Vector3.ONE * 0.72
	for i in 7:
		var lying := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.72), INSIDE + Cabin.slot(i))
		_glove.starts.append(_glove.transform.affine_inverse() * lying)
	_cat.left_arm().add_child(_worn)
	_worn.setup()
	_worn.scale = Vector3.ONE * 0.52
	_worn.position = Vector3(-0.05, -0.50, 0)
	_worn.rotation = Vector3(0, 0, PI)
	_hole = hole(HOLE)
	_swallow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_swallow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/SwallowShader.gdshader")
	_swallow.material = mat
	_swallow.hide()
	add_child(_swallow)

	veil = 1.0
	Sound.music("wonder", 1.0)
	words(0.8, "Bảy huy hiệu, từ bảy thế giới.", 3.0)
	for i in 7:
		sound(FIT + i * STEP - 0.35, "whoosh", -9.0, 1.3)
		cue(FIT + i * STEP + 0.42, func() -> void:
			Sound.play("core_note", 0.0, Fishing.SCALE[i])
			Sound.play("ui_click"))
	words(FIT + 0.2, "Mỗi huy hiệu có một chỗ trên chiếc găng sờn của bà.", 4.4)
	sound(READY - 1.3, "shine")
	words(READY - 1.0, "Chú mèo đeo găng vào, và đưa tay lên.", 3.0)
	cue(READY, func() -> void:
		waiting = true
		Sound.duck(0.4, 600.0))


func _press(event: InputEvent) -> void:
	if snapped:
		if event.is_action_pressed("jump") and t > READY + 2.0 and t < READY + THANKS:
			t = READY + THANKS  # bỏ qua cảnh hố đen
		elif t > READY + THANKS + 2.0:
			close()
	elif waiting:
		if event.is_action_pressed("interact") or event is InputEventMouseButton:
			_snap()
		elif event.is_action_pressed("pause"):
			close()
	elif event.is_action_pressed("jump") or event.is_action_pressed("pause") or event.is_action_pressed("interact"):
		t = maxf(t, READY - 0.01)
		_cues = _cues.filter(func(c: Array) -> bool: return c[0] >= READY)


func _snap() -> void:
	snapped = true
	waiting = false
	t = READY
	Sound._duck_left = 0.0
	Sound.music("", 0.12)
	say("", 0.0)
	ask("")
	var b := READY + BANG
	cue(b, func() -> void:
		Sound.play("snap", 4.0)
		Sound.play("snap_dry")
		flash(0.55))
	sound(b + 0.45, "alarm")
	sound(b + 0.8, "seen")
	sound(b + CUT + 0.5, "hole_big", 3.0)
	sound(b + CUT + 2.2, "riser", -3.0)
	sound(b + CUT + 2.6, "cat_dizzy")
	sound(b + CUT + 5.0, "whoosh", 3.0, 0.7)
	sound(READY + BLACK, "impact", 3.0)
	cue(READY + THANKS, func() -> void:
		Sound.music("thanks", 1.5)
		Sound.play("crowd", -4.0)
		title(UiKit.game_name(), "Cảm ơn bạn đã chơi", 5.0))
	length = READY + THANKS + 7.0


func _play(_delta: float) -> void:
	var s := t - READY
	var outside := snapped and s >= BANG + CUT
	var fitting := t < READY - 1.2
	_cabin.visible = not outside
	_cat.visible = not outside
	_ship.visible = outside
	_glove.visible = fitting
	_worn.visible = not fitting
	hint = "Space: bỏ qua" if t < READY or snapped and t < READY + THANKS and s > 2.0 else ""
	_key.light_energy = 1.5 if outside else 0.35
	for w in _worlds:
		w.rotation.y = t * 0.04
	if outside:
		_outside(s - BANG - CUT, s)
		return
	set_ambient(Color(0.17, 0.17, 0.25))
	Sound.keep("engine_idle", 0.5)
	if fitting:
		_fit()
	else:
		_raise(s)


## Găng dựng trên bàn, chú mèo đứng sau bàn nhấc từng huy hiệu từ hộp lắp vào ổ.
func _fit() -> void:
	veil = 1.0 - ease_in(0.1, 1.5)
	var set_in := 0
	var busy := 0.0
	for i in 7:
		var k := (t - FIT - i * STEP + 0.5) / 0.9
		_glove.place(i, k)
		set_in += int(k >= 1.0)
		busy = maxf(busy, sin(clampf(k, 0.0, 1.0) * PI))
	_glove.glow = 0.3 + set_in * 0.12 + 1.6 * exp(-fposmod(t - FIT - 0.42, STEP) * 5.0) * float(set_in > 0)
	_glove.pose()
	# Tay trái của chú (bên phải màn hình) đưa theo huy hiệu.
	_cat.pose(Vector3(0.55 + busy * 0.75, 0, -0.10 + busy * 0.35), Vector3(0.75, 0, -0.12))
	var near := ease_in(1.6, 3.6)
	var close := ease_in(4.0, 11.4)
	look(INSIDE + Vector3(lerpf(1.9, 0.25, near), lerpf(2.25, 1.85, near), lerpf(4.4, 3.35 - close * 0.55, near)), INSIDE + Vector3(lerpf(0.0, 0.06, near), lerpf(1.45, 1.42, near), lerpf(-0.5, 0.6, near)), lerpf(52.0, 44.0, near))


## Đeo găng, giơ tay lên và đứng chờ; rồi búng.
func _raise(s: float) -> void:
	for i in 7:
		_worn.place(i, 1.0)
	var up := smoothstep(-1.2, -0.3, s)
	var bang := s - BANG if snapped else -1.0
	var clicked := smoothstep(0.0, 0.07, bang)
	_worn.pinch = lerpf(0.92 * up, 0.35, clicked)
	_worn.glow = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.004) + 9.0 * exp(-maxf(bang, 0.0) * 2.2) * clicked
	_worn.pose()
	_cat.pose(Vector3(2.80 * up, 0, -0.42), Vector3(0, 0, 0.2))
	# Búng xong: đèn trong khoang chớp tắt, tàu rung.
	var after := smoothstep(0.25, 0.8, bang)
	for i in _cabin.lights.size():
		var home: float = [2.6, 1.0, 0.8][i]
		_cabin.lights[i].light_energy = home * lerpf(1.0, 0.45 + 0.35 * signf(sin(t * 31.0)), after)
	shake = 5.0 * exp(-maxf(bang, 0.0) * 6.0) * clicked + 2.0 * after
	look(INSIDE + Vector3(0.95, 1.80, 3.6), INSIDE + Vector3(0.22, 1.72, -0.4), 44.0)
	if waiting:
		Sound.keep("wind_soft", 0.6)
		ask("F: búng tay   ·   Esc: để dành")


## Toàn cảnh: hố đen mở ngay trước mũi tàu, chỉ hút con tàu, rồi lớn dần nuốt cả màn hình. o: giây tính từ lúc ra ngoài.
func _outside(o: float, s: float) -> void:
	set_ambient(Color(0.36, 0.38, 0.54))
	var grow := smoothstep(0.7, 5.6, o)
	set_hole(_hole, lerpf(0.6, 24.0, grow), smoothstep(0.5, 1.2, o))
	var pull := clampf((o - 2.6) / 3.0, 0.0, 1.0)
	var ship_at := Vector3(lerpf(-20.0, -7.0, smoothstep(0.0, 3.4, o)), sin(o) * 0.4, 0)
	_ship.position = ship_at.lerp(HOLE, pull * pull) + Vector3(sin(t * 33.0), cos(t * 27.0), 0) * 0.12 * grow
	_ship.basis = Basis.looking_at((HOLE - ship_at).normalized(), Vector3.UP) * Basis(Vector3.FORWARD, pull * pull * 5.0)
	_ship.scale = Vector3.ONE * maxf(1.0 - pull * pull * pull, 0.01)
	_ship.power = 0.55 + 0.45 * smoothstep(1.2, 2.4, o)
	shake = smoothstep(0.6, 4.0, o) * 4.0
	var loud := float(s < BLACK)
	Sound.keep("engine", 0.7 * (1.0 - pull), 1.0 + 0.4 * grow)
	Sound.keep("quake", smoothstep(0.6, 3.0, o) * loud)
	Sound.keep("wind_hard", smoothstep(1.5, 4.0, o) * loud)
	var push := smoothstep(2.5, 6.5, o)
	look(Vector3(2, 9, 52).lerp(Vector3(14, 6, 38), push), Vector3(5, 3.0, 0).lerp(HOLE, push), 50.0)
	var gulp := smoothstep(3.8, 6.9, o)
	_swallow.visible = gulp > 0.0
	_swallow.material.set_shader_parameter("amount", gulp)
	var at := cam.unproject_position(AT + HOLE) / Vector2(maxf(_view.size.x, 1.0), maxf(_view.size.y, 1.0)) if gulp > 0.0 else Vector2(0.5, 0.5)
	_swallow.material.set_shader_parameter("heart", at.lerp(Vector2(0.5, 0.5), gulp))
	veil_color = Color.BLACK
	veil = float(s >= BLACK)
