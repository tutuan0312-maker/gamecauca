class_name Intro
extends Film
## Phim mở đầu: tay câu lừng danh của hành tinh Mèo, khung ảnh còn trống, chuyến tàu đi tìm con cá cuối cùng
## và hố đen nuốt cả con tàu. Hết phim, chú mở mắt ra ở Verdant (Clips.wake).

const HOME := 6.5      ## mốc giờ của từng cảnh
const FRAME := 14.0
const FLY := 19.0
const SPOT := Vector3(-0.95, 0, -0.75)  ## chỗ chú mèo đứng trong phòng

var _planet := Node3D.new()
var _room := CatRoom.new()
var _cat := CatModel.new()
var _ship := ShipModel.new()
var _hole: MeshInstance3D
var _dish: Node3D
var _junk := Node3D.new()


func _build() -> void:
	length = FLY + 14.2
	stars()
	sun(Vector3(-0.5, -0.7, 0), Color("fff0d8"), 1.6)
	_cat_planet()
	stage.add_child(_room)
	_room.position = Vector3(300, 0, 0)
	_room.setup(self)
	stage.add_child(_cat)
	stage.add_child(_ship)
	_debris()
	_hole = hole(Vector3.ZERO)
	veil = 1.0
	Sound.music("home", 0.6)
	words(1.0, "Rất xa nơi này có hành tinh Mèo, nơi ai cũng mê câu cá.", 5.0)
	words(HOME + 0.6, "Ở đó có một tay câu lừng danh.", 3.2)
	words(HOME + 4.2, "Chưa con cá nào chú không câu được.", 3.4)
	for i in 5:
		sound(HOME + 0.7 + i * 1.05, "shutter", -8.0)
	words(FRAME + 0.5, "Vậy mà trên tường vẫn còn một khung ảnh trống bà để lại.", 4.0)
	sound(FRAME + 2.4, "cat_meow")
	cue(FRAME, func() -> void: Sound.music("night", 2.0))
	cue(FLY, func() -> void: Sound.music("space", 0.8))
	sound(FLY, "launch", -6.0)
	words(FLY + 0.8, "Thế là chú lái tàu lên đường, tìm con cá cho khung ảnh ấy.", 4.2)
	cue(FLY + 4.6, func() -> void: Sound.music("", 1.0))
	sound(FLY + 4.8, "noise_low")
	sound(FLY + 5.4, "alarm")
	sound(FLY + 5.6, "hole_big", 2.0)
	sound(FLY + 6.6, "alarm")
	words(FLY + 6.0, "Giữa đường, vũ trụ bỗng há miệng.", 3.8)
	sound(FLY + 8.4, "cat_meow", 0.0, 1.25)
	sound(FLY + 9.6, "cat_dizzy")
	sound(FLY + 11.6, "whoosh", 3.0, 0.8)
	sound(FLY + 12.4, "impact")


## Hành tinh hình mặt mèo: hai ngọn núi làm tai, hai hồ nước làm mắt, nhà nhỏ sáng đèn.
func _cat_planet() -> void:
	stage.add_child(_planet)
	var lp := LowPoly.new(71)
	lp.grad = 0.10
	lp.blob(Vector3.ZERO, Vector3(5.2, 4.8, 5.0), "e8a05c", 0.012, 34, 22)
	for s: float in [-1.0, 1.0]:
		lp.cone(Vector3(s * 3.0, 2.9, 0), 1.75, 0.0, 3.6, 9, "e8a05c")
		lp.cone(Vector3(s * 2.96, 3.1, 0.62), 1.15, 0.0, 2.7, 7, "f4b9a4")
		lp.blob(Vector3(s * 1.55, -1.45, 4.05), Vector3(1.75, 1.15, 0.95), "fbeedd", 0.02, 14, 8)
		for y: float in [-1.0, -1.5, -2.0]:
			lp.tube([Vector3(s * 2.9, y, 4.1), Vector3(s * 6.4, y + (y + 1.5) * 1.2, 4.0)], 0.05, 0.015, 4, "ffffff")
	lp.blob(Vector3(0, -0.75, 4.95), Vector3(0.42, 0.28, 0.24), "d8707f", 0.0, 9, 5)
	for k in 3:
		lp.blob(Vector3(0, 3.4 - k * 0.75, 3.2 + k * 0.55), Vector3(1.5 - k * 0.3, 0.20, 0.5), "c86e33", 0.0, 10, 5)
	mesh(lp, Vector3.ZERO, 0.0, _planet)
	var eyes := LowPoly.new(72)
	for s: float in [-1.0, 1.0]:
		eyes.glow = 0.55
		eyes.blob(Vector3(s * 1.95, 0.75, 4.22), Vector3(0.78, 0.95, 0.35), "58c8d8", 0.0, 14, 8)
		eyes.glow = 0.0
		eyes.blob(Vector3(s * 1.90, 0.75, 4.50), Vector3(0.24, 0.72, 0.16), "1c1a30", 0.0, 10, 7)
		eyes.glow = 1.0
		eyes.blob(Vector3(s * 1.90 - 0.22, 1.15, 4.62), Vector3(0.14, 0.16, 0.08), "ffffff", 0.0, 7, 5)
	mesh(eyes, Vector3.ZERO, 0.0, _planet)
	# Nhà, cây nhỏ xíu rải quanh mặt.
	var town := LowPoly.new(73)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 46:
		var a := rng.randf_range(-1.25, 1.25)
		var d := Vector3(sin(a), rng.randf_range(-0.65, 0.95), cos(a) * 0.55).normalized()
		var at := d * Vector3(5.15, 4.75, 4.95)
		if at.z > 3.2 and absf(at.x) < 3.4 and at.y < 2.2:
			continue
		var home := LowPoly.new(80 + i)
		if i % 3 == 0:
			home.cone(Vector3.ZERO, 0.20, 0.0, 0.55, 5, "5f9a5a")
		else:
			home.box(Vector3(0, 0.12, 0), Vector3(0.30, 0.26, 0.26), "f4ead2")
			home.cone(Vector3(0, 0.25, 0), 0.26, 0.0, 0.22, 4, ["c0453a", "3f8f8a", "6a5fa8"][i % 3])
			home.glow = 1.0
			home.box(Vector3(0, 0.12, 0.135), Vector3(0.09, 0.10, 0.02), "ffd880")
		var turn := Basis(Quaternion(Vector3.UP, d))
		for k in home.verts.size():
			town.verts.append(turn * home.verts[k] + at)
			town.norms.append(turn * home.norms[k])
			town.cols.append(home.cols[k])
	mesh(town, Vector3.ZERO, 0.0, _planet)
	_dish = FishModel.create({id = "phim_trang", form = "moon", body = "fff2c0", belly = "fffbe8", fin = "f0d890"})
	_dish.scale = Vector3.ONE * 2.2
	stage.add_child(_dish)


func _play(_delta: float) -> void:
	_cat.pose()
	_planet.visible = t < HOME or t >= FLY
	_dish.visible = t < HOME
	_room.visible = t >= HOME and t < FLY
	_cat.visible = t >= FRAME and t < FLY
	_ship.visible = t >= FLY
	_junk.visible = _ship.visible
	set_hole(_hole, 1.0, 0.0)
	env.glow_intensity = 0.7
	var home := _room.position
	if t < HOME:
		veil_color = Color.BLACK
		veil = 1.0 - ease_in(0.2, 1.6) + ease_in(HOME - 0.7, HOME)
		_planet.rotation = Vector3(0.04, sin(t * 0.35) * 0.16 - 0.10, sin(t * 0.8) * 0.02)
		_dish.position = Vector3(cos(t * 0.16 + 0.5) * 11.0, 4.6, -3.0)
		_dish.rotation = Vector3(0, 1.7, 0.15)
		look(Vector3(1.5, 1.0, lerpf(30.0, 19.0, ease_in(0.0, HOME))), Vector3(0, 0.9, 0), 36.0)
		return
	set_ambient(Color(0.14, 0.13, 0.20))
	if t < FRAME:
		# Lướt dọc bức tường ảnh.
		veil = 1.0 - ease_in(HOME, HOME + 0.8)
		var k := ease_in(HOME, FRAME + 1.0)
		look(home + Vector3(lerpf(-3.0, 0.6, k), 1.95, lerpf(-0.35, 0.25, k)), home + Vector3(lerpf(-3.3, 0.35, k), 2.05, -2.4), 48.0)
	elif t < FLY:
		veil = ease_in(FLY - 0.5, FLY)
		# Nhìn khung trống, rồi ngoái lại nhìn người xem.
		_stand(home + SPOT, Vector3(0.05, 0, -2.4))
		_cat.rotation.y -= 2.55 * ease_in(FRAME + 1.9, FRAME + 2.6)
		var k := ease_in(FRAME, FLY)
		look(home + Vector3(lerpf(1.45, 1.05, k), 1.95, lerpf(2.3, 1.7, k)), home + Vector3(-0.32, 1.72, -2.4), 42.0)
	else:
		_swallowed(t - FLY)


func _stand(at: Vector3, face: Vector3) -> void:
	_cat.position = at
	_cat.scale = Vector3.ONE
	var way := _room.position + face - at
	_cat.rotation = Vector3(0, atan2(-way.x, -way.z), 0)


## Thiên thạch trôi quanh, để thấy tàu nhỏ bé và hố đen kéo mọi thứ vào.
func _debris() -> void:
	stage.add_child(_junk)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 40:
		var lp := LowPoly.new(200 + i % 6)
		lp.grad = 0.15
		lp.blob(Vector3.ZERO, Vector3(1.0, 0.75, 0.85), ["6f6a80", "857a72", "5b6078"][i % 3], 0.25, 7, 5)
		var rock := mesh(lp, Vector3(rng.randf_range(-70, 90), rng.randf_range(-26, 34), rng.randf_range(-90, 10)), 0.0, _junk)
		rock.scale = Vector3.ONE * rng.randf_range(0.4, 2.6)
		rock.set_meta("home", rock.position)
		rock.set_meta("size", rock.scale.x)


## Toàn cảnh: con tàu bay qua vũ trụ, hố đen mở ra trước mũi, tàu vùng vẫy rồi bị cuốn vào.
func _swallowed(s: float) -> void:
	set_ambient(Color(0.34, 0.36, 0.52))
	var heart := Vector3(46, 7, -46)
	var wide := smoothstep(6.0, 10.0, s)
	set_hole(_hole, lerpf(1.0, 34.0, wide) * (1.0 + 0.02 * sin(t * 9.0)), smoothstep(5.4, 6.8, s))
	_hole.position = heart
	# Hành tinh Mèo lùi lại phía sau.
	_planet.position = Vector3(-62, 14, -95)
	_planet.scale = Vector3.ONE * 2.6
	_planet.rotation = Vector3(0.05, 0.35, 0.04)
	# Tàu bay sang phải, khựng lại, rồi bị kéo xoáy vào tâm.
	var cruise := Vector3(lerpf(-42.0, 2.0, 1.0 - pow(1.0 - clampf(s / 7.5, 0.0, 1.0), 1.6)), sin(s * 0.9) * 0.7, 0.0)
	var pull := clampf((s - 7.6) / 5.2, 0.0, 1.0)
	var e := pull * pull * (3.0 - 2.0 * pull)
	var off := cruise - heart
	# Vòng xuống dưới rồi xoáy quanh hố, càng gần càng nhanh.
	var axis := Vector3(0.1, 0.2, 1.0).normalized()
	var at := heart + off.rotated(axis, e * e * 6.0) * (1.0 - e)
	var next := heart + off.rotated(axis, (e + 0.01) * (e + 0.01) * 6.0) * (0.99 - e)
	var way := Vector3.RIGHT if pull <= 0.0 else (next - at).normalized()
	var fight := smoothstep(6.6, 7.6, s) * (1.0 - pull)
	_ship.position = at + Vector3(sin(t * 33.0), cos(t * 27.0), 0) * 0.14 * smoothstep(5.6, 7.6, s)
	var nose := Vector3.RIGHT.slerp(Vector3(0.55, 0.25, 0.8).normalized(), fight) if pull <= 0.0 else way
	var want := Basis.looking_at(nose, Vector3.UP if absf(nose.y) < 0.95 else Vector3.BACK)
	_ship.basis = _ship.basis.orthonormalized().slerp(want, 0.08) * Basis.IDENTITY
	_ship.rotate_object_local(Vector3.FORWARD, sin(t * 2.0) * 0.004 + pull * 0.10)
	_ship.scale = Vector3.ONE * maxf(1.0 - e * e, 0.02)
	_ship.power = lerpf(0.55, 1.0, fight) * (1.0 - smoothstep(0.5, 0.9, pull))
	Sound.keep("engine", 0.8 * (1.0 - pull), lerpf(1.0, 1.5, fight))
	Sound.keep("quake", smoothstep(5.0, 8.0, s))
	Sound.keep("hole_hum", smoothstep(5.6, 9.0, s), lerpf(1.0, 0.7, pull))
	for rock: Node3D in _junk.get_children():
		var home: Vector3 = rock.get_meta("home")
		var near := smoothstep(6.0, 13.5, s + 40.0 / maxf(home.distance_to(heart), 8.0) - 1.0)
		rock.position = heart + (home - heart).rotated(Vector3.BACK, -near * 2.4) * (1.0 - near * near)
		rock.scale = Vector3.ONE * maxf(float(rock.get_meta("size")) * (1.0 - near), 0.01)
		rock.rotation = home * 0.1 + Vector3.ONE * s * 0.3
	shake = smoothstep(5.4, 9.0, s) * 2.6
	# Mở đầu bay cạnh tàu, rồi máy quay lùi xa ra thành toàn cảnh.
	var back := smoothstep(2.2, 6.6, s)
	var close := cruise + Vector3(-7.0, 3.4, 15.0)
	look(close.lerp(Vector3(4, 14, 74), back), (cruise + Vector3(2.0, 2.0, 0)).lerp(Vector3(16, 4, -24), back), lerpf(44.0, 50.0, back), 0.02 * sin(s * 0.8))
	veil = 1.0 - smoothstep(0.0, 0.7, s) + smoothstep(12.6, 13.8, s)
