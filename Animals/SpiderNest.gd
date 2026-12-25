class_name SpiderNest
extends Node3D
## Ổ của Granny Silk, con nhện khổng lồ ở hành tinh Bùn. Ba cái kén treo quanh ổ, trong mỗi kén có gemi.
## Lại gần kén bấm F nhiều lần để gỡ. Chốc chốc bà ấy dỏng chân nghe: mắt vàng là sắp nghe, mắt đỏ mà còn cựa quậy
## thì bị phun tơ trói lại, phải bấm Space liên tục để thoát. Gỡ đủ ba kén thì bà ấy quý bạn, chạm chân được.

enum State { CALM, WARY, LISTEN, FRIEND }

const HOME := "bun"
const WIDE := 8.5          ## vòng cọc giăng tơ
const HEAR := 11.0         ## vào trong vòng này thì bà ấy bắt đầu nghe ngóng
const HUB := 5.6
const PULLS := 5           ## mỗi kén bấm F mấy lần
const BREAK := 9           ## bị trói thì bấm Space mấy lần
const WARY := 0.95
const LISTEN := 1.9
const REST := Vector2(3.2, 5.6)
const PRIZE := 20          ## mỗi kén
const AGAIN := 180.0

var game: SolarSystem
var at := Vector3.ZERO     ## tâm ổ; ZERO nếu hành tinh này không có
var state := State.CALM
var bags: Array[Dictionary] = []  ## {node, at, left}
var stuck := 0             ## còn phải bấm Space mấy lần

var _home: Planet
var _nest: Node3D
var _body: Node3D
var _legs: Array[Node3D] = []
var _eyes := StandardMaterial3D.new()
var _wrap: MeshInstance3D
var _shot := ImmediateMesh.new()
var _shot_mat := StandardMaterial3D.new()
var _timer := 4.0
var _time := 0.0
var _low := 0.0            ## 0 ở trên lưới, 1 đã thả mình xuống đất
var _twitch := 0.0
var _spray := 0.0
var _looking := false
var _tries := 0
var _best := Vector3.ZERO
var _best_hits := 99
var _ball := SphereShape3D.new()
var _rng := RandomNumberGenerator.new()


func setup(p_game: SolarSystem) -> void:
	game = p_game
	top_level = true
	_rng.randomize()
	_eyes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shot_mat.albedo_color = Color("f4f6ff")
	var line := MeshInstance3D.new()
	line.mesh = _shot
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(line)
	_wrap = MeshInstance3D.new()
	var lp := LowPoly.new(4)
	for i in 7:
		var y := 0.18 + i * 0.2
		var r := 0.46 - absf(i - 3) * 0.03
		var ring: Array = []
		for k in 9:
			var a := TAU * k / 8.0 + i * 0.4
			ring.append(Vector3(cos(a) * r, y + sin(a * 2.0) * 0.07, sin(a) * r))
		lp.tube(ring, 0.045, 0.045, 4, "f2f4fb")
	_wrap.mesh = lp.mesh(AnimalForms.material())
	_wrap.visible = false
	add_child(_wrap)


## Còn bao nhiêu giây nữa bà ấy mới treo kén mới.
func rest(what := "nest") -> float:
	var past := Time.get_unix_time_from_system() - float(Progress.chests.get(what, 0.0))
	return 0.0 if past < 0.0 else maxf(AGAIN - past, 0.0)


func inside() -> bool:
	return at != Vector3.ZERO and game.player.global_position.distance_to(at) < HEAR


func _process(delta: float) -> void:
	if game == null:
		return
	if not is_instance_valid(_home) or _home != game.planet:
		_leave()
	if _looking:
		_survey()
	if at == Vector3.ZERO:
		return
	var p := game.player
	var gap := p.global_position.distance_to(at)
	_nest.visible = gap < 170.0
	if not _nest.visible:
		return
	_time += delta
	_twitch = move_toward(_twitch, 0.0, delta * 2.0)
	_spray = move_toward(_spray, 0.0, delta * 1.6)
	if state == State.FRIEND and rest() <= 0.0 and gap > HEAR:
		_hang_bags()
		state = State.CALM
	_listen(delta, gap < HEAR and _awake())
	if gap < HEAR and _awake() and stuck <= 0:
		game.hud.threat.feel(1 if state == State.CALM else 2)
	_hold(delta)
	_pose(delta)


## Bà ấy chỉ để ý người đang đứng dưới đất, không tàng hình, không ngồi trong tàu.
func _awake() -> bool:
	return state != State.FRIEND and game.planet.fauna.noticed() and not game.player.carried and not game.calm_beasts


func _listen(delta: float, near: bool) -> void:
	if state == State.FRIEND:
		return
	if not near or stuck > 0:
		state = State.CALM
		_timer = maxf(_timer, 1.2)
		return
	_timer -= delta
	match state:
		State.CALM:
			if _timer <= 0.0:
				state = State.WARY
				_timer = WARY
				Sound.at("scorpion_warn", _body.global_position, 0.0, 0.8)
				game.player.say("Granny Silk sắp nghe đấy, đứng im!")
		State.WARY:
			if _timer <= 0.0:
				state = State.LISTEN
				_timer = LISTEN
				Sound.at("ant_warn", _body.global_position, -4.0, 0.7)
		State.LISTEN:
			if game.player.velocity.length() > 0.9 and _timer < LISTEN - 0.15:
				_catch()
			elif _timer <= 0.0:
				state = State.CALM
				_timer = _rng.randf_range(REST.x, REST.y) / (1.0 + 0.15 * Rules.crowd())


## Phun tơ trói người lại.
func _catch() -> void:
	var p := game.player
	state = State.CALM
	_timer = 3.0
	if p.ward() >= 1.0:
		return
	if p.fishing.busy():
		p.fishing.cancel()
	stuck = maxi(roundi(BREAK * (1.0 - p.ward())), 3)
	_spray = 1.0
	Sound.play("scorpion_hit")
	game.vitals.hurt(8.0, "bị Granny Silk trói")
	game.events.jolt(0.5)
	game.events.fx.say("DÍNH TƠ RỒI!", "Bấm Space liên tục để giãy ra", 2.5)


func _hold(delta: float) -> void:
	var p := game.player
	_wrap.visible = stuck > 0
	if stuck <= 0:
		return
	if game.vitals.dead or p.carried or p.piloting:
		stuck = 0
		game.events.fx.progress(-1.0)
		return
	p.stun = maxf(p.stun, 0.25)
	p.velocity = p.velocity.lerp(Vector3.ZERO, 1.0 - exp(-10.0 * delta))
	game.vitals.hurt(1.5 * delta, "bị Granny Silk trói", false)
	_wrap.global_transform = Transform3D(p.body.global_basis.orthonormalized(), p.get_global_transform_interpolated().origin)
	game.events.fx.progress(1.0 - float(stuck) / BREAK)
	if Settings.auto_mash(delta):
		_wriggle()


func _unhandled_input(event: InputEvent) -> void:
	if stuck > 0 and event.is_action_pressed("jump") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_wriggle()


func _wriggle() -> void:
	stuck -= 1
	game.player.body.yank = 1.0
	Sound.play("swing", -6.0, 1.3)
	if stuck <= 0:
		game.events.fx.progress(-1.0)
		game.player.stun = 0.0
		Sound.play("ui_join")
		game.player.say("Thoát rồi! Nhớ đứng im lúc mắt bà ấy đỏ")


# ---------------------------------------------------------------- việc người chơi làm được, Touch gọi tới

func prompt() -> String:
	if not inside() or stuck > 0:
		return ""
	if state == State.FRIEND:
		return "F: chạm chân Granny Silk" if _low > 0.8 and game.player.global_position.distance_to(at) < 4.2 else ""
	var bag := _near_bag()
	return "F: gỡ kén tơ, còn %d lần" % bag.left if not bag.is_empty() else ""


func use() -> void:
	var p := game.player
	if state == State.FRIEND:
		p.body.yank = 1.0
		_twitch = 1.0
		Sound.play("cat_happy", -3.0)
		Sound.at("scorpion_warn", _body.global_position, -6.0, 1.5)
		if int(Progress.tally.get("pet_spider", 0)) == 0:
			var full := Progress.give("cloak", 1) > 0
			p.say("Granny Silk tặng bạn 1 thuốc che giấu, bà bảo để dành mà trốn cá sấu" + ("   ·   túi đầy nên nó đã vào rương" if full else ""))
		else:
			p.say("Granny Silk khẽ gõ chân vào tay bạn. Tay bà lông lá mà ấm")
		Progress.note("pet_spider")
		return
	var bag := _near_bag()
	if bag.is_empty():
		return
	if state == State.LISTEN:
		_catch()
		return
	bag.left -= 1
	bag.shake = 1.0
	_twitch = maxf(_twitch, 0.4)
	p.body.yank = 0.7
	Sound.at("twig", bag.at, -6.0, 1.5)
	if bag.left > 0:
		return
	bag.node.visible = false
	Progress.chests["bag_%d" % bags.find(bag)] = Time.get_unix_time_from_system()
	Progress.gemi += PRIZE
	Sound.play("ui_sell")
	if bags.all(func(b: Dictionary) -> bool: return b.left <= 0):
		_befriend()
	else:
		p.say("+%d gemi" % PRIZE)
	Progress.save_game()
	Progress.changed.emit()


func _befriend() -> void:
	state = State.FRIEND
	Progress.chests["nest"] = Time.get_unix_time_from_system()
	Progress.note("nest")
	Sound.play("chest_ready")
	game.events.fx.say("GỠ XONG BA KÉN!", "+%d gemi   ·   Granny Silk thả mình xuống, có vẻ bà ấy thích bạn" % (PRIZE * 3), 5.0)


func _near_bag() -> Dictionary:
	for bag in bags:
		if bag.left > 0 and game.player.global_position.distance_to(bag.at) < 2.4:
			return bag
	return {}


# ---------------------------------------------------------------- chọn chỗ và dựng ổ

func _leave() -> void:
	_home = game.planet
	at = Vector3.ZERO
	if stuck > 0:
		game.events.fx.progress(-1.0)
	stuck = 0
	bags.clear()
	_legs.clear()
	_shot.clear_surfaces()
	if _nest:
		_nest.queue_free()
		_nest = null
	_looking = _home.planet_id == HOME
	_tries = 0
	_best_hits = 99
	_best = Vector3.ZERO


## Mỗi khung hình thử vài chỗ, lấy chỗ khô và ít cây nhất.
func _survey() -> void:
	var rng := RandomNumberGenerator.new()
	for i in 3:
		rng.seed = hash([PlanetData.world, _tries])
		_tries += 1
		var side := _home.spawn_dir.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(_home.spawn_dir, rng.randf() * TAU)
		var d := (_home.spawn_dir + side * rng.randf_range(35.0, 120.0) / _home.radius).normalized()
		var hits := _crowded(d)
		if hits < _best_hits:
			_best_hits = hits
			_best = d
		if _best_hits == 0 or _tries > 500:
			_looking = false
			if _best != Vector3.ZERO:
				_build(_best)
			return


## Chỗ này vướng bao nhiêu thứ; 99 là không dùng được.
func _crowded(d: Vector3) -> int:
	var shape := _home.shape
	if shape.reserved(d, 22.0) or _home.near_shop(d, 16.0) or shape.normal(d).dot(d) < 0.9:
		return 99
	var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var level := _home.floor_radius(d)
	var hits := 0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _ball
	for ring in 3:
		for i in 1 if ring == 0 else 6:
			var one := (d * level + side.rotated(d, i * TAU / 6.0) * ring * 4.2).normalized()
			if shape.liquid_depth(one) > 0.2 or absf(_home.floor_radius(one) - level) > 1.6:
				return 99
			_ball.radius = 3.0 if ring == 0 else 1.5
			query.transform = Transform3D(Basis.IDENTITY, one * (_home.floor_radius(one) + _ball.radius + 0.5))
			hits += int(not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty())
	return hits


func _build(d: Vector3) -> void:
	at = d * _home.floor_radius(d)
	_nest = Node3D.new()
	_nest.transform = Transform3D(Basis.looking_at(d.cross(Vector3(0.31, 0.83, 0.47)).normalized(), d), at)
	add_child(_nest)
	var lp := LowPoly.new(17)
	lp.grad = 0.25
	var web := LowPoly.new(18)
	var hub := Vector3(0, HUB, 0)
	var tips: Array[Vector3] = []
	var solid := StaticBody3D.new()
	for i in 6:
		var a := TAU * i / 6.0
		var foot := _ground(Vector3(cos(a), 0, sin(a)) * WIDE)
		var tip := Vector3(cos(a) * (WIDE - 1.2), HUB + 1.7 + sin(i * 2.3) * 0.5, sin(a) * (WIDE - 1.2))
		lp.tube([foot - Vector3(0, 0.5, 0), foot.lerp(tip, 0.45) + Vector3(cos(a), 0, sin(a)) * 0.45, tip], 0.34, 0.12, 7, "5a4a40")
		lp.tube([foot.lerp(tip, 0.6) + Vector3(cos(a), 0, sin(a)) * 0.3, foot.lerp(tip, 0.8) + Vector3(-sin(a), 0.6, cos(a)) * 1.3], 0.11, 0.03, 5, "5a4a40")
		tips.append(tip)
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 5.0
		col.shape = cap
		col.position = foot + Vector3(0, 2.2, 0)
		solid.add_child(col)
	_nest.add_child(solid)
	# Lưới: sáu dây chính, giữa hai dây có thêm một dây phụ, rồi các vòng tơ.
	var spokes: Array[Vector3] = []
	for i in 6:
		spokes.append(tips[i])
		spokes.append((tips[i] + tips[(i + 1) % 6]) * 0.5 - Vector3(0, 0.35, 0))
		web.tube([tips[i], (tips[i] + tips[(i + 1) % 6]) * 0.5 - Vector3(0, 0.35, 0), tips[(i + 1) % 6]], 0.035, 0.035, 4, "eef1fb")
	for one in spokes:
		web.tube([one, hub.lerp(one, 0.5) - Vector3(0, 0.25, 0), hub], 0.03, 0.03, 4, "eef1fb")
	for ring in range(1, 7):
		var loop: Array = []
		for i in 13:
			var k := ring / 7.0
			loop.append(hub.lerp(spokes[i % 12], k) - Vector3(0, 0.25 * sin(k * PI) + 0.08 * float(i % 2), 0))
		web.tube(loop, 0.018, 0.018, 3, "eef1fb")
	for one: LowPoly in [lp, web]:
		var mi := MeshInstance3D.new()
		mi.mesh = one.mesh()
		mi.material_override = AnimalForms.material()
		_nest.add_child(mi)
	_make_spider()
	_hang_bags()
	state = State.FRIEND if rest() > 0.0 else State.CALM
	for i in bags.size():
		# Kén vừa gỡ thì vẫn trống, dù có bay đi rồi quay lại.
		if state == State.FRIEND or rest("bag_%d" % i) > 0.0:
			bags[i].left = 0
			bags[i].node.visible = false


func _ground(spot: Vector3) -> Vector3:
	var here := _nest.transform * spot
	return _nest.transform.affine_inverse() * (here.normalized() * _home.floor_radius(here))


func _hang_bags() -> void:
	for bag in bags:
		bag.node.queue_free()
	bags.clear()
	for i in 3:
		var a := TAU * (i / 3.0) + 0.5
		var floor_at := _ground(Vector3(cos(a), 0, sin(a)) * 5.2)
		var lp := LowPoly.new(40 + i)
		lp.grad = 0.15
		lp.tube([Vector3(0, 1.5, 0), Vector3(0, 0.5, 0)], 0.03, 0.03, 4, "eef1fb")
		lp.tube([Vector3(0, 4.4, 0), Vector3(0, 1.5, 0)], 0.02, 0.03, 4, "eef1fb")
		lp.blob(Vector3.ZERO, Vector3(0.44, 0.62, 0.44), "e4e8f4", 0.06, 10, 7)
		for k in 4:
			lp.tube([Vector3(0.45, -0.35 + k * 0.2, 0), Vector3(0, -0.2 + k * 0.2, 0.46), Vector3(-0.45, -0.3 + k * 0.22, 0), Vector3(0, -0.4 + k * 0.2, -0.46), Vector3(0.45, -0.35 + k * 0.2, 0)], 0.03, 0.03, 4, "ffffff")
		lp.glow = 0.9
		lp.blob(Vector3(0, -0.1, 0.40), Vector3(0.15, 0.2, 0.1), "4df0c0", 0.0, 6, 4)
		var mi := MeshInstance3D.new()
		mi.mesh = lp.mesh()
		mi.material_override = AnimalForms.material()
		mi.position = floor_at + Vector3(0, 1.35, 0)
		_nest.add_child(mi)
		bags.append({node = mi, at = _nest.transform * floor_at, left = PULLS, shake = 0.0})


## Thân tròn, lưng có hoa văn, tám chân gập khúc, tám con mắt đổi màu theo tâm trạng.
func _make_spider() -> void:
	_body = Node3D.new()
	_nest.add_child(_body)
	var lp := LowPoly.new(23)
	lp.grad = 0.2
	lp.blob(Vector3(0, 0.25, 1.35), Vector3(1.25, 1.05, 1.45), "4a3a58", 0.05, 12, 8)
	for i in 3:
		lp.blob(Vector3(0, 1.12 - i * 0.12, 0.95 + i * 0.62), Vector3(0.42 - i * 0.07, 0.16, 0.24), "e8a24a", 0.03, 8, 5)
	lp.blob(Vector3(0, 0, -0.35), Vector3(0.78, 0.6, 0.85), "5a4768", 0.05, 10, 6)
	lp.blob(Vector3(0, 0.30, -0.45), Vector3(0.5, 0.35, 0.5), "6b567a", 0.05, 8, 5)
	for s: float in [-1.0, 1.0]:
		lp.tube([Vector3(s * 0.22, -0.2, -1.05), Vector3(s * 0.26, -0.55, -1.25), Vector3(s * 0.12, -0.8, -1.12)], 0.13, 0.03, 6, "2e2438")
		lp.tube([Vector3(s * 0.4, -0.1, -0.95), Vector3(s * 0.55, 0.05, -1.4), Vector3(s * 0.45, -0.35, -1.65)], 0.09, 0.06, 5, "6b567a")
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = AnimalForms.material()
	_body.add_child(mi)
	var eyes := LowPoly.new(3)
	for s: float in [-1.0, 1.0]:
		eyes.blob(Vector3(s * 0.17, 0.12, -1.13), Vector3.ONE * 0.14, "ffffff", 0.0, 8, 6)
		eyes.blob(Vector3(s * 0.42, 0.2, -1.0), Vector3.ONE * 0.10, "ffffff", 0.0, 7, 5)
		eyes.blob(Vector3(s * 0.16, 0.38, -1.03), Vector3.ONE * 0.07, "ffffff", 0.0, 6, 4)
		eyes.blob(Vector3(s * 0.36, 0.42, -0.9), Vector3.ONE * 0.06, "ffffff", 0.0, 6, 4)
	var look := MeshInstance3D.new()
	look.mesh = eyes.mesh()
	look.material_override = _eyes
	_body.add_child(look)
	for i in 8:
		var s := -1.0 if i % 2 == 0 else 1.0
		var row := i / 2
		var leg := Node3D.new()
		leg.position = Vector3(s * 0.6, 0.0, -0.75 + row * 0.35)
		leg.rotation.y = s * (0.75 - row * 0.5)
		_body.add_child(leg)
		var limb := LowPoly.new(50 + i)
		limb.grad = 0.15
		limb.tube([Vector3.ZERO, Vector3(s * 1.15, 1.0, 0), Vector3(s * 2.1, 0.55, 0)], 0.17, 0.12, 6, "4a3a58")
		limb.tube([Vector3(s * 2.1, 0.55, 0), Vector3(s * 2.75, -0.55, 0), Vector3(s * 3.0, -1.25, 0)], 0.12, 0.03, 6, "6b567a")
		limb.blob(Vector3(s * 1.15, 1.0, 0), Vector3.ONE * 0.2, "e8a24a", 0.03, 7, 5)
		limb.blob(Vector3(s * 2.1, 0.55, 0), Vector3.ONE * 0.16, "e8a24a", 0.03, 7, 5)
		var part := MeshInstance3D.new()
		part.mesh = limb.mesh()
		part.material_override = AnimalForms.material()
		leg.add_child(part)
		_legs.append(leg)


## Rình trên lưới, nghe ngóng thì dỏng hai chân trước; thân rồi thì thả mình xuống đất, quay mặt theo người.
func _pose(delta: float) -> void:
	var p := game.player
	var w := 1.0 - exp(-4.0 * delta)
	_low = lerpf(_low, float(state == State.FRIEND), 1.0 - exp(-1.6 * delta))
	var tone := Color("8fe8a0")
	match state:
		State.WARY: tone = Color("ffd23c")
		State.LISTEN: tone = Color("ff3524")
		State.FRIEND: tone = Color("8fd8ff")
	_eyes.albedo_color = _eyes.albedo_color.lerp(tone, 1.0 - exp(-12.0 * delta))
	var to := _nest.transform.affine_inverse() * p.global_position - _body.position
	to.y = 0.0
	if to.length() > 0.8:
		var want := atan2(-to.x, -to.z)
		_body.rotation.y = lerp_angle(_body.rotation.y, want, w * (1.0 if state != State.CALM else 0.25))
	_body.position = Vector3(0, lerpf(HUB + 0.62, 1.32, _low) + sin(_time * 1.4) * 0.06 + _twitch * 0.12, 0)
	var alert := float(state in [State.WARY, State.LISTEN])
	for i in 8:
		var s := -1.0 if i % 2 == 0 else 1.0
		var row := i / 2
		var lift := 0.10 * sin(_time * 1.8 + i * 1.7)
		if row == 0:
			lift += alert * (0.75 + 0.05 * sin(_time * 40.0)) + _twitch * _low * 0.8 * float(s > 0.0)
		_legs[i].rotation.z = lerpf(_legs[i].rotation.z, s * lift, w * 2.0 if row == 0 else w)
	for bag in bags:
		bag.shake = move_toward(bag.shake, 0.0, delta * 2.5)
		bag.node.rotation.z = sin(_time * 1.1 + bag.at.x) * 0.05 + sin(_time * 38.0) * 0.12 * bag.shake
	_shot.clear_surfaces()
	if _spray > 0.0 or stuck > 0:
		var from := _body.global_transform * Vector3(0, -0.5, -1.1)
		var to_cat := p.get_global_transform_interpolated().origin + p.up_direction * 0.9
		_shot.surface_begin(Mesh.PRIMITIVE_LINES, _shot_mat)
		for k in 3:
			var off := Vector3(sin(k * 2.1), cos(k * 2.1), sin(k * 1.3)) * 0.25
			_shot.surface_add_vertex(from)
			_shot.surface_add_vertex(from.lerp(to_cat + off, clampf((1.0 - _spray) * 5.0, 0.0, 1.0)))
		_shot.surface_end()
