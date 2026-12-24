class_name Film
extends FilmFrame
## Một đoạn phim có sân khấu 3D riêng, chiếu đè lên game trong lúc game dừng.
## Lớp con dựng cảnh ở _build(), xếp việc theo giờ bằng cue() và chỉnh cảnh từng khung hình ở _play().

signal over

const AT := Vector3(0, 5000, 0)  ## đặt sân khấu xa gốc toạ độ để không dính bóng tối của hành tinh

static var on := true         ## bài kiểm tra tắt phim đi, bài nào cần thì tự bật

var t := 0.0
var length := 10.0
var stage := Node3D.new()
var cam := Camera3D.new()
var env := Environment.new()
var shake := 0.0
var waiting := false          ## đứng chờ người xem quyết định, giờ không trôi
var done := false

var _cues: Array[Array] = []
var _view := SubViewport.new()
var _was_paused := false
var _was_mouse := Input.MOUSE_MODE_CAPTURED


## Chiếu một phim. Xong thì phim tự biến mất và phát tín hiệu over.
static func show_on(home: Node, film: Film) -> Film:
	home.add_child(film)
	return film


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 50
	var holder := SubViewportContainer.new()
	holder.stretch = true
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(holder)
	_view.own_world_3d = true
	Settings.dress_view(_view)
	if Settings.edges > 0:
		_view.msaa_3d = Viewport.MSAA_4X
	holder.add_child(_view)
	_view.add_child(stage)
	stage.position = AT
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("04060f")
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.5
	env.glow_intensity = 0.7
	env.glow_hdr_threshold = 1.1
	Settings.dress_air(env)
	cam.environment = env
	cam.far = 20000.0
	stage.add_child(cam)
	hint = "Space: bỏ qua"
	_was_paused = get_tree().paused
	_was_mouse = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	get_viewport().disable_3d = true
	Sound.stage(true)
	set_ambient(Color(0.5, 0.58, 0.68))
	_build()
	super()


## Lớp con dựng cảnh ở đây.
func _build() -> void:
	pass


func _play(_delta: float) -> void:
	pass


## Làm một việc khi phim chạy tới giây thứ `when`.
func cue(when: float, what: Callable) -> void:
	_cues.append([when, what])


func sound(when: float, id: String, db := 0.0, pitch := 1.0) -> void:
	cue(when, func() -> void: Sound.play(id, db, pitch))


func words(when: float, text: String, time := 4.0) -> void:
	cue(when, func() -> void: say(text, time))


## Đặt máy quay ở `from`, nhìn về `to` (toạ độ sân khấu).
func look(from: Vector3, to: Vector3, fov := 45.0, roll := 0.0) -> void:
	var tilt := Vector3(sin(t * 31.0) + sin(t * 47.0), sin(t * 37.0) + sin(t * 53.0), sin(t * 29.0)) * 0.006 * shake * Settings.motion()
	cam.transform = Transform3D(Basis.looking_at(to - from, Vector3.UP) * Basis.from_euler(tilt + Vector3(0, 0, roll)), from)
	cam.fov = fov


## 0 -> 1 mượt trong khoảng giây a..b của phim.
func ease_in(a: float, b: float) -> float:
	return smoothstep(a, b, t)


func set_ambient(color: Color) -> void:
	RenderingServer.global_shader_parameter_set("ambient_day", color)


func _process(delta: float) -> void:
	delta = minf(delta, 0.1)
	if not waiting:
		t += delta
	for c in _cues.duplicate():
		if t >= c[0]:
			_cues.erase(c)
			c[1].call()
	_play(delta)
	super(delta)
	if t >= length:
		close()


func skip() -> void:
	close()


func close() -> void:
	if done:
		return
	done = true
	Sound.stage(false)
	set_ambient(Color(0.5, 0.58, 0.68))
	get_viewport().disable_3d = false
	get_tree().paused = _was_paused
	Input.mouse_mode = _was_mouse
	over.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if done or key == null and event is not InputEventMouseButton:
		return
	if key and key.physical_keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo() and t > 0.3:
		_press(event)


func _press(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("pause") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		skip()


# ---------------------------------------------------------------- đồ dùng chung

func mesh(lp: LowPoly, at := Vector3.ZERO, glow := 0.0, home: Node3D = stage) -> MeshInstance3D:
	return piece(home, lp, at, glow)


static func piece(home: Node3D, lp: LowPoly, at := Vector3.ZERO, glow := 0.0) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("glow_color", Color.WHITE)
	mat.set_shader_parameter("glow_energy", glow)
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = mat
	mi.position = at
	home.add_child(mi)
	return mi


func lamp(at: Vector3, color: Color, energy: float, reach := 8.0, shadow := false, home: Node3D = stage) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = shadow and Settings.shadows > 0
	home.add_child(l)
	return l


func sun(turn: Vector3, color: Color, energy: float) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation = turn
	l.light_color = color
	l.light_energy = energy
	stage.add_child(l)
	return l


func stars() -> void:
	var s := MultiMeshInstance3D.new()
	s.set_script(preload("res://SolarSystem/Stars.gd"))
	stage.add_child(s)
	s.call("set_brightness", 1.0)


## Hố đen luôn quay mặt về máy quay. Chỉnh cỡ bằng scale, độ rõ bằng set_hole().
func hole(at: Vector3) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 2.0
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/RingHoleShader.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.material_override = mat
	mi.extra_cull_margin = 3000.0
	mi.position = at
	stage.add_child(mi)
	return mi


func set_hole(h: MeshInstance3D, size: float, amount: float) -> void:
	h.visible = amount > 0.005
	h.scale = Vector3.ONE * maxf(size, 0.01)
	h.material_override.set_shader_parameter("amount", amount)


## Bảy hành tinh thật của thế giới này, mượn hình đã dựng sẵn trong game hoặc ở màn hình chính.
func planets(from: Array) -> Array[Node3D]:
	var list: Array[Node3D] = []
	for far: FarPlanet in from:
		if far.data.id == "cuoi":
			continue
		var copy := Node3D.new()
		for part: MeshInstance3D in far.get_children():
			var twin := MeshInstance3D.new()
			twin.mesh = part.mesh
			twin.material_override = part.material_override.duplicate()
			twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			copy.add_child(twin)
			twin.material_override.set_shader_parameter("sun_pos", AT + Vector3(-2600, 1700, 1500))
			twin.material_override.set_shader_parameter("veil", 0.0)
		copy.set_meta("id", far.data.id)
		stage.add_child(copy)
		list.append(copy)
	return list
