extends "res://Tests/FishingChecks.gd"
## Câu cá ở các hành tinh ngoài Verdant: vùng chung và vùng riêng.
## godot --headless --fixed-fps 60 --path . res://Tests/DenChecks.tscn -- cat bang nuoc lua tau bun worlds


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	var args := OS.get_cmdline_user_args()
	Progress.save_path = "user://test_den_%s.json" % "_".join(args)
	Progress.clear()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	f = p.fishing
	f.rng.seed = 5
	seed(5)
	f.message.connect(func(t: String) -> void: last = t)
	await _wait(0.5)
	for id in args:
		if id == "worlds":
			_worlds()
		else:
			await _planet(id)
	DirAccess.remove_absolute(Progress.save_path)
	_check("không đụng file lưu thật", FileAccess.get_file_as_string("user://save.json") == real)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _planet(id: String) -> void:
	game.enter(Planet.create(id))
	await _wait(0.5)
	var pl := game.planet
	var shape := pl.shape
	var owner_fish := FishCatalog.pool_fish(id)
	f.wait_time = Vector2(0.3, 0.6)

	# Vùng chung: đứng ở bờ gần chỗ xuất phát, câu nhiều lần.
	var spot := _bank(pl.water.nearest(pl.spawn_dir))
	print("%s: chỗ câu gần nhất cách chỗ xuất phát %.0f m" % [id, spot.distance_to(pl.spawn_dir) * pl.radius])
	p.place_at(spot, 0.4)
	await _wait(1.0)
	_check("%s: đứng được ở bờ, có lời nhắc câu" % id, p.is_on_floor() and pl.at_spot(p.global_position) and pl.fishing_spot(p.global_position).zone == "")
	var landed := 0
	for i in 6:
		_aim_at_water()
		await _cast(0.25 + 0.1 * (i % 3))
		await _until(func() -> bool: return f.state != Fishing.State.CAST, 6.0)
		if f.state == Fishing.State.WAIT:
			landed += 1
		else:
			print("  ", last, "; phao cách %.0f m, sâu %.1f" % [f._bobber.global_position.distance_to(p.global_position), pl.shape.liquid_depth(f._bobber.global_position.normalized())])
		f.cancel()
	_check("%s: quăng ra vùng chung phao nổi được (%d/6)" % [id, landed], landed >= 5)
	_aim_at_water()
	var dry := 0
	await _cast(0.35)
	await _until(func() -> bool: return f.state == Fishing.State.REEL or f.state == Fishing.State.IDLE, 12.0)
	while f.state == Fishing.State.REEL:
		dry += int(not pl.can_fish(f._fish_point(f._swim, 0.0)))
		await get_tree().process_frame
	_check("%s: cá giằng co không trườn lên bờ" % id, dry == 0)
	for kind in FishCatalog.fish_of(id):
		if kind.has("zone"):
			continue
		f.wish = kind.id
		for i in 9:
			if Progress.catches.has(kind.id):
				break
			_aim_at_water()
			if not await _catch_one():
				print("  ", kind.name, ": ", last)
		_check("%s: câu được %s" % [id, kind.name], Progress.catches.has(kind.id))
	f.wish = ""

	# Vùng riêng: chỉ có một loài.
	var side := (pl.spawn_dir - shape.pool * pl.spawn_dir.dot(shape.pool)).normalized()
	if owner_fish.night:
		game.orbit.set_local_time(shape.pool, 0.0)
		_stand_at(side)
		await _wait(0.8)
		await _cast(0.4)
		_check("%s: ban ngày thì nhắc đợi trời tối" % id, "trời tối" in last and not f.busy())
		game.orbit.set_local_time(shape.pool, 180.0)
	var good := 0
	for i in 8:
		_stand_at(side.rotated(shape.pool, i * TAU / 8.0))
		await _wait(0.9)
		var ready: bool = p.is_on_floor() and pl.fishing_spot(p.global_position).zone == "pool" and pl.at_spot(p.global_position)
		await _cast(0.5)
		await _until(func() -> bool: return f.state != Fishing.State.CAST, 6.0)
		if ready and f.state == Fishing.State.WAIT and shape.in_pool(f._float_dir, 0.0):
			good += 1
		else:
			print("  hướng %d: đứng %s, trạng thái %d, %s" % [i, ready, f.state, last])
		f.cancel()
	_check("%s: đứng quanh %s hướng nào cũng câu được (%d/8)" % [id, pl.pool_spot().name, good], good >= 6)
	_stand_at(side)
	await _wait(0.8)
	for i in 14:
		if Progress.catches.has(owner_fish.id):
			break
		await _catch_one()
	_check("%s: vùng riêng câu được %s" % [id, owner_fish.name], Progress.catches.has(owner_fish.id))
	if id == "nuoc":
		await _gale()
	_check("%s: đủ loài thì nhận huy hiệu" % id, id in Progress.badges)
	var rng := RandomNumberGenerator.new()
	var wrong := 0
	for i in 200:
		wrong += int(FishCatalog.pick(id, true, rng, "").id == owner_fish.id) + int(FishCatalog.pick(id, true, rng, "pool").id != owner_fish.id)
		wrong += int(FishCatalog.pick(id, true, rng, "").has("zone")) + int(FishCatalog.pick(id, false, rng, "").night)
	_check("%s: vùng riêng và vùng chung không lẫn loài" % id, wrong == 0)
	var t := Time.get_ticks_usec()
	for i in 200:
		pl.fishing_spot(TerrainShape.random_dir(rng) * pl.radius)
	print("%s: tìm chỗ câu %.2f ms mỗi lần" % [id, (Time.get_ticks_usec() - t) / 200000.0])


## Vùng bão: sáu bệ đá đều đứng câu được, chỉ có Thunderbill.
func _gale() -> void:
	var pl := game.planet
	var shape := pl.shape
	var gap := shape.gale.distance_to(shape.pool) * pl.radius
	_check("nuoc: vùng bão cách vùng cá đuối %.0f m, cách khu khó %.0f m" % [gap, shape.gale.distance_to(shape.arena) * pl.radius], gap > 70.0 and shape.gale.distance_to(shape.arena) * pl.radius > 80.0)
	var good := 0
	for pad in shape.pads:
		if pad.group != TerrainShape.ROCK:
			continue
		p.place_at(pad.dir, 0.4)
		p.look_toward(shape.gale * pl.radius)
		await _wait(0.9)
		var ready: bool = p.is_on_floor() and pl.fishing_spot(p.global_position).zone == "gale" and pl.at_spot(p.global_position)
		await _cast(0.4)
		await _until(func() -> bool: return f.state != Fishing.State.CAST, 6.0)
		good += int(ready and f.state == Fishing.State.WAIT)
		if not ready or f.state != Fishing.State.WAIT:
			print("  bệ: đứng %s, trạng thái %d, %s" % [ready, f.state, last])
		f.cancel()
	_check("nuoc: đứng trên bệ đá nào cũng câu được (%d/6)" % good, good == 6)
	_check("nuoc: đứng trong vùng bão thì trời tối lại", pl.gale.strength() > 0.8 and game.sky.gloom > 0.4)
	for i in 10:
		if Progress.catches.has("ca_kiem"):
			break
		await _catch_one()
	_check("nuoc: vùng bão câu được Thunderbill", Progress.catches.has("ca_kiem"))


## Chỗ khô sát mặt nước.
func _bank(wet: Vector3) -> Vector3:
	var shape := game.planet.shape
	var side := wet.cross(Vector3(0.3, 0.8, 0.5)).normalized()
	for step in range(2, 60):
		for k in 24:
			var d := (wet + side.rotated(wet, k * TAU / 24.0) * step * 1.0 / shape.radius).normalized()
			if shape.liquid_depth(d) <= 0.0 and shape.normal(d).dot(d) > 0.9 and shape.height(d) < 11.0 and not shape.in_pool(d, 12.0):
				var pad := shape.pad_at(d)
				if not shape.pads.is_empty() and (pad.is_empty() or pad.r < 1.5):
					continue
				return d if pad.is_empty() else pad.dir
	return wet


## Quay mặt ra một trong những phía nhiều nước nhất, mỗi lần một phía khác, và không có gì chắn trước mặt.
func _aim_at_water() -> void:
	var pl := game.planet
	var up := p.global_position.normalized()
	var side := up.cross(Vector3(0.2, 0.9, 0.4)).normalized()
	var ways: Array = []
	for k in 32:
		var way := side.rotated(up, k * TAU / 32.0)
		var wet := 0
		for far in range(3, 20):
			wet += int(pl.can_fish((up + way * far / pl.radius).normalized() * pl.radius)) * (3 if far > 6 and far < 14 else 1)
		var ray := PhysicsRayQueryParameters3D.create(p.global_position + up * 1.6, (up + way * 11.0 / pl.radius).normalized() * (pl.radius + 0.15), 1, [p.get_rid()])
		if p.get_world_3d().direct_space_state.intersect_ray(ray):
			wet -= 20
		ways.append([wet, way])
	ways.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var best: Vector3 = ways[f.rng.randi() % 4][1]
	p.look_toward((up + best * 12.0 / pl.radius).normalized() * pl.radius)


func _stand_at(way: Vector3) -> void:
	var pl := game.planet
	var pool := pl.shape.pool
	var d := (pool + way * (TerrainShape.POOL + 2.8) / pl.radius).normalized()
	if not pl.shape.pads.is_empty():
		d = (pl.shape.nearest_pad(d, 3.9).dir - (d - pool).normalized() * 1.5 / pl.radius).normalized()
	p.place_at(d, 0.4)
	p.look_toward(pool * pl.radius)


## Thế giới nào cũng phải có vùng riêng và chỗ câu chung đủ gần.
func _worlds() -> void:
	var before := PlanetData.world
	for w: int in [0, 11, 222]:
		PlanetData.world = w
		var line := ""
		var ok := true
		for d in PlanetData.ALL:
			if d.id == "goc":
				continue
			var pl := Planet.create(d.id)
			var near := pl.water.nearest(pl.spawn_dir).distance_to(pl.spawn_dir) * pl.radius
			var pool := pl.shape.pool.distance_to(pl.spawn_dir) * pl.radius if pl.shape.pool != Vector3.ZERO else INF
			ok = ok and pool < INF and pool > 30.0 and near < 130.0 and pl.shape.liquid_depth(pl.shape.pool) > 0.5
			line += "%s %.0f/%.0f m  " % [d.id, near, pool]
			pl.free()
		_check("thế giới %d (vùng chung/vùng riêng cách chỗ xuất phát): %s" % [w, line], ok)
	PlanetData.world = before
