class_name PumpkinMaze
extends Secret
## Nghĩa địa Bùn: mê cung bia mộ. Thắp bốn đèn bí ngô theo thứ tự khắc trên cột ở cửa vào.
## Ba con ma đi xuyên tường đuổi theo, chỉ đứng im khi bị đèn pin (V) chiếu trúng.
## Trong mê cung chỉ nhìn bằng mắt mèo, không bay; một tấm sương phủ kín phía trên nên bay ngang qua không thấy lối đi.
## Phải vào bằng cửa, ra ngoài thì đèn tắt hết.

const N := 7
const CELL := 5.2
const WALL := 3.1
const EDGE := N * CELL * 0.5   ## nửa cạnh mê cung
const LID := 3.95              ## tấm sương cao chừng này, trên mọi đỉnh tường
const COLORS: Array[String] = ["6aff7a", "b06aff", "ff9a2a", "ff4a4a"]
const NAMES: Array[String] = ["Lục", "Tím", "Cam", "Đỏ"]
const CORNERS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 6), Vector2i(6, 0), Vector2i(6, 6)]

var phase := 0        ## 0 đang chơi, 1 xong
var order: Array[int] = [0, 1, 2, 3]
var pumpkins: Array[Dictionary] = []   ## {at, mat, light, on}
var ghosts: Array[Dictionary] = []     ## {node, at, wait, frozen}
var open_right := {}                   ## Vector2i -> true nếu ô thông sang ô x+1
var open_down := {}                    ## Vector2i -> true nếu ô thông sang ô y+1

var _rage := 0.0
var _was := false
var _lid := ShaderMaterial.new()
var _touching := -1


func pips() -> int:
	return 4


func showing() -> bool:
	return active


func locked() -> bool:
	return active


## Vị trí người chơi trong khung phẳng của mê cung.
func local() -> Vector3:
	var d := p.global_position.normalized()
	var k := ball() / d.dot(center)
	return Vector3(d.dot(gate) * k, p.global_position.length() - ball(), d.dot(gate.cross(center).normalized()) * k)


## Đang ở giữa các bức tường.
func walled() -> bool:
	var at := local()
	return inside and maxf(absf(at.x), absf(at.z)) < EDGE and at.y < LID + 0.4


## Tâm một ô, trong khung phẳng của mê cung.
func cell_at(c: Vector2i) -> Vector3:
	return Vector3((c.x - 3) * CELL, 0, (c.y - 3) * CELL)


## Điểm trong khung phẳng đưa lên mặt hành tinh.
func place(v: Vector3) -> Vector3:
	var side := gate.cross(center).normalized()
	return (center * ball() + gate * v.x + side * v.z).normalized() * (ball() + v.y)


func make() -> void:
	_carve()
	var lp := LowPoly.new(61)
	lp.grad = 0.16
	for x in range(-1, N):
		for y in N:
			if not open_right.has(Vector2i(x, y)):
				_wall(lp, Vector3((x - 2.5) * CELL, 0, (y - 3) * CELL), false)
	for x in N:
		for y in range(-1, N):
			if not open_down.has(Vector2i(x, y)):
				_wall(lp, Vector3((x - 3) * CELL, 0, (y - 2.5) * CELL), true)
	# Hai cột ở cửa vào.
	for s: float in [-1.0, 1.0]:
		lp.box(Vector3(3.5 * CELL, 1.6, s * CELL * 0.5), Vector3(1.0, 4.4, 1.0), "5a5264")
		lp.blob(Vector3(3.5 * CELL, 4.1, s * CELL * 0.5), Vector3(0.55, 0.5, 0.55), "6b6474", 0.1, 7, 5)
	warp(lp)
	solid(lp, Transform3D())
	_cover()
	for i in range(3, 0, -1):
		var k := rng.randi_range(0, i)
		var t := order[i]
		order[i] = order[k]
		order[k] = t
	for i in 4:
		pumpkins.append(_pumpkin(place(cell_at(CORNERS[i])), i))
	_sign()
	_candles()
	for i in 3:
		ghosts.append({node = _ghost(), at = Vector3.ZERO, wait = 0.0, frozen = false})
	var pot := LowPoly.new(62)
	pot.blob(Vector3(0, 0.65, 0), Vector3(0.95, 0.75, 0.95), "3a3440", 0.04, 10, 6)
	pot.cone(Vector3(0, 1.15, 0), 0.75, 0.85, 0.16, 10, "4a4454")
	solid(pot, upright(middle()))
	var brew := LowPoly.new(63)
	brew.cone(Vector3(0, 1.2, 0), 0.72, 0.72, 0.06, 10, "ffffff")
	glowing(brew, upright(middle()), Color("7aff6a"), 1.6)
	lamp(middle() + center * 2.0, Color("7aff6a"), 1.4, 9.0)
	if done():
		phase = 1
		for i in 4:
			_set_on(i, true)


## Đào mê cung bằng cách đi ngẫu nhiên, rồi mở thêm vài lối cho đỡ ngõ cụt.
func _carve() -> void:
	var seen := {Vector2i(6, 3): true}
	var path: Array[Vector2i] = [Vector2i(6, 3)]
	while not path.is_empty():
		var c: Vector2i = path.back()
		var ways: Array[Vector2i] = []
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var e := c + d
			if e.x >= 0 and e.y >= 0 and e.x < N and e.y < N and not seen.has(e):
				ways.append(d)
		if ways.is_empty():
			path.pop_back()
			continue
		var d := ways[rng.randi() % ways.size()]
		seen[c + d] = true
		_link(c, d)
		path.append(c + d)
	for i in 9:
		_link(Vector2i(rng.randi_range(1, N - 2), rng.randi_range(1, N - 2)), Vector2i(1, 0) if i % 2 == 0 else Vector2i(0, 1))
	open_right[Vector2i(6, 3)] = true  # cửa vào


func _link(c: Vector2i, d: Vector2i) -> void:
	if d.x != 0:
		open_right[Vector2i(mini(c.x, c.x + d.x), c.y)] = true
	else:
		open_down[Vector2i(c.x, mini(c.y, c.y + d.y))] = true


func linked(c: Vector2i, d: Vector2i) -> bool:
	return open_right.has(Vector2i(mini(c.x, c.x + d.x), c.y)) if d.x != 0 else open_down.has(Vector2i(c.x, mini(c.y, c.y + d.y)))


func _wall(lp: LowPoly, at: Vector3, across: bool) -> void:
	var tone: String = ["4f4858", "574f62", "463f50"][lp.rng.randi() % 3]
	var tall := WALL + lp.rng.randf_range(-0.25, 0.35)
	var size := Vector3(CELL + 0.7, tall + 1.0, 0.75) if across else Vector3(0.75, tall + 1.0, CELL + 0.7)
	lp.box(at + Vector3(0, tall * 0.5 - 0.5, 0), size, tone)
	lp.box(at + Vector3(0, tall + 0.05, 0), size * Vector3(1.0, 0.0, 1.0) + Vector3(0.12, 0.22, 0.12), "6b6474")
	if lp.rng.randf() < 0.5:
		lp.blob(at + Vector3(lp.rng.randf_range(-1.5, 1.5) if across else 0.0, 0.15, 0.0 if across else lp.rng.randf_range(-1.5, 1.5)), Vector3(0.9, 0.35, 0.6) if across else Vector3(0.6, 0.35, 0.9), "4c5a44", 0.2, 6, 4)


## Tấm sương phủ ngang đỉnh tường, gợn như mây, mép rủ xuống phía ngoài; chỗ cửa vào thì không rủ.
func _cover() -> void:
	var lp := LowPoly.new(66)
	var bumps := FastNoiseLite.new()
	bumps.seed = 66
	bumps.frequency = 0.11
	var n := 34
	var step := (EDGE + 1.7) * 2.0 / n
	var at := func(i: int, j: int) -> Vector3:
		var x := (i - n * 0.5) * step
		var z := (j - n * 0.5) * step
		var rim := i == 0 or j == 0 or i == n or j == n
		var open := i > n - 3 and absf(z) < CELL * 0.5 + 0.9
		var y := LID + 0.15 + 0.9 * (0.5 + 0.5 * bumps.get_noise_2d(x * 3.0, z * 3.0))
		if rim:
			y = LID if open else 1.9 + 0.5 * bumps.get_noise_2d(x * 9.0, z * 9.0)
		return Vector3(x, y, z)
	for i in n:
		for j in n:
			var a: Vector3 = at.call(i, j)
			var b: Vector3 = at.call(i + 1, j)
			var c: Vector3 = at.call(i, j + 1)
			var d: Vector3 = at.call(i + 1, j + 1)
			var under := (a + d) * 0.5 + Vector3.DOWN * 9.0
			lp.tri(a, b, d, Color.WHITE, under)
			lp.tri(a, d, c, Color.WHITE, under)
	warp(lp)
	_lid.shader = preload("res://Shaders/FogLid.gdshader")
	var mi := _mesh(lp, self)
	mi.name = "Lid"
	mi.material_override = _lid
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _pumpkin(at: Vector3, i: int) -> Dictionary:
	var root := Node3D.new()
	var to := middle() - at
	root.transform = Transform3D(Basis.looking_at((to - at.normalized() * to.dot(at.normalized())).normalized(), at.normalized()), at)
	add_child(root)
	var lp := LowPoly.new(i + 64)
	lp.grad = 0.2
	for k in 8:
		var a := TAU * k / 8.0
		lp.blob(Vector3(cos(a) * 0.42, 0.62, sin(a) * 0.42), Vector3(0.40, 0.60, 0.40), "d9742a" if k % 2 == 0 else "c9661f", 0.03, 7, 6)
	lp.tube([Vector3(0, 1.1, 0), Vector3(0.05, 1.45, 0), Vector3(0.22, 1.6, 0)], 0.13, 0.07, 5, "5a6a3a")
	_mesh(lp, root)
	var face := LowPoly.new(5)
	var front := -0.86
	for s: float in [-1.0, 1.0]:
		face.tri(Vector3(s * 0.12, 0.72, front), Vector3(s * 0.40, 0.72, front + 0.10), Vector3(s * 0.26, 0.98, front + 0.10), Color.WHITE, Vector3(0, 0.6, 0))
	for k in 5:
		var x := (k - 2) * 0.16
		face.tri(Vector3(x - 0.09, 0.50, front + absf(x) * 0.25), Vector3(x + 0.09, 0.50, front + absf(x) * 0.25), Vector3(x, 0.32 + absf(x) * 0.3, front + absf(x) * 0.25), Color.WHITE, Vector3(0, 0.6, 0))
	var mi := glowing(face, Transform3D(), Color(COLORS[i]), 0.25, root)
	var light := lamp(Vector3(0, 0.9, -1.2), Color(COLORS[i]), 0.0, 9.0, root)
	return {at = at, mat = mi.material_override, light = light, on = false}


## Cột đá ở cửa vào với bốn viên ngọc xếp từ trên xuống theo thứ tự phải thắp.
func _sign() -> void:
	var at := place(Vector3(3.5 * CELL + 2.6, 0, CELL * 0.5 + 0.8))
	var post := LowPoly.new(68)
	post.box(Vector3(0, 1.2, 0), Vector3(0.7, 3.4, 0.7), "7a7280")
	solid(post, upright(at))
	for i in 4:
		var gem := LowPoly.new(i + 1)
		gem.blob(Vector3.ZERO, Vector3(0.44, 0.20, 0.44), "ffffff", 0.0, 8, 5)
		glowing(gem, upright(at + at.normalized() * (2.55 - i * 0.55)), Color(COLORS[order[i]]), 1.7)


## Nến xanh ma quái ở vài ô, để đêm tối vẫn lờ mờ thấy lối.
func _candles() -> void:
	for c: Vector2i in [Vector2i(1, 1), Vector2i(1, 5), Vector2i(3, 0), Vector2i(3, 6), Vector2i(5, 1), Vector2i(5, 5), Vector2i(5, 3), Vector2i(1, 3)]:
		var at := place(cell_at(c) + Vector3(1.7, 0, 1.7))
		var wax := LowPoly.new(c.x * 7 + c.y)
		wax.cone(Vector3.ZERO, 0.13, 0.11, 0.55, 6, "d8d0c0")
		wax.cone(Vector3(0.22, 0, 0.1), 0.10, 0.09, 0.32, 6, "c9c0b0")
		_mesh(wax, self).transform = upright(at)
		var flame := LowPoly.new(1)
		flame.cone(Vector3(0, 0.56, 0), 0.05, 0.0, 0.20, 5, "ffffff")
		flame.cone(Vector3(0.22, 0.33, 0.1), 0.045, 0.0, 0.17, 5, "ffffff")
		glowing(flame, upright(at), Color("8fffd0"), 2.5)
		lamp(at + at.normalized() * 1.1, Color("7fe8c0"), 0.9, 7.5)


func _ghost() -> Node3D:
	var root := Node3D.new()
	root.top_level = true
	root.visible = false
	add_child(root)
	var lp := LowPoly.new(69)
	lp.blob(Vector3(0, 1.75, 0), Vector3(0.52, 0.55, 0.50), "ffffff", 0.0, 9, 6)
	lp.cone(Vector3(0, 0.35, 0), 0.80, 0.50, 1.45, 9, "ffffff", 0.10)
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.45, 1.45, 0), Vector3(s * 0.75, 1.35, -0.55)], 0.16, 0.07, 6, "ffffff")
	var body := glowing(lp, Transform3D(), Color("cfe4ff"), 0.55, root)
	body.material_override.set_shader_parameter("ghost", 0.35)
	body.name = "Body"
	var eyes := LowPoly.new(70)
	for s: float in [-1.0, 1.0]:
		eyes.blob(Vector3(s * 0.19, 1.82, -0.44), Vector3(0.10, 0.15, 0.08), "0a0812", 0.0, 6, 5)
	eyes.blob(Vector3(0, 1.52, -0.46), Vector3(0.11, 0.17, 0.08), "0a0812", 0.0, 6, 5)
	_mesh(eyes, root)
	return root


func _set_on(i: int, on: bool) -> void:
	pumpkins[i].on = on
	pumpkins[i].mat.set_shader_parameter("glow_energy", 2.6 if on else 0.25)
	pumpkins[i].light.light_energy = 2.4 if on else 0.0


func restart() -> void:
	phase = 0
	lit = 0
	_was = false
	for i in 4:
		_set_on(i, false)


func order_text() -> String:
	return " → ".join(order.map(func(i: int) -> String: return NAMES[i]))


func tick(delta: float) -> void:
	_rage = maxf(_rage - delta, 0.0)
	_lid.set_shader_parameter("day", clampf(center.dot(planet.sun_dir) * 3.0 + 0.45, 0.0, 1.0))
	_lid.set_shader_parameter("sun", planet.sun_dir)
	var here := walled()
	if phase == 0 and here and not _was and not _through_gate():
		_put_out()
		here = false
	p.boxed = here
	active = here and phase == 0
	if phase == 1:
		for g in ghosts:
			g.node.visible = false
		return
	if here and not _was:
		say("MÊ CUNG HALLOWEEN", "Thắp bốn đèn bí ngô ở bốn góc theo thứ tự: %s. Bật đèn pin (V) chiếu vào ma thì chúng đứng im. Ra ngoài là đèn tắt hết" % order_text(), 8.0)
		for i in ghosts.size():
			ghosts[i].at = place(cell_at(Vector2i(1 + i, 3)))
			ghosts[i].wait = 2.0 + i * 2.5
	if _was and not here and lit > 0:
		for i in 4:
			_set_on(i, false)
		lit = 0
		Sound.play("lamp_out")
		if not game.vitals.dead:
			say("Ra khỏi mê cung, đèn tắt hết", "Vào lại từ cửa rồi thắp từ đèn đầu tiên", 4.0)
	_was = here
	if not here:
		for g in ghosts:
			g.node.visible = false
		return
	p.no_fly = true
	var near := -1
	for i in 4:
		if by(pumpkins[i].at, 2.0):
			near = i
	if near >= 0 and near != _touching and not pumpkins[near].on:
		if near == order[lit]:
			_set_on(near, true)
			lit += 1
			Sound.at("pumpkin", pumpkins[near].at, 0.0, 0.85 + 0.1 * lit)
			_shake = 0.25
			say("Đèn %s sáng lên (%d / 4)" % [NAMES[near], lit], order_text(), 3.0)
		else:
			for i in 4:
				_set_on(i, false)
			lit = 0
			_rage = 8.0
			Sound.play("lamp_out")
			Sound.play("ghost_mad")
			say("Sai thứ tự rồi!", "Các đèn tắt hết, lũ ma nổi giận. Thứ tự đúng: " + order_text(), 4.0)
	_touching = near
	if lit == 4:
		phase = 1
		finish()
		return
	_haunt(delta)


## Vừa bước vào giữa hai cột ở cửa, chứ không phải từ trên rơi xuống.
func _through_gate() -> bool:
	var at := local()
	return at.x > EDGE - 3.0 and absf(at.z) < CELL * 0.5 and at.y < WALL


func _put_out() -> void:
	p.put(place(Vector3(EDGE + 3.0, 0.4, 0)))
	p.look_toward(middle())
	p.stun = 0.3
	Sound.play("cloud_gone")
	say("MÊ CUNG HALLOWEEN", "Phải đi vào bằng cửa, giữa hai cột đá", 4.0)


func _haunt(delta: float) -> void:
	alarm = "Lũ ma đang nổi giận!" if _rage > 0.0 else ""
	for g in ghosts:
		g.wait -= delta
		var node: Node3D = g.node
		node.visible = g.wait < 0.0
		if g.wait > 0.0:
			continue
		g.frozen = _lit_up(g.at)
		var to: Vector3 = p.global_position - g.at
		var up: Vector3 = g.at.normalized()
		to -= up * to.dot(up)
		if not g.frozen:
			var pace := (2.5 + 0.35 * lit + (1.6 if _rage > 0.0 else 0.0)) / ease_time()
			g.at = (g.at + to.normalized() * minf(pace * delta, to.length())).normalized() * ball()
		# Không thấy được sau lưng, nên ma càng gần thì kêu càng dày và càng to, nghe là biết nó ở phía nào.
		var close := smoothstep(16.0, 4.0, to.length())
		if not g.frozen and rng.randf() < delta * ((0.6 if _rage > 0.0 else 0.28) + 0.9 * close):
			Sound.at("ghost", g.at + up, 7.0 * close)
		if not g.frozen and to.length() < 9.0:
			game.hud.threat.feel(2 if to.length() < 4.5 else 1)
		var hover: float = 0.25 + 0.18 * sin(time * 2.2 + g.at.x)
		node.global_transform = Transform3D(Basis.looking_at(to.normalized() if to.length() > 0.1 else gate, up), g.at + up * hover)
		node.get_node("Body").material_override.set_shader_parameter("glow_energy", 0.2 if g.frozen else 0.8 if _rage <= 0.0 else 1.5)
		if to.length() < 1.2 and p.global_position.distance_to(g.at) < 2.6 and p.stun <= 0.0:
			Sound.at("ghost_hit", g.at)
			harm(16.0, "bị ma bắt", to.normalized() * 5.0, 0.4)
			g.at = place(cell_at(Vector2i(0 if g.at.dot(gate) > center.dot(gate) * ball() else 6, 3)))
			g.wait = 3.0


## Ma có đang bị đèn pin chiếu trúng không: trong chùm sáng và không bị tường che.
func _lit_up(at: Vector3) -> bool:
	if not p._torch.on:
		return false
	var eye := p.global_position + p.up_direction * 1.5
	var to := at + at.normalized() * 1.2 - eye
	if to.length() > 22.0 or to.normalized().dot(p.look_direction()) < 0.86:
		return false
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + to, 1, [p.get_rid()])).is_empty()


func weather(sky: SkyController) -> void:
	if phase == 0:
		sky.gloom = 1.0
		sky.cover = 0.8
		sky.mist = 0.016
		sky.mist_color = Color("2c2440")
