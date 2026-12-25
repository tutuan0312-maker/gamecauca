class_name Site
extends Node3D
## Phần dùng chung của khu khó và kịch bản ẩn: chỗ đặt trên hành tinh, dựng hình, đòn rơi có vòng đỏ báo trước.
## Đòn của con vật (Kraken, rồng) thì đặt _mark.quiet: không có vòng đỏ, chỉ có cảnh báo chung.

var planet: Planet
var game: SolarSystem
var p: Player
var info := {}
var center := Vector3.UP   ## hướng tới tâm khu
var gate := Vector3.RIGHT  ## từ tâm nhìn ra lối vào
var level := 3.0           ## độ cao nền
var inside := false
var lit := 0               ## đã xong mấy phần (đèn, vảy rồng...)
var time := 0.0
var meter := -1.0          ## 0..1: thanh đo riêng của khu; âm là không có
var meter_name := "Tiếng động"
var alarm := ""            ## dòng cảnh báo đang hiện dưới tên khu
var rng := RandomNumberGenerator.new()
var cry := ""             ## tiếng lúc đòn đang rơi
var crash := ""           ## tiếng lúc đòn chạm đất

var _grace := 0.0
var _shake := 0.0
var _shell := {}           ## đòn đang rơi: {t, warn}
var _shell_wait := 2.0
var _mark := WarnMark.new()
var _shot := MeshInstance3D.new()
var _flash := OmniLight3D.new()
var _bolt := -1.0
var _volley: Array[Dictionary] = []  ## các đòn rơi kèm quanh người: {mark, shot, shell, bolt}


## Có hiện thanh trạng thái ở giữa phía trên không.
func showing() -> bool:
	return inside


## Số chấm trên thanh trạng thái.
func pips() -> int:
	return 0


func dangerous() -> bool:
	return inside


## Gắn các phần dùng chung, gọi trong build().
func _add_common() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_mark)
	_shot.top_level = true
	_shot.visible = false
	_shot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shot)
	_flash.omni_range = 30.0
	_flash.light_energy = 0.0
	add_child(_flash)


## Việc chung mỗi khung hình, gọi sau tick().
func _step_common(delta: float) -> void:
	_grace = maxf(_grace - delta, 0.0)
	_shake = maxf(_shake - delta * 1.3, 0.0)
	_fall(delta)
	p.shake = maxf(p.shake, _shake)


func middle() -> Vector3:
	return center * ball()


## Bán kính mặt cầu đi qua nền khu.
func ball() -> float:
	return planet.radius + level


## Bầu trời riêng của khu, EventDirector gọi khi người chơi đang ở trong.
func weather(_sky: SkyController) -> void:
	pass


## Dễ thì chậm hơn, Khó thì nhanh hơn.
func ease_time() -> float:
	return 0.4 + 0.3 * Rules.now().warn


# ---------------------------------------------------------------- đòn đánh

## Trúng một đòn: mất máu, choáng nhẹ, bị hất.
func harm(amount: float, why: String, kick := Vector3.ZERO, stun := 0.25) -> void:
	if _grace > 0.0 or game.vitals.safe() or game.vitals.dead:
		return
	_grace = 0.9
	_shake = 0.8
	p.fishing.cancel()
	p.stun = maxf(p.stun, stun)
	p.velocity += kick
	game.vitals.hurt(amount, why)


## Cứ `every` giây lại có một đòn rơi trúng chỗ người chơi đang đứng, có vòng đỏ báo trước.
## extra: thêm mấy đòn nữa rơi lệch nhịp ở quanh đó, chỗ do aside() chọn.
func bombard(delta: float, every: float, r: float, extra := 0) -> void:
	if not dangerous():
		return
	_shell_wait -= delta
	if _shell.is_empty() and _shell_wait <= 0.0 and p.is_on_floor():
		_shell_wait = every * ease_time()
		_mark.place(p.global_position, r, [p.get_rid()])
		_shell = {t = 0.0, warn = Rules.now().warn}
		for i in extra:
			_send_aside(i, r)


func _send_aside(i: int, r: float) -> void:
	if i == _volley.size():
		var one := {mark = WarnMark.new(), shot = _shot.duplicate(), shell = {}, bolt = -1.0}
		add_child(one.mark)
		add_child(one.shot)
		_volley.append(one)
	var at := aside()
	if at != Vector3.ZERO and _volley[i].shell.is_empty():
		var skip: Array[RID] = [p.get_rid()]
		_volley[i].mark.place(at, r, skip)
		_volley[i].shell = {t = -0.35 * (i + 1), warn = Rules.now().warn}


## Chỗ rơi của một đòn kèm; Vector3.ZERO là bỏ qua.
func aside() -> Vector3:
	return Vector3.ZERO


## Dẹp mọi đòn đang rơi.
func hush() -> void:
	_shell = {}
	_mark.visible = false
	_shot.visible = false
	for v in _volley:
		v.shell = {}
		v.mark.visible = false
		v.shot.visible = false


func _fall(delta: float) -> void:
	_flash.light_energy = maxf(_flash.light_energy - delta * 40.0, 0.0)
	_drop_shell(delta)
	# Các đòn kèm dùng lại đúng hình rơi và cú chạm đất của đòn chính.
	var main := [_mark, _shot, _shell, _bolt]
	for v in _volley:
		_mark = v.mark
		_shot = v.shot
		_shell = v.shell
		_bolt = v.bolt
		_drop_shell(delta)
		v.shell = _shell
		v.bolt = _bolt
	_mark = main[0]
	_shot = main[1]
	_shell = main[2]
	_bolt = main[3]


func _drop_shell(delta: float) -> void:
	_bolt -= delta
	if _shell.is_empty():
		_shot.visible = _bolt > 0.0
		return
	_shell.t += delta
	var k: float = _shell.t / _shell.warn
	_mark.fill(k)
	if cry != "" and not _shell.has("cried") and _shell.t > _shell.warn - 0.75:
		_shell.cried = true
		Sound.at(cry, _mark.center)
	var up := _mark.center.normalized()
	fall_look(clampf((_shell.t - _shell.warn + 0.45) / 0.45, 0.0, 1.0), up)
	if k < 1.0:
		return
	_shell = {}
	_mark.visible = false
	_flash.position = _mark.center + up * 3.0
	if crash != "":
		Sound.at(crash, _mark.center)
	if _mark.covers(p.global_position):
		var out := p.global_position - _mark.center
		out -= up * out.dot(up)
		landed(true, out.normalized() if out.length() > 0.1 else p._facing)
	else:
		landed(false, Vector3.ZERO)


## Hình của thứ đang rơi: k từ 0 tới 1 trong lúc rơi. Mặc định thả _shot từ trên cao xuống.
func fall_look(k: float, up: Vector3) -> void:
	_shot.visible = k > 0.0
	if _shot.visible:
		_shot.global_transform = Transform3D(upright(_mark.center, time * 3.0).basis, _mark.center + up * 24.0 * (1.0 - k * k))


## Đòn vừa chạm đất.
func landed(_hit: bool, _out: Vector3) -> void:
	pass


# ---------------------------------------------------------------- dựng hình

## Điểm cách tâm `r` mét, góc `a` tính từ lối vào, cao hơn nền `h` mét. h = INF: nằm đúng trên mặt đất.
func spot(a: float, r: float, h := INF) -> Vector3:
	var d := (center + gate.rotated(center, a) * r / ball()).normalized()
	return d * (planet.floor_radius(d) if h == INF else ball() + h)


## Như spot() nhưng góc tính bằng độ, dùng với các bảng vị trí.
func at_deg(polar_deg: Vector2, h := INF) -> Vector3:
	return spot(deg_to_rad(polar_deg.x), polar_deg.y, h)


## Đường xoắn ốc từ ngoài vào: mỗi điểm cách điểm trước `step` mét, vào gần tâm dần theo tỉ lệ `shrink`.
static func spiral(from: float, to: float, shrink: float, step: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var at := Vector2(0.0, from)
	while at.y > to:
		out.append(at)
		at += Vector2(step / at.y, -shrink * step)
	return out


## Góc và khoảng cách tới tâm của một điểm.
func polar(pos: Vector3) -> Vector2:
	var d := pos.normalized()
	var flat := d - center * d.dot(center)
	return Vector2(gate.signed_angle_to(flat, center), d.distance_to(center) * ball())


## Cách tâm bao nhiêu mét, đo cùng kiểu với spot(): polar() đo dây cung nên ở xa tâm hụt đi chừng một mét.
func reach(pos: Vector3) -> float:
	var d := pos.normalized()
	return (d / maxf(d.dot(center), 0.01) - center).length() * ball()


func high(pos: Vector3) -> float:
	return pos.length() - ball()


func upright(at: Vector3, yaw := 0.0) -> Transform3D:
	var up := at.normalized()
	var f := up.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(up, yaw)
	return Transform3D(Basis.looking_at(f, up), at)


func _mesh(lp: LowPoly, parent: Node3D, own := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = AnimalForms.material().duplicate() if own else AnimalForms.material()
	parent.add_child(mi)
	return mi


## Vật cứng đứng lên được.
func solid(lp: LowPoly, at: Transform3D, mat: Material = null) -> MeshInstance3D:
	var mi := _mesh(lp, self)
	mi.transform = at
	if mat:
		mi.material_override = mat
	var body := StaticBody3D.new()
	body.collision_layer = 3
	body.set_meta("step", "metal" if planet.planet_id == "tau" else "stone")
	var col := CollisionShape3D.new()
	var s := ConcavePolygonShape3D.new()
	s.set_faces(lp.verts)
	s.backface_collision = true
	col.shape = s
	body.add_child(col)
	mi.add_child(body)
	return mi


## Đĩa tròn ôm theo độ cong hành tinh, dùng cho mặt nước và dung nham. UV2.x: 0 ở tâm, 1 ở mép.
func disc(r: float, h: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 9:
		for i in 41:
			var at := spot(TAU * i / 40.0, r * j / 8.0, h)
			st.set_normal(at.normalized())
			st.set_uv2(Vector2(j / 8.0, 0))
			st.add_vertex(at)
	for j in 8:
		for i in 40:
			var a := j * 41 + i
			for k: int in [a, a + 1, a + 41, a + 1, a + 42, a + 41]:
				st.add_index(k)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _beam(root: Node3D) -> StandardMaterial3D:
	var tube := CylinderMesh.new()
	tube.top_radius = 0.05
	tube.bottom_radius = 0.22
	tube.height = 24.0
	tube.cap_top = false
	tube.cap_bottom = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.disable_fog = true
	tube.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = tube
	mi.position.y = 14.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mat


## Dựng hình phẳng (x về phía lối vào, z sang ngang) rồi uốn theo độ cong hành tinh.
func warp(lp: LowPoly) -> void:
	var side := gate.cross(center).normalized()
	var turn := Basis(gate, center, side)
	for i in lp.verts.size():
		var v := lp.verts[i]
		lp.verts[i] = (center * ball() + gate * v.x + side * v.z).normalized() * (ball() + v.y)
		lp.norms[i] = turn * lp.norms[i]


## Khung toạ độ phẳng ở tâm khu: x về phía lối vào, y lên trời.
func frame() -> Transform3D:
	return Transform3D(Basis(gate, center, gate.cross(center).normalized()), middle())


## Vật có màu riêng, tự phát sáng được bằng glow_energy.
func glowing(lp: LowPoly, at: Transform3D, color: Color, energy: float, parent: Node3D = null) -> MeshInstance3D:
	var mi := _mesh(lp, parent if parent else self, true)
	mi.transform = at
	mi.material_override.set_shader_parameter("tint", color)
	mi.material_override.set_shader_parameter("glow_color", color)
	mi.material_override.set_shader_parameter("glow_energy", energy)
	return mi


func lamp(at: Vector3, color: Color, energy: float, wide: float, parent: Node3D = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = color
	l.light_energy = energy
	l.omni_range = wide
	(parent if parent else self).add_child(l)
	return l
