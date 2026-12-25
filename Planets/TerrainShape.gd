class_name TerrainShape
extends RefCounted
## Hình dạng hành tinh: với một hướng từ tâm, trả về độ cao so với mực nước biển.
## Địa hình, cây cối và nhân vật đều hỏi chung lớp này nên luôn khớp nhau.

const RIVER_HALF_WIDTH := 3.0
const RIVER_BANK := 10.0
const LEDGE := 6.5  ## vách núi xếp thành bậc cao chừng này mét
const FALL_STEP := 7.0  ## mỗi bậc thác cao bao nhiêu mét

var radius: float
var mountain_height: float
var river: PackedVector3Array = []      ## hướng (đã chuẩn hoá) dọc dòng suối
var river_level: PackedFloat32Array = [] ## độ cao mặt nước tại từng điểm

var _continent := FastNoiseLite.new()
var _hills := FastNoiseLite.new()
var _ridge := FastNoiseLite.new()
var _mask := FastNoiseLite.new()
var _river_center := Vector3.UP
var _river_cos := 2.0


const SHELL := Vector2(27.0, 34.0)  ## nửa bề ngang và nửa bề dọc của mai rùa cổ đại, mét
const PAD_CELL := 0.08
const POOL := 22.0  ## bán kính vùng câu riêng, mét

const GALE := 13.0  ## bán kính vùng bão, mét
const ROCK := -2    ## nhóm của các bệ đá quanh vùng bão, xem pads
const HOLE := 8.0   ## bán kính lỗ câu trên băng, mét
const ARENA := 34.0 ## bán kính khu khó, mét
const YARD := 26.0  ## bán kính khoảng đất phẳng của kịch bản ẩn, mét
const LAKE := 25.0  ## bán kính hồ băng nứt trong khu khó ở Hành tinh Băng

const VILLAGE := 30.0  ## bán kính làng, mét
const SPOT := 5.5      ## bán kính nền của một điểm nhỏ (chòi, giếng, tháp canh...), mét

var village := Vector3.ZERO      ## tâm làng; ZERO nếu hành tinh chưa có làng, xem Village/Village.gd
var village_level := 3.0         ## độ cao chỗ đứng trong làng: mặt đất, mặt sàn gỗ hoặc mặt bè
var village_ground := 3.0        ## độ cao mặt đất trong làng, thấp hơn chỗ đứng nếu làng dựng trên sàn
var village_tone := Color(0, 0, 0, 0)  ## màu nền làng, trong suốt là giữ màu đất cũ
var decks: Array[Dictionary] = []  ## {a, b, half, top}: sàn gỗ hoặc bè đi lại được, dải từ a tới b rộng 2 * half
var village_front := Vector3.ZERO  ## hướng từ tâm làng ra cổng, nằm ngang mặt đất
var spots: Array[Dictionary] = []  ## {dir, level}: các điểm nhỏ
var holes := PackedVector3Array()  ## tâm các lỗ câu ở Hành tinh Băng
var gale := Vector3.ZERO  ## tâm vùng bão ở Hành tinh Nước, chỗ riêng của Cá Kiếm Bão
var pool := Vector3.ZERO  ## tâm vùng câu riêng, nơi chỉ có một loài; ZERO nếu không có (Verdant)

var yard := Vector3.ZERO    ## tâm khoảng đất của kịch bản ẩn; ZERO ở Hành tinh Nước
var yard_gate := Vector3.ZERO
var yard_level := 3.0
var arena := Vector3.ZERO   ## tâm khu khó; ZERO nếu khu khó không nằm trên mặt đất (Verdant)
var gate := Vector3.ZERO    ## từ tâm khu khó nhìn ra phía lối vào
var pits := PackedVector3Array()  ## các phễu kiến sư tử trong khu khó ở Hành tinh Cát
var arena_level := 3.0      ## độ cao nền khu khó

var turtles: Array[Dictionary] = []  ## {dir, ahead, side}: ba con rùa ở Hành tinh Nước
var pads: Array[Dictionary] = []     ## {dir, r, top, group}: lá sen đứng lên được
var groves: Array[Dictionary] = []   ## {dir, wide}: các cụm sen
var _pad_cells := {}
var _scutes := PackedVector2Array()  ## tâm các tấm vảy trên mai

var _tone := FastNoiseLite.new()
var _cells := FastNoiseLite.new()
var _seams := FastNoiseLite.new()
var _blocks := FastNoiseLite.new()
var _style := "rolling"
var _land := 0.14
var _liquid_solid := false
var _colors := {}
var _volcanoes: PackedVector3Array = []


func _init(data: Dictionary) -> void:
	var p_seed := PlanetData.seed_of(data)
	radius = data.radius
	mountain_height = data.mountain
	_style = data.style
	_land = data.land
	if PlanetData.world != 0:
		# Mỗi thế giới có núi cao thấp, biển rộng hẹp khác nhau một chút.
		var change := RandomNumberGenerator.new()
		change.seed = p_seed + 5
		mountain_height *= change.randf_range(0.85, 1.2)
		_land += change.randf_range(-0.03, 0.05)
	_liquid_solid = data.liquid.solid
	for key: String in ["low", "grass", "alt", "forest", "rock", "snow", "seabed"]:
		_colors[key] = Color(data[key])
	_setup(_tone, p_seed + 10, 5.0, 2, FastNoiseLite.FRACTAL_FBM)
	_cells.seed = p_seed + 12
	_cells.noise_type = FastNoiseLite.TYPE_CELLULAR
	_cells.frequency = 5.0
	_cells.cellular_jitter = 0.8
	_cells.fractal_type = FastNoiseLite.FRACTAL_NONE
	_cells.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	_seams = _cells.duplicate()
	_seams.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	_blocks = _cells.duplicate()
	_blocks.seed = p_seed + 13
	_blocks.frequency = 9.0
	_blocks.cellular_jitter = 1.0
	_setup(_continent, p_seed, 1.15, 4, FastNoiseLite.FRACTAL_FBM)
	_setup(_hills, p_seed + 1, 6.0, 3, FastNoiseLite.FRACTAL_FBM)
	_setup(_ridge, p_seed + 2, 2.4, 4, FastNoiseLite.FRACTAL_RIDGED)
	_setup(_mask, p_seed + 3, 1.7, 2, FastNoiseLite.FRACTAL_FBM)
	if _style == "volcano":
		var rng := RandomNumberGenerator.new()
		rng.seed = p_seed
		for i in 60:
			var d := random_dir(rng)
			var free := _volcanoes.size() < 7
			for v in _volcanoes:
				free = free and v.angle_to(d) > 0.65
			if free:
				_volcanoes.append(d)
	if _style in ["swamp", "dunes", "volcano", "panels", "garden"]:
		_place_pool(p_seed)
	if _style in ["swamp", "dunes", "volcano", "panels", "ice"]:
		_place_arena(p_seed)
	if _style == "ocean":
		_place_ocean(p_seed)
	if data.get("river", false):
		_carve_river(p_seed)
	if _style not in ["ocean", "garden"]:
		_place_yard(p_seed)


func _setup(n: FastNoiseLite, s: int, freq: float, octaves: int, fractal: int) -> void:
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = s
	n.frequency = freq
	n.fractal_octaves = octaves
	n.fractal_type = fractal


## Độ cao trước khi có suối.
func raw_height(dir: Vector3) -> float:
	var land := _continent.get_noise_3dv(dir) + _land
	match _style:
		"dunes":
			if land < 0.0:
				return -3.0 * smoothstep(0.0, 0.12, -land) - 0.3
			# Sống cồn cát sắc, lượn theo gió.
			var w := _hills.get_noise_3dv(dir) * 2.2
			var wave := 1.0 - absf(sin(dir.x * 13.0 + dir.y * 9.0 + w * 2.0))
			var h := 1.6 * smoothstep(0.0, 0.1, land) + wave * wave * 6.5 * smoothstep(0.02, 0.3, land)
			var mesa := smoothstep(0.24, 0.30, _mask.get_noise_3dv(dir) + land * 0.25)
			return h + _crag(dir, mesa * mountain_height * (0.55 + 0.25 * _ridge.get_noise_3dv(dir)), 0.75)
		"swamp":
			if land < 0.0:
				return -4.0 * smoothstep(0.0, 0.2, -land) - 0.3
			var h := 2.2 * smoothstep(0.0, 0.18, land) + absf(_hills.get_noise_3dv(dir)) * 3.0 * smoothstep(0.02, 0.15, land)
			# Kênh nước uốn khúc và những vũng bùn nông.
			var bend := absf(_mask.get_noise_3dv(dir * 2.3 + Vector3.ONE * 4.0))
			var wet := smoothstep(0.24, 0.16, land + _mask.get_noise_3dv(dir) * 0.3)
			h = lerpf(h, -1.5, smoothstep(0.085, 0.025, bend) * wet)
			h = lerpf(h, -0.7, smoothstep(0.26, 0.38, _hills.get_noise_3dv(dir * 1.6 + Vector3.ONE * 9.0)) * wet)
			return h + _crag(dir, smoothstep(0.20, 0.27, land + _mask.get_noise_3dv(dir) * 0.3) * mountain_height * 0.55, 0.7)
		"ocean":
			return maxf(sea_bed(dir), _shell(dir))
		"garden":
			return maxf(3.0 + _hills.get_noise_3dv(dir * 0.7) * 3.5, 1.5)
		"panels":
			# Mỗi ô là một tấm vỏ tàu ở độ cao riêng, rãnh giữa các tấm ngập nước đen.
			var cell := _cell(dir)
			var gap := _gap(dir)
			var base := 2.0 + floorf(cell * 5.0) * 1.7 + smoothstep(0.1, 0.5, land) * mountain_height
			if land < -0.13:
				base = -5.0
			elif cell < 0.13:
				base = -3.0
			return lerpf(-2.5, base, smoothstep(0.03, 0.09, gap))
		"volcano":
			var h := -5.0 * smoothstep(0.0, 0.25, -land) - 0.3
			if land >= 0.0:
				h = 3.5 * smoothstep(0.0, 0.2, land) + maxf(_ridge.get_noise_3dv(dir), 0.0) * 7.0 * smoothstep(0.03, 0.25, land)
			for v in _volcanoes:
				var d := v.angle_to(dir) * radius
				if d < 62.0:
					var cone := pow(1.0 - d / 62.0, 1.7) * mountain_height * 2.1 + _hills.get_noise_3dv(dir) * 2.5 * (1.0 - d / 62.0)
					# Miệng núi lửa lõm xuống.
					cone -= smoothstep(11.0, 3.0, d) * 13.0
					h = maxf(h, _crag(dir, cone, 0.6 * smoothstep(9.0, 20.0, d)))
			return h
	if land < 0.0:
		return -13.0 * smoothstep(0.0, 0.30, -land) - 0.3
	var h := 6.0 * smoothstep(0.0, 0.32, land)
	h += _hills.get_noise_3dv(dir) * 4.0 * smoothstep(0.02, 0.20, land)
	var m := smoothstep(0.24, 0.56, land + _mask.get_noise_3dv(dir) * 0.45)
	var r := clampf(_ridge.get_noise_3dv(dir) * 0.5 + 0.5, 0.0, 1.0)
	return h + _crag(dir, m * pow(r, 1.6) * mountain_height, 0.85)


## Đẽo núi thành khối và bậc: sườn dựng đứng, mặt bậc gần phẳng, mỗi khối lệch cao độ một chút.
func _crag(dir: Vector3, h: float, amount: float) -> float:
	if h < 2.0 or amount <= 0.0:
		return h
	var lift := (_blocks.get_noise_3dv(dir) * 0.5 + 0.5) * LEDGE
	var t := (h + lift) / LEDGE
	var step := (floorf(t) + smoothstep(0.45, 0.95, t - floorf(t))) * LEDGE - lift
	return lerpf(h, maxf(step, h * 0.35), amount * smoothstep(2.0, 9.0, h))


## Độ cao chỗ đứng: mặt đất, hoặc mặt sàn nếu có sàn ở trên.
func height(dir: Vector3) -> float:
	return maxf(ground(dir), deck_top(dir)) if not decks.is_empty() else ground(dir)


## Mặt sàn của làng tại một hướng, -INF nếu không có sàn.
func deck_top(dir: Vector3) -> float:
	if dir.distance_to(village) * radius > VILLAGE + 6.0 and not in_spot(dir, 1.0):
		return -INF
	for d in decks:
		var way: Vector3 = d.b - d.a
		var t := clampf((dir - d.a).dot(way) / maxf(way.length_squared(), 1e-9), 0.0, 1.0)
		if dir.distance_to(d.a + way * t) * radius < d.half:
			return d.top
	return -INF


## Độ cao mặt đất, không tính sàn của làng.
func ground(dir: Vector3) -> float:
	var h := raw_height(dir)
	if arena != Vector3.ZERO and _style != "ocean":
		h = _shape_arena(dir, h)
	if yard != Vector3.ZERO:
		h = _shape_yard(dir, h)
	if village != Vector3.ZERO and _style != "ocean":
		h = _shape_village(dir, h)
	if _style == "ice":
		return h
	if pool != Vector3.ZERO and _style != "ocean":
		return _dig_pool(dir, h)
	if _style == "ocean":
		var pad := pad_at(dir)
		return h if pad.is_empty() else maxf(h, pad.top)
	if dir.dot(_river_center) < _river_cos:
		return h
	var near := river_nearest(dir)
	if near.x >= RIVER_BANK:
		return h
	var bed := near.y - 0.9
	return minf(h, lerpf(bed, h, smoothstep(RIVER_HALF_WIDTH + 0.4, RIVER_BANK, near.x)))


## Vùng câu riêng: lòng tròn đầy bùn, cát lún, dung nham..., bờ đất cao bao kín nên không thông với vùng nước nào khác.
func _dig_pool(dir: Vector3, h: float) -> float:
	var away := dir.distance_to(pool) * radius
	if away > POOL + 16.0:
		return h
	var bank := clampf(h, 1.35, 2.2) if _style != "garden" else 0.45  # hồ ở hành tinh thứ Tám có bờ thấp để nhìn thấy nước
	h = lerpf(bank, h, smoothstep(POOL + 7.0, POOL + 16.0, away))
	return lerpf(-2.8, h, smoothstep(POOL - 3.5, POOL + 1.5, away))


## Khoảng đất phẳng của kịch bản ẩn.
func _shape_yard(dir: Vector3, h: float) -> float:
	return lerpf(yard_level, h, smoothstep(YARD + 1.0, YARD + 17.0, dir.distance_to(yard) * radius))


## Nền làng và nền các điểm nhỏ. Chúng cách xa mọi chỗ khác nên không làm chỗ nào khác xê dịch.
func _shape_village(dir: Vector3, h: float) -> float:
	var away := dir.distance_to(village) * radius
	if away < VILLAGE + 17.0:
		var flat := village_ground
		if _style == "swamp":
			flat += maxf(_hills.get_noise_3dv(dir * 4.0), -0.05) * 0.55  # vài mô bùn nhô lên giữa vũng nước nông
		return lerpf(flat, h, smoothstep(VILLAGE + 1.0, VILLAGE + 17.0, away))
	for s in spots:
		away = dir.distance_to(s.dir) * radius
		if away < SPOT + 9.0:
			return lerpf(s.level, h, smoothstep(SPOT + 0.5, SPOT + 9.0, away))
	return h


## Nền khu khó: san phẳng rồi tạo dáng riêng cho từng hành tinh.
func _shape_arena(dir: Vector3, h: float) -> float:
	var away := dir.distance_to(arena) * radius
	if away > ARENA + 20.0:
		return h
	var flat := arena_level
	match _style:
		"dunes":
			# Lòng chảo cát, quanh mép là cồn cao.
			flat += _hills.get_noise_3dv(dir * 3.0) * 0.5 + 4.0 * smoothstep(ARENA - 7.0, ARENA + 3.0, away)
			for p in pits:
				flat -= 2.1 * maxf(1.0 - dir.distance_to(p) * radius / AntlionValley.PIT, 0.0)
		"swamp":
			flat += _hills.get_noise_3dv(dir * 3.0) * 0.45
		"ice":
			flat -= 2.8 * smoothstep(LAKE + 1.0, LAKE - 1.5, away)
		"volcano":
			# Vành miệng núi lửa, có một khe thấp làm lối vào.
			var side := (dir - arena * dir.dot(arena)).normalized().dot(gate)
			var rim := lerpf(9.5 + _hills.get_noise_3dv(dir * 2.0) * 2.0, Crater.GATE, smoothstep(0.90, 0.97, side))
			flat = lerpf(arena_level - 2.0, arena_level + rim, smoothstep(20.5, 26.0, away))
	return lerpf(flat, h, smoothstep(ARENA - 4.0 if _style == "volcano" else ARENA + 2.0, ARENA + 20.0, away))


func in_arena(dir: Vector3, margin: float) -> bool:
	return arena != Vector3.ZERO and dir.distance_to(arena) * radius < ARENA + margin


## Đất dành riêng (vùng câu riêng, khu khó, làng): cây, đá, thú và chỗ xuất phát không đặt vào đây.
func reserved(dir: Vector3, margin: float) -> bool:
	return in_pool(dir, margin) or in_gale(dir, margin + 5.0) or in_arena(dir, margin) or in_yard(dir, margin) or in_village(dir, margin) or in_spot(dir, margin)


func in_village(dir: Vector3, margin: float) -> bool:
	return village != Vector3.ZERO and dir.distance_to(village) * radius < VILLAGE + margin


## Dải đất 32 m trước cổng làng, để trống cho người đi bộ tới.
func in_lane(dir: Vector3, margin: float) -> bool:
	if village == Vector3.ZERO or dir.distance_to(village) * radius > VILLAGE + 32.0:
		return false
	var ahead := dir.dot(village_front) * radius
	return ahead > 0.0 and absf(dir.dot(village_front.cross(village))) * radius < 2.0 + margin


func in_spot(dir: Vector3, margin: float) -> bool:
	for s in spots:
		if dir.distance_to(s.dir) * radius < SPOT + margin:
			return true
	return false


func in_yard(dir: Vector3, margin: float) -> bool:
	return yard != Vector3.ZERO and dir.distance_to(yard) * radius < YARD + margin


func in_pool(dir: Vector3, margin: float) -> bool:
	return pool != Vector3.ZERO and dir.distance_to(pool) * radius < POOL + margin


func in_gale(dir: Vector3, margin: float) -> bool:
	return gale != Vector3.ZERO and dir.distance_to(gale) * radius < GALE + margin


func in_hole(dir: Vector3, margin: float) -> bool:
	for h in holes:
		if dir.distance_to(h) * radius < HOLE + margin:
			return true
	return false


## Khoét lỗ câu trên biển băng: một lỗ gần chỗ xuất phát, còn lại rải khắp nơi.
func place_holes(near: Vector3, p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 41
	var free: Array[Vector3] = []
	for i in 2600:
		var d := random_dir(rng)
		if i < 900:
			d = (near + d * 0.5).normalized()
		if height(d) > -1.2:
			continue
		if _all_sea(d, HOLE + 4.0):
			free.append(d)
	free.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(near) > b.dot(near))
	# Hồ lớn dành riêng cho một loài: chỗ băng rộng gần nhất nhưng không sát chỗ xuất phát.
	for d in free:
		if pool == Vector3.ZERO and d.distance_to(near) * radius > 70.0 and _all_sea(d, POOL + 4.0) and _all_sea(d, POOL * 0.5):
			pool = d
	for d in free:
		var apart := not in_pool(d, 45.0)
		for h in holes:
			apart = apart and d.distance_to(h) * radius > 62.0
		if apart and holes.size() < 26:
			holes.append(d)


func _all_sea(d: Vector3, meters: float) -> bool:
	var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	for k in 10:
		if height((d + side.rotated(d, k * TAU / 10.0) * meters / radius).normalized()) > -0.3:
			return false
	return true


## Chọn vùng đất thấp, ít dốc nhất để đào vũng.
func _place_pool(p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 31
	var best := INF
	var found := Vector3.UP
	for i in 260:
		var d := random_dir(rng)
		var side := d.cross(random_dir(rng)).normalized()
		var rough := 0.0
		for k in 18:
			var out := side.rotated(d, k * 2.4) * (8.0 + 1.75 * k) / radius
			rough += absf(raw_height((d + out).normalized()) - 1.0)
		if rough < best:
			best = rough
			found = d
	pool = found


## Chọn chỗ đất ít gồ ghề nhất để đặt khu khó, cách xa vùng câu riêng và các núi lửa.
func _place_arena(p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 61
	var best := INF
	for i in 300:
		var d := random_dir(rng)
		var free := not in_pool(d, ARENA + 45.0)
		for v in _volcanoes:
			free = free and v.angle_to(d) * radius > 62.0 + ARENA
		if not free:
			continue
		var side := d.cross(random_dir(rng)).normalized()
		var sum := 0.0
		var rough := 0.0
		for k in 20:
			var h := raw_height((d + side.rotated(d, k * 2.4) * (3.0 + 2.0 * k) / radius).normalized())
			rough += absf(h - sum / k) if k > 0 else 0.0
			rough += maxf(1.0 - h, 0.0) * 2.0 + maxf(h - 10.0, 0.0)
			sum += h
			if rough > best:
				break
		if rough < best:
			best = rough
			arena = d
			arena_level = clampf(sum / 20.0, 3.3, 9.0) if _style != "swamp" else 1.75
	gate = arena.cross(random_dir(rng)).normalized()
	if _style == "dunes":
		for p in AntlionValley.PITS:
			pits.append((arena + gate.rotated(arena, deg_to_rad(p.x)) * p.y / radius).normalized())


## Khoảng đất phẳng cho kịch bản ẩn: xa vùng câu riêng, khu khó, núi lửa và dòng suối.
func _place_yard(p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 83
	var best := INF
	var found := Vector3.ZERO
	var sea_level := 0.0
	for i in 400:
		var d := random_dir(rng)
		var free := not in_pool(d, YARD + 30.0) and not in_arena(d, YARD + 30.0) and (river.is_empty() or river_nearest(d).x > YARD + 22.0)
		for v in _volcanoes:
			free = free and v.angle_to(d) * radius > 60.0 + YARD
		if not free:
			continue
		var side := d.cross(random_dir(rng)).normalized()
		var sum := 0.0
		var rough := 0.0
		for k in 20:
			var h := raw_height((d + side.rotated(d, k * 2.4) * (2.0 + 1.6 * k) / radius).normalized())
			rough += absf(h - sum / k) if k > 0 else 0.0
			rough += maxf(1.0 - h, 0.0) * 2.0 + maxf(h - 12.0, 0.0)
			sum += h
			if rough > best:
				break
		if rough < best:
			best = rough
			found = d
			sea_level = sum / 20.0
	yard = found
	yard_level = clampf(sea_level, 3.0, 11.0) if _style != "swamp" else 1.9
	yard_gate = yard.cross(random_dir(rng)).normalized()


## Đáy biển, không tính mai rùa và lá sen.
func sea_bed(dir: Vector3) -> float:
	return -9.0 + _hills.get_noise_3dv(dir) * 3.0


## Điểm trên lưới địa hình. Mai rùa có lưới riêng nên ở đây chỉ lấy đáy biển.
func mesh_point(dir: Vector3) -> Vector3:
	return dir * (radius + (sea_bed(dir) if _style == "ocean" else ground(dir)))


func pad_at(dir: Vector3) -> Dictionary:
	for i: int in _pad_cells.get(Vector3i((dir / PAD_CELL).floor()), []):
		var p := pads[i]
		if dir.distance_to(p.dir) * radius < p.r:
			return p
	return {}


## Lá sen gần nhất đủ rộng để thả người xuống.
func nearest_pad(dir: Vector3, least: float) -> Dictionary:
	var best := {}
	for p in pads:
		if p.r >= least and (best.is_empty() or dir.dot(p.dir) > dir.dot(best.dir)):
			best = p
	return best


## Toạ độ trên lưng rùa gần nhất, mét: (ngang, dọc). Vector2.INF nếu ở xa.
func on_turtle(dir: Vector3) -> Vector2:
	for t in turtles:
		if dir.dot(t.dir) > 0.975:
			var at := Vector2(dir.dot(t.side), dir.dot(t.ahead)) * radius
			if (at / SHELL).length() < 1.15:
				return at
	return Vector2.INF


## (khoảng cách tới tâm vảy, khoảng cách tới rãnh giữa hai vảy), mét.
func scute(at: Vector2) -> Vector2:
	var first := INF
	var second := INF
	for c in _scutes:
		var d := at.distance_to(c)
		if d < first:
			second = first
			first = d
		elif d < second:
			second = d
	return Vector2(first, second - first)


func _shell(dir: Vector3) -> float:
	var at := on_turtle(dir)
	if at == Vector2.INF:
		return -99.0
	var rim := (at / SHELL).length()
	var s := scute(at)
	var h := 1.1 + 11.0 * pow(1.0 - minf(rim * rim, 1.0), 0.62)
	h += 1.0 * smoothstep(10.0, 0.0, s.x) - 1.3 * smoothstep(2.0, 0.3, s.y) * smoothstep(0.45, 0.7, rim)
	return lerpf(h, -9.0, smoothstep(1.0, 1.08, rim))


func _place_ocean(p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed + 21
	# Năm vảy giữa sống lưng, bốn vảy mỗi bên, hai mươi hai vảy viền như mai rùa thật.
	for v: float in [-0.78, -0.40, 0.0, 0.40, 0.76]:
		_scutes.append(Vector2(0, v) * SHELL)
	for v: float in [-0.58, -0.20, 0.20, 0.56]:
		for u: float in [-0.52, 0.52]:
			_scutes.append(Vector2(u, v) * SHELL)
	for i in 22:
		var a := TAU * (i + 0.5) / 22.0
		_scutes.append(Vector2(cos(a), sin(a)) * 0.96 * SHELL)
	var home := random_dir(rng)
	var out := home.cross(random_dir(rng)).normalized()
	# Mỗi con một nơi, cách nhau khoảng 180-215 m nên đứng trên con này không thấy con kia.
	for i in 3:
		var d := home
		if i > 0:
			d = _beside(home, out.rotated(home, i * 1.15 + rng.randf_range(-0.05, 0.05)), rng.randf_range(185.0, 205.0))
		var ahead := d.cross(random_dir(rng)).normalized()
		turtles.append({dir = d, ahead = ahead, side = ahead.cross(d).normalized()})
	# Vòng lá sen lớn bao quanh vùng nước riêng, cách xa mọi con rùa.
	var other := RandomNumberGenerator.new()
	other.seed = p_seed + 47
	for i in 400:
		var d := random_dir(other)
		var gap := INF
		for t in turtles:
			gap = minf(gap, d.distance_to(t.dir) * radius)
		if gap > 85.0 and gap < 130.0:
			pool = d
			break
	# Vùng biển trống cho khu khó, có một lá sen lớn đứng yên làm chỗ xuất phát.
	for i in 900:
		var d := random_dir(other)
		var gap := INF
		for t in turtles:
			gap = minf(gap, d.distance_to(t.dir) * radius)
		if gap > 88.0 and not in_pool(d, ARENA + 45.0):
			arena = d
			break
	gate = arena.cross(random_dir(other)).normalized()
	_add_pad(_beside(arena, gate, ARENA + 4.0), 4.3, -1, 0.0, other)
	for i in 9:
		_add_pad(_beside(pool, home.cross(pool).normalized().rotated(pool, i * TAU / 9.0), POOL + 4.2), 4.0, -1, 0.0, other)
	# Vùng bão: xa rùa, xa vùng riêng và khu khó, quanh có sáu bệ đá.
	var third := RandomNumberGenerator.new()
	third.seed = p_seed + 83
	var most := 0.0
	for i in 500:
		var d := random_dir(third)
		var gap := minf(d.distance_to(pool) * radius - 25.0, d.distance_to(arena) * radius - 45.0)
		for t in turtles:
			gap = minf(gap, d.distance_to(t.dir) * radius)
		if gap > most:
			most = gap
			gale = d
	for i in 6:
		_add_pad(_beside(gale, home.cross(gale).normalized().rotated(gale, i * TAU / 6.0), GALE + 3.4), 3.8, ROCK, 0.0, third)
	# Quanh mỗi con rùa có bốn cụm sen, còn lại rải khắp hành tinh.
	for i in 48:
		var d := random_dir(rng)
		var wide := rng.randf_range(11.0, 24.0)
		if i < 12:
			d = _beside(turtles[i % 3].dir, turtles[i % 3].ahead.rotated(turtles[i % 3].dir, (i / 3) * 1.57 + rng.randf_range(0.45, 1.1)), rng.randf_range(58.0, 70.0))
			wide = 14.0
		groves.append({dir = d, wide = wide})
		for k in int(wide * 2.4):
			var at := _beside(d, d.cross(random_dir(rng)).normalized(), wide * sqrt(rng.randf()))
			_add_pad(at, lerpf(0.9, 4.4, pow(rng.randf(), 1.7)), groves.size() - 1, 0.25, rng)


func _beside(d: Vector3, way: Vector3, meters: float) -> Vector3:
	return d.rotated(d.cross(way).normalized(), meters / radius)


func _add_pad(d: Vector3, r: float, group: int, gap: float, rng: RandomNumberGenerator) -> void:
	if group >= 0 and (in_pool(d, r + 0.5) or in_gale(d, r + 9.0) or in_arena(d, r + 1.0)):
		return
	for t in turtles:
		if (Vector2(d.dot(t.side), d.dot(t.ahead)) * radius / (SHELL + Vector2.ONE * (r + 14.0))).length() < 1.0 and d.dot(t.dir) > 0.9:
			return
	var low := Vector3i(((d - Vector3.ONE * (r + 5.0) / radius) / PAD_CELL).floor())
	var high := Vector3i(((d + Vector3.ONE * (r + 5.0) / radius) / PAD_CELL).floor())
	var cells: Array[Vector3i] = []
	for x in range(low.x, high.x + 1):
		for y in range(low.y, high.y + 1):
			for z in range(low.z, high.z + 1):
				cells.append(Vector3i(x, y, z))
	for c in cells:
		for i: int in _pad_cells.get(c, []):
			if d.distance_to(pads[i].dir) * radius < r + pads[i].r + gap:
				return
	pads.append({dir = d, r = r, top = 0.42 + rng.randf_range(0.0, 0.10), group = group})
	for c in cells:
		_pad_cells.get_or_add(c, []).append(pads.size() - 1)


func point(dir: Vector3) -> Vector3:
	return dir * (radius + height(dir))


func normal(dir: Vector3) -> Vector3:
	var a := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
	var b := dir.cross(a)
	var e := 1.5 / radius
	var p := point(dir)
	var n := (point((dir + a * e).normalized()) - p).cross(point((dir + b * e).normalized()) - p).normalized()
	return n if n.dot(dir) > 0.0 else -n


func _cell(dir: Vector3) -> float:
	return _cells.get_noise_3dv(dir) * 0.5 + 0.5


func _gap(dir: Vector3) -> float:
	return _seams.get_noise_3dv(dir) + 1.0


## Độ sâu chất lỏng tại một hướng (0 = đất khô). Băng cứng thì đi được nên coi như khô.
func liquid_depth(dir: Vector3) -> float:
	if _liquid_solid:
		return 3.0 if in_hole(dir, 0.0) or in_pool(dir, 0.0) else 0.0
	return maxf(liquid_level(dir) - height(dir), 0.0)


## Độ cao mặt nước tại một hướng, tính cả suối.
func liquid_level(dir: Vector3) -> float:
	if not river.is_empty() and dir.dot(_river_center) >= _river_cos:
		var near := river_nearest(dir)
		if near.x < RIVER_HALF_WIDTH + 0.8:
			return maxf(near.y, 0.0)
	return 0.0


## Hành tinh Cát: 0..1, độ xanh tốt quanh Giếng Sao. Nơi khác luôn 0.
func oasis(dir: Vector3) -> float:
	if _style != "dunes" or pool == Vector3.ZERO:
		return 0.0
	var out := dir.distance_to(pool) * radius - POOL + _tone.get_noise_3dv(dir) * 5.0
	return smoothstep(17.0, 9.0, out) * smoothstep(-1.0, 1.0, out)


## Màu của một mặt địa hình. Alpha < 1 nghĩa là mặt đó tự phát sáng.
func color(dir: Vector3, h: float, flat: float) -> Color:
	var c := _wild_color(dir, h, flat)
	if village_tone.a > 0.0 and in_village(dir, 9.0):
		var away := dir.distance_to(village) * radius + _tone.get_noise_3dv(dir * 3.0) * 5.0
		c = c.lerp(Color(village_tone.lightened(0.10 * _tone.get_noise_3dv(dir * 5.0)), 1.0), smoothstep(VILLAGE + 5.0, VILLAGE - 3.0, away))
	return c


func _wild_color(dir: Vector3, h: float, flat: float) -> Color:
	var tone := _tone.get_noise_3dv(dir)
	if _style == "panels":
		return _panel_color(dir, h, flat, tone)
	if _style == "ocean" and h > 0.0:
		return _shell_color(dir, flat, tone)
	var c: Color = _colors.grass.lerp(_colors.alt, smoothstep(0.0, 0.35, tone)).lerp(_colors.forest, smoothstep(0.05, 0.4, -tone))
	c = _colors.low.lerp(c, smoothstep(0.7, 1.5, h + tone))
	if h < 0.0:
		c = _colors.low.lerp(_colors.seabed, smoothstep(0.3, 5.0, -h))
	# Vách đá có vân ngang như các lớp trầm tích.
	var band := sin(h * 1.55 + tone * 5.0) * 0.5 + 0.5
	var stone: Color = _colors.rock.darkened(0.20).lerp(_colors.rock.lightened(0.10), band)
	if _style == "dunes":
		# Cồn cát dốc vẫn là cát, chỉ núi đá mới lộ vân.
		c = c.lerp(_colors.forest, smoothstep(0.88, 0.6, flat) * 0.55)
		c = c.lerp(stone, smoothstep(0.80, 0.62, flat) * smoothstep(8.5, 11.0, h))
		c = c.lerp(Color("7fae4a").lerp(Color("5c9a48"), smoothstep(-0.2, 0.3, tone)), oasis(dir))
	else:
		c = c.lerp(stone, smoothstep(0.84, 0.72, flat) * smoothstep(0.5, 2.0, h))
	if _style in ["rolling", "ice"]:
		c = c.lerp(stone, smoothstep(17.0, 23.0, h + tone * 5.0))
		var line := 27.0 if _style != "ice" else 4.0
		c = c.lerp(_colors.snow, smoothstep(line, line + 3.0, h + tone * 5.0) * smoothstep(0.42, 0.62, flat))
	if _style == "volcano":
		for v in _volcanoes:
			var d := v.angle_to(dir) * radius
			if d < 7.0:
				return Color(1.0, 0.42, 0.08, 0.35)
			# Vệt dung nham chảy xuống sườn núi.
			if d < 55.0 and absf(_hills.get_noise_3dv(dir * 1.3)) < 0.030:
				return Color(1.0, 0.30, 0.05, lerpf(0.45, 0.8, d / 55.0))
	return c


## Mai rùa: vảy nâu có vòng tuổi, rãnh sẫm, rêu bám từng mảng.
func _shell_color(dir: Vector3, flat: float, tone: float) -> Color:
	var at := on_turtle(dir)
	if at == Vector2.INF:
		return Color("4f9d58") if deck_top(dir) == -INF else Color("d0b070")
	var s := scute(at)
	var ring := sin(s.x * 2.6) * 0.5 + 0.5
	var c: Color = _colors.rock.darkened(0.24).lerp(_colors.rock.lightened(0.10), ring * smoothstep(9.0, 3.0, s.x) + 0.25 * ring)
	c = c.lerp(_colors.rock.darkened(0.72), smoothstep(1.5, 0.3, s.y))
	# Rêu mọc dày ở giữa lưng (chỗ có rừng), ra gần mép chỉ còn bám theo rãnh.
	var rim := (at / SHELL).length()
	var moss := _hills.get_noise_3dv(dir * 6.0) * 0.55 + tone * 0.2 + 0.46 * smoothstep(0.66, 0.42, rim) + 0.30 * smoothstep(2.3, 1.0, s.y)
	c = c.lerp(_colors.forest, smoothstep(0.05, 0.20, moss) * smoothstep(0.35, 0.70, flat))
	return c.lerp(_colors.alt, smoothstep(0.30, 0.50, moss) * smoothstep(0.55, 0.85, flat))


func _panel_color(dir: Vector3, h: float, flat: float, tone: float) -> Color:
	var cell := _cell(dir)
	var gap := _gap(dir)
	var c: Color = [_colors.grass, _colors.alt, _colors.forest, _colors.low, _colors.snow][int(cell * 47.0) % 5]
	c = c.lerp(Color("7a3c26"), smoothstep(0.05, 0.4, tone) * 0.55)  # gỉ sét
	if flat < 0.8:
		c = _colors.rock
	if h < 0.0:
		c = _colors.seabed
	elif gap < 0.085 and h > 0.3 and flat < 0.75 and fposmod(dir.dot(Vector3(127.1, 311.7, 74.7)) * 43.7, 1.0) < 0.30:
		# Năng lượng còn rò ra ở khe các tấm vỏ: chỗ xanh, chỗ cam.
		if tone > 0.10:
			return Color(0.10, 0.55, 0.95, 0.62)
		if tone < -0.16:
			return Color(1.0, 0.34, 0.08, 0.62)
	return c


## Trả về (khoảng cách tới suối, độ cao mặt suối), đơn vị mét.
func river_nearest(dir: Vector3) -> Vector2:
	var best := INF
	var level := 0.0
	for i in river.size() - 1:
		var ab := river[i + 1] - river[i]
		var t := clampf((dir - river[i]).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := dir.distance_squared_to(river[i] + ab * t)
		if d < best:
			best = d
			level = lerpf(river_level[i], river_level[i + 1], t)
	return Vector2(sqrt(best) * radius, level)


## Thử nhiều sườn núi và hướng chảy, chọn dòng xuống tới biển mà ít phải đào nhất.
func _carve_river(p_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	var step := 2.0 / radius
	var best_score := -INF
	var best: PackedVector3Array = []
	for _i in 500:
		var start := random_dir(rng)
		var top := raw_height(start)
		if top < mountain_height * 0.42 or top > mountain_height * 0.75:
			continue
		for k in 10:
			var tangent := start.cross(random_dir(rng)).normalized()
			var bend := rng.randf_range(0.0, TAU)
			var dir := start
			var pts := PackedVector3Array([start])
			var low := top
			var dug := 0.0
			for s in 130:
				tangent = tangent.rotated(dir, sin(s * 0.13 + bend) * 0.035)
				dir = (dir + tangent * step).normalized()
				tangent = (tangent - dir * tangent.dot(dir)).normalized()
				var h := raw_height(dir)
				low = minf(low, h)
				dug = maxf(dug, h - low)
				pts.append(dir)
				if h < -1.0 or dug > 8.0:
					break
			if low < -0.5 and dug <= 8.0 and pts.size() > 20:
				var score := top - dug * 3.0 - pts.size() * 0.05
				if score > best_score:
					best_score = score
					best = pts
	if best.is_empty():
		return
	river = best
	var low := raw_height(best[0])
	for d in best:
		low = minf(low, raw_height(d))
		# Mặt nước đi theo bậc: đoạn phẳng rồi đổ thác.
		var f := low / FALL_STEP
		var stepped := (floorf(f) + smoothstep(0.72, 1.0, f - floorf(f))) * FALL_STEP
		river_level.append(maxf(lerpf(low, stepped, 0.85) - 0.3, 0.06))
	_river_center = best[best.size() / 2]
	var min_dot := 1.0
	for d in best:
		min_dot = minf(min_dot, d.dot(_river_center))
	_river_cos = cos(acos(clampf(min_dot, -1.0, 1.0)) + (RIVER_BANK + 2.0) / radius)


static func random_dir(rng: RandomNumberGenerator) -> Vector3:
	var z := rng.randf_range(-1.0, 1.0)
	var a := rng.randf_range(0.0, TAU)
	var r := sqrt(1.0 - z * z)
	return Vector3(r * cos(a), z, r * sin(a))
