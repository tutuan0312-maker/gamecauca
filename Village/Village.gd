class_name Village
extends Node3D
## Ngôi làng của một hành tinh cùng các điểm nhỏ rải quanh đó. Dựng trong luồng phụ cùng hành tinh; bảng dữ liệu ở VillageData.gd.
## Thú dữ và bão không vào làng (xem inside()); trong nhà thì ấm và máy quay kéo gần lại (xem indoors()).

const FAR := 430.0        ## xa hơn thì không vẽ nhà
const SMALL := 150.0      ## xa hơn thì không vẽ hoa, đá lát đường
const MEET := 48.0        ## tới gần thế này thì làng hiện lên bản đồ
const MEET_SPOT := 22.0
const COSY := 21.0        ## nhiệt độ trong nhà
const STALL := 3.4

var planet: Planet
var game: SolarSystem
var info := {}
var folk: Array[Villager] = []
var shelter := 0.0        ## 0..1, người chơi đang ở trong nhà
var counter_heading := 0.0
var counter_at := Vector2.ZERO
var stall_at := Vector3.ZERO  ## chỗ đứng mua hàng, ZERO nếu làng không có quầy

var _mat := ShaderMaterial.new()
var _rooms: Array[Dictionary] = []   ## {back: Transform3D đưa về toạ độ nhà, box}
var _heats: Array[Vector4] = []      ## xyz: bếp lửa, w: tầm sưởi
var _lights: Array[Dictionary] = []  ## {node, power, fire, indoor}
var _moving: Array[Dictionary] = []  ## {node, swing, spin, rest}
var _blinks: Array[Array] = []       ## hai nhóm đèn thay nhau chớp
var _smokes := PackedVector3Array()
var _smoke := Puffs.new()
var _puff := 0.0
var _blocks: Array[Vector3] = []     ## vật cản trong làng: x, y, bán kính
var _made := {}
var _root := Node3D.new()            ## hình của cả làng; làng bè thì nhấp nhô theo sóng
var _base := Basis()
var handles := Handles.new()         ## cửa, thang, giường, chuông... nghịch được
var _dark: ShaderMaterial            ## như _mat nhưng đèn tắt
var _burn := 0.0                     ## bao lâu nữa dung nham mới làm bỏng tiếp


func build(p_planet: Planet) -> void:
	planet = p_planet
	info = VillageData.PLACES[planet.planet_id]
	_mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	_mat.set_shader_parameter("lamp", 0.16)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_root)
	add_child(handles)
	handles.setup(self)
	var base := VillagePlan.frame(planet)
	_base = base
	var level := planet.shape.village_level
	for w: Dictionary in info.works:
		var to: Vector2 = w.get("face", Vector2.ZERO) - w.at
		var turn := atan2(to.x, -to.y) if to.length() > 0.1 else 0.0
		var at := stand(planet, base, w.at, turn, level)
		var kit := _raise(w.form, at, w)
		_blocks.append(Vector3(w.at.x, w.at.y, w.r * 0.8 + 0.35))
		if w.get("counter", false):
			counter_heading = turn
			counter_at = w.at - Vector2(sin(turn), -cos(turn)) * 0.2  # ngay sau quầy, nhìn ra khách
			if info.has("stall"):
				stall_at = at * Vector3(0, 0.2, -2.0)
				_label(at * kit.sign_at, at.basis, "THUỐC", 72, 0.005)
	for i in planet.shape.spots.size():
		var spot := planet.shape.spots[i]
		_raise(spot.kind, stand(planet, VillagePlan.frame(planet, i), Vector2.ZERO, 0.0, spot.level))
	var gate: float = info.get("gate", -26.5)
	var arch := _raise("gate", stand(planet, base, Vector2(0, gate), 0.0, level))
	for back: bool in [false, true]:
		var at := stand(planet, base, Vector2(0, gate), PI if back else 0.0, level)
		_label(at * arch.sign_at, at.basis, String(info.name).to_upper(), 90, minf(0.0055, 0.047 / String(info.name).length()))
	if planet.market_dir != Vector3.ZERO:
		var d := planet.market_dir
		var way := (planet.spawn_dir - d * planet.spawn_dir.dot(d)).normalized()
		_raise("stand", Transform3D(Basis.looking_at(way, d), d * planet.floor_radius(d)))
	if not planet.bridge.is_empty():
		var b := planet.bridge
		var out := Basis(b.side, b.dir, (b.side as Vector3).cross(b.dir))
		_place(_pack(VillageForms.bridge(b.half, 0.0, b.b - b.a, b.rise)), Transform3D(out, b.dir * (planet.radius + b.a)))
	_walkways(base, level)
	_line_up(base, level)
	_plant(base, level)
	if not info.get("plain", false):
		_pave(base, level)
	_made.clear()
	add_child(_smoke)
	_smoke.setup(60, Color(0.92, 0.94, 0.97, 0.34))
	_smoke.grow = 1.6
	for id: String in VillageData.FOLK:
		var who: Dictionary = VillageData.FOLK[id]
		if who.home != planet.planet_id or who.has("spot") and int(who.spot) >= planet.shape.spots.size():
			continue
		var one := Villager.new()
		add_child(one)
		one.setup(self, id)
		folk.append(one)


## Chỗ đứng trong một khung: quay mặt theo `turn` (0 là nhìn về phía trước của khung), trên nền cao `level`.
static func stand(p: Planet, base: Basis, at: Vector2, turn: float, level: float) -> Transform3D:
	var up := VillagePlan.out(p, base, at)
	var ahead := base.x * sin(turn) - base.z * cos(turn)
	return Transform3D(Basis.looking_at((ahead - up * ahead.dot(up)).normalized(), up), up * (p.radius + level))


## Dựng một công trình rồi đặt vào làng. Công trình giống nhau dùng chung lưới.
func _raise(form: String, at: Transform3D, w := {}) -> VillageForms:
	var key: String = form + w.get("tone", "")
	if not _made.has(key):
		_made[key] = _pack(VillageData.form(planet.planet_id, form, w))
	_place(_made[key], at, w.get("own", ""))
	return _made[key].kit


static func _join(hard: LowPoly, soft: LowPoly) -> LowPoly:
	var all := LowPoly.new()
	for lp: LowPoly in [hard, soft]:
		all.verts.append_array(lp.verts)
		all.norms.append_array(lp.norms)
		all.cols.append_array(lp.cols)
	return all


func _pack(kit: VillageForms) -> Dictionary:
	var solid: ConcavePolygonShape3D = null
	if not kit.hard.verts.is_empty():
		solid = ConcavePolygonShape3D.new()
		solid.set_faces(kit.hard.verts)
		solid.backface_collision = true
	return {kit = kit, mesh = _join(kit.hard, kit.soft).mesh(_mat), solid = solid}


func _solid(shape: Shape3D, at: Transform3D, step: String) -> void:
	var body := StaticBody3D.new()
	body.set_meta("step", step)
	body.collision_layer = 3
	body.transform = at
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)


func _show(mesh: Mesh, at: Transform3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = at
	mi.visibility_range_end = FAR
	_root.add_child(mi)
	return mi


## Đặt một công trình: một lưới, một thân va chạm, đèn và phần chuyển động.
func _place(made: Dictionary, at: Transform3D, own := "") -> void:
	var kit: VillageForms = made.kit
	var house := {mesh = _show(made.mesh, at), lights = []}
	if made.solid:
		_solid(made.solid, at, kit.step)
	for box in kit.rooms:
		_rooms.append({back = at.affine_inverse(), box = box})
	if kit.heat > 0.0:
		var fire: Vector3 = at * (kit.lights[0].at as Vector3)
		_heats.append(Vector4(fire.x, fire.y, fire.z, kit.heat))
	for s in kit.smokes:
		_smokes.append(at * s)
	for l in kit.lights:
		_lamp(at * (l.at as Vector3), l, kit.rooms.any(func(box: AABB) -> bool: return box.has_point(l.at)))
		if _lights[-1].indoor:
			house.lights.append(_lights[-1])
	var node: MeshInstance3D = null
	if kit.moving:
		node = _show(kit.moving.mesh(_mat), at * Transform3D(Basis(), kit.pivot))
		_moving.append({node = node, swing = kit.swing, spin = kit.spin, rest = node.basis, push = 0.0, turn = 0.0})
		if kit.beam:
			var ray := SpotLight3D.new()
			ray.light_color = Color("ffe9b8")
			ray.light_energy = 5.0
			ray.spot_range = 70.0
			ray.spot_angle = 14.0
			ray.position = Vector3(0, 0, -0.8)
			ray.rotation.x = -0.10
			node.add_child(ray)
			_lights.append({node = ray, power = 5.0, fire = false, indoor = false})
	for i in kit.blink.size():
		if _blinks.size() <= i:
			_blinks.append([])
		_blinks[i].append(_show(kit.blink[i].mesh(_mat), at))
	handles.add(kit, at, node, house, own)


## Sàn gỗ, bè, ván dốc và suối dung nham, tuỳ làng.
func _walkways(base: Basis, level: float) -> void:
	if not (info.has("decks") or info.has("stream")):
		return
	var raft := planet.planet_id == "nuoc"
	var made := Walkways.new(planet, base, level)
	made.decks(info.get("decks", []), raft)
	for r: Array in info.get("ramps", []):
		made.ramp(r[0], r[1], r[2])
	for v: Vector2 in info.get("ladders", []):
		made.ladder(v)
		handles.list.append(made.rungs(v))
	if info.has("stream"):
		made.stream(info.stream, info.gap)
	var all: Array[Walkways] = [made]
	if raft:
		for i in planet.shape.spots.size():
			var one := Walkways.new(planet, VillagePlan.frame(planet, i), planet.shape.spots[i].level)
			one.decks([{a = Vector2.ZERO, half = TerrainShape.SPOT}], true)
			one.ladder(Vector2(0, -TerrainShape.SPOT))
			handles.list.append(one.rungs(Vector2(0, -TerrainShape.SPOT)))
			all.append(one)
	for one in all:
		_show(_join(one.hard, one.soft).mesh(_mat), Transform3D())
		var solid := ConcavePolygonShape3D.new()
		solid.set_faces(one.hard.verts)
		solid.backface_collision = true
		_solid(solid, Transform3D(), "stone" if info.has("stream") else "wood")


func _lamp(at: Vector3, l: Dictionary, indoor: bool) -> void:
	var node := OmniLight3D.new()
	node.position = at
	node.light_color = Color(info.lamp) if not l.fire else Color("ff9a4a")
	node.omni_range = l.range
	node.light_energy = l.power
	node.distance_fade_enabled = true
	node.distance_fade_begin = 55.0
	node.distance_fade_length = 20.0
	add_child(node)
	_lights.append({node = node, power = l.power, fire = l.fire, indoor = indoor})


func _label(at: Vector3, turn: Basis, words: String, tall: int, pixel: float) -> void:
	var text := Label3D.new()
	text.text = words
	text.font_size = tall
	text.pixel_size = pixel
	text.outline_size = 18
	text.modulate = Color("fff3d6")
	text.outline_modulate = Color(info.sign).darkened(0.62)
	text.transform = Transform3D(turn * Basis(Vector3.UP, PI), at)
	text.visibility_range_end = 90.0
	_root.add_child(text)


## Cột đèn hai bên lối đi và quanh sân.
func _line_up(base: Basis, level: float) -> void:
	var kit := VillageData.form(planet.planet_id, "post")
	var spots: Array[Transform3D] = []
	var pole := CylinderShape3D.new()
	pole.radius = 0.12
	pole.height = 2.4
	var body := StaticBody3D.new()
	body.collision_layer = 3
	for v: Vector2 in info.lamps:
		var at := stand(planet, base, v, atan2(-v.x, v.y), level)
		spots.append(at)
		var id := body.create_shape_owner(body)
		body.shape_owner_set_transform(id, at * Transform3D(Basis(), Vector3(0, 1.2, 0)))
		body.shape_owner_add_shape(id, pole)
		_lamp(at * Vector3(0, 1.95, -0.7), {range = 6.5, power = 0.9, fire = false}, false)
		_blocks.append(Vector3(v.x, v.y, 0.45))
	add_child(body)
	_many(_join(kit.hard, kit.soft).mesh(), _mat, spots, 280.0, true)


## Cây, hoa và hàng rào quanh làng.
func _plant(base: Basis, level: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(planet.data) + 119
	var trees: Array[Transform3D] = []
	var trunk := CylinderShape3D.new()
	trunk.radius = 0.34
	trunk.height = 5.0
	var body := StaticBody3D.new()
	body.collision_layer = 3
	var rail := BoxShape3D.new()
	rail.size = Vector3(2.5, 1.0, 0.16)
	var rails: Array[Transform3D] = []
	var fenced: bool = not info.has("decks")
	for i in 40 if fenced else 0:
		var a := TAU * i / 40.0
		var v := Vector2(sin(a), -cos(a)) * 28.6
		# Hàng rào đứt quãng, chừa cổng và vài lối tắt.
		if absf(v.x) < 4.0 and v.y < 0.0 or i % 8 in [5, 6]:
			continue
		var at := stand(planet, base, v, a, level)
		rails.append(at)
		var id := body.create_shape_owner(body)
		body.shape_owner_set_transform(id, at * Transform3D(Basis(), Vector3(0, 0.45, 0)))
		body.shape_owner_add_shape(id, rail)
	var foot := planet.shape.village_ground - 0.15
	for i in 90 if info.has("trees") else 0:
		if trees.size() >= info.get("many", 9):
			break
		var v := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(23.5, 27.0)
		if absf(v.x) < 5.5 and v.y < 0.0 or _blocks.any(func(b: Vector3) -> bool: return Vector2(b.x, b.y).distance_to(v) < b.z + 3.2) or planet.shape.deck_top(VillagePlan.out(planet, base, v)) > -INF or trees.any(func(t: Transform3D) -> bool: return t.origin.distance_to(VillagePlan.out(planet, base, v) * (planet.radius + level)) < 5.0):
			continue
		var s := rng.randf_range(0.75, 1.0)
		var at := stand(planet, base, v, rng.randf() * TAU, foot)
		trees.append(at.scaled_local(Vector3.ONE * s))
		var id := body.create_shape_owner(body)
		body.shape_owner_set_transform(id, at * Transform3D(Basis(), Vector3(0, 2.4, 0)))
		body.shape_owner_add_shape(id, trunk)
	add_child(body)
	if not trees.is_empty():
		_many(Props.create(info.trees), null, trees, 420.0, true)
	if fenced:
		var fence := VillageData.form(planet.planet_id, "fence")
		_many(_join(fence.hard, fence.soft).mesh(), _mat, rails, 200.0, true)
	for kind: String in info.get("flowers", []):
		var spots: Array[Transform3D] = []
		for i in 46:
			var v := Vector2.from_angle(rng.randf() * TAU) * 27.0 * sqrt(rng.randf())
			if not VillagePlan.bare(planet, VillagePlan.out(planet, base, v)):
				spots.append(stand(planet, base, v, rng.randf() * TAU, level - 0.02).scaled_local(Vector3.ONE * rng.randf_range(0.8, 1.4)))
		_many(Props.create(kind), null, spots, SMALL, false)


## Sân giữa và lối đi lát đá, dẫn tới từng cửa nhà và ra cổng.
func _pave(base: Basis, level: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var stone := VillageData.form(planet.planet_id, "stone").hard
	var spots: Array[Transform3D] = []
	var ends: Array[Vector2] = [Vector2(0, -26)]
	for w: Dictionary in info.works:
		if w.at.length() > 1.0:
			ends.append(w.at * (1.0 - (w.r - 0.4) / w.at.length()))
	for end in ends:
		var long := end.length()
		var far := 5.0
		while far < long:
			var at := end * (far / long) + end.orthogonal().normalized() * (0.42 if int(far / 0.85) % 2 else -0.42)
			spots.append(stand(planet, base, at, rng.randf() * TAU, level).scaled_local(Vector3.ONE * rng.randf_range(0.75, 1.05)))
			far += 0.85
	for ring: Array in [[3.0, 15], [4.1, 21], [5.2, 27]]:
		for i in ring[1]:
			var a: float = TAU * (i + rng.randf_range(-0.15, 0.15)) / float(ring[1])
			spots.append(stand(planet, base, Vector2.from_angle(a) * ring[0], rng.randf() * TAU, level).scaled_local(Vector3.ONE * rng.randf_range(0.8, 1.1)))
	_many(stone.mesh(), _mat, spots, SMALL, false)


func _many(mesh: Mesh, mat: Material, spots: Array[Transform3D], far: float, shadow: bool) -> void:
	if spots.is_empty():
		return
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = preload("res://Shaders/PlanetShader.gdshader")
		mat.set_shader_parameter("near_fade", 3.0)
	var center := planet.shape.village * (planet.radius + planet.shape.village_level)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, Transform3D(spots[i].basis, spots[i].origin - center))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.position = center
	node.material_override = mat
	node.visibility_range_end = far
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


# ---------------------------------------------------------------- lúc đang chơi

func wake(p_game: SolarSystem) -> void:
	game = p_game


func _process(delta: float) -> void:
	if game == null:
		return
	var p := game.player
	var here := p.global_position
	var middle := planet.shape.village * planet.radius
	var gap := here.distance_to(middle)
	shelter = move_toward(shelter, float(indoors(here)), delta * 3.0)
	_find(here, gap)
	var t := Time.get_ticks_msec() * 0.001
	for l in _lights:
		var node: Light3D = l.node
		if node.global_position.distance_to(p.camera.global_position) > 80.0:
			node.visible = false
			continue
		var dusk := smoothstep(0.24, -0.05, node.global_position.normalized().dot(planet.sun_dir))
		var power: float = l.power * (maxf(dusk, 0.35) if l.indoor else dusk) * float(not l.get("off", false))
		node.visible = power > 0.01
		node.light_energy = power * (1.0 + 0.13 * sin(t * 11.0) * sin(t * 7.3) if l.fire else 1.0)
	for m in _moving:
		# Vừa được đẩy thì đung đưa mạnh hoặc quay nhanh hơn, rồi lắng lại.
		m.push = move_toward(m.push, 0.0, delta * 0.25)
		m.turn = fmod(m.turn + delta * (1.0 + 3.0 * float(m.push)) * ((m.spin as Vector3).length() if not m.swing else 0.0), TAU)
		m.node.basis = m.rest * (Basis(Vector3.RIGHT, (0.22 + 0.30 * float(m.push)) * sin(t * 1.3)) if m.swing else Basis((m.spin as Vector3).normalized(), m.turn))
	for i in _blinks.size():
		for node: Node3D in _blinks[i]:
			node.visible = int(t * 0.8) % _blinks.size() == i
	if planet.planet_id == "nuoc":
		_root.position = _base.y * 0.035 * sin(t * 0.9)
	if info.has("stream"):
		_scald(delta, here)
	_puff -= delta
	if _puff <= 0.0 and gap < 260.0:
		_puff = 0.28
		for at in _smokes:
			if at.distance_to(p.camera.global_position) < 90.0 and randf() < 0.7:
				var up := at.normalized()
				_smoke.emit(at, up * 1.1 + up.cross(Vector3(0.31, 0.83, 0.47)) * 0.35, 0.34, 3.2)
	_smoke.step(delta, lerpf(0.22, 1.0, game.sky.day))


## Đẩy phần cử động của một công trình: xích đu, chuông, cối xay.
func stir(node: Node3D, amount: float) -> void:
	for m in _moving:
		if m.node == node:
			m.push = maxf(m.push, amount)


## Vật liệu của nhà đã tắt đèn.
func dark_mat() -> ShaderMaterial:
	if _dark == null:
		_dark = _mat.duplicate()
		_dark.set_shader_parameter("lit", 0.0)
	return _dark


## Lội vào suối dung nham trong làng thì bỏng.
func _scald(delta: float, here: Vector3) -> void:
	_burn -= delta
	if _burn > 0.0 or not game.player.is_on_floor() or not inside(here) or here.length() > planet.radius + planet.shape.village_level + 0.5:
		return
	var at := VillagePlan.into(planet, _base, here.normalized())
	for i in info.stream.size() - 1:
		if Geometry2D.get_closest_point_to_segment(at, info.stream[i], info.stream[i + 1]).distance_to(at) < Walkways.HOT:
			_burn = 0.9
			game.vitals.hurt(8.0, "bị bỏng ở suối dung nham")
			return


## Lần đầu tới gần thì ghi lên bản đồ.
func _find(here: Vector3, gap: float) -> void:
	if game.vitals.dead or game.clips.on:
		return
	if gap < MEET and not seen(-1):
		_note(-1)
		game.events.fx.say(String(info.name).to_upper(), info.hello, 6.0)
	for i in planet.shape.spots.size():
		if not seen(i) and here.distance_to(planet.shape.spots[i].dir * (planet.radius + planet.shape.spots[i].level)) < MEET_SPOT:
			_note(i)
			game.player.say("%s. Đã ghi vào bản đồ" % spot_name(i))


func seen(i: int) -> bool:
	return Progress.seen.get(planet.planet_id, []).any(func(k: Variant) -> bool: return int(k) == i)


func _note(i: int) -> void:
	Progress.seen.get_or_add(planet.planet_id, []).append(i)
	Progress.save_game()


func spot_name(i: int) -> String:
	for s: Dictionary in info.spots:
		if s.form == planet.shape.spots[i].kind:
			return s.name
	return "Điểm nghỉ"


## Trong phạm vi làng, tính tới 25 m trên cao. Thú dữ và bão không vào đây.
func inside(pos: Vector3, margin := 0.0) -> bool:
	return planet.shape.in_village(pos.normalized(), margin) and pos.length() < planet.radius + planet.shape.village_level + 25.0


func indoors(pos: Vector3) -> bool:
	var at := pos + pos.normalized() * 0.5
	return _rooms.any(func(r: Dictionary) -> bool: return r.box.has_point(r.back * at))


## 0..1: chỗ này dễ chịu tới đâu. Trong nhà thì đêm ấm, ngày mát; bếp lửa chỉ có ích lúc trời lạnh.
func warm_at(pos: Vector3, air: float) -> float:
	if indoors(pos):
		return 1.0
	if air > COSY:
		return 0.0
	var best := 0.0
	for h in _heats:
		best = maxf(best, smoothstep(h.w, h.w * 0.5, pos.distance_to(Vector3(h.x, h.y, h.z))))
	return best


func at_stall(pos: Vector3) -> bool:
	return stall_at != Vector3.ZERO and pos.distance_to(stall_at) < STALL


func villager(id: String) -> Villager:
	for one in folk:
		if one.id == id:
			return one
	return null


## Đường ngắn nhất theo các nút trên sàn, từ chỗ đang đứng tới `to`.
func route(from: Vector2, to: Vector2) -> Array[Vector2]:
	var nodes: Array = info.nodes
	var near := func(v: Vector2) -> int:
		var best := 0
		for i in nodes.size():
			if nodes[i].distance_to(v) < nodes[best].distance_to(v):
				best = i
		return best
	var start: int = near.call(from)
	var back := {start: -1}
	var open: Array[int] = [start]
	while not open.is_empty():
		var i: int = open.pop_front()
		for l: Array in info.links:
			for k in 2:
				if l[k] == i and not back.has(l[1 - k]):
					back[l[1 - k]] = i
					open.append(l[1 - k])
	var out: Array[Vector2] = []
	var at: int = near.call(to)
	while at != -1:
		out.push_front(nodes[at])
		at = back.get(at, -1)
	return out


## Lách quanh nhà cửa: bẻ hướng đi theo vòng tròn của vật cản ở sát trước mặt.
func steer(at: Vector2, way: Vector2, on_spot: bool) -> Vector2:
	var list := _blocks
	if on_spot:
		list = [Vector3(0.4, -2.4, 0.95)] as Array[Vector3]  # đống lửa ở trại băng
	for b in list:
		var off := at - Vector2(b.x, b.y)
		var gap := off.length() - b.z
		if gap < 1.2 and way.dot(off) < 0.0:
			var side := off.orthogonal().normalized()
			if side.dot(way) < 0.0:
				side = -side
			way = way.lerp(side + off.normalized() * 0.4, clampf(1.0 - gap / 1.2, 0.0, 1.0)).normalized()
	return way
