extends "res://Tests/Checks.gd"
## Cưỡi sâu cát, trượt tuyết. Tham số là hành tinh: cat hoặc bang.
## godot --headless --fixed-fps 60 --path . res://Tests/RideChecks.tscn -- cat

var ride: Ride


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	ride = game.ride
	seed(3)
	ride._rng.seed = 3
	game.vitals.god = true
	for id in OS.get_cmdline_user_args():
		game.enter(Planet.create(id))
		p.place_at(game.planet.spawn_dir, 0.5)
		var slow := 0
		var frames := 0
		while ride._looking or ride._home != game.planet:
			var before := Time.get_ticks_usec()
			if ride._looking and ride._home == game.planet:
				ride._survey()
			slow = maxi(slow, Time.get_ticks_usec() - before)
			frames += 1
			await get_tree().physics_frame
		print("dò đường: thử %d chỗ, %d khung hình, khung chậm nhất %.1f mili giây" % [ride._try, frames, slow / 1000.0])
		await _run(id)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _run(id: String) -> void:
	var far := ride.at.distance_to(game.planet.spawn_dir * game.planet.radius)
	_check("%s: cọc gọi cách chỗ xuất phát %.0f m" % [id, far], ride.at != Vector3.ZERO and far < 110.0)
	p.put(ride.at + ride.at.normalized() * 0.3 + p._forward * 1.8)
	await _wait(0.6)
	_check("lại gần thì nhắc: " + game.touch.prompt, game.touch.prompt.begins_with("F: ") and p.is_on_floor())
	await _tap(KEY_F)
	await _wait(0.1)
	_check("bấm F thì nó cắn câu", ride.state == Ride.State.CALL and p.fishing.busy())
	await _wait(1.3)
	Angler.play(p.fishing)
	for i in 1500:
		if ride.on():
			break
		await get_tree().physics_frame
	_check("thắng kéo co thì bị kéo đi, đường tìm sẵn dài %.0f m" % ride.goal, ride.on() and p.carried and ride.goal > 160.0)
	var gemi := Progress.gemi
	var long := 0.0
	var jump := 0.0
	var off := 0.0
	var wet := 0
	await get_tree().physics_frame
	var last := p.global_position
	var bucks := 0
	var had := 0
	while ride.on():
		_bot()
		if ride.key != 0 and had == 0:
			bucks += 1
		had = ride.key
		if ride.key != 0 and ride.key_age > 0.5:
			await _tap(OS.find_keycode_from_string(Ride.KEYS[ride.key]))
			last = p.global_position
		await get_tree().physics_frame
		if not ride.on():
			break
		var step := p.global_position.distance_to(last)
		long += step
		jump = maxf(jump, step)
		off = maxf(off, absf((ride._point(ride.gone).length() - game.planet.floor_radius(ride._point(ride.gone)))))
		wet += int(game.planet.shape.liquid_depth(ride._point(ride.gone).normalized()) > 0.3)
		last = p.global_position
	for code in [KEY_A, KEY_D]:
		_key(code, false)
	_check("đi %.0f m trong %.0f giây, mỗi khung hình dời nhiều nhất %.2f m" % [long, ride.time, jump], long > ride.goal * 0.9 and jump < 0.75)
	_check("bám mặt đất (lệch %.1f m), không lội nước (%d)" % [off, wet], off < 1.8 and (wet == 0 or id == "cat"))
	_check("nó quẫy %d lần, còn chịu được %d lần, nhặt %d gemi" % [bucks, ride.grip, ride.coins], bucks >= 3 and ride.grip > 0 and ride.coins >= 8)
	_check("có thưởng: +%d gemi" % (Progress.gemi - gemi), Progress.gemi - gemi == ride.coins * Ride.COIN + Ride.PRIZE and int(Progress.tally["ride_" + id]) == 1)
	await _wait(2.5)
	_check("xong thì đứng yên trên mặt đất, đi lại được", p.is_on_floor() and not p.carried and p.clearance < 1.5 and ride._items.is_empty())
	p.put(ride.at + ride.at.normalized() * 0.3)
	await _wait(0.4)
	_check("phải nghỉ mới gọi lại được: " + game.touch.prompt, "quay lại sau" in game.touch.prompt)
	ride.test_run()
	await _wait(0.2)
	var before := Progress.gemi
	for i in 3:
		ride.key = 1
		ride.key_age = 0.0
		await _tap(KEY_E)
		await _wait(0.1)
	await _wait(0.5)
	_check("ghì hụt ba lần thì ngã, không có thưởng", not ride.on() and not p.carried and Progress.gemi - before < Ride.PRIZE)
	await _wait(2.0)


## Người máy lái: né đá gần nhất phía trước, tiện đường thì nhặt gemi.
func _bot() -> void:
	var want := ride._x
	var near := 16.0
	for item in ride._items:
		var gap: float = item.s - ride.gone
		if gap > 0.5 and gap < near and item.coin:
			near = gap
			want = item.x
	for item in ride._items:
		var gap: float = item.s - ride.gone
		if gap > -0.5 and gap < 14.0 and not item.coin and absf(item.x - want) < 2.2:
			want = item.x + (3.0 if item.x < 0.0 or item.x == 0.0 and want >= 0.0 else -3.0)
	_key(KEY_D, want > ride._x + 0.4)
	_key(KEY_A, want < ride._x - 0.4)
