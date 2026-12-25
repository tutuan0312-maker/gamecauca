class_name Planet
extends Node3D
## Hành tinh đang ở gần người chơi, dựng đầy đủ chi tiết từ PlanetData.
## Hành tinh này luôn nằm ở gốc toạ độ; các hành tinh khác hiện bằng FarPlanet.
## build() chạy được trong luồng phụ, trước khi node vào cây.

const FACES: Array[Vector3] = [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const CHUNKS := 5   ## số mảnh mỗi cạnh của một mặt lập phương
const MAP := Vector2i(512, 256)  ## cỡ ảnh bản đồ nhỏ
const QUADS := 32   ## số ô mỗi cạnh của một mảnh
const SEA := 90     ## số ô mặt nước mỗi cạnh của một mặt lập phương

var data: Dictionary
var planet_id := ""
var planet_name := ""
var radius := 200.0
var gravity := 18.0  ## gia tốc rơi, m/s² (18 = 1 g)
var shape: TerrainShape
var spawn_dir := Vector3.UP
var gale: Gale  ## chỉ có ở hành tinh Nước
var sun_dir := Vector3.UP
var map_texture: ImageTexture  ## cả hành tinh trải phẳng, dùng cho mini map
var flash := 0.0  ## chớp sáng trong cơn giông
var islands: Array[CloudIsland] = []
var water := FishWater.new()  ## những chỗ câu được
var shop: Shop
var shop_dir := Vector3.ZERO  ## ZERO nếu hành tinh này không có cửa hàng
var ecosystem: Ecosystem
var clouds: CloudShell
var fauna := Fauna.new()
var zone: HardZone  ## khu khó
var secret: Secret  ## kịch bản ẩn
var village: Village  ## null nếu hành tinh chưa có làng
var market_dir := Vector3.ZERO  ## khu chợ nhỏ cạnh cửa hàng, ZERO nếu không có chỗ
var bridge := {}  ## cầu qua suối, xem VillagePlan
var clue_dir := Vector3.ZERO  ## chỗ đặt bia đá có manh mối
var log_dirs := PackedVector3Array()  ## chỗ rơi của bốn máy ghi âm ở Xác Tàu

var _wobble := FastNoiseLite.new()
var _results: Array = []
var _gentle := false
var _held: Array[Array] = []  ## [node cha, node] chưa gắn vào cảnh


## gentle = dựng trong lúc đang chơi: dùng ít luồng hơn và giữ lại các phần nặng
## để fill() gắn dần vào cảnh, tránh khựng hình.
static func create(id: String, gentle := false) -> Planet:
	var p: Planet = load("res://Planets/PlanetBase.tscn").instantiate()
	p.data = PlanetData.find(id)
	p._gentle = gentle
	p.build()
	if gentle:
		p._hold_heavy_parts()
	return p


func build() -> void:
	plan()
	planet_name = data.name
	gravity = 18.0 * data.gravity
	name = planet_id
	ecosystem = $Ecosystem
	clouds = $CloudShell
	_wobble.seed = PlanetData.seed_of(data) + 11
	_wobble.frequency = 45.0
	_build_terrain()
	_build_liquid()
	_build_river()
	_build_map()
	ecosystem.build(self)
	clouds.build(radius, data.cloud)
	_build_islands()
	Landmarks.build(self)
	if shape.village != Vector3.ZERO:
		village = Village.new()
		village.name = "Village"
		add_child(village)
		village.build(self)
	fauna.name = "Fauna"
	add_child(fauna)
	fauna.build(self)
	zone = HardZone.create(planet_id)
	zone.name = "HardZone"
	add_child(zone)
	zone.build(self)
	secret = Secret.create(planet_id)
	secret.name = "Secret"
	add_child(secret)
	secret.build(self)


## Chọn chỗ cho mọi thứ trên bề mặt. Làng chọn sau cùng, bằng bộ số riêng, để các chỗ có từ trước không xê dịch.
func plan() -> void:
	planet_id = data.id
	radius = data.radius
	shape = TerrainShape.new(data)
	spawn_dir = _find_spawn()
	if planet_id == "goc":
		shop_dir = Shop.find_place(self)
	elif data.liquid.solid:
		shape.place_holes(spawn_dir, PlanetData.seed_of(data))
		for d in shape.holes:
			water.add(d)
	clue_dir = Secret.find_clue(self)
	if planet_id == "tau":
		log_dirs = LastSignal.find_logs(self)
	VillagePlan.place(self)


## Nối với màn chơi: động vật bắt đầu sống.
func wake(game: SolarSystem) -> void:
	fauna.game = game
	zone.wake(game)
	secret.wake(game)
	if village:
		village.wake(game)


func _hold_heavy_parts() -> void:
	for parent: Node3D in [self, ecosystem, village]:
		for c in parent.get_children() if parent else []:
			if c is StaticBody3D or c is MultiMeshInstance3D:
				parent.remove_child(c)
				_held.append([parent, c])


## Gắn thêm vài phần mỗi khung hình. Trả về true khi đã đủ.
func fill(count: int) -> bool:
	for i in mini(count, _held.size()):
		var pair: Array = _held.pop_front()
		pair[0].add_child(pair[1])
	return _held.is_empty()


func is_filling() -> bool:
	return not _held.is_empty()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for pair in _held:
			pair[1].free()


func surface_radius(pos: Vector3) -> float:
	return radius + shape.height(pos.normalized())


## Bán kính của thứ gần nhất bên dưới: mặt đất hoặc mặt nước.
func floor_radius(pos: Vector3) -> float:
	var d := pos.normalized()
	return radius + maxf(shape.height(d), shape.liquid_level(d))


## Hướng lên tại một vị trí (ngược với trọng lực).
func up_at(pos: Vector3) -> Vector3:
	return pos.normalized()


func nearest_island(pos: Vector3) -> CloudIsland:
	var best: CloudIsland = null
	for island in islands:
		if best == null or pos.distance_squared_to(island.global_position) < pos.distance_squared_to(best.global_position):
			best = island
	return best


func island_distance(pos: Vector3) -> float:
	var island := nearest_island(pos)
	return pos.distance_to(island.global_position) if island else INF


## Chỗ câu gần nhất: tên, vùng (loài nào sống ở đó), điểm đứng câu, bán kính mặt câu, đứng cách bao xa thì câu được.
func fishing_spot(pos: Vector3) -> Dictionary:
	var dir := pos.normalized()
	if shape.in_pool(dir, 9.0):
		return pool_spot()
	if shape.in_gale(dir, 11.0):
		return gale_spot()
	var wet := water.nearest(dir)
	if wet != Vector3.ZERO:
		var info := FishCatalog.planet(planet_id)
		return {name = info.water, zone = "", at = wet * radius, level = radius + (0.12 if data.liquid.solid else 0.0), reach = TerrainShape.HOLE + 6.0 if data.liquid.solid else 21.0 if planet_id == "tau" else 13.0}
	var island := nearest_island(pos)
	if island:
		return {name = "Đảo mây", zone = "", at = island.global_position, level = clouds.surface_radius, reach = 15.0}
	return {}


## Vùng câu riêng của hành tinh, chỉ có một loài sống ở đó.
func pool_spot() -> Dictionary:
	return {name = FishCatalog.planet(planet_id).pool, zone = "pool", at = shape.pool * radius, level = radius + (0.12 if data.liquid.solid else 0.0), reach = TerrainShape.POOL + 7.0}


## Vùng bão ở hành tinh Nước, chỉ có Cá Kiếm Bão.
func gale_spot() -> Dictionary:
	return {name = "The Rumble", zone = "gale", at = shape.gale * radius, level = radius, reach = TerrainShape.GALE + 8.0}


func at_spot(pos: Vector3) -> bool:
	var spot := fishing_spot(pos)
	return not spot.is_empty() and pos.distance_to(spot.at) < spot.reach


## Chỗ này có cá không. Verdant: vùng mây dày quanh đảo; vùng riêng: trong lòng vũng; nơi khác: chỗ nước đủ sâu.
func can_fish(pos: Vector3, zone := "") -> bool:
	var d := pos.normalized()
	if zone == "pool":
		return shape.in_pool(d, -1.5)
	if zone == "gale":
		return shape.in_gale(d, -1.0)
	if not islands.is_empty():
		return island_distance(pos) < 34.0
	if not shape.holes.is_empty():
		return shape.in_hole(d, -0.8)
	return shape.liquid_depth(d) > 0.3 and not shape.in_pool(d, 1.0) and not shape.in_gale(d, 1.0)


func is_night(pos: Vector3) -> bool:
	return up_at(pos).dot(sun_dir) < -0.05


func _build_terrain() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("cloud_shadow", 1.0)
	Props.make_rocky(mat, data, false)
	if data.has("wet"):
		mat.set_shader_parameter("wet_below", radius + data.wet)
	var count := 6 * CHUNKS * CHUNKS
	_results.resize(count)
	var task := WorkerThreadPool.add_group_task(_make_chunk, count, 3 if _gentle else -1, not _gentle)
	WorkerThreadPool.wait_for_group_task_completion(task)

	var grass_mesh := Props.grass()
	var grass_mat := mat.duplicate()
	grass_mat.set_shader_parameter("rocky", 0.0)
	grass_mat.set_shader_parameter("wind", 0.12)
	grass_mat.set_shader_parameter("near_fade", 1.6)
	grass_mat.set_shader_parameter("grow_range", 78.0)
	for r: Dictionary in _results:
		var body := StaticBody3D.new()
		add_child(body)
		var mi := MeshInstance3D.new()
		mi.mesh = r.lp.mesh(mat)
		body.add_child(mi)
		var col := CollisionShape3D.new()
		var concave := ConcavePolygonShape3D.new()
		concave.set_faces(r.lp.verts)
		col.shape = concave
		body.add_child(col)
		if r.grass.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = grass_mesh
		mm.instance_count = r.grass.size() / 16
		mm.buffer = r.grass
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.position = r.center
		node.material_override = grass_mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 120.0
		add_child(node)
	_results.clear()


func _make_chunk(index: int) -> void:
	var per_face := CHUNKS * CHUNKS
	var up := FACES[index / per_face]
	var ax := Vector3(up.y, up.z, up.x)
	var ay := up.cross(ax)
	var cx := (index % per_face) % CHUNKS
	var cy := (index % per_face) / CHUNKS
	var n := QUADS
	var total := float(n * CHUNKS)
	var pts := PackedVector3Array()
	for j in n + 1:
		for i in n + 1:
			# tan() giúp các ô có kích thước gần đều nhau trên mặt cầu.
			var u := tan(((cx * n + i) / total * 2.0 - 1.0) * PI * 0.25)
			var v := tan(((cy * n + j) / total * 2.0 - 1.0) * PI * 0.25)
			var d := (up + ax * u + ay * v).normalized()
			var w := Vector3(_wobble.get_noise_3dv(d), _wobble.get_noise_3dv(d + Vector3.ONE * 3.0), _wobble.get_noise_3dv(d - Vector3.ONE * 5.0))
			pts.append(shape.mesh_point((d + w * 0.9 / total).normalized()))
	var out := {lp = LowPoly.new(index + 1), grass = PackedFloat32Array(), center = pts[(n / 2) * (n + 2)]}
	out.lp.keep_alpha = true
	for j in n:
		for i in n:
			var a := pts[j * (n + 1) + i]
			var b := pts[j * (n + 1) + i + 1]
			var c := pts[(j + 1) * (n + 1) + i]
			var d := pts[(j + 1) * (n + 1) + i + 1]
			if (i + j) % 2 == 0:
				_ground_tri(out, a, b, c)
				_ground_tri(out, b, d, c)
			else:
				_ground_tri(out, a, b, d)
				_ground_tri(out, a, d, c)
	_results[index] = out


func _ground_tri(out: Dictionary, a: Vector3, b: Vector3, c: Vector3) -> void:
	var lp: LowPoly = out.lp
	var mid := (a + b + c) / 3.0
	var dir := mid.normalized()
	var h := mid.length() - radius
	var flat := absf((b - a).cross(c - a).normalized().dot(dir))
	var col := shape.color(dir, h, flat)
	var k := lp.rng.randf_range(0.95, 1.05)
	var linear := Color(col.r * k, col.g * k, col.b * k, col.a).srgb_to_linear()
	lp.tri(a, b, c, linear, Vector3.ZERO)
	var green := shape.oasis(dir)
	if green <= 0.0 and (data.grass_density <= 0.0 or h < 1.5) or h > 19.0 or flat < (0.84 if green <= 0.0 else 0.6) or near_shop(dir, 0.0) or VillagePlan.bare(self, dir):
		return
	# Cỏ mọc đúng trên mặt tam giác nên không bao giờ lơ lửng.
	var amount: float = data.grass_density * smoothstep(1.4, 2.6, h) * smoothstep(0.84, 0.92, flat) if green <= 0.0 else 1.5 * green
	if not shape.river.is_empty() and shape.river_nearest(dir).x < 4.5:
		return
	if planet_id == "cuoi":
		amount *= smoothstep(7.0, 17.0, dir.distance_to(shape.pool) * radius - TerrainShape.POOL)  # bờ hồ thoáng để nhìn thấy nước
	var tint: Color = linear if data.blade == "" else Color(data.blade).srgb_to_linear()
	for i in int(amount + lp.rng.randf()):
		var u := lp.rng.randf()
		var v := lp.rng.randf()
		if u + v > 1.0:
			u = 1.0 - u
			v = 1.0 - v
		var p: Vector3 = a + (b - a) * u + (c - a) * v - out.center
		var s := lp.rng.randf_range(0.65, 1.35)
		var t := Basis(Quaternion(Vector3.UP, dir)) * Basis(Vector3.UP, lp.rng.randf() * TAU) if dir.y > -0.999 else Basis(Vector3.RIGHT, PI)
		t = t.scaled_local(Vector3(s, s * lp.rng.randf_range(0.8, 1.3), s))
		var g := lp.rng.randf_range(1.0, 1.30)
		out.grass.append_array(PackedFloat32Array([t.x.x, t.y.x, t.z.x, p.x, t.x.y, t.y.y, t.z.y, p.y, t.x.z, t.y.z, t.z.z, p.z,
			tint.r * g, tint.g * g, tint.b * g * 0.92, 1.0]))


## Đang ở trên mặt cầu qua suối hoặc trên sàn, bè của làng.
func on_bridge(pos: Vector3) -> bool:
	if shape.deck_top(pos.normalized()) > -INF:
		return true
	if bridge.is_empty():
		return false
	var off: Vector3 = pos - bridge.dir * (radius + bridge.a)
	var side: Vector3 = bridge.side
	return absf(off.dot(side)) < bridge.half + 0.3 and absf(off.dot(side.cross(bridge.dir))) < 1.5 and off.dot(bridge.dir) > -0.6 and off.dot(bridge.dir) < 6.0


## Nằm trong khoảng sân của cửa hàng hoặc sát bia đá, nơi không mọc gì.
func near_shop(dir: Vector3, margin: float) -> bool:
	for d in log_dirs:
		if dir.distance_to(d) * radius < 1.6 + margin:
			return true
	if market_dir != Vector3.ZERO and dir.distance_to(market_dir) * radius < VillagePlan.MARKET + margin:
		return true
	if not bridge.is_empty() and dir.distance_to(bridge.dir) * radius < bridge.half + 1.0 + margin:
		return true
	return shop_dir != Vector3.ZERO and dir.distance_to(shop_dir) * radius < Shop.CLEAR + margin or clue_dir != Vector3.ZERO and dir.distance_to(clue_dir) * radius < 2.0 + margin


func _build_map() -> void:
	_results.resize(MAP.y)
	var task := WorkerThreadPool.add_group_task(_map_row, MAP.y, 3 if _gentle else -1, not _gentle)
	WorkerThreadPool.wait_for_group_task_completion(task)
	var bytes := PackedByteArray()
	for row: PackedByteArray in _results:
		bytes.append_array(row)
	_results.clear()
	map_texture = ImageTexture.create_from_image(Image.create_from_data(MAP.x, MAP.y, false, Image.FORMAT_RGB8, bytes))


func _map_row(y: int) -> void:
	_results[y] = map_row(shape, data, y, MAP)


## Một hàng điểm ảnh của bản đồ trải phẳng. Không đụng tới node nào nên chạy ở luồng phụ được.
static func map_row(shape: TerrainShape, data: Dictionary, y: int, size: Vector2i) -> PackedByteArray:
	var row := PackedByteArray()
	row.resize(size.x * 3)
	var steep := 0.10 * size.x / MAP.x
	var shallow := Color(data.liquid.shallow)
	var deep := Color(data.liquid.deep)
	var polar := (y + 0.5) / size.y * PI
	var before := 0.0
	for x in size.x:
		var a := ((x + 0.5) / size.x - 0.5) * TAU
		var d := Vector3(cos(a) * sin(polar), cos(polar), sin(a) * sin(polar))
		var h := shape.height(d)
		var wet := shape.liquid_level(d) - h
		var c: Color
		if wet > 0.0:
			c = shallow.lerp(deep, smoothstep(0.0, 5.0, wet))
			if data.id == "cat" and shape.in_pool(d, 0.0):
				c = Color("3fc4bd")
		else:
			# Tô sáng tối theo độ dốc để nhìn ra núi.
			c = shape.color(d, h, 1.0 if h < 16.0 else 0.75)
			var slope := clampf((h - before) * steep, -0.35, 0.25) if x > 0 else 0.0
			c = c.lightened(slope) if slope > 0.0 else c.darkened(-slope)
		before = h
		row[x * 3] = clampi(int(c.r * 255.0), 0, 255)
		row[x * 3 + 1] = clampi(int(c.g * 255.0), 0, 255)
		row[x * 3 + 2] = clampi(int(c.b * 255.0), 0, 255)
	return row


## Mặt nước: lưới cầu, mỗi đỉnh mang sẵn độ sâu thật của đáy bên dưới.
func _build_liquid() -> void:
	var l: Dictionary = data.liquid
	_results.resize(6 * (SEA + 1))
	var task := WorkerThreadPool.add_group_task(_sea_row, _results.size(), 3 if _gentle else -1, not _gentle)
	WorkerThreadPool.wait_for_group_task_completion(task)
	var pts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	for row: Array in _results:
		norms.append_array(row[0])
		cols.append_array(row[1])
	for d in norms:
		pts.append(d * radius)
	if planet_id != "goc" and not data.liquid.solid:
		_find_water()
	_results.clear()
	var idx := PackedInt32Array()
	for face in 6:
		for j in SEA:
			for i in SEA:
				var a := (face * (SEA + 1) + j) * (SEA + 1) + i
				var c := a + SEA + 1
				idx.append_array([a, a + 1, c, a + 1, c + 1, c] if (i + j) % 2 == 0 else [a, a + 1, c + 1, a, c + 1, c])
	# Các mặt lập phương đều xoay cùng chiều; kiểm tra một tam giác rồi lật nếu cần.
	var n := (pts[idx[1]] - pts[idx[0]]).cross(pts[idx[2]] - pts[idx[0]])
	if n.dot(pts[idx[0]]) > 0.0:
		for k in range(0, idx.size(), 3):
			var t := idx[k + 1]
			idx[k + 1] = idx[k + 2]
			idx[k + 2] = t
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/WaterShader.gdshader")
	mat.render_priority = -20
	for key: String in ["shallow", "deep", "foam"]:
		mat.set_shader_parameter("main_" + key, Color(l[key]))
	mat.set_shader_parameter("sky_tint", Color(data.sky_low).lerp(Color(data.sky_high), 0.25))
	mat.set_shader_parameter("wave_height", l.wave)
	mat.set_shader_parameter("glow", l.glow)
	mat.set_shader_parameter("main_mirror", l.mirror)
	mat.set_shader_parameter("solid", 1.0 if l.solid else 0.0)
	if planet_id == "cat":
		mat.set_shader_parameter("sand", 1.0)
		mat.set_shader_parameter("oasis", Vector4(shape.pool.x, shape.pool.y, shape.pool.z, TerrainShape.POOL + 4.0))
	mat.set_shader_parameter("main_murky", 1.0 if planet_id in ["lua", "cat", "bun", "tau"] else 0.0)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = "Ocean"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if l.solid:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var ball := SphereShape3D.new()
		ball.radius = radius
		col.shape = ball
		body.add_child(col)
		add_child(body)


## Ghi lại những chỗ nước sâu và rộng để câu. Bốn phía cũng phải sâu, để không chỉ đường tới một khe hẹp.
func _find_water() -> void:
	var wide := 2 if planet_id == "tau" else 1  # Xác Tàu đầy khe hẹp vách cao, chỉ lấy các hồ lớn
	for row in _results.size():
		var line := row % (SEA + 1)
		if line < wide or line > SEA - wide:
			continue
		var cols: PackedColorArray = _results[row][1]
		var above: PackedColorArray = _results[row - wide][1]
		var below: PackedColorArray = _results[row + wide][1]
		for i in range(wide, SEA + 1 - wide):
			var least := minf(minf(cols[i].r, minf(cols[i - wide].r, cols[i + wide].r)), minf(above[i].r, below[i].r))
			if least * 16.0 > FishWater.DEEP and not shape.in_pool(_results[row][0][i], 4.0) and not shape.in_gale(_results[row][0][i], 5.0):
				water.add(_results[row][0][i])


func _sea_row(index: int) -> void:
	var up := FACES[index / (SEA + 1)]
	var ax := Vector3(up.y, up.z, up.x)
	var ay := up.cross(ax)
	var v := tan((float(index % (SEA + 1)) / SEA * 2.0 - 1.0) * PI * 0.25)
	var dirs := PackedVector3Array()
	var cols := PackedColorArray()
	for i in SEA + 1:
		var u := tan((float(i) / SEA * 2.0 - 1.0) * PI * 0.25)
		var d := (up + ax * u + ay * v).normalized()
		dirs.append(d)
		cols.append(Color(clampf(-(shape.ground(d) if shape.pads.is_empty() else shape.raw_height(d)) / 16.0, 0.0, 1.0), 0.0, 0.0))
	_results[index] = [dirs, cols]


func _build_river() -> void:
	var count := shape.river.size()
	if count < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	for i in count:
		var dir := shape.river[i]
		var p := dir * (radius + shape.river_level[i])
		var before := maxi(i - 1, 0)
		var after := mini(i + 1, count - 1)
		var flow := shape.river[after] - shape.river[before]
		var side := flow.cross(dir).normalized() * (TerrainShape.RIVER_HALF_WIDTH + 1.6)
		if i > 0:
			along += p.distance_to(shape.river[i - 1] * (radius + shape.river_level[i - 1]))
		var drop := (shape.river_level[before] - shape.river_level[after]) / (flow.length() * radius)
		var fall := smoothstep(0.35, 0.95, drop)
		var n := (dir + flow.normalized() * drop).normalized()
		for s in 2:
			st.set_normal(n)
			st.set_uv(Vector2(s, along))
			# Tan dần ở đầu nguồn và khi hoà vào biển.
			var fade := smoothstep(0.0, 2.0, float(i)) * smoothstep(0.10, 0.9, shape.river_level[i])
			st.set_uv2(Vector2(fall, fade))
			st.add_vertex(p + side * (s * 2 - 1))
	for i in count - 1:
		var k := i * 2
		for idx in [k, k + 1, k + 2, k + 1, k + 3, k + 2]:
			st.add_index(idx)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/RiverShader.gdshader")
	mat.render_priority = -19
	var mi := MeshInstance3D.new()
	mi.name = "River"
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Chỗ bắt đầu: đất bằng phẳng, gần suối nếu có.
func _find_spawn() -> Vector3:
	if not shape.turtles.is_empty():
		return _on_shell()
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(data)
	var near := not shape.river.is_empty()
	var target := shape.river[int(shape.river.size() * 0.7)] if near else Vector3.UP
	var best := target
	var best_score := -INF
	for i in 3000:
		var d := TerrainShape.random_dir(rng)
		if near:
			d = (target + d * 0.3).normalized()
		var h := shape.height(d)
		if h < 1.8 or h > 10.0 or shape.in_pool(d, 24.0) or shape.in_arena(d, 34.0) or shape.in_yard(d, 34.0):
			continue
		var away := d.distance_to(target) * radius if near else 20.0
		if away < 16.0 or near and shape.river_nearest(d).x < TerrainShape.RIVER_HALF_WIDTH + 5.0:
			continue
		var score := shape.normal(d).dot(d) * 60.0 - away * 0.25
		if score <= best_score:
			continue
		if planet_id == "tau":
			score -= 5.0 * _uneven(d, h)  # tấm vỏ tàu nào cũng phẳng, phải chọn chỗ xa mép tấm
		if score > best_score:
			best_score = score
			best = d
	return best


## Đếm quanh một điểm, trong vòng 7 m, có bao nhiêu chỗ cao thấp khác hẳn nó.
func _uneven(d: Vector3, h: float) -> int:
	var side := d.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var count := 0
	for i in 16:
		var one := (d + side.rotated(d, i * TAU / 8.0) * (3.5 if i < 8 else 7.0) / radius).normalized()
		count += int(absf(shape.height(one) - h) > 0.4)
	return count


## Hành tinh Nước: bắt đầu ở chỗ phẳng nhất trên lưng con rùa đầu tiên.
func _on_shell() -> Vector3:
	var t := shape.turtles[0]
	var best: Vector3 = t.dir
	var flattest := 0.0
	for i in 300:
		# Khoảng trống giữa khu rừng trên lưng và mép mai.
		var rim := 0.62 + 0.14 * fposmod(i * 0.618, 1.0)
		var d: Vector3 = (t.dir + (t.side * cos(i * 2.4) * TerrainShape.SHELL.x + t.ahead * sin(i * 2.4) * TerrainShape.SHELL.y) * rim / radius).normalized()
		var flat := shape.normal(d).dot(d)
		if flat > flattest:
			flattest = flat
			best = d
	return best


func _build_islands() -> void:
	var wanted: int = data.get("islands", 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(data) + 80
	var dirs := PackedVector3Array()
	for tries in 400:
		if dirs.size() >= wanted:
			break
		# Đảo đầu tiên nằm gần chỗ xuất phát cho dễ tìm.
		var d := TerrainShape.random_dir(rng)
		if dirs.is_empty():
			d = spawn_dir.rotated(spawn_dir.cross(Vector3.RIGHT).normalized(), 0.13)
		var free := absf(d.y) < 0.999
		for other in dirs:
			free = free and d.angle_to(other) > 0.75
		if not free:
			continue
		dirs.append(d)
		var island := CloudIsland.new()
		island.name = "CloudIsland%d" % dirs.size()
		island.basis = Basis(Quaternion(Vector3.UP, d)) * Basis(Vector3.UP, rng.randf() * TAU)
		island.position = d * (clouds.surface_radius + 3.2)
		add_child(island)
		island.build(self, PlanetData.seed_of(data) + dirs.size() * 31)
		islands.append(island)
	clouds.set_spots(dirs)
