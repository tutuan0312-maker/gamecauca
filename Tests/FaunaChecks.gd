extends "res://Tests/Checks.gd"
## Động vật, tham số là các hành tinh cần kiểm tra:
## godot --headless --fixed-fps 60 --path . res://Tests/FaunaChecks.tscn -- cat bang

var fauna: Fauna


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	game.vitals.god = false
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await _wait(0.3)
		fauna = game.planet.fauna
		await _tame(id)
		await _picnic(id)
		for kind: String in Fauna.KINDS:
			if Fauna.KINDS[kind].planet == id and Fauna.KINDS[kind].has("sight"):
				await _hunt(id, kind)
	_check("nghe được đủ thứ tiếng (%d loại)" % Sound.heard.size(), Sound.heard.size() >= 25)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


## Ngồi ghế thì ăn vặt được một lần, ba phút sau mới có tiếp; trên cổ rùa thì gãi mai.
func _picnic(id: String) -> void:
	# Chỗ bằng phẳng, không phải chỗ câu (ở đó F là quăng câu).
	for i in 40:
		p.place_at(fauna.beside(game.planet.spawn_dir, i * 2.4, i * 1.5), 0.3)
		await _wait(0.8)
		if p.is_on_floor() and p.get_floor_normal().dot(p.up_direction) > 0.9 and not game.planet.at_spot(p.global_position):
			break
	Progress.hp = 50.0
	game.touch._snack = 0.0
	await _tap(KEY_Z)
	await _wait(1.6)
	var told := game.touch.prompt
	if "quạ" in told:
		await _tap(KEY_F)
		await _wait(0.2)
		told = game.touch.prompt
	await _tap(KEY_F)
	await _wait(0.2)
	_check("ngồi ghế: %s, máu lên %.0f, vẫn ngồi yên" % [told, Progress.hp], told == "F: " + Touch.SNACKS[id][0] and Progress.hp >= 59.0 and p.chair.used and not p.fishing.busy() and game.touch.prompt == "")
	await _tap(KEY_Z)
	await _wait(0.4)
	Progress.hp = 100.0
	if id == "nuoc":
		var t := game.planet.shape.turtles[0]
		p.place_at((t.dir + t.ahead * 18.0 / game.planet.radius).normalized(), 0.4)
		await _wait(0.8)
		_check("đứng gần cổ rùa: " + game.touch.prompt, "rùa già" in game.touch.prompt)
		await _tap(KEY_F)
		await _wait(0.1)
		_check("gãi một lần rồi thôi", game.touch.prompt == "" and Progress.tally.get("pet_turtle", 0) == 1)


func _of(kind: String) -> Array:
	return fauna.animals.filter(func(a: Node3D) -> bool: return a is Animal and a.kind == kind)


## Lại gần thì có lời nhắc, bấm F thì nó quý và đi theo; quạ thì được cho ăn.
func _pet(one: Animal) -> void:
	p.place_at(fauna.beside(one.dir, 1.0, 1.6), 0.2)
	await _wait(0.4)
	p.place_at(fauna.beside(one.dir, 1.0, 1.6), 0.2)
	await _wait(0.1)
	var told := game.touch.prompt
	await _tap(KEY_F)
	_check("%s: %s, bấm F thì quý bạn" % [one.info.name, told], "vuốt ve" in told and fauna.animals.any(func(a: Node3D) -> bool: return a is Animal and a.friend > 20.0) and int(Progress.tally["pet_" + one.kind]) == 1)
	for a: Node3D in fauna.animals:
		if a is Animal and a.friend > 0.0:
			one = a
	p.place_at(fauna.beside(one.dir, 1.0, 9.0), 0.2)
	await _wait(5.0)
	var gap := one.global_position.distance_to(p.global_position)
	_check("nó đi theo (còn cách %.1f m)" % gap, gap < 6.0)


## Thú hiền: đủ số, gần chỗ xuất phát có một đàn, không đứng dưới nước hay lơ lửng, bị đuổi thì chạy.
func _tame(id: String) -> void:
	for kind: String in Fauna.KINDS:
		var info: Dictionary = Fauna.KINDS[kind]
		if info.planet != id or info.has("sight"):
			continue
		var list := _of(kind)
		var near := INF
		for a: Animal in list:
			near = minf(near, a.dir.distance_to(game.planet.spawn_dir) * game.planet.radius)
		_check("%s: %d con, gần nhất cách chỗ xuất phát %.0f m" % [info.name, list.size(), near], list.size() >= info.groups * 2 and near < 75.0)
		var one: Animal = list[0]
		p.place_at(fauna.beside(one.dir, 0.0, 14.0), 0.3)
		await _wait(4.0)
		var wet := 0
		var off := 0.0
		for a: Animal in list:
			wet += int(kind != "butterfly" and game.planet.shape.liquid_depth(a.dir) > 0.4)
			if a.visible and a._far < 60.0 and a.lift == 0.0:
				var hit := a._ray(a.dir * (a._ground + 1.5), a.dir * (a._ground - 3.0))
				off = maxf(off, absf(hit.position.length() - a._ground) if hit else 0.0)
		_check("%s: không đứng dưới nước, chân lệch mặt đất nhiều nhất %.2f m" % [info.name, off], wet == 0 and off < 0.35)
		if Touch.PETS.has(kind):
			await _pet(one)
		if info.shy > 0.0:
			one.friend = 0.0
			var from := one.dir
			for i in 100:
				p.global_position = one.global_position + p.up_direction * 0.5 + one.head.cross(p.up_direction) * 2.0
				p.velocity = one.head * 6.0
				await get_tree().physics_frame
				if one.fear > 0.0 or one is Flyer and one._trip >= 0.0:
					break
			var ran: bool = one.fear > 0.0 or one is Flyer and one._trip >= 0.0
			p.place_at(p.global_position, 0.3)
			await _wait(2.5)
			_check("%s: giật mình thì bỏ chạy (%.0f m)" % [info.name, from.distance_to(one.dir) * game.planet.radius], ran and from.distance_to(one.dir) * game.planet.radius > 3.0)
	if id == "nuoc":
		var spout := false
		var whale: Whale = fauna.animals.filter(func(a: Node3D) -> bool: return a is Whale)[0]
		var free := 0
		for o in whale._open:
			free += o
		for k in 40:
			var at := Whale.TURN * k + 6.1
			if whale._open[posmod(int(at / Whale.LAP * Whale.STEPS), Whale.STEPS)] == 1:
				whale._t = at
				break
		whale._depth = -0.6
		p.place_at(whale._path(whale._t / Whale.LAP * TAU, -40.0), 20.0)
		for k in 40:
			await get_tree().process_frame
			spout = spout or whale.spouting
		_check("cá voi nổi được ở %d/%d đoạn đường bơi" % [free, Whale.STEPS], free > Whale.STEPS / 2)
		_check("cá voi nổi lên phun nước", spout)


## Đứng cạnh một con thú dữ ở chỗ trống, không bị đá che.
func _face_off(one: Hunter, far: float) -> void:
	one._turn(Hunter.Mood.ROAM)
	fauna.grace = 0.0
	Progress.hp = 100.0
	var best := fauna.beside(one.dir, 0.0, far)
	for i in 24:
		var d := fauna.beside(one.dir, i * TAU / 24.0, far)
		var up := one.dir
		var clear := one._ray(one.global_position + up * 1.6, d * (game.planet.floor_radius(d) + 1.6)).is_empty()
		if clear and game.planet.shape.liquid_depth(d) < 0.1 and absf(game.planet.floor_radius(d) - one._ground) < 3.0:
			best = d
			break
	p.place_at(best, 0.2)
	p.look_toward(one.global_position)


func _hunt(id: String, kind: String) -> void:
	var info: Dictionary = Fauna.KINDS[kind]
	var list := _of(kind)
	var near := INF
	for a: Animal in list:
		near = minf(near, a.dir.distance_to(game.planet.spawn_dir) * game.planet.radius)
	_check("%s: %d con, gần chỗ xuất phát nhất %.0f m" % [info.name, list.size(), near], list.size() >= 5 and near > 60.0)
	var one: Hunter = list[0]
	if id == "nuoc":
		# Đứng trên một lá sen lớn, cá mập ở ngay cạnh.
		var pad := game.planet.shape.nearest_pad(one.dir, 3.0)
		for i in 60:
			one.dir = fauna.beside(pad.dir, i * 0.4, 9.0)
			if one.allowed(one.dir):
				break
		one.home = one.dir
		p.place_at(pad.dir, 0.2)
	else:
		p.place_at(fauna.beside(one.dir, 0.0, 12.0), 0.3)
	await _wait(1.0)
	if id != "nuoc":
		_face_off(one, minf(info.sight * 0.6, 9.0) if not info.has("hear") else 3.6)
	_check("%s: lúc tắt thú dữ thì để yên" % info.name, not one._saw)
	game.calm_beasts = false
	var t := await _until(func() -> bool: return one.mood == Hunter.Mood.AIM, 12.0)
	_check("%s: phát hiện rồi vận đòn (%.1f giây)" % [info.name, t], one.mood == Hunter.Mood.AIM and game.hud.threat.level == 2)
	var hp := Progress.hp
	var began := Time.get_ticks_msec()
	var frames := 0
	while one.mood == Hunter.Mood.AIM and frames < 400:
		frames += 1
		await get_tree().physics_frame
	await _until(func() -> bool: return Progress.hp < hp or one.mood == Hunter.Mood.REST, 2.0)
	_check("%s: báo trước %.1f giây, đứng yên thì mất %.0f máu" % [info.name, frames / 60.0, hp - Progress.hp], absf(frames / 60.0 - Rules.now().hunt) < 0.2 and absf(hp - Progress.hp - info.hurt) < 0.5)
	await _wait(1.0)
	_check("%s: trúng một đòn thì được tha một lúc" % info.name, fauna.grace > 0.3 or Progress.hp == 100.0 - info.hurt)
	# Rời khỏi chỗ đòn rơi thì né được.
	one._special = false
	fauna.grace = 0.0
	one.dir = one.home
	if id == "nuoc":
		p.place_at(game.planet.shape.nearest_pad(one.dir, 3.0).dir, 0.2)
		one._turn(Hunter.Mood.ROAM)
		Progress.hp = 100.0
	else:
		_face_off(one, minf(info.sight * 0.6, 9.0) if not info.has("hear") else 3.6)
	await _until(func() -> bool: return one.mood == Hunter.Mood.AIM, 12.0)
	var aimed := one.mood == Hunter.Mood.AIM
	p.place_at(fauna.beside(one._spot.normalized(), 1.0 + p.global_position.normalized().distance_to(one.dir), minf(one.zone.radius, 3.0) + (4.5 if id == "nuoc" else 1.5)), 0.2)  # cạnh lá sen thì người trôi nhẹ về giữa lá
	await _until(func() -> bool: return one.mood == Hunter.Mood.REST, 5.0)
	_check("%s: ra khỏi chỗ đòn rơi thì không sao" % info.name, aimed and Progress.hp == 100.0)
	# Tàng hình thì nó bỏ cuộc.
	Progress.items.cloak = 1
	fauna.grace = 0.0
	game.vitals.cloak = 0.0
	game.vitals.use("cloak")
	await _wait(0.1)
	_check("uống thuốc che giấu", game.vitals.cloak > 40.0 and Progress.item_count("cloak") == 0)
	if id != "nuoc":
		_face_off(one, 5.0)
	await _wait(3.0)
	_check("%s: không thấy người tàng hình" % info.name, one.mood in [Hunter.Mood.ROAM, Hunter.Mood.REST] and Progress.hp == 100.0)
	game.vitals.cloak = 0.0
	# Đang giằng co với cá thì được để yên.
	p.fishing.state = Fishing.State.REEL
	_check("%s: đang giằng co thì không bị đánh" % info.name, not fauna.prey() and not fauna.strike(info, Vector3.ZERO, info.moves.values()[0]))
	p.fishing.state = Fishing.State.WAIT
	for state: int in [Fishing.State.WAIT, Fishing.State.BITE]:
		p.fishing.state = state
		_check("%s: đang chờ cá, cá cắn (%d) thì vẫn bị đánh và tuột cần" % [info.name, state], fauna.strike(info, Vector3.ZERO, info.moves.values()[0]) and p.fishing.state == Fishing.State.IDLE)
	game.calm_beasts = true
	p.stun = 0.0
	one._turn(Hunter.Mood.ROAM)
	await _wait(0.5)
