extends "res://Tests/Checks.gd"
## Kịch bản ẩn: người máy chơi thật từng cái, từ lúc đọc bia tới lúc nhận thưởng.
## godot --headless --fixed-fps 60 --path . res://Tests/SecretChecks.tscn -- goc

var s: Secret


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	game.vitals.god = false
	for id in OS.get_cmdline_user_args():
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
			p.spawn(game.planet)
		s = game.planet.secret
		await _wait(0.4)
		await _basics(id)
		var before := Progress.gemi
		await call("_" + id)
		await _wait(0.3)
		_check("xong: +%d gemi, được mặc %s" % [Progress.gemi - before, Looks.prize_name(id)], s.done() and Progress.gemi - before == Secret.GEMI and not s.active and Progress.looks.get(Looks.PRIZES[id].slot, "") == id)
		await _wait(1.5)
		_check("sau đó mọi thứ yên: không choáng, bay được", not p.no_fly or s.indoors() if s is PharaohTomb else not p.no_fly)
	_check("nghe được đủ thứ tiếng (%d loại)" % Sound.heard.size(), Sound.heard.size() >= 10)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _basics(id: String) -> void:
	var r := game.planet.radius
	var clue := s.clue_at.normalized()
	_check("%s: bia cách chỗ xuất phát %.0f m, kịch bản cách %.0f m" % [id, clue.angle_to(game.planet.spawn_dir) * r, s.center.angle_to(game.planet.spawn_dir) * r], clue.angle_to(game.planet.spawn_dir) * r < 36.0 and (id == "nuoc" or s.center.angle_to(game.planet.spawn_dir) * r > 34.0))
	_check("chưa đọc bia thì bản đồ không có chấm", not s.known())
	var side := clue.cross(s.gate).normalized()
	p.place_at((clue + side * 2.0 / r).normalized(), 0.3)
	await _wait(0.8)
	_check("đứng cạnh bia thì đọc được câu đố", s.known() and p.is_on_floor() and game.events.fx._title.text == "BIA ĐÁ CỔ")
	if id != "nuoc":
		var bump := 0.0
		for i in 24:
			var at := s.spot(i * 0.9, 1.0 + i)
			bump = maxf(bump, absf(s.high(at)))
		_check("khoảng đất phẳng, khô (lệch %.2f m)" % bump, bump < 0.6 and s.level > 1.0)


# ---------------------------------------------------------------- người máy

func _press_f() -> void:
	await _tap(KEY_F)
	await _wait(0.05)


## Đi về một điểm trong nhiều nhất `limit` giây. stop: gọi mỗi khung hình, trả về true thì đứng lại;
## bend: trả về điểm khác nếu phải tránh thứ gì đó.
func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Vào chỗ `door` rồi `deep`, ra `out`, từ cả ba góc nhìn: trong thì ép mắt mèo, ra thì trả đúng góc cũ.
func _views(where: String, door: Vector3, deep: Vector3, out: Vector3) -> void:
	var good := true
	for view in 3:
		p.first_person = view == 1
		p.front = view == 2
		p.put(out)
		await _wait(0.3)
		var before := not p.boxed and not p.no_fly
		p.put(door)
		await _frames(3)
		p.put(deep)
		await _wait(0.8)
		var mine := p.boxed and p.no_fly and p._cam_dist < 0.3 and not game.ship.can_board() and game.trial()
		await _tap(KEY_C)
		await _frames(2)
		game.ship.call_here()
		mine = mine and p.boxed and p._cam_dist < 0.3 and game.ship.state == Ship.State.STOWED
		p.put(out)
		await _wait(1.2)
		var back := not p.boxed and not p.no_fly and p.first_person == (view == 1) and p.front == (view == 2) and (p._cam_dist > 2.0) == (view != 1)
		good = good and before and mine and back
		if not (before and mine and back):
			print("   góc %d: trước %s, trong %s, ra %s, máy quay cách %.1f" % [view, before, mine, back, p._cam_dist])
	p.first_person = false
	p.front = false
	_check("%s: trong thì ép góc nhìn thứ nhất, cấm bay, C không đổi, không gọi tàu; ra thì trả đúng góc cũ" % where, good)
	# Gục bên trong.
	p.put(door)
	await _frames(3)
	p.put(deep)
	await _wait(0.3)
	var was := p.boxed
	game.vitals.hurt(9999.0, "thử")
	await _wait(0.4)
	var freed := game.vitals.dead and not p.no_fly and not p.boxed
	await _until(func() -> bool: return not game.vitals.dead, 60.0)
	await _wait(0.4)
	_check("%s: gục bên trong thì nhả góc nhìn và đai" % where, was and freed and not p.no_fly and not p.boxed)


func _go(to: Callable, near := 0.8, run := true, limit := 12.0, stop := Callable(), bend := Callable()) -> bool:
	var stuck := 0.0
	var arrived := false
	var dodge := 0.0
	for i in int(limit * 60.0):
		var goal: Vector3 = to.call()
		var up := p.up_direction
		var flat := goal - p.global_position
		flat -= up * flat.dot(up)
		if flat.length() < near and (s._shell.is_empty() or not bend.is_valid() or bend == _face_ghost or not s._mark.covers(p.global_position)):
			arrived = true
			break
		if stop.is_valid() and stop.call():
			break
		var way := flat.normalized()
		if bend.is_valid():
			way = bend.call(way)
		if dodge > 0.0:
			way = way.rotated(up, 1.1)
		dodge -= 1.0 / 60.0
		p._forward = way if way != Vector3.ZERO else p._forward
		_hold("move_forward", way != Vector3.ZERO)
		_hold("boost", run)
		_hold("jump", stuck > 0.5 and stuck < 0.6 and not s is SleepingDragon)
		stuck = stuck + 1.0 / 60.0 if way != Vector3.ZERO and p.velocity.length() < 1.0 and p.stun <= 0.0 else 0.0
		if stuck > 0.9:
			dodge = 0.7
			stuck = 0.0
		await get_tree().physics_frame
		if game.vitals.dead:
			break
	for key: String in ["move_forward", "boost", "jump"]:
		_hold(key, false)
	return arrived


func _hold(key: String, on: bool) -> void:
	if on != Input.is_action_pressed(key):
		if on:
			Input.action_press(key)
		else:
			Input.action_release(key)


## Chạy khỏi vòng đỏ đang nhắm vào mình.
func _avoid(way: Vector3) -> Vector3:
	if s._shell.is_empty():
		return way
	var up := p.up_direction
	var out := p.global_position - s._mark.center
	out -= up * out.dot(up)
	if out.length() > s._mark.radius + 1.0:
		return way if (p.global_position + way * 1.5).distance_to(s._mark.center) > s._mark.radius + 0.8 else Vector3.ZERO
	return out.normalized() if out.length() > 0.3 else p._forward


# ---------------------------------------------------------------- từng kịch bản

func _goc() -> void:
	var t: FirstTree = s
	game.orbit.set_local_time(s.center, 180.0)
	p.put(t.bowl + s.gate * 2.2 + s.center * 0.5)
	await _wait(0.6)
	_check("chưa có ngọc: chỉ có gợi ý", t.phase == 0 and s.prompt == "" and "Bát đá" in game.events.fx._title.text)
	Progress.gems["ca_trang"] = 1
	game.orbit.set_local_time(s.center, 0.0)
	await _wait(0.4)
	_check("có ngọc nhưng ban ngày: chưa đặt được", s.prompt == "")
	game.orbit.set_local_time(s.center, 180.0)
	await _wait(0.4)
	_check("nửa đêm: hiện lời nhắc F", s.prompt != "" and game.fishing_hud._prompt.text == s.prompt)
	await _press_f()
	_check("lúc đuổi thì không bay, không gọi tàu", p.no_fly and game.trial())
	_check("đặt ngọc: bảy hạt ánh trăng bay ra", t.phase == 1 and s.active and game.fishing_hud._player.fishing.state == Fishing.State.IDLE)
	while t.phase == 1:
		var best: Dictionary = {}
		for m in t.motes:
			if not m.got and (best.is_empty() or m.node.global_position.distance_to(p.global_position) < best.node.global_position.distance_to(p.global_position)):
				best = m
		if best.is_empty():
			break
		await _go(func() -> Vector3: return best.node.global_position, 0.6, true, 9.0, func() -> bool: return best.got or t.phase != 1)
	_check("gom đủ, còn %.0f giây; mất một viên ngọc" % t.left, t.phase == 2 and Progress.gem_count("ca_trang") == 0)
	await _wait(4.5)
	_check("cây nở hoa, đàn cá bay", t._bloom >= 1.0 and t._fish[3].node.visible)


func _cat() -> void:
	var t: PharaohTomb = s
	var door := s.frame() * Vector3(PharaohTomb.BASE + 6.5, 1.0, 0)
	p.put(door)
	await _wait(0.5)
	await _go(func() -> Vector3: return s.frame() * Vector3(4.0, 0.5, 0.0), 1.0, true, 4.0)
	_check("cửa lăng bị cát vùi", not t.indoors())
	p.put(door)
	game.events.start("sandstorm")
	await _wait(4.6)
	_check("bão cát thổi: cửa lộ ra", s.memo().get("open", false))
	await _wait(6.5)
	game.events.stop()
	p.put(door)
	await _wait(0.4)
	await _views("lăng", s.frame() * Vector3(PharaohTomb.BASE - 1.0, 0.4, 0), s.frame() * Vector3(6.0, 0.4, 3.0), door)
	if game.planet.planet_id != "cat":
		await _back_to("cat")
		t = s
		t._drop = 1.0
	p.put(door)
	await _wait(1.0)
	var inside := await _go(func() -> Vector3: return s.frame() * Vector3(4.0, 0.5, -1.0), 1.2, true, 8.0)
	_check("đi được vào trong", inside and t.indoors() and s.active)
	_check("lúc đầu tia nắng chưa tới ngọc", not t.hit)
	for i in 3:
		var m := PharaohTomb.MIRRORS[i]
		await _go(func() -> Vector3: return s.frame() * Vector3(m.x + (1.3 if i < 2 else -1.4), 0.5, m.y + (1.2 if i == 0 else -1.2)), 0.5, false, 8.0)
		await _wait(0.2)
		var turns := 0
		while t.faces[i] != PharaohTomb.RIGHT[i] and turns < 9:
			await _press_f()
			turns += 1
		_check("gương %d: xoay %d nấc, tia đi tiếp" % [i + 1, turns], t.lit >= i + 1 or t.phase == 1)
	await _wait(1.2)
	_check("tia nắng chạm ngọc: lăng bắt đầu sập", t.phase == 1)
	Progress.hp = 100.0
	for spot: Vector3 in [Vector3(6.8, 0.5, 1.0), Vector3(10.0, 0.5, 0.0), Vector3(PharaohTomb.BASE + 4.0, 0.5, 0.0)]:
		await _go(func() -> Vector3: return s.frame() * spot, 0.8, true, 9.0, func() -> bool: return t.phase == 2, _avoid)
	_check("chạy ra kịp, còn %.0f giây, máu %.0f" % [t.left, Progress.hp], t.phase == 2)


func _bang() -> void:
	var t: Christmas = s
	game.orbit.set_local_time(s.center, 180.0)
	p.put(s.spot(0.8, 6.0) + s.center * 0.5)
	await _wait(0.5)
	_check("ban đêm: bắt đầu, vẫn bay được", t.phase == 1 and s.active and not p.no_fly and not game.trial())
	var lost := 0
	var clock := 0.0
	while t.phase == 1 and clock < 60.0:
		var goal := -1
		if t._aimed >= 0:
			goal = t._aimed
			lost += 1
		else:
			for i in 5:
				if not t.trees[i].on and (goal < 0 or t.trees[i].at.distance_to(p.global_position) < t.trees[goal].at.distance_to(p.global_position)):
					goal = i
		if goal < 0:
			break
		var aim := t._aimed
		await _go(func() -> Vector3: return t.trees[goal].at, 2.4, true, 6.0, func() -> bool: return t._aimed != aim or t.phase != 1)
		await _wait(0.2)
		clock += 0.2
	_check("cả năm cây cùng sáng (gió thổi %d lần)" % lost, t.phase == 2)
	await _wait(5.0)
	_check("xe trượt tuyết bay qua", t._sleigh.visible)
	await _wait(8.5)
	_check("hộp quà đã chạm đất", t.phase == 3 and t._box.global_position.distance_to(t.gift) < 0.5)
	await _go(func() -> Vector3: return t.gift, 1.6, true, 10.0)
	await _wait(0.3)


func _nuoc() -> void:
	var t: Kraken = s
	var shape := game.planet.shape
	for i in 3:
		t.back = i
		p.put(t.rim(0.6, 0.7) + p.up_direction * 0.5)
		await _wait(0.5)
		p.fishing.caught.emit(FishCatalog.fish("ca_bong"), 20.0, {is_new = false, is_record = false, badge = false})
		if i < 2:
			_check("câu trên rùa %d: ghi nhớ, bản đồ chỉ con khác" % (i + 1), t._fished().size() == i + 1 and t.phase == 0 and s.center != shape.turtles[i].dir)
	await _wait(3.8)
	_check("câu đủ ba con: Kraken trồi lên", t.phase == 1 and s.active)
	var clock := 0
	while t.phase == 1 and clock < 500:
		await _go(func() -> Vector3: return t.rim(0.9, 0.66), 0.8, true, 1.0, func() -> bool: return t.phase != 1, _avoid)
		await _wait(0.1)
		clock += 1
	_check("né hết %d cú quật, máu %.0f" % [Kraken.SLAMS, Progress.hp], t.phase == 2 and Progress.hp > 30.0)
	var saved := 1.0
	for i in 4:
		while t.phase == 2 and t.grabs[i].free <= 0.0:
			var at := t.rim(t.grabs[i].a, 0.74)
			var a0 := t.angle_of(p.global_position)
			var gap := wrapf(t.grabs[i].a - a0, -PI, PI)
			var goal := at if absf(gap) < 0.5 else t.rim(a0 + 0.45 * signf(gap), 0.72)
			await _go(func() -> Vector3: return goal, 1.6, true, 2.5, func() -> bool: return t.phase != 2, _avoid)
			if s.prompt != "" and s._shell.is_empty():
				await _press_f()
			saved = t.meter if t.phase == 2 else saved
			await _wait(0.05)
	_check("gỡ đủ bốn xúc tu, rùa còn %d%% sức, máu %.0f" % [roundi(saved * 100.0), Progress.hp], t.phase == 3)
	Progress.hp = 100.0
	await _wait(3.5)
	_check("Kraken ngoạm dây: giằng co 25 giây", p.fishing.duel == Kraken.TUG and p.fishing.busy())
	await _wait(3.0)
	p.fishing.cancel()
	await _wait(4.6)
	_check("tuột dây thì nó ngoạm lại", p.fishing.busy() and t.phase == 3)
	var began := false
	for i in 60 * 40:
		if t.phase != 3:
			break
		if p.fishing.state == Fishing.State.REEL:
			began = true
			await Angler.play(p.fishing)
		await get_tree().process_frame
	_check("giằng co xong, cá không vào sổ", began and t.phase == 4 and not Progress.catches.has("kraken"))


func _bun() -> void:
	var t: PumpkinMaze = s
	game.orbit.set_local_time(s.center, 180.0)
	var out := t.place(Vector3(PumpkinMaze.EDGE + 4.0, 0.4, 0))
	var door := t.place(Vector3(PumpkinMaze.EDGE - 1.0, 0.4, 0))
	await _views("mê cung", door, t.place(t.cell_at(Vector2i(6, 3)) + Vector3.UP * 0.4), out)
	if game.planet.planet_id != "bun":
		await _back_to("bun")
		t = s
	game.orbit.set_local_time(s.center, 180.0)
	# Bay ở trên thì được, rơi vào giữa thì bị đưa về cửa.
	p.put(s.middle() + s.center * 14.0)
	await _frames(3)
	_check("bay phía trên mê cung thì chưa bị khoá", not p.boxed and not p.no_fly)
	p.put(t.place(t.cell_at(Vector2i(1, 1)) + Vector3.UP * 3.0))
	await _wait(0.4)
	_check("rơi từ trên xuống: bị đưa về cửa, không trừ máu", not p.boxed and p.global_position.distance_to(t.place(Vector3(PumpkinMaze.EDGE + 3.0, 0, 0))) < 2.0 and Progress.hp >= 99.0)
	# Thắp một đèn rồi bước ra.
	p.put(door)
	await _frames(3)
	p.put(t.pumpkins[t.order[0]].at + (s.middle() - t.pumpkins[t.order[0]].at).normalized() * 1.4)
	await _wait(0.3)
	var one := t.lit
	p.put(out)
	await _frames(3)
	_check("thắp một đèn rồi ra ngoài: đèn tắt hết", one == 1 and t.lit == 0 and not t.pumpkins[t.order[0]].on)
	p.put(door)
	await _wait(0.5)
	_check("vào mê cung: đọc được thứ tự " + t.order_text(), s.active and t.order_text() in game.events.fx._hint.text)
	p._torch.on = true
	var low := 100.0
	var here := Vector2i(6, 3)
	# Thắp sai một đèn trước để thử luật.
	var plan: Array[int] = [t.order[1]]
	plan.append_array(t.order)
	for k in plan.size():
		var goal := PumpkinMaze.CORNERS[plan[k]]
		var path := _path(t, here, goal)
		for c in path:
			await _go(func() -> Vector3: return t.place(t.cell_at(c)), 1.0, true, 6.0, func() -> bool: return t.phase != 0, _face_ghost)
			low = minf(low, Progress.hp)
			if Progress.hp < 50.0:
				Progress.hp = 100.0
		here = goal
		await _wait(0.2)
		if k == 0:
			_check("thắp sai thứ tự: tắt hết", t.lit == 0 and t._rage > 0.0)
	_check("thắp đúng cả bốn, máu thấp nhất %.0f" % low, t.phase == 1)


## Chạy theo hướng đi; ma ở gần phía trước thì đèn pin đang chiếu sẵn vào nó.
func _face_ghost(way: Vector3) -> Vector3:
	return way


func _path(t: PumpkinMaze, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var back := {from: from}
	var line: Array[Vector2i] = [from]
	while not line.is_empty():
		var c: Vector2i = line.pop_front()
		if c == to:
			break
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var e := c + d
			if e.x >= 0 and e.y >= 0 and e.x < 7 and e.y < 7 and not back.has(e) and t.linked(c, d):
				back[e] = c
				line.append(e)
	var out: Array[Vector2i] = []
	var at := to
	while at != from:
		out.push_front(at)
		at = back[at]
	return out


func _back_to(id: String) -> void:
	game.enter(Planet.create(id))
	p.spawn(game.planet)
	s = game.planet.secret
	await _wait(0.5)


func _lua() -> void:
	var t: SleepingDragon = s
	p.put(s.spot(0.2, 14.0, 12.0))
	await _wait(0.3)
	_check("rơi từ trên trời xuống tổ: rồng tỉnh ngay", t.phase == 1)
	p.put(s.spot(0.2, 60.0) + s.center * 0.5)
	await _wait(1.0)
	_check("chạy xa thì nó ngủ lại", t.phase == 0)
	Progress.hp = 100.0
	p.put(s.spot(0.0, 22.0) + s.center * 0.5)
	await _wait(0.5)
	_check("vào tổ: rồng đang ngủ", s.active and t.phase == 0 and p.no_fly)
	# Chạy ầm ĩ thì nó tỉnh.
	p.put(s.spot(3.1, 21.0) + s.center * 0.5)
	for i in 40:
		if t.phase != 0:
			break
		await _go(func() -> Vector3: return s.spot(3.1 + 0.25 * (i % 2), 21.0), 0.5, true, 0.5)
	_check("chạy ầm ĩ: rồng tỉnh", t.phase == 1)
	var out := func() -> Vector3: return s.spot(0.2, 60.0)
	await _go(out, 1.0, true, 25.0, func() -> bool: return t.phase != 1, _avoid)
	_check("chạy thoát, vảy trở lại chỗ cũ, máu %.0f" % Progress.hp, t.phase == 0 and t.lit == 0)
	Progress.hp = 100.0
	await _wait(1.0)
	p.put(s.spot(0.0, 22.0) + s.center * 0.5)
	await _wait(0.5)
	var careful := func(way: Vector3) -> Vector3:
		return way if t.snore and t._long - t._t > 0.3 else Vector3.ZERO
	var routes: Array = [[Vector2(352, 13), Vector2(350, 6), Vector2(350, 3.0)], [Vector2(350, 6), Vector2(355, 13.5), Vector2(25, 14.2)], [Vector2(350, 14.5), Vector2(318, 12.4)]]
	var peak := [0.0]
	for r: Array in routes:
		for q: Vector2 in r:
			await _go(func() -> Vector3: return s.at_deg(q), 1.0, false, 30.0, func() -> bool:
				peak[0] = maxf(peak[0], t.meter)
				return t.phase != 0, careful)
	_check("đi khẽ lấy đủ ba vảy, tiếng động cao nhất %.0f%%" % (peak[0] * 100.0), t.phase == 1 and t.lit == 3 and peak[0] < 0.9)
	await _go(func() -> Vector3: return s.at_deg(Vector2(352, 15.0)), 1.5, true, 6.0, Callable(), _avoid)
	await _go(func() -> Vector3: return s.spot(0.0, 60.0), 1.0, true, 25.0, func() -> bool: return t.phase != 1, _avoid)
	_check("chạy thoát với ba vảy, máu %.0f" % Progress.hp, t.phase == 2)


func _tau() -> void:
	var t: LastSignal = s
	var ok := true
	for i in 4:
		var l := t.logs[i]
		var up: Vector3 = l.at.normalized()
		var side := up.cross(s.gate).normalized()
		p.place_at((up + side * 40.0 / game.planet.radius).normalized(), 0.4)
		await _wait(0.4)
		var far := s.meter
		p.place_at((up + side * 9.0 / game.planet.radius).normalized(), 0.4)
		await _wait(0.4)
		ok = ok and s.meter > far and s.showing()
		p.place_at((up + side * 1.7 / game.planet.radius).normalized(), 0.4)
		await _wait(0.4)
		ok = ok and t.found() == i + 1 and t.LOGS[i] in game.events.fx._hint.text
	_check("bốn máy ghi âm: thanh tín hiệu dẫn tới, nhặt được", ok)
	var near := INF
	for i in 4:
		for k in 4:
			if i != k:
				near = minf(near, t.logs[i].at.distance_to(t.logs[k].at))
	_check("bốn máy cách nhau ít nhất %.0f m" % near, near > 30.0)
	# Phát sai rồi phát đúng.
	for want: int in [2, 0, 1, 2, 3]:
		var post := t.posts[t.order.find(want)]
		p.put(post.at + (post.at - s.middle()).normalized() * 1.5 + s.center * 0.4)
		await _wait(0.4)
		var before := t.lit
		await _press_f()
		if want == 2 and before == 0:
			_check("phát sai thứ tự: bị phóng điện, làm lại", t.lit == 0 and Progress.hp < 100.0)
			await _wait(1.0)
	_check("phát đúng thứ tự: lõi chạy, hiện bản đồ sao", t.phase == 1 and t._map.visible)
	await _wait(15.5)
	_check("biết con tàu từ đâu đến", t.phase == 2)
