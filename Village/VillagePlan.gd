class_name VillagePlan
extends RefCounted
## Chọn chỗ đặt làng, các điểm nhỏ, khu chợ và cầu trên địa hình ngẫu nhiên. Chạy sau cùng trong Planet.plan(), dùng bộ số riêng.
## Toạ độ trong làng là Vector2 mét tính từ tâm làng: x sang phải, y ra sau; phía trước (y âm) là cổng, quay về chỗ xuất phát.

const APART := 150.0   ## các điểm nhỏ cách nhau và cách làng chừng này mét, chật quá thì gần hơn một chút
const MARKET := 4.2    ## bán kính khu chợ cạnh cửa hàng

## Tắt làng, để bài kiểm tra so khung hình có và không có làng.
static var off := false


static func place(planet: Planet) -> void:
	if off or not VillageData.PLACES.has(planet.planet_id):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(planet.data) + 117
	var home := _find_village(planet, rng)
	if home.is_empty():
		push_warning("%s, thế giới %d: không có chỗ đặt làng" % [planet.planet_id, PlanetData.world])
		return
	var info: Dictionary = VillageData.PLACES[planet.planet_id]
	planet.shape.village_ground = home.level
	planet.shape.village_level = info.get("high", home.level)
	planet.shape.village_tone = Color(info.get("tone", "00000000"))
	planet.shape.village = home.dir
	planet.shape.village_front = home.gate
	_find_spots(planet, rng)
	_lay_decks(planet, info)
	if planet.shop_dir != Vector3.ZERO:
		_find_market(planet)
	if not planet.shape.river.is_empty():
		_find_bridge(planet)


## Chỗ này còn trống không: `wide` là bán kính cả phần đất bị san thoải ra xung quanh.
static func _free(planet: Planet, d: Vector3, wide: float, near_home: float) -> bool:
	var s := planet.shape
	var r := planet.radius
	if s.in_pool(d, wide + 16.0) or s.in_arena(d, wide + 20.0) or s.in_yard(d, wide + 17.0) or s.in_gale(d, wide + 6.0) or s.in_hole(d, wide + 5.0):
		return false
	if d.distance_to(planet.spawn_dir) * r < wide + near_home or d.distance_to(planet.clue_dir) * r < wide + 6.0:
		return false
	if planet.shop_dir != Vector3.ZERO and d.distance_to(planet.shop_dir) * r < wide + 18.0:
		return false
	for at in planet.log_dirs:
		if d.distance_to(at) * r < wide + 6.0:
			return false
	for v in s._volcanoes:
		if d.distance_to(v) * r < wide + 34.0:
			return false
	return s.river.is_empty() or s.river_nearest(d).x > wide + TerrainShape.RIVER_BANK


## Mặt biển ở hành tinh Nước còn trống không: xa rùa, không đè lên lá sen nào.
static func _open_sea(planet: Planet, d: Vector3, wide: float) -> bool:
	var s := planet.shape
	for t in s.turtles:
		if d.distance_to(t.dir) * planet.radius < wide + TerrainShape.SHELL.y + 22.0:
			return false
	for pad in s.pads:
		if d.distance_to(pad.dir) * planet.radius < wide + pad.r:
			return false
	return true


## Đất gồ ghề tới đâu trong vòng `wide` mét: [độ gồ ghề, độ cao trung bình]. Vượt `most` thì thôi, không đo tiếp.
## wet: tìm chỗ trũng sát mặt nước, cho làng nhà sàn.
static func _rough(planet: Planet, d: Vector3, wide: float, most: float, wet := false) -> Array:
	var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var sum := 0.0
	var rough := 0.0
	for k in 26:
		var h := planet.shape.height((d + side.rotated(d, k * 2.4) * wide * sqrt((k + 0.5) / 26.0) / planet.radius).normalized())
		if wet:
			rough += maxf(absf(h - 0.2) - 0.6, 0.0) * 1.4
		else:
			rough += absf(h - sum / k) if k > 0 else 0.0
			rough += maxf(1.2 - h, 0.0) * 2.5 + maxf(h - 11.0, 0.0)
		sum += h
		if rough > most:
			return [rough, sum / 26.0]
	# Mép ngoài lệch nhiều so với nền sẽ thành vách, nên tính thêm.
	for k in 24:
		var h := planet.shape.height((d + side.rotated(d, TAU * k / 24.0) * (wide + 5.0) / planet.radius).normalized())
		rough += maxf(absf(h - (sum / 26.0 if not wet else 0.0)) - 3.0, 0.0) * 1.5
	return [rough, sum / 26.0]


## Làng: đất ít phải san nhất, đi bộ từ chỗ xuất phát tới được trong chừng nửa phút.
## Ở xác tàu, trước cổng mà toàn vách đứng thì tìm chỗ khác; tìm mãi không ra thì lấy chỗ thoải nhất.
static func _find_village(planet: Planet, rng: RandomNumberGenerator) -> Dictionary:
	var tried: Array[Vector3] = []
	var best := {}
	for i in 6:
		var one := _find_sea(planet, rng) if planet.shape._style == "ocean" else _find_land(planet, rng, tried)
		if one.is_empty():
			break
		var fine := planet.shape._style == "panels"
		var way := _find_gate(planet, one, fine)
		if not fine and _climb_out(planet, one, way.dir, true) > 0.65:
			way = _find_gate(planet, one, true)
		one.gate = way.dir
		one.steep = way.steep
		if best.is_empty() or one.steep < best.steep:
			best = one
		if planet.shape._style != "panels" or one.steep < 0.62:
			break
		tried.append(one.dir)
	return best


static func _find_land(planet: Planet, rng: RandomNumberGenerator, tried: Array[Vector3]) -> Dictionary:
	var wet: bool = VillageData.PLACES[planet.planet_id].has("decks")
	# Đất dốc thì nền làng được vuốt rộng hơn, nên phải ở xa chỗ xuất phát hơn một chút.
	var home: float = 17.0 if planet.shape._style in ["volcano", "panels"] else 12.0
	var best := {}
	var least := INF
	for i in 1400:
		var d := TerrainShape.random_dir(rng)
		if i < 1000:
			d = (planet.spawn_dir + d * 0.8).normalized()
		if not _free(planet, d, TerrainShape.VILLAGE + 17.0, home) or tried.any(func(t: Vector3) -> bool: return t.distance_to(d) * planet.radius < 14.0):
			continue
		var far := d.distance_to(planet.spawn_dir) * planet.radius
		var score := maxf(far - 95.0, 0.0) * 0.30 + maxf(far - 185.0, 0.0) * 0.9
		if score > least:
			continue
		var land := _rough(planet, d, TerrainShape.VILLAGE + 12.0, least - score, wet)
		if land[0] + score < least:
			least = land[0] + score
			best = {dir = d, level = clampf(land[1], 2.6, 10.0) if not wet else -0.27}
	return best


## Làng bè: chỗ biển trống gần chỗ xuất phát nhất.
static func _find_sea(planet: Planet, rng: RandomNumberGenerator) -> Dictionary:
	var list: Array[Vector3] = []
	for i in 700:
		var d := (planet.spawn_dir + TerrainShape.random_dir(rng) * 0.9).normalized()
		if d.distance_to(planet.spawn_dir) * planet.radius > 95.0 and _free(planet, d, TerrainShape.VILLAGE + 4.0, 40.0):
			list.append(d)
	list.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(planet.spawn_dir) > b.dot(planet.spawn_dir))
	for d in list:
		if _open_sea(planet, d, TerrainShape.VILLAGE + 5.0):
			return {dir = d, level = -9.0}
	return {}


## Cổng quay về chỗ xuất phát, trừ khi trước cổng là vách đá thì xoay sang lối dễ đi nhất gần đó.
static func _find_gate(planet: Planet, home: Dictionary, fine: bool) -> Dictionary:
	var up: Vector3 = home.dir
	var to := (planet.spawn_dir - up * planet.spawn_dir.dot(up)).normalized()
	var best := {dir = to, steep = 0.0}
	var least := INF
	for i in 19:
		var way := to.rotated(up, deg_to_rad(10.0) * ceili(i * 0.5) * (1 if i % 2 else -1))
		var steep := _climb_out(planet, home, way, fine)
		var score := maxf(steep - 0.45, 0.0) + i * 0.012
		if score < least:
			least = score
			best = {dir = way, steep = steep}
	return best


## Lối ra cổng về hướng `way` dốc nhất bao nhiêu (tang của góc).
## fine: đo thêm chính giữa lối, và tính cả đoạn đất sẽ được vuốt thoải quanh làng, xem TerrainShape._shape_village().
static func _climb_out(planet: Planet, home: Dictionary, way: Vector3, fine: bool) -> float:
	var up: Vector3 = home.dir
	var steep := 0.0
	for side: float in [-1.6, 0.0, 1.6] if fine else [-1.6, 1.6]:
		var was: float = VillageData.PLACES[planet.planet_id].get("high", home.level)
		for k in 14:
			var far := 30.0 + k * 2.0
			var h := planet.shape.height((up + (way * far + way.cross(up) * side) / planet.radius).normalized())
			if fine:
				h = lerpf(home.level, h, smoothstep(TerrainShape.VILLAGE + 1.0, TerrainShape.VILLAGE + 17.0, far))
			steep = maxf(steep, absf(h - was) / 2.0)
			was = h
			if h < 0.4:
				steep += 0.2  # lối ra cổng không đâm xuống nước
	return steep


static func _find_spots(planet: Planet, rng: RandomNumberGenerator) -> void:
	var shape := planet.shape
	for kind: Dictionary in VillageData.PLACES[planet.planet_id].spots:
		var found := {}
		# Chật thì chịu gần nhau hơn, và chịu đất gồ ghề hơn.
		for apart: float in [APART, 125.0, 100.0]:
			var least: float = {APART: 34.0, 125.0: 60.0, 100.0: 90.0}[apart]
			for i in 240 if apart > 100.0 else 700:
				var d := TerrainShape.random_dir(rng)
				if kind.has("near"):
					d = (shape.village + d * 1.1).normalized()
				var gap := d.distance_to(shape.village) * planet.radius
				if gap < apart or kind.has("near") and gap > kind.near:
					continue
				if shape.spots.any(func(s: Dictionary) -> bool: return s.dir.distance_to(d) * planet.radius < apart) or not _free(planet, d, TerrainShape.SPOT + 9.0, 30.0):
					continue
				if shape._style == "ocean":
					if _open_sea(planet, d, TerrainShape.SPOT + 2.0):
						found = {dir = d, level = VillageData.PLACES[planet.planet_id].high, kind = kind.form}
						break
					continue
				var land := _rough(planet, d, TerrainShape.SPOT + 7.0, least)
				if land[0] < least:
					least = land[0]
					found = {dir = d, level = clampf(land[1], 1.6, 16.0), kind = kind.form}
			if not found.is_empty():
				break
		if not found.is_empty():
			shape.spots.append(found)


## Sàn gỗ hoặc bè: đổi từ toạ độ trong làng sang hướng trên mặt cầu, để địa hình biết chỗ nào đứng được.
static func _lay_decks(planet: Planet, info: Dictionary) -> void:
	var shape := planet.shape
	var base := frame(planet)
	for d: Dictionary in info.get("decks", []):
		shape.decks.append({a = out(planet, base, d.a), b = out(planet, base, d.get("b", d.a)), half = d.half, top = shape.village_level})
	if shape._style == "ocean":
		for s in shape.spots:
			shape.decks.append({a = s.dir, b = s.dir, half = TerrainShape.SPOT, top = s.level})


## Khu chợ nhỏ cạnh cửa hàng ở Verdant, chỉ đặt khi đất quanh đó đủ bằng.
static func _find_market(planet: Planet) -> void:
	var shape := planet.shape
	var shop := planet.shop_dir
	var to := (planet.spawn_dir - shop * planet.spawn_dir.dot(shop)).normalized()
	var least := 1.1
	for i in 90:
		var a := (0.55 + 0.05 * (i % 30)) * (1.0 if i % 2 else -1.0)
		var d := (shop + to.rotated(shop, a) * (12.5 + 1.8 * (i / 30)) / planet.radius).normalized()
		if d.distance_to(planet.spawn_dir) * planet.radius < 9.0 or d.distance_to(planet.clue_dir) * planet.radius < 7.0 or shape.river_nearest(d).x < 9.0:
			continue
		var low := INF
		var high := -INF
		var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
		for k in 13:
			var h := shape.height((d + side.rotated(d, k * 2.4) * MARKET * sqrt(k / 12.0) / planet.radius).normalized())
			low = minf(low, h)
			high = maxf(high, h)
		if low > 1.0 and high - low < least:
			least = high - low
			planet.market_dir = d


## Cầu qua suối: đoạn nước phẳng, hai bờ cao gần bằng nhau, gần làng nhất.
static func _find_bridge(planet: Planet) -> void:
	var shape := planet.shape
	var r := planet.radius
	var least := INF
	for i in range(4, shape.river.size() - 4):
		var d := shape.river[i]
		var level := shape.river_level[i]
		if absf(shape.river_level[i - 3] - shape.river_level[i + 3]) > 0.35:
			continue
		if d.distance_to(planet.spawn_dir) * r < 14.0 or d.distance_to(planet.shop_dir) * r < 20.0 or d.distance_to(planet.clue_dir) * r < 14.0 or planet.market_dir != Vector3.ZERO and d.distance_to(planet.market_dir) * r < 16.0:
			continue
		var side := (shape.river[i + 1] - shape.river[i - 1]).cross(d).normalized()
		for half: float in [7.5, 9.0]:
			var a := shape.height((d - side * half / r).normalized())
			var b := shape.height((d + side * half / r).normalized())
			if absf(a - b) > 1.6 or minf(a, b) < level + 0.25 or maxf(a, b) > level + 4.5:
				continue
			var score := absf(a - b) * 40.0 + maxf(a, b) * 2.0 + d.distance_to(shape.village) * r
			if score < least:
				least = score
				planet.bridge = {dir = d, side = side, half = half, a = a, b = b, rise = maxf(level + 1.1 - minf(a, b), 0.5)}


# ---------------------------------------------------------------- toạ độ trong làng

## Khung toạ độ của làng (spot = -1) hay của một điểm nhỏ: x sang phải, y lên trời, z ra sau.
## Làng quay mặt theo hướng cổng, điểm nhỏ quay mặt về làng.
static func frame(planet: Planet, spot := -1) -> Basis:
	var up: Vector3 = planet.shape.village if spot < 0 else planet.shape.spots[spot].dir
	var f := planet.shape.village_front
	if spot >= 0:
		f = (planet.shape.village - up * planet.shape.village.dot(up)).normalized()
	return Basis(f.cross(up), up, -f)


## Điểm trong khung -> hướng từ tâm hành tinh.
static func out(planet: Planet, base: Basis, at: Vector2) -> Vector3:
	return (base.y + (base.x * at.x + base.z * at.y) / planet.radius).normalized()


## Ngược lại với out().
static func into(planet: Planet, base: Basis, dir: Vector3) -> Vector2:
	return Vector2(dir.dot(base.x), dir.dot(base.z)) * planet.radius / maxf(dir.dot(base.y), 0.1)


## Chỗ không mọc cỏ: nền nhà, sân giữa và lối đi trong làng, nền các điểm nhỏ.
static func bare(planet: Planet, dir: Vector3) -> bool:
	var shape := planet.shape
	if shape.in_spot(dir, -1.5):
		return true
	if not shape.in_village(dir, 0.0):
		return false
	var at := into(planet, frame(planet), dir)
	if at.length() < 6.5 or absf(at.x) < 1.6 and at.y < 0.0:
		return true
	for w: Dictionary in VillageData.PLACES[planet.planet_id].works:
		if at.distance_to(w.at) < w.r or Geometry2D.get_closest_point_to_segment(at, Vector2.ZERO, w.at).distance_to(at) < 1.0:
			return true
	return false
