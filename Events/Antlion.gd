class_name Antlion
extends WorldEvent
## Kiến sư tử: cát lún thành phễu dưới chân, hai cái càng khổng lồ trồi lên kẹp lại.
## Bấm Space liên tục để thoát; không bấm thì sau 8 giây nó cũng nhả ra.
## Trung bình có hai con lần lượt vồ, Khó có ba; ở trên không thì nó vồ hụt.

const PRESSES := 12
const WIDE := 6.5
const LIMIT := 8.0

enum Step { HUNT, RISE, HOLD, SINK }

var step := Step.HUNT
var presses := 0.0
var trapped := false
var left := 0        ## còn mấy con nữa sẽ vồ

var _spot := Vector3.UP
var _front := Vector3.ZERO
var _age := 0.0
var _pit := MeshInstance3D.new()
var _jaws: Array[Node3D] = []
var _dust := Puffs.new()
var _open := 1.0
var _rise := 0.0


func begin() -> void:
	left = Rules.crowd()
	add_child(_dust)
	_dust.setup(90, Color(Color("dcb074"), 0.6))
	_pit.material_override = solid()
	_pit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pit.top_level = true
	add_child(_pit)
	for s: float in [-1.0, 1.0]:
		var jaw := MeshInstance3D.new()
		var lp := LowPoly.new(5)
		lp.grad = 0.25
		# Càng cong vào trong, có răng nhọn ở mặt trong.
		var pts: Array = [Vector3(s * 1.0, -1.6, 0), Vector3(s * 3.0, 0.2, 0), Vector3(s * 3.9, 2.3, 0), Vector3(s * 3.3, 4.4, 0), Vector3(s * 1.7, 5.9, 0), Vector3(s * 0.15, 6.5, 0)]
		lp.tube(pts, 0.95, 0.10, 8, "6b3f26")
		for t: Array in [[Vector3(3.5, 2.4, 0), Vector3(1.9, 2.7, 0), 0.42], [Vector3(3.1, 3.9, 0), Vector3(1.5, 3.7, 0), 0.36], [Vector3(2.0, 5.2, 0), Vector3(0.8, 4.6, 0), 0.28]]:
			lp.tube([t[0] * Vector3(s, 1, 1), t[1] * Vector3(s, 1, 1)], t[2], 0.03, 6, "3d2418")
		lp.blob(Vector3(s * 3.5, 1.2, 0), Vector3(0.9, 1.3, 0.8), "845233", 0.12, 8, 5)
		jaw.mesh = lp.mesh(solid())
		jaw.top_level = true
		jaw.visible = false
		add_child(jaw)
		_jaws.append(jaw)


## Phễu cát ôm theo mặt đất: giữa sẫm và trũng, mép gồ cao.
func _dig() -> void:
	var up := _spot.normalized()
	var lp := LowPoly.new(rng.randi())
	var rows := [0.0, 0.16, 0.40, 0.70, 1.0, 1.22]
	var lift := [0.05, 0.10, 0.30, 0.62, 0.92, -0.05]
	var tone := ["6e4a28", "7d5731", "a87b47", "c4965a", "dcb074", "cfa566"]
	var ring: Array = []
	for j in rows.size():
		var line: Array[Vector3] = []
		for i in 22:
			var g := snap(beside(up, TAU * i / 22.0 + j * 0.10, rows[j] * WIDE * lp.rng.randf_range(0.95, 1.05)))
			line.append(g + g.normalized() * (lift[j] + lp.rng.randf_range(-0.05, 0.05)))
		ring.append(line)
	for j in rows.size() - 1:
		var c := Color(tone[j]).srgb_to_linear()
		for i in 22:
			var k := (i + 1) % 22
			for f: Array in [[ring[j][i], ring[j][k], ring[j + 1][i]], [ring[j][k], ring[j + 1][k], ring[j + 1][i]]]:
				if (f[1] - f[0]).cross(f[2] - f[0]).length() > 0.0001:
					lp.tri(f[0], f[1], f[2], lp.vary(c), Vector3.ZERO)
	_pit.mesh = lp.mesh()


func run(delta: float, level: float, active: bool) -> void:
	_age += delta
	var up := p.global_position.normalized()
	match step:
		Step.HUNT:
			# Lúc báo trước cát rung và bốc bụi quanh chân.
			_spot = on_ground(up)
			if d.touch > 0.5:
				game.hud.threat.feel(2 if active and _age > 1.0 else 1)
			p.shake = maxf(p.shake, 0.18 * d.touch)
			Sound.keep("ant_dig", 0.8, 0.9 + 0.1 * minf(_age, 4.0), _spot)
			if rng.randf() < delta * 26.0:
				_puff(rng.randf_range(0.5, 4.0), 1.5)
			var on_sand := p.mode == Player.Mode.WALK and p.is_on_floor() and p.clearance < 1.0 and d.touch > 0.5 and not p.fishing.busy() and planet.shape.liquid_depth(up) <= 0.0
			if active and _age > 2.2 and (on_sand or _age > EventDirector.WARN + 9.0):
				trapped = on_sand
				_next(Step.RISE)
				_spot = snap(_spot)
				# Hai càng ở hai bên trái phải của người chơi để nhìn thấy cả đôi.
				var look := p.look_direction()
				_front = (look - up * look.dot(up)).normalized()
				_dig()
				d.jolt(0.9)
				Sound.at("ant_warn", _spot)
				Sound.at("worm_hit", _spot, -6.0, 1.4)
				if trapped:
					d.fx.say("KIẾN SƯ TỬ!", "Bấm Space liên tục để thoát ra", 6.0)
				else:
					d.fx.say("KIẾN SƯ TỬ!", "Nó vồ hụt. May là bạn đang ở trên không", 4.0)
		Step.RISE:
			_rise = smoothstep(0.0, 0.7, _age)
			if rng.randf() < delta * 60.0:
				_puff(rng.randf_range(2.0, 6.0), 5.0)
			_hold(delta)
			if _age > 0.7:
				_next(Step.HOLD)
				Sound.at("chomp", _spot)
		Step.HOLD:
			_open = lerpf(_open, 0.42 + 0.10 * sin(time * 9.0) if trapped else 0.0, 1.0 - exp(-7.0 * delta))
			_hold(delta)
			if not trapped and _age > 1.6:
				_next(Step.SINK)
			elif trapped and (presses >= PRESSES or _age > LIMIT):
				_free()
		Step.SINK:
			_open = lerpf(_open, 0.0, 1.0 - exp(-9.0 * delta))
			_rise = 1.0 - smoothstep(1.0, 3.2, _age)
			if _age > 3.4:
				over = left == 0
				if not over:
					left -= 1
					presses = 0.0
					_open = 1.0
					_next(Step.HUNT)
					d.fx.say("CÒN CON NỮA!", "Cát lại rung. Bay lên thì nó vồ hụt", 3.0)
	_dust.step(delta, light())
	var ground := _spot.normalized()
	var base := Basis.looking_at(_front, ground) if _front != Vector3.ZERO else Basis()
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var jaw := _jaws[i]
		jaw.visible = _rise > 0.01
		jaw.global_transform = Transform3D(base * Basis(Vector3.FORWARD, s * _open * 0.55), _spot - ground * (1.0 - _rise) * 8.0)
	_pit.visible = step != Step.HUNT
	d.fx.set_look(Color("d9a865"), light())
	d.screen("dust", (0.38 if trapped else 0.2) * float(step == Step.RISE or step == Step.HOLD) + 0.2 * level)


func _next(to: Step) -> void:
	step = to
	_age = 0.0


## Giữ chặt người chơi ở giữa phễu, lún dần xuống.
func _hold(delta: float) -> void:
	if not trapped:
		return
	if d.touch < 0.5:
		trapped = false
		d.fx.progress(-1.0)
		p.body.position = Vector3.ZERO
		return
	if Input.is_action_just_pressed("jump") or Settings.auto_mash(delta):
		presses += 1.0
		Sound.play("swing", 0.0, 0.8 + 0.05 * presses)
		d.jolt(0.35)
		_puff(1.5, 4.0)
	presses = maxf(presses - delta * 0.6, 0.0)
	p.stun = maxf(p.stun, 0.12)
	p.shake = maxf(p.shake, 0.22)
	p.velocity = Vector3.ZERO
	d.harm(2.5 * delta, "kiến sư tử kẹp", false)
	p.body.position = -p.up_direction * 0.5 * _rise * (1.0 - presses / PRESSES * 0.6)
	d.fx.progress(clampf(presses / PRESSES, 0.0, 1.0))


func _free() -> void:
	trapped = false
	p.stun = 0.0
	p.body.position = Vector3.ZERO
	d.fx.progress(-1.0)
	var out := p.look_direction()
	out = (out - p.up_direction * out.dot(p.up_direction)).normalized()
	p._set_fly(true, 11.0)
	p.velocity += out * 9.0
	d.jolt(0.8)
	Sound.at("chomp", _spot, 3.0, 0.8)
	Sound.play("cat_happy")
	d.fx.say("Thoát rồi!", "", 2.5)
	for i in 16:
		_puff(rng.randf_range(0.5, 4.0), 7.0)
	_next(Step.SINK)


func _puff(far: float, up_speed: float) -> void:
	var g := beside(_spot.normalized(), rng.randf() * TAU, far)
	var up := g.normalized()
	_dust.emit(g + up * 0.3, up * up_speed + (g - _spot) * 0.5, rng.randf_range(0.6, 1.5), rng.randf_range(0.7, 1.5))


func _exit_tree() -> void:
	if is_instance_valid(p):
		p.body.position = Vector3.ZERO
