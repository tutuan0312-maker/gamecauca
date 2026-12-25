extends "res://Tests/Checks.gd"
## Mọi ngôi làng. Nhóm: plan (chỗ đặt trên nhiều thế giới, so với bản trước khi có làng), life (đi lại, thú, bão, máy quay, quầy).
## godot --headless --fixed-fps 60 --path . res://Tests/VillageChecks.tscn -- plan
## Thêm mã hành tinh (goc, cat...) để chỉ xem các làng đó.

const SEEDS := 14
const RINGS := {spawn = 16.0, shop = 8.0, clue = 4.0, pool = 30.0, arena = 54.0, yard = 43.0, hole = 12.0}


var towns: Array = VillageData.TOWNS.keys()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	if towns.any(func(id: String) -> bool: return id in args):
		towns = towns.filter(func(id: String) -> bool: return id in args)
	if not "life" in args:
		_plan()
	if not "plan" in args:
		await _life()
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d LỖI" % failed)
	if game:
		game.quit_game(failed)
	else:
		get_tree().quit(failed)


func _bare_planet(id: String) -> Planet:
	var planet: Planet = load("res://Planets/PlanetBase.tscn").instantiate()
	planet.data = PlanetData.find(id)
	planet.plan()
	return planet


func _heights(planet: Planet, d: Vector3, wide: float) -> Array:
	var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var out := []
	for i in 24:
		out.append(planet.shape.height((d + side.rotated(d, i * 2.4) * wide * sqrt(i / 23.0) / planet.radius).normalized()))
	return out


func _plan() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Tests/old_places.json"))
	for id: String in towns:
		var info: Dictionary = VillageData.PLACES[id]
		var stage := info.has("decks")  # làng dựng trên sàn, không san đất
		var moved: Array[String] = []
		var missing := 0
		var few := 0
		var tight := INF
		var steep := 0.0
		var gate := 0.0
		var steepest := 0
		var lift := 0.0
		var walk := 0.0
		var worst_ms := 0
		var markets := 0
		var bridges := 0
		var clash: Array[String] = []
		for w in SEEDS:
			PlanetData.world = w * 7919
			var t := Time.get_ticks_msec()
			var planet := _bare_planet(id)
			worst_ms = maxi(worst_ms, Time.get_ticks_msec() - t)
			var shape := planet.shape
			var r := planet.radius
			# Mọi chỗ có từ trước phải y nguyên, cả vị trí lẫn mặt đất.
			var was: Dictionary = old["%s_%d" % [id, w]]
			var now := {spawn = planet.spawn_dir, shop = planet.shop_dir, clue = planet.clue_dir, pool = shape.pool, arena = shape.arena, yard = shape.yard}
			if shape.holes.size() > 0:
				now.hole = shape.holes[0]
			if shape.gale != Vector3.ZERO:
				now.gale = shape.gale
			for i in shape.turtles.size():
				now["turtle%d" % i] = shape.turtles[i].dir
			for i in planet.log_dirs.size():
				now["log%d" % i] = planet.log_dirs[i]
			for key: String in now:
				if not was.has(key) or now[key] == Vector3.ZERO:
					continue
				var at := Vector3(was[key].at[0], was[key].at[1], was[key].at[2])
				if at.distance_to(now[key]) * r > 0.02:
					moved.append("%d %s dời %.1f m" % [w, key, at.distance_to(now[key]) * r])
				var h := _heights(planet, now[key], RINGS.get(key, 3.0))
				for i in h.size():
					if absf(h[i] - was[key].h[i]) > 0.02:
						moved.append("%d %s đất đổi %.2f m" % [w, key, h[i] - was[key].h[i]])
						break
			if int(was.holes) != shape.holes.size():
				moved.append("%d số lỗ băng" % w)
			if shape.village == Vector3.ZERO:
				missing += 1
				planet.free()
				continue
			few += int(shape.spots.size() < 4)
			for i in shape.spots.size():
				tight = minf(tight, shape.spots[i].dir.distance_to(shape.village) * r)
				for k in i:
					tight = minf(tight, shape.spots[i].dir.distance_to(shape.spots[k].dir) * r)
			walk = maxf(walk, shape.village.distance_to(planet.spawn_dir) * r)
			markets += int(planet.market_dir != Vector3.ZERO)
			bridges += int(not planet.bridge.is_empty())
			# Nền làng phẳng; vành đất thoải ra ngoài không thành vách.
			for ring in 5 if not stage else 0:
				for i in 24:
					var side := shape.village.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(shape.village, TAU * i / 24.0)
					var a := shape.height((shape.village + side * (4.0 + 5.8 * ring) / r).normalized())
					lift = maxf(lift, absf(a - shape.village_level))
				for i in 24:
					var side := shape.village.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(shape.village, TAU * i / 24.0)
					var from := 30.0 + ring * 2.4
					var a := shape.height((shape.village + side * from / r).normalized())
					var b := shape.height((shape.village + side * (from + 2.4) / r).normalized())
					steep = maxf(steep, absf(a - b) / 2.4)
			for one: Dictionary in info.get("decks", []):
				for k in 5:
					var at: Vector2 = one.a.lerp(one.get("b", one.a), k / 4.0)
					var d := VillagePlan.out(planet, VillagePlan.frame(planet), at)
					lift = maxf(lift, absf(shape.height(d) - shape.village_level))
					if shape.liquid_depth(d) > 0.01:
						lift = INF
			for k in 14 if not stage else 0:
				var a := shape.height((shape.village + shape.village_front * (28.0 + k * 2.0) / r).normalized())
				var b := shape.height((shape.village + shape.village_front * (30.0 + k * 2.0) / r).normalized())
				gate = maxf(gate, absf(a - b) / 2.0)
				steepest = w if gate == absf(a - b) / 2.0 else steepest
			# Không đè lên chỗ nào có từ trước.
			for key: String in now:
				if now[key] != Vector3.ZERO and now[key].distance_to(shape.village) * r < TerrainShape.VILLAGE + 14.0:
					clash.append("%d làng sát %s" % [w, key])
			for hole in shape.holes:
				if hole.distance_to(shape.village) * r < TerrainShape.VILLAGE + 8.0:
					clash.append("%d làng sát lỗ băng" % w)
			for s in shape.river:
				if s.distance_to(shape.village) * r < TerrainShape.VILLAGE + 6.0:
					clash.append("%d làng sát suối" % w)
					break
			for s in shape.spots:
				for key: String in now:
					if now[key] != Vector3.ZERO and s.dir.distance_to(now[key]) * r < 14.0:
						clash.append("%d điểm nhỏ sát %s" % [w, key])
			for job: String in VillageData.JOBS:
				var j: Dictionary = VillageData.JOBS[job]
				if VillageData.village_of(j) == id and j.kind == "gather":
					var want: int = j.n + Errands.EXTRA
					var got := Errands.places(planet, job, w, want)
					if got.size() < want or got.any(func(d: Vector3) -> bool: return d.distance_to(shape.village) * r > 150.0):
						clash.append("%d chỉ rải được %d món gần làng" % [w, got.size()])
			planet.free()
		print("%s: %d thế giới, chậm nhất %d ms, làng xa chỗ xuất phát nhất %.0f m, điểm nhỏ gần nhau nhất %.0f m, dốc nhất quanh làng %.0f°, chợ %d, cầu %d" % [id, SEEDS, worst_ms, walk, tight, rad_to_deg(atan(steep)), markets, bridges])
		_check("%s: chỗ có từ trước không xê dịch %s" % [id, moved.slice(0, 6)], moved.is_empty())
		_check("%s: thế giới nào cũng có làng (thiếu %d), ít nhất 4 điểm nhỏ (thiếu %d)" % [id, missing, few], missing == 0 and few == 0)
		_check("%s: nền làng phẳng (lệch %.2f m), lối ra cổng thoải (dốc nhất %.0f° ở thế giới %d)" % [id, lift, rad_to_deg(atan(gate)), steepest], lift < 0.05 and gate < tan(deg_to_rad(35.0)))
		_check("%s: các điểm cách nhau ít nhất 95 m, đi bộ tới làng được" % id, tight > 95.0 and walk < 260.0)
		_check("%s: không đè lên chỗ nào %s" % [id, clash.slice(0, 6)], clash.is_empty())
	PlanetData.world = 0


func _life() -> void:
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	await _wait(1.0)
	_check("xuất phát đứng trên đất", p.is_on_floor())
	for id: String in towns:
		if id != "goc":
			game.enter(Planet.create(id))
			await _wait(0.5)
		await _visit(id)
		await _rooms(id)
		await _folk(id)
		await _weather(id)
		if game.planet.village.info.has("stall"):
			await _stall(id)
		if id != "goc":
			await _beasts(id)
		if id == "bang":
			_old_bag()
	if "goc" in towns:
		await _bridge()


func _spot(at: Vector2, base := VillagePlan.frame(game.planet)) -> Vector3:
	return VillagePlan.out(game.planet, base, at)


## Đi bộ từ ngoài cổng vào giữa làng bằng phím thật, rồi ghé mấy điểm nhỏ.
func _visit(id: String) -> void:
	var v := game.planet.village
	var shape := game.planet.shape
	Progress.seen = {}
	var from: float = {"bun": -31.0, "nuoc": -24.0}.get(id, -56.0)
	p.place_at(_spot(Vector2(0, -56)), 0.5)
	await _wait(0.8)
	_check("%s: chưa tới gần thì bản đồ chưa có làng" % id, not v.seen(-1))
	p.place_at(_spot(Vector2(0, from)), 0.5)
	await _wait(0.6)
	p.look_toward(shape.village * (game.planet.radius + shape.village_level))
	_key(KEY_W, true)
	var t := await _until(func() -> bool: return p.global_position.normalized().distance_to(shape.village) * game.planet.radius < 5.5, 16.0)
	_key(KEY_W, false)
	_check("%s: đi bộ từ ngoài qua cổng tới giữa làng (%.1f giây, dừng ở %s)" % [id, t, VillagePlan.into(game.planet, VillagePlan.frame(game.planet), p.global_position.normalized())], t < 15.5 and p.mode == Player.Mode.WALK)
	_check("%s: làng đã lên bản đồ" % id, v.seen(-1) and v.inside(p.global_position))
	var map: BigMap = game.get_node("PauseMenu").map
	_check("%s: bản đồ lớn có tên làng" % id, map.marks().any(func(m: Dictionary) -> bool: return m.kind == "village" and v.info.name in m.name))
	var stood := 0
	for i in shape.spots.size():
		p.place_at(_spot(Vector2(0.5, -4.5), VillagePlan.frame(game.planet, i)), 0.6)
		await _wait(0.9)
		stood += int(p.is_on_floor() and p.mode == Player.Mode.WALK and v.seen(i))
	_check("%s: ghé %d/%d điểm nhỏ, điểm nào cũng lên bản đồ" % [id, stood, shape.spots.size()], stood == shape.spots.size())


## Vào từng căn nhà: đứng vững, máy quay ở trong phòng, đêm lạnh thân nhiệt vẫn trở về mức thường.
func _rooms(id: String) -> void:
	var v := game.planet.village
	var bad: Array[String] = []
	var works: Array = v.info.works.filter(func(w: Dictionary) -> bool: return v.indoors(_home(w)))
	for w: Dictionary in works:
		var to: Vector2 = -w.at.normalized()
		# Vào từ ngoài cửa bằng chân.
		p.first_person = false
		p.front = false
		p.place_at(_spot(w.at + to * (w.r + 2.0)), 0.4)
		await _wait(0.5)
		var home := _home(w)
		p.look_toward(home, -0.1)
		for d in v.handles.doors:
			if (d.at as Vector3).distance_to(home) < w.r + 1.0:
				v.handles.turn(d, true, p.global_position)
		_key(KEY_W, true)
		var t := await _until(func() -> bool: return p.global_position.distance_to(home) < 1.6, 5.0)
		_key(KEY_W, false)
		if t > 4.9:
			bad.append("%s không vào được" % w.form)
			continue
		for turn in 6:
			p.look_toward(p.global_position + p._forward.rotated(p.up_direction, TAU / 6.0) * 5.0, -0.25 if turn % 2 else 0.2)
			await _wait(0.7)
			var chest := p.global_position + p.up_direction * 1.0
			var ray := PhysicsRayQueryParameters3D.create(chest, p.camera.global_position, 1, [p.get_rid()])
			if not p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				bad.append("%s máy quay xuyên tường" % w.form)
			if p.camera.global_position.distance_to(chest) > 3.4:
				bad.append("%s máy quay xa %.1f" % [w.form, p.camera.global_position.distance_to(chest)])
		if not v.indoors(p.global_position) or not p.is_on_floor():
			bad.append("%s không tính là trong nhà" % w.form)
	_check("%s: vào được %d căn nhà, máy quay không xuyên tường %s" % [id, works.size(), bad.slice(0, 5)], bad.is_empty())
	# Đêm: ngoài trời lạnh, trong nhà ấm lại.
	game.vitals.god = false
	game.vitals.endless = false
	for part: Array in [["đêm", 180.0, 35.6], ["trưa", 0.0, 38.4]]:
		if works.is_empty():
			break
		game.orbit.set_local_time(game.planet.shape.village, part[1])
		Progress.warmth = part[2]
		Progress.hp = 100.0
		await _wait(1.2)
		var air := game.temperature_at(p.global_position)
		await _wait(26.0)
		_check("%s: %s trong nhà %.0f °C, thân nhiệt từ %.1f về %.1f, không mất máu" % [id, part[0], air, part[2], Progress.warmth], air > Rules.COMFY.x and air < Rules.COMFY.y and absf(Progress.warmth - 37.5) < 0.65 and Progress.hp >= 99.9)
	if id == "bang":
		p.place_at(_spot(Vector2(0, -40)), 0.4)
		_check("ngoài làng thì vẫn lạnh, dù đang trưa (%.0f °C)" % game.temperature_at(p.global_position), game.temperature_at(p.global_position) < -15.0)
	game.vitals.god = true
	game.vitals.endless = true


func _home(w: Dictionary) -> Vector3:
	return Village.stand(game.planet, VillagePlan.frame(game.planet), w.at, 0.0, game.planet.shape.village_level).origin


## Dân làng đi lại ban ngày, đêm về chỗ có đèn, không đi xuyên nhà.
func _folk(id: String) -> void:
	var v := game.planet.village
	p.place_at(_spot(Vector2(21, -21)), 0.4)  # đứng xa lối đi, kẻo dân làng dừng lại nhìn
	game.orbit.set_local_time(game.planet.shape.village, -30.0)
	Engine.time_scale = 4.0
	var walked := {}
	var stuck := 0
	for i in 60:
		for one in v.folk:
			if walked.has(one.id) and walked[one.id][0].distance_to(one.at) > 0.3:
				walked[one.id][1] += 1
			walked[one.id] = [one.at, walked[one.id][1] if walked.has(one.id) else 0]
			if one.who.has("spot") or one.who.get("keeper", false):
				continue
			for w: Dictionary in v.info.works:
				if one.at.distance_to(w.at) < w.r * 0.8 - 0.15:
					stuck += 1
			if v.info.has("decks") and game.planet.shape.deck_top(_spot(one.at)) == -INF:
				stuck += 1
		await _wait(1.0)
	var lazy := v.folk.filter(func(o: Villager) -> bool: return walked[o.id][1] == 0 and not o.who.get("keeper", false) and not o.who.has("spot"))
	_check("%s: %d dân làng đi lại, không ai đi xuyên nhà hay bước hụt khỏi sàn (%d lần)" % [id, v.folk.size(), stuck], lazy.is_empty() and stuck == 0 and v.folk.size() >= 5)
	game.orbit.set_local_time(game.planet.shape.village, 180.0)
	await _wait(40.0)
	var away := v.folk.filter(func(o: Villager) -> bool: return not o.who.has("spot") and not o.who.get("keeper", false) and o.at.distance_to(o.who.night) > 1.0)
	_check("%s: trời tối thì về đứng gần đèn %s" % [id, away.map(func(o: Villager) -> String: return "%s %s" % [o.id, o.at])], away.is_empty())
	Engine.time_scale = 1.0


## Bão không làm đau người ở trong làng; tuyết lở, lốc không nổi lên ở đó.
func _weather(id: String) -> void:
	p.place_at(_spot(Vector2(0, -6)), 0.4)
	var ev := game.events
	await _wait(1.5)
	var harsh := 0
	for i in 60:
		harsh += int(ev._choose() in EventDirector.HARSH)
	_check("%s: trong làng không chọn sự kiện dữ" % id, harsh == 0 and ev.haven > 0.9)
	if id != "bang":
		return
	game.vitals.god = false
	Progress.hp = 100.0
	ev.start("blizzard")
	await _wait(16.0)
	_check("bão tuyết trong làng: không mất máu, vẫn đi được (chậm còn %.2f)" % p.slow, Progress.hp >= 99.9 and p.slow > 0.8)
	ev.start("avalanche")
	await _until(func() -> bool: return ev.state in [EventDirector.State.FADING, EventDirector.State.IDLE], 6.0)
	_check("tuyết lở tan khi người chơi đang ở trong làng", ev.state in [EventDirector.State.FADING, EventDirector.State.IDLE])
	ev.stop()
	game.vitals.god = true


## Thú dữ ở ngay ngoài hàng rào: không vào, không đánh người trong làng; gấu thì thử thêm: ra ngoài là lại săn.
func _beasts(id: String) -> void:
	var fauna := game.planet.fauna
	var shape := game.planet.shape
	_check("%s: không con thú dữ nào sinh ra trong làng" % id, not fauna.animals.any(func(a: Node3D) -> bool: return a is Hunter and shape.in_village(a.dir, 0.0)))
	var bear: Hunter = fauna.animals.filter(func(a: Node3D) -> bool: return a is Hunter)[0]
	var blocked := true
	for i in 60:
		blocked = blocked and not bear.allowed(_spot(Vector2.from_angle(i) * 29.0 * sqrt(i / 60.0)))
	_check("%s: %s không được bước vào nền làng" % [id, bear.info.name.to_lower()], blocked)
	game.calm_beasts = false
	game.vitals.god = false
	Progress.hp = 100.0
	bear.dir = _spot(Vector2(0, -40))
	bear.herd.at = bear.dir
	p.place_at(_spot(Vector2(0, -28)), 0.4)
	var hits := fauna.hits
	var closest := INF
	for i in 40:
		await _wait(0.5)
		Progress.warmth = Rules.NORMAL  # chỉ xét chuyện bị đánh, không xét nóng lạnh
		closest = minf(closest, bear.global_position.normalized().distance_to(shape.village) * game.planet.radius)
	_check("%s: đứng ngay trong cổng 20 giây: bị đánh %d lần, thú dữ cách tâm làng gần nhất %.0f m, máu còn %.1f, trời đang %s" % [id, fauna.hits - hits, closest, Progress.hp, game.events.kind], fauna.hits == hits and Progress.hp >= 99.9 and closest > TerrainShape.VILLAGE)
	if id != "bang":
		game.calm_beasts = true
		game.vitals.god = true
		Progress.hp = 100.0
		return
	bear.dir = _spot(Vector2(0, -52))
	bear.home = bear.dir
	p.place_at(_spot(Vector2(0, -44)), 0.4)
	p.look_toward(bear.global_position)
	await _until(func() -> bool: return fauna.hits > hits, 12.0)
	_check("ra khỏi làng thì gấu lại săn", fauna.hits > hits)
	game.calm_beasts = true
	game.vitals.god = true
	Progress.hp = 100.0


## Quầy của Auk: đắt hơn 30%, mua ngọc bằng 70%, không nâng vòng.
func _stall(id: String) -> void:
	var v := game.planet.village
	p.put(v.stall_at)
	await _wait(0.6)
	var keepers := v.folk.filter(func(o: Villager) -> bool: return o.who.get("keeper", false))
	_check("%s: đứng trước quầy thì mở được, có người bán" % id, game.stall_open() and game.shop_open() and p.is_on_floor() and keepers.size() == 1)
	if id != "bang":
		return
	Progress.gemi = 500
	Progress.gems = {"ca_bong": 3}
	Progress.items = {}
	Progress.tidy()
	await _tap(KEY_F)
	var shop: ShopPanel = game.get_node("PauseMenu").get_node("%Shop")
	_check("F mở quầy", shop.is_visible_in_tree() and not shop.stall.is_empty())
	_check("giá: thuốc điều nhiệt %d, bình máu %d, ngọc %d" % [shop.price_of("thermo"), shop.price_of("health"), shop.gem_price(FishCatalog.fish("ca_bong"))], shop.price_of("thermo") == roundi(Rules.ITEMS.thermo.price * 1.3) and shop.price_of("health") == roundi(Rules.ITEMS.health.price * 1.3) and shop.gem_price(FishCatalog.fish("ca_bong")) == 7)
	shop.buy("thermo")
	_check("mua: trừ đúng tiền, có thuốc", Progress.gemi == 500 - shop.price_of("thermo") and Progress.item_count("thermo") == 1)
	var had := Progress.gemi
	shop.sell_all()
	_check("bán hết: +21 gemi", Progress.gemi == had + 21 and Progress.gem_count("ca_bong") == 0)
	_check("quầy không có nâng vòng", not shop.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.begins_with("Vòng điều nhiệt cấp")))
	await _tap(KEY_ESCAPE)
	shop.stall = {}
	_check("cửa hàng ở Verdant giữ giá cũ", shop.price_of("thermo") == Rules.ITEMS.thermo.price and shop.gem_price(FishCatalog.fish("ca_bong")) == 10)


## Túi đồ rơi từ trước khi có làng mà nằm dưới nền mới thì được nhấc lên.
func _old_bag() -> void:
	var d := _spot(Vector2(6, -14))
	var low := d * (game.planet.radius + game.planet.shape.village_level - 3.0)
	Progress.drop = {planet = "bang", at = [low.x, low.y, low.z], gems = {"ca_bong": 1}, gemi = 5}
	_check("túi rơi cũ nằm trên mặt nền làng", game.vitals.drop_point().length() >= game.planet.floor_radius(d) - 0.01)
	Progress.drop = {}


## Cầu qua suối ở một thế giới có cầu: đi bộ từ bờ này sang bờ kia.
func _bridge() -> void:
	PlanetData.world = 2 * 7919
	var next := Planet.create("goc")
	PlanetData.world = 0
	game.enter(next)
	await _wait(0.5)
	var b := game.planet.bridge
	_check("thế giới này có cầu", not b.is_empty())
	if b.is_empty():
		return
	var r := game.planet.radius
	p.place_at((b.dir - b.side * (b.half + 1.5) / r).normalized(), 0.4)
	await _wait(0.8)
	var far: Vector3 = (b.dir + b.side * (b.half + 1.5) / r).normalized() * r
	p.look_toward(far, -0.1)
	_key(KEY_W, true)
	var flew := false
	var on := false
	var t := 0.0
	while t < 8.0 and (p.global_position.normalized() * r).distance_to(far) > 1.2:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		flew = flew or p.mode == Player.Mode.FLY
		on = on or game.planet.on_bridge(p.global_position) and p.is_on_floor()
	_key(KEY_W, false)
	_check("đi bộ qua cầu (%.1f giây), chân không ướt" % t, t < 7.5 and on and not flew)
