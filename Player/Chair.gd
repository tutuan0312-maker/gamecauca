class_name Chair
extends Node3D
## Chiếc ghế xếp cất trong nhẫn: lấy ra, chú mèo ngồi xuống và đeo kính râm. Bấm phím đi hoặc nhảy là đứng dậy, ghế tự bay về nhẫn.
## Vẫn câu cá được khi đang ngồi.

const AT := Vector3(0, 0, 0.02)  ## chỗ đặt ghế so với chân mèo

var used := false       ## đang ngồi, hoặc đang lấy ghế ra để ngồi
var out := 0.0          ## 0 = trong nhẫn, 1 = đã đặt xuống đất
var sit := 0.0          ## 0 = đứng, 1 = ngồi hẳn
var shades := 0.0       ## 0 = chưa đeo kính, 1 = đeo xong

var _player: Player
var _held := false      ## phím đi được giữ từ trước khi ngồi thì chưa tính là muốn đứng dậy
var _spot := Transform3D()
var _hole: MeshInstance3D


func setup(player: Player) -> void:
	_player = player
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Film.piece(self, _model())
	var ring := TorusMesh.new()
	ring.inner_radius = 0.62
	ring.outer_radius = 0.72
	ring.rings = 28
	ring.ring_segments = 6
	_hole = MeshInstance3D.new()
	_hole.mesh = ring
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("9a6bff")
	glow.disable_fog = true
	_hole.material_override = glow
	add_child(_hole)
	hide()


func toggle() -> void:
	if used:
		leave()
		return
	var p := _player
	if p.perch.used:
		p.perch.leave()
		return
	if p.piloting or p.carried or p.stun > 0.0 or p.fishing.busy() or p.vitals and p.vitals.dead:
		return
	if p.no_fly or p.planet.secret.active:
		p.say("Đang trong thử thách, chưa ngồi nghỉ được")
	elif p.mode != Player.Mode.WALK or not p.is_on_floor():
		p.say("Hãy đáp xuống đất rồi mới lấy ghế ra")
	elif p.get_floor_normal().dot(p.up_direction) < 0.86:
		p.say("Chỗ này dốc quá, ghế đứng không vững")
	else:
		p.face_ahead()
		used = true
		_held = true
		out = 0.0
		Sound.play("ship_grow", -7.0, 1.7)


func leave() -> void:
	if not used:
		return
	used = false
	Sound.play("ship_grow", -10.0, 2.1)


## Gọi mỗi nhịp vật lý, `input`: phím đi đang bấm. Trả về true nếu còn ngồi (phím đi chưa có tác dụng).
func stay(input: Vector2) -> bool:
	if not used:
		return false
	if input == Vector2.ZERO:
		_held = false
	var p := _player
	var bothered := p.stun > 0.0 or p.no_fly or p.mode != Player.Mode.WALK or p.push.length() > 6.0 or p.vitals and p.vitals.dead
	var going := not p.fishing.busy() and (input != Vector2.ZERO and not _held or Input.is_action_just_pressed("jump") and not p.fishing.resting())
	if bothered or going:
		leave()
	return used


func _process(delta: float) -> void:
	if _player == null:
		return
	var before := shades
	if used:
		out = minf(out + delta / 0.55, 1.0)
		sit = minf(sit + delta / 0.4, 1.0) if out >= 1.0 else 0.0
		shades = minf(shades + delta / 0.6, 1.0) if sit >= 1.0 else 0.0
		if before == 0.0 and shades > 0.0:
			Sound.play("ui_wear")
	else:
		shades = maxf(shades - delta / 0.15, 0.0)
		sit = maxf(sit - delta / 0.15, 0.0)
		out = maxf(out - delta / 0.40, 0.0)
	var body := _player.body
	body.sit = smoothstep(0.0, 1.0, sit)
	body.shades = shades
	body.offer = float(used and out < 1.0)
	if _player.game:
		_player.game.events.fx.levels.shades = smoothstep(0.35, 0.8, shades) * float(_player.first_person)
	visible = out > 0.0
	if not visible:
		return
	if used:
		_spot = Transform3D(body.global_basis.orthonormalized(), _player.get_global_transform_interpolated().origin) * Transform3D(Basis(), AT)
	var k := smoothstep(0.0, 1.0, out)
	var hand := body.ring_point()
	var turn := Basis(Vector3.UP, (1.0 - k) * TAU)
	global_transform = Transform3D((_spot.basis * turn).scaled_local(Vector3.ONE * maxf(k, 0.01)), hand.lerp(_spot.origin, k))
	_hole.visible = out < 1.0
	_hole.scale = Vector3.ONE * (0.4 + 1.4 * sin(out * PI))


## Ghế xếp đi biển: khung gỗ, vải sọc. Lưng ghế lùi ra sau để chừa chỗ cho hai ống tên lửa.
func _model() -> LowPoly:
	var lp := LowPoly.new(71)
	lp.grad = 0.10
	var wood := "b9824f"
	var dark := "8a5a34"
	for s: float in [-1.0, 1.0]:
		var x := s * 0.40
		lp.tube([Vector3(x, 0.0, -0.30), Vector3(x, 0.54, -0.26)], 0.032, 0.030, 6, wood)
		lp.tube([Vector3(x, 0.0, 0.60), Vector3(x, 0.54, 0.66), Vector3(x, 1.30, 0.80)], 0.034, 0.030, 6, wood)
		lp.box(Vector3(x, 0.55, 0.18), Vector3(0.10, 0.04, 0.98), dark)
		lp.tube([Vector3(x, 0.22, -0.30), Vector3(x, 0.20, 0.62)], 0.028, 0.028, 6, dark)
	lp.tube([Vector3(-0.40, 0.22, -0.28), Vector3(0.40, 0.22, -0.28)], 0.028, 0.028, 6, dark)
	lp.tube([Vector3(-0.40, 1.26, 0.79), Vector3(0.40, 1.26, 0.79)], 0.028, 0.028, 6, dark)
	for i in 7:
		var cloth := "f6efe0" if i % 2 == 0 else "2f9fb8"
		var x := (i - 3) * 0.107
		lp.box(Vector3(x, 0.215, -0.03), Vector3(0.107, 0.025, 0.50), cloth)
		_back(lp, x, Color(cloth))
	# Quả dừa cắm ống hút trên tay ghế trái.
	lp.blob(Vector3(-0.42, 0.64, -0.18), Vector3(0.075, 0.075, 0.075), "6b4a30", 0.03, 8, 6)
	lp.blob(Vector3(-0.42, 0.695, -0.18), Vector3(0.050, 0.018, 0.050), "f8f4e8", 0.0, 8, 4)
	lp.tube([Vector3(-0.42, 0.68, -0.18), Vector3(-0.40, 0.82, -0.15), Vector3(-0.36, 0.85, -0.12)], 0.010, 0.010, 5, "ff6f8a")
	return lp


## Một dải vải lưng ghế, ngả ra sau, nhìn được từ cả hai phía.
func _back(lp: LowPoly, x: float, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var z := side * 0.012
		var a := Vector3(x - 0.0535, 0.34, 0.645 + z)
		var b := Vector3(x + 0.0535, 0.34, 0.645 + z)
		var c := Vector3(x + 0.0535, 1.25, 0.785 + z)
		var d := Vector3(x - 0.0535, 1.25, 0.785 + z)
		var inside := Vector3(x, 0.84, 0.72 - side * 0.5)
		lp.tri(a, b, c, color, inside)
		lp.tri(a, c, d, color, inside)
