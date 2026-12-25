extends "res://Tests/FishingChecks.gd"
## Ba đòn của sáu loài thú dữ, chạy né ở cả ba chế độ khó, cảnh báo chung, bị đánh lúc đang câu, cá sấu canh hồ:
## godot --headless --fixed-fps 60 --path . res://Tests/BeastChecks.tscn -- cat bang nuoc bun lua tau ho

const MOVES := {
	"cat": ["scorpion", {"pinch": 2.6, "sting": 4.5, "whirl": 2.5}, 3],
	"bang": ["bear", {"claw": 2.6, "pounce": 7.0, "slam": 2.4}, 3],
	"nuoc": ["shark", {"ram": 4.3, "leap": 9.0, "circle": 8.5}, 2],
	"bun": ["croc", {"bite": 2.6, "lunge": 6.5, "tail": 2.6}, 2],
	"lua": ["lizard", {"bite": 2.6, "spit": 9.0, "tail": 2.6}, 2],
	"tau": ["guard", {"shock": 2.6, "beam": 10.0, "sweep": 9.0}, 3],
}  ## loài, {đòn: đứng cách bao xa}, tự chơi thì phải thấy ít nhất mấy đòn

var fauna: Fauna
var one: Hunter
var spot := Vector3.UP
var pad := Vector3.ZERO   ## lá sen người chơi đứng, chỉ dùng với cá mập
var _said := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	f = p.fishing
	f.rng.seed = 5
	seed(5)
	f.message.connect(func(t: String) -> void: last = t)
	game.vitals.god = false
	p.notice.connect(func(t: String) -> void: _said = t)
	await _wait(0.5)
	for arg in OS.get_cmdline_user_args():
		var id := "bun" if arg == "ho" else arg
		if game.planet.planet_id != id:
			game.enter(Planet.create(id))
		await _wait(0.5)
		fauna = game.planet.fauna
		if arg == "ho":
			await _pool()
		else:
			await _moves(id)
	Progress.mode = "normal"
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Khoảnh đất phẳng, trống để thử đòn.
func _flat_place() -> Vector3:
	var pl := game.planet
	var best := Vector3.UP
	var least := INF
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 600:
		var d := TerrainShape.random_dir(rng)
		if not fauna.fits(d, one.info):
			continue
		var bump := 0.0
		for k in 24:
			var at := fauna.beside(d, k * TAU / 8.0, 4.0 + 4.0 * (k / 8))
			bump = maxf(bump, absf(pl.shape.height(at) - pl.shape.height(d)) + 9.0 * float(pl.shape.liquid_depth(at) > 0.05))
			if bump < least and not one._ray(d * (pl.floor_radius(d) + 1.0), at * (pl.floor_radius(at) + 1.0)).is_empty():
				bump += 9.0
		if bump < least:
			least = bump
			best = d
	print("  chỗ thử chênh cao %.1f m" % least)
	return best


## Đặt con thú và người chơi vào thế của một đòn rồi bắt nó ra đòn đó.
func _set_up(name: String, far: float) -> void:
	game.calm_beasts = true
	one._turn(Hunter.Mood.ROAM)
	if pad != Vector3.ZERO:
		for i in 60:
			spot = fauna.beside(pad, i * 0.4, far)
			if one.allowed(spot) and one.allowed(fauna.beside(pad, i * 0.4, far + 4.0)):
				break
	one.dir = spot
	one.home = spot
	one._goal = Vector3.ZERO
	one._special = name in ["slam", "whirl", "circle", "sweep"]
	one._close = false
	Progress.hp = 100.0
	p.stun = 0.0
	p.velocity = Vector3.ZERO
	p.place_at(fauna.beside(spot, 0.7, far) if pad == Vector3.ZERO else pad, 0.15)
	await _wait(0.6)
	var flat := p.global_position - one.global_position
	flat = (flat - spot * flat.dot(spot)).normalized()
	one.head = -flat if name == "tail" else flat
	one.speed = 0.0
	fauna.grace = 0.0
	fauna._burning = 0.0
	game.calm_beasts = false
	one._hits = 0
	flat = p.global_position - one.global_position
	one._aim(p, flat - one.dir * flat.dot(one.dir))


func _moves(id: String) -> void:
	var kind: String = MOVES[id][0]
	one = fauna.animals.filter(func(a: Node3D) -> bool: return a is Hunter and a.kind == kind)[0]
	# Các con khác đi chỗ khác, không chen vào bài thử.
	for a: Node3D in fauna.animals:
		if a is Hunter and a != one:
			a.set_process(false)
	pad = game.planet.shape.nearest_pad(one.dir, 4.0).dir if id == "nuoc" else Vector3.ZERO
	if id != "nuoc":
		spot = _flat_place()
	for name: String in MOVES[id][1]:
		var far: float = MOVES[id][1][name]
		Progress.mode = "normal"
		await _set_up(name, far)
		_check("%s: đứng ở thế này thì nó ra đòn %s" % [one.info.name, one.move], one.move == name)
		await _until(func() -> bool: return one._lead <= 0.0, 3.0)
		await _wait(0.1)
		var red := game.hud.threat.level
		var warned := one._warn
		var close := INF
		while one.mood != Hunter.Mood.REST:
			await get_tree().process_frame
			if one.mood == Hunter.Mood.STRIKE and Progress.hp == 100.0:
				close = minf(close, _gap())
		var lost := 100.0 - Progress.hp
		await _wait(0.05)
		_check("%s %s: lấy đà %.1f giây, đứng yên mất %.0f máu, không quá một đòn cũ" % [one.info.name, name, warned, lost], lost > one.info.hurt * 0.74 and lost < one.info.hurt + 0.5)
		_check("%s: lấy đà thì cảnh báo chung sáng đỏ, đánh xong thì tắt" % name, red == 2 and game.hud.threat.level == 0)
		if name not in ["spit", "beam", "sweep", "shock"]:
			_check("%s: lúc đánh thân nó cách người chơi %.1f m" % [name, close], close < 1.3)
		_check("%s: hiện vết trên kính" % name, (game.events.fx._scar_kind != "") or one.info.moves[name].scar == "")
		var rest := await _until(func() -> bool: return one.mood != Hunter.Mood.REST, 6.0)
		_check("%s: đánh xong nghỉ %.1f giây" % [name, rest], absf(rest - Hunter.TIRED) < 0.2)
		for mode: String in ["easy", "normal", "hard"]:
			var safe := 0
			for i in 4:
				Progress.mode = mode
				await _set_up(name, far - 0.4 * i * float(far > 4.0))
				await _until(func() -> bool: return one._lead <= 0.0, 3.0)
				await _wait(0.3)
				_run_out()
				await _until(func() -> bool: return one.mood == Hunter.Mood.REST, 6.0)
				_key(KEY_W, false)
				safe += int(Progress.hp == 100.0)
			_check("%s, chế độ %s: phản xạ 0,3 giây rồi chạy thường thì né được %d/4" % [name, Rules.now().name, safe], safe == 4)
	Progress.mode = "normal"
	# Bắt đầu giằng co thì đòn đang vận bị huỷ.
	await _set_up(MOVES[id][1].keys()[1], 6.5)
	f._calm = 0.5
	await _wait(0.1)
	_check("được để yên thì đòn đang vận bị huỷ", one.mood == Hunter.Mood.REST and game.hud.threat.level == 0)
	# Cảnh báo chung không phụ thuộc con vật ở trước mặt hay sau lưng; tàng hình thì tắt.
	await _set_up(MOVES[id][1].keys()[1], 6.5)
	p.look_toward(p.global_position * 2.0 - one.global_position)
	await _wait(0.2)
	var behind := game.hud.threat.level
	game.vitals.cloak = 5.0
	await _wait(0.2)
	_check("con vật ở sau lưng vẫn báo đỏ, tàng hình thì tắt", behind == 2 and game.hud.threat.level == 0)
	game.vitals.cloak = 0.0
	game.calm_beasts = true
	# Tự chơi một đoạn: từ xa đuổi tới, đứng yên mãi thì dùng cả đòn xa lẫn đòn gần.
	await _set_up(MOVES[id][1].keys()[1], 9.0)
	var seen := {}
	for i in 60 * 40:
		await get_tree().physics_frame
		Progress.hp = 100.0
		if one.mood == Hunter.Mood.ROAM and not one._saw and one._clock > 1.0 and pad == Vector3.ZERO:
			# Bị hất ra sau vật chắn thì đưa về chỗ trống.
			one._turn(Hunter.Mood.ROAM)
			p.place_at(fauna.beside(one.dir, 0.7, 6.0), 0.15)
		if one.mood == Hunter.Mood.AIM:
			seen[one.move] = true
	_check("tự đuổi tự đánh 40 giây: dùng %s" % [seen.keys()], seen.size() >= MOVES[id][2])
	game.calm_beasts = true


## Từ người chơi tới phần thân gần nhất của con vật, tính theo hộp bao của từng khớp.
func _gap() -> float:
	var me := p.global_position + p.up_direction * 0.7
	var best := INF
	for part: MeshInstance3D in one.parts.values():
		var box := part.mesh.get_aabb()
		var at := part.global_transform.affine_inverse() * me
		best = minf(best, me.distance_to(part.global_transform * at.clamp(box.position, box.end)))
	return best


## Chạy thường (không giữ Shift) theo hướng ra khỏi chỗ đòn sẽ rơi, đường gần nhất.
func _run_out() -> void:
	var here := p.global_position
	var up := here.normalized()
	var ahead := up.cross(Vector3(0.3, 0.8, 0.5)).normalized()
	for step in range(1, 24):
		for i in 24:
			var at := here + ahead.rotated(up, i * TAU / 24.0) * step * 0.25
			if not one.zone.covers(at):
				p.look_toward(here + (at - here).normalized() * 20.0)
				_key(KEY_W, true)
				return


func _tap(code: Key) -> void:
	_key(code, true)
	await _wait(0.05)
	_key(code, false)
	await _wait(0.05)


func _stand(turn: float) -> void:
	var pl := game.planet
	var pool := pl.shape.pool
	var gate: Vector3 = pl.get_node("CrocPool").global_position
	var way := (gate - pool * gate.dot(pool)).normalized().rotated(pool, turn)
	p.place_at((pool + way * (TerrainShape.POOL + 2.5) / pl.radius).normalized(), 0.3)
	p.look_toward(pool * pl.radius)


func _pool() -> void:
	var guards := fauna.guards
	for g in guards:
		g.set_process(true)
	Progress.mode = "normal"
	_check("ba con cá sấu canh hồ", guards.size() == 3)
	var bog: CrocPool = game.planet.get_node("CrocPool")
	# Bình thuốc cho không cạnh biển.
	p.place_at(bog._flask.global_position.normalized(), 0.3)
	await _wait(0.8)
	var had := Progress.item_count("cloak")
	_check("cạnh biển có bình thuốc: " + game.touch.prompt, "che giấu" in game.touch.prompt)
	await _tap(KEY_F)
	await _wait(0.2)
	_check("lấy được một bình", Progress.item_count("cloak") == had + 1 and not bog._flask.visible)
	await _tap(KEY_F)
	await _wait(0.2)
	_check("chỉ lấy được một lần", Progress.item_count("cloak") == had + 1)
	f.cancel()
	game.calm_beasts = false
	await _wait(0.2)
	_check("tới gần hồ thì được nhắc: " + game.events.fx._title.text, "CÁ SẤU CANH HỒ" == game.events.fx._title.text)
	# Không uống thuốc: đứng đâu quanh hồ cũng bị ngắt câu. Phao rơi xuống thì giữ nguyên trạng thái chờ cho chắc.
	var broken := 0
	var most := 0
	var slow := 0.0
	for i in 6:
		Progress.hp = 100.0
		fauna.grace = 0.0
		p.stun = 0.0
		for g in guards:
			g._turn(Hunter.Mood.ROAM)
			g.dir = g.home
		_stand(i * TAU / 6.0)
		await _wait(1.0)
		last = ""
		await _cast(0.5)
		var t := 0.0
		while t < 14.0 and f.busy() and Progress.hp == 100.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			if f.state == Fishing.State.WAIT:
				f._clock = 0.0
			most = maxi(most, guards.filter(func(g: Hunter) -> bool: return g.mood in [Hunter.Mood.CHASE, Hunter.Mood.AIM, Hunter.Mood.STRIKE]).size())
		var ok := f.state == Fishing.State.IDLE and Progress.hp < 100.0 and "cá sấu" in last.to_lower() and "tuột mất dây" in last
		broken += int(ok)
		slow = maxf(slow, t)
		if not ok:
			print("  hướng %d: %.1f giây, trạng thái %d, máu %.0f, %s, thú %s" % [i, t, f.state, Progress.hp, last, guards.map(func(g: Hunter) -> int: return g.mood)])
	_check("không uống thuốc thì bị ngắt câu (%d/6, lâu nhất %.1f giây): %s" % [broken, slow, last], broken == 6)
	_check("mỗi lúc chỉ một con ra tay", most == 1)
	# Chạy xa hồ thì nó thôi.
	p.place_at(fauna.beside(game.planet.shape.pool, 1.0, TerrainShape.POOL + 40.0), 0.3)
	await _wait(6.0)
	_check("rời xa hồ thì không bị đuổi theo", guards.all(func(g: Hunter) -> bool: return g.mood == Hunter.Mood.ROAM and g.dir.distance_to(game.planet.shape.pool) * game.planet.radius < TerrainShape.POOL + Hunter.SHORE + 1.0))
	# Uống thuốc rồi câu trọn một con.
	Progress.hp = 100.0
	var won := 0
	var hurt := 0
	for i in 5:
		_stand(0.4 + i)
		game.vitals.cloak = 0.0
		Progress.give("cloak", 1)
		game.vitals.use("cloak")
		await _wait(0.8)
		var hits := fauna.hits
		await _hook()
		hurt += fauna.hits - hits
		if f.state != Fishing.State.REEL:
			continue
		# Đang giằng co, và vài giây sau đó, thì không cần thuốc.
		game.vitals.cloak = 0.0
		await Angler.play(f, 1.0)
		await _wait(1.0)
		won += int(f.state == Fishing.State.SHOW)
		_check("giằng co và một giây sau đó không bị đánh", fauna.hits == hits and not fauna.prey())
		f.cancel()
		await _wait(0.1)
		game.vitals.cloak = 10.0
	_check("uống thuốc thì câu yên (%d con, bị đánh %d lần)" % [won, hurt], won >= 3 and hurt == 0)
	# Sắp hết thuốc thì nhắc.
	game.vitals.cloak = 5.3
	await _wait(0.6)
	_check("còn 5 giây tàng hình thì nhắc: " + _said, "5 giây" in _said)
