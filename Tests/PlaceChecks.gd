extends "res://Tests/Checks.gd"
## Hành tinh Nước (mai rùa, lá sen) và Nghĩa địa: đứng, đi, nhảy, không rơi xuống nước.
## godot --headless --fixed-fps 60 --path . res://Tests/PlaceChecks.tscn


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(0.5)
	game.enter(Planet.create("nuoc"))
	await _wait(0.5)
	var shape := game.planet.shape
	var r := game.planet.radius
	_check("ba con rùa, %d lá sen, không có đất" % shape.pads.size(), shape.turtles.size() == 3 and shape.pads.size() > 300)
	var land := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 4000:
		var d := TerrainShape.random_dir(rng)
		if shape.raw_height(d) > 0.0 and shape.on_turtle(d) == Vector2.INF:
			land += 1
	_check("ngoài mai rùa thì chỉ có nước", land == 0)
	var close := INF
	for i in 3:
		close = minf(close, shape.turtles[i].dir.angle_to(shape.turtles[(i + 1) % 3].dir) * r)
	_check("ba con tách riêng (gần nhất cách nhau %.0f m)" % close, close > 150.0)

	# Đứng trên mai ở nhiều chỗ: chân sát mặt mai.
	var worst := 0.0
	var wet := 0.0
	for i in 8:
		var t := shape.turtles[i % 3]
		var a := i * 2.4
		var at: Vector3 = (t.dir + (t.side * cos(a) * 20.5 + t.ahead * sin(a) * 26.0) / r).normalized()
		p.place_at(at, 1.0)
		await _wait(1.2)
		var ray := PhysicsRayQueryParameters3D.create(p.global_position + p.up_direction * 0.8, p.global_position - p.up_direction * 3.0, 3, [p.get_rid()])
		var hit := p.get_world_3d().direct_space_state.intersect_ray(ray)
		worst = maxf(worst, 9.0 if hit.is_empty() else p.global_position.distance_to(hit.position))
	_check("đứng trên mai rùa, chân sát mai (hở nhiều nhất %.2f m)" % worst, worst < 0.35)
	# Đứng trên lá sen.
	var stood := 0
	var tried := 0
	for k in 8:
		var pad := shape.pads[(k * 53 + 20) % shape.pads.size()]
		if pad.r < 1.5:
			continue
		tried += 1
		p.place_at(pad.dir, 1.0)
		await _wait(1.0)
		if p.is_on_floor() and p.global_position.normalized().distance_to(pad.dir) * r < pad.r and p.altitude > 0.2:
			stood += 1
	_check("đứng được trên lá sen (%d/%d)" % [stood, tried], stood == tried and tried > 2)
	# Lá nhỏ: bay tới gần rồi buông phím thì đáp trúng lá.
	var small := shape.pads.filter(func(o: Dictionary) -> bool: return o.r < 1.35 and o.group >= 0)
	var hit_pad := 0
	for k in 8:
		var one: Dictionary = small[k * 11 % small.size()]
		var side: Vector3 = one.dir.cross(Vector3(0.3, 0.8, 0.5)).normalized()
		p.place_at((one.dir + side * (one.r + 0.4) / r).normalized(), 3.6)
		p.velocity = -side * 2.0
		await _wait(4.0)
		var on := shape.pad_at(p.global_position.normalized())
		hit_pad += int(p.is_on_floor() and not on.is_empty())
	_check("bay sát lá nhỏ rồi buông phím thì đáp được lên lá (%d/8)" % hit_pad, hit_pad >= 7)
	# Chạm nước cạnh lá: đai đỡ lên nhè nhẹ, không hất vọt.
	var top := 0.0
	for k in 5:
		var one: Dictionary = small[k * 17 % small.size()]
		var side: Vector3 = one.dir.cross(Vector3(0.9, 0.2, 0.3)).normalized()
		var at: Vector3 = (one.dir + side * (one.r + 0.35) / r).normalized()
		if not shape.pad_at(at).is_empty():
			continue
		p.place_at(at, 1.2)
		for i in 150:
			await get_tree().physics_frame
			top = maxf(top, p.altitude)
	_check("rơi xuống nước cạnh lá thì chỉ nhích lên %.1f m" % top, top < 3.2)
	# Đi bộ sang lá bên cạnh.
	var crossed := 0
	var pairs := 0
	for a in shape.pads:
		if pairs >= 6:
			break
		if a.group < 0 or a.r < 1.5:
			continue
		for b in shape.pads:
			var space: float = a.dir.distance_to(b.dir) * r - a.r - b.r
			if b == a or b.r < 1.2 or space > 1.2:
				continue
			pairs += 1
			p.place_at(a.dir, 0.4)
			await _wait(0.6)
			p.look_toward(b.dir * r)
			_key(KEY_W, true)
			for i in 200:
				await get_tree().physics_frame
				if p.is_on_floor() and shape.pad_at(p.global_position.normalized()) == b:
					crossed += 1
					break
			_key(KEY_W, false)
			await _wait(0.2)
			break
	_check("đi thẳng thì tự bước sang lá bên cạnh (%d/%d)" % [crossed, pairs], pairs > 3 and crossed >= pairs - 1)
	# Chạy từ mai ra mọi phía: không bao giờ xuống nước.
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	for i in 6:
		var from := shape.turtles[i % 3]
		p.place_at((from.dir + (from.side * sin(i * 1.05) + from.ahead * cos(i * 1.05)) * 19.0 / r).normalized(), 0.5)
		p._forward = p.up_direction.cross(Vector3(sin(i * 1.05), 0.3, cos(i * 1.05))).normalized()
		for k in 300:
			await get_tree().physics_frame
			if p.mode == Player.Mode.WALK and p.is_on_floor():
				wet = maxf(wet, shape.liquid_depth(p.global_position.normalized()) if p.altitude < 0.35 else 0.0)  # đứng trên chân rùa thì cao hơn mặt nước
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check("chạy ra mép mai không xuống được nước (sâu nhất %.2f m)" % wet, wet < 0.6 and p.altitude > -1.0)
	# Nhảy từ mai xuống lá sen gần nhất của lối đi.
	var step := shape.pads[0]
	p.place_at(step.dir, 6.0)
	p.mode = Player.Mode.WALK
	await _wait(2.5)
	_check("rơi xuống lá sen thì đứng lại trên lá", p.is_on_floor() and p.altitude > 0.2)

	game.enter(Planet.create("bun"))
	await _wait(0.5)
	p.place_at(game.planet.spawn_dir, 0.5)
	await _wait(1.0)
	_check("Nghĩa địa: chỗ xuất phát khô", p.is_on_floor() and game.planet.shape.liquid_depth(p.global_position.normalized()) <= 0.0)
	var count := {}
	for kind: String in ["stele_a", "stele_b", "stele_c", "croc", "mangrove", "tomb"]:
		var size := Props.create(kind).get_faces().size()
		for c in game.planet.ecosystem.get_children():
			if c is MultiMeshInstance3D and c.multimesh.mesh.get_faces().size() == size:
				count[kind] = count.get(kind, 0) + c.multimesh.instance_count
	print("số vật ở nghĩa địa: ", count)
	_check("có đủ bia cổ, cá sấu, cây đước", count.size() == 6 and count.stele_a + count.stele_b + count.stele_c > 30 and count.croc > 8 and count.mangrove > 100)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
