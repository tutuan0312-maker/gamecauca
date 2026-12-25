extends "res://Tests/Checks.gd"
## Khu khó: có người máy tự nhảy từ bệ này sang bệ kia để chắc chắn là vượt qua được.
## godot --headless --fixed-fps 60 --path . res://Tests/ZoneChecks.tscn -- goc

var zone: HardZone
var falls := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	game.vitals.god = false
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		zone = game.planet.zone
		await _wait(0.3)
		await _basics(id)
		await call("_" + id)
		await _prize(id)
		await _die_inside()
	_check("nghe được đủ thứ tiếng (%d loại)" % Sound.heard.size(), Sound.heard.size() >= 15)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _enter() -> void:
	p.put(zone.gate_point())
	p.look_toward(zone.middle())
	Progress.hp = 100.0
	await _wait(0.5)


func _drop_in(at: Vector3) -> void:
	await _into_zone(zone, at)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _lamp(i: int) -> Vector3:
	return zone.lamps[i].at + zone.lamps[i].at.normalized() * 0.3


func _basics(id: String) -> void:
	var gap := zone.center.angle_to(game.planet.spawn_dir) * game.planet.radius
	_check("%s: %s, cách chỗ xuất phát %.0f m" % [id, zone.info.name, gap], gap > 45.0 and zone.lamps.size() == 3 and not zone.chest.is_empty())
	await _enter()
	_check("đứng vững ở lối vào", p.is_on_floor() and not game.vitals.dead and p.global_position.distance_to(zone.gate_point()) < 3.0)
	_check("chỗ bắt đầu nằm ngoài vòng, vòng nằm trong tầm mối nguy", not zone.inside and not p.no_fly and zone.reach(zone.gate_point()) > zone.info.wide)
	await _drop_in(_lamp(0))
	await _wait(0.4)
	_check("trong khu: khoá đai tên lửa, thắp đèn 1", zone.inside and p.no_fly and zone.lit == 1)
	await _tap(KEY_SPACE)
	await _wait(0.25)
	await _tap(KEY_SPACE)
	_check("nhảy thêm trên không không bật được đai", p.mode == Player.Mode.WALK)
	var on := 0
	for i in 3:
		p.put(zone.lamps[i].at + zone.lamps[i].at.normalized() * 0.3)
		await _wait(0.4)
		on += int(p.is_on_floor())
	_check("ba cột đèn đều đứng được, thắp theo thứ tự", on == 3 and zone.lit == 3)
	# Rời khu thì mọi thứ trở lại như đầu.
	p.place_at(planet_far(), 0.5)
	await _wait(0.6)
	_check("ra khỏi khu: đai dùng được, đèn tắt", zone.lit == 0 and not p.no_fly and not zone.inside)
	await _ring_rules()


## Luật của vòng: bước ra là mất đèn, không vào lại từ trên trời, bị đòn hất thì không mất, không gọi tàu.
func _ring_rules() -> void:
	var door := zone.polar(zone.gate_point())
	var wide: float = zone.info.wide
	zone.calm = true
	await _enter()
	await _drop_in(_lamp(0))
	await _wait(0.4)
	var one := zone.lit
	p.put(zone.spot(door.x, wide - 0.3, zone.high(zone.gate_point())))
	await _frames(2)
	var kept := zone.lit
	p.put(zone.spot(door.x, wide + 0.3, zone.high(zone.gate_point())))
	await _frames(2)
	_check("sát mép trong vẫn còn đèn, bước ra là đèn tắt ngay (%d, %d, %d)" % [one, kept, zone.lit], one == 1 and kept == 1 and zone.lit == 0 and not p.no_fly and "đèn tắt hết" in game.events.fx._title.text)
	# Thắp đèn 1, ra ngoài, bay lên rồi thả xuống đèn 2.
	await _drop_in(_lamp(0))
	await _wait(0.4)
	p.put(zone.spot(door.x + 1.2, wide + 6.0, 20.0))
	await _frames(3)
	p.put(zone.lamps[1].at + zone.lamps[1].at.normalized() * 17.0)
	await _frames(2)
	p.velocity = -p.up_direction * 9.0
	await _wait(1.6)
	_check("từ trên trời rơi xuống đèn 2: bị đưa về lối vào, không trừ máu", zone.lit == 0 and not zone.inside and Progress.hp >= 99.0 and p.global_position.distance_to(zone.gate_point()) < 3.0)
	# Đi bộ vào từ phía khác cũng không tính.
	p.put(zone.spot(door.x + 1.5, wide - 1.0, 0.5 if zone is StormIsle else INF))
	await _wait(0.5)
	_check("vào từ phía khác thì cũng về lối vào", not zone.inside and p.global_position.distance_to(zone.gate_point()) < 3.0)
	# Gọi tàu trong khu.
	await _drop_in(_lamp(0))
	await _wait(0.4)
	game.ship.call_here()
	await _wait(0.2)
	_check("trong khu không gọi tàu được", game.ship.state == Ship.State.STOWED and game.trial())
	game.ship.state = Ship.State.HOVER
	game.ship.global_position = p.global_position + p.up_direction * 8.0
	await _wait(0.1)
	var refused := not game.ship.can_board()
	await _wait(1.6)
	_check("tàu đang đỗ sẵn thì tự cất, không lên được", refused and game.ship.state == Ship.State.STOWED)
	# Bị đòn hất văng ra ngoài thì cũng mất hết đèn.
	Progress.hp = 100.0
	var edge := zone.spot(door.x, wide - 0.5, zone.high(zone.gate_point()))
	p.put(edge)
	await _frames(2)
	zone._grace = 0.0
	var out := (edge - zone.middle()).normalized()
	zone.harm(5.0, "thử", out * 9.0 + p.up_direction * 4.0, 0.3)
	var had := zone.lit
	await _wait(0.5)
	_check("bị đòn hất văng ra khỏi vòng: đèn tắt hết", had == 1 and zone.lit == 0 and Progress.hp < 100.0)
	Progress.hp = 100.0
	zone.calm = false
	p.place_at(planet_far(), 0.5)
	await _wait(0.3)


func _die_inside() -> void:
	_again()
	zone.calm = true
	await _drop_in(_lamp(0))
	await _wait(0.4)
	var one := zone.lit
	Progress.hp = 1.0
	zone._grace = 0.0
	zone.harm(50.0, "thử")
	await _wait(0.3)
	_check("gục trong khu: hết cấm bay, đèn tắt", one == 1 and game.vitals.dead and not p.no_fly and not game.trial() and zone.lit == 0)
	await _until(func() -> bool: return not game.vitals.dead, 60.0)
	await _wait(0.5)
	_check("tỉnh dậy thì bay được", not p.no_fly and not p.boxed)


func planet_far() -> Vector3:
	return zone.center.rotated(zone.center.cross(zone.gate).normalized(), 110.0 / game.planet.radius)


## Khu trở lại nguy hiểm như lúc chưa mở rương.
func _again() -> void:
	Progress.chests.clear()
	zone.opened = false
	zone.reset()


func _prize(id: String) -> void:
	_again()
	Progress.zones.clear()
	await _drop_in(zone.chest.at + zone.chest.at.normalized() * 1.2)
	zone.lit = 3
	var before := Progress.gemi
	p.put(zone.chest.at + zone.chest.at.normalized() * 1.2)
	await _wait(0.5)
	_check("tới rương: nhắc bấm F, chưa tự mở", not zone.opened and game.touch.prompt == "F: mở rương")
	await _tap(KEY_F)
	await _wait(0.1)
	_check("mở rương: +%d gemi, ghi nhận đã vượt" % (Progress.gemi - before), zone.opened and Progress.gemi - before == HardZone.FIRST_PRIZE and Progress.zones[id] == 1 and not p.no_fly)
	await _wait(1.0)
	_check("mở rồi thì khu yên lại", not zone.dangerous() and zone._shell.is_empty())
	_check("rương nghỉ đúng 3 phút (%s)" % game.touch.prompt, zone.rest() > 170.0 and zone.rest() <= 180.0 and "đầy lại sau" in game.touch.prompt)
	await _tap(KEY_F)
	var same := HardZone.create(id)
	same.planet = zone.planet
	same.info = zone.info
	same.wake(game)
	_check("rời hành tinh rồi quay lại thì rương vẫn đang nghỉ", same.opened and Progress.zones[id] == 1)
	same.free()
	Progress.chests.clear()
	p.place_at(planet_far(), 0.5)
	await _wait(0.6)
	_check("một lúc sau khu nguy hiểm trở lại", not zone.opened and zone.lit == 0)


# ---------------------------------------------------------------- người máy

## Đi tới một điểm; jump: nhảy khi ra tới mép bệ đang đứng (cách tâm bệ `edge` mét).
func _go(to: Vector3, jump: bool, edge := 1.2, near := 0.7, run := false) -> bool:
	var from := p.global_position
	var up := p.up_direction
	Input.action_press("move_forward")
	if run:
		Input.action_press("boost")
	var last := from
	var jumped := false
	var arrived := false
	for i in 420:
		up = p.up_direction
		var flat := to - p.global_position
		flat -= up * flat.dot(up)
		if flat.length() < near and (p.is_on_floor() or not jump):
			arrived = true
			break
		p._forward = flat.normalized()
		# Trên không: gần tới đích thì thả phím cho khỏi quá đà.
		var speed := (p.velocity - up * p.velocity.dot(up)).length()
		if jump and jumped and not p.is_on_floor() and flat.length() < speed * speed / 36.0 + 0.2:
			Input.action_release("move_forward")
			Input.action_release("boost")
		elif not Input.is_action_pressed("move_forward"):
			Input.action_press("move_forward")
		if jump and not jumped and p.is_on_floor() and p.global_position.distance_to(from) > edge - 0.3 and speed > 5.5:
			Input.action_press("jump")
			jumped = true
		elif jumped and Input.is_action_pressed("jump"):
			Input.action_release("jump")
		if jumped and p.is_on_floor() and i > 30 and flat.length() > near and p.velocity.dot(up) <= 0.1:
			# Đã đáp nhưng còn xa tâm: đi bộ nốt.
			if flat.length() < 2.6:
				Input.action_press("move_forward")
		await get_tree().physics_frame
		if p.global_position.distance_to(from) > 40.0 or game.vitals.dead:
			break
		if p.global_position.distance_to(last) > 2.0:
			break  # rơi, vừa bị đưa về chỗ an toàn
		last = p.global_position
	Input.action_release("move_forward")
	Input.action_release("boost")
	Input.action_release("jump")
	return arrived


## Đi hết một chuỗi bệ, rơi thì đi lại từ đèn gần nhất. route: [{at, r, lamp}].
func _hop(route: Array, wait_for := Callable()) -> void:
	falls = 0
	var i := 0
	var tries := 0
	while i < route.size() and tries < 90:
		tries += 1
		Progress.hp = 100.0
		if wait_for.is_valid():
			await wait_for.call(i)
		var edge: float = route[i - 1].r - 0.35 if i > 0 else route[0].get("first", 3.2)
		var ok: bool = await _go(route[i].at, true, edge, 0.9)
		if ok:
			i += 1
			continue
		falls += 1
		print("   hụt ở bệ %d, còn cách %.1f m, vận tốc %.1f" % [i, p.global_position.distance_to(route[i].at), p.velocity.length()])
		await _wait(0.8)
		# Đang đứng gần bệ nào thì đi tiếp từ đó.
		i = 0
		for k in route.size():
			if p.global_position.distance_to(route[k].at) < route[k].r + 0.6:
				i = k + 1
	_check("người máy vượt hết %d bệ, rơi %d lần, thắp %d đèn" % [route.size(), falls, zone.lit], i == route.size() and zone.lit == 3)


func _goc() -> void:
	await _enter()
	var pads: HopPads = zone.pads
	var one := pads.pads[1]
	zone.calm = true
	await _drop_in(one.at.origin + one.at.basis.y * 0.3)
	await _wait(4.0)
	_check("khu tắt nguy hiểm thì mây không tan", one.gone < 0.0)
	zone.calm = false
	var hp := Progress.hp
	var t := await _until(func() -> bool: return one.gone >= 0.0, 6.0)
	_check("mây tan sau %.1f giây đứng yên" % t, t > 1.5 and t < 3.2)
	await _until(func() -> bool: return Progress.hp < hp, 6.0)
	await _wait(0.6)
	_check("rơi thì mất %.0f máu và về lối vào" % (hp - Progress.hp), hp - Progress.hp >= 11.0 and p.global_position.distance_to(zone.gate_point()) < 3.0)
	await _wait(5.5)
	_check("mây hiện lại", one.gone < 0.0)
	await _hop(_pad_route(pads))
	_again()
	zone.hush()  # bỏ đòn còn dở ở bệ trước
	await _drop_in(zone.lamps[0].at + zone.center * 0.3)
	var t2 := await _until(func() -> bool: return not zone._shell.is_empty(), 12.0)
	_check("sét đánh thành chùm %d tia" % (1 + zone._volley.size()), zone._volley.size() == 1 + Rules.crowd())
	hp = Progress.hp
	await _wait(3.0)
	_check("sét đánh vào vòng đỏ, đứng yên mất %.0f máu" % (hp - Progress.hp), t2 < 12.0 and hp - Progress.hp >= 19.0)


func _pad_route(pads: HopPads) -> Array:
	var out := []
	for i in range(0, pads.pads.size()):
		if zone is StormIsle and i == 0:
			continue
		out.append({at = pads.pads[i].at.origin, r = pads.pads[i].r, first = 1.6})
	return out


func _nuoc() -> void:
	var sharks := game.planet.fauna.animals.filter(func(a: Node3D) -> bool: return a is Hunter and a.home.distance_to(zone.center) * game.planet.radius < 40.0)
	_check("bốn con cá mập tuần trong khu", sharks.size() == 4)
	await _enter()
	await _hop(_pad_route(zone.pads))


func _lua() -> void:
	var c: Crater = zone
	await _drop_in(_lamp(0))
	var most := -9.0
	var least := 9.0
	for i in 40:
		await _wait(0.5)
		most = maxf(most, c.tide)
		least = minf(least, c.tide)
	_check("dung nham lên xuống từ %.1f tới %.1f m" % [least, most], most > Crater.PEAK - 0.2 and least < Crater.LOW + 0.1 and most < Crater.TOP - 0.3 and most < Crater.GATE - 0.5)
	var hp := Progress.hp
	await _drop_in(zone.spot(0.8, 8.0, 1.0))
	await _wait(1.5)
	_check("rơi vào dung nham mất %.0f máu, vẫn giữ đèn" % (hp - Progress.hp), hp - Progress.hp >= 21.0 and zone.lit == 1)
	zone.reset()
	await _enter()
	var route := []
	var from := Vector2(deg_to_rad(-6.0), 23.0)
	for stop in Crater.STOPS:
		var to := Vector2(deg_to_rad(stop.x), stop.y)
		for i in Crater.DIP.size():
			var k := from.lerp(to, (i + 1.0) / 6.0)
			route.append({at = zone.spot(k.x, k.y, Crater.DIP[i]), r = 1.55, first = 1.6})
		route.append({at = zone.spot(to.x, to.y, Crater.TOP), r = 2.4})
		from = to
	route.append({at = zone.spot(from.x, 10.4, 3.2), r = 1.5})
	route.append({at = zone.spot(from.x + 0.2, 5.9, 3.9), r = 1.3})
	route.append({at = zone.spot(0.0, 0.0, 4.6), r = 2.9})
	# Đứng ở trụ có đèn thì chờ dung nham rút hết rồi mới đi.
	await _hop(route, func(i: int) -> void:
		if i % 6 == 0:
			await _until(func() -> bool: return c.tide <= Crater.LOW + 0.05 and c._t < 1.2, 25.0))


func _bang() -> void:
	var c: CrackedLake = zone
	await _enter()
	var plates := c.plates
	print("   %d tảng băng" % plates.pads.size())
	# Người máy tìm đường qua các tảng còn nguyên, mỗi bước không quá xa.
	falls = 0
	var goals := [zone.lamps[0].at, zone.lamps[1].at, zone.lamps[2].at, zone.chest.at]
	var g := 0
	for tries in 90:
		if g >= goals.size():
			break
		Progress.hp = 100.0
		var step := _next_plate(plates, goals[g])
		var on_goal: bool = step.at.distance_to(goals[g]) < 0.1
		var ok: bool = await _go(step.at, true, 0.5 if plates.standing >= 0 else 1.2, 1.2)
		if not ok:
			falls += 1
			await _wait(0.8)
		elif on_goal:
			g += 1
	_check("người máy qua hết hồ băng, rơi %d lần, thắp %d đèn" % [falls, zone.lit], g == goals.size() and zone.lit == 3)


func _next_plate(plates: HopPads, goal: Vector3) -> Dictionary:
	# Tìm đường ngắn nhất theo số bước (mỗi bước nhảy dưới 9 m), trả về bước đầu.
	var nodes: Array[Vector3] = [goal]
	for pad in plates.pads:
		if pad.gone < 0.0 and pad.t <= 0.0:
			nodes.append(pad.at.origin)
	var cost: Array[float] = []
	cost.resize(nodes.size())
	cost.fill(INF)
	cost[0] = 0.0
	var open := [0]
	while not open.is_empty():
		var a: int = open.pop_front()
		for b in nodes.size():
			var far := nodes[a].distance_to(nodes[b])
			if far < 8.5 and cost[a] + 1.0 + far * 0.05 < cost[b] - 0.001:
				cost[b] = cost[a] + 1.0 + far * 0.05
				open.append(b)
	var best := {at = goal}
	var least := INF
	for i in nodes.size():
		var far := p.global_position.distance_to(nodes[i])
		if far > 2.0 and far < 9.0 and cost[i] + far * 0.05 < least:
			least = cost[i] + far * 0.05
			best = {at = nodes[i]}
	return best


func _tau() -> void:
	var c: EngineCore = zone
	await _enter()
	await _drop_in(zone.spot(0.5, 15.0) + zone.center * 0.2)
	var hp := Progress.hp
	await _until(func() -> bool: return Progress.hp < hp, 14.0)
	_check("đứng yên thì bị tia quét, mất %.0f máu" % (hp - Progress.hp), hp - Progress.hp >= 14.0)
	await _enter()
	var spots: Array = zone.lamps.map(func(l: Dictionary) -> Vector3: return l.at)
	spots.append(zone.chest.at)
	var hits := 0
	var start := Time.get_ticks_msec()
	for to: Vector3 in spots:
		Progress.hp = 100.0
		var before := Progress.hp
		for i in 2400:
			var up := p.up_direction
			var flat := to - p.global_position
			flat -= up * flat.dot(up)
			if flat.length() < 1.6 and p.is_on_floor():
				break
			# Lõi ở giữa chắn đường thì đi vòng.
			var at := zone.polar(p.global_position)
			var out := (p.global_position - zone.middle())
			out = (out - up * out.dot(up)).normalized()
			if at.y < 7.0 and flat.normalized().dot(out) < -0.5:
				flat = up.cross(out) * 3.0
			p._forward = flat.normalized()
			Input.action_press("move_forward")
			var soon := false
			for b in c.beams:
				if b.high or b.on < 1.0:
					continue
				var a: float = b.off + c.turn
				var ahead := wrapf(at.x - a, 0.0, TAU)
				soon = soon or ahead / (EngineCore.PACE[c.lit] / c.ease_time()) < 0.35
				# Tia ở ngay phía trước mà mình chạy nhanh hơn nó thì cũng phải nhảy.
				soon = soon or absf(wrapf(at.x - a, -PI, PI)) * at.y < 1.5
			if soon and p.is_on_floor():
				Input.action_press("jump")
			else:
				Input.action_release("jump")
			await get_tree().physics_frame
			if Progress.hp < before:
				hits += 1
				Progress.hp = 100.0
		Input.action_release("move_forward")
		Input.action_release("jump")
		await _wait(0.2)
	_check("người máy tới đủ ba đèn và rương, trúng tia %d lần" % hits, zone.lit == 3 and hits < 9)
	zone.opened = false


func _bun() -> void:
	var c: CrocMarsh = zone
	var crocs := game.planet.fauna.animals.filter(func(a: Node3D) -> bool: return a is Hunter and a.home.distance_to(zone.center) * game.planet.radius < 40.0)
	_check("%d con cá sấu, %d đống cành khô" % [crocs.size(), c.twigs.size()], crocs.size() == 13 and c.twigs.size() > 18)
	game.calm_beasts = false
	await _enter()
	await _drop_in(c.twigs[0].at + zone.center * 0.2)
	await _wait(0.3)
	Input.action_press("move_forward")
	await _wait(0.12)
	Input.action_release("move_forward")
	var t := await _until(func() -> bool: return c.twigs[0].broken or c.alarm != "", 2.0)
	await _wait(0.6)
	_check("giẫm cành khô thì cá sấu thức", c.twigs.any(func(w: Dictionary) -> bool: return w.broken) and t < 2.0 and c.alarm != "")
	# Lần khẽ qua đầm: tránh cành khô và cá sấu.
	zone.reset()
	for one: Hunter in crocs:
		one._turn(Hunter.Mood.ROAM)
		one.dir = one.home
	game.planet.fauna.noise = 0.0
	await _enter()
	var spots: Array = zone.lamps.map(func(l: Dictionary) -> Vector3: return l.at)
	spots.append(zone.chest.at)
	var bitten := 0
	var dodge := 0
	for to: Vector3 in spots:
		for i in 2400:
			var up := p.up_direction
			var flat := to - p.global_position
			flat -= up * flat.dot(up)
			if flat.length() < 1.9:
				break
			var way := flat.normalized()
			for one: Hunter in crocs:
				way += _shove(p.global_position - one.global_position, up, 8.0, 2.6, way)
			for w in c.twigs:
				if not w.broken:
					way += _shove(p.global_position - w.at, up, 2.4, 2.2, way)
			if p.velocity.length() < 0.5 and i > 20:
				dodge = 40  # vướng gốc cây thì đi vòng như người thật
			if dodge > 0:
				dodge -= 1
				way = way.rotated(up, 1.3)
			p._forward = (way - up * way.dot(up)).normalized()
			Input.action_press("move_forward")
			await get_tree().physics_frame
			if Progress.hp < 60.0:
				bitten += 1
				Progress.hp = 100.0
		Input.action_release("move_forward")
		await _wait(0.2)
	_check("người máy lần khẽ qua đầm, bị đớp %d lần" % bitten, zone.lit == 3 and bitten < 5)
	game.calm_beasts = true
	zone.opened = false


## Lực né một chướng ngại: đẩy ra và lái sang bên.
func _shove(off: Vector3, up: Vector3, far: float, power: float, way: Vector3) -> Vector3:
	off -= up * off.dot(up)
	var gap := off.length()
	if gap > far or gap < 0.05 or off.normalized().dot(way) > 0.3:
		return Vector3.ZERO
	var side := up.cross(off.normalized())
	return (off.normalized() * 0.7 + side * signf(side.dot(way) + 0.001)) * power * (1.0 - gap / far)


func _cat() -> void:
	var c: AntlionValley = zone
	await _enter()
	var stones := c.find_children("*", "StaticBody3D", true, false).size()
	_check("thung lũng có %d phiến đá" % stones, stones >= 30)
	# Bước vào phễu: bị kéo xuống rồi bị kẹp.
	var pit: Vector3 = game.planet.shape.pits[0]
	var brink := (pit + zone.gate * 3.6 / game.planet.radius).normalized()
	await _drop_in(brink * (game.planet.floor_radius(brink) + 0.2))
	var hp := Progress.hp
	var t := await _until(func() -> bool: return Progress.hp < hp, 6.0)
	_check("phễu cát kéo vào rồi kẹp sau %.1f giây, mất %.0f máu" % [t, hp - Progress.hp], hp - Progress.hp >= 13.0)
	await _wait(1.0)
	# Chạy trên cát thì gọi sâu cát.
	await _enter()
	c.noise = 0.0
	c._ear = 0.0
	await _drop_in(zone.spot(1.9, 5.8) + zone.center * 0.2)
	Progress.hp = 100.0
	c.noise = 0.98
	p.look_toward(zone.spot(1.9, 14.0))
	Input.action_press("move_forward")
	Input.action_press("boost")
	await _until(func() -> bool: return c.worm.busy, 4.0)
	Input.action_release("move_forward")
	Input.action_release("boost")
	await _wait(0.1)
	_check("chạy ồn thì sâu cát tới", c.worm.busy and c.worm._boil.visible and game.hud.threat.level == 2)
	p.put(c.worm.zone.center + zone.center * 0.2)
	await _until(func() -> bool: return Progress.hp < 100.0, 4.0)
	_check("đứng yên trong vòng đỏ mất %.0f máu và bị hất lên" % (100.0 - Progress.hp), 100.0 - Progress.hp >= 44.0 and p.velocity.dot(p.up_direction) > 6.0)
	await _until(func() -> bool: return not c.worm.busy, 8.0)
	# Đứng trên đá thì an toàn.
	c.noise = 0.9
	p.put(zone.at_deg(AntlionValley.SLABS[2]) + zone.center * 0.8)
	await _wait(3.0)
	_check("đứng trên đá thì tiếng động giảm dần (%.2f)" % c.noise, c.noise < 0.65 and not c.worm.busy)
	# Đi bộ khẽ tới ba đèn, tránh các phễu, đứng yên khi sâu cát nghe.
	zone.reset()
	await _enter()
	Progress.hp = 100.0
	var spots: Array = zone.lamps.map(func(l: Dictionary) -> Vector3: return l.at)
	spots.append(zone.chest.at)
	var woke := 0
	for to: Vector3 in spots:
		var stuck := 0
		for i in 3600:
			var up := p.up_direction
			var flat := to - p.global_position
			flat -= up * flat.dot(up)
			if flat.length() < 1.2 and p.is_on_floor():
				break
			var way := flat.normalized()
			for d: Vector3 in game.planet.shape.pits:
				way += _shove(p.global_position - d * p.global_position.length(), up, 6.6, 3.2, way)
			p._forward = (way - up * way.dot(up)).normalized()
			if c._ear > AntlionValley.LISTEN - 0.4:
				Input.action_release("move_forward")
			else:
				Input.action_press("move_forward")
				# Vướng mép đá thì nhảy lên.
				stuck = stuck + 1 if p.velocity.length() < 2.0 else 0
				if stuck > 12:
					Input.action_press("jump")
					stuck = 0
				else:
					Input.action_release("jump")
			woke += int(c.worm.warn == 0.0 and c.worm.busy)
			await get_tree().physics_frame
		Input.action_release("move_forward")
		Input.action_release("jump")
		await _wait(0.2)
	_check("người máy đi khẽ qua thung lũng, thắp %d đèn, còn %.0f máu" % [zone.lit, Progress.hp], zone.lit == 3 and Progress.hp > 40.0)
	zone.opened = false
	# Ở xa: sâu cát tự trồi lên cho thấy.
	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(0.5)
	c._show = 0.0
	await _wait(0.5)
	_check("sâu cát trồi lên ở xa, cách %.0f m, không đánh ai" % p.global_position.distance_to(c.worm.zone.center), c.worm.busy and c.worm.spectacle and p.global_position.distance_to(c.worm.zone.center) > 50.0)
